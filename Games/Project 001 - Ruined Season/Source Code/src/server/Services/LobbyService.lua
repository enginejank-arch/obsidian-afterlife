--!strict
-- AFTERLIFE | LobbyService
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

local function isInteger(value: any): boolean
	return typeof(value) == "number" and value == value and value ~= math.huge
		and value ~= -math.huge and value % 1 == 0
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
		QueueStatus = lobby.QueueStatus,
		QueueQueuedAt = lobby.QueueQueuedAt,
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
	self._sourcePlaceId = dependencies.SourcePlaceId
	self._sourceJobId = dependencies.SourceJobId
	self._lobbies = {}
	self._playerToLobby = {}
	self._invitations = {}
	self._destroyed = false
	self._joinSequence = 0
	self._completedTransfers = {}

	assert(typeof(self._clock) == "function", "InvalidClock")
	assert(typeof(self._wallClock) == "function", "InvalidWallClock")
	assert(typeof(self._inviteTtl) == "number" and self._inviteTtl > 0, "InvalidInviteTtl")
	assert(typeof(self._sourcePlaceId) == "number" and self._sourcePlaceId > 0, "SourcePlaceIdRequired")
	assert(typeof(self._sourceJobId) == "string" and self._sourceJobId ~= "", "SourceJobIdRequired")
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
		StartToken = nil,
		QueueStatus = nil,
		QueueQueuedAt = nil,
		QueueReservationId = nil,
		QueueExpectedRevision = nil,
		LastReleasedReservationId = nil,
		LastReleasedStartToken = nil,
		LastReleasedRevision = nil,
		LastReleasedShouldRequeue = nil,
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
	if lobby.QueueStatus ~= nil then return false, nil, "LobbyQueued" end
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
	if lobby.QueueStatus ~= nil then return false, nil, "LobbyQueued" end

	local wasLocked = lobby.State == "Locked"
	self:_removeMember(lobby, player.UserId)
	if wasLocked then
		-- A queued composite reservation is invalidated, but its lock identity is
		-- retained so the worker can release it durably and avoid requeueing a
		-- stale member snapshot.
		lobby.State = "Open"
		if lobby.QueueStatus == "Reserved" then
			lobby.QueueStatus = "Invalidated"
		else
			lobby.StartToken = nil
		end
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
	self:_removeMember(lobby, userId)
	if lobby.QueueStatus == "Queued" then
		lobby.QueueStatus = "Invalidated"
		lobby.QueueQueuedAt = nil
	end
	if wasLocked then
		-- A queued composite reservation is invalidated, but its lock identity is
		-- retained until the durable worker records the unlock.
		lobby.State = "Open"
		if lobby.QueueStatus == "Reserved" then
			lobby.QueueStatus = "Invalidated"
		else
			lobby.StartToken = nil
		end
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
	if lobby.QueueStatus ~= nil then return false, nil, "LobbyQueued" end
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
	if lobby.QueueStatus ~= nil then return false, nil, "LobbyQueued" end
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
	if lobby.QueueStatus ~= nil then return false, nil, "LobbyQueued" end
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
	if lobby.QueueStatus ~= nil then return false, nil, "LobbyQueued" end
	lobby.MapId = nil
	self:_touch(lobby)
	self:_publish("MapSelectionCleared", lobby)
	return true, copySnapshot(lobby), nil
end

function LobbyService:SetMapSelection(lobbyId: string, mapId: string)
	if not self:_isAvailable() then return false, nil, "ServiceUnavailable" end
	if typeof(lobbyId) ~= "string" then return false, nil, "InvalidLobbyId" end
	local MapCatalog = require(script.Parent:WaitForChild("MapCatalog"))
	if not MapCatalog.IsKnown(mapId) then return false, nil, "InvalidMapId" end
	local lobby = self._lobbies[lobbyId]
	if lobby == nil then return false, nil, "LobbyNotFound" end
	if lobby.State ~= "Open" then return false, nil, "LobbyNotOpen" end
	if lobby.QueueStatus ~= nil then return false, nil, "LobbyQueued" end
	lobby.MapId = mapId
	self:_touch(lobby)
	self:_publish("MapSelected", lobby)
	return true, copySnapshot(lobby), nil
end


-- Queue state is local to the source waiting-room server. The durable global
-- queue repository stores only sanitized identity snapshots; it never stores
-- Player Instances or assumes it can teleport players owned by another server.
function LobbyService:QueueLobby(player: any)
	if not self:_isAvailable() then return false, nil, "ServiceUnavailable" end
	local lobby, reason = self:_getLobbyForPlayer(player)
	if lobby == nil then return false, nil, reason end
	if lobby.HostUserId ~= player.UserId then return false, nil, "NotHost" end
	if lobby.State ~= "Open" then return false, nil, "LobbyNotOpen" end
	if lobby.QueueStatus ~= nil then return false, nil, "AlreadyQueued" end
	if lobby.MapId == nil then return false, nil, "MapSelectionRequired" end
	local MapCatalog = require(script.Parent:WaitForChild("MapCatalog"))
	if not MapCatalog.IsKnown(lobby.MapId) then return false, nil, "InvalidMapId" end
	if not MapCatalog.IsRuntimeReady(lobby.MapId) then return false, nil, "MapNotRuntimeReady" end
	local members = {}
	for userId, member in pairs(lobby.Members) do
		if member.Ready ~= true then return false, nil, "NotReady" end
		if not isPlayer(self._players, member.Player) then return false, nil, "PlayerUnavailable" end
		table.insert(members, {
			UserId = userId,
			JoinOrder = member.JoinOrder,
			JoinedAt = member.JoinedAt,
		})
	end
	table.sort(members, function(a, b)
		if a.JoinOrder == b.JoinOrder then return a.UserId < b.UserId end
		return a.JoinOrder < b.JoinOrder
	end)
	lobby.QueueStatus = "Queued"
	lobby.QueueQueuedAt = self._wallClock()
	self:_touch(lobby)
	self:_publish("QueueEntered", lobby)
	return true, {
		GroupId = lobby.Id,
		LobbyId = lobby.Id,
		LobbyRevision = lobby.Revision,
		MapId = lobby.MapId,
		SourcePlaceId = self._sourcePlaceId,
		SourceJobId = self._sourceJobId,
		QueuedAt = lobby.QueueQueuedAt,
		Members = members,
	}, nil
end

function LobbyService:GetQueuedSnapshots()
	if not self:_isAvailable() then return nil, "ServiceUnavailable" end
	local result = {}
	for _, lobby in pairs(self._lobbies) do
		if lobby.QueueStatus == "Queued" and lobby.State == "Open" then
			local members = {}
			for userId, member in pairs(lobby.Members) do
				table.insert(members, {
					UserId = userId,
					JoinOrder = member.JoinOrder,
					JoinedAt = member.JoinedAt,
				})
			end
			table.sort(members, function(a, b)
				if a.JoinOrder == b.JoinOrder then return a.UserId < b.UserId end
				return a.JoinOrder < b.JoinOrder
			end)
			table.insert(result, {
				GroupId = lobby.Id,
				LobbyId = lobby.Id,
				LobbyRevision = lobby.Revision,
				MapId = lobby.MapId,
				SourcePlaceId = self._sourcePlaceId,
				SourceJobId = self._sourceJobId,
				QueuedAt = lobby.QueueQueuedAt,
				Members = members,
			})
		end
	end
	table.sort(result, function(a, b)
		if a.QueuedAt == b.QueuedAt then return a.GroupId < b.GroupId end
		return a.QueuedAt < b.QueuedAt
	end)
	return result, nil
end

function LobbyService:UnqueueLobby(player: any)
	if not self:_isAvailable() then return false, nil, "ServiceUnavailable" end
	local lobby, reason = self:_getLobbyForPlayer(player)
	if lobby == nil then return false, nil, reason end
	if lobby.HostUserId ~= player.UserId then return false, nil, "NotHost" end
	if lobby.State ~= "Open" or lobby.QueueStatus ~= "Queued" then
		return false, nil, "LobbyNotQueued"
	end
	lobby.QueueStatus = nil
	lobby.QueueQueuedAt = nil
	self:_touch(lobby)
	self:_publish("QueueLeft", lobby)
	return true, copySnapshot(lobby), nil
end

function LobbyService:LockQueuedGroup(lobbyId: string, expectedRevision: number, reservationId: string)
	if not self:_isAvailable() then return false, nil, "ServiceUnavailable" end
	if typeof(lobbyId) ~= "string" or typeof(reservationId) ~= "string" or reservationId == ""
		or typeof(expectedRevision) ~= "number" then return false, nil, "InvalidQueueLock" end
	local lobby = self._lobbies[lobbyId]
	if lobby == nil then return false, nil, "LobbyNotFound" end
	if lobby.State == "Locked" and lobby.QueueStatus == "Reserved"
		and lobby.QueueReservationId == reservationId and lobby.QueueExpectedRevision == expectedRevision
		and typeof(lobby.StartToken) == "string" then
		local existingMembers = {}
		for userId, member in pairs(lobby.Members) do
			table.insert(existingMembers, { UserId = userId, JoinOrder = member.JoinOrder, JoinedAt = member.JoinedAt })
		end
		table.sort(existingMembers, function(a, b)
			if a.JoinOrder == b.JoinOrder then return a.UserId < b.UserId end
			return a.JoinOrder < b.JoinOrder
		end)
		return true, {
			LobbyId = lobby.Id, GroupId = lobby.Id, ReservationId = reservationId,
			StartToken = lobby.StartToken, ExpectedLobbyRevision = expectedRevision,
			LockedRevision = lobby.Revision, Members = existingMembers, Snapshot = copySnapshot(lobby),
		}, nil
	end
	if lobby.State ~= "Open" or lobby.QueueStatus ~= "Queued" then return false, nil, "LobbyNotQueued" end
	if lobby.Revision ~= expectedRevision then return false, nil, "StaleRevision" end
	local members = {}
	for userId, member in pairs(lobby.Members) do
		if member.Ready ~= true or not isPlayer(self._players, member.Player) then
			return false, nil, "GroupMemberUnavailable"
		end
		table.insert(members, { UserId = userId, JoinOrder = member.JoinOrder, JoinedAt = member.JoinedAt })
	end
	table.sort(members, function(a, b)
		if a.JoinOrder == b.JoinOrder then return a.UserId < b.UserId end
		return a.JoinOrder < b.JoinOrder
	end)
	lobby.State = "Locked"
	lobby.QueueStatus = "Reserved"
	lobby.QueueReservationId = reservationId
	lobby.QueueExpectedRevision = expectedRevision
	lobby.LastReleasedReservationId = nil
	lobby.LastReleasedStartToken = nil
	lobby.LastReleasedRevision = nil
	lobby.StartToken = self:_newToken()
	self:_touch(lobby)
	self:_publish("QueueGroupLocked", lobby)
	return true, {
		LobbyId = lobby.Id,
		GroupId = lobby.Id,
		ReservationId = reservationId,
		StartToken = lobby.StartToken,
		ExpectedLobbyRevision = expectedRevision,
		LockedRevision = lobby.Revision,
		Members = members,
		Snapshot = copySnapshot(lobby),
	}, nil
end

function LobbyService:ReleaseQueuedGroup(lobbyId: string, startToken: string, reservationId: string, expectedLobbyRevision: number)
	if not self:_isAvailable() then return false, nil, "ServiceUnavailable" end
	local lobby = self._lobbies[lobbyId]
	if lobby == nil then return false, nil, "LobbyNotFound" end
	if not isInteger(expectedLobbyRevision) or expectedLobbyRevision < 1
		or (startToken ~= "" and typeof(startToken) ~= "string") then
		return false, nil, "InvalidQueueUnlock"
	end
	if (lobby.State == "Open" or lobby.State == "Closed")
		and (lobby.QueueStatus == "Queued" or lobby.QueueStatus == nil)
		and lobby.LastReleasedReservationId == reservationId then
		return true, {
			Snapshot = copySnapshot(lobby),
			UnlockedRevision = lobby.LastReleasedRevision,
			ShouldRequeue = lobby.LastReleasedShouldRequeue == true,
		}, nil
	end

	-- No lock request reached this source server. The exact original queued
	-- revision is still present, so this is an idempotent no-op unlock.
	if lobby.State == "Open" and lobby.QueueStatus == "Queued"
		and lobby.QueueReservationId == nil and lobby.Revision == expectedLobbyRevision then
		return true, {
			Snapshot = copySnapshot(lobby),
			UnlockedRevision = lobby.Revision,
			ShouldRequeue = true,
		}, nil
	end

	local invalidated = lobby.QueueStatus == "Invalidated"
	if invalidated and (lobby.State == "Open" or lobby.State == "Closed")
		and lobby.QueueReservationId == nil then
		lobby.QueueStatus = nil
		lobby.QueueQueuedAt = nil
		lobby.QueueExpectedRevision = nil
		self:_touch(lobby)
		lobby.LastReleasedReservationId = reservationId
		lobby.LastReleasedStartToken = startToken
		lobby.LastReleasedRevision = lobby.Revision
		lobby.LastReleasedShouldRequeue = false
		self:_publish("QueueGroupInvalidated", lobby)
		return true, {
			Snapshot = copySnapshot(lobby),
			UnlockedRevision = lobby.Revision,
			ShouldRequeue = false,
		}, nil
	end

	if not ((lobby.State == "Locked" and lobby.QueueStatus == "Reserved")
		or (invalidated and (lobby.State == "Open" or lobby.State == "Closed")))
		or lobby.QueueReservationId ~= reservationId
		or (startToken ~= "" and lobby.StartToken ~= startToken) then
		return false, nil, "QueueLockMismatch"
	end
	local shouldRequeue = not invalidated and lobby.State == "Locked"
	if lobby.State ~= "Closed" then lobby.State = "Open" end
	lobby.QueueStatus = if shouldRequeue then "Queued" else nil
	if not shouldRequeue then lobby.QueueQueuedAt = nil end
	lobby.QueueReservationId = nil
	lobby.QueueExpectedRevision = nil
	lobby.StartToken = nil
	self:_touch(lobby)
	lobby.LastReleasedReservationId = reservationId
	lobby.LastReleasedStartToken = if startToken == "" then lobby.LastReleasedStartToken else startToken
	lobby.LastReleasedRevision = lobby.Revision
	lobby.LastReleasedShouldRequeue = shouldRequeue
	self:_publish(if shouldRequeue then "QueueGroupReleased" else "QueueGroupInvalidated", lobby)
	return true, {
		Snapshot = copySnapshot(lobby),
		UnlockedRevision = lobby.Revision,
		ShouldRequeue = shouldRequeue,
	}, nil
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
	lobby.State = "Open"
	lobby.StartToken = nil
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
