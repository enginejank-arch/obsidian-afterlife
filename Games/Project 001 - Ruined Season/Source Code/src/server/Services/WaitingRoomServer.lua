--!strict
-- RUINED_SEASON | WaitingRoomServer
-- Strict client adapter. All lobby state and authorization remain in server services.

local WaitingRoomServer = {}
WaitingRoomServer.__index = WaitingRoomServer

local CLIENT_REASONS = table.freeze({
	InvalidRequest = true,
	InvalidPlayer = true,
	ProfileLoading = true,
	AlreadyInLobby = true,
	AlreadyInParty = true,
	NotInParty = true,
	PartyNotFound = true,
	PartyFull = true,
	PartyNotLeader = true,
	PartyLocked = true,
	PartyInviteRequired = true,
	PartyInviteExpired = true,
	PartySizeInvalid = true,
	PartyMemberNotInLobby = true,
	TargetNotInLobby = true,
	PartyQueueRequired = true,
	QueueUnavailable = true,
	QueueRejected = true,
	AlreadyQueued = true,
	QueueTransitionInProgress = true,
	NotQueued = true,
	MapNotRuntimeReady = true,
	NotInLobby = true,
	LobbyNotFound = true,
	LobbyFull = true,
	NotHost = true,
	LobbyNotOpen = true,
	InvalidSettings = true,
	InvalidCapacity = true,
	InvalidPrivacy = true,
	NotReady = true,
	NotEnoughPlayers = true,
	StartRejected = true,
	StartPending = true,
	TransferPending = true,
	StaleRevision = true,
	InvitationRequired = true,
	RateLimited = true,
	InvalidLobbyId = true,
	InvalidReadyState = true,
	InvalidTargetPlayer = true,
	TargetAlreadyInLobby = true,
	CapacityBelowMembership = true,
	MapSelectionRequired = true,
	InvalidMapId = true,
	VoteAlreadyActive = true,
	VoteNotActive = true,
	VoteClosed = true,
	VoteStillOpen = true,
	VoteNotFound = true,
	NoVotes = true,
	InvalidVoteDuration = true,
})

local function hasOnlyKeys(value: any, allowed: any): boolean
	if typeof(value) ~= "table" then return false end
	for key in pairs(value) do
		if typeof(key) ~= "string" or allowed[key] ~= true then return false end
	end
	return true
end

local function response(success: boolean, snapshot: any?, reason: string?)
	local safeReason = reason
	if safeReason ~= nil and CLIENT_REASONS[safeReason] ~= true then
		safeReason = "InternalError"
	end
	return {
		Success = success,
		Snapshot = snapshot,
		Reason = safeReason,
	}
end

function WaitingRoomServer.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.Players ~= nil, "PlayersRequired")
	assert(dependencies.ReplicatedStorage ~= nil, "ReplicatedStorageRequired")
	assert(dependencies.LobbyService ~= nil, "LobbyServiceRequired")
	assert(dependencies.PartyService ~= nil, "PartyServiceRequired")
	assert(dependencies.MatchCoordinator ~= nil, "MatchCoordinatorRequired")
	assert(dependencies.MatchmakingQueueService ~= nil, "MatchmakingQueueServiceRequired")
	assert(dependencies.MapVoteService ~= nil, "MapVoteServiceRequired")
	assert(dependencies.ProfileSessionService ~= nil, "ProfileSessionServiceRequired")
	assert(typeof(dependencies.Config) == "table", "ConfigRequired")

	local self = setmetatable({}, WaitingRoomServer)
	self._players = dependencies.Players
	self._replicatedStorage = dependencies.ReplicatedStorage
	self._lobbies = dependencies.LobbyService
	self._parties = dependencies.PartyService
	self._coordinator = dependencies.MatchCoordinator
	self._queue = dependencies.MatchmakingQueueService
	self._mapVotes = dependencies.MapVoteService
	self._profileSessions = dependencies.ProfileSessionService
	self._config = dependencies.Config
	self._clock = dependencies.Clock or os.clock
	self._rateBuckets = {}
	self._connections = {}
	self._started = false
	self._destroyed = false
	self._folder = nil
	self._requestRemote = nil
	self._notificationRemote = nil
	assert(typeof(self._clock) == "function", "InvalidClock")
	local validConfig, configReason = self._config.Validate(self._config)
	assert(validConfig, configReason or "InvalidConfig")
	return self
end

function WaitingRoomServer:_consumeRateLimit(player: any, action: string): boolean
	local limits = self._config.RateLimits[action]
	if limits == nil then return false end
	local userId = player.UserId
	local playerBuckets = self._rateBuckets[userId]
	if playerBuckets == nil then
		playerBuckets = {}
		self._rateBuckets[userId] = playerBuckets
	end
	local now = self._clock()
	local bucket = playerBuckets[action]
	if bucket == nil then
		bucket = { Tokens = limits.Capacity, UpdatedAt = now }
		playerBuckets[action] = bucket
	end
	local elapsed = math.max(0, now - bucket.UpdatedAt)
	bucket.Tokens = math.min(limits.Capacity, bucket.Tokens + elapsed * limits.RefillPerSecond)
	bucket.UpdatedAt = now
	if bucket.Tokens < 1 then return false end
	bucket.Tokens -= 1
	return true
end

function WaitingRoomServer:_notifyMembers(changeType: string, snapshot: any)
	if self._destroyed or self._notificationRemote == nil then return end
	for _, member in ipairs(snapshot.Members) do
		local player = self._players:GetPlayerByUserId(member.UserId)
		if player ~= nil then
			self._notificationRemote:FireClient(player, {
				Type = changeType,
				Snapshot = snapshot,
			})
		end
	end
end

function WaitingRoomServer:_handle(player: any, request: any)
	if self._destroyed or not self._started then return response(false, nil, "InternalError") end
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= self._players then
		return response(false, nil, "InvalidPlayer")
	end
	if typeof(request) ~= "table" or typeof(request.Action) ~= "string" then
		return response(false, nil, "InvalidRequest")
	end
	if not self._profileSessions:IsLoaded(player) then
		return response(false, nil, "ProfileLoading")
	end
	local action = request.Action
	local allowedFields = {
		CreateLobby = { Action = true, Settings = true },
		CreateParty = { Action = true },
		InvitePartyMember = { Action = true, TargetUserId = true },
		JoinParty = { Action = true, PartyId = true, InviteToken = true },
		LeaveParty = { Action = true },
		GetPartySnapshot = { Action = true },
		GetLobbyPartySnapshot = { Action = true },
		JoinLobby = { Action = true, LobbyId = true },
		JoinPrivateLobby = { Action = true, LobbyId = true },
		LeaveLobby = { Action = true },
		UpdateLobbySettings = { Action = true, Settings = true },
		SetReady = { Action = true, Ready = true },
		GrantPrivateInvite = { Action = true, TargetUserId = true },
		StartMapVote = { Action = true, VoteDurationSeconds = true },
		CastMapVote = { Action = true, MapId = true },
		GetMapVote = { Action = true },
		GetPublicLobbies = { Action = true },
		GetLobbySnapshot = { Action = true, LobbyId = true },
		StartLobby = { Action = true },
		QueueGroup = { Action = true },
		UnqueueGroup = { Action = true },
		CancelStart = { Action = true, ExpectedRevision = true },
	}
	local schema = allowedFields[action]
	if schema == nil or not hasOnlyKeys(request, schema) then
		return response(false, nil, "InvalidRequest")
	end
	if not self:_consumeRateLimit(player, action) then
		return response(false, nil, "RateLimited")
	end

	local ok, result = pcall(function()
		if action == "CreateLobby" then
			local success, snapshot, reason = self._lobbies:CreateLobby(player, request.Settings)
			return response(success, snapshot, reason)
		elseif action == "CreateParty" then
			local success, snapshot, reason = self._parties:CreateParty(player)
			return response(success, snapshot, reason)
		elseif action == "InvitePartyMember" then
			if typeof(request.TargetUserId) ~= "number"
				or request.TargetUserId % 1 ~= 0 or request.TargetUserId <= 0 then
				return response(false, nil, "InvalidRequest")
			end
			local target = self._players:GetPlayerByUserId(request.TargetUserId)
			if target == nil then return response(false, nil, "InvalidTargetPlayer") end
			local success, result, reason = self._parties:InvitePartyMember(player, target)
			if success and result ~= nil and self._notificationRemote ~= nil then
				self._notificationRemote:FireClient(target, { Type = "PartyInvite", Invite = result.Invite })
			end
			return response(success, result, reason)
		elseif action == "JoinParty" then
			if typeof(request.PartyId) ~= "string" or #request.PartyId > 96
				or typeof(request.InviteToken) ~= "string" or #request.InviteToken > 96 then
				return response(false, nil, "InvalidRequest")
			end
			local success, snapshot, reason = self._parties:JoinParty(player, request.PartyId, request.InviteToken)
			return response(success, snapshot, reason)
		elseif action == "LeaveParty" then
			local success, snapshot, reason = self._parties:LeaveParty(player)
			return response(success, snapshot, reason)
		elseif action == "GetPartySnapshot" then
			local snapshot, reason = self._parties:GetPartySnapshot(player)
			if snapshot == nil and reason == nil then reason = "NotInParty" end
			return response(snapshot ~= nil, snapshot, reason)
		elseif action == "GetLobbyPartySnapshot" then
			local lobbyId = self._lobbies:GetPlayerLobbyId(player)
			if lobbyId == nil then return response(false, nil, "NotInLobby") end
			local snapshot, reason = self._parties:GetLobbySnapshot(lobbyId)
			return response(snapshot ~= nil, snapshot, reason)
		elseif action == "JoinLobby" then
			if typeof(request.LobbyId) ~= "string" or #request.LobbyId > 48 then
				return response(false, nil, "InvalidLobbyId")
			end
			local success, snapshot, reason = self._lobbies:JoinLobby(player, request.LobbyId)
			return response(success, snapshot, reason)
		elseif action == "JoinPrivateLobby" then
			if typeof(request.LobbyId) ~= "string" or #request.LobbyId > 48 then
				return response(false, nil, "InvalidLobbyId")
			end
			local success, snapshot, reason = self._lobbies:JoinPrivateLobby(player, request.LobbyId)
			return response(success, snapshot, reason)
		elseif action == "LeaveLobby" then
			local success, snapshot, reason = self._lobbies:LeaveLobby(player)
			return response(success, snapshot, reason)
		elseif action == "UpdateLobbySettings" then
			local success, snapshot, reason = self._lobbies:UpdateLobbySettings(player, request.Settings)
			return response(success, snapshot, reason)
		elseif action == "SetReady" then
			local success, snapshot, reason = self._lobbies:SetReady(player, request.Ready)
			return response(success, snapshot, reason)
		elseif action == "GrantPrivateInvite" then
			if typeof(request.TargetUserId) ~= "number"
				or request.TargetUserId % 1 ~= 0
				or request.TargetUserId <= 0 then
				return response(false, nil, "InvalidRequest")
			end
			local target = self._players:GetPlayerByUserId(request.TargetUserId)
			if target == nil then return response(false, nil, "InvalidTargetPlayer") end
			local success, snapshot, reason = self._lobbies:GrantPrivateInvite(player, target)
			return response(success, snapshot, reason)
		elseif action == "StartMapVote" then
			local lobbyId = self._lobbies:GetPlayerLobbyId(player)
			if lobbyId == nil then return response(false, nil, "NotInLobby") end
			local snapshot = self._lobbies:GetSnapshot(lobbyId)
			if snapshot == nil then return response(false, nil, "LobbyNotFound") end
			if snapshot.HostUserId ~= player.UserId then return response(false, nil, "NotHost") end
			local success, voteSnapshot, reason = self._mapVotes:StartVote(lobbyId, request.VoteDurationSeconds)
			if success then
				task.delay(request.VoteDurationSeconds, function()
					if not self._destroyed then
						self._mapVotes:FinalizeVote(lobbyId)
					end
				end)
			end
			return response(success, voteSnapshot, reason)
		elseif action == "CastMapVote" then
			local lobbyId = self._lobbies:GetPlayerLobbyId(player)
			if lobbyId == nil then return response(false, nil, "NotInLobby") end
			local success, voteSnapshot, reason = self._mapVotes:CastVote(player, lobbyId, request.MapId)
			return response(success, voteSnapshot, reason)
		elseif action == "GetMapVote" then
			local lobbyId = self._lobbies:GetPlayerLobbyId(player)
			if lobbyId == nil then return response(false, nil, "NotInLobby") end
			local voteSnapshot, reason = self._mapVotes:GetVoteSnapshot(lobbyId)
			return response(voteSnapshot ~= nil, voteSnapshot, reason)
		elseif action == "GetPublicLobbies" then
			local success, snapshots, reason = self._lobbies:GetPublicSnapshots()
			return response(success, snapshots, reason)
		elseif action == "GetLobbySnapshot" then
			if typeof(request.LobbyId) ~= "string" or #request.LobbyId > 48 then
				return response(false, nil, "InvalidLobbyId")
			end
			local snapshot, reason = self._lobbies:GetSnapshot(request.LobbyId)
			if snapshot == nil then return response(false, nil, reason) end
			local ownLobbyId = self._lobbies:GetPlayerLobbyId(player)
			if snapshot.Privacy == "Private" and ownLobbyId ~= snapshot.Id then
				return response(false, nil, "NotInLobby")
			end
			if snapshot.Privacy == "Public" and snapshot.State ~= "Open" and ownLobbyId ~= snapshot.Id then
				return response(false, nil, "LobbyNotOpen")
			end
			return response(true, snapshot, nil)
		elseif action == "StartLobby" then
			-- A 1–24 member social lobby is not a match roster. The party-aware
			-- allocator must construct a 2–12 roster before any transfer begins.
			return response(false, nil, "PartyQueueRequired")
		elseif action == "QueueGroup" then
			local success, snapshot, reason = self._queue:QueueGroup(player)
			return response(success, snapshot, reason)
		elseif action == "UnqueueGroup" then
			local success, snapshot, reason = self._queue:UnqueueGroup(player)
			return response(success, snapshot, reason)
		elseif action == "CancelStart" then
			if typeof(request.ExpectedRevision) ~= "number"
				or request.ExpectedRevision % 1 ~= 0
				or request.ExpectedRevision < 1 then
				return response(false, nil, "InvalidRequest")
			end
			local success, snapshot, reason = self._lobbies:CancelStart(player, request.ExpectedRevision)
			return response(success, snapshot, reason)
		end
		return response(false, nil, "InvalidRequest")
	end)

	if not ok or typeof(result) ~= "table" then
		return response(false, nil, "InternalError")
	end
	return result
end

function WaitingRoomServer:Start()
	if self._destroyed then return false, "ServiceUnavailable" end
	if self._started then return false, "AlreadyStarted" end

	local folder = self._replicatedStorage:FindFirstChild("RuinedSeasonRemotes")
	if folder == nil then
		folder = Instance.new("Folder")
		folder.Name = "RuinedSeasonRemotes"
		folder.Parent = self._replicatedStorage
	elseif not folder:IsA("Folder") then
		return false, "RemoteFolderConflict"
	end
	local requestRemote = folder:FindFirstChild("LobbyRequest")
	if requestRemote == nil then
		requestRemote = Instance.new("RemoteFunction")
		requestRemote.Name = "LobbyRequest"
		requestRemote.Parent = folder
	elseif not requestRemote:IsA("RemoteFunction") then
		return false, "RequestRemoteConflict"
	end
	local notificationRemote = folder:FindFirstChild("LobbyNotification")
	if notificationRemote == nil then
		notificationRemote = Instance.new("RemoteEvent")
		notificationRemote.Name = "LobbyNotification"
		notificationRemote.Parent = folder
	elseif not notificationRemote:IsA("RemoteEvent") then
		return false, "NotificationRemoteConflict"
	end

	self._folder = folder
	self._requestRemote = requestRemote
	self._notificationRemote = notificationRemote
	requestRemote.OnServerInvoke = function(player, request)
		return self:_handle(player, request)
	end
	table.insert(self._connections, self._lobbies.LobbyChanged.Event:Connect(function(changeType, lobbyId, snapshot)
		task.defer(function()
			self:_notifyMembers(changeType, snapshot)
		end)
	end))
	table.insert(self._connections, self._parties.PartyChanged.Event:Connect(function(changeType, lobbyId, partyLobbySnapshot, partySnapshot)
		task.defer(function()
			local lobby = self._lobbies:GetSnapshot(lobbyId)
			if lobby == nil or self._notificationRemote == nil then return end
			for _, member in ipairs(lobby.Members) do
				local target = self._players:GetPlayerByUserId(member.UserId)
				if target ~= nil then
					self._notificationRemote:FireClient(target, {
						Type = changeType,
						PartyLobbySnapshot = partyLobbySnapshot,
						PartySnapshot = partySnapshot,
					})
				end
			end
		end)
	end))
	table.insert(self._connections, self._players.PlayerRemoving:Connect(function(player)
		self._parties:PlayerRemoving(player)
		self._lobbies:PlayerRemoving(player)
		self._rateBuckets[player.UserId] = nil
	end))
	self._started = true
	return true, nil
end

function WaitingRoomServer:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	self._started = false
	for _, connection in ipairs(self._connections) do
		connection:Disconnect()
	end
	table.clear(self._connections)
	if self._requestRemote then
		self._requestRemote.OnServerInvoke = nil
	end
	self._requestRemote = nil
	self._notificationRemote = nil
	self._folder = nil
	table.clear(self._rateBuckets)
	-- Shared LobbyService, MatchCoordinator, and MapVoteService are bootstrap-owned.
	return true
end

return WaitingRoomServer
