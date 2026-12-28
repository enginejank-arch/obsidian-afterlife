--!strict
-- Bounded retry scheduler tests use an injected delay queue; no wall-clock wait.
local Services = game:GetService("ServerScriptService"):WaitForChild("RuinedSeasonServices")
local Bounded = require(Services:WaitForChild("BoundedRetryScheduler"))
local ResultScheduler = require(Services:WaitForChild("ResultRetryScheduler"))
local RewardScheduler = require(Services:WaitForChild("RewardRetryScheduler"))
local ReturnScheduler = require(Services:WaitForChild("ReturnRetryScheduler"))

local passed = 0
local function expect(actual: any, expected: any, label: string)
	if actual ~= expected then
		error(string.format("%s: expected %s, got %s", label, tostring(expected), tostring(actual)))
	end
end
local function run(name: string, callback: () -> ())
	local ok, reason = pcall(callback)
	if not ok then error("FAIL " .. name .. ": " .. tostring(reason)) end
	passed += 1
	print("PASS " .. name)
end
local function config(maximumAttempts: number?)
	return {
		Version = "TEST_RETRY_V1",
		IntervalSeconds = 0.25,
		MaximumAttempts = maximumAttempts or 2,
	}
end
local function fakeDelay()
	local queue = {}
	local function schedule(delaySeconds: number, callback: () -> ())
		local item = { Delay = delaySeconds, Callback = callback, Cancelled = false }
		table.insert(queue, item)
		return item
	end
	local function cancel(item: any)
		item.Cancelled = true
	end
	local function fire(index: number)
		local item = queue[index]
		assert(item ~= nil, "Scheduled callback not found")
		if not item.Cancelled then item.Callback() end
	end
	return queue, schedule, cancel, fire
end
local function dependencies(maxAttempts: number?)
	local queue, schedule, cancel, fire = fakeDelay()
	return {
		Config = config(maxAttempts),
		ScheduleDelay = schedule,
		CancelDelay = cancel,
	}, queue, fire
end

run("retry scheduler requires explicit version, interval and attempt ceiling", function()
	local ok, reason = pcall(function()
		Bounded.new({
			Config = { Version = "V1", MaximumAttempts = 2 },
			ScheduleDelay = function() return {} end,
		})
	end)
	expect(ok, false, "missing interval")
	expect(string.find(tostring(reason), "RetryIntervalRequired") ~= nil, true, "validation reason")
end)

run("bounded scheduler invokes callback after configured interval", function()
	local deps, queue, fire = dependencies()
	local scheduler = Bounded.new(deps)
	local called = 0
	local scheduled, reason = scheduler:Schedule("match:1", 1, function() called += 1 end)
	expect(scheduled, true, "scheduled")
	expect(reason, nil, "reason")
	expect(queue[1].Delay, 0.25, "delay")
	expect(called, 0, "not synchronous")
	fire(1)
	expect(called, 1, "callback count")
	local status = scheduler:GetStatus("match:1")
	expect(status.Scheduled, false, "scheduled status")
	expect(status.LastAttempt, 1, "last attempt")
end)

run("duplicate active retry and stale attempt are rejected", function()
	local deps, queue, fire = dependencies()
	local scheduler = Bounded.new(deps)
	local callback = function() end
	expect(scheduler:Schedule("match:2", 1, callback), true, "first schedule")
	local duplicate, duplicateReason = scheduler:Schedule("match:2", 2, callback)
	expect(duplicate, false, "duplicate schedule")
	expect(duplicateReason, "RetryAlreadyScheduled", "duplicate reason")
	fire(1)
	local stale, staleReason = scheduler:Schedule("match:2", 1, callback)
	expect(stale, false, "stale attempt")
	expect(staleReason, "StaleRetryAttempt", "stale reason")
end)

run("failed timer creation does not consume the attempt budget", function()
	local fail = true
	local queue = {}
	local scheduler = Bounded.new({
		Config = config(),
		ScheduleDelay = function(delaySeconds: number, callback: () -> ())
			if fail then error("InjectedScheduleFailure") end
			local item = { Delay = delaySeconds, Callback = callback }
			table.insert(queue, item)
			return item
		end,
	})
	local callback = function() end
	local first, firstReason = scheduler:Schedule("match:3", 1, callback)
	expect(first, false, "first schedule")
	expect(firstReason, "RetryScheduleFailed", "schedule failure")
	fail = false
	local second, secondReason = scheduler:Schedule("match:3", 1, callback)
	expect(second, true, "same attempt retry")
	expect(secondReason, nil, "second reason")
end)

run("result adapter matches MatchService callback signature and caps retries", function()
	local deps, queue, fire = dependencies(2)
	local scheduler = ResultScheduler.new(deps)
	local called = 0
	local callback = scheduler:GetCallback()
	expect(typeof(callback), "function", "bound callback")
	expect(callback("match-result", "SurvivorVictory", function() called += 1 end), true, "attempt one")
	local conflict, conflictReason = scheduler:ScheduleResultRetry("match-result", "ThreatVictory", function() end)
	expect(conflict, false, "conflicting outcome")
	expect(conflictReason, "ConflictingPendingOutcome", "conflict reason")
	fire(1)
	expect(called, 1, "first callback")
	expect(scheduler:GetAttemptCount("match-result"), 1, "first attempt count")
	expect(scheduler:ScheduleResultRetry("match-result", "SurvivorVictory", function() called += 1 end), true, "attempt two")
	fire(2)
	expect(called, 2, "second callback")
	local exhausted, exhaustedReason = scheduler:ScheduleResultRetry("match-result", "SurvivorVictory", function() end)
	expect(exhausted, false, "attempt ceiling")
	expect(exhaustedReason, "RetryAttemptsExhausted", "exhaustion reason")
end)

run("reward adapter schedules different grants independently", function()
	local deps, queue, fire = dependencies(2)
	local scheduler = RewardScheduler.new(deps)
	local callback = scheduler:GetCallback()
	local called = 0
	expect(callback("match-reward", "grant-a", 1, function() called += 1 end), true, "grant a")
	expect(scheduler:ScheduleRewardRetry("match-reward", "grant-b", 1, function() called += 10 end), true, "grant b")
	local duplicate, reason = scheduler:ScheduleRewardRetry("match-reward", "grant-a", 1, function() end)
	expect(duplicate, false, "duplicate grant")
	expect(reason, "RetryAlreadyScheduled", "duplicate reason")
	fire(1)
	fire(2)
	expect(called, 11, "independent callbacks")
end)

run("return adapter matches ReturnToHubCoordinator signature", function()
	local deps, queue, fire = dependencies(3)
	local scheduler = ReturnScheduler.new(deps)
	local callback = scheduler:GetCallback()
	local called = 0
	expect(callback("match-return", 1, function() called += 1 end), true, "attempt one")
	fire(1)
	expect(scheduler:ScheduleRetry("match-return", 2, function() called += 1 end), true, "attempt two")
	fire(2)
	expect(called, 2, "callback count")
	local exhausted, reason = scheduler:ScheduleRetry("match-return", 4, function() end)
	expect(exhausted, false, "over attempt ceiling")
	expect(reason, "RetryAttemptsExhausted", "ceiling reason")
end)

run("cancelled retry callback cannot execute", function()
	local deps, queue, fire = dependencies()
	local scheduler = Bounded.new(deps)
	local called = 0
	expect(scheduler:Schedule("cancel-key", 1, function() called += 1 end), true, "schedule")
	expect(scheduler:Cancel("cancel-key"), true, "cancel")
	fire(1)
	expect(called, 0, "cancelled callback count")
end)

run("destroy cancels work and is idempotent", function()
	local deps, queue, fire = dependencies()
	local scheduler = Bounded.new(deps)
	local called = 0
	expect(scheduler:Schedule("destroy-key", 1, function() called += 1 end), true, "schedule")
	expect(scheduler:Destroy(), true, "destroy")
	expect(queue[1].Cancelled, true, "cancelled handle")
	fire(1)
	expect(called, 0, "post-destroy callback")
	expect(scheduler:Destroy(), true, "repeat destroy")
	local rejected, reason = scheduler:Schedule("later", 1, function() end)
	expect(rejected, false, "schedule after destroy")
	expect(reason, "ServiceUnavailable", "destroyed reason")
end)

print(string.format("RetrySchedulers self-test: %d/9 passed", passed))
