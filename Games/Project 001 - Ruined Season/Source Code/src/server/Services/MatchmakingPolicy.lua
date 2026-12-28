--!strict
-- RUINED SEASON | MatchmakingPolicy
-- Pure deterministic whole-party roster packing for OD-060/065/066/067/070.
-- Party/group identity is an atomic allocation unit, not a Threat-role exclusion. Every
-- member of an admitted group remains eligible for the single Threat role.

local MapCatalog = require(script.Parent:WaitForChild("MapCatalog"))
local Policy = {}

local function isInteger(value: any): boolean
	return typeof(value) == "number" and value == value and value ~= math.huge
		and value ~= -math.huge and value % 1 == 0
end

local function validId(value: any): boolean
	return typeof(value) == "string" and #value > 0 and #value <= 96
		and string.match(value, "^[%w_%-]+$") ~= nil
end

local function copyGroup(group: any)
	if typeof(group) ~= "table" or not validId(group.GroupId) or not validId(group.LobbyId)
		or not MapCatalog.IsKnown(group.MapId) or not isInteger(group.LobbyRevision) or group.LobbyRevision < 1
		or not isInteger(group.GroupRevision) or group.GroupRevision < 1
		or not isInteger(group.GroupGeneration) or group.GroupGeneration < 1
		or (group.GroupKind ~= "Party" and group.GroupKind ~= "Solo")
		or (group.RoleEligibility ~= "SurvivorOnly" and group.RoleEligibility ~= "ControllerOrSurvivor")
		or not isInteger(group.QueuedAt) or group.QueuedAt <= 0
		or not isInteger(group.SourcePlaceId) or group.SourcePlaceId <= 0 or not validId(group.SourceJobId)
		or typeof(group.Members) ~= "table" then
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
	if group.GroupKind == "Party" then
		if #members < 2 or #members > 3
			or (group.RoleEligibility ~= "SurvivorOnly" and group.RoleEligibility ~= "ControllerOrSurvivor") then return nil end
	else
		if #members ~= 1 or group.RoleEligibility ~= "ControllerOrSurvivor" then return nil end
	end
	local result = table.clone(group)
	-- Normalize legacy SurvivorOnly party queue snapshots. OD-070 supersedes
	-- the role restriction; atomic group admission remains unchanged.
	result.RoleEligibility = "ControllerOrSurvivor"
	result.Members = members
	return result
end

local function lexicographicallyOlder(candidate: {number}, current: {number}): boolean
	for position, candidateIndex in ipairs(candidate) do
		local currentIndex = current[position]
		if currentIndex == nil then return false end
		if candidateIndex ~= currentIndex then return candidateIndex < currentIndex end
	end
	return false
end

function Policy.BuildRoster(groups: {any}, mapId: string, now: number, config: any)
	if typeof(groups) ~= "table" or not MapCatalog.IsKnown(mapId) or not isInteger(now)
		or typeof(config) ~= "table" or config.MatchMinimumPlayers ~= 2
		or config.MatchMaximumPlayers ~= 12 or config.PreferredPlayers ~= 12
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
		if #group.Members <= config.MatchMaximumPlayers then
			cohortStartedAt = if cohortStartedAt == nil then group.QueuedAt else math.min(cohortStartedAt, group.QueuedAt)
		end
	end

	-- Subset-sum is bounded by the 12-player cap. RoleEligibility is normalized
	-- for complete groups; a party member can supply the match's Threat role.
	local bestBySize: {[number]: {[boolean]: any}} = {
		[0] = {
			[false] = { Groups = {}, Indices = {} },
		},
	}
	for index, group in ipairs(normalized) do
		local groupSize = #group.Members
		if groupSize <= config.MatchMaximumPlayers then
			for total = config.MatchMaximumPlayers - groupSize, 0, -1 do
				local states = bestBySize[total]
				if states ~= nil then
					for hasController, previous in pairs(states) do
						local nextHasController = hasController or group.RoleEligibility == "ControllerOrSurvivor"
						local candidateGroups = table.clone(previous.Groups)
						local candidateIndices = table.clone(previous.Indices)
						table.insert(candidateGroups, group)
						table.insert(candidateIndices, index)
						local nextSize = total + groupSize
						bestBySize[nextSize] = bestBySize[nextSize] or {}
						local current = bestBySize[nextSize][nextHasController]
						if current == nil or lexicographicallyOlder(candidateIndices, current.Indices) then
							bestBySize[nextSize][nextHasController] = {
								Groups = candidateGroups,
								Indices = candidateIndices,
							}
						end
					end
				end
			end
		end
	end

	local bestSize, best, bestNoControllerSize = 0, nil, 0
	for size = config.MatchMaximumPlayers, 1, -1 do
		local states = bestBySize[size]
		if states ~= nil then
			if best == nil and states[true] ~= nil then
				bestSize = size
				best = states[true]
			end
			if bestNoControllerSize == 0 and states[false] ~= nil then
				bestNoControllerSize = size
			end
		end
	end
	if bestSize < config.MatchMinimumPlayers then
		bestSize, best = 0, nil
	end

	local selected, roster, selectedIds = {}, {}, {}
	if best ~= nil then
		for _, group in ipairs(best.Groups) do
			table.insert(selected, {
				GroupId = group.GroupId,
				GroupKind = group.GroupKind,
				GroupGeneration = group.GroupGeneration,
				GroupRevision = group.GroupRevision,
				RoleEligibility = group.RoleEligibility,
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
					GroupKind = group.GroupKind,
					GroupGeneration = group.GroupGeneration,
					RoleEligibility = group.RoleEligibility,
					JoinOrder = member.JoinOrder,
					JoinedAt = member.JoinedAt,
				})
			end
		end
	end

	local elapsed = if cohortStartedAt == nil then 0 else math.max(0, now - cohortStartedAt)
	local expired = cohortStartedAt ~= nil and elapsed >= config.MatchmakingFillSeconds
	local full = #roster == config.MatchMaximumPlayers
	local launch = full or (expired and #roster >= config.MatchMinimumPlayers)
	local noController = best == nil and bestNoControllerSize >= config.MatchMinimumPlayers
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
		LaunchMode = if full then "Full"
			elseif launch then "Underfilled"
			elseif expired and noController then "NoEligibleController"
			elseif expired then "InsufficientPlayers"
			else "Waiting",
	}, nil
end

return table.freeze(Policy)
