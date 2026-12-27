--!strict
-- RUINED_SEASON | LobbyPolicy
-- Pure validation rules for the authoritative Waiting Room lobby service.

local Config = require(script.Parent.MultiplayerConfig)

local LobbyPolicy = {}

-- Keep lobby limits sourced from the same configuration used by transfer,
-- role assignment and MatchService. OD-060/OD-064 approve the two-player floor;
-- the preferred size and maximum remain provisional until the population
-- envelope is approved.
LobbyPolicy.MIN_PLAYERS = Config.MinimumPlayers
LobbyPolicy.PREFERRED_PLAYERS = Config.PreferredPlayers
LobbyPolicy.MAX_MATCH_PLAYERS = Config.MaximumPlayers
LobbyPolicy.MIN_CAPACITY = Config.LobbyMinimumPlayers
LobbyPolicy.MAX_CAPACITY = Config.LobbyMaximumPlayers
LobbyPolicy.MAX_PLAYERS = Config.LobbyMaximumPlayers
LobbyPolicy.THREAT_COUNT = 1

LobbyPolicy.STATES = table.freeze({
	Open = true,
	Queued = true,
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
	if lobby.MapId ~= nil and lobby.MapId ~= "ForgottenValley" and lobby.MapId ~= "HollowForest" then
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

	if count > lobby.Capacity or count > LobbyPolicy.MAX_PLAYERS then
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
function LobbyPolicy.CanQueue(lobby: any, readinessPolicy: string?, allowQueued: boolean?): (boolean, string?)
	if typeof(lobby) ~= "table" or (lobby.State ~= "Open" and not (allowQueued == true and lobby.State == "Queued")) then
		return false, "LobbyNotOpen"
	end
	if readinessPolicy ~= "AllReady" then return false, "ReadinessPolicyRequired" end
	if typeof(lobby.Members) ~= "table" or not isInteger(lobby.Capacity)
		or lobby.Capacity < LobbyPolicy.MIN_CAPACITY or lobby.Capacity > LobbyPolicy.MAX_CAPACITY then
		return false, "InvalidLobby"
	end
	local count = 0
	for _, member in pairs(lobby.Members) do
		count += 1
		if typeof(member) ~= "table" or member.Ready ~= true then return false, "NotReady" end
		local player = member.Player
		if player == nil or player.Parent == nil then return false, "PlayerUnavailable" end
	end
	if count < 1 then return false, "NotEnoughPlayers" end
	if count > lobby.Capacity or count > LobbyPolicy.MAX_PLAYERS then return false, "LobbyOverCapacity" end
	if lobby.HostUserId == nil or lobby.Members[lobby.HostUserId] == nil then return false, "InvalidHost" end
	return true, nil
end

function LobbyPolicy.CanStart(lobby: any, readinessPolicy: string?, allowQueued: boolean?): (boolean, string?)
	if typeof(lobby) ~= "table" or (lobby.State ~= "Open" and not (allowQueued == true and lobby.State == "Queued")) then
		return false, "LobbyNotOpen"
	end
	if readinessPolicy ~= "AllReady" then
		return false, "ReadinessPolicyRequired"
	end
	if typeof(lobby.Members) ~= "table" or not isInteger(lobby.Capacity)
		or lobby.Capacity < LobbyPolicy.MIN_CAPACITY or lobby.Capacity > LobbyPolicy.MAX_CAPACITY then
		return false, "InvalidLobby"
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
	if count > lobby.Capacity then return false, "LobbyOverCapacity" end
	if count > LobbyPolicy.MAX_MATCH_PLAYERS then return false, "MatchOverCapacity" end
	if lobby.HostUserId == nil or lobby.Members[lobby.HostUserId] == nil then
		return false, "InvalidHost"
	end
	return true, nil
end

return table.freeze(LobbyPolicy)
