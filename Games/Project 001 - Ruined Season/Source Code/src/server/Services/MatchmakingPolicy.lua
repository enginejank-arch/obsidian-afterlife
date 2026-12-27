--!strict
-- RUINED_SEASON | MatchmakingPolicy
-- Pure deterministic whole-group roster packing for OD-060/065/066.
-- This module does not own roles, lobby locks, reservations or transfers.

local MapCatalog = require(script.Parent:WaitForChild("MapCatalog"))

local Policy = {}

local function isInteger(value: any): boolean
	return typeof(value) == "number" and value == value and value ~= math.huge
		and value ~= -math.huge and value % 1 == 0
end

local function copyGroup(group: any)
	if typeof(group) ~= "table" or typeof(group.GroupId) ~= "string" or group.GroupId == ""
		or not MapCatalog.IsKnown(group.MapId) or not isInteger(group.QueuedAt) or group.QueuedAt <= 0
		or typeof(group.Members) ~= "table" or #group.Members < 1 or #group.Members > 24 then
		return nil
	end
	local members, seen = {}, {}
	for _, member in ipairs(group.Members) do
		if typeof(member) ~= "table" or not isInteger(member.UserId) or member.UserId <= 0
			or not isInteger(member.JoinOrder) or member.JoinOrder < 1
			or not isInteger(member.JoinedAt) or member.JoinedAt <= 0 or seen[member.UserId] then
			return nil
		end
		seen[member.UserId] = true
		table.insert(members, {
			UserId = member.UserId,
			JoinOrder = member.JoinOrder,
			JoinedAt = member.JoinedAt,
		})
	end
	table.sort(members, function(a, b)
		if a.JoinOrder == b.JoinOrder then return a.UserId < b.UserId end
		return a.JoinOrder < b.JoinOrder
	end)
	for index, member in ipairs(members) do
		if member.JoinOrder ~= index then return nil end
	end
	local result = table.clone(group)
	result.Members = members
	return result
end

function Policy.BuildRoster(groups: {any}, mapId: string, now: number, config: any)
	if typeof(groups) ~= "table" or not MapCatalog.IsKnown(mapId) or not isInteger(now)
		or typeof(config) ~= "table" or config.MinimumPlayers ~= 2
		or config.MaximumPlayers ~= 12 or config.PreferredPlayers ~= 12
		or config.MatchmakingFillSeconds ~= 30 then
		return false, nil, "InvalidMatchmakingInput"
	end

	local normalized, seenGroups, seenUsers = {}, {}, {}
	for _, source in ipairs(groups) do
		local group = copyGroup(source)
		if group == nil then return false, nil, "InvalidQueueGroup" end
		if seenGroups[group.GroupId] then return false, nil, "DuplicateGroupId" end
		seenGroups[group.GroupId] = true
		for _, member in ipairs(group.Members) do
			if seenUsers[member.UserId] then return false, nil, "DuplicateQueuedUser" end
			seenUsers[member.UserId] = true
		end
		if group.MapId == mapId then table.insert(normalized, group) end
	end

	table.sort(normalized, function(a, b)
		if a.QueuedAt == b.QueuedAt then return a.GroupId < b.GroupId end
		return a.QueuedAt < b.QueuedAt
	end)

	local cohortStartedAt = nil
	for _, group in ipairs(normalized) do
		if #group.Members <= config.MaximumPlayers then
			cohortStartedAt = if cohortStartedAt == nil then group.QueuedAt else math.min(cohortStartedAt, group.QueuedAt)
		end
	end

	local selected, roster, selectedIds = {}, {}, {}
	for _, group in ipairs(normalized) do
		local size = #group.Members
		-- Oversized groups remain whole and deferred. They never block smaller
		-- compatible groups from filling an otherwise valid match.
		if size <= config.MaximumPlayers and #roster + size <= config.MaximumPlayers then
			table.insert(selected, {
				GroupId = group.GroupId,
				LobbyId = group.LobbyId,
				LobbyRevision = group.LobbyRevision,
				MapId = group.MapId,
				SourcePlaceId = group.SourcePlaceId,
				SourceJobId = group.SourceJobId,
				QueuedAt = group.QueuedAt,
				Members = group.Members,
			})
			selectedIds[group.GroupId] = true
			for _, member in ipairs(group.Members) do
				table.insert(roster, {
					UserId = member.UserId,
					GroupId = group.GroupId,
					JoinOrder = member.JoinOrder,
					JoinedAt = member.JoinedAt,
				})
			end
		end
		if #roster == config.MaximumPlayers then break end
	end

	local elapsed = if cohortStartedAt == nil then 0 else math.max(0, now - cohortStartedAt)
	local expired = cohortStartedAt ~= nil and elapsed >= config.MatchmakingFillSeconds
	local full = #roster == config.MaximumPlayers
	local launch = full or (expired and #roster >= config.MinimumPlayers)
	local deferred = {}
	for _, group in ipairs(normalized) do
		if not selectedIds[group.GroupId] then table.insert(deferred, group.GroupId) end
	end

	return true, {
		MapId = mapId,
		CohortStartedAt = cohortStartedAt,
		QueueElapsedSeconds = elapsed,
		WindowExpired = expired,
		SelectedGroups = selected,
		Roster = roster,
		RosterSize = #roster,
		DeferredGroupIds = deferred,
		Launch = launch,
		LaunchMode = if full then "Full" elseif launch then "Underfilled" elseif expired then "InsufficientPlayers" else "Waiting",
	}, nil
end

return table.freeze(Policy)
