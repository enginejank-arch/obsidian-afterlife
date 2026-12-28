--!strict
-- RUINED_SEASON | MatchBackend
-- Durable reserved-match preparation and transfer reconciliation.
-- Uses ReservedServerId + TeleportAsync; legacy access codes are intentionally omitted.

local MatchBackend = {}
MatchBackend.__index = MatchBackend

local MapCatalog = require(script.Parent:WaitForChild("MapCatalog"))
local CompositeMatchTransfer = require(script.Parent:WaitForChild("CompositeMatchTransfer"))
local COMPOSITE_LAUNCH_CLAIM_RECOVERY_SECONDS = 30 -- operational recovery lease; not a gameplay timer.

local function isInteger(value: any): boolean
	return typeof(value) == "number"
		and value == value
		and value ~= math.huge
		and value ~= -math.huge
		and value % 1 == 0
end

local function copyMap(source: any): any
	local result = {}
	if typeof(source) == "table" then
		for key, value in pairs(source) do result[key] = value end
	end
	return result
end

local function copyArray(source: any): {any}
	local result = {}
	if typeof(source) == "table" then
		for _, value in ipairs(source) do table.insert(result, value) end
	end
	return result
end

local function copyRoster(source: any): {any}
	local result = {}
	if typeof(source) == "table" then
		for _, entry in ipairs(source) do
			local copied = {
				UserId = entry.UserId,
				JoinOrder = entry.JoinOrder,
				JoinedAt = entry.JoinedAt,
			}
			if entry.GroupId ~= nil then
				copied.GroupId = entry.GroupId
				copied.GroupKind = entry.GroupKind
				copied.GroupGeneration = entry.GroupGeneration
				copied.RoleEligibility = entry.RoleEligibility
			end
			table.insert(result, copied)
		end
	end
	return result
end

local function preparedMatch(record: any): any
	return {
		MatchId = record.MatchId,
		PlaceId = record.PlaceId,
		ReservedServerId = record.ReservedServerId,
		MapId = record.MapId,
		RosterUserIds = copyArray(record.RosterUserIds),
		Roster = copyRoster(record.Roster),
	}
end

local function sameArray(a: any, b: any, fields: {string}?): boolean
	if typeof(a) ~= "table" or typeof(b) ~= "table" or #a ~= #b then return false end
	for index, left in ipairs(a) do
		local right = b[index]
		if fields == nil then
			if left ~= right then return false end
		else
			if typeof(left) ~= "table" or typeof(right) ~= "table" then return false end
			for _, field in ipairs(fields) do if left[field] ~= right[field] then return false end end
		end
	end
	return true
end

local function sameCompositeAllocation(stored: any, proposed: any): boolean
	if stored.MatchId ~= proposed.MatchId or stored.AllocationId ~= proposed.AllocationId
		or stored.ReservationId ~= proposed.ReservationId
		or stored.PlaceId ~= proposed.PlaceId or stored.MapId ~= proposed.MapId
		or stored.MaximumPlayers ~= proposed.MaximumPlayers
		or not sameArray(stored.RosterUserIds, proposed.RosterUserIds)
		or not sameArray(stored.Roster, proposed.Roster, {
			"UserId", "GroupId", "GroupKind", "GroupGeneration", "RoleEligibility", "JoinOrder", "JoinedAt",
		})
		or #stored.Groups ~= #proposed.Groups then return false end
	local groupFields = {
		"GroupId", "GroupKind", "GroupGeneration", "RoleEligibility", "LobbyId", "MapId",
		"ExpectedLobbyRevision", "LockedLobbyRevision", "ExpectedGroupRevision", "LockedGroupRevision",
		"ReservationId", "StartToken", "SourceJobId", "SourcePlaceId",
	}
	for index, group in ipairs(stored.Groups) do
		local candidate = proposed.Groups[index]
		if candidate == nil then return false end
		for _, field in ipairs(groupFields) do if group[field] ~= candidate[field] then return false end end
		if not sameArray(group.UserIds, candidate.UserIds)
			or not sameArray(group.Members, candidate.Members, { "UserId", "JoinOrder", "JoinedAt", "Ready" }) then
			return false
		end
	end
	return true
end

local function compositePrepared(record: any): any
	local groups = {}
	for _, group in ipairs(record.Groups) do
		table.insert(groups, {
			GroupId = group.GroupId, GroupKind = group.GroupKind,
			GroupGeneration = group.GroupGeneration, RoleEligibility = group.RoleEligibility,
			LobbyId = group.LobbyId, MapId = group.MapId,
			ExpectedLobbyRevision = group.ExpectedLobbyRevision, LockedLobbyRevision = group.LockedLobbyRevision,
			ExpectedGroupRevision = group.ExpectedGroupRevision, LockedGroupRevision = group.LockedGroupRevision,
			ReservationId = group.ReservationId, StartToken = group.StartToken,
			SourceJobId = group.SourceJobId, SourcePlaceId = group.SourcePlaceId,
			UserIds = copyArray(group.UserIds), Members = copyArray(group.Members),
		})
	end
	return {
		Version = 2, MatchId = record.MatchId, AllocationId = record.AllocationId,
		ReservationId = record.ReservationId, RecordRevision = record.RecordRevision, PlaceId = record.PlaceId,
		ReservedServerId = record.ReservedServerId, MapId = record.MapId,
		RosterUserIds = copyArray(record.RosterUserIds), Roster = copyRoster(record.Roster),
		Groups = groups,
	}
end

function MatchBackend.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.TeleportService ~= nil, "TeleportServiceRequired")
	assert(dependencies.Players ~= nil, "PlayersRequired")
	assert(dependencies.HttpService ~= nil, "HttpServiceRequired")
	assert(typeof(dependencies.MatchRecordRepository) == "table", "MatchRecordRepositoryRequired")
	assert(typeof(dependencies.MatchRecordRepository.Read) == "function", "MatchRecordRepositoryReadRequired")
	assert(typeof(dependencies.MatchRecordRepository.Update) == "function", "MatchRecordRepositoryUpdateRequired")
	assert(typeof(dependencies.MatchRecordRepository.ReadMatch) == "function", "MatchRecordRepositoryReadMatchRequired")
	assert(typeof(dependencies.MatchRecordRepository.UpdateMatch) == "function", "MatchRecordRepositoryUpdateMatchRequired")
	assert(typeof(dependencies.Config) == "table", "ConfigRequired")

	local self = setmetatable({}, MatchBackend)
	self._teleport = dependencies.TeleportService
	self._players = dependencies.Players
	self._http = dependencies.HttpService
	self._clock = dependencies.Clock or os.time
	self._config = dependencies.Config
	self._logger = dependencies.Logger
	self._repository = dependencies.MatchRecordRepository
	self._jobId = dependencies.JobId or game.JobId
	self._placeId = dependencies.PlaceId or game.PlaceId
	self._inFlight = {}
	self._activeByUserId = {}
	self._destroyed = false

	local validConfig, configReason = self._config.Validate(self._config)
	assert(validConfig, configReason or "InvalidConfig")

	self._teleportConnection = self._teleport.TeleportInitFailed:Connect(function(player, teleportResult, errorMessage, placeId, teleportOptions)
		if placeId ~= self._config.MatchPlaceId then return end
		local active = self._activeByUserId[player.UserId]
		if active == nil then return end
		task.spawn(function()
			if active.Composite == true then
				local optionsOk, teleportData = pcall(function()
					return teleportOptions:GetTeleportData()
				end)
				local attempts = optionsOk and typeof(teleportData) == "table"
					and teleportData.PlayerTransferAttemptIds or nil
				if typeof(teleportData) ~= "table"
					or teleportData.MatchId ~= active.MatchId
					or teleportData.GroupId ~= active.GroupId
					or typeof(attempts) ~= "table"
					or attempts[tostring(player.UserId)] ~= active.PlayerTransferAttemptId then return end
				self:RecordCompositeDefinitiveFailure(
					active.MatchId, active.GroupId, player.UserId, active.PlayerTransferAttemptId
				)
			else
				self:_recordTeleportFailure(active.LobbyId, active.StartToken, player.UserId)
			end
		end)
	end)

	return self
end

function MatchBackend:_now(): number
	return self._clock()
end

function MatchBackend:_isAvailable(): boolean
	return not self._destroyed
end

function MatchBackend:_log(eventName: string, details: any?)
	if typeof(self._logger) == "function" then
		task.defer(function()
			pcall(self._logger, eventName, details)
		end)
	end
end

function MatchBackend:_read(lobbyId: string)
	return self._repository:Read(lobbyId)
end

function MatchBackend:_write(lobbyId: string, transform: (any) -> any)
	return self._repository:Update(lobbyId, transform)
end

function MatchBackend:_readMatch(matchId: string)
	return self._repository:ReadMatch(matchId)
end

function MatchBackend:_writeMatch(matchId: string, transform: (any) -> any)
	return self._repository:UpdateMatch(matchId, transform)
end


function MatchBackend:PrepareCompositeMatch(matchId: string, input: any)
	if not self:_isAvailable() then return false, nil, "BackendUnavailable" end
	if typeof(matchId) ~= "string" or matchId == "" or #matchId > 48
		or typeof(input) ~= "table" or typeof(input.AllocationId) ~= "string" or input.AllocationId == ""
		or typeof(input.ReservationId) ~= "string" or input.ReservationId == ""
		or typeof(input.MapId) ~= "string" or typeof(input.Groups) ~= "table" then
		return false, nil, "InvalidCompositeRequest"
	end
	if input.MaximumPlayers ~= self._config.MatchMaximumPlayers then return false, nil, "InvalidMaximumPlayers" end
	if not MapCatalog.IsKnown(input.MapId) then return false, nil, "InvalidMapId" end
	if not MapCatalog.IsRuntimeReady(input.MapId) then return false, nil, "MapNotRuntimeReady" end
	for _, group in ipairs(input.Groups) do
		if typeof(group) ~= "table" or group.SourcePlaceId ~= self._config.LobbyPlaceId
			or group.MapId ~= input.MapId or group.ReservationId ~= input.ReservationId
			or typeof(group.SourceJobId) ~= "string" or group.SourceJobId == "" then
			return false, nil, "InvalidSourceGroup"
		end
	end
	local created, proposed, createReason = CompositeMatchTransfer.Create({
		MatchId = matchId,
		AllocationId = input.AllocationId,
		ReservationId = input.ReservationId,
		PlaceId = self._config.MatchPlaceId,
		ReservedServerId = self._http:GenerateGUID(false),
		MapId = input.MapId,
		MaximumPlayers = self._config.MatchMaximumPlayers,
		Groups = input.Groups,
		CreatedAt = self:_now(),
	})
	if not created then return false, nil, createReason end
	local stored, writeReason = self:_writeMatch(matchId, function(previous)
		if previous == nil then return proposed end
		if previous.Version == 2 and previous.Schema == "CompositeMatchTransfer"
			and previous.MatchId == matchId and previous.AllocationId == input.AllocationId
			and previous.ReservationId == input.ReservationId then return previous end
		return previous
	end)
	if stored == nil then return false, nil, writeReason or "Pending" end
	local valid, validationReason = CompositeMatchTransfer.Validate(stored, matchId)
	if not valid or stored.AllocationId ~= input.AllocationId or stored.ReservationId ~= input.ReservationId then
		return false, nil, validationReason or "AllocationConflict"
	end
	if not sameCompositeAllocation(stored, proposed) then return false, nil, "AllocationPayloadConflict" end
	return true, compositePrepared(stored), nil
end

function MatchBackend:ClaimCompositeGroup(
	matchId: string,
	groupId: string,
	sourceJobId: string,
	launchAttemptId: string,
	transferAttemptIds: {[string]: string}
)
	if not self:_isAvailable() then return false, nil, "BackendUnavailable" end
	local transitionReason = nil
	local updated, writeReason = self:_writeMatch(matchId, function(previous)
		if previous == nil then transitionReason = "MatchNotFound" return previous end
		local success, nextRecord, reason = CompositeMatchTransfer.ClaimGroup(
			previous, groupId, sourceJobId, launchAttemptId, transferAttemptIds, self:_now()
		)
		transitionReason = reason
		return if success then nextRecord else previous
	end)
	if updated == nil then return false, nil, writeReason or "Pending" end
	if transitionReason ~= nil and transitionReason ~= "AlreadyApplied" then
		return false, nil, transitionReason
	end
	return true, compositePrepared(updated), nil
end

function MatchBackend:MarkCompositeGroupLaunched(
	matchId: string,
	groupId: string,
	launchAttemptId: string,
	transferAttemptIds: {[string]: string}
)
	if not self:_isAvailable() then return false, nil, "BackendUnavailable" end
	local transitionReason = nil
	local updated, writeReason = self:_writeMatch(matchId, function(previous)
		if previous == nil then transitionReason = "MatchNotFound" return previous end
		local success, nextRecord, reason = CompositeMatchTransfer.MarkGroupLaunched(
			previous, groupId, launchAttemptId, transferAttemptIds, self:_now()
		)
		transitionReason = reason
		return if success then nextRecord else previous
	end)
	if updated == nil then return false, nil, writeReason or "Pending" end
	if transitionReason ~= nil and transitionReason ~= "AlreadyApplied" then
		return false, nil, transitionReason
	end
	return true, compositePrepared(updated), nil
end

function MatchBackend:MarkCompositeLaunchUnknown(matchId: string, groupId: string, launchAttemptId: string)
	if not self:_isAvailable() then return false, "BackendUnavailable" end
	local transitionReason = nil
	local updated, writeReason = self:_writeMatch(matchId, function(previous)
		if previous == nil then transitionReason = "MatchNotFound" return previous end
		local success, nextRecord, reason = CompositeMatchTransfer.MarkLaunchUnknown(
			previous, groupId, launchAttemptId, self:_now()
		)
		transitionReason = reason
		return if success then nextRecord else previous
	end)
	if updated == nil then return false, writeReason or "Pending" end
	if transitionReason ~= nil and transitionReason ~= "AlreadyApplied" then return false, transitionReason end
	return true, nil
end

function MatchBackend:RecordCompositeArrival(
	matchId: string,
	groupId: string,
	player: any,
	privateServerId: string,
	transferAttemptId: string
)
	if not self:_isAvailable() then return false, "BackendUnavailable" end
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= self._players then
		return false, "InvalidPlayer"
	end
	local transitionReason = nil
	local updated, writeReason = self:_writeMatch(matchId, function(previous)
		if previous == nil then transitionReason = "MatchNotFound" return previous end
		local success, nextRecord, reason = CompositeMatchTransfer.RecordArrival(
			previous, matchId, groupId, player.UserId, privateServerId, transferAttemptId, self:_now()
		)
		transitionReason = reason
		return if success then nextRecord else previous
	end)
	if updated == nil then return false, writeReason or "Pending" end
	if transitionReason ~= nil and transitionReason ~= "AlreadyApplied" then
		return false, transitionReason
	end
	local rosterEntry = nil
	for _, entry in ipairs(updated.Roster) do
		if entry.UserId == player.UserId then rosterEntry = entry break end
	end
	if rosterEntry == nil then return false, "RosterMismatch" end
	self._activeByUserId[player.UserId] = nil
	return true, {
		Status = updated.State == "Completed" and "Completed" or "Arrived",
		JoinedAt = rosterEntry.JoinedAt,
		JoinOrder = rosterEntry.JoinOrder,
	}
end

function MatchBackend:LaunchCompositeGroup(matchId: string, sourceGroupSnapshot: any)
	if not self:_isAvailable() then return false, "BackendUnavailable" end
	if self._placeId ~= self._config.LobbyPlaceId or typeof(sourceGroupSnapshot) ~= "table"
		or sourceGroupSnapshot.SourceJobId ~= self._jobId or sourceGroupSnapshot.SourcePlaceId ~= self._placeId
		or typeof(sourceGroupSnapshot.Members) ~= "table" then
		return false, "WrongSourceServer"
	end
	local record, readReason = self:_readMatch(matchId)
	if record == nil then return false, readReason or "Pending" end
	local valid, validationReason = CompositeMatchTransfer.Validate(record, matchId)
	if not valid then return false, validationReason end
	if not MapCatalog.IsRuntimeReady(record.MapId) then return false, "MapNotRuntimeReady" end
	local group = nil
	for _, candidate in ipairs(record.Groups) do
		if candidate.GroupId == sourceGroupSnapshot.GroupId then group = candidate break end
	end
	if group == nil then return false, "GroupNotFound" end
	if group.State ~= "Pending" then return false, "Pending" end
	local fields = {
		"GroupId", "GroupKind", "GroupGeneration", "RoleEligibility", "LobbyId", "MapId",
		"ExpectedLobbyRevision", "LockedLobbyRevision", "ExpectedGroupRevision", "LockedGroupRevision",
		"ReservationId", "StartToken", "SourceJobId", "SourcePlaceId",
	}
	for _, field in ipairs(fields) do
		if group[field] ~= sourceGroupSnapshot[field] then return false, "SourceGroupLockMismatch" end
	end
	if not sameArray(group.UserIds, sourceGroupSnapshot.UserIds)
		or not sameArray(group.Members, sourceGroupSnapshot.Members, { "UserId", "JoinOrder", "JoinedAt", "Ready" }) then
		return false, "SourceRosterMismatch"
	end
	local playersToMove = {}
	for _, member in ipairs(group.Members) do
		if member.Ready ~= true then return false, "SourceRosterMismatch" end
		local player = self._players:GetPlayerByUserId(member.UserId)
		if player == nil or player.Parent ~= self._players then return false, "PlayerUnavailable" end
		table.insert(playersToMove, player)
	end
	table.sort(playersToMove, function(a, b) return a.UserId < b.UserId end)
	local launchAttemptId = self._http:GenerateGUID(false)
	local transferAttemptIds = {}
	for _, player in ipairs(playersToMove) do transferAttemptIds[tostring(player.UserId)] = self._http:GenerateGUID(false) end
	local claimed, _, claimReason = self:ClaimCompositeGroup(
		matchId, group.GroupId, self._jobId, launchAttemptId, transferAttemptIds
	)
	if not claimed then return false, claimReason or "Pending" end
	-- Current Creator Hub flow: persisted server-generated ReservedServerId + TeleportAsync.
	local options = Instance.new("TeleportOptions")
	options.ReservedServerId = record.ReservedServerId
	options:SetTeleportData({
		MatchId = matchId,
		AllocationId = record.AllocationId,
		GroupId = group.GroupId,
		PlayerTransferAttemptIds = transferAttemptIds,
	})
	for _, player in ipairs(playersToMove) do
		self._activeByUserId[player.UserId] = {
			Composite = true, MatchId = matchId, GroupId = group.GroupId,
			LaunchAttemptId = launchAttemptId,
			PlayerTransferAttemptId = transferAttemptIds[tostring(player.UserId)],
		}
	end
	local teleportOk = pcall(function() self._teleport:TeleportAsync(record.PlaceId, playersToMove, options) end)
	if not teleportOk then
		self:MarkCompositeLaunchUnknown(matchId, group.GroupId, launchAttemptId)
		return true, "Pending"
	end
	local marked = self:MarkCompositeGroupLaunched(matchId, group.GroupId, launchAttemptId, transferAttemptIds)
	if not marked then return true, "Pending" end
	return true, "Launched"
end

function MatchBackend:RecordCompositeDefinitiveFailure(
	matchId: string,
	groupId: string,
	userId: number,
	transferAttemptId: string
)
	if not self:_isAvailable() then return false, "BackendUnavailable" end
	local transitionReason = nil
	local updated, writeReason = self:_writeMatch(matchId, function(previous)
		if previous == nil then transitionReason = "MatchNotFound" return previous end
		local success, nextRecord, reason = CompositeMatchTransfer.RecordDefinitiveFailure(
			previous, groupId, userId, transferAttemptId, self:_now()
		)
		transitionReason = reason
		return if success then nextRecord else previous
	end)
	if updated == nil then return false, writeReason or "Pending" end
	if transitionReason ~= nil and transitionReason ~= "ArrivalWins" and transitionReason ~= "AlreadyApplied" then
		return false, transitionReason
	end
	local active = self._activeByUserId[userId]
	if active ~= nil and active.Composite == true
		and active.MatchId == matchId and active.GroupId == groupId
		and active.PlayerTransferAttemptId == transferAttemptId then
		self._activeByUserId[userId] = nil
	end
	return true, nil
end

function MatchBackend:ReconcileCompositeTransfer(matchId: string)
	if not self:_isAvailable() then return "Pending", nil, "BackendUnavailable" end
	if typeof(matchId) ~= "string" or matchId == "" then return "Pending", nil, "InvalidMatchId" end
	local record, reason = self:_readMatch(matchId)
	if record == nil then return "Pending", nil, reason or "RecordUnavailable" end
	local valid, validationReason = CompositeMatchTransfer.Validate(record, matchId)
	if not valid then return "Pending", nil, validationReason or "MalformedCompositeRecord" end
	-- A process can die after the durable claim but before it records the
	-- TeleportAsync outcome. Convert an expired Claimed state to LaunchUnknown;
	-- never issue a second teleport based on a timeout alone.
	local now = self:_now()
	local changed = false
	for _, group in ipairs(record.Groups) do
		if group.State == "Claimed" and typeof(group.UpdatedAt) == "number"
			and now - group.UpdatedAt >= COMPOSITE_LAUNCH_CLAIM_RECOVERY_SECONDS then
			self:MarkCompositeLaunchUnknown(matchId, group.GroupId, group.LaunchAttemptId)
			changed = true
		end
	end
	if changed then
		record, reason = self:_readMatch(matchId)
		if record == nil then return "Pending", nil, reason or "RecordUnavailable" end
		valid, validationReason = CompositeMatchTransfer.Validate(record, matchId)
		if not valid then return "Pending", nil, validationReason or "MalformedCompositeRecord" end
	end
	local groups = {}
	for _, group in ipairs(record.Groups) do
		table.insert(groups, {
			GroupId = group.GroupId,
			LobbyId = group.LobbyId,
			SourceJobId = group.SourceJobId,
			State = group.State,
		})
	end
	return record.State, {
		MatchId = record.MatchId,
		AllocationId = record.AllocationId,
		RecordRevision = record.RecordRevision,
		Groups = groups,
	}, nil
end

function MatchBackend:GetCompositeMatchRecord(matchId: string, privateServerId: string)
	if not self:_isAvailable() then return nil, "BackendUnavailable" end
	local record, reason = self:_readMatch(matchId)
	if record == nil then return nil, reason or "MatchNotFound" end
	return CompositeMatchTransfer.ToAdmissionSnapshot(record, privateServerId)
end

function MatchBackend:_validateSnapshot(snapshot: any): (boolean, string?, {number}?, {any}?)
	if typeof(snapshot) ~= "table" or typeof(snapshot.Id) ~= "string" or #snapshot.Id < 1 or #snapshot.Id > 48 then
		return false, "InvalidSnapshot", nil
	end
	if typeof(snapshot.Members) ~= "table" then return false, "InvalidRoster", nil, nil end
	local roster = {}
	local rosterEntries = {}
	local seen = {}
	local groups = {}
	local hasGroupMetadata = false
	local missingGroupMetadata = false
	local controllerCandidateCount = 0
	for _, member in ipairs(snapshot.Members) do
		if typeof(member) ~= "table" or not isInteger(member.UserId) or member.UserId <= 0
			or not isInteger(member.JoinOrder) or member.JoinOrder < 1
			or not isInteger(member.JoinedAt) or member.JoinedAt <= 0 then
			return false, "InvalidRoster", nil, nil
		end
		if seen[member.UserId] then return false, "DuplicateRosterUser", nil, nil end
		seen[member.UserId] = true
		local hasMetadata = member.GroupId ~= nil or member.GroupKind ~= nil
			or member.GroupGeneration ~= nil or member.RoleEligibility ~= nil
		if hasMetadata then
			hasGroupMetadata = true
			if typeof(member.GroupId) ~= "string" or member.GroupId == ""
				or not isInteger(member.GroupGeneration) or member.GroupGeneration < 1
				or (member.GroupKind ~= "Party" and member.GroupKind ~= "Solo")
				or (member.RoleEligibility ~= "SurvivorOnly" and member.RoleEligibility ~= "ControllerOrSurvivor") then
				return false, "InvalidPartyRoster", nil, nil
			end
			if member.GroupKind == "Solo" and member.RoleEligibility ~= "ControllerOrSurvivor" then
				return false, "InvalidPartyRoleEligibility", nil, nil
			end
			local group = groups[member.GroupId]
			if group == nil then
				group = {
					GroupKind = member.GroupKind,
					GroupGeneration = member.GroupGeneration,
					RoleEligibility = member.RoleEligibility,
					MemberCount = 0,
				}
				groups[member.GroupId] = group
			elseif group.GroupKind ~= member.GroupKind
				or group.GroupGeneration ~= member.GroupGeneration
				or group.RoleEligibility ~= member.RoleEligibility then
				return false, "InconsistentPartyRoster", nil, nil
			end
			group.MemberCount += 1
			controllerCandidateCount += 1 -- OD-070: party identity never excludes initial Threat eligibility.
		else
			missingGroupMetadata = true
		end
		seen[member.UserId] = true
		table.insert(roster, member.UserId)
		local copied = {
			UserId = member.UserId,
			JoinOrder = member.JoinOrder,
			JoinedAt = member.JoinedAt,
		}
		if hasMetadata then
			copied.GroupId = member.GroupId
			copied.GroupKind = member.GroupKind
			copied.GroupGeneration = member.GroupGeneration
			copied.RoleEligibility = member.RoleEligibility
		end
		table.insert(rosterEntries, copied)
	end
	if hasGroupMetadata and missingGroupMetadata then return false, "IncompletePartyRoster", nil, nil end
	if hasGroupMetadata then
		for _, group in pairs(groups) do
			if (group.GroupKind == "Party" and (group.MemberCount < 2 or group.MemberCount > 3))
				or (group.GroupKind == "Solo" and group.MemberCount ~= 1) then
				return false, "InvalidPartyGroupSize", nil, nil
			end
		end
		if controllerCandidateCount < 1 then return false, "NoEligibleController", nil, nil end
	end
	if #roster < self._config.MatchMinimumPlayers or #roster > self._config.MatchMaximumPlayers then
		return false, "InvalidRosterSize", nil, nil
	end
	table.sort(roster)
	table.sort(rosterEntries, function(a, b)
		if a.JoinOrder == b.JoinOrder then return a.UserId < b.UserId end
		return a.JoinOrder < b.JoinOrder
	end)
	return true, nil, roster, rosterEntries
end

function MatchBackend:_buildPrepared(record: any)
	if typeof(record) ~= "table"
		or typeof(record.MatchId) ~= "string"
		or typeof(record.PlaceId) ~= "number"
		or typeof(record.ReservedServerId) ~= "string"
		or typeof(record.MapId) ~= "string"
		or typeof(record.RosterUserIds) ~= "table"
		or typeof(record.Roster) ~= "table" then
		return nil
	end
	return preparedMatch(record)
end

function MatchBackend:PrepareMatch(player: any, snapshot: any, startToken: string)
	if not self:_isAvailable() then return false, nil, "BackendUnavailable" end
	if typeof(startToken) ~= "string" or #startToken < 16 or #startToken > 128 then
		return false, nil, "InvalidStartToken"
	end
	local valid, reason, roster, rosterEntries = self:_validateSnapshot(snapshot)
	if not valid then return false, nil, reason end
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= self._players then
		return false, nil, "InvalidPlayer"
	end
	if snapshot.HostUserId ~= player.UserId then return false, nil, "NotHost" end
	if typeof(snapshot.MapId) ~= "string" or snapshot.MapId == "" or #snapshot.MapId > 64 then
		return false, nil, "MapSelectionRequired"
	end
	if not MapCatalog.IsKnown(snapshot.MapId) then return false, nil, "InvalidMapId" end
	if not MapCatalog.IsRuntimeReady(snapshot.MapId) then return false, nil, "MapNotRuntimeReady" end
	for _, userId in ipairs(roster) do
		local connected = self._players:GetPlayerByUserId(userId)
		if connected == nil or connected.Parent ~= self._players then
			return false, nil, "PlayerUnavailable"
		end
	end

	local proposed = {
		Version = 1,
		LobbyId = snapshot.Id,
		StartToken = startToken,
		MatchId = self._http:GenerateGUID(false),
		PlaceId = self._config.MatchPlaceId,
		ReservedServerId = self._http:GenerateGUID(false),
		MapId = snapshot.MapId,
		RosterUserIds = roster,
		Roster = rosterEntries,
		Arrivals = {},
		FailedUserIds = {},
		RetryingUserIds = {},
		RetryAttempts = {},
		LaunchAttempts = 0,
		State = "Prepared",
		CreatedAt = self:_now(),
		UpdatedAt = self:_now(),
	}

	local stored, writeReason = self:_write(snapshot.Id, function(previous)
		if previous ~= nil then
			if previous.LobbyId == snapshot.Id and previous.StartToken == startToken then
				return previous
			end
			local terminal = previous.State == "Rejected"
				or previous.State == "Cancelled"
				or previous.State == "Completed"
			if not terminal then return previous end
		end
		return proposed
	end)
	if stored == nil then return false, nil, writeReason or "Pending" end
	if stored.LobbyId ~= snapshot.Id or stored.StartToken ~= startToken then
		return false, nil, "Pending"
	end
	if stored.State == "Rejected" or stored.State == "Cancelled" then
		return false, nil, "StartRejected"
	end
	local result = self:_buildPrepared(stored)
	if result == nil then return false, nil, "Pending" end
	return true, result, nil
end

function MatchBackend:ReconcileStart(lobbyId: string, startToken: string)
	if not self:_isAvailable() then return "Pending", nil, "BackendUnavailable" end
	if typeof(lobbyId) ~= "string" or typeof(startToken) ~= "string" then
		return "Rejected", nil, "InvalidStartIdentity"
	end
	local record = self:_read(lobbyId)
	if record == nil then return "Pending", nil, "RecordUnavailable" end
	if record.LobbyId ~= lobbyId or record.StartToken ~= startToken then
		return "Rejected", nil, "StartTokenMismatch"
	end
	if not MapCatalog.IsKnown(record.MapId) or not MapCatalog.IsRuntimeReady(record.MapId) then
		return "Rejected", nil, "MapNotRuntimeReady"
	end
	if record.State == "Rejected" or record.State == "Cancelled" then
		return "Rejected", nil, "StartRejected"
	end
	local match = self:_buildPrepared(record)
	if match == nil then return "Pending", nil, "MalformedPreparedMatch" end
	return "Accepted", match, nil
end

function MatchBackend:LaunchTransfer(lobbyId: string, startToken: string, prepared: any, snapshot: any)
	if not self:_isAvailable() then return false, "Pending" end
	if typeof(lobbyId) ~= "string" or typeof(startToken) ~= "string" then
		return false, "InvalidStartIdentity"
	end
	local valid, _, roster, rosterEntries = self:_validateSnapshot(snapshot)
	if not valid or snapshot.Id ~= lobbyId then return false, "InvalidSnapshot" end
	if not MapCatalog.IsKnown(snapshot.MapId) or not MapCatalog.IsRuntimeReady(snapshot.MapId) then
		return false, "MapNotRuntimeReady"
	end
	if typeof(prepared) ~= "table"
		or typeof(prepared.MatchId) ~= "string"
		or typeof(prepared.ReservedServerId) ~= "string"
		or prepared.PlaceId ~= self._config.MatchPlaceId
		or typeof(prepared.MapId) ~= "string"
		or prepared.MapId ~= snapshot.MapId
		or typeof(prepared.RosterUserIds) ~= "table"
		or typeof(prepared.Roster) ~= "table" then
		return false, "InvalidPreparedMatch"
	end
	if #prepared.RosterUserIds ~= #roster or #prepared.Roster ~= #rosterEntries then
		return false, "InvalidPreparedMatch"
	end
	for index, userId in ipairs(roster) do
		if prepared.RosterUserIds[index] ~= userId then return false, "InvalidPreparedMatch" end
	end
	for index, entry in ipairs(rosterEntries) do
		local preparedEntry = prepared.Roster[index]
		if preparedEntry.UserId ~= entry.UserId
			or preparedEntry.JoinOrder ~= entry.JoinOrder
			or preparedEntry.JoinedAt ~= entry.JoinedAt then
			return false, "InvalidPreparedMatch"
		end
	end
	local operationKey = lobbyId .. ":" .. startToken
	if self._inFlight[operationKey] then return false, "Pending" end
	self._inFlight[operationKey] = true

	local ok, result, resultReason = pcall(function()
		local claimed = false
		local launchLimitReached = false
		local record, updateReason = self:_write(lobbyId, function(previous)
			claimed = false
			launchLimitReached = false
			if previous == nil or previous.StartToken ~= startToken or previous.MatchId ~= prepared.MatchId then
				return previous
			end
			if previous.State == "Prepared" or previous.State == "NotLaunched" then
				local launchAttempts = previous.LaunchAttempts or 0
				if launchAttempts >= self._config.TransferRecovery.MaxFullLaunchAttempts then
					launchLimitReached = true
					return previous
				end
				claimed = true
				local nextRecord = table.clone(previous)
				nextRecord.State = "LaunchRequested"
				nextRecord.LaunchAttempts = launchAttempts + 1
				nextRecord.FailedUserIds = {}
				nextRecord.RetryingUserIds = {}
				nextRecord.UpdatedAt = self:_now()
				return nextRecord
			end
			return previous
		end)
		if record == nil then return false, updateReason or "Pending" end
		if record.StartToken ~= startToken or record.MatchId ~= prepared.MatchId then
			return false, "Pending"
		end
		if record.State == "Completed" then return true, "Completed" end
		if launchLimitReached then return false, "RetryLimitReached" end
		-- LaunchRequested may mean another server already claimed the launch,
		-- or the previous process crashed between claiming and calling TeleportAsync.
		-- Neither case is proof that a new launch is safe.
		if not claimed then return false, "Pending" end
		if record.State ~= "LaunchRequested" then return false, "Pending" end

		local playersToMove = {}
		local missingPlayer = false
		for _, userId in ipairs(roster) do
			if record.Arrivals == nil or record.Arrivals[tostring(userId)] ~= true then
				local member = self._players:GetPlayerByUserId(userId)
				if member == nil or member.Parent ~= self._players then
					missingPlayer = true
					break
				end
				table.insert(playersToMove, member)
			end
		end
		if missingPlayer then
			-- No TeleportAsync call has happened yet, so resetting to NotLaunched
			-- is safe and lets the coordinator retry once the roster is present.
			self:_write(lobbyId, function(previous)
				if previous and previous.StartToken == startToken and previous.State == "LaunchRequested" then
					local nextRecord = table.clone(previous)
					nextRecord.State = "NotLaunched"
					nextRecord.LaunchAttempts = math.max(0, (previous.LaunchAttempts or 1) - 1)
					nextRecord.UpdatedAt = self:_now()
					return nextRecord
				end
				return previous
			end)
			return false, "Pending"
		end
		if #playersToMove == 0 then return true, "Completed" end
		for _, member in ipairs(playersToMove) do
			self._activeByUserId[member.UserId] = { LobbyId = lobbyId, StartToken = startToken }
		end

		local options = Instance.new("TeleportOptions")
		options.ReservedServerId = record.ReservedServerId
		options:SetTeleportData({
			MatchId = record.MatchId,
			LobbyId = record.LobbyId,
		})
		local teleportOk = pcall(function()
			self._teleport:TeleportAsync(record.PlaceId, playersToMove, options)
		end)
		if not teleportOk then
			self:_write(lobbyId, function(previous)
				if previous and previous.StartToken == startToken then
					local nextRecord = table.clone(previous)
					nextRecord.State = "Pending"
					nextRecord.UpdatedAt = self:_now()
					return nextRecord
				end
				return previous
			end)
			return false, "Pending"
		end

		local updated = self:_write(lobbyId, function(previous)
			if previous and previous.StartToken == startToken and previous.State == "LaunchRequested" then
				local nextRecord = table.clone(previous)
				nextRecord.State = "Launched"
				nextRecord.UpdatedAt = self:_now()
				return nextRecord
			end
			return previous
		end)
		if updated == nil then return false, "Pending" end
		return true, "Launched"
	end)

	self._inFlight[operationKey] = nil
	if not ok then
		self:_log("LaunchTransferException", { LobbyId = lobbyId })
		return false, "Pending"
	end
	return result, resultReason
end

function MatchBackend:_recordTeleportFailure(lobbyId: string, startToken: string, userId: number)
	if not self:_isAvailable() then return end
	local updated = self:_write(lobbyId, function(previous)
		if previous == nil or previous.StartToken ~= startToken then return previous end
		local nextRecord = table.clone(previous)
		nextRecord.FailedUserIds = copyMap(previous.FailedUserIds)
		nextRecord.FailedUserIds[tostring(userId)] = true
		nextRecord.RetryingUserIds = copyMap(previous.RetryingUserIds)
		nextRecord.RetryingUserIds[tostring(userId)] = nil
		local allFailed = true
		for _, rosterUserId in ipairs(previous.RosterUserIds) do
			if nextRecord.FailedUserIds[tostring(rosterUserId)] ~= true
				or (previous.Arrivals and previous.Arrivals[tostring(rosterUserId)] == true) then
				allFailed = false
				break
			end
		end
		if allFailed then
			nextRecord.State = "NotLaunched"
		elseif previous.State == "LaunchRequested" or previous.State == "Pending" then
			nextRecord.State = "Launched"
		end
		nextRecord.UpdatedAt = self:_now()
		return nextRecord
	end)
	self._activeByUserId[userId] = nil
	if updated == nil then self:_log("TeleportFailureRecordPending", { LobbyId = lobbyId }) end
end

function MatchBackend:RecordArrival(lobbyId: string, matchId: string, player: any, privateServerId: string)
	if not self:_isAvailable() then return false, "BackendUnavailable" end
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= self._players then
		return false, "InvalidPlayer"
	end
	if typeof(privateServerId) ~= "string" or privateServerId == "" then
		return false, "InvalidReservedServer"
	end
	local updated, reason = self:_write(lobbyId, function(previous)
		if previous == nil or previous.MatchId ~= matchId or previous.ReservedServerId ~= privateServerId then
			return previous
		end
		local allowed = previous.State == "LaunchRequested"
			or previous.State == "Launched"
			or previous.State == "Pending"
		if not allowed then return previous end
		local isRosterMember = false
		for _, userId in ipairs(previous.RosterUserIds) do
			if userId == player.UserId then isRosterMember = true break end
		end
		if not isRosterMember then return previous end
		local nextRecord = table.clone(previous)
		nextRecord.Arrivals = copyMap(previous.Arrivals)
		nextRecord.Arrivals[tostring(player.UserId)] = true
		nextRecord.FailedUserIds = copyMap(previous.FailedUserIds)
		nextRecord.FailedUserIds[tostring(player.UserId)] = nil
		nextRecord.RetryingUserIds = copyMap(previous.RetryingUserIds)
		nextRecord.RetryingUserIds[tostring(player.UserId)] = nil
		local allArrived = true
		for _, userId in ipairs(previous.RosterUserIds) do
			if nextRecord.Arrivals[tostring(userId)] ~= true then allArrived = false break end
		end
		if allArrived then
			nextRecord.State = "Completed"
		elseif previous.State == "LaunchRequested" or previous.State == "Pending" then
			-- Any verified arrival proves that the reserved-server launch occurred.
			nextRecord.State = "Launched"
		end
		nextRecord.UpdatedAt = self:_now()
		return nextRecord
	end)
	if updated == nil then return false, reason or "Pending" end
	if updated.MatchId ~= matchId or updated.ReservedServerId ~= privateServerId then
		return false, "ArrivalRejected"
	end
	local arrived = updated.Arrivals and updated.Arrivals[tostring(player.UserId)] == true
	if not arrived then return false, "ArrivalRejected" end
	self._activeByUserId[player.UserId] = nil
	local rosterEntry = nil
	for _, entry in ipairs(updated.Roster or {}) do
		if entry.UserId == player.UserId then rosterEntry = entry break end
	end
	if rosterEntry == nil then return false, "ArrivalRejected" end
	return true, {
		Status = if updated.State == "Completed" then "Completed" else "Arrived",
		JoinedAt = rosterEntry.JoinedAt,
		JoinOrder = rosterEntry.JoinOrder,
	}
end

function MatchBackend:GetMatchRecord(lobbyId: string, matchId: string, privateServerId: string)
	if not self:_isAvailable() then return nil, "BackendUnavailable" end
	if typeof(lobbyId) ~= "string" or typeof(matchId) ~= "string"
		or typeof(privateServerId) ~= "string" then
		return nil, "InvalidMatchIdentity"
	end
	local record, reason = self:_read(lobbyId)
	if record == nil then return nil, reason or "MatchNotFound" end
	if record.MatchId ~= matchId or record.ReservedServerId ~= privateServerId then
		return nil, "MatchIdentityMismatch"
	end
	return {
		MatchId = record.MatchId,
		LobbyId = record.LobbyId,
		MapId = record.MapId,
		PlaceId = record.PlaceId,
		RosterUserIds = copyArray(record.RosterUserIds),
		Roster = copyRoster(record.Roster),
		Arrivals = copyMap(record.Arrivals),
		FailedUserIds = copyMap(record.FailedUserIds),
		State = record.State,
	}, nil
end

function MatchBackend:RetryFailedPlayers(lobbyId: string, startToken: string, prepared: any)
	if not self:_isAvailable() then return false, "BackendUnavailable" end
	if typeof(prepared) ~= "table" or prepared.MatchId == nil
		or prepared.ReservedServerId == nil or prepared.PlaceId == nil then
		return false, "InvalidPreparedMatch"
	end
	local key = operationKey(lobbyId, startToken) .. ":retry"
	if self._inFlight[key] then return false, "Pending" end
	self._inFlight[key] = true

	local ok, success, outcome = pcall(function()
		local record, readReason = self:_read(lobbyId)
		if record == nil then return false, readReason or "Pending" end
		if record.StartToken ~= startToken or record.MatchId ~= prepared.MatchId
			or record.ReservedServerId ~= prepared.ReservedServerId
			or record.PlaceId ~= prepared.PlaceId then
			return false, "InvalidPreparedMatch"
		end
		if record.State == "Completed" then return true, "Completed" end
		if record.State ~= "Launched" and record.State ~= "Pending" then
			return false, record.State
		end

		local candidatePlayers = {}
		for userIdString, failed in pairs(record.FailedUserIds or {}) do
			local userId = tonumber(userIdString)
			if userId ~= nil and failed == true
				and not (record.Arrivals and record.Arrivals[userIdString] == true) then
				local player = self._players:GetPlayerByUserId(userId)
				if player ~= nil and player.Parent == self._players then
					candidatePlayers[userIdString] = player
				end
			end
		end
		if next(candidatePlayers) == nil then return false, "Pending" end

		local now = self:_now()
		local claimed = {}
		local retryLimitReached = false
		local updated, updateReason = self:_write(lobbyId, function(previous)
			claimed = {}
			retryLimitReached = false
			if previous == nil or previous.StartToken ~= startToken
				or previous.MatchId ~= prepared.MatchId
				or (previous.State ~= "Launched" and previous.State ~= "Pending") then
				return previous
			end
			local arrivals = copyMap(previous.Arrivals)
			local failures = copyMap(previous.FailedUserIds)
			local retrying = copyMap(previous.RetryingUserIds)
			local attempts = copyMap(previous.RetryAttempts)
			for userIdString in pairs(candidatePlayers) do
				if failures[userIdString] == true and arrivals[userIdString] ~= true then
					local lease = retrying[userIdString]
					local leaseUntil = if typeof(lease) == "table" then lease.LeaseUntil or 0 else 0
					local attemptCount = attempts[userIdString] or 0
					if attemptCount >= self._config.TransferRecovery.MaxPlayerTransferRetries then
						retryLimitReached = true
					elseif leaseUntil <= now then
						attemptCount += 1
						attempts[userIdString] = attemptCount
						retrying[userIdString] = {
							LeaseUntil = now + self._config.TransferRecovery.RetryLeaseSeconds,
							Attempt = attemptCount,
						}
						claimed[userIdString] = true
					end
				end
			end
			local nextRecord = table.clone(previous)
			nextRecord.RetryingUserIds = retrying
			nextRecord.RetryAttempts = attempts
			nextRecord.UpdatedAt = now
			return nextRecord
		end)
		if updated == nil then return false, updateReason or "Pending" end

		local playersToTeleport = {}
		for userIdString in pairs(claimed) do
			local player = candidatePlayers[userIdString]
			if player ~= nil and player.Parent == self._players then
				table.insert(playersToTeleport, player)
			end
		end
		if #playersToTeleport == 0 then
			return false, if retryLimitReached then "RetryLimitReached" else "Pending"
		end

		local options = Instance.new("TeleportOptions")
		options.ReservedServerId = prepared.ReservedServerId
		options:SetTeleportData({
			MatchId = prepared.MatchId,
			LobbyId = lobbyId,
		})
		for _, player in ipairs(playersToTeleport) do
			self._activeByUserId[player.UserId] = {
				LobbyId = lobbyId,
				StartToken = startToken,
				MatchId = prepared.MatchId,
			}
		end

		local teleportOk = pcall(function()
			self._teleport:TeleportAsync(prepared.PlaceId, playersToTeleport, options)
		end)
		if not teleportOk then
			self:_write(lobbyId, function(previous)
				if previous == nil or previous.StartToken ~= startToken then return previous end
				local nextRecord = table.clone(previous)
				nextRecord.State = "Pending"
				nextRecord.UpdatedAt = self:_now()
				return nextRecord
			end)
			return false, "Pending"
		end
		local launchedRecord = self:_write(lobbyId, function(previous)
			if previous == nil or previous.StartToken ~= startToken then return previous end
			if previous.State == "Pending" then
				local nextRecord = table.clone(previous)
				nextRecord.State = "Launched"
				nextRecord.UpdatedAt = self:_now()
				return nextRecord
			end
			return previous
		end)
		if launchedRecord == nil then return false, "Pending" end
		return true, "Launched"
	end)

	self._inFlight[key] = nil
	if not ok then return false, "Pending" end
	return success, outcome
end

function MatchBackend:ReconcileTransfer(lobbyId: string, startToken: string)
	if not self:_isAvailable() then return "Pending", "BackendUnavailable" end
	local record = self:_read(lobbyId)
	if record == nil then return "Pending", "RecordUnavailable" end
	if record.LobbyId ~= lobbyId or record.StartToken ~= startToken then
		return "Pending", "StartTokenMismatch"
	end
	if record.State == "Completed" then return "Completed", nil end
	if record.State == "NotLaunched" or record.State == "Prepared" then
		if (record.LaunchAttempts or 0) >= self._config.TransferRecovery.MaxFullLaunchAttempts then
			return "RetryLimitReached", "LaunchAttemptLimitReached"
		end
		return "NotLaunched", nil
	end
	if record.State == "Launched" then return "Launched", nil end
	return "Pending", nil
end

function MatchBackend:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	if self._teleportConnection then
		self._teleportConnection:Disconnect()
		self._teleportConnection = nil
	end
	-- Durable transfer records are intentionally preserved for recovery.
	return true
end

return MatchBackend
