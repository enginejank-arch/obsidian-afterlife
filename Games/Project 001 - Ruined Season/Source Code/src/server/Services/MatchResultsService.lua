--!strict
-- RUINED SEASON | MatchResultsService
-- Result schema and policy are injected; this service never invents winner or reward rules.
local Service = {}
Service.__index = Service
local function nonEmpty(v: any): boolean return typeof(v) == "string" and v ~= "" end

function Service.new(d: any)
	assert(typeof(d) == "table", "DependenciesRequired")
	assert(d.Repository ~= nil, "MatchResultsRepositoryRequired")
	assert(typeof(d.BuildCandidate) == "function", "ResultBuilderRequired")
	assert(typeof(d.ValidateCandidate) == "function", "ResultValidatorRequired")
	assert(d.RewardPolicy ~= nil and typeof(d.RewardPolicy.BuildRewardPlan) == "function", "RewardPolicyRequired")
	assert(typeof(d.OperationIdFactory) == "function", "OperationIdFactoryRequired")
	local rewardInbox = d.RewardInboxRepository
	if rewardInbox ~= nil then
		assert(typeof(rewardInbox.PublishPlan) == "function", "RewardInboxPublishPlanRequired")
	end
	return setmetatable({
		_repository = d.Repository, _buildCandidate = d.BuildCandidate,
		_validateCandidate = d.ValidateCandidate, _rewardPolicy = d.RewardPolicy,
		_operationIdFactory = d.OperationIdFactory, _rewardInbox = rewardInbox,
		_pendingByMatch = {}, _destroyed = false,
	}, Service)
end

function Service:FinalizeMatch(matchRecord: any, outcome: string, terminalSnapshot: any)
	if self._destroyed then return "Unavailable", nil, "ServiceUnavailable" end
	if typeof(matchRecord) ~= "table" or not nonEmpty(matchRecord.MatchId) or not nonEmpty(outcome)
		or typeof(terminalSnapshot) ~= "table" then return "Invalid", nil, "InvalidFinalizationContext" end
	local matchId = matchRecord.MatchId
	local pending = self._pendingByMatch[matchId]
	if pending == nil then
		local ok, candidate = pcall(self._buildCandidate, matchRecord, outcome, terminalSnapshot)
		if not ok or typeof(candidate) ~= "table" or candidate.MatchId ~= matchId then
			return "Invalid", nil, if ok then "InvalidResultCandidate" else "ResultBuilderFailed"
		end
		local validOk, valid, validationReason = pcall(self._validateCandidate, candidate, matchRecord, outcome)
		if not validOk or valid ~= true then return "Invalid", nil, validationReason or "ResultValidationFailed" end
		local planOk, plan, planReason, planStatus = pcall(function()
			return self._rewardPolicy:BuildRewardPlan(candidate)
		end)
		if not planOk then return "Invalid", nil, "RewardPlanBuildFailed" end
		if typeof(plan) ~= "table" then
			if planStatus == "Pending" or planStatus == "Unavailable" then
				return planStatus, nil, planReason or "RewardPlanNotReady"
			end
			return "Invalid", nil, planReason or "RewardPlanBuildFailed"
		end
		local opOk, opId = pcall(self._operationIdFactory, candidate)
		if not opOk or not nonEmpty(opId) then return "Invalid", nil, "FinalizeOperationIdentityUnavailable" end
		pending = { Candidate = candidate, RewardPlan = plan, OperationId = opId }
		self._pendingByMatch[matchId] = pending
	end
	if self._rewardInbox ~= nil then
		-- Publish only discovery references before result finalization. The inbox never
		-- grants by itself: RewardService re-reads this immutable plan and ledger first.
		local inboxStatus, _, inboxReason = self._rewardInbox:PublishPlan(matchId, pending.RewardPlan)
		if inboxStatus ~= "Published" then
			if inboxStatus == "Pending" or inboxStatus == "Unavailable" then
				return "Pending", nil, inboxReason or "RewardInboxPublicationPending"
			end
			return "Conflict", nil, inboxReason or "RewardInboxPublicationConflict"
		end
	end
	local status, aggregate, reason = self._repository:FinalizeResult(
		pending.Candidate, pending.RewardPlan, pending.OperationId, 0
	)
	if status == "Finalized" or status == "AlreadyFinalized" then return status, aggregate, nil end
	if status == "Pending" or status == "Unavailable" then
		local readStatus, current, readReason = self._repository:GetResult(matchId)
		if readStatus == "Found" and current ~= nil then
			if current.Result and current.Result.ResultFingerprint == pending.Candidate.ResultFingerprint
				and current.RewardPlan and current.RewardPlan.Fingerprint == pending.RewardPlan.Fingerprint then
				return "AlreadyFinalized", current, nil
			end
			return "Conflict", nil, "ImmutableResultConflict"
		end
		return "Pending", nil, reason or readReason or "ResultPersistencePending"
	end
	return status, aggregate, reason
end

function Service:GetResult(matchId: string)
	if self._destroyed then return "Unavailable", nil, "ServiceUnavailable" end
	return self._repository:GetResult(matchId)
end
function Service:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	table.clear(self._pendingByMatch)
	return true
end
return Service
