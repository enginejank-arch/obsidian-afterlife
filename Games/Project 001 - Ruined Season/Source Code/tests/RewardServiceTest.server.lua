--!strict
-- Durable RewardService tests use deterministic repository/profile/scheduler doubles.
local Services = game:GetService("ServerScriptService"):WaitForChild("RuinedSeasonServices")
local RewardService = require(Services:WaitForChild("RewardService"))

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
local function clone(value: any): any
	if typeof(value) ~= "table" then return value end
	local result = {}
	for key, child in pairs(value) do result[key] = clone(child) end
	return result
end

local function fixture()
	local players = {}
	local player = { UserId = 2001, Parent = players }
	players.Current = player
	function players:GetPlayerByUserId(userId: number)
		return if self.Current and self.Current.UserId == userId then self.Current else nil
	end

	local grant = {
		GrantId = "MATCH_1:2001:REWARD_V1",
		UserId = 2001,
		PayloadFingerprint = "grant-fingerprint-1",
		Payload = {
			MatchId = "MATCH_1",
			ResultId = "RESULT_1",
			ResultRevision = 1,
			ResultFingerprint = "result-fingerprint-1",
			UserId = 2001,
			Currency = 25,
			Experience = 10,
		},
	}
	local aggregate = {
		MatchId = "MATCH_1",
		RecordRevision = 1,
		RewardPlan = { Grants = { grant } },
		GrantDeliveryLedger = {
			[grant.GrantId] = {
				GrantId = grant.GrantId,
				UserId = 2001,
				PayloadFingerprint = grant.PayloadFingerprint,
				State = "Pending",
				AttemptCount = 0,
			},
		},
	}
	local now = 1000
	local repository = { Aggregate = aggregate, ClaimCalls = 0 }
	function repository:GetResult(_matchId: string)
		return "Found", clone(self.Aggregate), nil
	end
	function repository:ClaimGrant(matchId: string, grantId: string, claimIdentity: string, expectedRevision: number)
		self.ClaimCalls += 1
		local entry = self.Aggregate.GrantDeliveryLedger[grantId]
		if entry.State == "Applied" then return "Applied", clone(self.Aggregate), nil end
		if entry.State == "Claimed" and entry.ClaimUntil > now then return "AlreadyClaimed", clone(self.Aggregate), nil end
		if self.Aggregate.RecordRevision ~= expectedRevision then return "Conflict", clone(self.Aggregate), "RevisionMismatch" end
		entry.State = "Claimed"
		entry.ClaimIdentity = claimIdentity
		entry.ClaimUntil = now + 30
		entry.AttemptCount += 1
		self.Aggregate.RecordRevision += 1
		return "Claimed", clone(self.Aggregate), nil
	end
	function repository:MarkGrantApplied(matchId: string, grantId: string, claimIdentity: string, profileRevision: number, expectedRevision: number)
		local entry = self.Aggregate.GrantDeliveryLedger[grantId]
		if entry.ClaimIdentity ~= claimIdentity or self.Aggregate.RecordRevision ~= expectedRevision then
			return "Conflict", clone(self.Aggregate), "GrantClaimMismatch"
		end
		entry.State = "Applied"
		entry.ProfileRevision = profileRevision
		entry.ClaimUntil = nil
		self.Aggregate.RecordRevision += 1
		return "Applied", clone(self.Aggregate), nil
	end
	function repository:MarkGrantConflict(matchId: string, grantId: string, reasonCode: string, expectedRevision: number)
		if self.Aggregate.RecordRevision ~= expectedRevision then return "Conflict", clone(self.Aggregate), "RevisionMismatch" end
		local entry = self.Aggregate.GrantDeliveryLedger[grantId]
		entry.State = "Conflict"
		entry.LastReason = reasonCode
		self.Aggregate.RecordRevision += 1
		return "Conflict", clone(self.Aggregate), nil
	end
	function repository:ReleaseGrantClaim(matchId: string, grantId: string, claimIdentity: string, reasonCode: string, expectedRevision: number)
		local entry = self.Aggregate.GrantDeliveryLedger[grantId]
		if self.Aggregate.RecordRevision ~= expectedRevision or entry.ClaimIdentity ~= claimIdentity then
			return "Conflict", clone(self.Aggregate), "GrantClaimMismatch"
		end
		entry.State = "Pending"
		entry.ClaimIdentity = nil
		entry.ClaimUntil = nil
		entry.LastReason = reasonCode
		self.Aggregate.RecordRevision += 1
		return "Released", clone(self.Aggregate), nil
	end

	local playerData = { Calls = 0, Failure = nil, ProfileRevision = 8 }
	function playerData:ApplyDurableRewardGrant(targetPlayer: any, envelope: any)
		self.Calls += 1
		expect(targetPlayer.UserId, 2001, "target user")
		expect(envelope.GrantId, grant.GrantId, "grant id")
		expect(envelope.PayloadFingerprint, grant.PayloadFingerprint, "payload fingerprint")
		if self.Failure ~= nil then return false, nil, self.Failure end
		return true, self.ProfileRevision, nil
	end

	local scheduled = {}
	local retry = { LastAttempt = {}, IntervalSeconds = 60, MaximumAttempts = 3 }
	function retry:GetIntervalSeconds() return self.IntervalSeconds end
	function retry:GetStatus(matchId: string, grantId: string)
		return { LastAttempt = self.LastAttempt[grantId] or 0 }
	end
	function retry:ScheduleRewardRetry(matchId: string, grantId: string, attempt: number, callback: () -> ())
		if attempt > self.MaximumAttempts then return false, "RetryAttemptsExhausted" end
		if scheduled[grantId] ~= nil then return false, "RetryAlreadyScheduled" end
		self.LastAttempt[grantId] = attempt
		scheduled[grantId] = callback
		return true, nil
	end
	local service = RewardService.new({
		Repository = repository,
		PlayerDataService = playerData,
		Players = players,
		HttpService = { Next = 0, GenerateGUID = function(self) self.Next += 1; return "CLAIM_ID_" .. tostring(self.Next) end },
		RewardRetryScheduler = retry,
		ClaimLeaseSeconds = 30,
		Clock = function() return now end,
	})
	return {
		Service = service,
		Repository = repository,
		Players = players,
		Player = player,
		PlayerData = playerData,
		Retry = retry,
		Scheduled = scheduled,
		Grant = grant,
		SetClock = function(value: number) now = value end,
	}
end

run("constructor requires retry interval to cover durable claim lease", function()
	local f = fixture()
	f.Service:Destroy()
	local ok, reason = pcall(function()
		RewardService.new({
			Repository = f.Repository,
			PlayerDataService = f.PlayerData,
			Players = f.Players,
			HttpService = { GenerateGUID = function() return "ID" end },
			RewardRetryScheduler = {
				GetIntervalSeconds = function() return 10 end,
				GetStatus = function() return {} end,
				ScheduleRewardRetry = function() return true end,
			},
			ClaimLeaseSeconds = 30,
		})
	end)
	expect(ok, false, "short retry interval")
	expect(string.find(tostring(reason), "RewardRetryIntervalMustCoverClaimLease", 1, true) ~= nil, true, "validation reason")
end)

run("SetActiveMatch gates delivery until aggregate is activated", function()
	local f = fixture()
	local status, _, reason = f.Service:DeliverPending("MATCH_1")
	expect(status, "Unavailable", "status")
	expect(reason, "MatchNotActivated", "reason")
	expect(f.Service:SetActiveMatch("MATCH_1"), true, "activate")
end)

run("durable grant is applied and ledger completed without legacy recalculation", function()
	local f = fixture()
	f.Service:SetActiveMatch("MATCH_1")
	local status, summary = f.Service:DeliverPending("MATCH_1")
	expect(status, "Complete", "status")
	expect(summary.Applied, 1, "applied count")
	expect(f.PlayerData.Calls, 1, "profile apply count")
	expect(f.Repository.Aggregate.GrantDeliveryLedger[f.Grant.GrantId].State, "Applied", "ledger state")
	expect(f.Service:DeliverPending("MATCH_1"), "Complete", "repeat delivery")
	expect(f.PlayerData.Calls, 1, "idempotent repeat count")
end)

run("offline player remains pending and is retried independently", function()
	local f = fixture()
	f.Players.Current = nil
	f.Service:SetActiveMatch("MATCH_1")
	local status = f.Service:DeliverPending("MATCH_1")
	expect(status, "Pending", "status")
	expect(f.Repository.ClaimCalls, 0, "no claim while offline")
	expect(f.Scheduled[f.Grant.GrantId] ~= nil, true, "scheduled retry")
	f.Players.Current = f.Player
	local callback = f.Scheduled[f.Grant.GrantId]
	f.Scheduled[f.Grant.GrantId] = nil
	callback()
	expect(f.Repository.Aggregate.GrantDeliveryLedger[f.Grant.GrantId].State, "Applied", "ledger after rejoin")
end)

run("transient profile failure releases matching claim before scheduling retry", function()
	local f = fixture()
	f.PlayerData.Failure = "PersistencePending"
	f.Service:SetActiveMatch("MATCH_1")
	local status = f.Service:DeliverPending("MATCH_1")
	expect(status, "Pending", "status")
	local entry = f.Repository.Aggregate.GrantDeliveryLedger[f.Grant.GrantId]
	expect(entry.State, "Pending", "released ledger state")
	expect(entry.ClaimIdentity, nil, "claim identity cleared")
	expect(entry.LastReason, "PersistencePending", "release reason")
	expect(f.Scheduled[f.Grant.GrantId] ~= nil, true, "retry scheduled")
	f.PlayerData.Failure = nil
	local callback = f.Scheduled[f.Grant.GrantId]
	f.Scheduled[f.Grant.GrantId] = nil
	callback()
	expect(f.Repository.Aggregate.GrantDeliveryLedger[f.Grant.GrantId].State, "Applied", "retried ledger")
	expect(f.PlayerData.Calls, 2, "profile call count")
end)

run("unclassified profile failure keeps claim until lease expiry before replay", function()
	local f = fixture()
	f.PlayerData.Failure = "UnexpectedProfileOutcome"
	f.Service:SetActiveMatch("MATCH_1")
	local status, _, reason = f.Service:DeliverPending("MATCH_1")
	expect(status, "Pending", "status")
	expect(reason, "UnexpectedProfileOutcome", "reason")
	local entry = f.Repository.Aggregate.GrantDeliveryLedger[f.Grant.GrantId]
	expect(entry.State, "Claimed", "ambiguous claim retained")
	expect(entry.ClaimIdentity, "CLAIM_ID_1", "claim identity retained")
	expect(entry.LastReason, nil, "no false release reason")
	expect(f.Scheduled[f.Grant.GrantId] ~= nil, true, "reconciliation scheduled")
	f.SetClock(1031)
	f.PlayerData.Failure = nil
	local callback = f.Scheduled[f.Grant.GrantId]
	f.Scheduled[f.Grant.GrantId] = nil
	callback()
	expect(f.Repository.Aggregate.GrantDeliveryLedger[f.Grant.GrantId].State, "Applied", "replayed ledger")
	expect(f.Repository.Aggregate.GrantDeliveryLedger[f.Grant.GrantId].ClaimIdentity, nil, "completed claim cleared")
	expect(f.PlayerData.Calls, 2, "profile apply attempts")
end)

run("profile fingerprint conflict moves durable grant to Conflict", function()
	local f = fixture()
	f.PlayerData.Failure = "DurableGrantFingerprintConflict"
	f.Service:SetActiveMatch("MATCH_1")
	local status, _, reason = f.Service:DeliverPending("MATCH_1")
	expect(status, "RecoveryRequired", "status")
	expect(reason, "RewardGrantConflict", "reason")
	expect(f.Repository.Aggregate.GrantDeliveryLedger[f.Grant.GrantId].State, "Conflict", "ledger state")
	expect(f.Scheduled[f.Grant.GrantId], nil, "no retry for immutable conflict")
end)

run("another worker claim is not stolen before its durable lease expires", function()
	local f = fixture()
	local entry = f.Repository.Aggregate.GrantDeliveryLedger[f.Grant.GrantId]
	entry.State = "Claimed"
	entry.ClaimIdentity = "OTHER_WORKER"
	entry.ClaimUntil = 1020
	f.Service:SetActiveMatch("MATCH_1")
	local status = f.Service:DeliverPending("MATCH_1")
	expect(status, "Pending", "status")
	expect(f.Repository.ClaimCalls, 0, "claim not stolen")
	expect(f.Scheduled[f.Grant.GrantId] ~= nil, true, "reconcile scheduled")
end)

run("profile-loaded event reconciles an offline participant's pending grant", function()
	local f = fixture()
	f.Players.Current = nil
	f.Service:SetActiveMatch("MATCH_1")
	expect(f.Service:DeliverPending("MATCH_1"), "Pending", "offline delivery")
	f.Players.Current = f.Player
	local status, summary = f.Service:OnProfileLoaded(f.Player)
	expect(status, "Reconciled", "profile load status")
	expect(summary.AttemptedMatches, 1, "attempted match count")
	expect(f.Repository.Aggregate.GrantDeliveryLedger[f.Grant.GrantId].State, "Applied", "ledger applied")
	expect(f.PlayerData.Calls, 1, "profile call count")
end)

run("claim release refuses a stale or different claim identity", function()
	local f = fixture()
	f.Service:SetActiveMatch("MATCH_1")
	local entry = f.Repository.Aggregate.GrantDeliveryLedger[f.Grant.GrantId]
	entry.State = "Claimed"
	entry.ClaimIdentity = "REAL_CLAIM"
	local status, _, reason = f.Repository:ReleaseGrantClaim(
		"MATCH_1", f.Grant.GrantId, "STALE_CLAIM", "PersistencePending", 1
	)
	expect(status, "Conflict", "release status")
	expect(reason, "GrantClaimMismatch", "reason")
	expect(entry.State, "Claimed", "claim preserved")
end)

print(string.format("RewardService self-test: %d/10 passed", passed))
