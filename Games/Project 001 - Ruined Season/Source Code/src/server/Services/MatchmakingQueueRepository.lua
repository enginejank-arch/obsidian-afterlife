--!strict
-- RUINED_SEASON | MatchmakingQueueRepository
-- OD-060/065/066/067/070 durable global queue ledger.
-- DataStore UpdateAsync is the sole authority. MessagingService is only a wake-up
-- transport; every operation is recoverable by reading this ledger after restart.

local MapCatalog = require(script.Parent:WaitForChild("MapCatalog"))

local Repository = {}
Repository.__index = Repository

local STORE_NAME = "RUINED_SEASON_MatchmakingGlobal_v2"
local STATE_KEY = "Q_GLOBAL"
local MAX_GROUPS = 128
local MAX_FORMING_MATCHES = 32
local MAX_RESERVATIONS = 32
local MAX_OUTBOX = 64
local MAX_UNLOCK_OUTBOX = 64
local MAX_GROUP_MEMBERS = 24
local TERMINAL_RETENTION_SECONDS = 86400
local MAX_ID = 96

local function isInteger(value: any): boolean
	return typeof(value) == "number" and value == value and value ~= math.huge
		and value ~= -math.huge and value % 1 == 0
end

local function validId(value: any, maximum: number?): boolean
	return typeof(value) == "string" and #value > 0 and #value <= (maximum or MAX_ID)
		and string.match(value, "^[%w_%-]+$") ~= nil
end

local function copyMembers(source: any)
	if typeof(source) ~= "table" then return nil end
	local result = {}
	local seenUsers, seenOrders = {}, {}
	for _, member in ipairs(source) do
		if typeof(member) ~= "table" or not isInteger(member.UserId) or member.UserId <= 0
			or not isInteger(member.JoinOrder) or member.JoinOrder < 1
			or not isInteger(member.JoinedAt) or member.JoinedAt <= 0
			or seenUsers[member.UserId] or seenOrders[member.JoinOrder] then
			return nil
		end
		seenUsers[member.UserId] = true
		seenOrders[member.JoinOrder] = true
		local copied = {
			UserId = member.UserId,
			JoinOrder = member.JoinOrder,
			JoinedAt = member.JoinedAt,
		}
		if member.Ready ~= nil then copied.Ready = member.Ready end
		table.insert(result, copied)
	end
	if #result < 1 or #result > MAX_GROUP_MEMBERS then return nil end
	table.sort(result, function(a, b)
		if a.JoinOrder == b.JoinOrder then return a.UserId < b.UserId end
		return a.JoinOrder < b.JoinOrder
	end)

	return result
end

local function copyGroup(group: any)
	if typeof(group) ~= "table"
		or not validId(group.GroupId)
		or not validId(group.LobbyId)
		or not isInteger(group.LobbyRevision) or group.LobbyRevision < 1
		or not isInteger(group.GroupRevision) or group.GroupRevision < 1
		or not isInteger(group.GroupGeneration) or group.GroupGeneration < 1
		or (group.GroupKind ~= "Party" and group.GroupKind ~= "Solo")
		or (group.RoleEligibility ~= "SurvivorOnly" and group.RoleEligibility ~= "ControllerOrSurvivor")
		or not validId(group.MapId, 64) or not MapCatalog.IsKnown(group.MapId)
		or not isInteger(group.SourcePlaceId) or group.SourcePlaceId <= 0
		or not validId(group.SourceJobId)
		or not isInteger(group.QueuedAt) or group.QueuedAt <= 0 then
		return nil
	end
	local members = copyMembers(group.Members)
	if members == nil then return nil end
	if (group.GroupKind == "Party" and (#members < 2 or #members > 3))
		or (group.GroupKind == "Solo" and (#members ~= 1 or group.RoleEligibility ~= "ControllerOrSurvivor")) then
		return nil
	end
	return {
		GroupId = group.GroupId,
		GroupKind = group.GroupKind,
		GroupGeneration = group.GroupGeneration,
		GroupRevision = group.GroupRevision,
		RoleEligibility = if group.GroupKind == "Party" then "ControllerOrSurvivor" else group.RoleEligibility,
		LobbyId = group.LobbyId,
		LobbyRevision = group.LobbyRevision,
		MapId = group.MapId,
		SourcePlaceId = group.SourcePlaceId,
		SourceJobId = group.SourceJobId,
		QueuedAt = group.QueuedAt,
		Members = members,
		State = "Queued",
	}
end

local function emptyState(now: number)
	return {
		SchemaVersion = 2,
		Revision = 0,
		CreatedAt = now,
		UpdatedAt = now,
		Groups = {},
		FormingMatches = {},
		Reservations = {},
		DispatchOutbox = {},
		UnlockOutbox = {},
		WorkerLease = { OwnerId = "", Fence = 0, LeaseUntil = 0 },
	}
end

local function cloneMembers(source: any)
	local result = {}
	for _, member in ipairs(source or {}) do table.insert(result, table.clone(member)) end
	return result
end

local function cloneGroup(group: any)
	local result = table.clone(group)
	result.Members = cloneMembers(group.Members)
	return result
end

local function cloneReservation(reservation: any)
	local result = table.clone(reservation)
	result.SelectedGroups = {}
	for _, group in ipairs(reservation.SelectedGroups or {}) do
		table.insert(result.SelectedGroups, cloneGroup(group))
	end
	result.Roster = {}
	for _, member in ipairs(reservation.Roster or {}) do table.insert(result.Roster, table.clone(member)) end
	result.LockAcks = {}
	for groupId, ack in pairs(reservation.LockAcks or {}) do
		result.LockAcks[groupId] = table.clone(ack)
		result.LockAcks[groupId].Members = cloneMembers(ack.Members)
	end
	return result
end

local function cloneFormingMatch(formingMatch: any)
	local result = table.clone(formingMatch)
	result.Groups = {}
	for _, group in ipairs(formingMatch.Groups or {}) do table.insert(result.Groups, cloneGroup(group)) end
	result.UserIds = table.clone(formingMatch.UserIds or {})
	result.CreateGroupIds = table.clone(formingMatch.CreateGroupIds or {})
	result.AppendOperations = {}
	for operationId, operation in pairs(formingMatch.AppendOperations or {}) do
		result.AppendOperations[operationId] = table.clone(operation)
		result.AppendOperations[operationId].GroupIds = table.clone(operation.GroupIds or {})
	end
	result.RemoveOperations = {}
	for operationId, operation in pairs(formingMatch.RemoveOperations or {}) do
		result.RemoveOperations[operationId] = table.clone(operation)
	end
	return result
end

local function cloneState(source: any)
	local state = table.clone(source)
	state.Groups = {}
	for _, group in ipairs(source.Groups or {}) do table.insert(state.Groups, cloneGroup(group)) end
	state.FormingMatches = {}
	for matchId, formingMatch in pairs(source.FormingMatches or {}) do
		state.FormingMatches[matchId] = cloneFormingMatch(formingMatch)
	end
	state.Reservations = {}
	for id, reservation in pairs(source.Reservations or {}) do
		state.Reservations[id] = cloneReservation(reservation)
	end
	state.DispatchOutbox = {}
	for _, item in ipairs(source.DispatchOutbox or {}) do table.insert(state.DispatchOutbox, table.clone(item)) end
	state.UnlockOutbox = {}
	for _, item in ipairs(source.UnlockOutbox or {}) do table.insert(state.UnlockOutbox, table.clone(item)) end
	state.WorkerLease = table.clone(source.WorkerLease or { OwnerId = "", Fence = 0, LeaseUntil = 0 })
	return state
end

local function reservationActive(reservation: any): boolean
	return reservation.State == "Reserving" or reservation.State == "Aborting" or reservation.State == "Committed" or reservation.State == "Dispatched"
end

local function compactTerminalRecords(state: any, now: number)
	local removable = {}
	for reservationId, reservation in pairs(state.Reservations) do
		local terminalAt = reservation.DispatchedAt or reservation.AbortedAt
		local terminal = reservation.State == "Dispatched" or reservation.State == "Aborted"
		if terminal and isInteger(terminalAt) and terminalAt <= now - TERMINAL_RETENTION_SECONDS then
			local safe = true
			for _, item in ipairs(state.DispatchOutbox) do
				if item.ReservationId == reservationId and item.State ~= "Completed" and item.State ~= "Cancelled" then
					safe = false
					break
				end
			end
			for _, item in ipairs(state.UnlockOutbox) do
				if item.ReservationId == reservationId and item.State ~= "Completed" then
					safe = false
					break
				end
			end
			if safe then table.insert(removable, reservationId) end
		end
	end
	if #removable == 0 then return 0 end
	local removeSet = {}
	for _, reservationId in ipairs(removable) do
		removeSet[reservationId] = true
		state.Reservations[reservationId] = nil
	end
	local dispatches = {}
	for _, item in ipairs(state.DispatchOutbox) do
		if not removeSet[item.ReservationId] then table.insert(dispatches, item) end
	end
	state.DispatchOutbox = dispatches
	local unlocks = {}
	for _, item in ipairs(state.UnlockOutbox) do
		if not removeSet[item.ReservationId] then table.insert(unlocks, item) end
	end
	state.UnlockOutbox = unlocks
	for matchId, formingMatch in pairs(state.FormingMatches) do
		local terminalAt = formingMatch.DispatchedAt or formingMatch.AbortedAt or formingMatch.CancelledAt
		local terminal = formingMatch.State == "Dispatched" or formingMatch.State == "Aborted" or formingMatch.State == "Cancelled"
		local reservationRemoved = formingMatch.ReservationId == nil or removeSet[formingMatch.ReservationId]
		if terminal and reservationRemoved and isInteger(terminalAt)
			and terminalAt <= now - TERMINAL_RETENTION_SECONDS then
			state.FormingMatches[matchId] = nil
		end
	end
	return #removable
end

local function normalizeGroupIds(source: any)
	if typeof(source) ~= "table" or #source < 1 or #source > 12 then return nil end
	local result, seen = {}, {}
	for _, groupId in ipairs(source) do
		if not validId(groupId) or seen[groupId] then return nil end
		seen[groupId] = true
		table.insert(result, groupId)
	end
	table.sort(result)
	return result
end

local function sameStringArray(a: any, b: any): boolean
	if typeof(a) ~= "table" or typeof(b) ~= "table" or #a ~= #b then return false end
	for index, value in ipairs(a) do if value ~= b[index] then return false end end
	return true
end

local function countEntries(source: any): number
	local count = 0
	for _ in pairs(source or {}) do count += 1 end
	return count
end

local function collectFormingMembers(groups: any)
	local users, userIds = {}, {}
	local total, cohortStartedAt = 0, nil
	for _, group in ipairs(groups) do
		for _, member in ipairs(group.Members) do
			if users[member.UserId] then return nil, nil, nil end
			users[member.UserId] = true
			table.insert(userIds, member.UserId)
			total += 1
		end
		if cohortStartedAt == nil or group.QueuedAt < cohortStartedAt then cohortStartedAt = group.QueuedAt end
	end
	table.sort(userIds)
	return userIds, total, cohortStartedAt
end

local function sameMembers(a: any, b: any): boolean
	if typeof(a) ~= "table" or typeof(b) ~= "table" or #a ~= #b then return false end
	for index, member in ipairs(a) do
		local other = b[index]
		if other.UserId ~= member.UserId or other.JoinOrder ~= member.JoinOrder
			or other.JoinedAt ~= member.JoinedAt then return false end
	end
	return true
end

function Repository.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.DataStoreService ~= nil, "DataStoreServiceRequired")
	assert(typeof(dependencies.Config) == "table", "ConfigRequired")
	local self = setmetatable({}, Repository)
	self._store = dependencies.DataStoreService:GetDataStore(STORE_NAME)
	self._clock = dependencies.Clock or os.time
	self._config = dependencies.Config
	self._isMapRuntimeReady = dependencies.IsMapRuntimeReady or MapCatalog.IsRuntimeReady
	self._destroyed = false
	assert(typeof(self._clock) == "function", "InvalidClock")
	assert(typeof(self._isMapRuntimeReady) == "function", "InvalidMapReadinessValidator")
	return self
end

function Repository:_update(transform: (any, number) -> any)
	if self._destroyed then return nil, "RepositoryUnavailable" end
	local now = self._clock()
	local ok, result = pcall(function()
		return self._store:UpdateAsync(STATE_KEY, function(previous)
			local state = if typeof(previous) == "table" then previous else emptyState(now)
			if state.SchemaVersion ~= 2 then return nil end
			return transform(state, now)
		end)
	end)
	if not ok then return nil, "PersistencePending" end
	if typeof(result) ~= "table" or result.SchemaVersion ~= 2 then return nil, "MalformedQueueState" end
	return result, nil
end

function Repository:Read()
	if self._destroyed then return nil, "RepositoryUnavailable" end
	local ok, result = pcall(function() return self._store:GetAsync(STATE_KEY) end)
	if not ok then return nil, "PersistencePending" end
	if result == nil then return emptyState(self._clock()), nil end
	if typeof(result) ~= "table" or result.SchemaVersion ~= 2
		or typeof(result.Groups) ~= "table" or typeof(result.Reservations) ~= "table"
		or typeof(result.DispatchOutbox) ~= "table" or typeof(result.UnlockOutbox) ~= "table"
		or (result.FormingMatches ~= nil and typeof(result.FormingMatches) ~= "table")
		or typeof(result.WorkerLease) ~= "table" then
		return nil, "MalformedQueueState"
	end
	return cloneState(result), nil
end

function Repository:EnqueueGroup(groupInput: any)
	local proposed = copyGroup(groupInput)
	if proposed == nil then return false, nil, "InvalidQueueGroup" end
	local accepted = false
	local result, reason = self:_update(function(previous, now)
		accepted = false
		local state = cloneState(previous)
		for _, existing in ipairs(state.Groups) do
			if existing.GroupId == proposed.GroupId then
				accepted = existing.LobbyId == proposed.LobbyId
					and existing.GroupKind == proposed.GroupKind
					and existing.GroupGeneration == proposed.GroupGeneration
					and existing.GroupRevision == proposed.GroupRevision
					and (existing.RoleEligibility == proposed.RoleEligibility
						or (existing.GroupKind == "Party" and existing.RoleEligibility == "SurvivorOnly" and proposed.RoleEligibility == "ControllerOrSurvivor"))
					and existing.LobbyRevision == proposed.LobbyRevision
					and existing.MapId == proposed.MapId
					and existing.SourcePlaceId == proposed.SourcePlaceId
					and existing.SourceJobId == proposed.SourceJobId
					and existing.QueuedAt == proposed.QueuedAt
					and sameMembers(existing.Members, proposed.Members)
				return state
			end
		end
		for _, reservation in pairs(state.Reservations) do
			if reservationActive(reservation) then
				for _, group in ipairs(reservation.SelectedGroups) do
					if group.GroupId == proposed.GroupId then return state end
				end
			end
		end
		local users = {}
		for _, existing in ipairs(state.Groups) do
			for _, member in ipairs(existing.Members) do users[member.UserId] = true end
		end
		for _, reservation in pairs(state.Reservations) do
			if reservationActive(reservation) then
				for _, group in ipairs(reservation.SelectedGroups or {}) do
					for _, member in ipairs(group.Members or {}) do users[member.UserId] = true end
				end
				for _, member in ipairs(reservation.Roster or {}) do users[member.UserId] = true end
			end
		end
		for _, formingMatch in pairs(state.FormingMatches) do
			if formingMatch.State == "Forming" or formingMatch.State == "Reserving"
				or formingMatch.State == "Aborting" or formingMatch.State == "Dispatching" then
				for _, existingGroup in ipairs(formingMatch.Groups) do
					if existingGroup.GroupId == proposed.GroupId then return state end
					for _, member in ipairs(existingGroup.Members) do users[member.UserId] = true end
				end
			end
		end
		for _, member in ipairs(proposed.Members) do
			if users[member.UserId] then return state end
		end
		if #state.Groups >= MAX_GROUPS then return state end
		table.insert(state.Groups, proposed)
		table.sort(state.Groups, function(a, b)
			if a.QueuedAt == b.QueuedAt then return a.GroupId < b.GroupId end
			return a.QueuedAt < b.QueuedAt
		end)
		state.Revision += 1
		state.UpdatedAt = now
		accepted = true
		return state
	end)
	if result == nil then return false, nil, reason end
	if not accepted then return false, nil, "GroupAlreadyQueuedOrReservedOrCapacityReached" end
	return true, proposed, nil
end

function Repository:RemoveQueuedGroup(groupId: string, expectedLobbyRevision: number)
	if not validId(groupId) or not isInteger(expectedLobbyRevision) then return false, "InvalidQueueGroup" end
	local removed = false
	local result, reason = self:_update(function(previous, now)
		removed = false
		local state = cloneState(previous)
		for index, group in ipairs(state.Groups) do
			if group.GroupId == groupId and group.LobbyRevision == expectedLobbyRevision then
				table.remove(state.Groups, index)
				removed = true
				state.Revision += 1
				state.UpdatedAt = now
				break
			end
		end
		return state
	end)
	if result == nil then return false, reason end
	return removed, if removed then nil else "QueueGroupNotFoundOrRevisionChanged"
end

function Repository:GetQueuedGroups()
	local state, reason = self:Read()
	if state == nil then return nil, reason end
	local groups = {}
	for _, group in ipairs(state.Groups) do table.insert(groups, cloneGroup(group)) end
	return groups, nil
end

function Repository:GetFormingMatches(mapId: string?)
	if mapId ~= nil and (not validId(mapId, 64) or not MapCatalog.IsKnown(mapId)) then
		return nil, "InvalidMapId"
	end
	local state, reason = self:Read()
	if state == nil then return nil, reason end
	local matches = {}
	for _, formingMatch in pairs(state.FormingMatches) do
		if formingMatch.State == "Forming" and (mapId == nil or formingMatch.MapId == mapId) then
			table.insert(matches, cloneFormingMatch(formingMatch))
		end
	end
	table.sort(matches, function(a, b)
		if a.CohortStartedAt == b.CohortStartedAt then return a.MatchId < b.MatchId end
		return a.CohortStartedAt < b.CohortStartedAt
	end)
	return matches, nil
end

function Repository:CreateFormingMatch(workerId: string, fence: number, input: any)
	if typeof(input) == "table" and validId(input.MapId, 64) and not self._isMapRuntimeReady(input.MapId) then
		return false, nil, "MapNotRuntimeReady"
	end
	if not validId(workerId) or not isInteger(fence) or typeof(input) ~= "table"
		or not validId(input.MatchId) or not validId(input.MapId, 64)
		or not validId(input.OperationId) then
		return false, nil, "InvalidFormingMatch"
	end
	local groupIds = normalizeGroupIds(input.GroupIds)
	if groupIds == nil then return false, nil, "InvalidFormingMatchGroups" end
	local created, saved = false, nil
	local result, reason = self:_update(function(previous, now)
		created, saved = false, nil
		local state = cloneState(previous)
		local lease = state.WorkerLease
		if lease.OwnerId ~= workerId or lease.Fence ~= fence or lease.LeaseUntil <= now then return state end
		compactTerminalRecords(state, now)
		local existing = state.FormingMatches[input.MatchId]
		if existing ~= nil then
			created = existing.CreateOperationId == input.OperationId
				and existing.MapId == input.MapId and sameStringArray(existing.CreateGroupIds, groupIds)
			saved = existing
			return state
		end
		local formingCount = 0
		for _ in pairs(state.FormingMatches) do formingCount += 1 end
		if formingCount >= MAX_FORMING_MATCHES then return state end
		local requested, selected = {}, {}
		for _, groupId in ipairs(groupIds) do requested[groupId] = true end
		for _, group in ipairs(state.Groups) do
			if requested[group.GroupId] then
				if group.MapId ~= input.MapId then return state end
				table.insert(selected, cloneGroup(group))
			end
		end
		if #selected ~= #groupIds then return state end
		local userIds, rosterSize, cohortStartedAt = collectFormingMembers(selected)
		if userIds == nil or rosterSize == nil or rosterSize > self._config.MatchMaximumPlayers then return state end
		local existingGroupIds, existingUsers = {}, {}
		for _, formingMatch in pairs(state.FormingMatches) do
			if formingMatch.State == "Forming" or formingMatch.State == "Reserving"
				or formingMatch.State == "Aborting" or formingMatch.State == "Dispatching" then
				for _, group in ipairs(formingMatch.Groups) do
					existingGroupIds[group.GroupId] = true
					for _, member in ipairs(group.Members) do existingUsers[member.UserId] = true end
				end
			end
		end
		for _, group in ipairs(selected) do
			if existingGroupIds[group.GroupId] then return state end
			for _, member in ipairs(group.Members) do if existingUsers[member.UserId] then return state end end
		end
		local formingMatch = {
			SchemaVersion = 1,
			MatchId = input.MatchId,
			MapId = input.MapId,
			State = "Forming",
			Capacity = self._config.MatchMaximumPlayers,
			CohortStartedAt = cohortStartedAt,
			CreatedAt = now,
			UpdatedAt = now,
			Revision = 1,
			Groups = selected,
			UserIds = userIds,
			RosterSize = rosterSize,
			CreateOperationId = input.OperationId,
			CreateGroupIds = groupIds,
			AppendOperations = {},
			RemoveOperations = {},
		}
		state.FormingMatches[input.MatchId] = formingMatch
		local remaining = {}
		for _, group in ipairs(state.Groups) do
			if not requested[group.GroupId] then table.insert(remaining, group) end
		end
		state.Groups = remaining
		state.Revision += 1
		state.UpdatedAt = now
		created, saved = true, formingMatch
		return state
	end)
	if result == nil then return false, nil, reason end
	if not created then return false, nil, "FormingMatchConflict" end
	return true, cloneFormingMatch(saved), nil
end

function Repository:AppendGroupsToFormingMatch(workerId: string, fence: number, matchId: string,
	expectedRevision: number, operationId: string, groupIdsInput: any)
	if not validId(workerId) or not isInteger(fence) or not validId(matchId)
		or not isInteger(expectedRevision) or not validId(operationId) then
		return false, nil, "InvalidFormingMatchAppend"
	end
	local groupIds = normalizeGroupIds(groupIdsInput)
	if groupIds == nil then return false, nil, "InvalidFormingMatchAppendGroups" end
	local appended, saved = false, nil
	local result, reason = self:_update(function(previous, now)
		appended, saved = false, nil
		local state = cloneState(previous)
		local lease = state.WorkerLease
		if lease.OwnerId ~= workerId or lease.Fence ~= fence or lease.LeaseUntil <= now then return state end
		local formingMatch = state.FormingMatches[matchId]
		if formingMatch == nil then return state end
		local priorOperation = formingMatch.AppendOperations[operationId]
		if priorOperation ~= nil then
			appended = sameStringArray(priorOperation.GroupIds, groupIds)
			saved = formingMatch
			return state
		end
		if formingMatch.State ~= "Forming" or formingMatch.Revision ~= expectedRevision then return state end
		if not self._isMapRuntimeReady(formingMatch.MapId) then return state end
		local requested, selected = {}, {}
		for _, groupId in ipairs(groupIds) do
			requested[groupId] = true
			for _, existingGroup in ipairs(formingMatch.Groups) do
				if existingGroup.GroupId == groupId then return state end
			end
		end
		for _, group in ipairs(state.Groups) do
			if requested[group.GroupId] then
				if group.MapId ~= formingMatch.MapId then return state end
				table.insert(selected, cloneGroup(group))
			end
		end
		if #selected ~= #groupIds then return state end
		local combined = {}
		for _, group in ipairs(formingMatch.Groups) do table.insert(combined, cloneGroup(group)) end
		for _, group in ipairs(selected) do table.insert(combined, group) end
		local userIds, rosterSize = collectFormingMembers(combined)
		if userIds == nil or rosterSize == nil or rosterSize > self._config.MatchMaximumPlayers then return state end
		local otherUsers = {}
		for otherMatchId, otherMatch in pairs(state.FormingMatches) do
			if otherMatchId ~= matchId and (otherMatch.State == "Forming" or otherMatch.State == "Reserving"
				or otherMatch.State == "Aborting" or otherMatch.State == "Dispatching") then
				for _, otherGroup in ipairs(otherMatch.Groups) do
					for _, member in ipairs(otherGroup.Members) do otherUsers[member.UserId] = true end
				end
			end
		end
		for _, userId in ipairs(userIds) do if otherUsers[userId] then return state end end
		local remaining = {}
		for _, group in ipairs(state.Groups) do
			if not requested[group.GroupId] then table.insert(remaining, group) end
		end
		state.Groups = remaining
		formingMatch.Groups = combined
		formingMatch.UserIds = userIds
		formingMatch.RosterSize = rosterSize
		formingMatch.AppendOperations[operationId] = {
			GroupIds = groupIds,
			AppliedAt = now,
			Revision = formingMatch.Revision + 1,
		}
		formingMatch.Revision += 1
		formingMatch.UpdatedAt = now
		state.Revision += 1
		state.UpdatedAt = now
		appended, saved = true, formingMatch
		return state
	end)
	if result == nil then return false, nil, reason end
	if not appended then return false, nil, "FormingMatchConflict" end
	return true, cloneFormingMatch(saved), nil
end

function Repository:RemoveGroupFromFormingMatch(workerId: string, fence: number, matchId: string,
	expectedRevision: number, operationId: string, groupId: string)
	if not validId(workerId) or not isInteger(fence) or not validId(matchId)
		or not isInteger(expectedRevision) or not validId(operationId) or not validId(groupId) then
		return false, nil, "InvalidFormingMatchRemoval"
	end
	local removed, saved = false, nil
	local result, reason = self:_update(function(previous, now)
		removed, saved = false, nil
		local state = cloneState(previous)
		local lease = state.WorkerLease
		if lease.OwnerId ~= workerId or lease.Fence ~= fence or lease.LeaseUntil <= now then return state end
		local formingMatch = state.FormingMatches[matchId]
		if formingMatch == nil then return state end
		local priorOperation = formingMatch.RemoveOperations[operationId]
		if priorOperation ~= nil then
			removed = priorOperation.GroupId == groupId
			saved = formingMatch
			return state
		end
		if formingMatch.State ~= "Forming" or formingMatch.Revision ~= expectedRevision then return state end
		local found = false
		local remaining = {}
		for _, group in ipairs(formingMatch.Groups) do
			if group.GroupId == groupId then found = true else table.insert(remaining, cloneGroup(group)) end
		end
		if not found then return state end
		local userIds, rosterSize, cohortStartedAt = collectFormingMembers(remaining)
		if userIds == nil then return state end
		formingMatch.Groups = remaining
		formingMatch.UserIds = userIds
		formingMatch.RosterSize = rosterSize
		formingMatch.CohortStartedAt = cohortStartedAt
		formingMatch.RemoveOperations[operationId] = {
			GroupId = groupId,
			RemovedAt = now,
			Revision = formingMatch.Revision + 1,
		}
		if #remaining == 0 then
			formingMatch.State = "Cancelled"
			formingMatch.CancelledAt = now
		end
		formingMatch.Revision += 1
		formingMatch.UpdatedAt = now
		state.Revision += 1
		state.UpdatedAt = now
		removed, saved = true, formingMatch
		return state
	end)
	if result == nil then return false, nil, reason end
	if not removed then return false, nil, "FormingMatchRemovalConflict" end
	return true, cloneFormingMatch(saved), nil
end

function Repository:RemoveGroupFromFormingMatchByRevision(matchId: string, expectedRevision: number,
	operationId: string, groupId: string)
	if not validId(matchId) or not isInteger(expectedRevision) or not validId(operationId) or not validId(groupId) then
		return false, nil, "InvalidFormingMatchRemoval"
	end
	local removed, saved = false, nil
	local result, reason = self:_update(function(previous, now)
		removed, saved = false, nil
		local state = cloneState(previous)
		local formingMatch = state.FormingMatches[matchId]
		if formingMatch == nil then return state end
		local prior = formingMatch.RemoveOperations[operationId]
		if prior ~= nil then
			removed = prior.GroupId == groupId
			saved = formingMatch
			return state
		end
		if formingMatch.State ~= "Forming" or formingMatch.Revision ~= expectedRevision then return state end
		local found, remaining = false, {}
		for _, group in ipairs(formingMatch.Groups) do
			if group.GroupId == groupId then found = true else table.insert(remaining, cloneGroup(group)) end
		end
		if not found then return state end
		local userIds, rosterSize, cohortStartedAt = collectFormingMembers(remaining)
		if userIds == nil then return state end
		formingMatch.Groups = remaining
		formingMatch.UserIds = userIds
		formingMatch.RosterSize = rosterSize
		formingMatch.CohortStartedAt = cohortStartedAt
		formingMatch.RemoveOperations[operationId] = {
			GroupId = groupId, RemovedAt = now, Revision = formingMatch.Revision + 1,
		}
		if #remaining == 0 then
			formingMatch.State = "Cancelled"
			formingMatch.CancelledAt = now
		end
		formingMatch.Revision += 1
		formingMatch.UpdatedAt = now
		state.Revision += 1
		state.UpdatedAt = now
		removed, saved = true, formingMatch
		return state
	end)
	if result == nil then return false, nil, reason end
	if not removed then return false, nil, "FormingMatchRemovalConflict" end
	return true, cloneFormingMatch(saved), nil
end

function Repository:BeginFormingMatchReservation(workerId: string, fence: number, matchId: string,
	expectedRevision: number, reservationId: string)
	if not validId(workerId) or not isInteger(fence) or not validId(matchId)
		or not isInteger(expectedRevision) or not validId(reservationId) then
		return false, nil, "InvalidFormingMatchReservation"
	end
	local begun, saved = false, nil
	local result, reason = self:_update(function(previous, now)
		begun, saved = false, nil
		local state = cloneState(previous)
		local lease = state.WorkerLease
		if lease.OwnerId ~= workerId or lease.Fence ~= fence or lease.LeaseUntil <= now then return state end
		local existingReservation = state.Reservations[reservationId]
		if existingReservation ~= nil then
			begun = existingReservation.FormingMatchId == matchId
				and (existingReservation.State == "Reserving" or existingReservation.State == "Committed" or existingReservation.State == "Dispatched")
			saved = existingReservation
			return state
		end
		if countEntries(state.Reservations) >= MAX_RESERVATIONS then return state end
		local formingMatch = state.FormingMatches[matchId]
		if formingMatch == nil or formingMatch.State ~= "Forming"
			or formingMatch.Revision ~= expectedRevision
			or formingMatch.RosterSize < self._config.MatchMinimumPlayers
			or formingMatch.RosterSize > self._config.MatchMaximumPlayers
			or not self._isMapRuntimeReady(formingMatch.MapId) then
			return state
		end
		local reservation = {
			SchemaVersion = 1,
			ReservationId = reservationId,
			MatchId = formingMatch.MatchId,
			FormingMatchId = formingMatch.MatchId,
			MapId = formingMatch.MapId,
			QueueFence = fence,
			State = "Reserving",
			CreatedAt = now,
			Revision = 1,
			SelectedGroups = {},
			LockAcks = {},
			Roster = {},
		}
		for _, group in ipairs(formingMatch.Groups) do table.insert(reservation.SelectedGroups, cloneGroup(group)) end
		state.Reservations[reservationId] = reservation
		formingMatch.State = "Reserving"
		formingMatch.ReservationId = reservationId
		formingMatch.Revision += 1
		formingMatch.UpdatedAt = now
		state.Revision += 1
		state.UpdatedAt = now
		begun, saved = true, reservation
		return state
	end)
	if result == nil then return false, nil, reason end
	if not begun then return false, nil, "FormingMatchNotReadyOrRevisionChanged" end
	return true, cloneReservation(saved), nil
end

function Repository:AcquireWorkerLease(workerId: string, leaseSeconds: number)
	if not validId(workerId) or not isInteger(leaseSeconds) or leaseSeconds < 10 then
		return false, nil, "InvalidWorkerLease"
	end
	local acquired, saved = false, nil
	local result, reason = self:_update(function(previous, now)
		acquired, saved = false, nil
		local state = cloneState(previous)
		local current = state.WorkerLease
		if current.OwnerId ~= workerId and current.LeaseUntil > now then return state end
		local fence = current.Fence or 0
		if current.OwnerId ~= workerId or current.LeaseUntil <= now then fence += 1 end
		saved = { OwnerId = workerId, Fence = fence, LeaseUntil = now + leaseSeconds }
		state.WorkerLease = saved
		-- A replacement worker adopts every still-reserving allocation under the
		-- new fence. Existing source locks remain valid and can be acknowledged
		-- idempotently when their lock requests are replayed.
		for _, reservation in pairs(state.Reservations) do
			if reservation.State == "Reserving" then
				reservation.QueueFence = fence
				reservation.Revision += 1
			end
		end
		state.Revision += 1
		state.UpdatedAt = now
		acquired = true
		return state
	end)
	if result == nil then return false, nil, reason end
	return acquired, saved or result.WorkerLease, if acquired then nil else "LeaseHeld"
end

function Repository:RenewWorkerLease(workerId: string, fence: number, leaseSeconds: number)
	local renewed = false
	local result, reason = self:_update(function(previous, now)
		renewed = false
		local state = cloneState(previous)
		local lease = state.WorkerLease
		if lease.OwnerId ~= workerId or lease.Fence ~= fence or lease.LeaseUntil <= now then return state end
		lease.LeaseUntil = now + leaseSeconds
		state.Revision += 1
		state.UpdatedAt = now
		renewed = true
		return state
	end)
	if result == nil then return false, reason end
	return renewed, if renewed then nil else "WorkerFenceRejected"
end

function Repository:BeginReservation(workerId: string, fence: number, reservationInput: any)
	if typeof(reservationInput) == "table" and validId(reservationInput.MapId, 64)
		and not self._isMapRuntimeReady(reservationInput.MapId) then
		return false, nil, "MapNotRuntimeReady"
	end
	if not validId(workerId) or not isInteger(fence) or typeof(reservationInput) ~= "table"
		or not validId(reservationInput.ReservationId) or not validId(reservationInput.MatchId)
		or not validId(reservationInput.MapId, 64) or typeof(reservationInput.GroupIds) ~= "table" then
		return false, nil, "InvalidReservation"
	end
	local begun, saved = false, nil
	local result, reason = self:_update(function(previous, now)
		begun, saved = false, nil
		local state = cloneState(previous)
		local lease = state.WorkerLease
		if lease.OwnerId ~= workerId or lease.Fence ~= fence or lease.LeaseUntil <= now then return state end
		compactTerminalRecords(state, now)
		local existing = state.Reservations[reservationInput.ReservationId]
		if existing ~= nil then
			saved = existing
			begun = existing.MatchId == reservationInput.MatchId and existing.State ~= "Aborted"
			return state
		end
		if countEntries(state.Reservations) >= MAX_RESERVATIONS then return state end
		local requested, selected = {}, {}
		for _, groupId in ipairs(reservationInput.GroupIds) do
			if not validId(groupId) or requested[groupId] then return state end
			requested[groupId] = true
		end
		if #reservationInput.GroupIds == 0 then return state end
		for _, group in ipairs(state.Groups) do
			if requested[group.GroupId] then
				if group.MapId ~= reservationInput.MapId then return state end
				table.insert(selected, cloneGroup(group))
			end
		end
		if #selected ~= #reservationInput.GroupIds then return state end
		local total = 0
		local users = {}
		for _, group in ipairs(selected) do
			for _, member in ipairs(group.Members) do
				if users[member.UserId] then return state end
				users[member.UserId] = true
				total += 1
			end
		end
		if total < self._config.MatchMinimumPlayers or total > self._config.MatchMaximumPlayers then return state end
		local reservation = {
			SchemaVersion = 1,
			ReservationId = reservationInput.ReservationId,
			MatchId = reservationInput.MatchId,
			MapId = reservationInput.MapId,
			QueueFence = fence,
			State = "Reserving",
			CreatedAt = now,
			Revision = 1,
			SelectedGroups = selected,
			LockAcks = {},
			Roster = {},
		}
		state.Reservations[reservation.ReservationId] = reservation
		local remaining = {}
		for _, group in ipairs(state.Groups) do
			if not requested[group.GroupId] then table.insert(remaining, group) end
		end
		state.Groups = remaining
		state.Revision += 1
		state.UpdatedAt = now
		saved = reservation
		begun = true
		return state
	end)
	if result == nil then return false, nil, reason end
	if not begun then return false, nil, "ReservationConflict" end
	return true, cloneReservation(saved), nil
end

function Repository:GetReadyReservations(workerId: string, fence: number)
	local state, reason = self:Read()
	if state == nil then return nil, reason end
	local lease = state.WorkerLease
	if lease.OwnerId ~= workerId or lease.Fence ~= fence or lease.LeaseUntil <= self._clock() then
		return nil, "WorkerFenceRejected"
	end
	local ready = {}
	for _, reservation in pairs(state.Reservations) do
		if reservation.State == "Reserving" and reservation.QueueFence == fence
			and countEntries(reservation.LockAcks) == #reservation.SelectedGroups then
			table.insert(ready, cloneReservation(reservation))
		end
	end
	table.sort(ready, function(a, b)
		if a.CreatedAt == b.CreatedAt then return a.ReservationId < b.ReservationId end
		return a.CreatedAt < b.CreatedAt
	end)
	return ready, nil
end

function Repository:GetPendingLockRequests(workerId: string, fence: number)
	local state, reason = self:Read()
	if state == nil then return nil, reason end
	local lease = state.WorkerLease
	if lease.OwnerId ~= workerId or lease.Fence ~= fence or lease.LeaseUntil <= self._clock() then
		return nil, "WorkerFenceRejected"
	end
	local requests = {}
	for _, reservation in pairs(state.Reservations) do
		if reservation.State == "Reserving" and reservation.QueueFence == fence then
			for _, group in ipairs(reservation.SelectedGroups) do
				if reservation.LockAcks[group.GroupId] == nil then
					table.insert(requests, {
						ReservationId = reservation.ReservationId,
						MatchId = reservation.MatchId,
						MapId = reservation.MapId,
						GroupId = group.GroupId,
						LobbyId = group.LobbyId,
						LobbyRevision = group.LobbyRevision,
						SourcePlaceId = group.SourcePlaceId,
						SourceJobId = group.SourceJobId,
						Members = cloneMembers(group.Members),
					})
				end
			end
		end
	end
	return requests, nil
end

function Repository:AcknowledgeGroupLock(workerId: string, fence: number, reservationId: string, groupId: string, lock: any)
	if not validId(workerId) or not validId(reservationId) or not validId(groupId)
		or typeof(lock) ~= "table" or not validId(lock.SourceJobId)
		or not validId(lock.StartToken)
		or not isInteger(lock.LockedLobbyRevision) or lock.LockedLobbyRevision < 1
		or not isInteger(lock.ExpectedGroupRevision) or lock.ExpectedGroupRevision < 1
		or not isInteger(lock.LockedGroupRevision) or lock.LockedGroupRevision < 1
		or not isInteger(lock.GroupGeneration) or lock.GroupGeneration < 1 then
		return false, "InvalidGroupLockAck"
	end
	local acknowledged = false
	local result, reason = self:_update(function(previous, now)
		acknowledged = false
		local state = cloneState(previous)
		local lease = state.WorkerLease
		if lease.OwnerId ~= workerId or lease.Fence ~= fence or lease.LeaseUntil <= now then return state end
		local reservation = state.Reservations[reservationId]
		if reservation == nil or reservation.State ~= "Reserving" or reservation.QueueFence ~= fence then return state end
		local expected = nil
		for _, group in ipairs(reservation.SelectedGroups) do if group.GroupId == groupId then expected = group break end end
		if expected == nil or expected.SourceJobId ~= lock.SourceJobId
			or lock.SourceJobId ~= expected.SourceJobId
			or not isInteger(lock.ExpectedLobbyRevision)
			or lock.ExpectedLobbyRevision ~= expected.LobbyRevision
			or lock.LockedLobbyRevision < expected.LobbyRevision
			or lock.ExpectedGroupRevision ~= expected.GroupRevision
			or lock.LockedGroupRevision <= expected.GroupRevision
			or lock.GroupGeneration ~= expected.GroupGeneration
			or not copyMembers(lock.Members)
			or not sameMembers(expected.Members, lock.Members) then return state end
		local existing = reservation.LockAcks[groupId]
		if existing ~= nil then
			acknowledged = existing.StartToken == lock.StartToken
				and existing.LockedGroupRevision == lock.LockedGroupRevision
				and existing.LockedLobbyRevision == lock.LockedLobbyRevision
				and existing.GroupGeneration == lock.GroupGeneration
			return state
		end
		reservation.LockAcks[groupId] = {
			GroupId = groupId,
			SourceJobId = lock.SourceJobId,
			StartToken = lock.StartToken,
			ExpectedLobbyRevision = lock.ExpectedLobbyRevision,
			LockedLobbyRevision = lock.LockedLobbyRevision,
			ExpectedGroupRevision = lock.ExpectedGroupRevision,
			LockedGroupRevision = lock.LockedGroupRevision,
			GroupGeneration = lock.GroupGeneration,
			Members = cloneMembers(lock.Members),
			AcknowledgedAt = now,
		}
		reservation.Revision += 1
		state.Revision += 1
		state.UpdatedAt = now
		acknowledged = true
		return state
	end)
	if result == nil then return false, reason end
	return acknowledged, if acknowledged then nil else "GroupLockConflict"
end

function Repository:CommitReservation(workerId: string, fence: number, reservationId: string, rosterInput: any, compositeMetadata: any?)
	if not validId(workerId) or not validId(reservationId) or typeof(rosterInput) ~= "table" then
		return false, nil, "InvalidReservationCommit"
	end
	local committed, saved = false, nil
	local result, reason = self:_update(function(previous, now)
		committed, saved = false, nil
		local state = cloneState(previous)
		local lease = state.WorkerLease
		if lease.OwnerId ~= workerId or lease.Fence ~= fence or lease.LeaseUntil <= now then return state end
		local reservation = state.Reservations[reservationId]
		if reservation == nil then return state end
		if reservation.State == "Committed" then
			if reservation.FormingMatchId ~= nil then
				committed = typeof(compositeMetadata) == "table"
					and reservation.CompositeRecordRevision == compositeMetadata.CompositeRecordRevision
					and reservation.ReservedServerId == compositeMetadata.ReservedServerId
			else
				committed = true
			end
			saved = reservation
			return state
		end
		if reservation.State ~= "Reserving" then return state end
		for _, group in ipairs(reservation.SelectedGroups) do
			if reservation.LockAcks[group.GroupId] == nil then return state end
		end
		local expected = {}
		for _, group in ipairs(reservation.SelectedGroups) do
			for _, member in ipairs(group.Members) do
				if expected[member.UserId] ~= nil then return state end
				expected[member.UserId] = {
					GroupId = group.GroupId,
					GroupKind = group.GroupKind,
					GroupGeneration = group.GroupGeneration,
					RoleEligibility = group.RoleEligibility,
					JoinOrder = member.JoinOrder,
					JoinedAt = member.JoinedAt,
				}
			end
		end
		local roster, seen = {}, {}
		for _, entry in ipairs(rosterInput) do
			if typeof(entry) ~= "table" or not isInteger(entry.UserId) then return state end
			local expectedMember = expected[entry.UserId]
			if seen[entry.UserId] or expectedMember == nil or entry.GroupId ~= expectedMember.GroupId
				or entry.GroupKind ~= expectedMember.GroupKind
				or entry.GroupGeneration ~= expectedMember.GroupGeneration
				or entry.RoleEligibility ~= expectedMember.RoleEligibility
				or entry.JoinOrder ~= expectedMember.JoinOrder or entry.JoinedAt ~= expectedMember.JoinedAt then return state end
			seen[entry.UserId] = true
			table.insert(roster, {
				UserId = entry.UserId,
				GroupId = entry.GroupId,
				GroupKind = entry.GroupKind,
				GroupGeneration = entry.GroupGeneration,
				RoleEligibility = entry.RoleEligibility,
				JoinOrder = entry.JoinOrder,
				JoinedAt = entry.JoinedAt,
			})
		end
		local expectedCount = 0
		for _ in pairs(expected) do expectedCount += 1 end
		if #roster ~= expectedCount
			or #roster < self._config.MatchMinimumPlayers or #roster > self._config.MatchMaximumPlayers then return state end
		local hasControllerCandidate = false
		for _, group in ipairs(reservation.SelectedGroups) do
			if group.GroupKind == "Party" or group.RoleEligibility == "ControllerOrSurvivor" then hasControllerCandidate = true end
			local ack = reservation.LockAcks[group.GroupId]
			if ack.SourceJobId ~= group.SourceJobId
				or ack.GroupGeneration ~= group.GroupGeneration
				or ack.LockedGroupRevision <= group.GroupRevision
				or ack.LockedLobbyRevision < group.LobbyRevision
				or not sameMembers(ack.Members, group.Members) then return state end
		end
		if not hasControllerCandidate then return state end
		if #state.DispatchOutbox + #reservation.SelectedGroups > MAX_OUTBOX then return state end
		local formingMatch = nil
		if reservation.FormingMatchId ~= nil then
			if typeof(compositeMetadata) ~= "table"
				or not isInteger(compositeMetadata.CompositeRecordRevision) or compositeMetadata.CompositeRecordRevision < 1
				or typeof(compositeMetadata.ReservedServerId) ~= "string" or #compositeMetadata.ReservedServerId < 1
				or #compositeMetadata.ReservedServerId > 96 then return state end
			formingMatch = state.FormingMatches[reservation.FormingMatchId]
			if formingMatch == nil or formingMatch.State ~= "Reserving"
				or formingMatch.ReservationId ~= reservationId then return state end
		end
		reservation.Roster = roster
		if compositeMetadata ~= nil then
			reservation.CompositeRecordRevision = compositeMetadata.CompositeRecordRevision
			reservation.ReservedServerId = compositeMetadata.ReservedServerId
		end
		reservation.State = "Committed"
		reservation.CommittedAt = now
		reservation.Revision += 1
		if formingMatch ~= nil then
			formingMatch.State = "Dispatching"
			formingMatch.CompositeRecordRevision = compositeMetadata.CompositeRecordRevision
			formingMatch.ReservedServerId = compositeMetadata.ReservedServerId
			formingMatch.Revision += 1
			formingMatch.UpdatedAt = now
		end
		for _, group in ipairs(reservation.SelectedGroups) do
			local ack = reservation.LockAcks[group.GroupId]
			local userIds = {}
			for _, member in ipairs(ack.Members) do table.insert(userIds, member.UserId) end
			table.sort(userIds)
			table.insert(state.DispatchOutbox, {
				OutboxId = "D_" .. reservationId .. "_" .. group.GroupId,
				ReservationId = reservationId,
				MatchId = reservation.MatchId,
				GroupId = group.GroupId,
				GroupKind = group.GroupKind,
				GroupGeneration = group.GroupGeneration,
				RoleEligibility = if group.GroupKind == "Party" then "ControllerOrSurvivor" else group.RoleEligibility,
				LobbyId = group.LobbyId,
				MapId = reservation.MapId,
				ExpectedLobbyRevision = ack.ExpectedLobbyRevision,
				LockedLobbyRevision = ack.LockedLobbyRevision,
				ExpectedGroupRevision = ack.ExpectedGroupRevision,
				LockedGroupRevision = ack.LockedGroupRevision,
				ReservationId = reservationId,
				StartToken = ack.StartToken,
				SourcePlaceId = group.SourcePlaceId,
				SourceJobId = group.SourceJobId,
				UserIds = userIds,
				Members = cloneMembers(ack.Members),
				ReservedServerId = reservation.ReservedServerId,
				CompositeRecordRevision = reservation.CompositeRecordRevision,
				State = "Pending",
				Attempts = 0,
				CreatedAt = now,
			})
		end
		state.Revision += 1
		state.UpdatedAt = now
		saved = reservation
		committed = true
		return state
	end)
	if result == nil then return false, nil, reason end
	if not committed then return false, nil, "ReservationNotReadyOrInvalidRoster" end
	return true, cloneReservation(saved), nil
end

function Repository:CommitFormingMatchReservation(workerId: string, fence: number, reservationId: string,
	rosterInput: any, compositeRecordRevision: number, reservedServerId: string)
	return self:CommitReservation(workerId, fence, reservationId, rosterInput, {
		CompositeRecordRevision = compositeRecordRevision,
		ReservedServerId = reservedServerId,
	})
end

function Repository:AbortReservation(workerId: string, fence: number, reservationId: string, reasonCode: string)
	if not validId(workerId) or not validId(reservationId) or typeof(reasonCode) ~= "string"
		or #reasonCode < 1 or #reasonCode > 96 then return false, nil, "InvalidReservationAbort" end
	local aborted, unlocks = false, {}
	local result, reason = self:_update(function(previous, now)
		aborted, unlocks = false, {}
		local state = cloneState(previous)
		local lease = state.WorkerLease
		if lease.OwnerId ~= workerId or lease.Fence ~= fence or lease.LeaseUntil <= now then return state end
		local reservation = state.Reservations[reservationId]
		if reservation == nil then return state end
		if reservation.State == "Aborting" or reservation.State == "Aborted" then aborted = true return state end
		if reservation.State ~= "Reserving" then return state end
		local requiredUnlocks = #reservation.SelectedGroups
		if #state.UnlockOutbox + requiredUnlocks > MAX_UNLOCK_OUTBOX then return state end
		for _, group in ipairs(reservation.SelectedGroups) do
			local ack = reservation.LockAcks[group.GroupId]
			local unlock = {
				UnlockId = "U_" .. reservationId .. "_" .. group.GroupId,
				ReservationId = reservationId,
				GroupId = group.GroupId,
				LobbyId = group.LobbyId,
				SourceJobId = group.SourceJobId,
				ExpectedLobbyRevision = group.LobbyRevision,
				ExpectedGroupRevision = group.GroupRevision,
				GroupGeneration = group.GroupGeneration,
				StartToken = if ack ~= nil then ack.StartToken else nil,
				State = "Pending",
				CreatedAt = now,
			}
			table.insert(state.UnlockOutbox, unlock)
			table.insert(unlocks, table.clone(unlock))
		end
		reservation.State = "Aborting"
		reservation.AbortReason = reasonCode
		reservation.Revision += 1
		if reservation.FormingMatchId ~= nil then
			local formingMatch = state.FormingMatches[reservation.FormingMatchId]
			if formingMatch ~= nil then
				formingMatch.State = "Aborting"
				formingMatch.AbortReason = reasonCode
				formingMatch.Revision += 1
				formingMatch.UpdatedAt = now
			end
		end
		state.Revision += 1
		state.UpdatedAt = now
		aborted = true
		return state
	end)
	if result == nil then return false, nil, reason end
	return aborted, unlocks, if aborted then nil else "ReservationNotAbortable"
end

function Repository:GetPendingDispatches(workerId: string, fence: number)
	local state, reason = self:Read()
	if state == nil then return nil, reason end
	local lease = state.WorkerLease
	if lease.OwnerId ~= workerId or lease.Fence ~= fence or lease.LeaseUntil <= self._clock() then
		return nil, "WorkerFenceRejected"
	end
	local pending = {}
	for _, item in ipairs(state.DispatchOutbox) do
		if item.State == "Pending" or (item.State == "Dispatching" and (item.LeaseUntil or 0) <= self._clock()) then
			table.insert(pending, table.clone(item))
		end
	end
	return pending, nil
end

function Repository:ClaimDispatch(workerId: string, fence: number, outboxId: string, attemptId: string, leaseSeconds: number)
	if not validId(workerId) or not validId(outboxId) or not validId(attemptId)
		or not isInteger(fence) or not isInteger(leaseSeconds) or leaseSeconds < 10 then
		return false, nil, "InvalidDispatchClaim"
	end
	local claimed, saved = false, nil
	local result, reason = self:_update(function(previous, now)
		claimed, saved = false, nil
		local state = cloneState(previous)
		local lease = state.WorkerLease
		if lease.OwnerId ~= workerId or lease.Fence ~= fence or lease.LeaseUntil <= now then return state end
		for _, item in ipairs(state.DispatchOutbox) do
			if item.OutboxId == outboxId then
				if item.State == "Pending" or (item.State == "Dispatching" and (item.LeaseUntil or 0) <= now) then
					item.State = "Dispatching"
					item.AttemptId = attemptId
					item.Attempts += 1
					item.LeaseUntil = now + leaseSeconds
					item.WorkerFence = fence
					saved = table.clone(item)
					claimed = true
					state.Revision += 1
					state.UpdatedAt = now
				end
				break
			end
		end
		return state
	end)
	if result == nil then return false, nil, reason end
	return claimed, saved, if claimed then nil else "DispatchNotClaimable"
end

function Repository:AcknowledgeDispatch(sourceJobId: string, outboxId: string, attemptId: string, transferId: string)
	if not validId(sourceJobId) or not validId(outboxId) or not validId(attemptId) or not validId(transferId) then
		return false, "InvalidDispatchAcknowledgement"
	end
	local acknowledged = false
	local result, reason = self:_update(function(previous, now)
		acknowledged = false
		local state = cloneState(previous)
		for _, item in ipairs(state.DispatchOutbox) do
			if item.OutboxId == outboxId then
				if item.SourceJobId ~= sourceJobId then return state end
				if item.State == "Completed" then
					acknowledged = item.TransferId == transferId and item.AttemptId == attemptId
					return state
				end
				if item.State == "Dispatching" and item.AttemptId == attemptId then
					item.State = "Completed"
					item.TransferId = transferId
					item.CompletedAt = now
					acknowledged = true
					local reservation = state.Reservations[item.ReservationId]
					if reservation ~= nil then
						local complete = true
						for _, candidate in ipairs(state.DispatchOutbox) do
							if candidate.ReservationId == item.ReservationId and candidate.State ~= "Completed" then complete = false break end
						end
						if complete then
							reservation.State = "Dispatched"
							reservation.DispatchedAt = now
							reservation.Revision += 1
							if reservation.FormingMatchId ~= nil then
								local formingMatch = state.FormingMatches[reservation.FormingMatchId]
								if formingMatch ~= nil then
									formingMatch.State = "Dispatched"
									formingMatch.DispatchedAt = now
									formingMatch.Revision += 1
									formingMatch.UpdatedAt = now
								end
							end
						end
					end
					state.Revision += 1
					state.UpdatedAt = now
				end
				break
			end
		end
		return state
	end)
	if result == nil then return false, reason end
	return acknowledged, if acknowledged then nil else "DispatchAttemptOrSourceMismatch"
end

function Repository:GetPendingUnlocks()
	local state, reason = self:Read()
	if state == nil then return nil, reason end
	local pending = {}
	for _, item in ipairs(state.UnlockOutbox) do
		if item.State == "Pending" then table.insert(pending, table.clone(item)) end
	end
	return pending, nil
end

function Repository:AcknowledgeUnlock(sourceJobId: string, unlockId: string, startToken: string,
	unlockedLobbyRevision: number, unlockedGroupRevision: number, unlockedGroupGeneration: number, shouldRequeue: boolean)
	if not validId(sourceJobId) or not validId(unlockId)
		or (startToken ~= "" and not validId(startToken))
		or not isInteger(unlockedLobbyRevision) or unlockedLobbyRevision < 1
		or not isInteger(unlockedGroupRevision) or unlockedGroupRevision < 1
		or not isInteger(unlockedGroupGeneration) or unlockedGroupGeneration < 1
		or typeof(shouldRequeue) ~= "boolean" then
		return false, "InvalidUnlockAcknowledgement"
	end
	local acked = false
	local result, reason = self:_update(function(previous, now)
		acked = false
		local state = cloneState(previous)
		for _, item in ipairs(state.UnlockOutbox) do
			if item.UnlockId == unlockId then
				if item.SourceJobId == sourceJobId
					and (item.StartToken == nil or item.StartToken == startToken)
					and unlockedLobbyRevision >= (item.ExpectedLobbyRevision or 0)
					and unlockedGroupRevision >= (item.ExpectedGroupRevision or 0)
					and unlockedGroupGeneration >= (item.GroupGeneration or 0)
					and (not shouldRequeue or unlockedGroupGeneration == item.GroupGeneration) then
					if item.State == "Completed" then
						acked = item.UnlockedLobbyRevision == unlockedLobbyRevision
							and item.UnlockedGroupRevision == unlockedGroupRevision
							and item.UnlockedGroupGeneration == unlockedGroupGeneration
							and item.ShouldRequeue == shouldRequeue
						return state
					end
					item.State = "Completed"
					item.CompletedAt = now
					item.UnlockedLobbyRevision = unlockedLobbyRevision
					item.UnlockedGroupRevision = unlockedGroupRevision
					item.UnlockedGroupGeneration = unlockedGroupGeneration
					item.ShouldRequeue = shouldRequeue
					local reservation = state.Reservations[item.ReservationId]
					if reservation ~= nil then
						if shouldRequeue then
							for _, selectedGroup in ipairs(reservation.SelectedGroups) do
								if selectedGroup.GroupId == item.GroupId and selectedGroup.SourceJobId == sourceJobId then
									local restored = cloneGroup(selectedGroup)
									restored.LobbyRevision = unlockedLobbyRevision
									restored.GroupRevision = unlockedGroupRevision
									restored.GroupGeneration = unlockedGroupGeneration
									local alreadyRestored = false
									for _, queued in ipairs(state.Groups) do
										if queued.GroupId == restored.GroupId then
											queued.LobbyRevision = unlockedLobbyRevision
											queued.GroupRevision = unlockedGroupRevision
											queued.GroupGeneration = unlockedGroupGeneration
											alreadyRestored = true
											break
										end
									end
									if not alreadyRestored then table.insert(state.Groups, restored) end
									break
								end
							end
						end
						local allUnlocked = true
						for _, candidate in ipairs(state.UnlockOutbox) do
							if candidate.ReservationId == item.ReservationId and candidate.State ~= "Completed" then
								allUnlocked = false
								break
							end
						end
						if allUnlocked then
							reservation.State = "Aborted"
							reservation.AbortedAt = now
							reservation.Revision += 1
							if reservation.FormingMatchId ~= nil then
								local formingMatch = state.FormingMatches[reservation.FormingMatchId]
								if formingMatch ~= nil then
									formingMatch.State = "Aborted"
									formingMatch.AbortedAt = now
									formingMatch.Revision += 1
									formingMatch.UpdatedAt = now
								end
							end
						end
					end
					acked = true
					state.Revision += 1
					state.UpdatedAt = now
				end
				break
			end
		end
		return state
	end)
	if result == nil then return false, reason end
	return acked, if acked then nil else "UnlockMismatch"
end

function Repository:Destroy()
	self._destroyed = true
end

return table.freeze(Repository)
