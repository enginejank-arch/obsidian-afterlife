--!strict
-- RUINED_SEASON | CompositeMatchTransfer
-- Pure V2 composite transfer schema and monotonic state helpers.
-- All persistence is owned by MatchRecordRepository through MatchBackend.

local CompositeMatchTransfer = {}

local MATCH_STATES = table.freeze({
	Prepared = true, Dispatching = true, Partial = true, LaunchUnknown = true,
	Completed = true, RecoveryRequired = true, Cancelled = true,
})
local GROUP_STATES = table.freeze({
	Pending = true, Claimed = true, Launched = true, LaunchUnknown = true,
	Completed = true, Failed = true,
})
local PLAYER_STATES = table.freeze({
	Pending = true, TransferClaimed = true, LaunchUnknown = true,
	ArrivalVerified = true, FailedDefinitive = true,
})

local function integer(value: any): boolean
	return typeof(value) == "number" and value == value
		and value ~= math.huge and value ~= -math.huge and value % 1 == 0
end

local function textValue(value: any, maxLength: number): boolean
	return typeof(value) == "string" and value ~= "" and #value <= maxLength
end

local function copyArray(source: {any}): {any}
	local result = {}
	for _, value in ipairs(source) do
		if typeof(value) == "table" then
			local item = {}
			for key, nested in pairs(value) do item[key] = nested end
			table.insert(result, item)
		else
			table.insert(result, value)
		end
	end
	return result
end

local function copyRecord(record: any): any
	local result = table.clone(record)
	result.Groups = {}
	for _, group in ipairs(record.Groups) do
		local nextGroup = table.clone(group)
		nextGroup.UserIds = copyArray(group.UserIds)
		nextGroup.Members = copyArray(group.Members)
		table.insert(result.Groups, nextGroup)
	end
	result.Roster = copyArray(record.Roster)
	result.RosterUserIds = copyArray(record.RosterUserIds)
	result.Players = {}
	for key, player in pairs(record.Players) do
		local nextPlayer = {}
		for field, value in pairs(player) do nextPlayer[field] = value end
		result.Players[key] = nextPlayer
	end
	return result
end

local function deriveMatchState(record: any): string
	local allArrived = true
	local hasUnknown = false
	local hasPartialFact = false
	local hasDispatch = false
	for _, userId in ipairs(record.RosterUserIds) do
		local player = record.Players[tostring(userId)]
		if player.State ~= "ArrivalVerified" then allArrived = false end
		if player.State == "LaunchUnknown" then hasUnknown = true end
		if player.State == "ArrivalVerified" or player.State == "FailedDefinitive" then hasPartialFact = true end
		if player.State == "TransferClaimed" then hasDispatch = true end
	end
	if allArrived then return "Completed" end
	if hasUnknown then return "LaunchUnknown" end
	if hasPartialFact then return "Partial" end
	if hasDispatch then return "Dispatching" end
	return "Prepared"
end

local function indexGroups(groups: any, expectedMapId: string, expectedReservationId: string)
	if typeof(groups) ~= "table" or #groups < 1 or #groups > 12 then return nil, "InvalidGroups" end
	local groupIds, userToGroup, roster, groupById = {}, {}, {}, {}
	for _, group in ipairs(groups) do
		if typeof(group) ~= "table"
			or not textValue(group.GroupId, 64)
			or not textValue(group.GroupKind, 16)
			or (group.GroupKind ~= "Party" and group.GroupKind ~= "Solo")
			or not integer(group.GroupGeneration) or group.GroupGeneration < 1
			or not textValue(group.LobbyId, 48)
			or group.MapId ~= expectedMapId
			or not integer(group.ExpectedLobbyRevision) or group.ExpectedLobbyRevision < 1
			or not integer(group.LockedLobbyRevision) or group.LockedLobbyRevision < group.ExpectedLobbyRevision
			or not integer(group.ExpectedGroupRevision) or group.ExpectedGroupRevision < 1
			or not integer(group.LockedGroupRevision) or group.LockedGroupRevision <= group.ExpectedGroupRevision
			or not textValue(group.ReservationId, 96) or group.ReservationId ~= expectedReservationId
			or not textValue(group.StartToken, 128) or #group.StartToken < 16
			or not textValue(group.SourceJobId, 128)
			or not integer(group.SourcePlaceId) or group.SourcePlaceId <= 0
			or group.RoleEligibility ~= "ControllerOrSurvivor"
			or typeof(group.UserIds) ~= "table" or #group.UserIds < 1
			or typeof(group.Members) ~= "table" or #group.Members ~= #group.UserIds then
			return nil, "InvalidGroup"
		end
		if groupIds[group.GroupId] then return nil, "DuplicateGroupId" end
		groupIds[group.GroupId] = true
		groupById[group.GroupId] = group
		local expectedSize = if group.GroupKind == "Solo" then 1 else #group.UserIds
		if (group.GroupKind == "Solo" and expectedSize ~= 1)
			or (group.GroupKind == "Party" and (expectedSize < 2 or expectedSize > 3)) then
			return nil, "InvalidPartySize"
		end
		local localUsers, localJoinOrders = {}, {}
		for _, userId in ipairs(group.UserIds) do
			if not integer(userId) or userId <= 0 then return nil, "InvalidUserId" end
			if localUsers[userId] or userToGroup[userId] ~= nil then return nil, "DuplicateUserId" end
			localUsers[userId] = true
			userToGroup[userId] = group.GroupId
			table.insert(roster, userId)
		end
		local memberUsers = {}
		for _, member in ipairs(group.Members) do
			if typeof(member) ~= "table" or not integer(member.UserId)
				or not integer(member.JoinOrder) or member.JoinOrder < 1
				or not integer(member.JoinedAt) or member.JoinedAt <= 0
				or member.Ready ~= true or not localUsers[member.UserId]
				or memberUsers[member.UserId] or localJoinOrders[member.JoinOrder] then
				return nil, "InvalidGroupMembers"
			end
			memberUsers[member.UserId] = true
			localJoinOrders[member.JoinOrder] = true
		end
	end
	table.sort(roster)
	return { UserToGroup = userToGroup, RosterUserIds = roster, GroupById = groupById }, nil
end

function CompositeMatchTransfer.Create(input: any)
	if typeof(input) ~= "table"
		or not textValue(input.MatchId, 48)
		or not textValue(input.AllocationId, 128)
		or not textValue(input.ReservationId, 96)
		or not integer(input.PlaceId) or input.PlaceId <= 0
		or not textValue(input.ReservedServerId, 128)
		or not textValue(input.MapId, 64)
		or input.MaximumPlayers ~= 12
		or not integer(input.CreatedAt) or input.CreatedAt <= 0 then
		return false, nil, "InvalidCompositeIdentity"
	end
	local indexed, reason = indexGroups(input.Groups, input.MapId, input.ReservationId)
	if indexed == nil then return false, nil, reason end
	local roster = indexed.RosterUserIds
	if #roster < 2 or #roster > input.MaximumPlayers then return false, nil, "InvalidRosterSize" end

	local groups, players, rosterEntries = {}, {}, {}
	for _, source in ipairs(input.Groups) do
		local group = {
			GroupId = source.GroupId,
			GroupKind = source.GroupKind,
			GroupGeneration = source.GroupGeneration,
			RoleEligibility = source.RoleEligibility,
			LobbyId = source.LobbyId,
			MapId = source.MapId,
			ExpectedLobbyRevision = source.ExpectedLobbyRevision,
			LockedLobbyRevision = source.LockedLobbyRevision,
			ExpectedGroupRevision = source.ExpectedGroupRevision,
			LockedGroupRevision = source.LockedGroupRevision,
			ReservationId = source.ReservationId,
			StartToken = source.StartToken,
			SourceJobId = source.SourceJobId,
			SourcePlaceId = source.SourcePlaceId,
			UserIds = copyArray(source.UserIds),
			Members = copyArray(source.Members),
			State = "Pending",
			LaunchAttemptId = nil,
			UpdatedAt = input.CreatedAt,
		}
		table.insert(groups, group)
		for _, userId in ipairs(source.UserIds) do
			players[tostring(userId)] = {
				UserId = userId,
				GroupId = source.GroupId,
				GroupKind = source.GroupKind,
				GroupGeneration = source.GroupGeneration,
				RoleEligibility = source.RoleEligibility,
				State = "Pending",
				PlayerTransferAttemptId = nil,
				RetryAttempts = 0,
				ArrivalAt = nil,
			}
		end
	end
	local memberByUserId = {}
	for _, group in ipairs(input.Groups) do
		for _, member in ipairs(group.Members) do memberByUserId[member.UserId] = member end
	end
	for _, userId in ipairs(roster) do
		local member = memberByUserId[userId]
		local group = nil
		for _, source in ipairs(input.Groups) do
			if source.GroupId == indexed.UserToGroup[userId] then group = source break end
		end
		table.insert(rosterEntries, {
			UserId = userId,
			GroupId = indexed.UserToGroup[userId],
			GroupKind = group.GroupKind,
			GroupGeneration = group.GroupGeneration,
			RoleEligibility = group.RoleEligibility,
			JoinOrder = member.JoinOrder,
			JoinedAt = member.JoinedAt,
		})
	end
	table.sort(groups, function(a, b) return a.GroupId < b.GroupId end)
	return true, {
		Version = 2, Schema = "CompositeMatchTransfer",
		MatchId = input.MatchId, AllocationId = input.AllocationId, ReservationId = input.ReservationId,
		PlaceId = input.PlaceId, ReservedServerId = input.ReservedServerId,
		MapId = input.MapId, MaximumPlayers = input.MaximumPlayers,
		RosterUserIds = roster, Roster = rosterEntries,
		Groups = groups, Players = players, State = "Prepared",
		RecordRevision = 1, CreatedAt = input.CreatedAt, UpdatedAt = input.CreatedAt,
	}, nil
end

function CompositeMatchTransfer.Validate(record: any, expectedMatchId: string?, expectedPrivateServerId: string?)
	if typeof(record) ~= "table" or record.Version ~= 2
		or record.Schema ~= "CompositeMatchTransfer"
		or not textValue(record.MatchId, 48)
		or (expectedMatchId ~= nil and record.MatchId ~= expectedMatchId)
		or not textValue(record.AllocationId, 128)
		or not textValue(record.ReservationId, 96)
		or not integer(record.PlaceId) or record.PlaceId <= 0
		or not textValue(record.ReservedServerId, 128)
		or (expectedPrivateServerId ~= nil and record.ReservedServerId ~= expectedPrivateServerId)
		or not textValue(record.MapId, 64)
		or record.MaximumPlayers ~= 12
		or not integer(record.RecordRevision) or record.RecordRevision < 1
		or not MATCH_STATES[record.State]
		or not integer(record.CreatedAt) or not integer(record.UpdatedAt)
		or typeof(record.RosterUserIds) ~= "table"
		or typeof(record.Roster) ~= "table" or typeof(record.Players) ~= "table" then
		return false, "InvalidCompositeRecord"
	end
	local indexed, reason = indexGroups(record.Groups, record.MapId, record.ReservationId)
	if indexed == nil then return false, reason end
	local roster = indexed.RosterUserIds
	if #roster < 2 or #roster > record.MaximumPlayers
		or #record.RosterUserIds ~= #roster or #record.Roster ~= #roster then
		return false, "RosterMismatch"
	end
	local playerCount = 0
	for _ in pairs(record.Players) do playerCount += 1 end
	if playerCount ~= #roster then return false, "RosterMismatch" end
	local memberByUserId = {}
	for _, group in ipairs(record.Groups) do
		for _, member in ipairs(group.Members) do memberByUserId[member.UserId] = member end
	end
	for index, userId in ipairs(roster) do
		local entry = record.Roster[index]
		local player = record.Players[tostring(userId)]
		local sourceMember = memberByUserId[userId]
		if record.RosterUserIds[index] ~= userId
			or typeof(entry) ~= "table" or entry.UserId ~= userId
			or entry.GroupId ~= indexed.UserToGroup[userId]
			or entry.GroupKind ~= indexed.GroupById[entry.GroupId].GroupKind
			or entry.GroupGeneration ~= indexed.GroupById[entry.GroupId].GroupGeneration
			or entry.RoleEligibility ~= indexed.GroupById[entry.GroupId].RoleEligibility
			or sourceMember == nil or entry.JoinOrder ~= sourceMember.JoinOrder or entry.JoinedAt ~= sourceMember.JoinedAt
			or not integer(entry.JoinOrder) or entry.JoinOrder < 1
			or not integer(entry.JoinedAt) or entry.JoinedAt <= 0
			or typeof(player) ~= "table" or player.UserId ~= userId
			or player.GroupId ~= indexed.UserToGroup[userId]
			or player.GroupKind ~= entry.GroupKind
			or player.GroupGeneration ~= entry.GroupGeneration
			or player.RoleEligibility ~= entry.RoleEligibility
			or not PLAYER_STATES[player.State]
			or not integer(player.RetryAttempts) or player.RetryAttempts < 0
			or (player.State ~= "Pending" and not textValue(player.PlayerTransferAttemptId, 128)) then
			return false, "RosterMismatch"
		end
	end
	for _, group in ipairs(record.Groups) do
		if not GROUP_STATES[group.State] then return false, "InvalidGroupState" end
		if group.State == "Pending" and group.LaunchAttemptId ~= nil then return false, "InvalidGroupAttempt" end
		if group.State ~= "Pending" and not textValue(group.LaunchAttemptId, 128) then return false, "InvalidGroupAttempt" end
	end
	return true, nil
end

function CompositeMatchTransfer.ClaimGroup(record: any, groupId: string, sourceJobId: string, launchAttemptId: string, transferAttemptIds: {[string]: string}, now: number)
	local valid, reason = CompositeMatchTransfer.Validate(record)
	if not valid then return false, nil, reason end
	if not textValue(groupId, 64) or not textValue(sourceJobId, 128)
		or not textValue(launchAttemptId, 128) or typeof(transferAttemptIds) ~= "table"
		or not integer(now) then
		return false, nil, "InvalidClaim"
	end
	local nextRecord = copyRecord(record)
	for _, group in ipairs(nextRecord.Groups) do
		if group.GroupId == groupId then
			if group.SourceJobId ~= sourceJobId then return false, nil, "SourceServerMismatch" end
			if group.State == "Claimed" and group.LaunchAttemptId == launchAttemptId then
				for _, userId in ipairs(group.UserIds) do
					local key = tostring(userId)
					if record.Players[key].PlayerTransferAttemptId ~= transferAttemptIds[key] then
						return false, nil, "ClaimPayloadConflict"
					end
				end
				return true, record, "AlreadyApplied"
			end
			if group.State ~= "Pending" then return false, nil, "GroupAlreadyDispatched" end
			for _, userId in ipairs(group.UserIds) do
				local key = tostring(userId)
				local attemptId = transferAttemptIds[key]
				if not textValue(attemptId, 128) then return false, nil, "MissingPlayerTransferAttemptId" end
				local player = nextRecord.Players[key]
				if player.State == "ArrivalVerified" then return false, nil, "GroupAlreadyArrived" end
				player.State = "TransferClaimed"
				player.PlayerTransferAttemptId = attemptId
			end
			group.State = "Claimed"
			group.LaunchAttemptId = launchAttemptId
			group.UpdatedAt = now
			nextRecord.State = deriveMatchState(nextRecord)
			nextRecord.RecordRevision += 1
			nextRecord.UpdatedAt = now
			return true, nextRecord, nil
		end
	end
	return false, nil, "GroupNotFound"
end

function CompositeMatchTransfer.MarkGroupLaunched(record: any, groupId: string, launchAttemptId: string, transferAttemptIds: {[string]: string}, now: number)
	local valid, reason = CompositeMatchTransfer.Validate(record)
	if not valid then return false, nil, reason end
	if not textValue(launchAttemptId, 128) or typeof(transferAttemptIds) ~= "table" or not integer(now) then
		return false, nil, "InvalidLaunch"
	end
	local nextRecord = copyRecord(record)
	for _, group in ipairs(nextRecord.Groups) do
		if group.GroupId == groupId then
			if group.State == "Launched" and group.LaunchAttemptId == launchAttemptId then
				for _, userId in ipairs(group.UserIds) do
					local key = tostring(userId)
					if record.Players[key].PlayerTransferAttemptId ~= transferAttemptIds[key] then
						return false, nil, "LaunchPayloadConflict"
					end
				end
				return true, record, "AlreadyApplied"
			end
			if group.State ~= "Claimed" or group.LaunchAttemptId ~= launchAttemptId then
				return false, nil, "LaunchAttemptConflict"
			end
			for _, userId in ipairs(group.UserIds) do
				local key = tostring(userId)
				local attemptId = transferAttemptIds[key]
				if not textValue(attemptId, 128) then return false, nil, "MissingPlayerTransferAttemptId" end
				local player = nextRecord.Players[key]
				if player.PlayerTransferAttemptId ~= attemptId then
					return false, nil, "PlayerAttemptConflict"
				end
			end
			group.State = "Launched"
			group.UpdatedAt = now
			nextRecord.State = deriveMatchState(nextRecord)
			nextRecord.RecordRevision += 1
			nextRecord.UpdatedAt = now
			return true, nextRecord, nil
		end
	end
	return false, nil, "GroupNotFound"
end

function CompositeMatchTransfer.MarkLaunchUnknown(record: any, groupId: string, launchAttemptId: string, now: number)
	local valid, reason = CompositeMatchTransfer.Validate(record)
	if not valid then return false, nil, reason end
	if not integer(now) then return false, nil, "InvalidTimestamp" end
	local nextRecord = copyRecord(record)
	for _, group in ipairs(nextRecord.Groups) do
		if group.GroupId == groupId then
			if group.State == "LaunchUnknown" and group.LaunchAttemptId == launchAttemptId then
				return true, record, "AlreadyApplied"
			end
			if group.LaunchAttemptId ~= launchAttemptId
				or (group.State ~= "Claimed" and group.State ~= "Launched") then
				return false, nil, "LaunchAttemptConflict"
			end
			local allGroupArrived = true
			for _, userId in ipairs(group.UserIds) do
				local player = nextRecord.Players[tostring(userId)]
				if player.State ~= "ArrivalVerified" then
					allGroupArrived = false
					if player.State ~= "FailedDefinitive" then player.State = "LaunchUnknown" end
				end
			end
			group.State = if allGroupArrived then "Completed" else "LaunchUnknown"
			group.UpdatedAt = now
			nextRecord.State = "LaunchUnknown"
			nextRecord.RecordRevision += 1
			nextRecord.UpdatedAt = now
			return true, nextRecord, nil
		end
	end
	return false, nil, "GroupNotFound"
end

function CompositeMatchTransfer.RecordArrival(record: any, matchId: string, groupId: string, userId: number, privateServerId: string, transferAttemptId: string, now: number)
	local valid, reason = CompositeMatchTransfer.Validate(record, matchId, privateServerId)
	if not valid then return false, nil, reason end
	if not textValue(groupId, 64) or not integer(userId) or userId <= 0
		or not textValue(transferAttemptId, 128) or not integer(now) then
		return false, nil, "InvalidArrival"
	end
	local nextRecord = copyRecord(record)
	local player = nextRecord.Players[tostring(userId)]
	if player == nil or player.GroupId ~= groupId then return false, nil, "RosterMismatch" end
	if player.State == "ArrivalVerified" then
		if player.PlayerTransferAttemptId == transferAttemptId then return true, record, "AlreadyApplied" end
		return false, nil, "ArrivalAttemptConflict"
	end
	if player.State == "FailedDefinitive" then return false, nil, "AttemptAlreadyFailed" end
	if player.PlayerTransferAttemptId ~= transferAttemptId then return false, nil, "StaleTransferAttempt" end
	player.State = "ArrivalVerified"
	player.ArrivalAt = now
	for _, group in ipairs(nextRecord.Groups) do
		if group.GroupId == groupId then
			local allGroupArrived = true
			for _, groupUserId in ipairs(group.UserIds) do
				if nextRecord.Players[tostring(groupUserId)].State ~= "ArrivalVerified" then
					allGroupArrived = false
					break
				end
			end
			if allGroupArrived then group.State = "Completed" end
			break
		end
	end
	local allArrived = true
	for _, rosterUserId in ipairs(nextRecord.RosterUserIds) do
		if nextRecord.Players[tostring(rosterUserId)].State ~= "ArrivalVerified" then
			allArrived = false
			break
		end
	end
	if allArrived then
		for _, group in ipairs(nextRecord.Groups) do group.State = "Completed" end
	end
	nextRecord.State = deriveMatchState(nextRecord)
	nextRecord.RecordRevision += 1
	nextRecord.UpdatedAt = now
	return true, nextRecord, nil
end

function CompositeMatchTransfer.RecordDefinitiveFailure(record: any, groupId: string, userId: number, transferAttemptId: string, now: number)
	local valid, reason = CompositeMatchTransfer.Validate(record)
	if not valid then return false, nil, reason end
	if not textValue(groupId, 64) or not integer(userId) or userId <= 0
		or not textValue(transferAttemptId, 128) or not integer(now) then
		return false, nil, "InvalidFailure"
	end
	local nextRecord = copyRecord(record)
	local player = nextRecord.Players[tostring(userId)]
	if player == nil or player.GroupId ~= groupId then return false, nil, "RosterMismatch" end
	if player.State == "ArrivalVerified" then return true, record, "ArrivalWins" end
	if player.PlayerTransferAttemptId ~= transferAttemptId then return false, nil, "StaleTransferAttempt" end
	if player.State == "FailedDefinitive" then return true, record, "AlreadyApplied" end
	player.State = "FailedDefinitive"
	nextRecord.State = deriveMatchState(nextRecord)
	nextRecord.RecordRevision += 1
	nextRecord.UpdatedAt = now
	return true, nextRecord, nil
end

function CompositeMatchTransfer.ToAdmissionSnapshot(record: any, privateServerId: string)
	local valid, reason = CompositeMatchTransfer.Validate(record, nil, privateServerId)
	if not valid then return nil, reason end
	if record.State ~= "Completed" then return nil, "RosterNotComplete" end
	return {
		MatchId = record.MatchId, MapId = record.MapId, PlaceId = record.PlaceId,
		RosterUserIds = copyArray(record.RosterUserIds), Roster = copyArray(record.Roster),
		Groups = (function()
			local groups = {}
			for _, group in ipairs(record.Groups) do
				table.insert(groups, {
					GroupId = group.GroupId,
					GroupKind = group.GroupKind,
					GroupGeneration = group.GroupGeneration,
					RoleEligibility = group.RoleEligibility,
					LobbyId = group.LobbyId,
					MapId = group.MapId,
					UserIds = copyArray(group.UserIds),
				})
			end
			return groups
		end)(),
	}, nil
end

return table.freeze(CompositeMatchTransfer)
