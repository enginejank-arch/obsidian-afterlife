--!strict
-- RUINED_SEASON | MatchmakingQueueAdmissionService
-- Converts one locked social-lobby party into one durable whole-party queue ticket.

local Admission = {}
Admission.__index = Admission

local function normalizedToken(token: string): string
	return (string.gsub(token, "[^%w_%-]", ""))
end

function Admission.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.Repository ~= nil, "RepositoryRequired")
	assert(dependencies.LobbyService ~= nil, "LobbyServiceRequired")
	assert(dependencies.HttpService ~= nil, "HttpServiceRequired")
	assert(typeof(dependencies.SourceServerId) == "string" and dependencies.SourceServerId ~= "", "SourceServerIdRequired")
	assert(typeof(dependencies.QueueIds) == "table", "QueueIdsRequired")
	assert(typeof(dependencies.Config) == "table", "ConfigRequired")
	local self = setmetatable({}, Admission)
	self._repository = dependencies.Repository
	self._lobbies = dependencies.LobbyService
	self._http = dependencies.HttpService
	self._sourceServerId = dependencies.SourceServerId
	self._config = dependencies.Config
	self._queueIds = {}
	for _, id in ipairs(dependencies.QueueIds) do self._queueIds[id] = true end
	self._destroyed = false
	return self
end

function Admission:EnqueueLockedLobby(player: any, snapshot: any, startToken: string)
	if self._destroyed then return false, nil, "ServiceUnavailable" end
	if typeof(player) ~= "Instance" or not player:IsA("Player")
		or typeof(snapshot) ~= "table" or typeof(snapshot.Id) ~= "string"
		or typeof(snapshot.MapId) ~= "string" or typeof(startToken) ~= "string" then
		return false, nil, "InvalidQueueAdmission"
	end
	if snapshot.HostUserId ~= player.UserId or snapshot.State ~= "Locked" then
		return false, nil, "NotHost"
	end
	if self._queueIds[snapshot.MapId] ~= true then return false, nil, "InvalidMapId" end
	if #snapshot.Members < 1 or #snapshot.Members > 24 then return false, nil, "InvalidPartySize" end
	if #snapshot.Members > self._config.MaximumPlayers then return false, nil, "PartyExceedsMatchCapacity" end
	local ticketId = "T_" .. normalizedToken(startToken)
	if #ticketId > 96 or #ticketId < 3 then return false, nil, "InvalidStartToken" end
	local members = {}
	for _, member in ipairs(snapshot.Members) do
		if typeof(member.UserId) ~= "number" or typeof(member.JoinedAt) ~= "number" then
			return false, nil, "InvalidPartyRoster"
		end
		table.insert(members, { UserId = member.UserId, JoinedAt = member.JoinedAt })
	end
	local accepted, ticket, reason = self._repository:EnqueueParty(snapshot.MapId, {
		TicketId = ticketId,
		PartyId = snapshot.Id,
		PartyRevision = snapshot.Revision,
		StartToken = startToken,
		SourceServerId = self._sourceServerId,
		Members = members,
	})
	if not accepted then return false, nil, reason or "QueueAdmissionPending" end
	return true, {
		QueueId = snapshot.MapId,
		TicketId = ticketId,
		PartyId = snapshot.Id,
		State = ticket.State or "Queued",
	}, nil
end

function Admission:CancelLobby(player: any, expectedRevision: number?)
	if self._destroyed then return false, nil, "ServiceUnavailable" end
	local lobbyId = self._lobbies:GetPlayerLobbyId(player)
	if lobbyId == nil then return false, nil, "NotInLobby" end
	local snapshot, reason = self._lobbies:GetSnapshot(lobbyId)
	if snapshot == nil then return false, nil, reason end
	if snapshot.HostUserId ~= player.UserId then return false, nil, "NotHost" end
	if expectedRevision ~= nil and snapshot.Revision ~= expectedRevision then return false, nil, "StaleRevision" end
	local startToken, revision, state = self._lobbies:GetStartToken(lobbyId)
	if state ~= "Locked" or typeof(startToken) ~= "string" then return false, nil, "MatchmakingPending" end
	local ticketId = "T_" .. normalizedToken(startToken)
	local removed, cancelReason = self._repository:CancelTicket(snapshot.MapId, ticketId)
	if not removed then return false, nil, if cancelReason == "TicketNotQueued" then "MatchmakingPending" else cancelReason end
	local cancelled, updated, lobbyReason = self._lobbies:CancelStart(player, revision)
	if not cancelled then return false, updated, lobbyReason or "MatchmakingPending" end
	return true, updated, nil
end

function Admission:Destroy()
	self._destroyed = true
	return true
end

return Admission
