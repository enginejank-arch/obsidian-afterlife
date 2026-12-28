--!strict
-- MatchResultsStoreProvider tests use only an injected service double.
local Services = game:GetService("ServerScriptService"):WaitForChild("RuinedSeasonServices")
local Provider = require(Services:WaitForChild("MatchResultsStoreProvider"))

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
		StoreName = "TEST_ONLY_MATCH_RESULTS",
		Scope = "TEST_ONLY_SCOPE",
		KeyPrefix = "test:match-result:",
		SchemaVersion = "TEST_SCHEMA_V1",
		ClaimLeaseSeconds = 45,
	}
end

local function fakeStore()
	return {
		GetAsync = function() return nil end,
		UpdateAsync = function(_key: string, transform: (any) -> any)
			return transform(nil)
		end,
	}
end

run("missing storage identity remains unavailable and does not open a default store", function()
	local calls = 0
	local provider = Provider.new({
		DataStoreService = {
			GetDataStore = function()
				calls += 1
				return fakeStore()
			end,
		},
		Config = {},
	})
	local opened, reason = provider:Open()
	expect(opened, false, "open")
	expect(reason, "MatchResultsStoreNameRequired", "reason")
	expect(calls, 0, "GetDataStore call count")
	local ready, readinessReason = provider:GetReadiness()
	expect(ready, false, "readiness")
	expect(readinessReason, "MatchResultsStoreNameRequired", "readiness reason")
end)

run("all storage identity and schema fields are required", function()
	for _, field in ipairs({ "StoreName", "Scope", "KeyPrefix", "SchemaVersion", "ClaimLeaseSeconds" }) do
		local cfg = config()
		cfg[field] = nil
		local provider = Provider.new({
			DataStoreService = { GetDataStore = function() return fakeStore() end },
			Config = cfg,
		})
		local opened, reason = provider:Open()
		expect(opened, false, field .. " missing")
		expect(typeof(reason), "string", field .. " reason")
	end
end)

run("DataStore acquisition failure is reported and can be retried", function()
	local unavailable = true
	local store = fakeStore()
	local calls = 0
	local provider = Provider.new({
		DataStoreService = {
			GetDataStore = function(_self, name: string, scope: string)
				calls += 1
				expect(name, "TEST_ONLY_MATCH_RESULTS", "store name")
				expect(scope, "TEST_ONLY_SCOPE", "scope")
				if unavailable then error("InjectedDataStoreFailure") end
				return store
			end,
		},
		Config = config(),
	})
	local first, firstReason = provider:Open()
	expect(first, false, "first open")
	expect(firstReason, "MatchResultsDataStoreUnavailable", "first failure")
	unavailable = false
	local second, secondReason = provider:Open()
	expect(second, true, "second open")
	expect(secondReason, nil, "second reason")
	expect(calls, 2, "GetDataStore retry count")
end)

run("provider opens one configured store and caches the handle", function()
	local calls = 0
	local store = fakeStore()
	local provider = Provider.new({
		DataStoreService = {
			GetDataStore = function()
				calls += 1
				return store
			end,
		},
		Config = config(),
	})
	expect(provider:Open(), true, "first open")
	expect(provider:Open(), true, "repeat open")
	expect(calls, 1, "store acquisition count")
	local ready, reason = provider:GetReadiness()
	expect(ready, true, "readiness")
	expect(reason, nil, "readiness reason")
end)

run("repository dependencies use explicit schema, lease and collision namespace", function()
	local store = fakeStore()
	local provider = Provider.new({
		DataStoreService = { GetDataStore = function() return store end },
		Config = config(),
	})
	local before, beforeReason = provider:GetRepositoryDependencies()
	expect(before, nil, "dependencies before open")
	expect(beforeReason, "MatchResultsStoreNotOpened", "before-open reason")
	expect(provider:Open(), true, "open")
	local dependencies, reason = provider:GetRepositoryDependencies()
	expect(reason, nil, "dependencies reason")
	expect(dependencies.Store, store, "store handle")
	expect(dependencies.SchemaVersion, "TEST_SCHEMA_V1", "schema version")
	expect(dependencies.ClaimLeaseSeconds, 45, "claim lease")
	expect(dependencies.KeyBuilder("match-123"), "test:match-result:match-123", "generated key")
	expect(dependencies.KeyBuilder(""), nil, "empty match id")
	expect(dependencies.KeyBuilder(string.rep("x", 65)), nil, "oversized match id")
end)

run("store identity diagnostics exclude the DataStore handle", function()
	local provider = Provider.new({
		DataStoreService = { GetDataStore = function() return fakeStore() end },
		Config = config(),
	})
	local identity, reason = provider:GetStoreIdentity()
	expect(reason, nil, "identity reason")
	expect(identity.StoreName, "TEST_ONLY_MATCH_RESULTS", "store name")
	expect(identity.Scope, "TEST_ONLY_SCOPE", "scope")
	expect(identity.KeyPrefix, "test:match-result:", "prefix")
	expect(identity.Store, nil, "no store handle leaked")
end)

run("destroy is idempotent and permanently closes the provider", function()
	local provider = Provider.new({
		DataStoreService = { GetDataStore = function() return fakeStore() end },
		Config = config(),
	})
	expect(provider:Open(), true, "open")
	expect(provider:Destroy(), true, "destroy")
	expect(provider:Destroy(), true, "repeat destroy")
	local reopened, reason = provider:Open()
	expect(reopened, false, "reopen")
	expect(reason, "ServiceUnavailable", "reopen reason")
end)

print(string.format("MatchResultsStoreProvider self-test: %d/7 passed", passed))
