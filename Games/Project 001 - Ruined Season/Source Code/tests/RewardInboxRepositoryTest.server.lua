--!strict
-- Deterministic service-double tests. These do not exercise live DataStore or server recovery.
local Services = game:GetService("ServerScriptService"):WaitForChild("RuinedSeasonServices")
local Repository = require(Services:WaitForChild("RewardInboxRepository"))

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
local function fixture()
	local data = {}
	local store = { FailRead = false, FailWrite = false, LastOptions = nil }
	function store:GetAsync(key: string, options: any?)
		if self.FailRead then error("InjectedReadFailure") end
		self.LastOptions = options
		return clone(data[key])
	end
	function store:UpdateAsync(key: string, transform: (any) -> any)
		if self.FailWrite then error("InjectedWriteFailure") end
		local proposed = transform(clone(data[key]))
		if proposed ~= nil then data[key] = clone(proposed) end
		return clone(data[key])
	end
	local repository = Repository.new({
		Store = store,
		SchemaVersion = "TEST_REWARD_INBOX_V1",
		KeyBuilder = function(userId: number) return "TEST_USER:" .. tostring(userId) end,
		Clock = function() return 1000 end,
	})
	return repository, store, data
end
local function grant(userId: number, matchId: string, grantId: string, fingerprint: string)
	return {
		UserId = userId,
		MatchId = matchId,
		GrantId = grantId,
		PayloadFingerprint = fingerprint,
		Payload = { Currency = 100, Experience = 20 },
	}
end

run("publish creates a pending discovery record", function()
	local repository, _, data = fixture()
	local status, aggregate = repository:Publish(101, "MATCH_A", grant(101, "MATCH_A", "GRANT_A", "FP_A"))
	expect(status, "Published", "status")
	expect(aggregate.Revision, 1, "revision")
	expect(aggregate.Entries.GRANT_A.State, "Pending", "inbox state")
	expect(data["TEST_USER:101"].Entries.GRANT_A.PayloadFingerprint, "FP_A", "fingerprint persisted")
	repository:Destroy()
end)

run("repeat publish is idempotent and does not duplicate entries", function()
	local repository = fixture()
	local envelope = grant(101, "MATCH_A", "GRANT_A", "FP_A")
	expect(repository:Publish(101, "MATCH_A", envelope), "Published", "first")
	local status, aggregate = repository:Publish(101, "MATCH_A", envelope)
	expect(status, "AlreadyPublished", "repeat")
	expect(aggregate.Revision, 1, "revision unchanged")
	repository:Destroy()
end)

run("reused GrantId with a different fingerprint is a conflict", function()
	local repository = fixture()
	repository:Publish(101, "MATCH_A", grant(101, "MATCH_A", "GRANT_A", "FP_A"))
	local status, _, reason = repository:Publish(101, "MATCH_A", grant(101, "MATCH_A", "GRANT_A", "FP_CHANGED"))
	expect(status, "Conflict", "status")
	expect(reason, "RewardInboxGrantFingerprintConflict", "reason")
	repository:Destroy()
end)

run("PublishPlan fans immutable grants into independent user inboxes", function()
	local repository = fixture()
	local plan = {
		MatchId = "MATCH_A",
		Grants = {
			grant(101, "MATCH_A", "GRANT_A", "FP_A"),
			grant(202, "MATCH_A", "GRANT_B", "FP_B"),
		},
	}
	local status, summary = repository:PublishPlan("MATCH_A", plan)
	expect(status, "Published", "status")
	expect(summary.Published, 2, "published count")
	local firstStatus = repository:GetPending(101)
	local secondStatus = repository:GetPending(202)
	expect(firstStatus, "Found", "user 101 inbox")
	expect(secondStatus, "Found", "user 202 inbox")
	repository:Destroy()
end)

run("GetPending returns oldest pending entries and bypasses local read cache", function()
	local repository, store = fixture()
	repository:Publish(101, "MATCH_A", grant(101, "MATCH_A", "GRANT_A", "FP_A"))
	repository:Publish(101, "MATCH_B", grant(101, "MATCH_B", "GRANT_B", "FP_B"))
	local status, entries = repository:GetPending(101)
	expect(status, "Found", "status")
	expect(#entries, 2, "pending count")
	expect(entries[1].GrantId, "GRANT_A", "stable order")
	expect(store.LastOptions ~= nil, "DataStoreGetOptions supplied")
	if store.LastOptions ~= nil then
		expect(store.LastOptions.UseCache, false, "cache bypass")
	end
	repository:Destroy()
end)

run("applied inbox state is idempotent and no longer returned as pending", function()
	local repository = fixture()
	repository:Publish(101, "MATCH_A", grant(101, "MATCH_A", "GRANT_A", "FP_A"))
	local status, aggregate = repository:MarkApplied(101, "GRANT_A", "FP_A", 7)
	expect(status, "Applied", "mark applied")
	expect(aggregate.Entries.GRANT_A.State, "Applied", "state")
	local repeatStatus = repository:MarkApplied(101, "GRANT_A", "FP_A", 7)
	expect(repeatStatus, "AlreadyApplied", "repeat")
	local readStatus, entries = repository:GetPending(101)
	expect(readStatus, "Found", "read")
	expect(#entries, 0, "pending empty")
	repository:Destroy()
end)

run("fingerprint mismatch cannot mark a different grant as applied", function()
	local repository = fixture()
	repository:Publish(101, "MATCH_A", grant(101, "MATCH_A", "GRANT_A", "FP_A"))
	local status, _, reason = repository:MarkApplied(101, "GRANT_A", "FP_CHANGED", 7)
	expect(status, "Conflict", "status")
	expect(reason, "RewardInboxFingerprintMismatch", "reason")
	repository:Destroy()
end)

run("permanent conflict is removed from the retryable inbox", function()
	local repository = fixture()
	repository:Publish(101, "MATCH_A", grant(101, "MATCH_A", "GRANT_A", "FP_A"))
	local status, aggregate = repository:MarkConflict(101, "GRANT_A", "FP_A", "ImmutablePlanMismatch")
	expect(status, "Conflict", "status")
	expect(aggregate.Entries.GRANT_A.State, "Conflict", "state")
	local readStatus, entries = repository:GetPending(101)
	expect(readStatus, "Found", "read")
	expect(#entries, 0, "no longer pending")
	repository:Destroy()
end)

run("read and write uncertainty are not interpreted as absence or success", function()
	local repository, store = fixture()
	store.FailRead = true
	local readStatus = repository:GetPending(101)
	expect(readStatus, "Pending", "read failure")
	store.FailRead = false
	store.FailWrite = true
	local writeStatus = repository:Publish(101, "MATCH_A", grant(101, "MATCH_A", "GRANT_A", "FP_A"))
	expect(writeStatus, "Pending", "write failure")
	repository:Destroy()
end)

run("invalid user and mismatched plan are rejected", function()
	local repository = fixture()
	local status, _, reason = repository:Publish(0, "MATCH_A", grant(0, "MATCH_A", "GRANT_A", "FP_A"))
	expect(status, "Invalid", "invalid user status")
	expect(reason, "InvalidUserId", "invalid user reason")
	local planStatus = repository:PublishPlan("MATCH_A", { MatchId = "OTHER", Grants = {} })
	expect(planStatus, "Invalid", "mismatched plan")
	repository:Destroy()
end)

print(string.format("RewardInboxRepository self-test: %d/9 passed", passed))
