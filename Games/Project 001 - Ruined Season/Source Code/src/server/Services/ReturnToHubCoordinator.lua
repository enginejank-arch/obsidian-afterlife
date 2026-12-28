--!strict
-- RUINED SEASON | ReturnToHubCoordinator
-- Coordinates per-player return obligations; transport and destination policy are injected.
-- This module never calls TeleportService and never chooses a fallback destination.

local Coordinator = {}
Coordinator.__index = Coordinator

local function nonEmpty(value: any): boolean
	return typeof(value) == "string" and value ~= ""
end

local function isPositiveInteger(value: any): boolean
	return typeof(value) == "number" and value == value and value > 0
		and value ~= math.huge and value ~= -math.huge and value % 1 == 0
end

function Coordinator.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.Repository ~= nil, "MatchResultsRepositoryRequired")
	assert(dependencies.Players ~= nil, "PlayersRequired")
	assert(dependencies.HttpService ~= nil, "HttpServiceRequired")
	assert(dependencies.DestinationPolicy ~= nil, "ReturnDestinationPolicyRequired")
	assert(nonEmpty(dependencies.DestinationPolicy.Version), "ReturnDestinationPolicyVersionRequired")
	assert(dependencies.DestinationPolicy.Deterministic == true, "ReturnDestinationPolicyMustBeDeterministic")
	assert(typeof(dependencies.DestinationPolicy.ResolveDestination) == "function", "ReturnDestinationResolverRequired")
	assert(dependencies.TransferBackend ~= nil, "ReturnTransferBackendRequired")
	assert(typeof(dependencies.TransferBackend.LaunchReturn) == "function", "ReturnTransferLaunchRequired")
	assert(typeof(dependencies.TransferBackend.ReconcileReturnAttempt) == "function", "ReturnTransferReconciliationRequired")
	assert(typeof(dependencies.ScheduleRetry) == "function", "ReturnRetrySchedulerRequired")

	local self = setmetatable({
		_repository = dependencies.Repository,
		_players = dependencies.Players,
		_http = dependencies.HttpService,
		_policy = dependencies.DestinationPolicy,
		_backend = dependencies.TransferBackend,
		_scheduleRetry = dependencies.ScheduleRetry,
		_retryAttempts = {},
		_retryScheduled = {},
		_matchRecords = {},
		_completed = {},
		_destroyed = false,
	}, Coordinator)
	self.ReturnCompleted = Instance.new("BindableEvent")
	self.ReturnReady = Instance.new("BindableEvent")
	return self
end

function Coordinator:_read(matchId: string)
	local status, aggregate, reason = self._repository:GetResult(matchId)
	if status ~= "Found" or aggregate == nil then return nil, status, reason end
	if aggregate.Result == nil or aggregate.Result.MatchId ~= matchId
		or typeof(aggregate.Result.Participants) ~= "table" then
		return nil, "RecoveryRequired", "InvalidReturnResult"
	end
	return aggregate, "Found", nil
end

function Coordinator:_resolveDestination(matchRecord: any, participant: any, aggregate: any)
	local ok, destination, reason = pcall(function()
		return self._policy:ResolveDestination(matchRecord, participant, aggregate)
	end)
	if not ok or typeof(destination) ~= "table" or destination.Approved ~= true
		or destination.PolicyVersion ~= self._policy.Version
		or not isPositiveInteger(destination.DestinationPlaceId) then
		return nil, reason or "ReturnDestinationNotApproved"
	end
	return destination, nil
end


function Coordinator:_recordFailure(matchId: string, userId: number, attemptId: string, failureClass: string, expectedRevision: number)
	local status = self._repository:RecordReturnFailure(matchId, userId, attemptId, failureClass, expectedRevision)
	if status == "Failed" then return "RecoveryRequired", failureClass end
	if status == "RetryEligible" then return "Pending", failureClass end
	local readStatus, current = self._repository:GetResult(matchId)
	local entry = if readStatus == "Found" and current ~= nil then current.ReturnLedger[tostring(userId)] else nil
	if entry ~= nil and entry.State == "Failed" then return "RecoveryRequired", failureClass end
	return "Pending", "ReturnFailurePersistencePending"
end

function Coordinator:_dispatch(matchRecord: any, aggregate: any, participant: any)
	local userId = participant.UserId
	local entry = aggregate.ReturnLedger and aggregate.ReturnLedger[tostring(userId)]
	if entry == nil then return "RecoveryRequired", "ReturnObligationMissing" end
	if entry.State == "Completed" then return "Completed", nil end
	if entry.State == "Failed" or entry.State == "RecoveryRequired" then return entry.State, entry.LastFailureClass end
	if entry.State == "Claimed" then
		local statusOk, attemptStatus, attemptSnapshot = pcall(function()
			return self._backend:GetAttemptStatus(entry.ReturnId, entry.ReturnAttemptId)
		end)
		if statusOk and attemptStatus == "Found" and attemptSnapshot ~= nil
			and attemptSnapshot.State == "LaunchFailed" and nonEmpty(attemptSnapshot.FailureClass) then
			return self:_recordFailure(aggregate.Result.MatchId, userId, entry.ReturnAttemptId,
				attemptSnapshot.FailureClass, aggregate.RecordRevision)
		end
		-- TeleportRequested, LaunchUnknown, NotFound after process restart, and
		-- unavailable status all remain claimed. Never relaunch on ambiguity.
		return "Pending", "ReturnLaunchUncertain"
	end

	local player = self._players:GetPlayerByUserId(userId)
	if player == nil or player.Parent ~= self._players then return "Pending", "ParticipantOffline" end
	local destination, destinationReason = self:_resolveDestination(matchRecord, participant, aggregate)
	if destination == nil then return "RecoveryRequired", destinationReason end

	local attemptId = self._http:GenerateGUID(false)
	local claimIdentity = self._http:GenerateGUID(false)
	if not nonEmpty(attemptId) or not nonEmpty(claimIdentity) then return "Pending", "ReturnIdentityUnavailable" end
	local status, claimed, claimReason = self._repository:ClaimReturn(
		aggregate.Result.MatchId, userId, attemptId, claimIdentity, aggregate.RecordRevision, destination
	)
	if status ~= "Claimed" or claimed == nil then
		if status == "Completed" then return "Completed", nil end
		return "Pending", claimReason or status
	end
	local claimedEntry = claimed.ReturnLedger and claimed.ReturnLedger[tostring(userId)]
	if claimedEntry == nil or claimedEntry.ClaimIdentity ~= claimIdentity
		or claimedEntry.ReturnAttemptId ~= attemptId then
		return "Pending", "ReturnClaimIdentityMismatch"
	end

	local launchOk, launchStatus, launchSnapshot, launchReason = pcall(function()
		return self._backend:LaunchReturn(player, {
			MatchId = aggregate.Result.MatchId,
			ResultId = aggregate.Result.ResultId,
			ReturnId = claimedEntry.ReturnId,
			UserId = userId,
			Destination = destination,
		}, {
			ReturnAttemptId = attemptId,
			ClaimIdentity = claimIdentity,
		})
	end)
	if not launchOk then return "Pending", "ReturnLaunchOutcomeUnknown" end
	if launchStatus == "Rejected" and typeof(launchSnapshot) == "table"
		and nonEmpty(launchSnapshot.FailureClass) then
		return self:_recordFailure(aggregate.Result.MatchId, userId, attemptId,
			launchSnapshot.FailureClass, claimed.RecordRevision)
	end
	if launchStatus == "Rejected" then return "RecoveryRequired", launchReason or "ReturnTransportRejected" end
	if launchStatus == "TeleportRequested" or launchStatus == "LaunchUnknown" then
		return "Pending", launchReason or launchStatus
	end
	return "Pending", "ReturnLaunchOutcomeUnknown"
end

function Coordinator:_schedule(matchId: string, callback: (() -> ())?)
	if self._retryScheduled[matchId] then return end
	local attempt = (self._retryAttempts[matchId] or 0) + 1
	self._retryAttempts[matchId] = attempt
	local retry = callback or function()
		if not self._destroyed then self:ReconcileReturn(matchId, self._matchRecords[matchId]) end
	end
	local ok, scheduled = pcall(self._scheduleRetry, matchId, attempt, function()
		self._retryScheduled[matchId] = nil
		if not self._destroyed then retry() end
	end)
	self._retryScheduled[matchId] = ok and scheduled == true
end

function Coordinator:BeginReturn(matchRecord: any, resultAggregate: any?)
	if self._destroyed then return false, nil, "ServiceUnavailable" end
	if typeof(matchRecord) ~= "table" or not nonEmpty(matchRecord.MatchId) then
		return false, nil, "InvalidReturnContext"
	end
	local matchId = matchRecord.MatchId
	self._matchRecords[matchId] = matchRecord
	local aggregate = resultAggregate
	if aggregate == nil then
		local readStatus, current, readReason = self:_read(matchId)
		if current == nil then
			local function retryBegin()
				local began = self:BeginReturn(matchRecord)
				if began then self.ReturnReady:Fire(matchId) end
			end
			self:_schedule(matchId, retryBegin)
			return false, nil, readReason or readStatus or "ResultPersistencePending"
		end
		aggregate = current
	end
	if typeof(aggregate) ~= "table" or typeof(aggregate.Result) ~= "table"
		or aggregate.Result.MatchId ~= matchId or not nonEmpty(aggregate.Result.ResultId) then
		return false, nil, "InvalidReturnResult"
	end

	local status, updated, reason = self._repository:CreateReturnObligations(
		matchId, self._policy.Version, aggregate.RecordRevision
	)
	if status ~= "Created" and status ~= "AlreadyCreated" then
		local read, current, readReason = self:_read(matchId)
		if read ~= "Found" or current == nil or current.ReturnPolicyVersion ~= self._policy.Version
			or current.ReturnObligationsCreatedAt == nil then
			local function retryBegin()
				local began = self:BeginReturn(matchRecord)
				if began then self.ReturnReady:Fire(matchId) end
			end
			self:_schedule(matchId, retryBegin)
			return false, nil, reason or readReason or "ReturnObligationsPending"
		end
		updated = current
	end
	local reconcileStatus, summary = self:ReconcileReturn(matchId, matchRecord)
	return true, { Status = reconcileStatus, Summary = summary, RecordRevision = updated and updated.RecordRevision }, nil
end

function Coordinator:HandleVerifiedArrival(arrivalContext: any)
	if self._destroyed then return "Unavailable", nil, "ServiceUnavailable" end
	if typeof(arrivalContext) ~= "table" or not nonEmpty(arrivalContext.MatchId)
		or not isPositiveInteger(arrivalContext.UserId) or not nonEmpty(arrivalContext.ReturnAttemptId) then
		return "Invalid", nil, "InvalidVerifiedArrival"
	end
	local aggregate, readStatus, readReason = self:_read(arrivalContext.MatchId)
	if aggregate == nil then return readStatus, nil, readReason end
	local status, updated, reason = self._repository:RecordReturnArrival(
		arrivalContext.MatchId, arrivalContext.UserId, arrivalContext.ReturnAttemptId,
		arrivalContext, aggregate.RecordRevision
	)
	if status == "Completed" or status == "AlreadyCompleted" then
		self:ReconcileReturn(arrivalContext.MatchId)
	end
	return status, updated, reason
end

function Coordinator:ReconcileReturn(matchId: string, matchRecord: any?)
	if self._destroyed then return "Unavailable", nil, "ServiceUnavailable" end
	local aggregate, status, reason = self:_read(matchId)
	if aggregate == nil then return status, nil, reason end
	if aggregate.ReturnObligationsCreatedAt == nil or aggregate.ReturnPolicyVersion ~= self._policy.Version then
		return "RecoveryRequired", nil, "ReturnObligationsNotReady"
	end
	matchRecord = matchRecord or self._matchRecords[matchId]
	local completed, pending, failed = 0, 0, 0
	local policyBlocked = false
	local retryNeeded = false
	for _, participant in ipairs(aggregate.Result.Participants) do
		local latest, latestStatus = self:_read(matchId)
		if latest == nil then
			pending += 1
			retryNeeded = true
			continue
		end
		local entry = latest.ReturnLedger[tostring(participant.UserId)]
		if entry == nil then
			failed += 1
		elseif entry.State == "Completed" then
			completed += 1
		elseif entry.State == "Failed" or entry.State == "RecoveryRequired" then
			failed += 1
		else
			if matchRecord ~= nil then
				local dispatchStatus = self:_dispatch(matchRecord, latest, participant)
				if dispatchStatus == "RecoveryRequired" then policyBlocked = true
				elseif dispatchStatus == "Pending" then retryNeeded = true end
			else
				retryNeeded = true
			end
			pending += 1
		end
	end
	local finalAggregate = self:_read(matchId)
	if finalAggregate ~= nil then
		completed, pending, failed = 0, 0, 0
		for _, participant in ipairs(finalAggregate.Result.Participants) do
			local entry = finalAggregate.ReturnLedger[tostring(participant.UserId)]
			if entry == nil or entry.State == "Failed" or entry.State == "RecoveryRequired" then failed += 1
			elseif entry.State == "Completed" then completed += 1
			else pending += 1 end
		end
	end
	local summary = { MatchId = matchId, Total = #aggregate.Result.Participants, Completed = completed, Pending = pending, Failed = failed }
	if completed == summary.Total then
		self._retryAttempts[matchId] = nil
		self._retryScheduled[matchId] = nil
		if not self._completed[matchId] then
			self._completed[matchId] = true
			self.ReturnCompleted:Fire(matchId, summary)
		end
		return "Complete", summary, nil
	end
	if pending > 0 and retryNeeded then self:_schedule(matchId) end
	return if failed > 0 or policyBlocked then "RecoveryRequired" else "Pending", summary, nil
end

function Coordinator:DestroyMatch(matchId: string, _reason: string?)
	-- Durable obligations are deliberately retained. This is only an in-memory scheduler fence.
	self._retryAttempts[matchId] = nil
	self._retryScheduled[matchId] = nil
	self._matchRecords[matchId] = nil
	return true
end

function Coordinator:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	table.clear(self._retryAttempts)
	table.clear(self._retryScheduled)
	table.clear(self._matchRecords)
	table.clear(self._completed)
	self.ReturnCompleted:Destroy()
	self.ReturnReady:Destroy()
	return true
end

return Coordinator
