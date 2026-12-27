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
	for _, value in ipairs(source) do
		table.insert(result, value)
	end
	return result
end

local function copyGroup(group: any): any
	return {
		GroupId = group.GroupId,
		QueuedAt = group.QueuedAt,
		UserIds = copyArray(group.UserIds),
	}
end

local function groupAgeOrder(a: any, b: any): boolean
	if a.QueuedAt ~= b.QueuedAt then
		return a.QueuedAt < b.QueuedAt
	end
	return a.GroupId < b.GroupId
end

local function groupPackOrder(a: any, b: any): boolean
	if #a.UserIds ~= #b.UserIds then
		return #a.UserIds > #b.UserIds
	end
	return groupAgeOrder(a, b)
end

local function matchFitOrder(a: any, b: any): boolean
	if a.RemainingAfter ~= b.RemainingAfter then
		return a.RemainingAfter < b.RemainingAfter
	end
	return a.MatchId < b.MatchId
end

local function validateGroups(groups: any, seenUsers: {[number]: boolean})
	if typeof(groups) ~= "table" then return false, "InvalidGroups" end
	local seenGroups = {}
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
		for _, userId in ipairs(group.UserIds) do
			if not isInteger(userId) or userId <= 0 then return false, "InvalidUserId" end
			if localSeen[userId] or seenUsers[userId] then return false, "DuplicateUserId" end
			localSeen[userId] = true
			seenUsers[userId] = true
		end
		table.insert(copied, copyGroup(group))
	end
	return true, copied
end

local function validateOpenMatches(openMatches: any, maximumPlayers: number, seenUsers: {[number]: boolean})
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
			or typeof(match.UserIds) ~= "table" then
			return false, "InvalidOpenMatch"
		end
		if seenMatches[match.MatchId] then return false, "DuplicateMatchId" end
		seenMatches[match.MatchId] = true
		if #match.UserIds > match.Capacity then return false, "OpenMatchOverCapacity" end

		local roster = {}
		for _, userId in ipairs(match.UserIds) do
			if not isInteger(userId) or userId <= 0 then return false, "InvalidUserId" end
			if seenUsers[userId] then return false, "DuplicateUserId" end
			seenUsers[userId] = true
			table.insert(roster, userId)
		end
		table.insert(copied, {
			MatchId = match.MatchId,
			Capacity = match.Capacity,
			UserIds = roster,
			GroupIds = {},
		})
	end
	return true, copied
end

function MatchmakingAllocator.Plan(groups: any, openMatches: any, maximumPlayers: number)
	if not isInteger(maximumPlayers) or maximumPlayers < 2 then
		return false, nil, "InvalidMaximumPlayers"
	end

	local seenUsers = {}
	local groupsOk, copiedGroupsOrReason = validateGroups(groups, seenUsers)
	if not groupsOk then return false, nil, copiedGroupsOrReason end
	local matchesOk, copiedMatchesOrReason = validateOpenMatches(openMatches, maximumPlayers, seenUsers)
	if not matchesOk then return false, nil, copiedMatchesOrReason end

	local queuedGroups = copiedGroupsOrReason
	local open = copiedMatchesOrReason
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
				Reason = "GroupExceedsConfiguredMatchMaximum",
				UserIds = copyArray(group.UserIds),
			})
		else
			table.insert(eligible, group)
		end
	end

	-- First pass: oldest groups get first access to compatible existing matches.
	table.sort(eligible, groupAgeOrder)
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
			for _, userId in ipairs(group.UserIds) do
				table.insert(match.UserIds, userId)
			end
			table.insert(match.GroupIds, group.GroupId)
		end
	end

	-- Emit existing-match changes in deterministic MatchId order.
	table.sort(open, function(a, b) return a.MatchId < b.MatchId end)
	for _, match in ipairs(open) do
		if #match.GroupIds > 0 then
			table.insert(plan.ExistingMatchAssignments, {
				MatchId = match.MatchId,
				GroupIds = copyArray(match.GroupIds),
				AddedUserIds = {},
				FinalUserIds = copyArray(match.UserIds),
			})
			local added = plan.ExistingMatchAssignments[#plan.ExistingMatchAssignments].AddedUserIds
			local originalSeen = {}
			for _, assignment in ipairs(plan.ExistingMatchAssignments) do
				if assignment.MatchId == match.MatchId then
					for _, userId in ipairs(assignment.FinalUserIds) do originalSeen[userId] = true end
				end
			end
			-- AddedUserIds is reconstructed from the original input below by group membership.
			for _, group in ipairs(eligible) do
				for _, userId in ipairs(group.UserIds) do
					for _, finalUserId in ipairs(match.UserIds) do
						if userId == finalUserId then table.insert(added, userId) break end
					end
				end
			end
		end
	end

	-- Groups not placed into an existing match are packed whole into new matches.
	local placed = {}
	for _, match in ipairs(open) do
		for _, groupId in ipairs(match.GroupIds) do placed[groupId] = true end
	end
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
			chosen = { GroupIds = {}, UserIds = {} }
			table.insert(plan.NewMatchPlans, chosen)
		end
		table.insert(chosen.GroupIds, group.GroupId)
		for _, userId in ipairs(group.UserIds) do table.insert(chosen.UserIds, userId) end
	end

	return true, plan, nil
end

return MatchmakingAllocator
