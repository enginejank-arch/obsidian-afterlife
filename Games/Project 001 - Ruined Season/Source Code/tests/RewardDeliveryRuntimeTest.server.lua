--!strict
-- Runtime gate tests. Production store enablement and live DataStore behavior are not exercised.
local Services = game:GetService("ServerScriptService"):WaitForChild("RuinedSeasonServices")
local Runtime = require(Services:WaitForChild("RewardDeliveryRuntime"))

local runtime = Runtime.new({
	DataStoreService = {},
	Players = { GetPlayers = function() return {} end },
	HttpService = {},
	PlayerDataService = {},
	ProfileSessionService = { ProfileLoaded = { Event = {} }, IsLoaded = function() return false end },
	ResultStoreConfig = { Enabled = false },
	RewardInboxStoreConfig = { Enabled = false },
	ReturnFailureConfig = {},
	RewardRetryConfig = {},
})
local started, reason = runtime:Start()
assert(started == false, "Runtime must not start with disabled result/inbox stores")
assert(reason == "DurableRewardStoresNotEnabled", "Expected explicit disabled-store reason")
local ready, readinessReason = runtime:GetReadiness()
assert(ready == false and readinessReason == "DurableRewardStoresNotEnabled", "Readiness must remain closed")
runtime:Destroy()
runtime:Destroy()
print("RewardDeliveryRuntime fail-closed self-test: passed")
