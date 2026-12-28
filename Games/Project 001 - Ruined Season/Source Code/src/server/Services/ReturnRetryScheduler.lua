--!strict
-- ReturnToHubCoordinator adapter: ScheduleRetry(matchId, attempt, callback) -> boolean.
local BoundedScheduler = require(script.Parent:WaitForChild("BoundedRetryScheduler"))

local ReturnRetryScheduler = {}
ReturnRetryScheduler.__index = ReturnRetryScheduler

local function nonEmpty(value: any): boolean
	return typeof(value) == "string" and value ~= ""
end

function ReturnRetryScheduler.new(dependencies: any)
	local self = setmetatable({}, ReturnRetryScheduler)
	self._core = BoundedScheduler.new(dependencies)
	self._destroyed = false
	return self
end

function ReturnRetryScheduler:ScheduleRetry(matchId: string, attempt: number, callback: () -> ())
	if self._destroyed then return false, "ServiceUnavailable" end
	if not nonEmpty(matchId) or typeof(callback) ~= "function" then
		return false, "InvalidReturnRetryRequest"
	end
	return self._core:Schedule("return:" .. matchId, attempt, callback)
end

function ReturnRetryScheduler:GetCallback()
	return function(...)
		return self:ScheduleRetry(...)
	end
end

function ReturnRetryScheduler:GetStatus(matchId: string)
	if not nonEmpty(matchId) then return nil end
	return self._core:GetStatus("return:" .. matchId)
end

function ReturnRetryScheduler:CancelMatch(matchId: string)
	return self._core:Cancel("return:" .. matchId)
end

function ReturnRetryScheduler:Destroy()
	if self._destroyed then return true, nil end
	self._destroyed = true
	return self._core:Destroy()
end

return ReturnRetryScheduler
