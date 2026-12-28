--!strict
-- Deterministic service-double tests. These do not simulate live Roblox multiplayer.
local Services = game:GetService("ServerScriptService"):WaitForChild("RuinedSeasonServices")
local MatchResultsService = require(Services:WaitForChild("MatchResultsService"))
local RewardService = require(Services:WaitForChild("RewardService"))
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
local function resultFixture()
	local aggregate = nil
	local repository = {}
	function repository:FinalizeResult(candidate, plan, operationId, expectedRevision)
		if aggregate ~= nil then
			if aggregate.Result.ResultFingerprint == candidate.ResultFingerprint and aggregate.RewardPlan.Fingerprint == plan.Fingerprint then return "AlreadyFinalized", aggregate, nil end
			return "Conflict", nil, "ImmutableResultConflict"
		end
		if expectedRevision ~= 0 then return "Conflict", nil, "RevisionMismatch" end
		aggregate = { Result = candidate, RewardPlan = plan, RecordRevision = 1, GrantDeliveryLedger = {}, ReturnLedger = {} }
		for _, grant in ipairs(plan.Grants) do aggregate.GrantDeliveryLedger[grant.GrantId] = { State = "Pending", PayloadFingerprint = grant.PayloadFingerprint } end
		return "Finalized", aggregate, nil
	end
	function repository:GetResult(_)
		if aggregate then return "Found", aggregate, nil end
		return "NotFound", nil, nil
	end
	local builderCalls, planCalls = 0, 0
	local service = MatchResultsService.new({
		Repository = repository,
		BuildCandidate = function(record, outcome, snapshot)
			builderCalls += 1
			return { MatchId = record.MatchId, ResultId = "R1", ResultFingerprint = outcome .. snapshot.Marker,
				ResultDefinitionVersion = "injected", ResultRevision = 1, RosterRevision = 1,
				Participants = { { UserId = 10, Role = "Survivor" } } }
		end,
		ValidateCandidate = function(candidate) return candidate.MatchId == "M1", nil end,
		RewardPolicy = { BuildRewardPlan = function()
			planCalls += 1
			return { RewardPlanId = "P1", RewardDefinitionVersion = "injected", Fingerprint = "FP1",
				Grants = { { GrantId = "G1", UserId = 10, PayloadFingerprint = "GF1", Payload = { Currency = 5 } } } }
		end },
		OperationIdFactory = function() return "M1:R1:finalize" end,
	})
	return service, repository, function() return builderCalls, planCalls, aggregate end
end
run("result and complete reward plan commit together", function()
	local service, _, counts = resultFixture()
	local status, aggregate = service:FinalizeMatch({ MatchId = "M1" }, "SurvivorVictory", { Marker = "A" })
	expect(status, "Finalized", "status"); expect(aggregate.Result.ResultId, "R1", "result id")
	expect(aggregate.RewardPlan.Grants[1].GrantId, "G1", "grant id")
	local builderCalls, planCalls = counts(); expect(builderCalls, 1, "builder calls"); expect(planCalls, 1, "plan calls")
	service:Destroy()
end)
run("uncertain finalization verifies an identical durable aggregate", function()
	local service, repository = resultFixture()
	local original = repository.FinalizeResult
	function repository:FinalizeResult(...)
		original(self, ...)
		return "Pending", nil, "WriteOutcomeUnknown"
	end
	local status, aggregate = service:FinalizeMatch({ MatchId = "M1" }, "SurvivorVictory", { Marker = "A" })
	expect(status, "AlreadyFinalized", "verified status"); expect(aggregate.Result.ResultId, "R1", "stored result")
	service:Destroy()
end)
run("conflicting result identity is never overwritten", function()
	local service, repository = resultFixture()
	service:FinalizeMatch({ MatchId = "M1" }, "SurvivorVictory", { Marker = "A" })
	local second = MatchResultsService.new({
		Repository = repository,
		BuildCandidate = function(record, outcome, snapshot)
			return { MatchId = record.MatchId, ResultId = "R2", ResultFingerprint = outcome .. snapshot.Marker,
				ResultDefinitionVersion = "injected", ResultRevision = 1, RosterRevision = 1,
				Participants = { { UserId = 10, Role = "Survivor" } } }
		end,
		ValidateCandidate = function() return true end,
		RewardPolicy = { BuildRewardPlan = function()
			return { RewardPlanId = "P2", RewardDefinitionVersion = "injected", Fingerprint = "FP2", Grants = {} }
		end },
		OperationIdFactory = function() return "M1:R2:finalize" end,
	})
	local status, _, reason = second:FinalizeMatch({ MatchId = "M1" }, "ThreatVictory", { Marker = "B" })
	expect(status, "Conflict", "status"); expect(reason, "ImmutableResultConflict", "reason")
	service:Destroy(); second:Destroy()
end)
local function rewardFixture()
	local aggregate = {
		RecordRevision = 1,
		RewardPlan = { Grants = { { GrantId = "G1", UserId = 10, PayloadFingerprint = "FP1", Payload = { Currency = 5 } } } },
		GrantDeliveryLedger = { G1 = { State = "Pending", PayloadFingerprint = "FP1" } },
	}
	local repository = {}
	function repository:GetResult(_) return "Found", aggregate, nil end
	function repository:ClaimGrant(_, grantId, claimIdentity, expectedRevision)
		if expectedRevision ~= aggregate.RecordRevision then return "Conflict", nil, "RevisionMismatch" end
		local entry = aggregate.GrantDeliveryLedger[grantId]
		if entry.State == "Applied" then return "Applied", aggregate, nil end
		entry.State = "Claimed"; entry.ClaimIdentity = claimIdentity; aggregate.RecordRevision += 1
		return "Claimed", aggregate, nil
	end
	function repository:MarkGrantApplied(_, grantId, claimIdentity, profileRevision, expectedRevision)
		if expectedRevision ~= aggregate.RecordRevision then return "Conflict", nil, "RevisionMismatch" end
		local entry = aggregate.GrantDeliveryLedger[grantId]
		if entry.ClaimIdentity ~= claimIdentity then return "Conflict", nil, "ClaimMismatch" end
		entry.State = "Applied"; entry.ProfileRevision = profileRevision; aggregate.RecordRevision += 1
		return "Applied", aggregate, nil
	end
	function repository:MarkGrantConflict() return "Conflict", aggregate, nil end
	local player = { UserId = 10 }
	local players = {}; function players:GetPlayerByUserId(userId) return if userId == 10 then player else nil end
	local playerData = {}; function playerData:ApplyDurableRewardGrant(_, envelope) return envelope.PayloadFingerprint == "FP1", 9, nil end
	local profiles = { ProfileLoaded = { Event = { Connect = function() return { Disconnect = function() end } end } } }
	function profiles:IsLoaded(_) return true end
	local http = { GenerateGUID = function() return "CLAIM1" end }
	local service = RewardService.new({ Repository = repository, PlayerDataService = playerData, Players = players,
		ProfileSessionService = profiles, HttpService = http, ScheduleRetry = function() return true end })
	return service, aggregate, players, profiles, playerData
end
run("reward delivery claims then applies durable profile grant", function()
	local service, aggregate = rewardFixture()
	local status, summary = service:DeliverPending("M1")
	expect(status, "Complete", "status"); expect(summary.Applied, 1, "applied count")
	expect(aggregate.GrantDeliveryLedger.G1.State, "Applied", "ledger"); service:Destroy()
end)
run("offline participant remains pending without user-id-only mutation", function()
	local service, aggregate, players = rewardFixture()
	function players:GetPlayerByUserId(_) return nil end
	local status, summary = service:DeliverPending("M1")
	expect(status, "Pending", "status"); expect(summary.SkippedOffline, 1, "offline count")
	expect(aggregate.GrantDeliveryLedger.G1.State, "Pending", "ledger"); service:Destroy()
end)
run("unloaded profile preserves the durable grant", function()
	local service, aggregate, _, profiles = rewardFixture()
	function profiles:IsLoaded(_) return false end
	local status, summary = service:DeliverPending("M1")
	expect(status, "Pending", "status"); expect(summary.Pending, 1, "pending count")
	expect(aggregate.GrantDeliveryLedger.G1.State, "Pending", "ledger"); service:Destroy()
end)
run("another worker's live claim is not applied twice", function()
	local service, aggregate = rewardFixture()
	function service._repository:ClaimGrant(_, _, _, _) return "AlreadyClaimed", aggregate, nil end
	local status, summary = service:DeliverPending("M1")
	expect(status, "Pending", "status"); expect(summary.Pending, 1, "pending count"); service:Destroy()
end)
run("profile fingerprint conflict is surfaced for recovery", function()
	local service, _, _, _, playerData = rewardFixture()
	function playerData:ApplyDurableRewardGrant(_, _) return false, nil, "DurableGrantFingerprintConflict" end
	local status, summary = service:DeliverPending("M1")
	expect(status, "RecoveryRequired", "status"); expect(summary.Conflict, 1, "conflict count"); service:Destroy()
end)

run("pending grant schedules retry through injected policy", function()
	local service, _, _, _, playerData = rewardFixture()
	local scheduled = false
	function playerData:ApplyDurableRewardGrant(_, _) return false, nil, "PersistencePending" end
	function service._scheduleRetry(_, _, callback) scheduled = true; return true end
	local status = service:DeliverPending("M1")
	expect(status, "Pending", "pending status")
	expect(scheduled, true, "retry scheduled")
	service:Destroy()
end)

run("pending reward-policy facts defer result commitment without writing an aggregate", function()
	local attemptedWrite = false
	local repository = {
		FinalizeResult = function()
			attemptedWrite = true
			return "Finalized", {}, nil
		end,
		GetResult = function()
			return "NotFound", nil, nil
		end,
	}
	local service = MatchResultsService.new({
		Repository = repository,
		BuildCandidate = function(record)
			return { MatchId = record.MatchId, ResultId = "R_PENDING",
				ResultFingerprint = "FP_PENDING", ResultRevision = 1,
				RosterRevision = 1, Participants = {} }
		end,
		ValidateCandidate = function() return true, nil end,
		RewardPolicy = {
			BuildRewardPlan = function()
				return nil, "RewardEligibilityNotFinalized", "Pending"
			end,
		},
		OperationIdFactory = function() return "OP_PENDING" end,
	})
	local status, aggregate, reason = service:FinalizeMatch(
		{ MatchId = "M_PENDING" }, "SurvivorVictory", { Marker = "pending" }
	)
	expect(status, "Pending", "status")
	expect(aggregate, nil, "aggregate")
	expect(reason, "RewardEligibilityNotFinalized", "reason")
	expect(attemptedWrite, false, "repository must not be written")
	service:Destroy()
end)

print(string.format("MatchResultsRewardIntegration self-test: %d/10 passed", passed))
