--!strict
-- RUINED SEASON | MatchServiceFinalizationDataProvider
-- Combines authoritative participant outcome facts and ObjectiveService snapshots.
-- Missing final outcome/eligibility/contribution facts produce Pending, never guesses.

local Provider = {}
Provider.__index = Provider

local function nonEmpty(value: any): boolean
	return typeof(value) == "string" and value ~= ""
end
local function isPositiveInteger(value: any): boolean
	return typeof(value) == "number" and value == value and value > 0
		and value < math.huge and value % 1 == 0
end

function Provider.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.ObjectiveService ~= nil, "ObjectiveServiceRequired")
	assert(dependencies.ParticipantOutcomeProvider ~= nil
		and typeof(dependencies.ParticipantOutcomeProvider.GetFinalizedParticipant) == "function",
		"ParticipantOutcomeProviderRequired")
	assert(dependencies.MatchFinalizationFactsProvider ~= nil
		and typeof(dependencies.MatchFinalizationFactsProvider.GetFinalizationFacts) == "function",
		"MatchFinalizationFactsProviderRequired")
	local self = setmetatable({
		_objectives = dependencies.ObjectiveService,
		_participants = dependencies.ParticipantOutcomeProvider,
		_facts = dependencies.MatchFinalizationFactsProvider,
		_destroyed = false,
	}, Provider)
	return self
end

function Provider:BuildFinalizationData(matchRecord: any, outcome: string, matchSnapshot: any)
	if self._destroyed then return "Unavailable", nil, "ServiceUnavailable" end
	if typeof(matchRecord) ~= "table" or not nonEmpty(matchRecord.MatchId)
		or not nonEmpty(outcome) or typeof(matchSnapshot) ~= "table"
		or matchSnapshot.MatchId ~= matchRecord.MatchId then
		return "Rejected", nil, "InvalidFinalizationDataRequest"
	end
	if typeof(matchRecord.RosterUserIds) ~= "table" or typeof(matchSnapshot.Assignments) ~= "table" then
		return "Pending", nil, "FinalizationRosterOrAssignmentsMissing"
	end

	local factsOk, factsStatus, facts, factsReason = pcall(function()
		return self._facts:GetFinalizationFacts(matchRecord.MatchId, outcome, matchSnapshot)
	end)
	if not factsOk then return "Pending", nil, "FinalizationFactsProviderFailed" end
	if factsStatus ~= "Ready" or typeof(facts) ~= "table" then
		return factsStatus or "Pending", nil, factsReason or "FinalizationFactsUnavailable"
	end
	if typeof(facts.ReachedActive) ~= "boolean"
		or not isPositiveInteger(facts.FinalizedAt) then
		return "Pending", nil, "FinalizationReachabilityOrTimestampMissing"
	end

	local objectiveSnapshots, objectiveReason = self._objectives:GetAllObjectiveSnapshots(matchRecord.MatchId)
	if typeof(objectiveSnapshots) ~= "table" then
		return "Pending", nil, objectiveReason or "ObjectiveSnapshotsUnavailable"
	end
	local objectiveOutcome, outcomeReason = self._objectives:GetOutcomeSnapshot(matchRecord.MatchId)
	if typeof(objectiveOutcome) ~= "table" then
		return "Pending", nil, outcomeReason or "ObjectiveOutcomeUnavailable"
	end

	local participants = {}
	local seen = {}
	for _, userId in ipairs(matchRecord.RosterUserIds) do
		if not isPositiveInteger(userId) or seen[userId] then
			return "Rejected", nil, "InvalidFinalizationRoster"
		end
		seen[userId] = true
		local assignment = matchSnapshot.Assignments[userId]
		if typeof(assignment) ~= "table"
			or (assignment.Role ~= "Threat" and assignment.Role ~= "Survivor") then
			return "Pending", nil, "CommittedRoleAssignmentMissing"
		end
		local participantOk, participantStatus, participant, participantReason = pcall(function()
			return self._participants:GetFinalizedParticipant(
				matchRecord.MatchId, userId, assignment.Role, outcome, facts
			)
		end)
		if not participantOk then return "Pending", nil, "ParticipantFinalizationProviderFailed" end
		if participantStatus ~= "Ready" or typeof(participant) ~= "table" then
			return participantStatus or "Pending", nil, participantReason or "ParticipantOutcomeNotFinalized"
		end
		if participant.UserId ~= userId or participant.Role ~= assignment.Role
			or not nonEmpty(participant.Outcome)
			or typeof(participant.RewardEligible) ~= "boolean"
			or not nonEmpty(participant.RewardEligibilityReason)
			or typeof(participant.ValidatedContribution) ~= "table" then
			return "Pending", nil, "ParticipantRewardFactsIncomplete"
		end
		-- The provider is not allowed to override the server-committed role.
		participants[#participants + 1] = {
			UserId = userId,
			Role = assignment.Role,
			Outcome = participant.Outcome,
			RewardEligible = participant.RewardEligible,
			RewardEligibilityReason = participant.RewardEligibilityReason,
			ValidatedContribution = participant.ValidatedContribution,
			ParticipationState = participant.ParticipationState,
			EscapedAt = participant.EscapedAt,
			DisconnectedAt = participant.DisconnectedAt,
		}
	end

	return "Ready", {
		ReachedActive = facts.ReachedActive,
		FinalizedAt = facts.FinalizedAt,
		Participants = participants,
		Objectives = objectiveSnapshots,
		ObjectiveOutcome = objectiveOutcome,
		ThreatSummary = facts.ThreatSummary,
		PhaseSummary = facts.PhaseSummary,
	}, nil
end

function Provider:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	self._objectives = nil
	self._participants = nil
	self._facts = nil
	return true
end

return Provider
