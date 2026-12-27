--!strict
-- RUINED_SEASON | LobbyService
-- Authoritative in-memory Waiting Room lobby state.
-- Transfer durability/recovery belongs to MatchCoordinator + MatchBackend.

local LobbyPolicy = require(script.Parent.LobbyPolicy)

local LobbyService = {}
LobbyService.__index = LobbyService

local function isPlayer(players: any, player: any): boolean
	return typeof(player) == "Instance"
		and player:IsA("Player")
		and player.Parent == players
end

local function copySnapshot(lobby: any): any
	local members = {}
	for userId, member in pairs(lobby.Members) do
		table.insert(members, {
			UserId = userId,
			JoinOrder = member.JoinOrder,
			JoinedAt = member.JoinedAt,
			Ready = member.Ready,
		})
	end
	table.sort(members, function(a, b)
		if a.JoinOrder == b.JoinOrder then
			return a.UserId < b.UserId
		end
		return a.JoinOrder < b.JoinOrder
	end)

	return {
		Id = lobby.Id,
		HostUserId = lobby.HostUserId,
		Privacy = lobby.Privacy,
		Capacity = lobby.Capacity,
		MapId = lobby.MapId,
		State = lobby.State,
		Revision = lobby.Revision,
		Members = members,
		CreatedAt = lobby.CreatedAt,
		UpdatedAt = lobby.UpdatedAt,
		QueuedAt = lobby.QueuedAt,
	}
end

local function safeCall(callback: any, ...)
	if typeof(callback) == "function" then
		local args = table.pack(...)
		task.defer(function()
			pcall(callback, table.unpack(args, 1, args.n))
		end)
	end
end

function LobbyService.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.Players ~= nil, "PlayersRequired")
	assert(dependencies.HttpService ~= nil, "HttpServiceRequired")
	assert(typeof(dependencies.HttpService.GenerateGUID) == "function", "InvalidHttpService")

	local self = setmetatable({}, LobbyService)
	self._players = dependencies.Players
	self._http = dependencies.HttpService
	self._clock = dependencies.Clock or os.clock
	self._wallClock = dependencies.WallClock or os.time
	self._idGenerator = dependencies.IdGenerator
	self._onLobbyChanged = dependencies.OnLobbyChanged
	self._inviteTtl = dependencies.InviteTtlSeconds or 120
	self._readinessPolicy = dependencies.ReadinessPolicy
	self._lobbies = {}
	self._playerToLobby = {}
	self._invitations = {}
	self._destroyed = false
	self._joinSequence = 0
	self._completedTransfers = {}

	assert(typeof(self._clock) == "function", "InvalidClock")
	assert(typeof(self._wallClock) == "function", "InvalidWallClock")
	assert(typeof(self._inviteTtl) == "number" and self._inviteTtl > 0, "InvalidInviteTtl")
	assert(self._readinessPolicy == nil or self._readinessPolicy == "AllReady", "InvalidReadinessPolicy")

	local event = Instance.new("BindableEvent")
	event.Name = "LobbyChanged"
	self.LobbyChanged = event
	return self
end

function LobbyService:_now(): number
	return self._clock()
end

function LobbyService:_newId(): string
	if self._idGenerator then
		return self._idGenerator()
	end
	return self._http:GenerateGUID(false)
end

function LobbyService:_newToken(): string
	return self._http:GenerateGUID(true) .. self._http:GenerateGUID(true)
end

function LobbyService:_isAvailable(): boolean
	return not self._destroyed
end

function LobbyService:_publish(changeType: string, lobby: any)
	local snapshot = copySnapshot(lobby)
	task.defer(function()
		if self._destroyed then return end
		-- BindableEvents are intentionally unparented private service objects.
		self.LobbyChanged:Fire(changeType, lobby.Id, snapshot)
		safeCall(self._onLobbyChanged, changeType, lobby.Id, snapshot)
	end)
end

function LobbyService:_touch(lobby: any)
	lobby.Revision += 1
	lobby.UpdatedAt = self:_now()
end

function LobbyService:_getLobbyForPlayer(player: any): (any?, string?)
	if not isPlayer(self._players, player) then
		return nil, "InvalidPlayer"
	end
	local lobbyId = self._playerToLobby[player.UserId]
	if lobbyId == nil then
		return nil, "NotInLobby"
	end
	local lobby = self._lobbies[lobbyId]
	if lobby == nil or lobby.Members[player.UserId] == nil then
		self._playerToLobby[player.UserId] = nil
		return nil, "NotInLobby"
	end
	return lobby, nil
end

function LobbyService:_validMember(lobby: any, player: any): boolean
	return isPlayer(self._players, player)
		and lobby.Members[player.UserId] ~= nil
		and self._playerToLobby[player.UserId] == lobby.Id
end

function LobbyService:_removeMember(lobby: any, userId: number)
	local member = lobby.Members[userId]
	if member == nil then
		return false
	end
	lobby.Members[userId] = nil
	self._playerToLobby[userId] = nil
	if lobby.HostUserId == userId then
		if lobby.State == "Transferring" then
			-- The transfer roster is frozen; do not promote a replacement host.
			lobby.HostUserId = nil
		else
			local successor = nil
			for candidateId, candidate in pairs(lobby.Members) do
				if successor == nil
					or candidate.JoinOrder < successor.JoinOrder
					or (candidate.JoinOrder == successor.JoinOrder and candidateId < successor.UserId) then
					successor = {
						UserId = candidateId,
						JoinOrder = candidate.JoinOrder,
					}
				end
			end
			lobby.HostUserId = if successor then successor.UserId else nil
		end
	end
	return true
end

function LobbyService:GetSnapshot(lobbyId: string)
	if typeof(lobbyId) ~= "string" then
		return nil, "InvalidLobbyId"
	end
	local lobby = self._lobbies[lobbyId]
	if lobby == nil then
		return nil, "LobbyNotFound"
	end
	return copySnapshot(lobby), nil
end

function LobbyService:GetPlayerLobbyId(player: any)
	if not isPlayer(self._players, player) then
		return nil
	end
	local lobbyId = self._playerToLobby[player.UserId]
	if lobbyId and self._lobbies[lobbyId] and self._lobbies[lobbyId].Members[player.UserId] then
		return lobbyId
	end
	return nil
end

function LobbyService:GetPublicSnapshots()
	if not self:_isAvailable() then
		return false, nil, "ServiceUnavailable"
	end
	local snapshots = {}
	for _, lobby in pairs(self._lobbies) do
		if lobby.State == "Open" and lobby.Privacy == "Public" then
			table.insert(snapshots, copySnapshot(lobby))
		end
	end
	table.sort(snapshots, function(a, b)
		return a.Id < b.Id
	end)
	return true, snapshots, nil
end

function LobbyService:CreateLobby(player: any, settings: any)
	if not self:_isAvailable() then return false, nil, "ServiceUnavailable" end
	if not isPlayer(self._players, player) then return false, nil, "InvalidPlayer" end
	if self._playerToLobby[player.UserId] ~= nil then return false, nil, "AlreadyInLobby" end
	local valid, reason = LobbyPolicy.ValidateSettings(settings)
	if not valid then return false, nil, reason end

	local lobbyId = self:_newId()
	if typeof(lobbyId) ~= "string" or lobbyId == "" or self._lobbies[lobbyId] ~= nil then
		return false, nil, "IdGenerationFailed"
	end
	self._joinSequence += 1
	local now = self:_now()
	local lobby = {
		Id = lobbyId,
		HostUserId = player.UserId,
		Privacy = settings.Privacy,
		Capacity = settings.Capacity,
		MapId = nil,
		State = "Open",
		Revision = 1,
		Members = {
			[player.UserId] = {
				UserId = player.UserId,
				Player = player,
				JoinOrder = self._joinSequence,
				JoinedAt = self._wallClock(),
				Ready = false,
			},
		},
		CreatedAt = now,
		UpdatedAt = now,
		QueuedAt = nil,
		QueueReservation = false,
		StartToken = nil,
	}
	self._lobbies[lobbyId] = lobby
	self._playerToLobby[player.UserId] = lobbyId
	self:_publish("Created", lobby)
	return true, copySnapshot(lobby), nil
end

function LobbyService:_join(player: any, lobbyId: string, requireInvite: boolean)
	if not self:_isAvailable() then return false, nil, "ServiceUnavailable" end
	if not isPlayer(self._players, player) then return false, nil, "InvalidPlayer" end
	if typeof(lobbyId) ~= "string" then return false, nil, "InvalidLobbyId" end
	if self._playerToLobby[player.UserId] ~= nil then return false, nil, "AlreadyInLobby" end
	local lobby = self._lobbies[lobbyId]
	if lobby == nil then return false, nil, "LobbyNotFound" end
	if lobby.State ~= "Open" then return false, nil, "LobbyNotOpen" end
	if requireInvite then
		if lobby.Privacy ~= "Private" then return false, nil, "InvalidPrivacy" end
		local invite = self._invitations[player.UserId]
		if invite == nil or invite.LobbyId ~= lobbyId or invite.ExpiresAt <= self:_now() then
			self._invitations[player.UserId] = nil
			return false, nil, "InvitationRequired"
		end
	else
		if lobby.Privacy ~= "Public" then return false, nil, "InvitationRequired" end
	end
	local count = 0
	for _ in pairs(lobby.Members) do count += 1 end
	if count >= lobby.Capacity then return false, nil, "LobbyFull" end

	self._joinSequence += 1
	lobby.Members[player.UserId] = {
		UserId = player.UserId,
		Player = player,
		JoinOrder = self._joinSequence,
		JoinedAt = self._wallClock(),
		Ready = false,
	}
	self._playerToLobby[player.UserId] = lobby.Id
	if requireInvite then self._invitations[player.UserId] = nil end
	self:_touch(lobby)
	self:_publish("MemberJoined", lobby)
	return true, copySnapshot(lobby), nil
end

function LobbyService:JoinLobby(player: any, lobbyId: string)
	return self:_join(player, lobbyId, false)
end

function LobbyService:JoinPrivateLobby(player: any, lobbyId: string)
	return self:_join(player, lobbyId, true)
end

function LobbyService:LeaveLobby(player: any)
	if not self:_isAvailable() then return false, nil, "ServiceUnavailable" end
	local lobby, reason = self:_getLobbyForPlayer(player)
	if lobby == nil then return false, nil, reason end
	if lobby.State == "Closed" then return false, nil, "LobbyNotOpen" end

	local wasLocked = lobby.State == "Locked"
	local wasQueued = lobby.State == "Queued"
	self:_removeMember(lobby, player.UserId)
	if wasLocked then
		-- A departure invalidates the frozen start attempt before transfer commitment.
		lobby.State = "Open"
		lobby.StartToken = nil
		if lobby.QueueReservation then lobby.QueuedAt = nil end
		lobby.QueueReservation = false
	elseif wasQueued then
		-- A queued party membership change invalidates its complete group snapshot.
		lobby.State = "Open"
		lobby.QueuedAt = nil
	end
	local count = 0
	for _ in pairs(lobby.Members) do count += 1 end
	if count == 0 and lobby.State == "Open" then
		lobby.State = "Closed"
		lobby.HostUserId = nil
		self:_touch(lobby)
		self:_publish("Closed", lobby)
	elseif count == 0 and lobby.State == "Transferring" then
		lobby.HostUserId = nil
		self:_touch(lobby)
		self:_publish("MemberLeft", lobby)
	else
		self:_touch(lobby)
		self:_publish("MemberLeft", lobby)
	end
	return true, if lobby.State == "Closed" then copySnapshot(lobby) else copySnapshot(lobby), nil
end

function LobbyService:PlayerRemoving(player: any)
	-- PlayerRemoving is a cleanup path: the Player may already be detached
	-- from Players, so do not require the normal connected-player predicate.
	if typeof(player) ~= "Instance" or not player:IsA("Player") then
		return true, nil, nil
	end
	local userId = player.UserId
	self._invitations[userId] = nil
	local lobbyId = self._playerToLobby[userId]
	if lobbyId == nil then return true, nil, nil end
	local lobby = self._lobbies[lobbyId]
	if lobby == nil or lobby.Members[userId] == nil then
		self._playerToLobby[userId] = nil
		return true, nil, nil
	end

	local wasLocked = lobby.State == "Locked"
	local wasQueued = lobby.State == "Queued"
	self:_removeMember(lobby, userId)
	if wasLocked then
		-- The roster changed before transfer commitment; invalidate this attempt.
		lobby.State = "Open"
		lobby.StartToken = nil
		if lobby.QueueReservation then lobby.QueuedAt = nil end
		lobby.QueueReservation = false
	elseif wasQueued then
		lobby.State = "Open"
		lobby.QueuedAt = nil
	end
	local count = 0
	for _ in pairs(lobby.Members) do count += 1 end
	if count == 0 and lobby.State == "Open" then
		lobby.State = "Closed"
		lobby.HostUserId = nil
	end
	self:_touch(lobby)
	self:_publish(if lobby.State == "Closed" then "Closed" else "MemberLeft", lobby)
	return true, copySnapshot(lobby), nil
end

function LobbyService:UpdateLobbySettings(player: any, settings: any)
	if not self:_isAvailable() then return false, nil, "ServiceUnavailable" end
	local lobby, reason = self:_getLobbyForPlayer(player)
	if lobby == nil then return false, nil, reason end
	if lobby.HostUserId ~= player.UserId then return false, nil, "NotHost" end
	if lobby.State ~= "Open" then return false, nil, "LobbyNotOpen" end
	local valid, validationReason = LobbyPolicy.ValidateSettings(settings)
	if not valid then return false, nil, validationReason end
	local count = 0
	for _ in pairs(lobby.Members) do count += 1 end
	if settings.Capacity < count then return false, nil, "CapacityBelowMembership" end
	lobby.Capacity = settings.Capacity
	lobby.Privacy = settings.Privacy
	self:_touch(lobby)
	self:_publish("SettingsUpdated", lobby)
	return true, copySnapshot(lobby), nil
end

function LobbyService:SetReady(player: any, ready: boolean)
	if not self:_isAvailable() then return false, nil, "ServiceUnavailable" end
	if typeof(ready) ~= "boolean" then return false, nil, "InvalidReadyState" end
	local lobby, reason = self:_getLobbyForPlayer(player)
	if lobby == nil then return false, nil, reason end
	if lobby.State ~= "Open" then return false, nil, "LobbyNotOpen" end
	lobby.Members[player.UserId].Ready = ready
	self:_touch(lobby)
	self:_publish("ReadinessUpdated", lobby)
	return true, copySnapshot(lobby), nil
end

function LobbyService:GrantPrivateInvite(player: any, targetPlayer: any)
	if not self:_isAvailable() then return false, nil, "ServiceUnavailable" end
	if not isPlayer(self._players, targetPlayer) then return false, nil, "InvalidTargetPlayer" end
	local lobby, reason = self:_getLobbyForPlayer(player)
	if lobby == nil then return false, nil, reason end
	if lobby.HostUserId ~= player.UserId then return false, nil, "NotHost" end
	if lobby.State ~= "Open" then return false, nil, "LobbyNotOpen" end
	if lobby.Privacy ~= "Private" then return false, nil, "InvalidPrivacy" end
	if self._playerToLobby[targetPlayer.UserId] ~= nil then return false, nil, "TargetAlreadyInLobby" end
	self._invitations[targetPlayer.UserId] = {
		LobbyId = lobby.Id,
		ExpiresAt = self:_now() + self._inviteTtl,
	}
	return true, copySnapshot(lobby), nil
end

function LobbyService:ClearMapSelection(lobbyId: string)
	if not self:_isAvailable() then return false, nil, "ServiceUnavailable" end
	if typeof(lobbyId) ~= "string" then return false, nil, "InvalidLobbyId" end
	local lobby = self._lobbies[lobbyId]
	if lobby == nil then return false, nil, "LobbyNotFound" end
	if lobby.State ~= "Open" then return false, nil, "LobbyNotOpen" end
	lobby.MapId = nil
	self:_touch(lobby)
	self:_publish("MapSelectionCleared", lobby)
	return true, copySnapshot(lobby), nil
end

function LobbyService:SetMapSelection(lobbyId: string, mapId: string)
	if not self:_isAvailable() then return false, nil, "ServiceUnavailable" end
	if typeof(lobbyId) ~= "string" then return false, nil, "InvalidLobbyId" end
	if mapId ~= "ForgottenValley" and mapId ~= "HollowForest" then
		return false, nil, "InvalidMapId"
	end
	local lobby = self._lobbies[lobbyId]
	if lobby == nil then return false, nil, "LobbyNotFound" end
	if lobby.State ~= "Open" then return false, nil, "LobbyNotOpen" end
	lobby.MapId = mapId
	self:_touch(lobby)
	self:_publish("MapSelected", lobby)
	return true, copySnapshot(lobby), nil
end

function LobbyService:QueueLobby(player: any)
	if not self:_isAvailable() then return false, nil, "ServiceUnavailable" end
	local lobby, reason = self:_getLobbyForPlayer(player)
	if lobby == nil then return false, nil, reason end
	if lobby.HostUserId ~= player.UserId then return false, nil, "NotHost" end
	if lobby.MapId == nil then return false, nil, "MapSelectionRequired" end
	local canQueue, queueReason = LobbyPolicy.CanQueue(lobby, self._readinessPolicy)
	if not canQueue then return false, nil, queueReason end
	lobby.State = "Queued"
	lobby.QueuedAt = self._wallClock()
	lobby.QueueReservation = false
	self:_touch(lobby)
	self:_publish("Queued", lobby)
	return true, copySnapshot(lobby), nil
end

function LobbyService:UnqueueLobby(player: any)
	if not self:_isAvailable() then return false, nil, "ServiceUnavailable" end
	local lobby, reason = self:_getLobbyForPlayer(player)
	if lobby == nil then return false, nil, reason end
	if lobby.HostUserId ~= player.UserId then return false, nil, "NotHost" end
	if lobby.State ~= "Queued" then return false, nil, "LobbyNotQueued" end
	lobby.State = "Open"
	lobby.QueuedAt = nil
	lobby.QueueReservation = false
	self:_touch(lobby)
	self:_publish("Unqueued", lobby)
	return true, copySnapshot(lobby), nil
end

function LobbyService:GetQueuedSnapshots()
	if not self:_isAvailable() then return false, nil, "ServiceUnavailable" end
	local snapshots = {}
	for _, lobby in pairs(self._lobbies) do
		if lobby.State == "Queued" then table.insert(snapshots, copySnapshot(lobby)) end
	end
	table.sort(snapshots, function(a, b)
		if a.QueuedAt == b.QueuedAt then return a.Id < b.Id end
		return a.QueuedAt < b.QueuedAt
	end)
	return true, snapshots, nil
end

-- Server-only queue orchestrator API. The caller must first hold a durable
-- allocation claim for this exact lobby revision.
function LobbyService:LockQueuedGroup(lobbyId: string, expectedRevision: number)
	if not self:_isAvailable() then return false, nil, nil, "ServiceUnavailable" end
	if typeof(lobbyId) ~= "string" or lobbyId == "" then return false, nil, nil, "InvalidLobbyId" end
	local lobby = self._lobbies[lobbyId]
	if lobby == nil then return false, nil, nil, "LobbyNotFound" end
	if lobby.State ~= "Queued" then return false, nil, nil, "LobbyNotQueued" end
	if not isInteger(expectedRevision) or lobby.Revision ~= expectedRevision then
		return false, nil, nil, "StaleRevision"
	end
	if lobby.MapId == nil then return false, nil, nil, "MapSelectionRequired" end
	local canQueue, queueReason = LobbyPolicy.CanQueue(lobby, self._readinessPolicy, true)
	if not canQueue then return false, nil, nil, queueReason end
	local groupSize = 0
	for _ in pairs(lobby.Members) do groupSize += 1 end
	if groupSize > LobbyPolicy.MAX_MATCH_PLAYERS then
		return false, nil, nil, "GroupExceedsMatchMaximum"
	end
	local token = self:_newToken()
	lobby.State = "Locked"
	lobby.StartToken = token
	lobby.QueueReservation = true
	self:_touch(lobby)
	self:_publish("GroupReserved", lobby)
	return true, copySnapshot(lobby), token, nil
end

function LobbyService:ReleaseQueuedGroup(lobbyId: string, startToken: string)
	if not self:_isAvailable() then return false, nil, "ServiceUnavailable" end
	local lobby = self._lobbies[lobbyId]
	if lobby == nil then return false, nil, "LobbyNotFound" end
	if lobby.State ~= "Locked" or lobby.StartToken ~= startToken then
		return false, nil, "ReservationMismatch"
	end
	lobby.State = "Queued"
	lobby.StartToken = nil
	lobby.QueueReservation = false
	self:_touch(lobby)
	self:_publish("GroupReservationReleased", lobby)
	return true, copySnapshot(lobby), nil
end

function LobbyService:StartLobby(player: any)
	if not self:_isAvailable() then return false, nil, nil, "ServiceUnavailable" end
	local lobby, reason = self:_getLobbyForPlayer(player)
	if lobby == nil then return false, nil, nil, reason end
	if lobby.HostUserId ~= player.UserId then return false, nil, nil, "NotHost" end
	if lobby.MapId == nil then return false, nil, nil, "MapSelectionRequired" end
	local canStart, startReason = LobbyPolicy.CanStart(lobby, self._readinessPolicy)
	if not canStart then return false, nil, nil, startReason end

	local roster = {}
	for userId, member in pairs(lobby.Members) do
		if not isPlayer(self._players, member.Player) then
			return false, nil, nil, "PlayerUnavailable"
		end
		table.insert(roster, userId)
	end
	table.sort(roster)
	local token = self:_newToken()
	lobby.State = "Locked"
	lobby.StartToken = token
	lobby.QueueReservation = false
	lobby.QueuedAt = nil
	self:_touch(lobby)
	self:_publish("Locked", lobby)
	return true, copySnapshot(lobby), token, nil
end

function LobbyService:CancelStart(player: any, expectedRevision: number)
	if not self:_isAvailable() then return false, nil, "ServiceUnavailable" end
	local lobby, reason = self:_getLobbyForPlayer(player)
	if lobby == nil then return false, nil, reason end
	if lobby.HostUserId ~= player.UserId then return false, nil, "NotHost" end
	if lobby.State ~= "Locked" then return false, nil, "LobbyNotOpen" end
	if typeof(expectedRevision) ~= "number" or expectedRevision ~= lobby.Revision then
		return false, nil, "StaleRevision"
	end
	if lobby.QueueReservation then
		lobby.State = "Queued"
	else
		lobby.State = "Open"
		lobby.QueuedAt = nil
	end
	lobby.StartToken = nil
	lobby.QueueReservation = false
	self:_touch(lobby)
	self:_publish("StartCancelled", lobby)
	return true, copySnapshot(lobby), nil
end

function LobbyService:ValidateStartToken(lobbyId: string, startToken: string, expectedRevision: number?)
	if not self:_isAvailable() then return false, nil, "ServiceUnavailable" end
	if typeof(lobbyId) ~= "string" or typeof(startToken) ~= "string" then
		return false, nil, "InvalidStartIdentity"
	end
	local lobby = self._lobbies[lobbyId]
	if lobby == nil then return false, nil, "LobbyNotFound" end
	if lobby.StartToken ~= startToken then return false, nil, "InvalidStartToken" end
	if lobby.State ~= "Locked" and lobby.State ~= "Transferring" then
		return false, nil, "LobbyNotLocked"
	end
	if expectedRevision ~= nil and lobby.Revision ~= expectedRevision then
		return false, nil, "StaleRevision"
	end
	return true, copySnapshot(lobby), nil
end

function LobbyService:MarkTransferring(lobbyId: string, startToken: string)
	if not self:_isAvailable() then return false, nil, "ServiceUnavailable" end
	local lobby = self._lobbies[lobbyId]
	if lobby == nil then return false, nil, "LobbyNotFound" end
	if typeof(startToken) ~= "string" or startToken == "" or lobby.StartToken ~= startToken then
		return false, nil, "InvalidStartToken"
	end
	if lobby.State == "Transferring" then return true, copySnapshot(lobby), nil end
	if lobby.State ~= "Locked" then return false, nil, "LobbyNotLocked" end
	lobby.State = "Transferring"
	self:_touch(lobby)
	self:_publish("Transferring", lobby)
	return true, copySnapshot(lobby), nil
end

function LobbyService:CompleteTransfer(lobbyId: string, startToken: string, backendConfirmed: boolean)
	if not self:_isAvailable() then return false, nil, "ServiceUnavailable" end
	if backendConfirmed ~= true then return false, nil, "BackendConfirmationRequired" end
	local completionKey = lobbyId .. ":" .. tostring(startToken)
	if self._completedTransfers[completionKey] then return true, nil, nil end
	local lobby = self._lobbies[lobbyId]
	if lobby == nil then return false, nil, "LobbyNotFound" end
	if lobby.StartToken ~= startToken then return false, nil, "InvalidStartToken" end
	if lobby.State == "Closed" then return true, copySnapshot(lobby), nil end
	if lobby.State ~= "Transferring" then return false, nil, "LobbyNotTransferring" end
	lobby.State = "Closed"
	lobby.StartToken = nil
	lobby.QueuedAt = nil
	lobby.QueueReservation = false
	for userId in pairs(lobby.Members) do
		self._playerToLobby[userId] = nil
	end
	self:_touch(lobby)
	self._completedTransfers[completionKey] = true
	self:_publish("TransferCompleted", lobby)
	return true, copySnapshot(lobby), nil
end

function LobbyService:Destroy(shutdownAuthorized: boolean?)
	if self._destroyed then return true end
	if shutdownAuthorized ~= true then return false, "ShutdownAuthorizationRequired" end
	self._destroyed = true
	table.clear(self._invitations)
	-- Pending transfer records are deliberately not marked complete here.
	self.LobbyChanged:Destroy()
	return true
end

return LobbyService
