--!strict
-- OD-060/065/066 LobbyPolicy boundary regression.
-- Run with test.project.json; all state is in-memory.

local ServerScriptService = game:GetService("ServerScriptService")
local LobbyPolicy = require(ServerScriptService:WaitForChild("RuinedSeasonServices"):WaitForChild("LobbyPolicy"))

local passed = 0
local function expect(actual, expected, label)
	if actual ~= expected then
		error(string.format("%s: expected %s, got %s", label, tostring(expected), tostring(actual)))
	end
	passed += 1
end
local okOne = LobbyPolicy.ValidateCapacity(1)
local okTwentyFour = LobbyPolicy.ValidateCapacity(24)
local badZero = LobbyPolicy.ValidateCapacity(0)
local badTwentyFive = LobbyPolicy.ValidateCapacity(25)
expect(okOne, true, "one-player social lobby accepted")
expect(okTwentyFour, true, "24-player social lobby accepted")
expect(badZero, false, "zero-player lobby rejected")
expect(badTwentyFive, false, "25-player lobby rejected")

local function lobby(size)
	local members = {}
	for userId = 1, size do
		members[userId] = {
			UserId = userId,
			JoinOrder = userId,
			JoinedAt = 100 + userId,
			Ready = false,
		}
	end
	return {
		Id = "LOBBY_POLICY_TEST",
		Capacity = 24,
		Privacy = "Public",
		State = "Open",
		Revision = 1,
		HostUserId = 1,
		Members = members,
	}
end
local validOne = LobbyPolicy.ValidateLobby(lobby(1))
local validTwentyFour = LobbyPolicy.ValidateLobby(lobby(24))
local validTwentyFive = LobbyPolicy.ValidateLobby(lobby(25))
expect(validOne, true, "one-member social lobby validates")
expect(validTwentyFour, true, "24-member social lobby validates")
expect(validTwentyFive, false, "25-member social lobby rejected")

local canStart, reason = LobbyPolicy.CanStart(lobby(24), "AllReady")
expect(canStart, false, "social lobby cannot start as one match")
expect(reason, "PartyQueueRequired", "matchmaking owns match roster assembly")

print(string.format("LobbyPolicy OD-060 tests passed: %d assertions", passed))
