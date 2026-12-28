--!strict
-- RUINED SEASON | PartyService
-- Party identity is deliberately separate from the 1–24 social LobbyService.
-- Premade parties are indivisible queue groups; every member remains eligible
-- for either Survivor or the single human Threat Controller during initial role assignment.
-- Active-match public backfill remains Survivor-only.

local PartyService = {}
PartyService.__index = PartyService

local MAX_PARTY_MEMBERS = 3
local MIN_PARTY_MEMBERS = 2

local function isInteger(value: any): boolean
	return typeof(value) == "number" and value == value and value ~= math.huge
		and value ~= -math.huge and value % 1 == 0
end

local function validId(value: any): boolean
	return typeof(value) == "string" and #value > 0 and #value <= 96
		and string.match(value, "^[%w_%-]+$") ~= nil
end

local function cloneMember(member: any)
	return {
		UserId = member.UserId,
		JoinOrder = member.JoinOrder,
		JoinedAt = member.JoinedAt,
	}
end

local function cloneMembers(members: {any})
	local result = {}
	for _, member in ipairs(members) do table.insert(result, cloneMember(member)) end
	table.sort(result, function(a, b)
		if a.JoinOrder == b.JoinOrder then return a.UserId < b.UserId end
		return a.JoinOrder < b.JoinOrder
	end)
	return result
end

local function memberInLobby(snapshot: any, userId: number)
	for _, member in ipairs(snapshot.Members) do
		if member.UserId == userId then return member end
	end
	return nil
end

function PartyService.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.Players ~= nil, "PlayersRequired")
	assert(dependencies.LobbyService ~= nil, "LobbyServiceRequired")
	assert(dependencies.HttpService ~= nil, "HttpServiceRequired")
	assert(dependencies.MapCatalog ~= nil, "MapCatalogRequired")
	assert(isInteger(dependencies.SourcePlaceId) and dependencies.SourcePlaceId > 0, "SourcePlaceIdRequired")
	assert(validId(dependencies.SourceJobId), "SourceJobIdRequired")

	local self = setmetatable({}, PartyService)
	self._players = dependencies.Players
	self._lobbies = dependencies.LobbyService
	self._http = dependencies.HttpService
	self._mapCatalog = dependencies.MapCatalog
	self._sourcePlaceId = dependencies.SourcePlaceId
	self._sourceJobId = dependencies.SourceJobId
	self._wallClock = dependencies.WallClock or os.time
	self._inviteTtlSeconds = dependencies.InviteTtlSeconds or 60
	self._parties = {}
	self._partyByUser = {}
	self._soloStates = {}
	self._invites = {}
	self._destroyed = false
	self._partyChanged = Instance.new("BindableEvent")
	self.PartyChanged = self._partyChanged
	self._lobbyConnection = self._lobbies.LobbyChanged.Event:Connect(function(changeType, lobbyId, snapshot)
		self:_reconcileLobby(lobbyId, snapshot)
	end)
	assert(typeof(self._wallClock) == "function", "InvalidWallClock")
	assert(isInteger(self._inviteTtlSeconds) and self._inviteTtlSeconds >= 10, "InvalidInviteTtl")
	return self
end

function PartyService:_newId(prefix: string): string
	return prefix .. self._http:GenerateGUID(false)
end

function PartyService:_getLobby(player: any)
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= self._players then
		return nil, nil, "InvalidPlayer"
	end
	local lobbyId = self._lobbies:GetPlayerLobbyId(player)
	if lobbyId == nil then return nil, nil, "NotInLobby" end
	local snapshot, reason = self._lobbies:GetSnapshot(lobbyId)
	if snapshot == nil then return nil, nil, reason or "LobbyNotFound" end
	if snapshot.State ~= "Open" then return nil, nil, "LobbyNotOpen" end
	if memberInLobby(snapshot, player.UserId) == nil then return nil, nil, "NotInLobby" end
	return lobbyId, snapshot, nil
end

function PartyService:_partySnapshot(party: any)
	if party == nil then return nil end
	return {
		PartyId = party.PartyId,
		LobbyId = party.LobbyId,
		LeaderUserId = party.LeaderUserId,
		Generation = party.Generation,
		Revision = party.Revision,
		State = party.State,
		QueueStatus = party.QueueStatus,
		QueuedAt = party.QueuedAt,
		MemberCount = #party.Members,
		MaximumMembers = MAX_PARTY_MEMBERS,
		Members = cloneMembers(party.Members),
	}
end

function PartyService:_publish(changeType: string, lobbyId: string, party: any?)
	self._partyChanged:Fire(changeType, lobbyId, self:GetLobbySnapshot(lobbyId), if party then self:_partySnapshot(party) else nil)
end

function PartyService:GetPartySnapshot(player: any)
	if typeof(player) ~= "Instance" or not player:IsA("Player") then return nil, "InvalidPlayer" end
	local partyId = self._partyByUser[player.UserId]
	if partyId == nil then return nil, nil end
	local party = self._parties[partyId]
	if party == nil then return nil, nil end
	return self:_partySnapshot(party), nil
end

function PartyService:GetLobbySnapshot(lobbyId: string)
	local lobby, reason = self._lobbies:GetSnapshot(lobbyId)
	if lobby == nil then return nil, reason or "LobbyNotFound" end
	local parties, grouped = {}, {}
	for _, party in pairs(self._parties) do
		if party.LobbyId == lobbyId and party.State ~= "Closed" then
			table.insert(parties, self:_partySnapshot(party))
			for _, member in ipairs(party.Members) do grouped[member.UserId] = true end
		end
	end
	table.sort(parties, function(a, b) return a.PartyId < b.PartyId end)
	local soloUserIds = {}
	for _, member in ipairs(lobby.Members) do
		if not grouped[member.UserId] then table.insert(soloUserIds, member.UserId) end
	end
	table.sort(soloUserIds)
	return {
		LobbyId = lobbyId,
		LobbyRevision = lobby.Revision,
		Parties = parties,
		SoloUserIds = soloUserIds,
		MaximumPartyMembers = MAX_PARTY_MEMBERS,
	}, nil
end

function PartyService:CreateParty(player: any)
	local lobbyId, lobby, reason = self:_getLobby(player)
	if lobbyId == nil then return false, nil, reason end
	if self._partyByUser[player.UserId] ~= nil then return false, nil, "AlreadyInParty" end
	local member = memberInLobby(lobby, player.UserId)
	local partyId = self:_newId("P_")
	local party = {
		PartyId = partyId,
		LobbyId = lobbyId,
		LeaderUserId = player.UserId,
		Generation = 1,
		Revision = 1,
		State = "Open",
		QueueStatus = nil,
		QueuedAt = nil,
		QueueLobbyRevision = nil,
		QueueMapId = nil,
		ReservationId = nil,
		StartToken = nil,
		Members = { cloneMember(member) },
		LockedMembers = nil,
		LastReleasedReservationId = nil,
		LastReleasedStartToken = nil,
		LastReleasedLobbyRevision = nil,
		LastReleasedGroupRevision = nil,
		LastReleasedShouldRequeue = nil,
	}
	self._parties[partyId] = party
	self._partyByUser[player.UserId] = partyId
	self:_publish("PartyCreated", lobbyId, party)
	return true, self:_partySnapshot(party), nil
end

function PartyService:InvitePartyMember(leader: any, target: any)
	local partyId = self._partyByUser[leader.UserId]
	local party = if partyId then self._parties[partyId] else nil
	if party == nil then return false, nil, "NotInParty" end
	if party.LeaderUserId ~= leader.UserId then return false, nil, "PartyNotLeader" end
	if party.State ~= "Open" or party.QueueStatus ~= nil then return false, nil, "PartyLocked" end
	if #party.Members >= MAX_PARTY_MEMBERS then return false, nil, "PartyFull" end
	if typeof(target) ~= "Instance" or not target:IsA("Player") or target.Parent ~= self._players then
		return false, nil, "InvalidTargetPlayer"
	end
	if self._lobbies:GetPlayerLobbyId(target) ~= party.LobbyId then return false, nil, "TargetNotInLobby" end
	if self._partyByUser[target.UserId] ~= nil then return false, nil, "AlreadyInParty" end
	local lobby = self._lobbies:GetSnapshot(party.LobbyId)
	local member = if lobby then memberInLobby(lobby, target.UserId) else nil
	if member == nil then return false, nil, "TargetNotInLobby" end
	local token = self:_newId("PI_")
	local expiresAt = self._wallClock() + self._inviteTtlSeconds
	self._invites[target.UserId] = {
		PartyId = party.PartyId,
		LobbyId = party.LobbyId,
		InviteToken = token,
		ExpiresAt = expiresAt,
		LeaderUserId = leader.UserId,
	}
	return true, {
		Party = self:_partySnapshot(party),
		Invite = {
			PartyId = party.PartyId,
			LobbyId = party.LobbyId,
			LeaderUserId = leader.UserId,
			InviteToken = token,
			ExpiresAt = expiresAt,
		},
	}, nil
end

function PartyService:JoinParty(player: any, partyId: string, inviteToken: string)
	if not validId(partyId) or not validId(inviteToken) then return false, nil, "InvalidRequest" end
	local lobbyId, lobby, reason = self:_getLobby(player)
	if lobbyId == nil then return false, nil, reason end
	if self._partyByUser[player.UserId] ~= nil then return false, nil, "AlreadyInParty" end
	local invite = self._invites[player.UserId]
	local party = self._parties[partyId]
	if invite == nil or invite.PartyId ~= partyId or invite.InviteToken ~= inviteToken then
		return false, nil, "PartyInviteRequired"
	end
	if invite.ExpiresAt < self._wallClock() then
		self._invites[player.UserId] = nil
		return false, nil, "PartyInviteExpired"
	end
	if party == nil or party.LobbyId ~= lobbyId or invite.LobbyId ~= lobbyId then
		return false, nil, "PartyNotFound"
	end
	if party.State ~= "Open" or party.QueueStatus ~= nil then return false, nil, "PartyLocked" end
	if #party.Members >= MAX_PARTY_MEMBERS then return false, nil, "PartyFull" end
	local member = memberInLobby(lobby, player.UserId)
	if member == nil then return false, nil, "NotInLobby" end
	table.insert(party.Members, cloneMember(member))
	table.sort(party.Members, function(a, b) return a.JoinOrder < b.JoinOrder end)
	party.Generation += 1
	party.Revision += 1
	self._partyByUser[player.UserId] = partyId
	self._invites[player.UserId] = nil
	self:_publish("PartyMemberJoined", lobbyId, party)
	return true, self:_partySnapshot(party), nil
end

function PartyService:LeaveParty(player: any)
	local partyId = self._partyByUser[player.UserId]
	local party = if partyId then self._parties[partyId] else nil
	if party == nil then return false, nil, "NotInParty" end
	if party.State ~= "Open" or party.QueueStatus ~= nil then return false, nil, "PartyLocked" end
	local remaining = {}
	for _, member in ipairs(party.Members) do
		if member.UserId ~= player.UserId then table.insert(remaining, member) end
	end
	self._partyByUser[player.UserId] = nil
	party.Generation += 1
	party.Revision += 1
	if #remaining < MIN_PARTY_MEMBERS then
		for _, member in ipairs(remaining) do self._partyByUser[member.UserId] = nil end
		party.State = "Closed"
		party.Members = {}
		self._parties[partyId] = nil
		self:_publish("PartyDisbanded", party.LobbyId, nil)
		return true, { Disbanded = true, PartyId = partyId }, nil
	end
	party.Members = remaining
	if party.LeaderUserId == player.UserId then party.LeaderUserId = remaining[1].UserId end
	self:_publish("PartyMemberLeft", party.LobbyId, party)
	return true, self:_partySnapshot(party), nil
end

function PartyService:_getGroup(groupId: string)
	if string.sub(groupId, 1, 5) == "SOLO_" then
		local userId = tonumber(string.sub(groupId, 6))
		if not isInteger(userId) or userId <= 0 then return nil, nil end
		return "Solo", self._soloStates[userId], userId
	end
	return "Party", self._parties[groupId], nil
end

function PartyService:_groupSnapshot(groupKind: string, group: any, soloUserId: number?, lobby: any)
	local members
	local groupId
	local groupGeneration
	local groupRevision
	local queuedAt
	local roleEligibility
	if groupKind == "Party" then
		members = cloneMembers(group.Members)
		groupId = group.PartyId
		groupGeneration = group.Generation
		groupRevision = group.Revision
		queuedAt = group.QueuedAt
		roleEligibility = "ControllerOrSurvivor"
	else
		local member = memberInLobby(lobby, soloUserId)
		if member == nil then return nil end
		members = { cloneMember(member) }
		groupId = "SOLO_" .. tostring(soloUserId)
		groupGeneration = group.Generation
		groupRevision = group.Revision
		queuedAt = group.QueuedAt
		roleEligibility = "ControllerOrSurvivor"
	end
	return {
		GroupId = groupId,
		GroupKind = groupKind,
		GroupGeneration = groupGeneration,
		GroupRevision = groupRevision,
		RoleEligibility = roleEligibility,
		LobbyId = lobby.Id,
		LobbyRevision = lobby.Revision,
		MapId = lobby.MapId,
		SourcePlaceId = self._sourcePlaceId,
		SourceJobId = self._sourceJobId,
		QueuedAt = queuedAt,
		Members = members,
	}
end

function PartyService:QueueGroup(player: any)
	local lobbyId, lobby, reason = self:_getLobby(player)
	if lobbyId == nil then return false, nil, reason end
	if not self._mapCatalog.IsKnown(lobby.MapId) then return false, nil, "InvalidMapId" end
	if not self._mapCatalog.IsRuntimeReady(lobby.MapId) then return false, nil, "MapNotRuntimeReady" end
	local partyId = self._partyByUser[player.UserId]
	local groupKind = if partyId then "Party" else "Solo"
	local group = if partyId then self._parties[partyId] else self._soloStates[player.UserId]
	if group == nil then
		group = if groupKind == "Party" then nil else { LobbyId = lobbyId, Generation = 1, Revision = 1 }
		if groupKind == "Solo" then self._soloStates[player.UserId] = group end
	end
	if group == nil then return false, nil, "PartyNotFound" end
	if groupKind == "Party" and group.LeaderUserId ~= player.UserId then return false, nil, "PartyNotLeader" end
	if group.State ~= nil and group.State ~= "Open" then return false, nil, "PartyLocked" end
	if group.QueueStatus ~= nil then return false, nil, "AlreadyQueued" end
	if groupKind == "Party" and (#group.Members < MIN_PARTY_MEMBERS or #group.Members > MAX_PARTY_MEMBERS) then
		return false, nil, "PartySizeInvalid"
	end
	local expected = if groupKind == "Party" then group.Members else { { UserId = player.UserId } }
	for _, member in ipairs(expected) do
		local current = memberInLobby(lobby, member.UserId)
		if current == nil then return false, nil, "PartyMemberNotInLobby" end
		if current.Ready ~= true then return false, nil, "NotReady" end
	end
	group.QueueStatus = "Queued"
	group.QueuedAt = self._wallClock()
	group.QueueLobbyRevision = lobby.Revision
	group.QueueMapId = lobby.MapId
	group.Revision += 1
	local ticket = self:_groupSnapshot(groupKind, group, if groupKind == "Solo" then player.UserId else nil, lobby)
	self:_publish("PartyGroupQueued", lobbyId, if groupKind == "Party" then group else nil)
	return true, ticket, nil
end

function PartyService:UnqueueGroup(player: any)
	local partyId = self._partyByUser[player.UserId]
	local groupKind = if partyId then "Party" else "Solo"
	local group = if partyId then self._parties[partyId] else self._soloStates[player.UserId]
	if group == nil or group.QueueStatus ~= "Queued" then return false, nil, "NotQueued" end
	if groupKind == "Party" and group.LeaderUserId ~= player.UserId then return false, nil, "PartyNotLeader" end
	group.QueueStatus = nil
	group.QueuedAt = nil
	group.QueueLobbyRevision = nil
	group.QueueMapId = nil
	group.Revision += 1
	local lobbyId = if groupKind == "Party" then group.LobbyId else self._lobbies:GetPlayerLobbyId(player)
	self:_publish("PartyGroupUnqueued", lobbyId, if groupKind == "Party" then group else nil)
	return true, if groupKind == "Party" then self:_partySnapshot(group) else { UserId = player.UserId, Queued = false }, nil
end

function PartyService:GetQueuedGroups(lobbyId: string)
	local lobby, reason = self._lobbies:GetSnapshot(lobbyId)
	if lobby == nil or lobby.State ~= "Open" then return {}, reason or "LobbyNotOpen" end
	local groups = {}
	for _, party in pairs(self._parties) do
		if party.LobbyId == lobbyId and party.QueueStatus == "Queued"
			and party.QueueMapId == lobby.MapId then
			local ticket = self:_groupSnapshot("Party", party, nil, lobby)
			if ticket ~= nil then table.insert(groups, ticket) end
		end
	end
	for userId, state in pairs(self._soloStates) do
		if state.QueueStatus == "Queued" then
			local player = self._players:GetPlayerByUserId(userId)
			if state.LobbyId == lobbyId and player ~= nil
				and self._lobbies:GetPlayerLobbyId(player) == lobbyId
				and state.QueueMapId == lobby.MapId then
				local ticket = self:_groupSnapshot("Solo", state, userId, lobby)
				if ticket ~= nil then table.insert(groups, ticket) end
			end
		end
	end
	table.sort(groups, function(a, b)
		if a.QueuedAt == b.QueuedAt then return a.GroupId < b.GroupId end
		return a.QueuedAt < b.QueuedAt
	end)
	return groups, nil
end

function PartyService:LockQueueGroup(groupId: string, reservationId: string, expectedLobbyRevision: number, expectedGroupRevision: number, expectedGeneration: number)
	if not validId(groupId) or not validId(reservationId)
		or not isInteger(expectedLobbyRevision) or not isInteger(expectedGroupRevision)
		or not isInteger(expectedGeneration) then return false, nil, "InvalidQueueLock" end
	local kind, group, soloUserId = self:_getGroup(groupId)
	if group == nil then return false, nil, "PartyNotFound" end
	if group.QueueStatus == "Reserved" and group.ReservationId == reservationId then
		return true, {
			GroupId = groupId, GroupKind = kind, ReservationId = reservationId,
			SourceJobId = self._sourceJobId,
			StartToken = group.StartToken, ExpectedLobbyRevision = expectedLobbyRevision,
			LockedLobbyRevision = group.LockedLobbyRevision,
			ExpectedGroupRevision = expectedGroupRevision, LockedGroupRevision = group.Revision,
			GroupGeneration = group.LockedGeneration, Members = cloneMembers(group.LockedMembers),
		}, nil
	end
	if group.QueueStatus ~= "Queued" or group.Revision ~= expectedGroupRevision
		or group.Generation ~= expectedGeneration then return false, nil, "StaleGroupRevision" end
	local lobbyId = if kind == "Party" then group.LobbyId else group.LobbyId
	if lobbyId == nil then return false, nil, "NotInLobby" end
	local lobby = self._lobbies:GetSnapshot(lobbyId)
	if lobby == nil or lobby.State ~= "Open" or lobby.Revision < expectedLobbyRevision
		or lobby.MapId ~= group.QueueMapId or not self._mapCatalog.IsRuntimeReady(lobby.MapId) then
		return false, nil, "StaleLobbyRevision"
	end
	local members
	if kind == "Party" then
		members = cloneMembers(group.Members)
	else
		local soloMember = memberInLobby(lobby, soloUserId)
		if soloMember == nil then return false, nil, "PartyMemberNotInLobby" end
		members = { cloneMember(soloMember) }
	end
	for _, member in ipairs(members) do
		local current = memberInLobby(lobby, member.UserId)
		if current == nil or current.Ready ~= true
			or current.JoinOrder ~= member.JoinOrder or current.JoinedAt ~= member.JoinedAt then
			return false, nil, "PartyMemberChanged"
		end
	end
	group.QueueStatus = "Reserved"
	group.ReservationId = reservationId
	group.StartToken = self:_newId("PT_")
	group.LockedLobbyRevision = lobby.Revision
	group.LockedGeneration = group.Generation
	group.LockedMembers = cloneMembers(members)
	group.Revision += 1
	return true, {
		GroupId = groupId, GroupKind = kind, ReservationId = reservationId,
		SourceJobId = self._sourceJobId,
		StartToken = group.StartToken, ExpectedLobbyRevision = expectedLobbyRevision,
		LockedLobbyRevision = lobby.Revision,
		ExpectedGroupRevision = expectedGroupRevision, LockedGroupRevision = group.Revision,
		GroupGeneration = group.LockedGeneration, Members = cloneMembers(group.LockedMembers),
	}, nil
end

function PartyService:ReleaseQueueGroup(groupId: string, reservationId: string, startToken: string, expectedLobbyRevision: number, expectedGroupRevision: number, expectedGeneration: number)
	if not validId(groupId) or not validId(reservationId)
		or (startToken ~= "" and not validId(startToken))
		or not isInteger(expectedLobbyRevision) or not isInteger(expectedGroupRevision)
		or not isInteger(expectedGeneration) then
		return false, nil, "InvalidQueueUnlock"
	end
	local kind, group, soloUserId = self:_getGroup(groupId)
	if group == nil then
		return true, { ShouldRequeue = false, UnlockedLobbyRevision = expectedLobbyRevision, UnlockedGroupRevision = expectedGroupRevision, UnlockedGroupGeneration = expectedGeneration }, nil
	end
	if group.LastReleasedReservationId == reservationId then
		return true, {
			ShouldRequeue = group.LastReleasedShouldRequeue == true,
			UnlockedLobbyRevision = group.LastReleasedLobbyRevision,
			UnlockedGroupRevision = group.LastReleasedGroupRevision,
			UnlockedGroupGeneration = group.LastReleasedGeneration,
		}, nil
	end
	if group.QueueStatus == "Queued" and group.ReservationId == nil
		and group.Revision == expectedGroupRevision then
		local lobby = self._lobbies:GetSnapshot(group.LobbyId)
		local shouldRequeue = lobby ~= nil and lobby.State == "Open"
			and lobby.MapId == group.QueueMapId
		local members = if kind == "Party" then group.Members else { { UserId = soloUserId } }
		if shouldRequeue then
			for _, member in ipairs(members) do
				local current = memberInLobby(lobby, member.UserId)
				if current == nil or current.Ready ~= true then shouldRequeue = false break end
			end
		end
		if not shouldRequeue then
			group.QueueStatus = nil
			group.QueuedAt = nil
			group.QueueLobbyRevision = nil
			group.QueueMapId = nil
			group.Revision += 1
		end
		return true, {
			ShouldRequeue = shouldRequeue,
			UnlockedLobbyRevision = if lobby then lobby.Revision else expectedLobbyRevision,
			UnlockedGroupRevision = group.Revision,
			UnlockedGroupGeneration = group.Generation,
		}, nil
	end
	if (group.QueueStatus ~= "Reserved" and group.QueueStatus ~= "Invalidated")
		or group.ReservationId ~= reservationId
		or (startToken ~= "" and group.StartToken ~= startToken) then
		-- A selected group may have been invalidated before its source lock
		-- reached this server. Acknowledge a safe no-requeue unlock.
		if group.ReservationId == nil and (group.QueueStatus == nil or group.QueueStatus == "Invalidated") then
			group.QueueStatus = nil
			group.QueuedAt = nil
			group.QueueLobbyRevision = nil
			group.QueueMapId = nil
			group.LastReleasedReservationId = reservationId
			group.LastReleasedStartToken = startToken
			group.LastReleasedLobbyRevision = expectedLobbyRevision
			group.LastReleasedGroupRevision = group.Revision
			group.LastReleasedGeneration = group.Generation
			group.LastReleasedShouldRequeue = false
			return true, {
				ShouldRequeue = false,
				UnlockedLobbyRevision = expectedLobbyRevision,
				UnlockedGroupRevision = group.Revision,
				UnlockedGroupGeneration = group.Generation,
			}, nil
		end
		return false, nil, "QueueLockMismatch"
	end
	local shouldRequeue = group.Generation == group.LockedGeneration and group.QueueStatus ~= "Invalidated"
	local lobbyId = group.LobbyId
	local lobby = if lobbyId then self._lobbies:GetSnapshot(lobbyId) else nil
	if lobby == nil or lobby.State ~= "Open" or lobby.Revision < expectedLobbyRevision
		or lobby.MapId ~= group.QueueMapId then
		shouldRequeue = false
	else
		local lockedMembers = if kind == "Party" then group.LockedMembers else { { UserId = soloUserId } }
		for _, member in ipairs(lockedMembers or {}) do
			local current = memberInLobby(lobby, member.UserId)
			if current == nil or current.Ready ~= true then shouldRequeue = false break end
		end
	end
	group.QueueStatus = if shouldRequeue then "Queued" else nil
	group.ReservationId = nil
	group.StartToken = nil
	group.LockedMembers = nil
	group.LockedGeneration = nil
	group.LockedLobbyRevision = nil
	if not shouldRequeue then
		group.QueuedAt = nil
		group.QueueLobbyRevision = nil
		group.QueueMapId = nil
		if kind == "Party" and lobby ~= nil then
			local remaining = {}
			local present = {}
			for _, member in ipairs(lobby.Members) do present[member.UserId] = true end
			for _, member in ipairs(group.Members) do
				if present[member.UserId] then
					table.insert(remaining, member)
				else
					self._partyByUser[member.UserId] = nil
				end
			end
			group.Members = remaining
			if #remaining < MIN_PARTY_MEMBERS then
				for _, member in ipairs(remaining) do self._partyByUser[member.UserId] = nil end
				group.State = "Closed"
				self._parties[group.PartyId] = nil
			elseif not present[group.LeaderUserId] then
				group.LeaderUserId = remaining[1].UserId
			end
		end
	end
	group.Revision += 1
	group.LastReleasedReservationId = reservationId
	group.LastReleasedStartToken = startToken
	group.LastReleasedLobbyRevision = if lobby then lobby.Revision else expectedLobbyRevision
	group.LastReleasedGroupRevision = group.Revision
	group.LastReleasedGeneration = group.Generation
	group.LastReleasedShouldRequeue = shouldRequeue
	return true, {
		ShouldRequeue = shouldRequeue,
		UnlockedLobbyRevision = group.LastReleasedLobbyRevision,
		UnlockedGroupRevision = group.LastReleasedGroupRevision,
		UnlockedGroupGeneration = group.LastReleasedGeneration,
	}, nil
end

function PartyService:_reconcileLobby(lobbyId: string, lobbySnapshot: any?)
	if self._destroyed then return end
	for partyId, party in pairs(self._parties) do
		if party.LobbyId == lobbyId then
			local present = {}
			if lobbySnapshot ~= nil then
				for _, member in ipairs(lobbySnapshot.Members) do present[member.UserId] = member end
			end
			local missing = {}
			local notReady = false
			for _, member in ipairs(party.Members) do
				if present[member.UserId] == nil then
					table.insert(missing, member.UserId)
				elseif present[member.UserId].Ready ~= true then
					notReady = true
				end
			end
			if #missing > 0 or notReady or lobbySnapshot == nil or lobbySnapshot.State ~= "Open" then
				party.Generation += 1
				party.Revision += 1
				if party.QueueStatus == "Reserved" or party.QueueStatus == "Invalidated" then
					party.QueueStatus = "Invalidated"
				else
					party.QueueStatus = nil
					party.QueuedAt = nil
					party.QueueLobbyRevision = nil
					party.QueueMapId = nil
					for _, userId in ipairs(missing) do
						self._partyByUser[userId] = nil
					end
					local remaining = {}
					for _, member in ipairs(party.Members) do
						if present[member.UserId] ~= nil then table.insert(remaining, member) end
					end
					party.Members = remaining
					if #remaining < MIN_PARTY_MEMBERS or lobbySnapshot == nil or lobbySnapshot.State ~= "Open" then
						for _, member in ipairs(remaining) do self._partyByUser[member.UserId] = nil end
						self._parties[partyId] = nil
						party.State = "Closed"
					elseif not present[party.LeaderUserId] then
						party.LeaderUserId = remaining[1].UserId
					end
				end
				self:_publish("PartyInvalidated", lobbyId, party)
			elseif (party.QueueStatus == "Queued" or party.QueueStatus == "Reserved")
				and party.QueueMapId ~= lobbySnapshot.MapId then
				if party.QueueStatus == "Reserved" then
					party.QueueStatus = "Invalidated"
				else
					party.QueueStatus = nil
					party.QueuedAt = nil
					party.QueueLobbyRevision = nil
					party.QueueMapId = nil
				end
				party.Generation += 1
				party.Revision += 1
				self:_publish("PartyQueueInvalidated", lobbyId, party)
			end
		end
	end
	for userId, state in pairs(self._soloStates) do
		if state.LobbyId == lobbyId then
			local member = if lobbySnapshot then memberInLobby(lobbySnapshot, userId) else nil
			local mapChanged = state.QueueStatus ~= nil
				and (lobbySnapshot == nil or state.QueueMapId ~= lobbySnapshot.MapId)
			if member == nil or (member.Ready ~= true and state.QueueStatus ~= nil) or mapChanged then
				state.Generation += 1
				state.Revision += 1
				if state.QueueStatus == "Reserved" or state.QueueStatus == "Invalidated" then
					state.QueueStatus = "Invalidated"
				else
					state.QueueStatus = nil
					state.QueuedAt = nil
					state.QueueLobbyRevision = nil
					state.QueueMapId = nil
				end
			end
		end
	end
end

function PartyService:PlayerRemoving(player: any)
	if typeof(player) ~= "Instance" or not player:IsA("Player") then return false end
	local state = self._soloStates[player.UserId]
	if state == nil then return true end
	state.Generation += 1
	state.Revision += 1
	if state.QueueStatus == "Reserved" or state.QueueStatus == "Invalidated" then
		state.QueueStatus = "Invalidated"
	else
		state.QueueStatus = nil
		state.QueuedAt = nil
		state.QueueLobbyRevision = nil
		state.QueueMapId = nil
	end
	return true
end

function PartyService:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	if self._lobbyConnection then self._lobbyConnection:Disconnect() end
	self._partyChanged:Destroy()
	table.clear(self._parties)
	table.clear(self._partyByUser)
	table.clear(self._soloStates)
	table.clear(self._invites)
	return true
end

return PartyService
