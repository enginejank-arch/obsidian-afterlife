--!strict
-- OD-070 role selection and five-map role catalog tests.
-- The party-independence scenario requires two connected Studio test clients.

local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")
local Services = ServerScriptService:WaitForChild("RuinedSeasonServices")
local RoleService = require(Services:WaitForChild("RoleService"))
local MapCatalog = require(Services:WaitForChild("MapCatalog"))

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

run("all five approved map/threat pairs resolve through MapCatalog", function()
	local expected = {
		HollowForest = { "Warden", "Warden" },
		ForgottenValley = { "Tempest", "DisasterController" },
		RookeryFairgrounds = { "Bellman", "Bellman" },
		AshglassFoundry = { "Breaker", "Breaker" },
		CinderlineRidge = { "Wildfire", "DisasterController" },
	}
	for mapId, values in pairs(expected) do
		local definition = MapCatalog.Get(mapId)
		expect(definition.ThreatArchetypeId, values[1], mapId .. " archetype")
		expect(MapCatalog.GetThreatRole(mapId), values[2], mapId .. " controller role")
	end
end)

local connected = Players:GetPlayers()
if #connected < 2 then
	warn("SKIP: party-independent RoleService assignment requires two connected Studio test clients")
else
	local roster = { connected[1], connected[2] }
	for _, player in ipairs(roster) do
		player:SetAttribute("RuinedSeasonTestPartyId", "TEST_PARTY_OD070")
	end

	local historyStore = {}
	function historyStore:GetSnapshot(userIds)
		local versions, histories = {}, {}
		for _, userId in ipairs(userIds) do
			versions[tostring(userId)] = 0
			histories[tostring(userId)] = { ThreatCount = 0, LastThreatAt = 0, WaitingSince = 1 }
		end
		return { Version = versions, Histories = histories }, nil
	end
	function historyStore:GetMatchSelection(_matchId)
		return nil, nil
	end
	function historyStore:CommitSelection(_version, userId, _matchId, _selectedAt)
		return true, userId, nil
	end
	function historyStore:ClearMatchSelection(_matchId)
		return true, nil
	end
	function historyStore:GetHistory(_userId)
		return { ThreatCount = 0 }, nil
	end

	local service = RoleService.new({
		Players = Players,
		Config = { MatchMinimumPlayers = 2, MatchMaximumPlayers = 12 },
		HistoryStore = historyStore,
		Clock = function() return 100 end,
		Random = { NextInteger = function(_, minimum, _maximum) return minimum end },
	})
	local waitingSince = {}
	for _, player in ipairs(roster) do waitingSince[player.UserId] = 1 end
	local mapIds = {
		"HollowForest",
		"ForgottenValley",
		"RookeryFairgrounds",
		"AshglassFoundry",
		"CinderlineRidge",
	}
	for _, mapId in ipairs(mapIds) do
		local matchId = "TEST_MATCH_OD070_" .. mapId
		local ok, assignments, reason = service:AssignRoles(roster, mapId, matchId, waitingSince)
		expect(ok, true, mapId .. " party roster assignment")
		expect(reason, nil, mapId .. " assignment reason")
		local threatCount, survivorCount = 0, 0
		local threatAssignment = nil
		for _, assignment in pairs(assignments) do
			if assignment.Role == "Threat" then
				threatCount += 1
				threatAssignment = assignment
			end
			if assignment.Role == "Survivor" then survivorCount += 1 end
		end
		expect(threatCount, 1, mapId .. " exactly one Threat")
		expect(survivorCount, 1, mapId .. " remaining party member is Survivor")
		expect(threatAssignment.ThreatRole, MapCatalog.GetThreatRole(mapId), mapId .. " map-specific ThreatRole")
		local expectedThreatUserId = math.min(roster[1].UserId, roster[2].UserId)
		expect(assignments[expectedThreatUserId].Role, "Threat", mapId .. " party member remains Threat-eligible")
		service:ClearAssignments(matchId)
		service:FinalizeMatch(matchId)
	end
	service:Destroy()
	for _, player in ipairs(roster) do
		player:SetAttribute("RuinedSeasonTestPartyId", nil)
	end
end

print(string.format("RoleService self-test: %d map-pair checks; party assignment %s",
	passed, if #connected >= 2 then "five map assignments executed" else "not run (requires 2 Studio clients)"))
