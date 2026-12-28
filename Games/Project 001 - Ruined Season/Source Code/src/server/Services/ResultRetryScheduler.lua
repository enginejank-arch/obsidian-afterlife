--!strict
-- MatchService adapter: ScheduleResultRetry(matchId, outcome, callback) -> boolean.
local BoundedScheduler = require(script.Parent:WaitForChild("BoundedRetryScheduler"))

local ResultRetryScheduler = {}
ResultRetryScheduler.__index = ResultRetryScheduler

local function nonEmpty(value: any): boolean
	return typeof(value) == "string" and value ~= ""
end

function ResultRetryScheduler.new(dependencies: any)
	local self = setmetatable({}, ResultRetryScheduler)
	self._core = BoundedScheduler.new(dependencies)
	self._records = {}
	self._destroyed = false
	return self
end

function ResultRetryScheduler:ScheduleResultRetry(matchId: string, outcome: string, callback: () -> ())
	if self._destroyed then return false, "ServiceUnavailable" end
	if not nonEmpty(matchId) or not nonEmpty(outcome) or typeof(callback) ~= "function" then
		return false, "InvalidResultRetryRequest"
	end
	local record = self._records[matchId]
	if record == nil then record = { Outcome = outcome, Attempts = 0 } end
	if record.Outcome ~= outcome then return false, "ConflictingPendingOutcome" end
	local attempt = record.Attempts + 1
	local scheduled, reason = self._core:Schedule("result:" .. matchId, attempt, callback)
	if scheduled then
		record.Attempts = attempt
		self._records[matchId] = record
	end
	return scheduled, reason
end

function ResultRetryScheduler:GetCallback()
	return function(...)
		return self:ScheduleResultRetry(...)
	end
end

function ResultRetryScheduler:GetAttemptCount(matchId: string): number
	local record = self._records[matchId]
	return if record == nil then 0 else record.Attempts
end

function ResultRetryScheduler:CancelMatch(matchId: string)
	local ok, reason = self._core:Cancel("result:" .. matchId)
	self._records[matchId] = nil
	return ok, reason
end

function ResultRetryScheduler:Destroy()
	if self._destroyed then return true, nil end
	self._destroyed = true
	table.clear(self._records)
	return self._core:Destroy()
end

return ResultRetryScheduler
