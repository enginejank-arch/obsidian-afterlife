--!strict
-- RUINED_SEASON | PartyMatchmakingPolicy
-- Pure eligibility policy for atomic premade-party placement into public matches.
-- Queue ownership, cross-server claims, persistence and TeleportAsync remain in
-- PartyMatchmakingService / transport adapters; this module performs no I/O.

local PartyMatchmakingPolicy = {}

local MAX_PARTY_SIZE = 3
local MAX_MATCH_PLAYERS = 12

local JOINABLE_STATES = {
	Forming = true,
	Open = true,
	Preparing = true,
	Active = true,
}

local function isPositiveInteger(value: any): boolean
	return typeof(value) == "number"
		and value == value
		and value > 0
		and value % 1 == 0
		and value < math.huge
end

local function isDenseArray(value: any): boolean
	if typeof(value) ~= "table" then
		return false
	end
	local keyCount = 0
	local maxIndex = 0
	for key in pairs(value) do
		if typeof(key) ~= "number" or key < 1 or key % 1 ~= 0 then
			return false
		end
		keyCount += 1
		if key > maxIndex then
			maxIndex = key
		end
	end
	return keyCount == maxIndex
end

local function countAndValidateIds(userIds: any): (number?, {[number]: boolean}?, string?)
	if typeof(userIds) ~= "table" then
		return nil, nil, "UserIdsRequired"
	end
	if not isDenseArray(userIds) then
		return nil, nil, "InvalidUserIdsShape"
	end

	local count = 0
	local seen = {}
	for index, userId in ipairs(userIds) do
		if not isPositiveInteger(userId) then
			return nil, nil, "InvalidUserId"
		end
		if seen[userId] then
			return nil, nil, "DuplicateUserId"
		end
		seen[userId] = true
		count = index
	end

	if count == 0 then
		return nil, nil, "EmptyUserIds"
	end
	return count, seen, nil
end

function PartyMatchmakingPolicy.ValidateParty(party: any): (boolean, string?)
	if typeof(party) ~= "table" then
		return false, "PartyRequired"
	end

	local count, _, reason = countAndValidateIds(party.UserIds)
	if count == nil then
		return false, reason
	end
	if count > MAX_PARTY_SIZE then
		return false, "PartyTooLarge"
	end
	return true, nil
end

function PartyMatchmakingPolicy.GetAvailableSurvivorSlots(match: any): (number?, string?)
	if typeof(match) ~= "table" then
		return nil, "MatchRequired"
	end
	if match.Privacy ~= "Public" then
		return nil, "PublicMatchRequired"
	end
	if match.BackfillOpen ~= true then
		return nil, "BackfillClosed"
	end
	if typeof(match.State) ~= "string" or JOINABLE_STATES[match.State] ~= true then
		return nil, "MatchNotJoinable"
	end

	local count, seen, reason = countAndValidateIds(match.PlayerUserIds)
	if count == nil then
		if reason ~= "EmptyUserIds" then
			return nil, reason
		end
		count = 0
		seen = {}
	end

	local threatCount = match.ThreatCount
	if threatCount ~= 0 and threatCount ~= 1 then
		return nil, "InvalidThreatCount"
	end
	if match.State == "Active" and threatCount ~= 1 then
		return nil, "ActiveMatchRequiresThreat"
	end
	if threatCount == 1 then
		if not isPositiveInteger(match.ThreatUserId) or not seen[match.ThreatUserId] then
			return nil, "ThreatNotInRoster"
		end
	elseif match.ThreatUserId ~= nil then
		return nil, "UnexpectedThreatUser"
	end

	-- A forming match with no assigned Threat reserves one of its twelve
	-- slots for the single required controller. Premade parties are Survivor
	-- units and never consume or replace that reserved role.
	local reservedThreatSlot = if threatCount == 0 then 1 else 0
	if count + reservedThreatSlot > MAX_MATCH_PLAYERS then
		return nil, "MatchRosterExceedsCapacity"
	end
	return MAX_MATCH_PLAYERS - count - reservedThreatSlot, nil
end

function PartyMatchmakingPolicy.CanAcceptParty(match: any, party: any): (boolean, string?, number?)
	local validParty, partyReason = PartyMatchmakingPolicy.ValidateParty(party)
	if not validParty then
		return false, partyReason, nil
	end

	local availableSlots, matchReason = PartyMatchmakingPolicy.GetAvailableSurvivorSlots(match)
	if availableSlots == nil then
		return false, matchReason, nil
	end

	local partyCount, partyIds = countAndValidateIds(party.UserIds)
	if partyCount == nil or partyIds == nil then
		return false, "InvalidPartyRoster", nil
	end
	local _, matchIds = countAndValidateIds(match.PlayerUserIds)
	if matchIds == nil then
		matchIds = {}
	end
	for userId in pairs(partyIds) do
		if matchIds[userId] then
			return false, "PlayerAlreadyInMatch", nil
		end
	end

	if partyCount > availableSlots then
		return false, "PartyDoesNotFit", availableSlots
	end

	return true, nil, availableSlots - partyCount
end

function PartyMatchmakingPolicy.GetCandidatePriorityTier(match: any): number?
	if typeof(match) ~= "table" or match.Privacy ~= "Public" or match.BackfillOpen ~= true then
		return nil
	end
	if match.State == "Active" then
		return 1 -- Existing populated public match with explicitly safe backfill.
	end
	if match.State == "Forming" or match.State == "Open" or match.State == "Preparing" then
		return 2 -- Existing forming match; reserve Threat capacity as needed.
	end
	return nil
end

function PartyMatchmakingPolicy.FindFirstCompatibleMatch(matches: {any}, party: any): (any?, string?)
	if typeof(matches) ~= "table" then
		return nil, "MatchesRequired"
	end
	local validParty, reason = PartyMatchmakingPolicy.ValidateParty(party)
	if not validParty then
		return nil, reason
	end

	-- Population-first selection: search active safe-backfill matches before
	-- forming matches. Preserve provider order within each tier; do not add
	-- unapproved MMR, map, region, latency or paid-priority ranking.
	for tier = 1, 2 do
		for _, match in ipairs(matches) do
			if PartyMatchmakingPolicy.GetCandidatePriorityTier(match) == tier then
				local accepted = PartyMatchmakingPolicy.CanAcceptParty(match, party)
				if accepted then
					return match, nil
				end
			end
		end
	end
	return nil, "NoCompatiblePublicMatch"
end


function PartyMatchmakingPolicy.CanAcceptSolo(match: any, userId: any): (boolean, string?, number?)
	if not isPositiveInteger(userId) then
		return false, "InvalidUserId", nil
	end
	return PartyMatchmakingPolicy.CanAcceptParty(match, { UserIds = { userId } })
end

local function validateQueueUnit(unit: any): (boolean, string?)
	if typeof(unit) ~= "table" then
		return false, "QueueUnitRequired"
	end
	if typeof(unit.TicketId) ~= "string" or unit.TicketId == "" then
		return false, "TicketIdRequired"
	end
	if unit.RoleIntent ~= "Survivor" and unit.RoleIntent ~= "ThreatController" then
		return false, "InvalidRoleIntent"
	end

	local count, _, reason = countAndValidateIds(unit.UserIds)
	if count == nil then
		return false, reason
	end

	if unit.Kind == "Solo" then
		if count ~= 1 then
			return false, "SoloTicketMustHaveOneUser"
		end
	elseif unit.Kind == "Party" then
		if unit.RoleIntent ~= "Survivor" then
			return false, "PartyMustQueueAsSurvivors"
		end
		if count < 2 or count > MAX_PARTY_SIZE then
			return false, "InvalidPartySize"
		end
	else
		return false, "InvalidQueueUnitKind"
	end
	return true, nil
end

function PartyMatchmakingPolicy.BuildNewMatchComposition(queueUnits: {any}): (any?, string?)
	if typeof(queueUnits) ~= "table" then
		return nil, "QueueUnitsRequired"
	end
	if not isDenseArray(queueUnits) then
		return nil, "InvalidQueueUnitsShape"
	end

	local seenTickets = {}
	local seenUsers = {}
	local threatUnit = nil
	local survivorUnits = {}

	-- The caller supplies queue units in authoritative order. Select the first
	-- eligible solo Threat ticket and preserve Survivor-unit order. Extra Threat
	-- tickets remain queued; party units are never split.
	for _, unit in ipairs(queueUnits) do
		local valid, reason = validateQueueUnit(unit)
		if not valid then
			return nil, reason
		end
		if seenTickets[unit.TicketId] then
			return nil, "DuplicateTicketId"
		end
		seenTickets[unit.TicketId] = true

		for _, userId in ipairs(unit.UserIds) do
			if seenUsers[userId] then
				return nil, "DuplicateUserId"
			end
			seenUsers[userId] = true
		end

		if unit.RoleIntent == "ThreatController" then
			if threatUnit == nil then
				threatUnit = unit
			end
		else
			table.insert(survivorUnits, unit)
		end
	end

	if threatUnit == nil then
		return nil, "ThreatTicketRequired"
	end

	local survivorUserIds = {}
	local survivorTicketIds = {}
	for _, unit in ipairs(survivorUnits) do
		local unitCount = #unit.UserIds
		if #survivorUserIds + unitCount <= MAX_MATCH_PLAYERS - 1 then
			for _, userId in ipairs(unit.UserIds) do
				table.insert(survivorUserIds, userId)
			end
			table.insert(survivorTicketIds, unit.TicketId)
		end
	end

	if #survivorUserIds == 0 then
		return nil, "SurvivorTicketRequired"
	end

	local playerUserIds = { threatUnit.UserIds[1] }
	for _, userId in ipairs(survivorUserIds) do
		table.insert(playerUserIds, userId)
	end

	return {
		ThreatTicketId = threatUnit.TicketId,
		ThreatUserId = threatUnit.UserIds[1],
		SurvivorTicketIds = survivorTicketIds,
		SurvivorUserIds = survivorUserIds,
		PlayerUserIds = playerUserIds,
		ThreatCount = 1,
		TotalPlayers = #playerUserIds,
	}, nil
end

return table.freeze(PartyMatchmakingPolicy)
