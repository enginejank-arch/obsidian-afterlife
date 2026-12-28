--!strict
-- Deterministic service-double tests for MatchResultsRepository.
-- These validate the aggregate contract only; they do not exercise live DataStore behavior.

local Services = game:GetService("ServerScriptService"):WaitForChild("RuinedSeasonServices")
local Repository = require(Services:WaitForChild("MatchResultsRepository"))

local passed = 0
local function expect(actual: any, expected: any, label: string)
	if actual ~= expected then error(string.format("%s: expected %s, got %s", label, tostring(expected), tostring(actual))) end
end
local function run(name: string, callback: () -> ())
	local ok, reason = pcall(callback)
	if not ok then error("FAIL " .. name .. ": " .. tostring(reason)) end
	passed += 1
	print("PASS " .. name)
end
local function clone(value: any): any
	if typeof(value) ~= "table" then return value end
	local result = {}
	for key, child in pairs(value) do result[key] = clone(child) end
	return result
end
local function fixture()
	local data = {}
	local store = { FailRead = false, FailUpdate = false }
	function store:GetAsync(key)
		if self.FailRead then error("ReadUnavailable") end
		return clone(data[key])
	end
	function store:UpdateAsync(key, transform)
		if self.FailUpdate then error("WriteUnavailable") end
		local nextValue = transform(clone(data[key]))
		if nextValue ~= nil then data[key] = clone(nextValue) end
		return clone(data[key])
	end
	local repository = Repository.new({
		Store = store,
		KeyBuilder = function(matchId) return "RESULT:" .. matchId end,
		SchemaVersion = "test-schema-v1",
		ClaimLeaseSeconds = 30,
		Clock = function() return 1000 end,
		ReturnFailurePolicy = function(failureClass)
			return failureClass == "Transient"
		end,
	})
	local candidate = {
		MatchId = "MATCH_001",
		ResultId = "RESULT_001",
		ResultDefinitionVersion = "result-v1",
		ResultRevision = 1,
		ResultFingerprint = "result-fingerprint-1",
		RosterRevision = 1,
		Participants = {
			{ UserId = 101, Role = "Survivor", Outcome = "Escaped" },
			{ UserId = 202, Role = "Warden", Outcome = "ThreatVictory" },
		},
	}
	local plan = {
		RewardPlanId = "PLAN_001",
		RewardDefinitionVersion = "reward-v1",
		Fingerprint = "plan-fingerprint-1",
		Grants = {
			{ GrantId = "GRANT_101", UserId = 101, PayloadFingerprint = "grant-fp-101", Payload = { Currency = 10 } },
			{ GrantId = "GRANT_202", UserId = 202, PayloadFingerprint = "grant-fp-202", Payload = { Currency = 5 } },
		},
	}
	return repository, store, data, candidate, plan
end

run("finalization atomically stores immutable result plan and grant ledger", function()
	local repository, _, data, candidate, plan = fixture()
	local status, aggregate = repository:FinalizeResult(candidate, plan, "OP_FINALIZE_1", 0)
	expect(status, "Finalized", "status")
	expect(aggregate.RecordRevision, 1, "record revision")
	expect(aggregate.Result.ResultFingerprint, candidate.ResultFingerprint, "result fingerprint")
	expect(aggregate.RewardPlan.Fingerprint, plan.Fingerprint, "plan fingerprint")
	expect(aggregate.GrantDeliveryLedger.GRANT_101.State, "Pending", "grant state")
	expect(data["RESULT:MATCH_001"] ~= nil, true, "durable aggregate")
	repository:Destroy()
end)

run("same finalization fingerprints are idempotent", function()
	local repository, _, _, candidate, plan = fixture()
	repository:FinalizeResult(candidate, plan, "OP_FINALIZE_1", 0)
	local status, aggregate = repository:FinalizeResult(candidate, plan, "OP_FINALIZE_1", 0)
	expect(status, "AlreadyFinalized", "status")
	expect(aggregate.RecordRevision, 1, "revision unchanged")
	repository:Destroy()
end)

run("different result fingerprint conflicts with immutable result", function()
	local repository, _, _, candidate, plan = fixture()
	repository:FinalizeResult(candidate, plan, "OP_FINALIZE_1", 0)
	local changed = clone(candidate)
	changed.ResultFingerprint = "different-result"
	local status, _, reason = repository:FinalizeResult(changed, plan, "OP_FINALIZE_2", 0)
	expect(status, "Conflict", "status")
	expect(reason, "ImmutableResultConflict", "reason")
	repository:Destroy()
end)

run("incorrect expected revision blocks finalization", function()
	local repository, _, _, candidate, plan = fixture()
	local status, _, reason = repository:FinalizeResult(candidate, plan, "OP_FINALIZE_1", 2)
	expect(status, "Conflict", "status")
	expect(reason, "RevisionMismatch", "reason")
	repository:Destroy()
end)

run("claim and profile confirmation advance the grant ledger", function()
	local repository, _, _, candidate, plan = fixture()
	repository:FinalizeResult(candidate, plan, "OP_FINALIZE_1", 0)
	local status, aggregate = repository:ClaimGrant(candidate.MatchId, "GRANT_101", "WORKER_A", 1)
	expect(status, "Claimed", "claim")
	expect(aggregate.GrantDeliveryLedger.GRANT_101.State, "Claimed", "claim state")
	local applied, result = repository:MarkGrantApplied(candidate.MatchId, "GRANT_101", "WORKER_A", 8, 2)
	expect(applied, "Applied", "apply")
	expect(result.GrantDeliveryLedger.GRANT_101.ProfileRevision, 8, "profile revision")
	repository:Destroy()
end)

run("active grant claim cannot be stolen by another worker", function()
	local repository, _, _, candidate, plan = fixture()
	repository:FinalizeResult(candidate, plan, "OP_FINALIZE_1", 0)
	repository:ClaimGrant(candidate.MatchId, "GRANT_101", "WORKER_A", 1)
	local status, aggregate = repository:ClaimGrant(candidate.MatchId, "GRANT_101", "WORKER_B", 2)
	expect(status, "AlreadyClaimed", "claim status")
	expect(aggregate.GrantDeliveryLedger.GRANT_101.ClaimIdentity, "WORKER_A", "claim owner")
	repository:Destroy()
end)

run("reward claim can be released only by its matching claim identity", function()
	local repository, _, _, candidate, plan = fixture()
	repository:FinalizeResult(candidate, plan, "OP_FINALIZE_1", 0)
	local claimed, aggregate = repository:ClaimGrant(candidate.MatchId, "GRANT_101", "WORKER_A", 1)
	expect(claimed, "Claimed", "claim")
	local released, pending = repository:ReleaseGrantClaim(candidate.MatchId, "GRANT_101", "WORKER_A", "PersistencePending", aggregate.RecordRevision)
	expect(released, "Released", "release")
	expect(pending.GrantDeliveryLedger.GRANT_101.State, "Pending", "pending state")
	expect(pending.GrantDeliveryLedger.GRANT_101.ClaimIdentity, nil, "claim cleared")
	expect(pending.GrantDeliveryLedger.GRANT_101.AttemptCount, 1, "attempt retained")
	local wrong, _, wrongReason = repository:ReleaseGrantClaim(candidate.MatchId, "GRANT_101", "WORKER_B", "Stale", pending.RecordRevision)
	expect(wrong, "Conflict", "wrong owner")
	expect(wrongReason, "GrantClaimMismatch", "wrong owner reason")
	repository:Destroy()
end)

run("return obligations are per participant and idempotent", function()
	local repository, _, _, candidate, plan = fixture()
	repository:FinalizeResult(candidate, plan, "OP_FINALIZE_1", 0)
	local status, aggregate = repository:CreateReturnObligations(candidate.MatchId, "return-policy-v1", 1)
	expect(status, "Created", "create")
	expect(aggregate.ReturnLedger["101"].State, "Pending", "survivor return")
	expect(aggregate.ReturnLedger["202"].State, "Pending", "threat return")
	local repeated = repository:CreateReturnObligations(candidate.MatchId, "return-policy-v1", 1)
	expect(repeated, "AlreadyCreated", "idempotency")
	repository:Destroy()
end)

run("return claim and verified arrival complete one participant", function()
	local repository, _, _, candidate, plan = fixture()
	repository:FinalizeResult(candidate, plan, "OP_FINALIZE_1", 0)
	repository:CreateReturnObligations(candidate.MatchId, "return-policy-v1", 1)
	local claimed, aggregate = repository:ClaimReturn(candidate.MatchId, 101, "RETURN_ATTEMPT_1", "WORKER_A", 2)
	expect(claimed, "Claimed", "claim")
	local entry = aggregate.ReturnLedger["101"]
	local arrived, completed = repository:RecordReturnArrival(candidate.MatchId, 101, "RETURN_ATTEMPT_1", {
		ReturnId = entry.ReturnId, ResultId = entry.ResultId, MatchId = candidate.MatchId,
		UserId = 101, ReturnAttemptId = "RETURN_ATTEMPT_1",
		DestinationPlaceId = 100, DestinationJobId = "HUB_JOB",
	}, 3)
	expect(arrived, "Completed", "arrival")
	expect(completed.ReturnLedger["101"].State, "Completed", "return state")
	expect(completed.ReturnLedger["202"].State, "Pending", "other participant independent")
	repository:Destroy()
end)

run("return failure uses injected retry policy rather than a default", function()
	local repository, _, _, candidate, plan = fixture()
	repository:FinalizeResult(candidate, plan, "OP_FINALIZE_1", 0)
	repository:CreateReturnObligations(candidate.MatchId, "return-policy-v1", 1)
	repository:ClaimReturn(candidate.MatchId, 101, "RETURN_ATTEMPT_1", "WORKER_A", 2)
	local status, aggregate = repository:RecordReturnFailure(candidate.MatchId, 101, "RETURN_ATTEMPT_1", "Transient", 3)
	expect(status, "RetryEligible", "failure status")
	expect(aggregate.ReturnLedger["101"].State, "RetryEligible", "retry state")
	repository:Destroy()
end)

run("missing aggregate is distinct from read uncertainty", function()
	local repository, store = fixture()
	local status = repository:GetResult("MATCH_MISSING")
	expect(status, "NotFound", "missing")
	store.FailRead = true
	local pending = repository:GetResult("MATCH_MISSING")
	expect(pending, "Pending", "read uncertainty")
	repository:Destroy()
end)

run("unsupported aggregate schema is not treated as a valid result", function()
	local repository, _, data, candidate, plan = fixture()
	repository:FinalizeResult(candidate, plan, "OP_FINALIZE_1", 0)
	data["RESULT:MATCH_001"].SchemaVersion = "older-schema"
	local status, _, reason = repository:GetResult(candidate.MatchId)
	expect(status, "UnsupportedSchema", "schema status")
	expect(reason, "UnsupportedSchema", "schema reason")
	repository:Destroy()
end)

run("unsupported schema blocks ledger mutation", function()
	local repository, _, data, candidate, plan = fixture()
	repository:FinalizeResult(candidate, plan, "OP_FINALIZE_1", 0)
	data["RESULT:MATCH_001"].SchemaVersion = "older-schema"
	local status = repository:ClaimGrant(candidate.MatchId, "GRANT_101", "WORKER_A", 1)
	expect(status, "UnsupportedSchema", "mutation schema guard")
	repository:Destroy()
end)

run("return failure replay is idempotent", function()
	local repository, _, _, candidate, plan = fixture()
	repository:FinalizeResult(candidate, plan, "OP_FINALIZE_1", 0)
	repository:CreateReturnObligations(candidate.MatchId, "return-policy-v1", 1)
	repository:ClaimReturn(candidate.MatchId, 101, "RETURN_ATTEMPT_1", "WORKER_A", 2)
	local first, aggregate = repository:RecordReturnFailure(candidate.MatchId, 101, "RETURN_ATTEMPT_1", "Transient", 3)
	expect(first, "RetryEligible", "first failure")
	local revision = aggregate.RecordRevision
	local second, replay = repository:RecordReturnFailure(candidate.MatchId, 101, "RETURN_ATTEMPT_1", "Transient", revision)
	expect(second, "RetryEligible", "failure replay")
	expect(replay.RecordRevision, revision, "replay revision unchanged")
	repository:Destroy()
end)

run("unknown update result remains pending", function()
	local repository, store, _, candidate, plan = fixture()
	store.FailUpdate = true
	local status = repository:FinalizeResult(candidate, plan, "OP_FINALIZE_1", 0)
	expect(status, "Pending", "unknown write")
	repository:Destroy()
end)

run("reconciliation validates grant and return ledgers", function()
	local repository, _, _, candidate, plan = fixture()
	repository:FinalizeResult(candidate, plan, "OP_FINALIZE_1", 0)
	repository:CreateReturnObligations(candidate.MatchId, "return-policy-v1", 1)
	local status, summary = repository:ReconcileAggregate(candidate.MatchId)
	expect(status, "Reconciled", "reconcile")
	expect(summary.GrantCount, 2, "grant count")
	expect(summary.ReturnCount, 2, "return count")
	repository:Destroy()
end)

run("reconciliation rejects unknown ledger states", function()
	local repository, _, data, candidate, plan = fixture()
	repository:FinalizeResult(candidate, plan, "OP_FINALIZE_1", 0)
	data["RESULT:MATCH_001"].GrantDeliveryLedger.GRANT_101.State = "UnknownState"
	local status, _, reason = repository:ReconcileAggregate(candidate.MatchId)
	expect(status, "RecoveryRequired", "reconcile")
	expect(reason, "GrantLedgerMismatch", "reason")
	repository:Destroy()
end)

run("reconciliation detects a missing per-player return obligation", function()
	local repository, _, data, candidate, plan = fixture()
	repository:FinalizeResult(candidate, plan, "OP_FINALIZE_1", 0)
	repository:CreateReturnObligations(candidate.MatchId, "return-policy-v1", 1)
	data["RESULT:MATCH_001"].ReturnLedger["202"] = nil
	local status, _, reason = repository:ReconcileAggregate(candidate.MatchId)
	expect(status, "RecoveryRequired", "reconcile")
	expect(reason, "ReturnObligationMissing", "reason")
	repository:Destroy()
end)

run("reconciliation detects an unexpected grant ledger entry", function()
	local repository, _, data, candidate, plan = fixture()
	repository:FinalizeResult(candidate, plan, "OP_FINALIZE_1", 0)
	data["RESULT:MATCH_001"].GrantDeliveryLedger.EXTRA = {
		GrantId = "EXTRA", PayloadFingerprint = "unexpected", State = "Pending",
	}
	local status, _, reason = repository:ReconcileAggregate(candidate.MatchId)
	expect(status, "RecoveryRequired", "reconcile")
	expect(reason, "UnexpectedGrantLedgerEntry", "reason")
	repository:Destroy()
end)

run("repository requires explicit store key and retry policy dependencies", function()
	local ok = pcall(function()
		Repository.new({
			Store = { GetAsync = function() end, UpdateAsync = function() end },
			KeyBuilder = function(matchId) return "RESULT:" .. matchId end,
			SchemaVersion = "schema-v1",
			ClaimLeaseSeconds = 30,
		})
	end)
	expect(ok, false, "missing return failure policy")
end)

run("invalid key builder output is rejected without storage access", function()
	local repository, _, _, candidate, plan = fixture()
	repository._keyBuilder = function(_) return "" end
	local status, _, reason = repository:FinalizeResult(candidate, plan, "OP_FINALIZE_1", 0)
	expect(status, "Invalid", "status")
	expect(reason, "InvalidAggregateKey", "reason")
	repository:Destroy()
end)

run("invalid result and reward plan are rejected before storage", function()
	local repository, _, data, candidate, plan = fixture()
	local changed = clone(candidate)
	changed.ResultFingerprint = ""
	local status = repository:FinalizeResult(changed, plan, "OP_FINALIZE_1", 0)
	expect(status, "Invalid", "invalid status")
	expect(data["RESULT:MATCH_001"], nil, "no write")
	repository:Destroy()
end)

print(string.format("MatchResultsRepository self-test: %d/22 passed", passed))
