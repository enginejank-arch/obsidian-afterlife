--!strict
-- Pure matchmaking policy tests for OD-060/065/066/067/070.
local ServerScriptService = game:GetService("ServerScriptService")
local Policy = require(ServerScriptService:WaitForChild("RuinedSeasonServices"):WaitForChild("MatchmakingPolicy"))

local Config = { MatchMinimumPlayers = 2, PreferredPlayers = 12, MatchMaximumPlayers = 12, MatchmakingFillSeconds = 30 }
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
		table.insert(members, { UserId = firstUserId + index - 1, JoinOrder = index * 2, JoinedAt = queuedAt + index })
	end
	local kind = if size == 1 then "Solo" else "Party"
	return {
		GroupId = id,
		GroupKind = kind,
		GroupGeneration = 1,
		GroupRevision = 2,
		RoleEligibility = "ControllerOrSurvivor",
		LobbyId = "LOBBY_SHARED",
		LobbyRevision = 8,
		MapId = mapId,
		SourcePlaceId = 100,
		SourceJobId = "JOB_" .. id,
		QueuedAt = queuedAt,
		Members = members,
	}
end

run("full 12-player roster launches immediately with intact parties and party Threat eligibility", function()
	local groups = {
		group("PARTY_A", "HollowForest", 1000, 100, 3),
		group("PARTY_B", "HollowForest", 1001, 200, 3),
		group("PARTY_C", "HollowForest", 1002, 300, 3),
		group("SOLO_A", "HollowForest", 1003, 400, 1),
		group("SOLO_B", "HollowForest", 1004, 500, 1),
		group("SOLO_C", "HollowForest", 1005, 600, 1),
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

run("underfilled solo roster waits before the fill deadline", function()
	local groups = { group("SOLO_A", "AshglassFoundry", 3000, 401, 1) }
	local ok, result = Policy.BuildRoster(groups, "AshglassFoundry", 3029, Config)
	expect(ok, true, "policy result")
	expect(result.Launch, false, "must wait")
	expect(result.LaunchMode, "Waiting", "waiting mode")
end)

run("parties larger than three are rejected instead of becoming social-lobby groups", function()
	local invalid = group("INVALID_PARTY", "RookeryFairgrounds", 4000, 500, 4)
	local ok, _, reason = Policy.BuildRoster({ invalid }, "RookeryFairgrounds", 4030, Config)
	expect(ok, false, "oversized party")
	expect(reason, "InvalidQueueGroup", "invalid party reason")
end)

run("best-fit packing maximizes capacity and uses queue-age tie-breaks", function()
	local groups = {
		group("PARTY_OLD", "CinderlineRidge", 6000, 800, 3),
		group("PARTY_B", "CinderlineRidge", 6001, 900, 3),
		group("PARTY_C", "CinderlineRidge", 6002, 1000, 3),
		group("PARTY_TWO_A", "CinderlineRidge", 6003, 1100, 2),
		group("SOLO_A", "CinderlineRidge", 6004, 1200, 1),
		group("PARTY_TWO_B", "CinderlineRidge", 6005, 1300, 2),
		group("SOLO_B", "CinderlineRidge", 6006, 1400, 1),
	}
	local ok, result = Policy.BuildRoster(groups, "CinderlineRidge", 6030, Config)
	expect(ok, true, "policy result")
	expect(result.RosterSize, 12, "best-fit roster size")
	expect(result.LaunchMode, "Full", "full launch")
	expect(#result.SelectedGroups, 5, "oldest exact-fit group set")
	expect(result.SelectedGroups[1].GroupId, "PARTY_OLD", "oldest party wins tie")
	expect(result.SelectedGroups[4].GroupId, "PARTY_TWO_A", "earlier second party wins tie")
	expect(result.SelectedGroups[5].GroupId, "SOLO_A", "solo Controller candidate retained")
end)

run("four intact parties can form a full 12-player roster and party members remain Threat-eligible", function()
	local groups = {
		group("PARTY_A", "HollowForest", 7000, 1500, 3),
		group("PARTY_B", "HollowForest", 7001, 1600, 3),
		group("PARTY_C", "HollowForest", 7002, 1700, 3),
		group("PARTY_D", "HollowForest", 7003, 1800, 3),
	}
	local ok, result = Policy.BuildRoster(groups, "HollowForest", 7030, Config)
	expect(ok, true, "policy result")
	expect(result.RosterSize, 12, "roster size")
	expect(result.Launch, true, "party-only full launch")
	expect(result.LaunchMode, "Full", "launch mode")
	expect(#result.SelectedGroups, 4, "all intact parties selected")
	for _, member in ipairs(result.Roster) do
		expect(member.RoleEligibility, "ControllerOrSurvivor", "party member role eligibility")
	end
end)

run("legacy SurvivorOnly party queue snapshots normalize to Threat-eligible", function()
	local legacyParty = group("PARTY_LEGACY", "ForgottenValley", 7500, 1850, 2)
	legacyParty.RoleEligibility = "SurvivorOnly"
	local ok, result = Policy.BuildRoster({ legacyParty }, "ForgottenValley", 7530, Config)
	expect(ok, true, "policy result")
	expect(result.RosterSize, 2, "roster size")
	expect(result.Launch, true, "valid 1+1 party launch")
	expect(result.LaunchMode, "Underfilled", "underfilled mode")
	expect(result.SelectedGroups[1].RoleEligibility, "ControllerOrSurvivor", "normalized selected group")
	expect(result.Roster[1].RoleEligibility, "ControllerOrSurvivor", "normalized member metadata")
end)

run("unknown map identities are rejected", function()
	local ok, _, reason = Policy.BuildRoster({ group("SOLO_X", "GallowglassHotel", 8000, 1900, 1) }, "GallowglassHotel", 8000, Config)
	expect(ok, false, "unknown map")
	expect(reason, "InvalidMatchmakingInput", "unknown map reason")
end)

run("duplicate users across separate party groups are rejected", function()
	local a = group("PARTY_X", "HollowForest", 9000, 2000, 2)
	local b = group("SOLO_X", "HollowForest", 9001, 2000, 1)
	local ok, _, reason = Policy.BuildRoster({ a, b }, "HollowForest", 9001, Config)
	expect(ok, false, "duplicate user")
	expect(reason, "DuplicateQueuedUser", "duplicate user reason")
end)

print(string.format("MatchmakingPolicy self-test: %d/9 passed", passed))
