--!strict
-- RUINED SEASON | Pure, immutable return failure classifier.
-- MatchResultsRepository invokes this inside UpdateAsync. The evaluator must never
-- yield, read services, mutate inputs or invent retry limits.

local Policy = {}

local function nonEmpty(value: any): boolean
	return typeof(value) == "string" and value ~= ""
end

local function isPositiveInteger(value: any): boolean
	return typeof(value) == "number" and value == value
		and value > 0 and value < math.huge and value % 1 == 0
end

local function copyRules(input: any)
	if typeof(input) ~= "table" then return nil, "ReturnFailureRulesRequired" end
	local rules = {}
	local count = 0
	for failureClass, definition in pairs(input) do
		if not nonEmpty(failureClass) or #failureClass > 64
			or typeof(definition) ~= "table"
			or typeof(definition.Retryable) ~= "boolean"
			or not isPositiveInteger(definition.MaximumAttempts) then
			return nil, "InvalidReturnFailureRule:" .. tostring(failureClass)
		end
		rules[failureClass] = table.freeze({
			Retryable = definition.Retryable,
			MaximumAttempts = definition.MaximumAttempts,
		})
		count += 1
	end
	if count == 0 then return nil, "ReturnFailureRulesRequired" end
	return table.freeze(rules), nil
end

function Policy.CreateEvaluator(config: any)
	if typeof(config) ~= "table" or not nonEmpty(config.Version) then
		return nil, "ReturnFailurePolicyVersionRequired"
	end
	local rules, reason = copyRules(config.Rules)
	if rules == nil then return nil, reason end

	-- The closure reads only a frozen, validated rule set. It is safe to call
	-- repeatedly from DataStore UpdateAsync's transform callback.
	local function evaluate(failureClass: string, attemptCount: number, entry: any)
		if not nonEmpty(failureClass) or #failureClass > 64 then
			return nil, "InvalidReturnFailureClass"
		end
		local rule = rules[failureClass]
		if rule == nil then return nil, "UnclassifiedReturnFailure" end
		if not isPositiveInteger(attemptCount) or typeof(entry) ~= "table"
			or entry.AttemptCount ~= attemptCount or entry.State ~= "Claimed" then
			return nil, "InvalidOrStaleReturnFailureContext"
		end
		if rule.Retryable ~= true then return false, nil end
		return attemptCount < rule.MaximumAttempts, nil
	end

	return evaluate, nil
end

function Policy.Validate(config: any)
	local evaluator, reason = Policy.CreateEvaluator(config)
	return evaluator ~= nil, reason
end

return table.freeze(Policy)
