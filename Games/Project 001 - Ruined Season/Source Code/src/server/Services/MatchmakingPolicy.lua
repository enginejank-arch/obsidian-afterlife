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
	local members, seenUsers, seenOrders = {}, {}, {}
	for _, member in ipairs(group.Members) do
		if typeof(member) ~= "table" or not isInteger(member.UserId) or member.UserId <= 0
			or not isInteger(member.JoinOrder) or member.JoinOrder < 1
			or not isInteger(member.JoinedAt) or member.JoinedAt <= 0
			or seenUsers[member.UserId] or seenOrders[member.JoinOrder] then
			return nil
		end
		seenUsers[member.UserId] = true
		seenOrders[member.JoinOrder] = true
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

	-- Bounded subset-sum best-fit: maximize the number of players up to 12,
	-- then break equal-capacity ties by oldest queued group and stable GroupId.
	-- The 12-slot state space is intentionally small and deterministic.
	local bestBySize = { [0] = { Groups = {}, Indices = {} } }
	for index, group in ipairs(normalized) do
		local size = #group.Members
		if size <= config.MaximumPlayers then
			for total = config.MaximumPlayers - size, 0, -1 do
				local previous = bestBySize[total]
				if previous ~= nil then
					local candidateGroups = table.clone(previous.Groups)
					local candidateIndices = table.clone(previous.Indices)
					table.insert(candidateGroups, group)
					table.insert(candidateIndices, index)
					local newTotal = total + size
					local current = bestBySize[newTotal]
					local prefer = current == nil
					if current ~= nil then
						for position, candidateIndex in ipairs(candidateIndices) do
							local currentIndex = current.Indices[position]
							if candidateIndex ~= currentIndex then
								prefer = candidateIndex < currentIndex
								break
							end
						end
					end
					if prefer then
						bestBySize[newTotal] = { Groups = candidateGroups, Indices = candidateIndices }
					end
				end
			end
		end
	end

	local bestSize = 0
	for size = config.MaximumPlayers, 1, -1 do
		if bestBySize[size] ~= nil then bestSize = size break end
	end
	local selected, roster, selectedIds = {}, {}, {}
	local best = bestBySize[bestSize]
	if best ~= nil then
		for _, group in ipairs(best.Groups) do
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
