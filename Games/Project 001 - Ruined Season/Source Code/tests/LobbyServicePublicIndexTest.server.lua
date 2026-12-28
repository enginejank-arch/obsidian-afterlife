--!strict
-- Verifies the public lobby index tracks all public/open transitions and does not
-- return private or terminal lobbies. Requires one connected Studio test player.
local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")
local Services = ServerScriptService:WaitForChild("RuinedSeasonServices")
local LobbyService = require(Services:WaitForChild("LobbyService"))

local player = Players:GetPlayers()[1]
assert(player ~= nil, "Run this test with one connected Studio test player")

local idSequence = 0
local service = LobbyService.new({
	Players = Players,
	HttpService = {
		GenerateGUID = function(_self, _wrap)
			idSequence += 1
			return "public-index-test-" .. tostring(idSequence)
		end,
	},
	Clock = os.clock,
	WallClock = os.time,
})

local function publicCount()
	local ok, snapshots, reason = service:GetPublicSnapshots()
	assert(ok, "Public lobby snapshot query failed: " .. tostring(reason))
	return #snapshots, snapshots
end

local created, firstSnapshot, createReason = service:CreateLobby(player, {
	Capacity = 2,
	Privacy = "Public",
})
assert(created and firstSnapshot ~= nil, "Public lobby creation failed: " .. tostring(createReason))
assert(publicCount() == 1, "New public lobby must be indexed")

local changedPrivate, privateSnapshot, privateReason = service:UpdateLobbySettings(player, {
	Capacity = 2,
	Privacy = "Private",
})
assert(changedPrivate and privateSnapshot.Privacy == "Private",
	"Public-to-private update failed: " .. tostring(privateReason))
assert(publicCount() == 0, "Private lobby must be excluded from public index")

local changedPublic, publicSnapshot, publicReason = service:UpdateLobbySettings(player, {
	Capacity = 2,
	Privacy = "Public",
})
assert(changedPublic and publicSnapshot.Privacy == "Public",
	"Private-to-public update failed: " .. tostring(publicReason))
assert(publicCount() == 1, "Private-to-public update must reinsert lobby")

local left, leftSnapshot, leaveReason = service:LeaveLobby(player)
assert(left and leftSnapshot.State == "Closed", "Last member leaving should close the lobby: " .. tostring(leaveReason))
assert(publicCount() == 0, "Closed lobby must be removed from public index")

local secondCreated, secondSnapshot, secondReason = service:CreateLobby(player, {
	Capacity = 2,
	Privacy = "Public",
})
assert(secondCreated and secondSnapshot ~= nil, "Second public lobby creation failed: " .. tostring(secondReason))
assert(publicCount() == 1, "Second public lobby must be indexed")

service:PlayerRemoving(player)
assert(publicCount() == 0, "PlayerRemoving closure must remove lobby from public index")

local destroyOk, destroyReason = service:Destroy(true)
assert(destroyOk, "LobbyService teardown failed: " .. tostring(destroyReason))
print("LobbyServicePublicIndexTest: create, privacy transitions, close, PlayerRemoving and teardown passed")
