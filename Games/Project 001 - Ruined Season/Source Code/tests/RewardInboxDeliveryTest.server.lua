--!strict
-- Deterministic service-double tests. No live DataStore, Roblox economy or multiplayer calls.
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
	for key, child in pairs(value) do result[clone(key)] = clone(child) end
	return result
end

local function fixture(options: any?)
	local appliedGrants = {}
	local aggregate = {
		RecordRevision = 1,
		Result = { MatchId = "MATCH_INBOX_01", ResultId = "RESULT_INBOX_01" },
		RewardPlan = {
			RewardPlanId = "PLAN_INBOX_01",
			Grants = {
				{
					GrantId = "GRANT_INBOX_101",
					MatchId = "MATCH_INBOX_01",
					UserId = 101,
					PayloadFingerprint = "FP_INBOX_101",
					Payload = { Currency = 50, Experience = 10 },
				},
			},
		},
		GrantDeliveryLedger = {
			GRANT_INBOX_101 = {
				State = "Pending",
				AttemptCount = 0,
			},
		},
	}
	local repository = {}
	function repository:GetResult(matchId: string)
		if options and options.ResultUnavailable then return "Pending", nil, "InjectedReadFailure" end
		if matchId ~= aggregate.Result.MatchId then return "NotFound", nil, nil end
		return "Found", clone(aggregate), nil
	end
	function repository:ClaimGrant(matchId: string, grantId: string, claimIdentity: string, _revision: number)
		if matchId ~= aggregate.Result.MatchId or grantId ~= "GRANT_INBOX_101" then
			return "NotFound", nil, "UnknownGrant"
		end
		local entry = aggregate.GrantDeliveryLedger[grantId]
		if entry.State == "Applied" then return "AlreadyApplied", clone(aggregate), nil end
		entry.State = "Claimed"
		entry.ClaimIdentity = claimIdentity
		entry.ClaimUntil = 2000
		aggregate.RecordRevision += 1
		return "Claimed", clone(aggregate), nil
	end
	function repository:MarkGrantApplied(matchId: string, grantId: string, claimIdentity: string, profileRevision: number, _revision: number)
		local entry = aggregate.GrantDeliveryLedger[grantId]
		if entry.ClaimIdentity ~= claimIdentity then return "Conflict", clone(aggregate), "GrantClaimMismatch" end
		entry.State = "Applied"
		entry.ProfileRevision = profileRevision
		entry.ClaimIdentity = nil
		entry.ClaimUntil = nil
		aggregate.RecordRevision += 1
		return "Applied", clone(aggregate), nil
	end
	function repository:MarkGrantConflict(_matchId: string, _grantId: string, reasonCode: string, _revision: number)
		return "Conflict", clone(aggregate), reasonCode
	end
	function repository:ReleaseGrantClaim(_matchId: string, _grantId: string, _claimIdentity: string, _reason: string, _revision: number)
		return "Released", clone(aggregate), nil
	end

	local player = { UserId = 101 }
	local players = {}
	player.Parent = players
	function players:GetPlayerByUserId(userId: number)
		return if userId == player.UserId then player else nil
	end

	local playerData = {}
	function playerData:ApplyDurableRewardGrant(_player: any, grant: any)
		local existing = appliedGrants[grant.GrantId]
		if existing ~= nil then
			if existing ~= grant.PayloadFingerprint then return false, nil, "DurableGrantFingerprintConflict" end
			return true, 7, nil
		end
		appliedGrants[grant.GrantId] = grant.PayloadFingerprint
		return true, 7, nil
	end

	local inbox = {
		Entries = {
			{
				UserId = 101,
				MatchId = "MATCH_INBOX_01",
				GrantId = "GRANT_INBOX_101",
				PayloadFingerprint = if options and options.InboxFingerprint then options.InboxFingerprint else "FP_INBOX_101",
				State = "Pending",
			},
		},
		Applied = {},
		Conflicts = {},
	}
	function inbox:GetPending(userId: number)
		local entries = {}
		for _, entry in ipairs(self.Entries) do
			if entry.UserId == userId and entry.State == "Pending" then table.insert(entries, clone(entry)) end
		end
		return "Found", entries, nil
	end
	function inbox:MarkApplied(userId: number, grantId: string, fingerprint: string, profileRevision: number)
		self.Applied[grantId] = { UserId = userId, Fingerprint = fingerprint, ProfileRevision = profileRevision }
		for _, entry in ipairs(self.Entries) do
			if entry.GrantId == grantId then entry.State = "Applied" end
		end
		return "Applied", nil, nil
	end
	function inbox:MarkConflict(userId: number, grantId: string, fingerprint: string, reasonCode: string)
		self.Conflicts[grantId] = { UserId = userId, Fingerprint = fingerprint, Reason = reasonCode }
		for _, entry in ipairs(self.Entries) do
			if entry.GrantId == grantId then entry.State = "Conflict" end
		end
		return "Conflict", nil, reasonCode
	end

	local retry = {}
	function retry:GetStatus(_matchId: string, _grantId: string) return { LastAttempt = 0 } end
	function retry:GetIntervalSeconds() return 130 end
	function retry:ScheduleRewardRetry(_matchId: string, _grantId: string, _attempt: number, _callback: () -> ())
		return true, nil
	end

	local guid = 0
	local http = {}
	function http:GenerateGUID(_wrap: boolean)
		guid += 1
		return "WORKER_" .. tostring(guid)
	end
	local service = RewardService.new({
		Repository = repository,
		PlayerDataService = playerData,
		Players = players,
		HttpService = http,
		RewardRetryScheduler = retry,
		ClaimLeaseSeconds = 120,
		RewardInboxRepository = inbox,
		Clock = function() return 1000 end,
	})
	return service, player, aggregate, appliedGrants, inbox
end

run("later profile session discovers and applies a reward after MatchPlace restart", function()
	local service, player, aggregate, applied, inbox = fixture()
	-- No SetActiveMatch call occurs: discovery comes only from the durable inbox.
	local status, summary = service:OnProfileLoaded(player)
	expect(status, "Reconciled", "profile reconciliation")
	expect(summary.AttemptedMatches, 1, "attempted matches")
	expect(applied.GRANT_INBOX_101, "FP_INBOX_101", "durable grant fingerprint")
	expect(aggregate.GrantDeliveryLedger.GRANT_INBOX_101.State, "Applied", "authoritative grant ledger")
	expect(inbox.Applied.GRANT_INBOX_101.Fingerprint, "FP_INBOX_101", "inbox marked applied")
	service:Destroy()
end)

run("repeated profile reconciliation does not duplicate the grant", function()
	local service, player, _aggregate, applied = fixture()
	service:OnProfileLoaded(player)
	service:OnProfileLoaded(player)
	local count = 0
	for _ in pairs(applied) do count += 1 end
	expect(count, 1, "only one durable grant identity")
	service:Destroy()
end)

run("inbox fingerprint mismatch is quarantined and never granted", function()
	local service, player, _aggregate, applied, inbox = fixture({ InboxFingerprint = "ATTACKER_CHANGED_FP" })
	local status, summary = service:OnProfileLoaded(player)
	expect(status, "RecoveryRequired", "status")
	expect(summary.Conflicts, 1, "conflict count")
	expect(applied.GRANT_INBOX_101, nil, "no reward granted")
	expect(inbox.Conflicts.GRANT_INBOX_101.Reason, "RewardInboxImmutableFingerprintMismatch", "quarantine reason")
	service:Destroy()
end)

run("inbox entry without a finalized result remains pending and grants nothing", function()
	local service, player, _aggregate, applied, inbox = fixture({ ResultUnavailable = true })
	local status, summary = service:OnProfileLoaded(player)
	expect(status, "Pending", "status")
	expect(summary.PendingMatches, 1, "pending count")
	expect(applied.GRANT_INBOX_101, nil, "no speculative grant")
	expect(inbox.Entries[1].State, "Pending", "inbox retained")
	service:Destroy()
end)

print(string.format("RewardInboxDelivery self-test: %d/4 passed", passed))
