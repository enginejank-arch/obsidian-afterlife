--!strict
-- Versioned RewardPolicy tests: explicit test-only values, immutable plans and eligibility facts.
local Services = game:GetService("ServerScriptService"):WaitForChild("RuinedSeasonServices")
local Policy = require(Services:WaitForChild("RewardPolicy"))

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

local function fingerprint(value: any): string
	local function canonical(item: any): string
		if typeof(item) == "nil" then return "null" end
		if typeof(item) == "boolean" then return if item then "true" else "false" end
		if typeof(item) == "number" then return string.format("%.17g", item) end
		if typeof(item) == "string" then return string.format("%q", item) end
		if typeof(item) ~= "table" then error("UnsupportedFingerprintValue") end
		local keys = {}
		for key in pairs(item) do table.insert(keys, key) end
		table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
		local fields = {}
		for _, key in ipairs(keys) do
			table.insert(fields, canonical(key) .. ":" .. canonical(item[key]))
		end
		return "{" .. table.concat(fields, ",") .. "}"
	end
	return "TEST_HASH:" .. canonical(value)
end

local function config()
	return {
		Version = "TEST_REWARD_DEFINITION_V1",
		BaseParticipationByRole = {
			Threat = { Currency = 10, Experience = 5 },
			Survivor = { Currency = 20, Experience = 10 },
		},
		OutcomeBonusesByRole = {
			Threat = {
				ThreatVictory = { Currency = 5, Experience = 2 },
				SurvivorVictory = { Currency = 3, Experience = 1 },
			},
			Survivor = {
				Escaped = { Currency = 8, Experience = 4 },
				Eliminated = { Currency = 2, Experience = 1 },
				DisconnectedTerminal = { Currency = 1, Experience = 0 },
			},
		},
		ContributionWeightsByRole = {
			Threat = { DamageDealt = { CurrencyPerUnit = 2, ExperiencePerUnit = 1, MaximumUnits = 10 } },
			Survivor = { ObjectivesCompleted = { CurrencyPerUnit = 3, ExperiencePerUnit = 1, MaximumUnits = 5 } },
		},
		MaximumGrantByRole = {
			Threat = { Currency = 40, Experience = 25 },
			Survivor = { Currency = 60, Experience = 30 },
		},
	}
end

local function result()
	return {
		MatchId = "match-reward-01",
		ResultId = "match-reward-01:result:1",
		ResultRevision = 1,
		ResultFingerprint = "immutable-result-fingerprint",
		ReachedActive = true,
		Outcome = "SurvivorVictory",
		Participants = {
			{
				UserId = 1001,
				Role = "Threat",
				Outcome = "ThreatVictory",
				RewardEligible = true,
				RewardEligibilityReason = "ValidatedParticipation",
				ValidatedContribution = { DamageDealt = 2 },
				ParticipationState = "Active",
			},
			{
				UserId = 2001,
				Role = "Survivor",
				Outcome = "Escaped",
				RewardEligible = true,
				RewardEligibilityReason = "ValidatedParticipation",
				ValidatedContribution = { ObjectivesCompleted = 2 },
				ParticipationState = "Escaped",
			},
		},
	}
end

local function policy(cfg: any?)
	return Policy.new({ Config = cfg or config(), Fingerprint = fingerprint })
end

run("constructor remains unavailable when reward definition is absent or incomplete", function()
	local invalid = policy({})
	local ready, reason = invalid:GetReadiness()
	expect(ready, false, "readiness")
	expect(reason, "RewardDefinitionVersionRequired", "reason")
	local incomplete = config()
	incomplete.MaximumGrantByRole.Survivor = nil
	local second = policy(incomplete)
	local secondReady, secondReason = second:GetReadiness()
	expect(secondReady, false, "incomplete readiness")
	expect(string.find(secondReason, "ContributionOrMaximumRulesMissing", 1, true) ~= nil, true, "configuration reason")
end)

run("BuildRewardPlan emits deterministic immutable per-player grant envelopes", function()
	local service = policy()
	local plan, reason = service:BuildRewardPlan(result())
	expect(reason, nil, "reason")
	expect(plan.RewardDefinitionVersion, "TEST_REWARD_DEFINITION_V1", "version")
	expect(plan.RewardPlanId, "match-reward-01:reward-plan:TEST_REWARD_DEFINITION_V1", "plan id")
	expect(#plan.Grants, 2, "grant count")
	expect(plan.Grants[1].GrantId, "match-reward-01:1001:TEST_REWARD_DEFINITION_V1", "threat grant id")
	expect(plan.Grants[2].GrantId, "match-reward-01:2001:TEST_REWARD_DEFINITION_V1", "survivor grant id")
	expect(plan.Grants[1].Payload.Currency, 19, "threat currency")
	expect(plan.Grants[1].Payload.Experience, 9, "threat experience")
	expect(plan.Grants[2].Payload.Currency, 34, "survivor currency")
	expect(plan.Grants[2].Payload.Experience, 16, "survivor experience")
	expect(typeof(plan.Fingerprint), "string", "plan fingerprint")
	expect(table.isfrozen(plan), true, "plan frozen")
	expect(table.isfrozen(plan.Grants), true, "grant array frozen")
	expect(table.isfrozen(plan.Grants[1]), true, "grant envelope frozen")
	expect(table.isfrozen(plan.Grants[1].Payload), true, "grant payload frozen")
end)

run("recalculation is stable for identical immutable result and version", function()
	local service = policy()
	local first = assert(service:BuildRewardPlan(result()))
	local second = assert(service:BuildRewardPlan(result()))
	expect(first.Fingerprint, second.Fingerprint, "stable plan fingerprint")
	expect(first.Grants[1].PayloadFingerprint, second.Grants[1].PayloadFingerprint, "stable payload fingerprint")
end)

run("definition version mismatch does not calculate a reward plan", function()
	local status, plan, reason = policy():Calculate(result(), "UNAPPROVED_VERSION")
	expect(status, "Conflict", "status")
	expect(plan, nil, "plan")
	expect(reason, "RewardDefinitionVersionMismatch", "reason")
end)

run("pre-start abort creates an empty plan and no ordinary reward or consolation", function()
	local snapshot = result()
	snapshot.ReachedActive = false
	snapshot.Outcome = "AbortedNoContest"
	for _, participant in ipairs(snapshot.Participants) do
		participant.RewardEligible = nil
		participant.RewardEligibilityReason = nil
		participant.ValidatedContribution = nil
	end
	local status, plan, reason = policy():Calculate(snapshot, "TEST_REWARD_DEFINITION_V1")
	expect(status, "Calculated", "status")
	expect(reason, nil, "reason")
	expect(#plan.Grants, 0, "no ordinary grants")
end)

run("unknown active reachability remains pending rather than guessing", function()
	local snapshot = result()
	snapshot.ReachedActive = nil
	local status, plan, reason = policy():Calculate(snapshot, "TEST_REWARD_DEFINITION_V1")
	expect(status, "Pending", "status")
	expect(plan, nil, "plan")
	expect(reason, "MatchActiveReachabilityNotFinalized", "reason")
end)

run("eligibility must be a validated boolean with an auditable reason", function()
	local snapshot = result()
	snapshot.Participants[1].RewardEligible = nil
	local status, _, reason = policy():Calculate(snapshot, "TEST_REWARD_DEFINITION_V1")
	expect(status, "Pending", "status")
	expect(reason, "RewardEligibilityNotAuthoritative", "reason")
	local ineligible = result()
	ineligible.Participants[1].RewardEligible = false
	ineligible.Participants[1].RewardEligibilityReason = "NotMeaningfulParticipation"
	local status2, plan2 = policy():Calculate(ineligible, "TEST_REWARD_DEFINITION_V1")
	expect(status2, "Calculated", "ineligible participant still plan")
	expect(#plan2.Grants, 1, "only eligible participant granted")
	expect(plan2.Grants[1].UserId, 2001, "eligible participant")
end)

run("disconnected participant uses the same configured individual outcome rules", function()
	local snapshot = result()
	snapshot.Participants[2].Outcome = "DisconnectedTerminal"
	snapshot.Participants[2].ParticipationState = "DisconnectedTerminal"
	snapshot.Participants[2].ValidatedContribution = {}
	local status, plan = policy():Calculate(snapshot, "TEST_REWARD_DEFINITION_V1")
	expect(status, "Calculated", "status")
	expect(plan.Grants[2].Payload.Currency, 21, "disconnected survivor currency")
	expect(plan.Grants[2].Payload.Experience, 10, "disconnected survivor experience")
end)

run("unknown or excessive contribution metrics fail closed", function()
	local snapshot = result()
	snapshot.Participants[2].ValidatedContribution = { UnapprovedMetric = 1 }
	local status, _, reason = policy():Calculate(snapshot, "TEST_REWARD_DEFINITION_V1")
	expect(status, "Pending", "status")
	expect(reason, "UnconfiguredContributionMetric:UnapprovedMetric", "reason")
	local excessive = result()
	excessive.Participants[2].ValidatedContribution = { ObjectivesCompleted = 99 }
	local status2, _, reason2 = policy():Calculate(excessive, "TEST_REWARD_DEFINITION_V1")
	expect(status2, "Pending", "excessive status")
	expect(reason2, "ContributionMetricOutOfRange:ObjectivesCompleted", "excessive reason")
end)

run("missing outcome rule and maximum grant violation do not produce envelopes", function()
	local snapshot = result()
	snapshot.Participants[2].Outcome = "UnknownOutcome"
	local status, _, reason = policy():Calculate(snapshot, "TEST_REWARD_DEFINITION_V1")
	expect(status, "Pending", "missing outcome")
	expect(string.find(reason, "OutcomeRewardRuleUnavailable", 1, true) ~= nil, true, "outcome reason")
	local cappedConfig = config()
	cappedConfig.MaximumGrantByRole.Survivor.Currency = 10
	local status2, _, reason2 = policy(cappedConfig):Calculate(result(), "TEST_REWARD_DEFINITION_V1")
	expect(status2, "Pending", "cap status")
	expect(reason2, "RewardGrantExceedsConfiguredMaximum", "cap reason")
end)

run("invalid roster and duplicate participants are rejected", function()
	local snapshot = result()
	snapshot.Participants[2].UserId = 1001
	local status, _, reason = policy():Calculate(snapshot, "TEST_REWARD_DEFINITION_V1")
	expect(status, "Rejected", "duplicate status")
	expect(reason, "InvalidOrDuplicateRewardParticipant", "duplicate reason")
	local malformed = result()
	malformed.Participants = { malformed.Participants[1] }
	local status2, _, reason2 = policy():Calculate(malformed, "TEST_REWARD_DEFINITION_V1")
	expect(status2, "Rejected", "invalid roster status")
	expect(reason2, "InvalidRewardRosterSize", "invalid roster reason")
end)

run("fingerprint dependency failure never produces an unverified plan", function()
	local service = Policy.new({ Config = config(), Fingerprint = function() error("InjectedHashFailure") end })
	local status, plan, reason = service:Calculate(result(), "TEST_REWARD_DEFINITION_V1")
	expect(status, "Unavailable", "status")
	expect(plan, nil, "plan")
	expect(reason, "RewardPayloadFingerprintUnavailable", "reason")
end)

run("configuration is copied and frozen at construction", function()
	local cfg = config()
	local service = policy(cfg)
	cfg.BaseParticipationByRole.Survivor.Currency = 999999
	local plan = assert(service:BuildRewardPlan(result()))
	expect(plan.Grants[2].Payload.Currency, 34, "frozen configuration unaffected")
end)

print(string.format("RewardPolicy self-test: %d/12 passed", passed))
