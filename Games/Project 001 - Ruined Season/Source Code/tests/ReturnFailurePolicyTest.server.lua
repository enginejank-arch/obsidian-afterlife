--!strict
-- ReturnFailurePolicy tests prove deterministic, explicit retry classification.
local Services = game:GetService("ServerScriptService"):WaitForChild("RuinedSeasonServices")
local Policy = require(Services:WaitForChild("ReturnFailurePolicy"))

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

local function config()
	return {
		Version = "TEST_RETURN_FAILURE_V1",
		Rules = {
			TransientTransport = { Retryable = true, MaximumAttempts = 4 },
			InvalidDestination = { Retryable = false, MaximumAttempts = 1 },
		},
	}
end

local function entry(attemptCount: number, state: string?)
	return { AttemptCount = attemptCount, State = state or "Claimed" }
end

run("missing policy version or rules are rejected", function()
	local evaluator, versionReason = Policy.CreateEvaluator({ Rules = config().Rules })
	expect(evaluator, nil, "missing version evaluator")
	expect(versionReason, "ReturnFailurePolicyVersionRequired", "version reason")
	local noRules, rulesReason = Policy.CreateEvaluator({ Version = "V1" })
	expect(noRules, nil, "missing rules evaluator")
	expect(rulesReason, "ReturnFailureRulesRequired", "rules reason")
end)

run("empty and malformed failure rule sets are rejected", function()
	local empty, emptyReason = Policy.CreateEvaluator({ Version = "V1", Rules = {} })
	expect(empty, nil, "empty rules evaluator")
	expect(emptyReason, "ReturnFailureRulesRequired", "empty rules reason")
	local malformed, malformedReason = Policy.CreateEvaluator({
		Version = "V1",
		Rules = { Transient = { Retryable = true } },
	})
	expect(malformed, nil, "malformed rule evaluator")
	expect(string.sub(malformedReason, 1, 26), "InvalidReturnFailureRule:", "malformed reason")
end)

run("configured retryable failure remains eligible below maximum attempts", function()
	local evaluator, reason = Policy.CreateEvaluator(config())
	expect(reason, nil, "create reason")
	local retryable, evaluationReason = evaluator("TransientTransport", 1, entry(1))
	expect(retryable, true, "retryable attempt 1")
	expect(evaluationReason, nil, "evaluation reason")
	expect(evaluator("TransientTransport", 3, entry(3)), true, "retryable attempt 3")
end)

run("maximum attempts produce terminal classification", function()
	local evaluator = assert(Policy.CreateEvaluator(config()))
	local retryable, reason = evaluator("TransientTransport", 4, entry(4))
	expect(retryable, false, "maximum attempt")
	expect(reason, nil, "maximum attempt reason")
end)

run("explicit terminal failure is never retried", function()
	local evaluator = assert(Policy.CreateEvaluator(config()))
	local retryable, reason = evaluator("InvalidDestination", 1, entry(1))
	expect(retryable, false, "terminal class")
	expect(reason, nil, "terminal class reason")
end)

run("unknown failure classes fail closed as unclassified", function()
	local evaluator = assert(Policy.CreateEvaluator(config()))
	local retryable, reason = evaluator("UnlistedPlatformError", 1, entry(1))
	expect(retryable, nil, "unknown retry status")
	expect(reason, "UnclassifiedReturnFailure", "unknown class reason")
end)

run("stale attempt count and non-claimed entry are rejected", function()
	local evaluator = assert(Policy.CreateEvaluator(config()))
	local stale, staleReason = evaluator("TransientTransport", 2, entry(1))
	expect(stale, nil, "stale attempt result")
	expect(staleReason, "InvalidOrStaleReturnFailureContext", "stale reason")
	local invalid, invalidReason = evaluator("TransientTransport", 1, entry(1, "Completed"))
	expect(invalid, nil, "completed entry result")
	expect(invalidReason, "InvalidOrStaleReturnFailureContext", "completed entry reason")
end)

run("evaluator uses a frozen rule snapshot", function()
	local cfg = config()
	local evaluator = assert(Policy.CreateEvaluator(cfg))
	cfg.Rules.TransientTransport.MaximumAttempts = 1
	expect(evaluator("TransientTransport", 3, entry(3)), true, "frozen rule result")
end)

run("policy validation uses the same fail-closed constructor", function()
	local valid, reason = Policy.Validate(config())
	expect(valid, true, "valid policy")
	expect(reason, nil, "valid reason")
	local invalid, invalidReason = Policy.Validate({})
	expect(invalid, false, "invalid policy")
	expect(invalidReason, "ReturnFailurePolicyVersionRequired", "invalid reason")
end)

print(string.format("ReturnFailurePolicy self-test: %d/8 passed", passed))
