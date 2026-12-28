--!strict
-- Provider tests use service doubles only; no live DataStore is opened.
local Services = game:GetService("ServerScriptService"):WaitForChild("RuinedSeasonServices")
local Provider = require(Services:WaitForChild("RewardInboxStoreProvider"))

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
local function config()
	return {
		Enabled = true,
		StoreName = "TEST_REWARD_INBOX",
		Scope = "TEST",
		KeyPrefix = "U_",
		SchemaVersion = "TEST_INBOX_V1",
	}
end
local function store()
	return { GetAsync = function() return nil end, UpdateAsync = function(_self, _key, transform) return transform(nil) end }
end

run("disabled config fails closed without touching DataStoreService", function()
	local calls = 0
	local cfg = config()
	cfg.Enabled = false
	local provider = Provider.new({
		DataStoreService = { GetDataStore = function() calls += 1; return store() end },
		Config = cfg,
	})
	local opened, reason = provider:Open()
	expect(opened, false, "open")
	expect(reason, "RewardInboxStoreDisabled", "reason")
	expect(calls, 0, "store acquisition calls")
end)

run("enabled provider opens one namespaced user store", function()
	local calls = 0
	local fake = store()
	local provider = Provider.new({
		DataStoreService = {
			GetDataStore = function(_self, name: string, scope: string)
				calls += 1
				expect(name, "TEST_REWARD_INBOX", "store name")
				expect(scope, "TEST", "scope")
				return fake
			end,
		},
		Config = config(),
	})
	expect(provider:Open(), true, "open")
	expect(provider:Open(), true, "repeat open")
	expect(calls, 1, "single store acquisition")
	local deps, reason = provider:GetRepositoryDependencies()
	expect(reason, nil, "dependencies reason")
	expect(deps.Store, fake, "store")
	expect(deps.SchemaVersion, "TEST_INBOX_V1", "schema")
	expect(deps.KeyBuilder(42), "U_42", "user key")
	expect(deps.KeyBuilder(0), nil, "invalid user key")
	provider:Destroy()
end)

run("invalid configuration and DataStore failures remain explicit", function()
	local cfg = config()
	cfg.KeyPrefix = nil
	local provider = Provider.new({
		DataStoreService = { GetDataStore = function() return store() end },
		Config = cfg,
	})
	local opened, reason = provider:Open()
	expect(opened, false, "open invalid config")
	expect(reason, "RewardInboxStoreConfigurationInvalid", "invalid config reason")
	local failing = Provider.new({
		DataStoreService = { GetDataStore = function() error("InjectedStoreFailure") end },
		Config = config(),
	})
	local failed, failureReason = failing:Open()
	expect(failed, false, "open failure")
	expect(failureReason, "RewardInboxDataStoreUnavailable", "failure reason")
end)

print(string.format("RewardInboxStoreProvider self-test: %d/3 passed", passed))
