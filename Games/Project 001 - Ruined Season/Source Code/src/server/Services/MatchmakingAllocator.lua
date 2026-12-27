--!strict
-- RUINED_SEASON | MatchmakingAllocator
-- Pure group-aware roster planner. No reservations, transfers, role assignment,
-- persistence, or player mutation occurs in this module.

local MatchmakingAllocator = {}

local function isInteger(value: any): boolean
	return typeof(value) == "number"
		and value == value
		and value ~= math.huge
		and value ~= -math.huge
		and value % 1 == 0
end

local function copyArray(source: {any}): {any}
	local result = {}
	for _, value in ipairs(source) do table.insert(result, value) end
	return result
end

local function copyGroup(group: any): any
	return { GroupId = group.GroupId, QueuedAt = group.QueuedAt, UserIds = copyArray(group.UserIds) }
end

local function groupAgeOrder(a: any, b: any): boolean
	if a.QueuedAt ~= b.QueuedAt then return a.QueuedAt < b.QueuedAt end
	return a.GroupId < b.GroupId
end

local function groupPackOrder(a: any, b: any): boolean
	if #a.UserIds ~= #b.UserIds then return #a.UserIds > #b.UserIds end
	return groupAgeOrder(a, b)
end

local function matchFitOrder(a: any, b: any): boolean
	if a.RemainingAfter ~= b.RemainingAfter then
		return a.RemainingAfter < b.RemainingAfter
	end
	return a.MatchId < b.MatchId
end

local function validateGroups(groups: any, seenUsers: {[number]: boolean}, seenGroups: {[string]: boolean})
	if typeof(groups) ~= "table" then return false, "InvalidGroups" end
	local copied = {}

	for _, group in ipairs(groups) do
		if typeof(group) ~= "table"
			or typeof(group.GroupId) ~= "string"
			or group.GroupId == ""
			or not isInteger(group.QueuedAt)
			or typeof(group.UserIds) ~= "table"
			or #group.UserIds < 1 then
			return false, "InvalidGroup"
		end
		if seenGroups[group.GroupId] then return false, "DuplicateGroupId" end
		seenGroups[group.GroupId] = true

		local localSeen = {}
		local userIds = copyArray(group.UserIds)
		for _, userId in ipairs(userIds) do
			if not isInteger(userId) or userId <= 0 then return false, "InvalidUserId" end
			if localSeen[userId] or seenUsers[userId] then return false, "DuplicateUserId" end
			localSeen[userId] = true
			seenUsers[userId] = true
		end
		table.sort(userIds)
		table.insert(copied, {
			GroupId = group.GroupId,
			QueuedAt = group.QueuedAt,
			UserIds = userIds,
		})
	end
	return true, copied
end

local function validateOpenMatches(
	openMatches: any,
	maximumPlayers: number,
	seenUsers: {[number]: boolean},
	seenGroups: {[string]: boolean}
)
	if typeof(openMatches) ~= "table" then return false, "InvalidOpenMatches" end
	local seenMatches = {}
	local copied = {}

	for _, match in ipairs(openMatches) do
		if typeof(match) ~= "table"
			or typeof(match.MatchId) ~= "string"
			or match.MatchId == ""
			or match.State ~= "Forming"
			or not isInteger(match.Capacity)
			or match.Capacity < 2
			or match.Capacity > maximumPlayers
			or typeof(match.Groups) ~= "table" then
			return false, "InvalidOpenMatch"
		end
		if seenMatches[match.MatchId] then return false, "DuplicateMatchId" end
		seenMatches[match.MatchId] = true

		local groups = {}
		local roster = {}
		for _, group in ipairs(match.Groups) do
			if typeof(group) ~= "table"
				or typeof(group.GroupId) ~= "string"
				or group.GroupId == ""
				or typeof(group.UserIds) ~= "table"
				or #group.UserIds < 1 then
				return false, "InvalidOpenMatch"
			end
			if seenGroups[group.GroupId] then return false, "DuplicateGroupId" end
			seenGroups[group.GroupId] = true

			local userIds = copyArray(group.UserIds)
			for _, userId in ipairs(userIds) do
				if not isInteger(userId) or userId <= 0 then return false, "InvalidUserId" end
				if seenUsers[userId] then return false, "DuplicateUserId" end
				seenUsers[userId] = true
				table.insert(roster, userId)
			end
			table.sort(userIds)
			table.insert(groups, { GroupId = group.GroupId, UserIds = userIds })
		end
		if #roster > match.Capacity then return false, "OpenMatchOverCapacity" end
		table.sort(roster)
		table.sort(groups, function(a, b) return a.GroupId < b.GroupId end)
		table.insert(copied, {
			MatchId = match.MatchId,
			Capacity = match.Capacity,
			Groups = groups,
			UserIds = roster,
		})
	end
	return true, copied
end

function MatchmakingAllocator.Plan(groups: any, openMatches: any, maximumPlayers: number)
	if not isInteger(maximumPlayers) or maximumPlayers < 2 then
		return false, nil, "InvalidMaximumPlayers"
	end

	local seenUsers = {}
	local seenGroups = {}
	local groupsOk, queuedGroupsOrReason = validateGroups(groups, seenUsers, seenGroups)
	if not groupsOk then return false, nil, queuedGroupsOrReason end
	local matchesOk, openMatchesOrReason = validateOpenMatches(
		openMatches,
		maximumPlayers,
		seenUsers,
		seenGroups
	)
	if not matchesOk then return false, nil, openMatchesOrReason end

	local queuedGroups = queuedGroupsOrReason
	local open = openMatchesOrReason
	local plan = {
		ExistingMatchAssignments = {},
		NewMatchPlans = {},
		DeferredGroups = {},
	}

	local eligible = {}
	for _, group in ipairs(queuedGroups) do
		if #group.UserIds > maximumPlayers then
			table.insert(plan.DeferredGroups, {
				GroupId = group.GroupId,
				QueuedAt = group.QueuedAt,
				Reason = "GroupExceedsConfiguredMatchMaximum",
				UserIds = copyArray(group.UserIds),
			})
		else
			table.insert(eligible, group)
		end
	end

	-- Existing Forming matches are filled first. Queue age breaks group ties;
	-- best-fit chooses the compatible match with the least residual capacity.
	table.sort(eligible, groupAgeOrder)
	local placed = {}
	local addedGroupsByMatch = {}
	for _, group in ipairs(eligible) do
		local candidates = {}
		for _, match in ipairs(open) do
			local remainingAfter = match.Capacity - #match.UserIds - #group.UserIds
			if remainingAfter >= 0 then
				table.insert(candidates, {
					Match = match,
					MatchId = match.MatchId,
					RemainingAfter = remainingAfter,
				})
			end
		end
		table.sort(candidates, matchFitOrder)

		local chosen = candidates[1]
		if chosen ~= nil then
			local match = chosen.Match
			for _, userId in ipairs(group.UserIds) do table.insert(match.UserIds, userId) end
			table.insert(match.Groups, copyGroup(group))
			table.sort(match.UserIds)
			table.sort(match.Groups, function(a, b) return a.GroupId < b.GroupId end)
			placed[group.GroupId] = true
			addedGroupsByMatch[match.MatchId] = addedGroupsByMatch[match.MatchId] or {}
			table.insert(addedGroupsByMatch[match.MatchId], copyGroup(group))
		end
	end

	table.sort(open, function(a, b) return a.MatchId < b.MatchId end)
	for _, match in ipairs(open) do
		local addedGroups = addedGroupsByMatch[match.MatchId]
		if addedGroups ~= nil then
			table.sort(addedGroups, function(a, b) return a.GroupId < b.GroupId end)
			local addedUserIds = {}
			for _, group in ipairs(addedGroups) do
				for _, userId in ipairs(group.UserIds) do table.insert(addedUserIds, userId) end
			end
			table.sort(addedUserIds)
			table.insert(plan.ExistingMatchAssignments, {
				MatchId = match.MatchId,
				AddedGroups = addedGroups,
				FinalGroups = match.Groups,
				AddedUserIds = addedUserIds,
				FinalUserIds = copyArray(match.UserIds),
			})
		end
	end

	-- Remaining groups are packed whole into new match plans.
	local overflow = {}
	for _, group in ipairs(eligible) do
		if not placed[group.GroupId] then table.insert(overflow, group) end
	end
	table.sort(overflow, groupPackOrder)

	for _, group in ipairs(overflow) do
		local chosen = nil
		for _, newMatch in ipairs(plan.NewMatchPlans) do
			if #newMatch.UserIds + #group.UserIds <= maximumPlayers then
				chosen = newMatch
				break
			end
		end
		if chosen == nil then
			chosen = { Groups = {}, GroupIds = {}, UserIds = {} }
			table.insert(plan.NewMatchPlans, chosen)
		end
		table.insert(chosen.Groups, copyGroup(group))
		table.insert(chosen.GroupIds, group.GroupId)
		for _, userId in ipairs(group.UserIds) do table.insert(chosen.UserIds, userId) end
	end

	for _, newMatch in ipairs(plan.NewMatchPlans) do
		table.sort(newMatch.GroupIds)
		table.sort(newMatch.UserIds)
		table.sort(newMatch.Groups, function(a, b) return a.GroupId < b.GroupId end)
	end
	table.sort(plan.DeferredGroups, function(a, b) return a.GroupId < b.GroupId end)

	return true, plan, nil
end

return MatchmakingAllocator
