--!strict
-- Durable PartyService group queue orchestration. MessagingService is a wake-up
-- transport only; Q_GLOBAL and M_<MatchId> remain authoritative.
local PerformanceDiagnostics = require(script.Parent:WaitForChild("PerformanceDiagnostics"))

local QueueService = {}
QueueService.__index = QueueService

local LOCK_TOPIC = "RS_Queue_Lock_v1"
local LOCK_FAILURE_TOPIC = "RS_Queue_LockFailure_v1"
local UNLOCK_TOPIC = "RS_Queue_Unlock_v1"
local DISPATCH_TOPIC = "RS_Queue_Dispatch_v1"

-- Operational defaults, not gameplay/balance values.
local WORKER_LEASE_SECONDS = 30
local WORKER_POLL_SECONDS = 2
local LOCK_ACK_TIMEOUT_SECONDS = 20
local DISPATCH_LEASE_SECONDS = 30
local WORKER_LEASE_RENEW_SECONDS = 10
local COMPOSITE_RECONCILE_INTERVAL_SECONDS = 10

local TERMINAL_PREPARE_ERRORS = {
	InvalidCompositeRequest = true,
	InvalidMaximumPlayers = true,
	InvalidMapId = true,
	MapNotRuntimeReady = true,
	InvalidSourceGroup = true,
	InvalidCompositeInput = true,
	InvalidGroups = true,
	InvalidGroup = true,
	DuplicateGroupId = true,
	InvalidPartySize = true,
	InvalidUserId = true,
	DuplicateUserId = true,
	InvalidGroupMembers = true,
	InvalidRoster = true,
	AllocationConflict = true,
	AllocationPayloadConflict = true,
}

local function cloneMembers(source: any)
	local result = {}
	for _, member in ipairs(source or {}) do table.insert(result, table.clone(member)) end
	return result
end

local function userIdsFromMembers(members: any)
	local result = {}
	for _, member in ipairs(members or {}) do table.insert(result, member.UserId) end
	table.sort(result)
	return result
end

local function findByGroupId(groups: any, groupId: string)
	for _, group in ipairs(groups or {}) do
		if group.GroupId == groupId then return group end
	end
	return nil
end

local function findOutbox(state: any, outboxId: string)
	for _, item in ipairs(state.DispatchOutbox or {}) do
		if item.OutboxId == outboxId then return item end
	end
	return nil
end

local function isActiveReservation(reservation: any): boolean
	return reservation.State == "Reserving" or reservation.State == "Aborting"
		or reservation.State == "Committed" or reservation.State == "Dispatched"
end

local function countEntries(source: any): number
	local count = 0
	for _ in pairs(source or {}) do count += 1 end
	return count
end

function QueueService.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.QueueRepository ~= nil, "QueueRepositoryRequired")
	assert(dependencies.PartyService ~= nil, "PartyServiceRequired")
	assert(dependencies.LobbyService ~= nil, "LobbyServiceRequired")
	assert(dependencies.MatchmakingAllocator ~= nil, "MatchmakingAllocatorRequired")
	assert(dependencies.MatchmakingPolicy ~= nil, "MatchmakingPolicyRequired")
	assert(dependencies.MatchBackend ~= nil, "MatchBackendRequired")
	assert(dependencies.MatchCoordinator ~= nil, "MatchCoordinatorRequired")
	assert(dependencies.MessagingService ~= nil, "MessagingServiceRequired")
	assert(dependencies.HttpService ~= nil, "HttpServiceRequired")
	assert(dependencies.Config ~= nil, "ConfigRequired")
	assert(dependencies.MapCatalog ~= nil, "MapCatalogRequired")

	local jobId = dependencies.JobId or game.JobId
	local workerId = dependencies.WorkerId or jobId
	if typeof(workerId) ~= "string" or workerId == "" then
		workerId = dependencies.HttpService:GenerateGUID(false)
	end
	if typeof(jobId) ~= "string" or jobId == "" then jobId = workerId end

	local self = setmetatable({}, QueueService)
	self._queueRepository = dependencies.QueueRepository
	self._partyService = dependencies.PartyService
	self._lobbyService = dependencies.LobbyService
	self._allocator = dependencies.MatchmakingAllocator
	self._policy = dependencies.MatchmakingPolicy
	self._matchBackend = dependencies.MatchBackend
	self._matchCoordinator = dependencies.MatchCoordinator
	self._messaging = dependencies.MessagingService
	self._http = dependencies.HttpService
	self._config = dependencies.Config
	self._mapCatalog = dependencies.MapCatalog
	self._jobId = jobId
	self._placeId = dependencies.PlaceId or game.PlaceId
	self._workerId = workerId
	self._clock = dependencies.Clock or os.time
	self._spawn = dependencies.Spawn or task.spawn
	self._wait = dependencies.Wait or task.wait
	self._logger = dependencies.Logger
	self._subscriptions = {}
	self._started = false
	self._destroyed = false
	self._isLeader = false
	self._fence = nil
	self._leaseUntil = 0
	self._leaseRenewAt = 0
	self._lastReconcileAt = 0
	self._wakeRequested = false
	return self
end

function QueueService:_log(eventName: string, detail: string?)
	if self._logger and typeof(self._logger.Warn) == "function" then
		self._logger:Warn("MatchmakingQueueService", eventName, detail or "")
	end
end

function QueueService:_newId()
	return self._http:GenerateGUID(false)
end

function QueueService:_publish(topic: string, payload: any): boolean
	local ok, reason
	if PerformanceDiagnostics.Enabled then
		ok, reason = PerformanceDiagnostics.Measure("MatchmakingQueue.PublishAsync", function()
			return pcall(function()
				self._messaging:PublishAsync(topic, payload)
			end)
		end)
		PerformanceDiagnostics.Increment(if ok then "MatchmakingQueue.MessagesPublished" else "MatchmakingQueue.MessagePublishFailures")
	else
		ok, reason = pcall(function()
			self._messaging:PublishAsync(topic, payload)
		end)
	end
	if not ok then self:_log("MessagePublishFailed", topic .. ": " .. tostring(reason)) end
	return ok
end

function QueueService:_subscribe(topic: string): boolean
	local ok, subscription = pcall(function()
		return self._messaging:SubscribeAsync(topic, function(message)
			local data = if typeof(message) == "table" then message.Data else nil
			self._spawn(function()
				self:_handleMessage(topic, data)
			end)
		end)
	end)
	if not ok or subscription == nil then
		self:_log("MessageSubscribeFailed", topic .. ":" .. tostring(subscription))
		return false
	end
	table.insert(self._subscriptions, subscription)
	return true
end

function QueueService:Start()
	if self._destroyed then return false, "ServiceDestroyed" end
	if self._started then return true end
	for _, topic in ipairs({ LOCK_TOPIC, LOCK_FAILURE_TOPIC, UNLOCK_TOPIC, DISPATCH_TOPIC }) do
		if not self:_subscribe(topic) then
			for _, subscription in ipairs(self._subscriptions) do pcall(function() subscription:Disconnect() end) end
			table.clear(self._subscriptions)
			return false, "MessagingSubscriptionUnavailable"
		end
	end
	self._started = true
	self._spawn(function()
		while not self._destroyed do
			local ok, reason = pcall(function() self:RunWorkerOnce() end)
			if not ok then self:_log("WorkerPassFailed", tostring(reason)) end
			self._wakeRequested = false
			self._wait(WORKER_POLL_SECONDS)
		end
	end)
	return true
end

function QueueService:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	self._started = false
	for _, subscription in ipairs(self._subscriptions) do
		pcall(function() subscription:Disconnect() end)
	end
	table.clear(self._subscriptions)
	return true
end

function QueueService:QueueGroup(player: any)
	if self._destroyed then return false, nil, "ServiceUnavailable" end
	local queued, ticket, queueReason = self._partyService:QueueGroup(player)
	if not queued then return false, nil, queueReason or "PartyQueueRejected" end
	if not self._mapCatalog.IsRuntimeReady(ticket.MapId) then
		self._partyService:UnqueueGroup(player)
		return false, nil, "MapNotRuntimeReady"
	end
	local enqueued, enqueueReason = self._queueRepository:EnqueueGroup(ticket)
	if not enqueued then
		self._partyService:UnqueueGroup(player)
		return false, nil, enqueueReason or "QueuePersistenceFailed"
	end
	self._wakeRequested = true
	return true, { GroupId = ticket.GroupId, MapId = ticket.MapId, QueueStatus = "Queued" }, nil
end

function QueueService:UnqueueGroup(player: any)
	if self._destroyed then return false, nil, "ServiceUnavailable" end
	local lobbyId = self._lobbyService:GetPlayerLobbyId(player)
	if lobbyId == nil then return false, nil, "NotInLobby" end
	local partyGroups = self._partyService:GetQueuedGroups(lobbyId)
	local ticket = nil
	for _, group in ipairs(partyGroups or {}) do
		for _, member in ipairs(group.Members or {}) do
			if member.UserId == player.UserId then ticket = group break end
		end
		if ticket ~= nil then break end
	end
	if ticket == nil then return false, nil, "NotQueued" end

	local state, readReason = self._queueRepository:Read()
	if state == nil then return false, nil, readReason or "QueueReadFailed" end
	for _, reservation in pairs(state.Reservations or {}) do
		if isActiveReservation(reservation) then
			for _, selected in ipairs(reservation.SelectedGroups or {}) do
				if selected.GroupId == ticket.GroupId then return false, nil, "QueueTransitionInProgress" end
			end
		end
	end

	local unqueued, _, unqueueReason = self._partyService:UnqueueGroup(player)
	if not unqueued then return false, nil, unqueueReason or "PartyUnqueueRejected" end

	local removed = false
	for _, group in ipairs(self._queueRepository:GetQueuedGroups() or {}) do
		if group.GroupId == ticket.GroupId then
			removed = self._queueRepository:RemoveQueuedGroup(ticket.GroupId, group.LobbyRevision)
			break
		end
	end
	if not removed then
		for _, formingMatch in ipairs(self._queueRepository:GetFormingMatches() or {}) do
			if findByGroupId(formingMatch.Groups, ticket.GroupId) ~= nil then
				removed = self._queueRepository:RemoveGroupFromFormingMatchByRevision(
					formingMatch.MatchId, formingMatch.Revision, self:_newId(), ticket.GroupId
				)
				break
			end
		end
	end
	if not removed then
		-- The party is already unqueued. If reservation won a concurrent CAS,
		-- its source lock will fail and the durable abort/unlock path will remove
		-- the stale Q_GLOBAL group without requeueing it.
		self:_log("UnqueueRequiresReconciliation", ticket.GroupId)
	end
	self._wakeRequested = true
	return true, { GroupId = ticket.GroupId, QueueStatus = "Unqueued", ReconciliationPending = not removed }, nil
end

function QueueService:_handleMessage(topic: string, data: any)
	if typeof(data) ~= "table" or self._destroyed then return end
	if PerformanceDiagnostics.Enabled then
		PerformanceDiagnostics.Increment("MatchmakingQueue.MessagesReceived")
	end
	if topic == LOCK_TOPIC then
		self:_handleLockGroup(data)
	elseif topic == LOCK_FAILURE_TOPIC then
		self:_handleLockFailure(data)
	elseif topic == UNLOCK_TOPIC then
		self:_handleUnlock(data)
	elseif topic == DISPATCH_TOPIC then
		self:_handleDispatch(data)
	end
end

function QueueService:RunWorkerOnce()
	if not PerformanceDiagnostics.Enabled then
		return self:_runWorkerOnce()
	end
	return PerformanceDiagnostics.Measure("MatchmakingQueue.RunWorkerOnce", function()
		return self:_runWorkerOnce()
	end)
end

function QueueService:_runWorkerOnce()
	if self._destroyed then return false, "ServiceDestroyed" end
	if PerformanceDiagnostics.Enabled then
		PerformanceDiagnostics.Increment("MatchmakingQueue.WorkerPasses")
	end
	local now = self._clock()
	if not self._isLeader or self._fence == nil or now >= self._leaseRenewAt or now >= self._leaseUntil then
		local acquired, lease, leaseReason = self._queueRepository:AcquireWorkerLease(
			self._workerId, WORKER_LEASE_SECONDS
		)
		if not acquired or lease == nil then
			if PerformanceDiagnostics.Enabled then
				PerformanceDiagnostics.Increment("MatchmakingQueue.WorkerLeaseAcquireFailures")
			end
			self._isLeader = false
			self._fence = nil
			self._leaseUntil = 0
			return false, leaseReason or "LeaseHeld"
		end
		self._isLeader = true
		if PerformanceDiagnostics.Enabled then
			PerformanceDiagnostics.Increment("MatchmakingQueue.WorkerLeaseAcquisitions")
		end
		self._fence = lease.Fence
		self._leaseUntil = lease.LeaseUntil
		self._leaseRenewAt = now + WORKER_LEASE_RENEW_SECONDS
	end

	if PerformanceDiagnostics.Enabled then
		PerformanceDiagnostics.Measure("MatchmakingQueue.AllocateGroups", function() self:_allocateQueuedGroups() end)
		PerformanceDiagnostics.Measure("MatchmakingQueue.BeginReservations", function() self:_beginFormingReservations() end)
		PerformanceDiagnostics.Measure("MatchmakingQueue.ProcessLockRequests", function() self:_processPendingLockRequests() end)
		PerformanceDiagnostics.Measure("MatchmakingQueue.AbortTimedOutReservations", function() self:_abortTimedOutReservations() end)
		PerformanceDiagnostics.Measure("MatchmakingQueue.ProcessReadyReservations", function() self:_processReadyReservations() end)
		PerformanceDiagnostics.Measure("MatchmakingQueue.ProcessUnlocks", function() self:_processPendingUnlocks() end)
		PerformanceDiagnostics.Measure("MatchmakingQueue.ProcessDispatches", function() self:_processPendingDispatches() end)
		PerformanceDiagnostics.Measure("MatchmakingQueue.ReconcileCommitted", function() self:_reconcileCommittedReservations() end)
	else
		self:_allocateQueuedGroups()
		self:_beginFormingReservations()
		self:_processPendingLockRequests()
		self:_abortTimedOutReservations()
		self:_processReadyReservations()
		self:_processPendingUnlocks()
		self:_processPendingDispatches()
		self:_reconcileCommittedReservations()
	end
	return true, nil
end

function QueueService:_allocateQueuedGroups()
	local queued = self._queueRepository:GetQueuedGroups()
	if typeof(queued) ~= "table" or #queued == 0 then return end
	local forming = self._queueRepository:GetFormingMatches() or {}
	if PerformanceDiagnostics.Enabled then
		PerformanceDiagnostics.Increment("MatchmakingQueue.QueuedGroupsObserved", #queued)
		PerformanceDiagnostics.Increment("MatchmakingQueue.FormingMatchesObserved", #forming)
	end
	local queuedByMap, formingByMap, formingById = {}, {}, {}

	for _, group in ipairs(queued) do
		if self._mapCatalog.IsRuntimeReady(group.MapId) then
			queuedByMap[group.MapId] = queuedByMap[group.MapId] or {}
			table.insert(queuedByMap[group.MapId], {
				GroupId = group.GroupId,
				QueuedAt = group.QueuedAt,
				UserIds = userIdsFromMembers(group.Members),
			})
		end
	end
	for _, match in ipairs(forming) do
		if match.State == "Forming" and self._mapCatalog.IsRuntimeReady(match.MapId) then
			local plannerGroups = {}
			for _, group in ipairs(match.Groups or {}) do
				table.insert(plannerGroups, {
					GroupId = group.GroupId,
					QueuedAt = group.QueuedAt,
					UserIds = userIdsFromMembers(group.Members),
				})
			end
			formingByMap[match.MapId] = formingByMap[match.MapId] or {}
			table.insert(formingByMap[match.MapId], {
				MatchId = match.MatchId,
				State = "Forming",
				Capacity = match.Capacity or self._config.MatchMaximumPlayers,
				UserIds = table.clone(match.UserIds or {}),
				Groups = plannerGroups,
			})
			formingById[match.MatchId] = match
		end
	end

	local mapIds = {}
	for mapId in pairs(queuedByMap) do table.insert(mapIds, mapId) end
	table.sort(mapIds)
	if PerformanceDiagnostics.Enabled then
		PerformanceDiagnostics.Increment("MatchmakingQueue.MapAllocationPasses", #mapIds)
	end
	for _, mapId in ipairs(mapIds) do
		local mapGroups = queuedByMap[mapId]
		local ok, plan, reason = self._allocator.Plan(
			mapGroups, formingByMap[mapId] or {}, self._config.MatchMaximumPlayers
		)
		if not ok or typeof(plan) ~= "table" then
			self:_log("AllocationPlanRejected", mapId .. ":" .. tostring(reason))
			continue
		end
		for _, assignment in ipairs(plan.ExistingMatchAssignments or {}) do
			local formingMatch = formingById[assignment.MatchId]
			if formingMatch ~= nil then
				local groupIds = {}
				for _, group in ipairs(assignment.AddedGroups or {}) do table.insert(groupIds, group.GroupId) end
				if #groupIds > 0 then
					local appended, _, appendReason = self._queueRepository:AppendGroupsToFormingMatch(
						self._workerId, self._fence, formingMatch.MatchId, formingMatch.Revision,
						self:_newId(), groupIds
					)
					if not appended then self:_log("FormingMatchAppendDeferred", tostring(appendReason)) end
				end
			end
		end
		for _, newPlan in ipairs(plan.NewMatchPlans or {}) do
			if #newPlan.GroupIds > 0 then
				local created, _, createReason = self._queueRepository:CreateFormingMatch(
					self._workerId, self._fence, {
						MatchId = self:_newId(),
						MapId = mapId,
						OperationId = self:_newId(),
						GroupIds = newPlan.GroupIds,
					}
				)
				if not created then self:_log("FormingMatchCreateDeferred", tostring(createReason)) end
			end
		end
	end
end

function QueueService:_beginFormingReservations()
	local forming = self._queueRepository:GetFormingMatches() or {}
	local now = self._clock()
	for _, match in ipairs(forming) do
		if self._mapCatalog.IsRuntimeReady(match.MapId) then
			local ok, policy, reason = self._policy.BuildRoster(
				match.Groups, match.MapId, now, self._config
			)
			if ok and policy ~= nil and policy.Launch == true then
				local begun, _, beginReason = self._queueRepository:BeginFormingMatchReservation(
					self._workerId, self._fence, match.MatchId, match.Revision, self:_newId()
				)
				if not begun then self:_log("FormingMatchReservationDeferred", tostring(beginReason)) end
			elseif not ok then
				self:_log("MatchmakingPolicyRejected", tostring(reason))
			end
		end
	end
end

function QueueService:_processPendingLockRequests()
	local requests, reason = self._queueRepository:GetPendingLockRequests(self._workerId, self._fence)
	if typeof(requests) ~= "table" then
		if reason ~= nil then self:_log("LockRequestReadFailed", tostring(reason)) end
		return
	end
	local state = self._queueRepository:Read()
	if state == nil then return end
	if PerformanceDiagnostics.Enabled then
		PerformanceDiagnostics.Increment("MatchmakingQueue.PendingLockRequestsObserved", #requests)
	end
	for _, request in ipairs(requests) do
		local reservation = state.Reservations[request.ReservationId]
		local group = reservation and findByGroupId(reservation.SelectedGroups, request.GroupId) or nil
		if group ~= nil then
			local message = {
				WorkerId = self._workerId,
				Fence = self._fence,
				ReservationId = request.ReservationId,
				MatchId = request.MatchId,
				Group = group,
			}
			if group.SourceJobId == self._jobId then
				self:_handleLockGroup(message)
			else
				self:_publish(LOCK_TOPIC, message)
			end
		end
	end
end

function QueueService:_handleLockGroup(message: any)
	local group = message.Group
	if typeof(group) ~= "table" or group.SourceJobId ~= self._jobId
		or group.SourcePlaceId ~= self._placeId
		or typeof(message.WorkerId) ~= "string" or typeof(message.Fence) ~= "number" then return false end
	local locked, lock, lockReason = self._partyService:LockQueueGroup(
		group.GroupId, message.ReservationId, group.LobbyRevision, group.GroupRevision, group.GroupGeneration
	)
	if not locked or typeof(lock) ~= "table" then
		self:_publish(LOCK_FAILURE_TOPIC, {
			WorkerId = message.WorkerId, Fence = message.Fence,
			ReservationId = message.ReservationId, GroupId = group.GroupId,
			Reason = lockReason or "PartyGroupLockRejected",
		})
		return false
	end
	local members = cloneMembers(lock.Members)
	for _, member in ipairs(members) do member.Ready = true end
	local ack = {
		SourceJobId = lock.SourceJobId or group.SourceJobId,
		StartToken = lock.StartToken,
		ExpectedLobbyRevision = lock.ExpectedLobbyRevision or group.LobbyRevision,
		LockedLobbyRevision = lock.LockedLobbyRevision,
		ExpectedGroupRevision = lock.ExpectedGroupRevision or group.GroupRevision,
		LockedGroupRevision = lock.LockedGroupRevision,
		GroupGeneration = lock.GroupGeneration,
		Members = members,
	}
	local acknowledged, ackReason = self._queueRepository:AcknowledgeGroupLock(
		message.WorkerId, message.Fence, message.ReservationId, group.GroupId, ack
	)
	if not acknowledged then
		local state = self._queueRepository:Read()
		local lease = state and state.WorkerLease
		if lease == nil or lease.OwnerId ~= message.WorkerId or lease.Fence ~= message.Fence or lease.LeaseUntil <= self._clock() then
			return false -- a new leader will replay the idempotent lock request
		end
		self:_publish(LOCK_FAILURE_TOPIC, {
			WorkerId = message.WorkerId, Fence = message.Fence,
			ReservationId = message.ReservationId, GroupId = group.GroupId,
			Reason = ackReason or "GroupLockAcknowledgementRejected",
		})
		return false
	end
	return true
end

function QueueService:_handleLockFailure(message: any)
	if not self._isLeader or message.WorkerId ~= self._workerId or message.Fence ~= self._fence then return false end
	local aborted, _, reason = self._queueRepository:AbortReservation(
		self._workerId, self._fence, message.ReservationId, message.Reason or "GroupLockFailed"
	)
	if not aborted then self:_log("ReservationAbortDeferred", tostring(reason)) end
	return aborted
end

function QueueService:_abortTimedOutReservations()
	local state = self._queueRepository:Read()
	if state == nil then return end
	local now = self._clock()
	for reservationId, reservation in pairs(state.Reservations or {}) do
		if reservation.State == "Reserving"
			and countEntries(reservation.LockAcks) < #reservation.SelectedGroups
			and now - reservation.CreatedAt >= LOCK_ACK_TIMEOUT_SECONDS then
			local aborted, _, reason = self._queueRepository:AbortReservation(
				self._workerId, self._fence, reservationId, "SourceGroupLockTimeout"
			)
			if not aborted then self:_log("ReservationTimeoutAbortDeferred", tostring(reason)) end
		end
	end
end

function QueueService:_processReadyReservations()
	local reservations, reason = self._queueRepository:GetReadyReservations(self._workerId, self._fence)
	if typeof(reservations) ~= "table" then
		if reason ~= nil then self:_log("ReadyReservationReadFailed", tostring(reason)) end
		return
	end
	if PerformanceDiagnostics.Enabled then
		PerformanceDiagnostics.Increment("MatchmakingQueue.ReadyReservationsObserved", #reservations)
	end
	for _, reservation in ipairs(reservations) do
		local policyOk, policy, policyReason = self._policy.BuildRoster(
			reservation.SelectedGroups, reservation.MapId, self._clock(), self._config
		)
		if not policyOk or policy == nil or policy.Launch ~= true then
			self._queueRepository:AbortReservation(
				self._workerId, self._fence, reservation.ReservationId, "PolicyNoLongerLaunchable"
			)
			self:_log("ReadyReservationPolicyRejected", tostring(policyReason))
			continue
		end
		local compositeGroups = {}
		local completeLocks = true
		for _, selected in ipairs(policy.SelectedGroups) do
			local ack = reservation.LockAcks[selected.GroupId]
			if ack == nil then completeLocks = false break end
			local members = cloneMembers(ack.Members)
			for _, member in ipairs(members) do member.Ready = true end
			table.insert(compositeGroups, {
				GroupId = selected.GroupId,
				GroupKind = selected.GroupKind,
				GroupGeneration = ack.GroupGeneration,
				RoleEligibility = selected.RoleEligibility,
				LobbyId = selected.LobbyId,
				MapId = selected.MapId,
				ExpectedLobbyRevision = ack.ExpectedLobbyRevision,
				LockedLobbyRevision = ack.LockedLobbyRevision,
				ExpectedGroupRevision = ack.ExpectedGroupRevision,
				LockedGroupRevision = ack.LockedGroupRevision,
				ReservationId = reservation.ReservationId,
				StartToken = ack.StartToken,
				SourceJobId = ack.SourceJobId,
				SourcePlaceId = selected.SourcePlaceId,
				UserIds = userIdsFromMembers(members),
				Members = members,
			})
		end
		if not completeLocks or #compositeGroups ~= #reservation.SelectedGroups then
			self:_log("ReadyReservationLockSetMismatch", reservation.ReservationId)
			continue
		end
		local prepared, compositeRecord, prepareReason = self._matchBackend:PrepareCompositeMatch(
			reservation.MatchId, {
				AllocationId = reservation.ReservationId,
				ReservationId = reservation.ReservationId,
				MapId = reservation.MapId,
				MaximumPlayers = self._config.MatchMaximumPlayers,
				Groups = compositeGroups,
			}
		)
		if not prepared or compositeRecord == nil then
			if TERMINAL_PREPARE_ERRORS[prepareReason] then
				self._queueRepository:AbortReservation(
					self._workerId, self._fence, reservation.ReservationId, prepareReason
				)
			else
				self:_log("CompositeMatchPrepareDeferred", tostring(prepareReason))
			end
			continue
		end
		local committed, _, commitReason = self._queueRepository:CommitFormingMatchReservation(
			self._workerId, self._fence, reservation.ReservationId, policy.Roster,
			compositeRecord.RecordRevision, compositeRecord.ReservedServerId
		)
		if not committed then
			local state = self._queueRepository:Read()
			local current = state and state.Reservations[reservation.ReservationId]
			if current == nil or current.State ~= "Committed"
				or current.CompositeRecordRevision ~= compositeRecord.RecordRevision
				or current.ReservedServerId ~= compositeRecord.ReservedServerId then
				if commitReason == "ReservationNotReadyOrInvalidRoster" then
					self._queueRepository:AbortReservation(
						self._workerId, self._fence, reservation.ReservationId, "InvalidCommittedRoster"
					)
				else
					self:_log("CompositeReservationCommitDeferred", tostring(commitReason))
				end
			end
		end
	end
end

function QueueService:_processPendingUnlocks()
	local unlocks = self._queueRepository:GetPendingUnlocks()
	if typeof(unlocks) ~= "table" then return end
	for _, item in ipairs(unlocks) do
		local message = { Unlock = item }
		if item.SourceJobId == self._jobId then
			self:_handleUnlock(message)
		else
			self:_publish(UNLOCK_TOPIC, message)
		end
	end
end

function QueueService:_handleUnlock(message: any)
	local item = message.Unlock
	if typeof(item) ~= "table" or item.SourceJobId ~= self._jobId or item.SourcePlaceId ~= nil and item.SourcePlaceId ~= self._placeId then
		return false
	end
	local startToken = item.StartToken or ""
	local released, result, releaseReason = self._partyService:ReleaseQueueGroup(
		item.GroupId, item.ReservationId, startToken,
		item.ExpectedLobbyRevision, item.ExpectedGroupRevision, item.GroupGeneration
	)
	if not released or typeof(result) ~= "table" then
		self:_log("PartyGroupUnlockDeferred", tostring(releaseReason))
		return false
	end
	local acknowledged, ackReason = self._queueRepository:AcknowledgeUnlock(
		self._jobId, item.UnlockId, startToken,
		result.UnlockedLobbyRevision, result.UnlockedGroupRevision,
		result.UnlockedGroupGeneration, result.ShouldRequeue == true
	)
	if not acknowledged then self:_log("UnlockAcknowledgementDeferred", tostring(ackReason)) end
	return acknowledged
end

function QueueService:_processPendingDispatches()
	local dispatches, reason = self._queueRepository:GetPendingDispatches(self._workerId, self._fence)
	if typeof(dispatches) ~= "table" then
		if reason ~= nil then self:_log("DispatchOutboxReadFailed", tostring(reason)) end
		return
	end
	for _, item in ipairs(dispatches) do
		local message = {
			WorkerId = self._workerId,
			Fence = self._fence,
			OutboxId = item.OutboxId,
			AttemptId = self:_newId(),
			TransferId = self:_newId(),
		}
		if item.SourceJobId == self._jobId then
			self:_handleDispatch(message)
		else
			self:_publish(DISPATCH_TOPIC, message)
		end
	end
end

function QueueService:_handleDispatch(message: any)
	if typeof(message.WorkerId) ~= "string" or typeof(message.Fence) ~= "number"
		or typeof(message.OutboxId) ~= "string" or typeof(message.AttemptId) ~= "string"
		or typeof(message.TransferId) ~= "string" then return false end
	local claimed, item = self._queueRepository:ClaimDispatch(
		message.WorkerId, message.Fence, message.OutboxId, message.AttemptId, DISPATCH_LEASE_SECONDS
	)
	if not claimed or item == nil then
		local state = self._queueRepository:Read()
		local existing = state and findOutbox(state, message.OutboxId) or nil
		if existing ~= nil and existing.State == "Completed" then return true end
		local lease = state and state.WorkerLease
		if lease == nil or lease.OwnerId ~= message.WorkerId or lease.Fence ~= message.Fence
			or lease.LeaseUntil <= self._clock()
			or existing == nil or existing.State ~= "Dispatching"
			or existing.AttemptId ~= message.AttemptId or existing.WorkerFence ~= message.Fence
			or (existing.LeaseUntil or 0) <= self._clock() then
			return false
		end
		item = existing
	end
	if item.SourceJobId ~= self._jobId or item.SourcePlaceId ~= self._placeId then return false end
	local launched, outcome = self._matchCoordinator:BeginCompositeTransfer(item.MatchId, item)
	if not launched then
		self:_log("GroupDispatchDeferred", item.MatchId .. ":" .. item.GroupId .. ":" .. tostring(outcome))
		return false
	end
	local acknowledged, ackReason = self._queueRepository:AcknowledgeDispatch(
		self._jobId, item.OutboxId, message.AttemptId, message.TransferId
	)
	if not acknowledged then self:_log("DispatchAcknowledgementDeferred", tostring(ackReason)) end
	return acknowledged
end

function QueueService:_reconcileCommittedReservations()
	local now = self._clock()
	if now - self._lastReconcileAt < COMPOSITE_RECONCILE_INTERVAL_SECONDS then return end
	self._lastReconcileAt = now
	local state = self._queueRepository:Read()
	if state == nil then return end
	for _, reservation in pairs(state.Reservations or {}) do
		if reservation.State == "Committed" or reservation.State == "Dispatched" then
			local status, summary, reason = self._matchBackend:ReconcileCompositeTransfer(reservation.MatchId)
			if status == "Invalid" then
				self:_log("CompositeTransferInvalid", reservation.MatchId .. ":" .. tostring(reason))
			elseif status == "Pending" and reason ~= nil then
				self:_log("CompositeTransferReconcileDeferred", reservation.MatchId .. ":" .. tostring(reason))
			end
		end
	end
end

return table.freeze(QueueService)
