--!strict
-- RUINED_SEASON | RewardService
-- Idempotent per-player reward orchestration. Currency/XP values are owned by
-- an injected server-only RewardPolicy; this module never invents reward amounts.

local RewardService = {}
RewardService.__index = RewardService

local VALID_OUTCOMES = table.freeze({
	SurvivorVictory = true,
	ThreatVictory = true,
	Draw = true,
	InvalidMatch = true,
})

local function isNonNegativeFinite(value: any): boolean
	return typeof(value) == "number"
		and value == value
		and value ~= math.huge
		and value ~= -math.huge
		and value >= 0
end

function RewardService.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.PlayerDataService ~= nil, "PlayerDataServiceRequired")
	assert(dependencies.RewardPolicy ~= nil, "RewardPolicyRequired")
	local self = setmetatable({}, RewardService)
	self._playerData = dependencies.PlayerDataService
	self._policy = dependencies.RewardPolicy
	self._destroyed = false
	return self
end

function RewardService:AwardMatchRewards(matchId: string, outcome: string, matchSnapshot: any)
	if self._destroyed then return false, "ServiceUnavailable" end
	if typeof(matchId) ~= "string" or matchId == "" or #matchId > 64
		or not VALID_OUTCOMES[outcome]
		or typeof(matchSnapshot) ~= "table"
		or typeof(matchSnapshot.Assignments) ~= "table"
		or next(matchSnapshot.Assignments) == nil then
		return false, "InvalidRewardRequest"
	end

	local failures = 0
	for userId, assignment in pairs(matchSnapshot.Assignments) do
		if typeof(userId) ~= "number" or userId <= 0 or userId % 1 ~= 0
			or typeof(assignment) ~= "table"
			or (assignment.Role ~= "Threat" and assignment.Role ~= "Survivor") then
			return false, "InvalidRewardParticipant"
		end
		local policyOk, grant, policyReason = pcall(function()
			return self._policy:CalculateMatchReward(
				userId,
				assignment.Role,
				outcome,
				matchSnapshot
			)
		end)
		if not policyOk or typeof(grant) ~= "table"
			or not isNonNegativeFinite(grant.Currency or 0)
			or not isNonNegativeFinite(grant.Experience or 0) then
			return false, policyReason or "RewardPolicyFailed"
		end

		local transactionId = matchId .. ":" .. tostring(userId)
		local grantOk, granted, grantReason = pcall(function()
			return self._playerData:GrantRewardTransaction(
				userId,
				transactionId,
				grant
			)
		end)
		if not grantOk or not granted then
			failures += 1
			self._lastFailure = grantReason or "RewardPending"
		end
	end
	if failures > 0 then return false, "RewardPending" end
	return true, nil
end

function RewardService:Destroy()
	self._destroyed = true
	return true
end

return RewardService
