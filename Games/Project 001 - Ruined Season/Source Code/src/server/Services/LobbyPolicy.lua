--!strict
-- RUINED_SEASON | LobbyPolicy
-- Pure validation rules for the authoritative Waiting Room lobby service.

local Config = require(script.Parent.MultiplayerConfig)
local MapCatalog = require(script.Parent:WaitForChild("MapCatalog"))

local LobbyPolicy = {}

-- Lobby capacity is social staging (1–24); standard match admission is 2–12.
-- Never reuse one set of bounds for both domains.
LobbyPolicy.MIN_PLAYERS = Config.MinimumPlayers
LobbyPolicy.PREFERRED_PLAYERS = Config.PreferredPlayers
LobbyPolicy.MAX_PLAYERS = Config.MaximumPlayers
LobbyPolicy.MIN_CAPACITY = Config.LobbyMinimumMembers
LobbyPolicy.MAX_CAPACITY = Config.LobbyMaximumMembers
LobbyPolicy.THREAT_COUNT = 1

LobbyPolicy.STATES = table.freeze({
	Open = true,
	Locked = true,
	Transferring = true,
	Closed = true,
})

local function isInteger(value: any): boolean
	return typeof(value) == "number"
		and value == value
		and value ~= math.huge
		and value ~= -math.huge
		and value % 1 == 0
end

function LobbyPolicy.ValidateCapacity(capacity: any): (boolean, string?)
	if not isInteger(capacity) then
		return false, "InvalidCapacity"
	end
	if capacity < LobbyPolicy.MIN_CAPACITY or capacity > LobbyPolicy.MAX_CAPACITY then
		return false, "InvalidCapacity"
	end
	return true, nil
end

function LobbyPolicy.ValidatePrivacy(privacy: any): (boolean, string?)
	if privacy ~= "Public" and privacy ~= "Private" then
		return false, "InvalidPrivacy"
	end
	return true, nil
end

function LobbyPolicy.ValidateSettings(settings: any): (boolean, string?)
	if typeof(settings) ~= "table" then
		return false, "InvalidSettings"
	end
	for key in pairs(settings) do
		if key ~= "Capacity" and key ~= "Privacy" then
			return false, "InvalidSettings"
		end
	end
	local capacityOk = LobbyPolicy.ValidateCapacity(settings.Capacity)
	if not capacityOk then
		return false, "InvalidCapacity"
	end
	local privacyOk = LobbyPolicy.ValidatePrivacy(settings.Privacy)
	if not privacyOk then
		return false, "InvalidPrivacy"
	end
	return true, nil
end

function LobbyPolicy.ValidateLobby(lobby: any): (boolean, string?)
	if typeof(lobby) ~= "table" then
		return false, "InvalidLobby"
	end
	if typeof(lobby.Id) ~= "string" or lobby.Id == "" then
		return false, "InvalidLobby"
	end
	local capacityOk = LobbyPolicy.ValidateCapacity(lobby.Capacity)
	if not capacityOk then
		return false, "InvalidCapacity"
	end
	local privacyOk = LobbyPolicy.ValidatePrivacy(lobby.Privacy)
	if not privacyOk then
		return false, "InvalidPrivacy"
	end
	if not LobbyPolicy.STATES[lobby.State] then
		return false, "InvalidLobbyState"
	end
	if lobby.MapId ~= nil and not MapCatalog.IsKnown(lobby.MapId) then
		return false, "InvalidMapId"
	end
	if not isInteger(lobby.Revision) or lobby.Revision < 1 then
		return false, "InvalidRevision"
	end
	if typeof(lobby.Members) ~= "table" then
		return false, "InvalidMembers"
	end

	local count = 0
	local hostFound = false
	local seen = {}
	for userId, member in pairs(lobby.Members) do
		count += 1
		if not isInteger(userId) or userId <= 0 or typeof(member) ~= "table" then
			return false, "InvalidMembers"
		end
		if seen[userId] or member.UserId ~= userId then
			return false, "InvalidMembers"
		end
		seen[userId] = true
		if typeof(member.JoinOrder) ~= "number" or not isInteger(member.JoinOrder) or member.JoinOrder < 1 then
			return false, "InvalidMembers"
		end
		if typeof(member.JoinedAt) ~= "number" or member.JoinedAt ~= member.JoinedAt
			or member.JoinedAt == math.huge or member.JoinedAt == -math.huge then
			return false, "InvalidMembers"
		end
		if typeof(member.Ready) ~= "boolean" then
			return false, "InvalidMembers"
		end
		if userId == lobby.HostUserId then
			hostFound = true
		end
	end

	-- Social membership may exceed one match's roster size. MatchmakingPolicy
	-- forms separate frozen 2–12 player rosters from whole parties.
	if count > lobby.Capacity or count > LobbyPolicy.MAX_CAPACITY then
		return false, "LobbyOverCapacity"
	end
	if count == 0 then
		if (lobby.State ~= "Transferring" and lobby.State ~= "Closed") or lobby.HostUserId ~= nil then
			return false, "InvalidEmptyLobby"
		end
	elseif lobby.HostUserId == nil then
		if lobby.State ~= "Transferring" then return false, "InvalidHost" end
	elseif not hostFound then
		return false, "InvalidHost"
	end
	return true, nil
end

-- Readiness is intentionally explicit. The design vault has not approved a
-- readiness policy; callers must inject "AllReady" rather than inherit a guess.
function LobbyPolicy.CanStart(lobby: any, readinessPolicy: string?): (boolean, string?)
	if typeof(lobby) ~= "table" or lobby.State ~= "Open" then
		return false, "LobbyNotOpen"
	end
	if readinessPolicy ~= "AllReady" then
		return false, "ReadinessPolicyRequired"
	end

	local count = 0
	for _, member in pairs(lobby.Members) do
		count += 1
		if typeof(member) ~= "table" or member.Ready ~= true then
			return false, "NotReady"
		end
		local player = member.Player
		if player == nil or player.Parent == nil then
			return false, "PlayerUnavailable"
		end
	end
	if count < LobbyPolicy.MIN_PLAYERS then
		return false, "NotEnoughPlayers"
	end
	if count > lobby.Capacity or count > LobbyPolicy.MAX_PLAYERS then
		return false, "LobbyOverCapacity"
	end
	if lobby.HostUserId == nil or lobby.Members[lobby.HostUserId] == nil then
		return false, "InvalidHost"
	end
	return true, nil
end

return table.freeze(LobbyPolicy)
