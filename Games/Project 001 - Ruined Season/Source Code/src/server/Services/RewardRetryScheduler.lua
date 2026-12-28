--!strict
-- Reward dispatcher adapter: schedules retries independently by MatchId + GrantId.
local BoundedScheduler = require(script.Parent:WaitForChild("BoundedRetryScheduler"))

local RewardRetryScheduler = {}
RewardRetryScheduler.__index = RewardRetryScheduler

local function nonEmpty(value: any): boolean
	return typeof(value) == "string" and value ~= ""
end

function RewardRetryScheduler.new(dependencies: any)
	local self = setmetatable({}, RewardRetryScheduler)
	self._core = BoundedScheduler.new(dependencies)
	self._destroyed = false
	return self
end

function RewardRetryScheduler:ScheduleRewardRetry(matchId: string, grantId: string, attempt: number, callback: () -> ())
	if self._destroyed then return false, "ServiceUnavailable" end
	if not nonEmpty(matchId) or not nonEmpty(grantId) or typeof(callback) ~= "function" then
		return false, "InvalidRewardRetryRequest"
	end
	local key = "reward:" .. matchId .. ":" .. grantId
	return self._core:Schedule(key, attempt, callback)
end

function RewardRetryScheduler:GetCallback()
	return function(...)
		return self:ScheduleRewardRetry(...)
	end
end

function RewardRetryScheduler:GetIntervalSeconds(): number
	return self._core:GetIntervalSeconds()
end

function RewardRetryScheduler:GetMaximumAttempts(): number
	return self._core:GetMaximumAttempts()
end

function RewardRetryScheduler:GetStatus(matchId: string, grantId: string)
	if not nonEmpty(matchId) or not nonEmpty(grantId) then return nil end
	return self._core:GetStatus("reward:" .. matchId .. ":" .. grantId)
end

function RewardRetryScheduler:CancelGrant(matchId: string, grantId: string)
	return self._core:Cancel("reward:" .. matchId .. ":" .. grantId)
end

function RewardRetryScheduler:Destroy()
	if self._destroyed then return true, nil end
	self._destroyed = true
	return self._core:Destroy()
end

return RewardRetryScheduler
