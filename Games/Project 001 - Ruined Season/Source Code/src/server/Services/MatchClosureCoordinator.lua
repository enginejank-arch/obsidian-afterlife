--!strict
-- RUINED SEASON | MatchClosureCoordinator
-- Reverse-journey orchestration: immutable result -> durable reward plan/outbox
-- -> per-player return obligations. It does not decide winners or call TeleportService.

local Coordinator = {}
Coordinator.__index = Coordinator

local function nonEmpty(value: any): boolean
	return typeof(value) == "string" and value ~= ""
end

function Coordinator.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.MatchResultsService ~= nil, "MatchResultsServiceRequired")
	assert(dependencies.RewardService ~= nil, "RewardServiceRequired")
	assert(dependencies.ReturnCoordinator ~= nil, "ReturnCoordinatorRequired")
	assert(dependencies.ResultRetryScheduler ~= nil, "ResultRetrySchedulerRequired")
	local self = setmetatable({
		_results = dependencies.MatchResultsService,
		_rewards = dependencies.RewardService,
		_returns = dependencies.ReturnCoordinator,
		_retry = dependencies.ResultRetryScheduler,
		_pending = {},
		_destroyed = false,
	}, Coordinator)
	self.ClosureChanged = Instance.new("BindableEvent")
	return self
end

function Coordinator:_schedule(matchRecord: any, outcome: string, terminalSnapshot: any)
	local matchId = matchRecord.MatchId
	local pending = self._pending[matchId]
	if pending == nil then
		pending = { MatchRecord = matchRecord, Outcome = outcome, TerminalSnapshot = terminalSnapshot, Attempts = 0 }
		self._pending[matchId] = pending
	elseif pending.Outcome ~= outcome then
		return false, "ConflictingPendingOutcome"
	end
	pending.Attempts += 1
	local scheduled, reason = self._retry:ScheduleResultRetry(matchId, outcome, function()
		if self._destroyed then return end
		self:FinalizeMatch(pending.MatchRecord, pending.Outcome, pending.TerminalSnapshot)
	end)
	return scheduled, reason
end

function Coordinator:FinalizeMatch(matchRecord: any, outcome: string, terminalSnapshot: any)
	if self._destroyed then return "Unavailable", nil, "ServiceUnavailable" end
	if typeof(matchRecord) ~= "table" or not nonEmpty(matchRecord.MatchId)
		or not nonEmpty(outcome) or typeof(terminalSnapshot) ~= "table" then
		return "Invalid", nil, "InvalidFinalizationContext"
	end

	local status, aggregate, reason = self._results:FinalizeMatch(matchRecord, outcome, terminalSnapshot)
	if status == "Pending" or status == "Unavailable" then
		local scheduled, scheduleReason = self:_schedule(matchRecord, outcome, terminalSnapshot)
		self.ClosureChanged:Fire(matchRecord.MatchId, "ResultPending", reason or scheduleReason)
		return "Pending", nil, reason or scheduleReason or "ResultPersistencePending"
	end
	if status ~= "Finalized" and status ~= "AlreadyFinalized" then
		self.ClosureChanged:Fire(matchRecord.MatchId, "ResultRejected", reason or status)
		return status, aggregate, reason
	end
	if typeof(aggregate) ~= "table" or aggregate.Result == nil or aggregate.RewardPlan == nil then
		return "RecoveryRequired", nil, "ResultPlanNotDurable"
	end

	-- OD-014: return is allowed once Result + RewardPlan + ReturnLedger are durable;
	-- it does not wait for every profile grant to be Applied.
	local returnStarted, returnSnapshot, returnReason = self._returns:BeginReturn(matchRecord, aggregate)
	if returnStarted ~= true then
		local scheduled, scheduleReason = self:_schedule(matchRecord, outcome, terminalSnapshot)
		self.ClosureChanged:Fire(matchRecord.MatchId, "ReturnPending", returnReason or scheduleReason)
		return "Pending", returnSnapshot, returnReason or scheduleReason or "ReturnObligationsPending"
	end

	self._pending[matchRecord.MatchId] = nil
	self._retry:CancelMatch(matchRecord.MatchId)
	self._rewards:SetActiveMatch(matchRecord.MatchId)
	local rewardStatus, rewardSummary, rewardReason = self._rewards:DeliverPending(matchRecord.MatchId)
	self.ClosureChanged:Fire(matchRecord.MatchId, "PlanDurable", {
		ResultId = aggregate.Result.ResultId,
		RewardPlanId = aggregate.RewardPlan.RewardPlanId,
		ReturnStatus = returnSnapshot and returnSnapshot.Status or "Pending",
		RewardStatus = rewardStatus,
	})
	return "PlanDurable", {
		Result = aggregate.Result,
		RewardPlan = aggregate.RewardPlan,
		Return = returnSnapshot,
		RewardStatus = rewardStatus,
		RewardSummary = rewardSummary,
		RewardReason = rewardReason,
	}, nil
end

function Coordinator:OnProfileLoaded(player: any)
	if self._destroyed then return false, "ServiceUnavailable" end
	return self._rewards:OnProfileLoaded(player)
end

function Coordinator:HandleVerifiedReturnArrival(arrivalContext: any)
	if self._destroyed then return "Unavailable", nil, "ServiceUnavailable" end
	return self._returns:HandleVerifiedArrival(arrivalContext)
end

function Coordinator:ReconcileMatch(matchRecord: any)
	if self._destroyed then return "Unavailable", nil, "ServiceUnavailable" end
	if typeof(matchRecord) ~= "table" or not nonEmpty(matchRecord.MatchId) then
		return "Invalid", nil, "InvalidMatchRecord"
	end
	local status, aggregate, reason = self._results:GetResult(matchRecord.MatchId)
	if status ~= "Found" or aggregate == nil then return status, nil, reason end
	if aggregate.RewardPlan == nil or aggregate.Result == nil then
		return "RecoveryRequired", nil, "ResultPlanNotDurable"
	end
	local started, returnSnapshot, returnReason = self._returns:BeginReturn(matchRecord, aggregate)
	if not started then return "Pending", returnSnapshot, returnReason end
	self._rewards:SetActiveMatch(matchRecord.MatchId)
	local rewardStatus, rewardSummary, rewardReason = self._rewards:DeliverPending(matchRecord.MatchId)
	return "PlanDurable", {
		Result = aggregate.Result,
		RewardPlan = aggregate.RewardPlan,
		Return = returnSnapshot,
		RewardStatus = rewardStatus,
		RewardSummary = rewardSummary,
		RewardReason = rewardReason,
	}, nil
end

function Coordinator:DestroyMatch(matchId: string)
	-- Only release in-memory work. Durable result/grant/return obligations are retained.
	self._pending[matchId] = nil
	self._retry:CancelMatch(matchId)
	self._rewards:DestroyMatch(matchId)
	self._returns:DestroyMatch(matchId, "MatchClosureCoordinatorDestroyed")
	return true
end

function Coordinator:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	table.clear(self._pending)
	self.ClosureChanged:Destroy()
	return true
end

return Coordinator
