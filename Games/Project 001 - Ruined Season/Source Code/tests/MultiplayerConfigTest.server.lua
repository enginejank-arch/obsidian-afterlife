--!strict
-- OD-060/065/066 MultiplayerConfig boundary regression.
-- Run with test.project.json; uses copied config and no production services.

local ServerScriptService = game:GetService("ServerScriptService")
local Config = require(ServerScriptService:WaitForChild("RuinedSeasonServices"):WaitForChild("MultiplayerConfig"))

local passed = 0
local function expect(actual, expected, label)
	if actual ~= expected then
		error(string.format("%s: expected %s, got %s", label, tostring(expected), tostring(actual)))
	end
	passed += 1
end
local function validConfig()
	local value = table.clone(Config)
	value.LobbyPlaceId = 100
	value.MatchPlaceId = 200
	return value
end
local valid, reason = Config.Validate(validConfig())
expect(valid, true, "approved config values")
expect(reason, nil, "approved config reason")
expect(Config.RateLimits.QueueGroup.Capacity, 2, "queue action rate limit capacity")
expect(Config.RateLimits.QueueGroup.RefillPerSecond, 1 / 10, "queue action refill rate")
expect(Config.RateLimits.UnqueueGroup.Capacity, 2, "unqueue action rate limit capacity")
expect(Config.RateLimits.UnqueueGroup.RefillPerSecond, 1 / 5, "unqueue action refill rate")

local cases = {
	{ Field = "LobbyMinimumPlayers", Value = 0, Reason = "InvalidLobbyCapacityBounds" },
	{ Field = "LobbyMaximumPlayers", Value = 25, Reason = "InvalidLobbyCapacityBounds" },
	{ Field = "MatchMinimumPlayers", Value = 1, Reason = "InvalidStandardMatchPopulation" },
	{ Field = "MatchMaximumPlayers", Value = 13, Reason = "InvalidStandardMatchPopulation" },
	{ Field = "PreferredPlayers", Value = 10, Reason = "InvalidStandardMatchPopulation" },
	{ Field = "MatchmakingFillSeconds", Value = 29, Reason = "InvalidMatchmakingFillWindow" },
	{ Field = "ThreatCount", Value = 2, Reason = "InvalidThreatCount" },
}
for _, case in ipairs(cases) do
	local invalid = validConfig()
	invalid[case.Field] = case.Value
	local ok, errorCode = Config.Validate(invalid)
	expect(ok, false, case.Field .. " rejected")
	expect(errorCode, case.Reason, case.Field .. " reason")
end

print(string.format("MultiplayerConfig OD-060 tests passed: %d assertions", passed))
