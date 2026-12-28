--!strict
-- OD-070 MatchBackend admission regression: party identity is not a Threat-role exclusion.
-- Run with test.project.json in Roblox Studio; uses synthetic roster snapshots and no live transfer.

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local ServerScriptService = game:GetService("ServerScriptService")
local MatchBackend = require(ServerScriptService:WaitForChild("RuinedSeasonServices"):WaitForChild("MatchBackend"))

local fakeConnection = { Disconnect = function() end }
local fakeSignal = {}
function fakeSignal:Connect(_callback)
	return fakeConnection
end
local fakeTeleportService = { TeleportInitFailed = fakeSignal }
local fakeRepository = {
	Read = function(_self, _lobbyId) return nil, nil end,
	Update = function(_self, _lobbyId, _transform) return true, nil end,
}
local config = {
	MatchPlaceId = 123,
	MatchMinimumPlayers = 2,
	MatchMaximumPlayers = 12,
	Validate = function(_self) return true, nil end,
}
local backend = MatchBackend.new({
	TeleportService = fakeTeleportService,
	Players = Players,
	HttpService = HttpService,
	MatchRecordRepository = fakeRepository,
	Config = config,
	Clock = function() return 100 end,
})

local passed = 0
local function expect(actual, expected, label)
	if actual ~= expected then
		error(string.format("%s: expected %s, got %s", label, tostring(expected), tostring(actual)))
	end
	passed += 1
end

local function partySnapshot(roleEligibility: string, partyCount: number, partySize: number)
	local members = {}
	local userId = 10000
	for partyIndex = 1, partyCount do
		for memberIndex = 1, partySize do
			table.insert(members, {
				UserId = userId,
				JoinOrder = #members + 1,
				JoinedAt = 10 + #members,
				GroupId = "PARTY_" .. tostring(partyIndex),
				GroupKind = "Party",
				GroupGeneration = 1,
				RoleEligibility = roleEligibility,
			})
			userId += 1
		end
	end
	return { Id = "LOBBY_OD070_" .. roleEligibility .. "_" .. tostring(partyCount), Members = members }
end

local validNew, reasonNew, rosterNew, entriesNew = backend:_validateSnapshot(partySnapshot("ControllerOrSurvivor", 1, 2))
expect(validNew, true, "new party role metadata accepted")
expect(reasonNew, nil, "new party reason")
expect(#rosterNew, 2, "new party roster size")
expect(#entriesNew, 2, "new party roster entries")

local validLegacy, reasonLegacy, rosterLegacy, entriesLegacy = backend:_validateSnapshot(partySnapshot("SurvivorOnly", 1, 2))
expect(validLegacy, true, "legacy party metadata accepted")
expect(reasonLegacy, nil, "legacy party reason")
expect(#rosterLegacy, 2, "legacy party roster size")
expect(entriesLegacy[1].RoleEligibility, "SurvivorOnly", "legacy metadata preserved for transfer compatibility")

local validFull, reasonFull, rosterFull, entriesFull = backend:_validateSnapshot(partySnapshot("ControllerOrSurvivor", 4, 3))
expect(validFull, true, "four intact parties form valid full roster")
expect(reasonFull, nil, "full party roster reason")
expect(#rosterFull, 12, "full roster size")
expect(#entriesFull, 12, "full roster entries")

local mixed = partySnapshot("ControllerOrSurvivor", 1, 2)
mixed.Members[2].RoleEligibility = "SurvivorOnly"
local validMixed, reasonMixed = backend:_validateSnapshot(mixed)
expect(validMixed, false, "mixed party eligibility rejected")
expect(reasonMixed, "InconsistentPartyRoster", "mixed party reason")

backend:Destroy()
print(string.format("MatchBackend OD-070 tests passed: %d assertions", passed))
