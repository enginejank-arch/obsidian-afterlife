--!strict
-- RUINED SEASON | MatchFinalizationContextProvider
-- Converts authoritative server-domain snapshots into an immutable result envelope.
-- This module does not infer individual outcomes, reward eligibility, or contributions:
-- the injected FinalizationDataProvider must supply those facts from gameplay owners.
-- ResultId is deterministic per MatchId/version so retries after server restart converge.

local Provider = {}
Provider.__index = Provider

local function nonEmpty(value: any): boolean
	return typeof(value) == "string" and value ~= ""
end
local function isInteger(value: any): boolean
	return typeof(value) == "number" and value == value and value ~= math.huge
		and value ~= -math.huge and value % 1 == 0
end

local function arrayCopy(source: any): {any}?
	if typeof(source) ~= "table" then return nil end
	local keys = {}
	for key in pairs(source) do
		if not isInteger(key) or key < 1 then return nil end
		table.insert(keys, key)
	end
	table.sort(keys)
	if #keys ~= #source then return nil end
	local output = {}
	for index, key in ipairs(keys) do
		if key ~= index then return nil end
		output[index] = source[index]
	end
	return output
end

function Provider.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.MatchRecordProvider ~= nil
		and typeof(dependencies.MatchRecordProvider.GetMatchRecord) == "function",
		"MatchRecordProviderRequired")
	assert(dependencies.FinalizationDataProvider ~= nil
		and typeof(dependencies.FinalizationDataProvider.BuildFinalizationData) == "function",
		"FinalizationDataProviderRequired")
	assert(typeof(dependencies.ResultDefinitionVersion) == "string"
		and dependencies.ResultDefinitionVersion ~= "", "ResultDefinitionVersionRequired")
	assert(typeof(dependencies.Fingerprint) == "function", "StableFingerprintRequired")
	assert(dependencies.ResultValidator ~= nil
		and typeof(dependencies.ResultValidator.ValidateCandidate) == "function",
		"ResultValidatorRequired")
	local self = setmetatable({}, Provider)
	self._matchRecords = dependencies.MatchRecordProvider
	self._finalizationData = dependencies.FinalizationDataProvider
	self._definitionVersion = dependencies.ResultDefinitionVersion
	self._fingerprint = dependencies.Fingerprint
	self._validator = dependencies.ResultValidator
	self._destroyed = false
	return self
end

function Provider:BuildFinalizationContext(matchId: string, outcome: string, matchSnapshot: any)
	if self._destroyed then return "Unavailable", nil, nil, "ServiceUnavailable" end
	if not nonEmpty(matchId) or #matchId > 64 or not nonEmpty(outcome)
		or typeof(matchSnapshot) ~= "table" or matchSnapshot.MatchId ~= matchId then
		return "Rejected", nil, nil, "InvalidFinalizationRequest"
	end

	local recordCallOk, matchRecord, recordReason = pcall(function()
		return self._matchRecords:GetMatchRecord(matchId)
	end)
	if not recordCallOk then return "Pending", nil, nil, "MatchRecordReadFailed" end
	if typeof(matchRecord) ~= "table" or matchRecord.MatchId ~= matchId
		or matchRecord.State ~= "Completed" then
		return "Pending", nil, nil, recordReason or "AuthoritativeMatchRecordUnavailable"
	end
	if not isInteger(matchRecord.RosterRevision) or matchRecord.RosterRevision < 1 then
		return "Pending", nil, nil, "AuthoritativeRosterRevisionMissing"
	end
	if typeof(matchRecord.RosterUserIds) ~= "table" or typeof(matchRecord.Roster) ~= "table" then
		return "Pending", nil, nil, "AuthoritativeRosterMissing"
	end
	if not isInteger(matchRecord.SourcePlaceId) or matchRecord.SourcePlaceId <= 0
		or not nonEmpty(matchRecord.SourceJobId) then
		return "Pending", nil, nil, "OriginalLobbyIdentityMissing"
	end

	local dataCallOk, dataStatus, finalizationData, dataReason = pcall(function()
		return self._finalizationData:BuildFinalizationData(matchRecord, outcome, matchSnapshot)
	end)
	if not dataCallOk then return "Pending", nil, nil, "FinalizationDataProviderFailed" end
	if dataStatus ~= "Ready" or typeof(finalizationData) ~= "table" then
		return dataStatus or "Pending", nil, nil, dataReason or "FinalizationDataUnavailable"
	end

	local participants = arrayCopy(finalizationData.Participants)
	local partyGroups = arrayCopy(matchRecord.PartyGroups)
	if participants == nil or partyGroups == nil or #participants < 2 or #participants > 12 then
		return "Pending", nil, nil, "FinalizationParticipantOrPartySnapshotMissing"
	end
	if typeof(finalizationData.ReachedActive) ~= "boolean" then
		return "Pending", nil, nil, "MatchActiveReachabilityNotFinalized"
	end
	if finalizationData.ReachedActive and typeof(finalizationData.Objectives) ~= "table" then
		return "Pending", nil, nil, "ObjectiveOutcomeSnapshotMissing"
	end

	local resultId = matchId .. ":R:" .. self._definitionVersion
	local result = {
		MatchId = matchId,
		ResultId = resultId,
		ResultRevision = 1,
		ResultDefinitionVersion = self._definitionVersion,
		RosterRevision = matchRecord.RosterRevision,
		MapId = matchRecord.MapId,
		ThreatArchetypeId = matchRecord.ThreatArchetypeId,
		Outcome = outcome,
		ReachedActive = finalizationData.ReachedActive,
		Participants = participants,
		PartyGroups = partyGroups,
		Objectives = finalizationData.Objectives,
		ThreatSummary = finalizationData.ThreatSummary,
		PhaseSummary = finalizationData.PhaseSummary,
		CreatedAt = finalizationData.FinalizedAt,
	}
	local fingerprintOk, fingerprint = pcall(self._fingerprint, result)
	if not fingerprintOk or not nonEmpty(fingerprint) then
		return "Unavailable", nil, nil, "ResultFingerprintUnavailable"
	end
	result.ResultFingerprint = fingerprint
	table.freeze(result)

	local validOk, valid, validationReason = pcall(
		self._validator.ValidateCandidate, result, matchRecord, outcome
	)
	if not validOk or valid ~= true then
		return "Rejected", nil, nil, validationReason or "ResultValidationFailed"
	end
	return "Ready", matchRecord, { Result = result }, nil
end

function Provider:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	self._matchRecords = nil
	self._finalizationData = nil
	return true
end

return Provider
