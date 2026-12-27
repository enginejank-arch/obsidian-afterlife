--!strict
-- RUINED_SEASON | MatchmakingQueueWorker
-- Durable per-map queue scanner. DataStore leases fence every worker mutation;
-- MessagingService is only a wake-up transport, never the source of truth.

local MatchmakingPolicy = if script ~= nil then require(script.Parent.MatchmakingPolicy) else require("./MatchmakingPolicy")

local Worker = {}
Worker.__index = Worker

local function validString(value: any, maximum: number): boolean
	return typeof(value) == "string" and #value > 0 and #value <= maximum
end

local function dispatchTopic(sourceServerId: string): string
	return "RS_MQ_D_" .. sourceServerId
end

function Worker.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.Repository ~= nil, "RepositoryRequired")
	assert(dependencies.RoleService ~= nil, "RoleServiceRequired")
	assert(dependencies.Players ~= nil, "PlayersRequired")
	assert(dependencies.MessagingService ~= nil, "MessagingServiceRequired")
	assert(dependencies.HttpService ~= nil, "HttpServiceRequired")
	assert(typeof(dependencies.Config) == "table", "ConfigRequired")
	assert(validString(dependencies.WorkerId, 96), "WorkerIdRequired")
	assert(typeof(dependencies.QueueIds) == "table" and #dependencies.QueueIds > 0, "QueueIdsRequired")
	local self = setmetatable({}, Worker)
	self._repository = dependencies.Repository
	self._roles = dependencies.RoleService
	self._players = dependencies.Players
	self._messaging = dependencies.MessagingService
	self._http = dependencies.HttpService
	self._config = dependencies.Config
	self._workerId = dependencies.WorkerId
	self._queueIds = table.clone(dependencies.QueueIds)
	self._clock = dependencies.Clock or os.time
	self._interval = dependencies.IntervalSeconds or 5
	self._leaseSeconds = dependencies.LeaseSeconds or 30
	self._logger = dependencies.Logger
	self._destroyed = false
	self._running = false
	assert(typeof(self._clock) == "function", "InvalidClock")
	assert(self._interval >= 1 and self._interval % 1 == 0, "InvalidWorkerInterval")
	assert(self._leaseSeconds >= 10 and self._leaseSeconds % 1 == 0, "InvalidWorkerLease")
	return self
end

function Worker:_log(eventName: string, details: any?)
	if typeof(self._logger) == "function" then
		pcall(self._logger, eventName, details)
	end
end

function Worker:_ensureReservationDestination(queueId: string, fence: number, reservation: any)
	if validString(reservation.ReservedServerId, 96)
		and reservation.PlaceId == self._config.MatchPlaceId then
		return true, reservation, nil
	end
	local proposed = {
		ReservedServerId = self._http:GenerateGUID(false),
		PlaceId = self._config.MatchPlaceId,
	}
	local saved, destination, reason = self._repository:SetReservationDestination(
		queueId,
		self._workerId,
		fence,
		reservation.ReservationId,
		proposed
	)
	if saved then return true, destination, nil end
	local latest = self._repository:GetReservation(queueId, reservation.ReservationId)
	if latest ~= nil and validString(latest.ReservedServerId, 96)
		and latest.PlaceId == self._config.MatchPlaceId then
		return true, latest, nil
	end
	return false, nil, reason or "ReservationDestinationPending"
end

function Worker:_reserveReadyRoster(queueId: string, fence: number, state: any)
	if #state.Tickets == 0 then return true, nil end
	local packedOk, packed, packedReason = MatchmakingPolicy.BuildRoster(
		state.Tickets,
		state.CohortStartedAt,
		self._clock(),
		self._config
	)
	if not packedOk then return false, packedReason end
	if packed == nil or not packed.Launch then return true, nil end
	if #packed.SelectedTickets == 0 or #packed.Roster < self._config.MinimumPlayers then
		return false, "InvalidPackedRoster"
	end

	-- The first selected ticket uniquely anchors a deterministic reservation.
	-- If a worker crashes after role-history commit but before queue commit, the
	-- next fenced owner repeats the same idempotent role-selection operation.
	local anchor = packed.SelectedTickets[1].TicketId
	local reservationId = "R_" .. anchor
	local matchId = "M_" .. anchor
	local userIds = table.clone(packed.RosterUserIds)
	local waitingSince = {}
	for _, member in ipairs(packed.Roster) do waitingSince[member.UserId] = member.JoinedAt end
	local threatUserId, threatRole, roleReason = self._roles:SelectThreatUserId(
		userIds,
		queueId,
		matchId,
		waitingSince
	)
	if threatUserId == nil then return false, roleReason or "RoleSelectionPending" end

	local roleAssignments = {}
	for _, userId in ipairs(userIds) do
		roleAssignments[tostring(userId)] = {
			Role = if userId == threatUserId then "Threat" else "Survivor",
			ThreatRole = if userId == threatUserId then threatRole else nil,
		}
	end
	local selectedTicketIds = {}
	for _, ticket in ipairs(packed.SelectedTickets) do table.insert(selectedTicketIds, ticket.TicketId) end
	local committed, reservation, commitReason = self._repository:CommitReservation(
		queueId,
		self._workerId,
		fence,
		{
			ReservationId = reservationId,
			MatchId = matchId,
			MapId = queueId,
			SelectedTicketIds = selectedTicketIds,
			Roster = packed.Roster,
			RoleAssignments = roleAssignments,
		}
	)
	if not committed then return false, commitReason or "ReservationCommitPending" end
	local destinationOk, destination, destinationReason = self:_ensureReservationDestination(
		queueId,
		fence,
		reservation
	)
	if not destinationOk then return false, destinationReason end
	return true, destination
end

function Worker:_recoverSourceServers(queueId: string, fence: number)
	local dispatches, readReason = self._repository:GetPendingDispatches(queueId)
	if dispatches == nil then return false, readReason or "OutboxReadPending" end
	for _, item in ipairs(dispatches) do
		if item.SourceServerId ~= self._workerId and not self._destroyed then
			local reservation = self._repository:GetReservation(queueId, item.ReservationId)
			if reservation ~= nil then
				local pendingPlayers = {}
				local allPresent = true
				for _, userId in ipairs(item.UserIds) do
					if reservation.Arrivals[tostring(userId)] ~= true then
						local player = self._players:GetPlayerByUserId(userId)
						if player == nil or player.Parent ~= self._players then
							allPresent = false
							break
						end
						table.insert(pendingPlayers, player)
					end
				end
				if allPresent and #pendingPlayers > 0 then
					local rebound, rebindReason = self._repository:RebindDispatchSource(
						queueId,
						self._workerId,
						fence,
						item.OutboxId,
						item.SourceServerId,
						self._workerId
					)
					if rebound then
						self:_log("QueueDispatchSourceRebound", {
							QueueId = queueId,
							OutboxId = item.OutboxId,
							PreviousSourceServerId = item.SourceServerId,
							NewSourceServerId = self._workerId,
						})
					elseif rebindReason ~= "DispatchRebindNotAllowed" then
						self:_log("QueueDispatchSourceRebindPending", { QueueId = queueId, OutboxId = item.OutboxId, Reason = rebindReason })
					end
				end
			end
		end
	end
	return true, nil
end

function Worker:_publishPendingDispatches(queueId: string, fence: number)
	local dispatches, readReason = self._repository:GetPendingDispatches(queueId)
	if dispatches == nil then return false, readReason or "OutboxReadPending" end
	for _, item in ipairs(dispatches) do
		if self._destroyed then return false, "WorkerStopping" end
		local renewed, renewReason = self._repository:RenewWorkerLease(
			queueId,
			self._workerId,
			fence,
			self._leaseSeconds
		)
		if not renewed then return false, renewReason or "WorkerFenceLost" end
		local attemptId = self._http:GenerateGUID(false)
		local claimed, claim, claimReason = self._repository:ClaimDispatch(
			queueId,
			self._workerId,
			fence,
			item.OutboxId,
			attemptId
		)
		if claimed then
			local payload = {
				QueueId = queueId,
				OutboxId = claim.OutboxId,
				AttemptId = claim.AttemptId,
				ReservationId = claim.ReservationId,
				MatchId = claim.MatchId,
				TicketId = claim.TicketId,
				SourceServerId = claim.SourceServerId,
			}
			local publishOk, publishError = pcall(function()
				self._messaging:PublishAsync(dispatchTopic(claim.SourceServerId), payload)
			end)
			if not publishOk then
				self:_log("QueueDispatchPublishPending", {
					QueueId = queueId,
					OutboxId = claim.OutboxId,
					Error = tostring(publishError),
				})
			end
		elseif claimReason ~= "DispatchNotClaimable" then
			self:_log("QueueDispatchClaimPending", { QueueId = queueId, OutboxId = item.OutboxId, Reason = claimReason })
		end
	end
	return true, nil
end

function Worker:ProcessQueue(queueId: string)
	if self._destroyed then return false, "WorkerUnavailable" end
	local acquired, lease, leaseReason = self._repository:AcquireWorkerLease(
		queueId,
		self._workerId,
		self._leaseSeconds
	)
	if not acquired then
		if leaseReason ~= "LeaseHeld" then self:_log("QueueLeasePending", { QueueId = queueId, Reason = leaseReason }) end
		return false, leaseReason or "LeaseHeld"
	end
	local state, readReason = self._repository:Read(queueId)
	if state == nil then return false, readReason or "QueueReadPending" end
	-- Recover a crash after the roster reservation committed but before its
	-- reserved-server destination was attached.
	for _, reservation in pairs(state.Reservations) do
		if reservation.State == "Reserved" then
			local destinationOk, _, destinationReason = self:_ensureReservationDestination(
				queueId,
				lease.Fence,
				reservation
			)
			if not destinationOk then
				self:_log("QueueDestinationRecoveryPending", { QueueId = queueId, ReservationId = reservation.ReservationId, Reason = destinationReason })
			end
		end
	end
	local reserved, reserveReason = self:_reserveReadyRoster(queueId, lease.Fence, state)
	if not reserved then
		self:_log("QueueReservationPending", { QueueId = queueId, Reason = reserveReason })
	end
	local recovered, recoveryReason = self:_recoverSourceServers(queueId, lease.Fence)
	if not recovered then self:_log("QueueSourceRecoveryPending", { QueueId = queueId, Reason = recoveryReason }) end
	local dispatched, dispatchReason = self:_publishPendingDispatches(queueId, lease.Fence)
	if not dispatched then return false, dispatchReason end
	return reserved, reserveReason
end

function Worker:ProcessOnce()
	if self._destroyed then return false, "WorkerUnavailable" end
	local allSucceeded = true
	for _, queueId in ipairs(self._queueIds) do
		local ok = self:ProcessQueue(queueId)
		if not ok then allSucceeded = false end
	end
	return allSucceeded, nil
end

function Worker:Start()
	if self._destroyed then return false, "WorkerUnavailable" end
	if self._running then return false, "AlreadyStarted" end
	self._running = true
	task.spawn(function()
		while self._running and not self._destroyed do
			local ok, reason = pcall(function() self:ProcessOnce() end)
			if not ok then self:_log("QueueWorkerCycleFailed", tostring(reason)) end
			task.wait(self._interval)
		end
	end)
	return true, nil
end

function Worker:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	self._running = false
	return true
end

return Worker
