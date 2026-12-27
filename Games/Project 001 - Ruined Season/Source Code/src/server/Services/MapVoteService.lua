--!strict
-- AFTERLIFE | MapVoteService
-- Server-authoritative map voting for public and private lobby flows.

local MapVoteService = {}
MapVoteService.__index = MapVoteService

local MapCatalog = require(script.Parent:WaitForChild("MapCatalog"))

local function getMapIds()
	local ids = {}
	for mapId in pairs(MapCatalog.GetAll()) do table.insert(ids, mapId) end
	table.sort(ids)
	return ids
end

local function newVoteCounts()
	local counts = {}
	for _, mapId in ipairs(getMapIds()) do counts[mapId] = 0 end
	return counts
end

function MapVoteService.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.Players ~= nil, "PlayersRequired")
	assert(dependencies.LobbyService ~= nil, "LobbyServiceRequired")

	local self = setmetatable({}, MapVoteService)
	self._players = dependencies.Players
	self._lobbies = dependencies.LobbyService
	self._clock = dependencies.Clock or os.clock
	self._random = dependencies.Random or Random.new()
	self._votes = {}
	self._destroyed = false
	assert(typeof(self._clock) == "function", "InvalidClock")
	return self
end

function MapVoteService:_now(): number
	return self._clock()
end

function MapVoteService:StartVote(lobbyId: string, durationSeconds: number)
	if self._destroyed then return false, nil, "ServiceUnavailable" end
	if typeof(lobbyId) ~= "string" then return false, nil, "InvalidLobbyId" end
	if typeof(durationSeconds) ~= "number"
		or durationSeconds ~= durationSeconds
		or durationSeconds % 1 ~= 0
		or durationSeconds < 5
		or durationSeconds > 120 then
		return false, nil, "InvalidVoteDuration"
	end
	local snapshot, reason = self._lobbies:GetSnapshot(lobbyId)
	if snapshot == nil then return false, nil, reason end
	if snapshot.State ~= "Open" then return false, nil, "LobbyNotOpen" end
	if self._votes[lobbyId] and self._votes[lobbyId].Finalized ~= true then
		return false, nil, "VoteAlreadyActive"
	end
	local cleared, _, clearReason = self._lobbies:ClearMapSelection(lobbyId)
	if not cleared then return false, nil, clearReason end
	local state = {
		LobbyId = lobbyId,
		StartedAt = self:_now(),
		EndsAt = self:_now() + durationSeconds,
		Votes = {},
		Finalized = false,
	}
	self._votes[lobbyId] = state
	return true, self:GetVoteSnapshot(lobbyId), nil
end

function MapVoteService:CastVote(player: any, lobbyId: string, mapId: string)
	if self._destroyed then return false, nil, "ServiceUnavailable" end
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= self._players then
		return false, nil, "InvalidPlayer"
	end
	if not MapCatalog.IsKnown(mapId) then return false, nil, "InvalidMapId" end
	local state = self._votes[lobbyId]
	if state == nil or state.Finalized then return false, nil, "VoteNotActive" end
	if self:_now() >= state.EndsAt then return false, nil, "VoteClosed" end
	local snapshot = self._lobbies:GetSnapshot(lobbyId)
	if snapshot == nil or snapshot.State ~= "Open" then return false, nil, "LobbyNotOpen" end
	local eligible = false
	for _, member in ipairs(snapshot.Members) do
		if member.UserId == player.UserId then eligible = true break end
	end
	if not eligible then return false, nil, "NotInLobby" end
	state.Votes[player.UserId] = mapId
	return true, self:GetVoteSnapshot(lobbyId), nil
end

function MapVoteService:GetVoteSnapshot(lobbyId: string)
	local state = self._votes[lobbyId]
	if state == nil then return nil, "VoteNotFound" end
	local counts = newVoteCounts()
	for _, mapId in pairs(state.Votes) do
		if counts[mapId] ~= nil then counts[mapId] += 1 end
	end
	return {
		LobbyId = state.LobbyId,
		StartedAt = state.StartedAt,
		EndsAt = state.EndsAt,
		VoteCounts = counts,
		Finalized = state.Finalized,
		SelectedMapId = state.SelectedMapId,
	}, nil
end

function MapVoteService:FinalizeVote(lobbyId: string)
	if self._destroyed then return false, nil, "ServiceUnavailable" end
	local state = self._votes[lobbyId]
	if state == nil then return false, nil, "VoteNotFound" end
	if state.Finalized then return true, self:GetVoteSnapshot(lobbyId), nil end
	if self:_now() < state.EndsAt then return false, nil, "VoteStillOpen" end

	local lobbySnapshot, reason = self._lobbies:GetSnapshot(lobbyId)
	if lobbySnapshot == nil then return false, nil, reason end
	if lobbySnapshot.State ~= "Open" then return false, nil, "LobbyNotOpen" end
	local eligible = {}
	for _, member in ipairs(lobbySnapshot.Members) do
		eligible[member.UserId] = true
	end

	local counts = newVoteCounts()
	for userId, mapId in pairs(state.Votes) do
		if eligible[userId] and counts[mapId] ~= nil then
			counts[mapId] += 1
		end
	end
	local candidates = {}
	local highest = 0
	for _, count in pairs(counts) do highest = math.max(highest, count) end
	if highest == 0 then
		state.Finalized = true
		state.FinalizedAt = self:_now()
		state.SelectedMapId = nil
		return false, nil, "NoVotes"
	end
	for mapId, count in pairs(counts) do
		if count == highest then table.insert(candidates, mapId) end
	end
	table.sort(candidates)
	local winner = candidates[self._random:NextInteger(1, #candidates)]

	local committed, committedSnapshot, commitReason = self._lobbies:SetMapSelection(lobbyId, winner)
	if not committed then return false, nil, commitReason end
	state.Finalized = true
	state.SelectedMapId = winner
	state.FinalizedAt = self:_now()
	return true, {
		LobbyId = lobbyId,
		SelectedMapId = winner,
		VoteCounts = counts,
		Finalized = true,
		LobbyRevision = committedSnapshot.Revision,
	}, nil
end

function MapVoteService:CancelVote(lobbyId: string)
	if self._destroyed then return false, "ServiceUnavailable" end
	self._votes[lobbyId] = nil
	return true, nil
end

function MapVoteService:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	table.clear(self._votes)
	return true
end

return MapVoteService
