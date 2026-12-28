--!strict
-- RUINED SEASON | Shared bounded retry scheduling primitive.
-- Policy values are injected. No attempt count or delay is defaulted here.

local Scheduler = {}
Scheduler.__index = Scheduler

local function nonEmpty(value: any): boolean
	return typeof(value) == "string" and value ~= ""
end

local function isPositiveInteger(value: any): boolean
	return typeof(value) == "number" and value == value
		and value > 0 and value < math.huge and value % 1 == 0
end

local function isFinitePositive(value: any): boolean
	return typeof(value) == "number" and value == value
		and value > 0 and value < math.huge
end

function Scheduler.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	local config = dependencies.Config
	assert(typeof(config) == "table", "RetryPolicyConfigurationRequired")
	assert(nonEmpty(config.Version), "RetryPolicyVersionRequired")
	assert(isFinitePositive(config.IntervalSeconds), "RetryIntervalRequired")
	assert(isPositiveInteger(config.MaximumAttempts), "RetryMaximumAttemptsRequired")
	local scheduleDelay = dependencies.ScheduleDelay or task.delay
	assert(typeof(scheduleDelay) == "function", "RetryDelaySchedulerRequired")
	assert(dependencies.CancelDelay == nil or typeof(dependencies.CancelDelay) == "function",
		"InvalidRetryCancelFunction")

	local self = setmetatable({}, Scheduler)
	self._version = config.Version
	self._interval = config.IntervalSeconds
	self._maximumAttempts = config.MaximumAttempts
	self._scheduleDelay = scheduleDelay
	self._cancelDelay = dependencies.CancelDelay
	self._scheduled = {}
	self._handles = {}
	self._lastAttempts = {}
	self._lastCallbackError = {}
	self._destroyed = false
	return self
end

function Scheduler:GetIntervalSeconds(): number
	return self._interval
end

function Scheduler:GetMaximumAttempts(): number
	return self._maximumAttempts
end

function Scheduler:GetReadiness()
	if self._destroyed then return false, "ServiceUnavailable" end
	return true, nil
end

function Scheduler:Schedule(key: string, attempt: number, callback: () -> ())
	if self._destroyed then return false, "ServiceUnavailable" end
	if not nonEmpty(key) or #key > 160 or not isPositiveInteger(attempt)
		or typeof(callback) ~= "function" then
		return false, "InvalidRetryRequest"
	end
	if attempt > self._maximumAttempts then return false, "RetryAttemptsExhausted" end
	if self._scheduled[key] ~= nil then return false, "RetryAlreadyScheduled" end
	local previous = self._lastAttempts[key] or 0
	if attempt <= previous then return false, "StaleRetryAttempt" end

	local token = {}
	self._scheduled[key] = token
	self._lastAttempts[key] = attempt
	local fired = false
	local scheduleOk, handle = pcall(self._scheduleDelay, self._interval, function()
		fired = true
		if self._destroyed or self._scheduled[key] ~= token then return end
		self._scheduled[key] = nil
		self._handles[key] = nil
		local callbackOk, callbackReason = pcall(callback)
		if not callbackOk then
			self._lastCallbackError[key] = tostring(callbackReason)
		else
			self._lastCallbackError[key] = nil
		end
	end)
	if not scheduleOk or handle == nil then
		if self._scheduled[key] == token then
			self._scheduled[key] = nil
			self._lastAttempts[key] = previous
		end
		return false, "RetryScheduleFailed"
	end
	if not fired and self._scheduled[key] == token then
		self._handles[key] = handle
	end
	return true, nil
end

function Scheduler:Cancel(key: string)
	local token = self._scheduled[key]
	if token == nil then return true, nil end
	self._scheduled[key] = nil
	local handle = self._handles[key]
	self._handles[key] = nil
	if handle ~= nil and self._cancelDelay ~= nil then
		local ok = pcall(self._cancelDelay, handle)
		if not ok then return false, "RetryCancellationFailed" end
	end
	return true, nil
end

function Scheduler:GetStatus(key: string)
	return {
		Scheduled = self._scheduled[key] ~= nil,
		LastAttempt = self._lastAttempts[key] or 0,
		LastCallbackError = self._lastCallbackError[key],
		PolicyVersion = self._version,
	}
end

function Scheduler:Destroy()
	if self._destroyed then return true, nil end
	local failures = {}
	for key in pairs(self._scheduled) do
		local ok, reason = self:Cancel(key)
		if not ok then table.insert(failures, tostring(reason)) end
	end
	self._destroyed = true
	table.clear(self._scheduled)
	table.clear(self._handles)
	if #failures > 0 then return false, table.concat(failures, ";") end
	return true, nil
end

return Scheduler
