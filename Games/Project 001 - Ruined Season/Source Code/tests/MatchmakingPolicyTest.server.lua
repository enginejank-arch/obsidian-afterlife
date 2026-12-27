--!strict
-- Pure matchmaking policy tests for OD-060/065/066.
local ServerScriptService = game:GetService("ServerScriptService")
local Policy = require(ServerScriptService:WaitForChild("RuinedSeasonServices"):WaitForChild("MatchmakingPolicy"))

local Config = { MinimumPlayers = 2, PreferredPlayers = 12, MaximumPlayers = 12, MatchmakingFillSeconds = 30 }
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
local function group(id: string, mapId: string, queuedAt: number, firstUserId: number, size: number)
	local members = {}
	for index = 1, size do
		table.insert(members, { UserId = firstUserId + index - 1, JoinOrder = index, JoinedAt = queuedAt + index })
	end
	return {
		GroupId = id, LobbyId = id, LobbyRevision = 1, MapId = mapId,
		SourcePlaceId = 100, SourceJobId = "JOB_" .. id,
		QueuedAt = queuedAt, Members = members,
	}
end

run("full 12-player roster launches immediately before the fill deadline", function()
	local groups = {
		group("A", "HollowForest", 1000, 100, 6),
		group("B", "HollowForest", 1000, 200, 6),
	}
	local ok, result = Policy.BuildRoster(groups, "HollowForest", 1005, Config)
	expect(ok, true, "policy result")
	expect(result.RosterSize, 12, "roster size")
	expect(result.Launch, true, "immediate full launch")
	expect(result.LaunchMode, "Full", "launch mode")
end)

run("valid underfilled 1v1 roster launches at the 30-second deadline", function()
	local groups = {
		group("SOLO_A", "ForgottenValley", 2000, 301, 1),
		group("SOLO_B", "ForgottenValley", 2010, 302, 1),
	}
	local ok, result = Policy.BuildRoster(groups, "ForgottenValley", 2030, Config)
	expect(ok, true, "policy result")
	expect(result.RosterSize, 2, "roster size")
	expect(result.Launch, true, "underfilled launch")
	expect(result.LaunchMode, "Underfilled", "launch mode")
end)

run("underfilled roster waits before the fill deadline", function()
	local groups = { group("SOLO_A", "AshglassFoundry", 3000, 401, 1) }
	local ok, result = Policy.BuildRoster(groups, "AshglassFoundry", 3029, Config)
	expect(ok, true, "policy result")
	expect(result.Launch, false, "must wait")
	expect(result.LaunchMode, "Waiting", "waiting mode")
end)

run("groups larger than 12 remain intact and do not block a valid match", function()
	local groups = {
		group("OVERSIZED", "RookeryFairgrounds", 4000, 500, 13),
		group("SOLO_A", "RookeryFairgrounds", 4010, 600, 1),
		group("SOLO_B", "RookeryFairgrounds", 4011, 601, 1),
	}
	local ok, result = Policy.BuildRoster(groups, "RookeryFairgrounds", 4040, Config)
	expect(ok, true, "policy result")
	expect(result.RosterSize, 2, "valid roster size")
	expect(result.Launch, true, "valid match launches")
	expect(#result.SelectedGroups, 2, "only two solo groups selected")
	expect(#result.DeferredGroupIds, 1, "oversized group deferred")
	expect(result.DeferredGroupIds[1], "OVERSIZED", "whole oversized group preserved")
end)

run("unknown map identities are rejected", function()
	local ok, _, reason = Policy.BuildRoster({ group("X", "GallowglassHotel", 5000, 700, 1) }, "GallowglassHotel", 5000, Config)
	expect(ok, false, "unknown map")
	expect(reason, "InvalidMatchmakingInput", "unknown map reason")
end)

print(string.format("MatchmakingPolicy self-test: %d/5 passed", passed))
