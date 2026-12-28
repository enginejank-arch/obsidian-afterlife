--!strict
-- RUINED SEASON | Immutable result candidate validator.
-- Validates structural/roster invariants only. Winner and outcome semantics are
-- supplied by the separately approved SurvivorVictory/Disconnect policies.

local Validator = {}

local function nonEmpty(value: any): boolean
	return typeof(value) == "string" and value ~= ""
end

local function isInteger(value: any): boolean
	return typeof(value) == "number" and value == value
		and value ~= math.huge and value ~= -math.huge and value % 1 == 0
end

function Validator.ValidateCandidate(candidate: any, matchRecord: any, outcome: string): (boolean, string?)
	if typeof(candidate) ~= "table" or typeof(matchRecord) ~= "table"
		or not nonEmpty(matchRecord.MatchId) or not nonEmpty(outcome) then
		return false, "InvalidResultContext"
	end
	if candidate.MatchId ~= matchRecord.MatchId then return false, "ResultMatchIdentityMismatch" end
	if not nonEmpty(candidate.ResultId) or not nonEmpty(candidate.ResultFingerprint)
		or not nonEmpty(candidate.ResultDefinitionVersion) then
		return false, "ResultIdentityOrVersionMissing"
	end
	if not isInteger(candidate.ResultRevision) or candidate.ResultRevision < 1
		or not isInteger(candidate.RosterRevision) or candidate.RosterRevision < 1 then
		return false, "InvalidResultRevision"
	end
	if candidate.Outcome ~= outcome then return false, "ResultOutcomeMismatch" end
	if matchRecord.MapId ~= nil and candidate.MapId ~= matchRecord.MapId then
		return false, "ResultMapIdentityMismatch"
	end
	if matchRecord.ThreatArchetypeId ~= nil and candidate.ThreatArchetypeId ~= matchRecord.ThreatArchetypeId then
		return false, "ResultThreatIdentityMismatch"
	end
	if matchRecord.RosterRevision ~= nil and candidate.RosterRevision ~= matchRecord.RosterRevision then
		return false, "ResultRosterRevisionMismatch"
	end
	local participants = candidate.Participants
	if typeof(participants) ~= "table" then return false, "ResultParticipantsMissing" end
	local participantKeys = {}
	for key in pairs(participants) do
		if not isInteger(key) or key < 1 then return false, "InvalidResultParticipantArray" end
		table.insert(participantKeys, key)
	end
	table.sort(participantKeys)
	local participantCount = #participantKeys
	local seen = {}
	local threatCount = 0
	local survivorCount = 0
	for expectedIndex, key in ipairs(participantKeys) do
		if key ~= expectedIndex then return false, "InvalidResultParticipantArray" end
		local participant = participants[key]
		if typeof(participant) ~= "table" or not isInteger(participant.UserId)
			or participant.UserId <= 0 then return false, "InvalidResultParticipant" end
		if seen[participant.UserId] then return false, "DuplicateResultParticipant" end
		seen[participant.UserId] = true
		if participant.Role == "Threat" then
			threatCount += 1
		elseif participant.Role == "Survivor" then
			survivorCount += 1
		else
			return false, "InvalidResultParticipantRole"
		end
	end
	if participantCount < 2 or participantCount > 12 or threatCount ~= 1
		or survivorCount < 1 or survivorCount > 11 then
		return false, "InvalidResultRoster"
	end

	local recordGroups = matchRecord.PartyGroups
	local resultGroups = candidate.PartyGroups
	if typeof(recordGroups) ~= "table" or typeof(resultGroups) ~= "table" then
		return false, "ResultPartyGroupsMissing"
	end
	local function arrayLength(value: any): number?
		local keys = {}
		for key in pairs(value) do
			if not isInteger(key) or key < 1 then return nil end
			table.insert(keys, key)
		end
		table.sort(keys)
		if #keys ~= #value then return nil end
		for index, key in ipairs(keys) do if index ~= key then return nil end end
		return #keys
	end
	local recordGroupCount = arrayLength(recordGroups)
	local resultGroupCount = arrayLength(resultGroups)
	if recordGroupCount == nil or resultGroupCount == nil or recordGroupCount < 1
		or recordGroupCount > 12 or resultGroupCount ~= recordGroupCount then
		return false, "InvalidResultPartyGroupArray"
	end
	local assignedMembers = {}
	local groupIds = {}
	for index = 1, recordGroupCount do
		local expected = recordGroups[index]
		local actual = resultGroups[index]
		if typeof(expected) ~= "table" or typeof(actual) ~= "table"
			or expected.GroupId ~= actual.GroupId or expected.GroupKind ~= actual.GroupKind
			or expected.PartyId ~= actual.PartyId or expected.LobbyId ~= actual.LobbyId
			or expected.LeaderUserId ~= actual.LeaderUserId
			or expected.PartyGeneration ~= actual.PartyGeneration
			or expected.PartyRevision ~= actual.PartyRevision then
			return false, "ResultPartyGroupIdentityMismatch"
		end
		if not nonEmpty(expected.GroupId) or groupIds[expected.GroupId] then
			return false, "InvalidResultPartyGroupId"
		end
		groupIds[expected.GroupId] = true
		if matchRecord.LobbyId ~= nil and expected.LobbyId ~= matchRecord.LobbyId then
			return false, "ResultPartyGroupLobbyMismatch"
		end
		local expectedMembers = expected.MemberUserIds
		local actualMembers = actual.MemberUserIds
		if typeof(expectedMembers) ~= "table" or typeof(actualMembers) ~= "table" then
			return false, "ResultPartyGroupMembersMissing"
		end
		local memberCount = arrayLength(expectedMembers)
		if memberCount == nil or arrayLength(actualMembers) ~= memberCount then
			return false, "InvalidResultPartyGroupMembers"
		end
		local localMembers = {}
		for memberIndex = 1, memberCount do
			local userId = expectedMembers[memberIndex]
			if userId ~= actualMembers[memberIndex] or not isInteger(userId) or userId <= 0
				or not seen[userId] or localMembers[userId] or assignedMembers[userId] then
				return false, "ResultPartyGroupRosterMismatch"
			end
			localMembers[userId] = true
			assignedMembers[userId] = expected.GroupId
		end
		if expected.GroupKind == "Party" then
			if expected.PartyId ~= expected.GroupId or memberCount < 2 or memberCount > 3
				or not isInteger(expected.PartyGeneration) or expected.PartyGeneration < 1
				or not isInteger(expected.PartyRevision) or expected.PartyRevision < 1
				or not localMembers[expected.LeaderUserId] then
				return false, "InvalidResultPartyGroup"
			end
		elseif expected.GroupKind == "Solo" then
			if expected.PartyId ~= nil or memberCount ~= 1
				or expected.LeaderUserId ~= expectedMembers[1]
				or expected.GroupId ~= "SOLO_" .. tostring(expectedMembers[1]) then
				return false, "InvalidResultSoloGroup"
			end
		else
			return false, "InvalidResultPartyGroupKind"
		end
	end
	for userId in pairs(seen) do
		if assignedMembers[userId] == nil then return false, "ResultPartyGroupSnapshotIncomplete" end
	end
	-- No role restriction is applied to group membership: any party member may
	-- be the single Threat Controller while the rest of that party are Survivors.
	return true, nil
end

return table.freeze(Validator)
