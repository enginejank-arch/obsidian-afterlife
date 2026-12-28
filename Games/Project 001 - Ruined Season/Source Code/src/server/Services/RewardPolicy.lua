--!strict
-- RUINED SEASON | Versioned immutable reward-plan policy.
-- Reward amounts, contribution weights/caps, outcome bonuses and eligibility facts
-- are all injected/authoritative. This module does not invent economy values.

local Policy = {}
Policy.__index = Policy

local ROLES = table.freeze({ Threat = true, Survivor = true })

local function nonEmpty(value: any): boolean
	return typeof(value) == "string" and value ~= ""
end

local function isFinite(value: any): boolean
	return typeof(value) == "number" and value == value
		and value ~= math.huge and value ~= -math.huge
end

local function isNonNegative(value: any): boolean
	return isFinite(value) and value >= 0
end

local function safeCopy(value: any, ancestors: {[table]: boolean}?): any
	local valueType = typeof(value)
	if valueType == "nil" or valueType == "string" or valueType == "boolean" then return value end
	if valueType == "number" then
		if not isFinite(value) then error("NonFiniteRewardConfiguration") end
		return value
	end
	if valueType ~= "table" then error("UnsupportedRewardConfigurationValue") end
	local seen = ancestors or {}
	if seen[value] then error("CyclicRewardConfiguration") end
	seen[value] = true
	local result = {}
	for key, child in pairs(value) do
		if typeof(key) ~= "string" and not (typeof(key) == "number" and isFinite(key)) then
			error("InvalidRewardConfigurationKey")
		end
		result[key] = safeCopy(child, seen)
	end
	seen[value] = nil
	return table.freeze(result)
end

local function validateCurrencyPair(value: any, label: string): boolean
	return typeof(value) == "table"
		and isNonNegative(value.Currency)
		and isNonNegative(value.Experience)
end

local function freezeConfig(input: any)
	if typeof(input) ~= "table" or not nonEmpty(input.Version) or #input.Version > 32 then
		return nil, "RewardDefinitionVersionRequired"
	end
	if typeof(input.BaseParticipationByRole) ~= "table"
		or typeof(input.OutcomeBonusesByRole) ~= "table"
		or typeof(input.ContributionWeightsByRole) ~= "table"
		or typeof(input.MaximumGrantByRole) ~= "table" then
		return nil, "RewardDefinitionSectionsRequired"
	end

	local ok, config = pcall(safeCopy, input)
	if not ok or typeof(config) ~= "table" then return nil, "InvalidRewardDefinition" end
	for role in pairs(ROLES) do
		if not validateCurrencyPair(config.BaseParticipationByRole[role]) then
			return nil, "BaseParticipationRuleMissing:" .. role
		end
		if typeof(config.OutcomeBonusesByRole[role]) ~= "table"
			or next(config.OutcomeBonusesByRole[role]) == nil then
			return nil, "OutcomeBonusRulesMissing:" .. role
		end
		if typeof(config.ContributionWeightsByRole[role]) ~= "table"
			or typeof(config.MaximumGrantByRole[role]) ~= "table"
			or not validateCurrencyPair(config.MaximumGrantByRole[role]) then
			return nil, "ContributionOrMaximumRulesMissing:" .. role
		end
		for outcome, bonus in pairs(config.OutcomeBonusesByRole[role]) do
			if not nonEmpty(outcome) or not validateCurrencyPair(bonus) then
				return nil, "InvalidOutcomeBonusRule:" .. role
			end
		end
		for metric, weight in pairs(config.ContributionWeightsByRole[role]) do
			if not nonEmpty(metric) or typeof(weight) ~= "table"
				or not isNonNegative(weight.CurrencyPerUnit)
				or not isNonNegative(weight.ExperiencePerUnit)
				or not isNonNegative(weight.MaximumUnits) then
				return nil, "InvalidContributionWeightRule:" .. role
			end
		end
	end
	return table.freeze(config), nil
end

local function buildParticipantGrant(config: any, result: any, participant: any)
	local role = participant.Role
	if ROLES[role] ~= true or not nonEmpty(participant.Outcome) then
		return nil, "InvalidRewardParticipant"
	end
	if typeof(participant.RewardEligible) ~= "boolean" then
		return nil, "RewardEligibilityNotAuthoritative"
	end
	if not nonEmpty(participant.RewardEligibilityReason) then
		return nil, "RewardEligibilityReasonRequired"
	end
	if participant.RewardEligible == false then return nil, "Ineligible" end

	local outcomeRules = config.OutcomeBonusesByRole[role]
	local outcomeBonus = outcomeRules[participant.Outcome]
	if not validateCurrencyPair(outcomeBonus) then
		return nil, "OutcomeRewardRuleUnavailable:" .. role .. ":" .. participant.Outcome
	end

	local currency = config.BaseParticipationByRole[role].Currency + outcomeBonus.Currency
	local experience = config.BaseParticipationByRole[role].Experience + outcomeBonus.Experience
	local contributions = participant.ValidatedContribution
	if typeof(contributions) ~= "table" then
		return nil, "ValidatedContributionSummaryRequired"
	end
	local weights = config.ContributionWeightsByRole[role]
	for metric, units in pairs(contributions) do
		local weight = weights[metric]
		if weight == nil then return nil, "UnconfiguredContributionMetric:" .. tostring(metric) end
		if not isNonNegative(units) or units > weight.MaximumUnits then
			return nil, "ContributionMetricOutOfRange:" .. tostring(metric)
		end
		currency += units * weight.CurrencyPerUnit
		experience += units * weight.ExperiencePerUnit
	end

	local maximum = config.MaximumGrantByRole[role]
	if not isNonNegative(currency) or not isNonNegative(experience)
		or currency > maximum.Currency or experience > maximum.Experience then
		return nil, "RewardGrantExceedsConfiguredMaximum"
	end

	return {
		MatchId = result.MatchId,
		ResultId = result.ResultId,
		ResultRevision = result.ResultRevision,
		ResultFingerprint = result.ResultFingerprint,
		UserId = participant.UserId,
		Role = role,
		IndividualOutcome = participant.Outcome,
		RewardDefinitionVersion = config.Version,
		EligibilityReason = participant.RewardEligibilityReason,
		Currency = currency,
		Experience = experience,
	}, nil
end

function Policy.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(typeof(dependencies.Config) == "table", "RewardDefinitionRequired")
	assert(typeof(dependencies.Fingerprint) == "function", "DeterministicFingerprintRequired")
	local config, reason = freezeConfig(dependencies.Config)
	local self = setmetatable({}, Policy)
	self._config = config
	self._configError = reason
	self._fingerprint = dependencies.Fingerprint
	self._destroyed = false
	return self
end

function Policy:GetReadiness()
	if self._destroyed then return false, "ServiceUnavailable" end
	if self._config == nil then return false, self._configError or "RewardDefinitionUnavailable" end
	return true, nil
end

function Policy:GetVersion()
	return if self._config ~= nil then self._config.Version else nil
end

function Policy:Calculate(finalizedResult: any, rewardDefinitionVersion: string)
	if self._destroyed then return "Unavailable", nil, "ServiceUnavailable" end
	if self._config == nil then return "Unavailable", nil, self._configError or "RewardDefinitionUnavailable" end
	if typeof(finalizedResult) ~= "table" or not nonEmpty(finalizedResult.MatchId)
		or #finalizedResult.MatchId > 64 or not nonEmpty(finalizedResult.ResultId) or not nonEmpty(finalizedResult.ResultFingerprint)
		or not isFinite(finalizedResult.ResultRevision) or finalizedResult.ResultRevision < 1
		or typeof(finalizedResult.Participants) ~= "table" then
		return "Rejected", nil, "InvalidFinalizedResult"
	end
	if rewardDefinitionVersion ~= self._config.Version then
		return "Conflict", nil, "RewardDefinitionVersionMismatch"
	end

	local participantCount = #finalizedResult.Participants
	if participantCount < 2 or participantCount > 12 then
		return "Rejected", nil, "InvalidRewardRosterSize"
	end
	local planGrants = {}
	local seen = {}
	local threatCount = 0
	local survivorCount = 0
	for index = 1, participantCount do
		local participant = finalizedResult.Participants[index]
		if typeof(participant) ~= "table" or not isFinite(participant.UserId)
			or participant.UserId <= 0 or participant.UserId % 1 ~= 0 or seen[participant.UserId] then
			return "Rejected", nil, "InvalidOrDuplicateRewardParticipant"
		end
		seen[participant.UserId] = true
		if participant.Role == "Threat" then
			threatCount += 1
		elseif participant.Role == "Survivor" then
			survivorCount += 1
		else
			return "Rejected", nil, "InvalidRewardParticipantRole"
		end
	end
	if threatCount ~= 1 or survivorCount < 1 or survivorCount > 11 then
		return "Rejected", nil, "InvalidRewardRoster"
	end

	table.clear(seen)
	if finalizedResult.ReachedActive == true then
		for _, participant in ipairs(finalizedResult.Participants) do
			if typeof(participant) ~= "table" or not isFinite(participant.UserId)
				or participant.UserId <= 0 or participant.UserId % 1 ~= 0 or seen[participant.UserId] then
				return "Rejected", nil, "InvalidOrDuplicateRewardParticipant"
			end
			seen[participant.UserId] = true
			local payload, reason = buildParticipantGrant(self._config, finalizedResult, participant)
			if payload == nil then
				if reason ~= "Ineligible" then return "Pending", nil, reason end
				continue
			end
			local grantId = finalizedResult.MatchId .. ":" .. tostring(participant.UserId) .. ":" .. self._config.Version
			local payloadFingerprintOk, payloadFingerprint = pcall(self._fingerprint, payload)
			if not payloadFingerprintOk or not nonEmpty(payloadFingerprint) then
				return "Unavailable", nil, "RewardPayloadFingerprintUnavailable"
			end
			table.freeze(payload)
			table.insert(planGrants, table.freeze({
				GrantId = grantId,
				UserId = participant.UserId,
				RewardDefinitionVersion = self._config.Version,
				Payload = payload,
				PayloadFingerprint = payloadFingerprint,
				EligibilityReason = participant.RewardEligibilityReason,
				ResultId = finalizedResult.ResultId,
				ResultRevision = finalizedResult.ResultRevision,
			}))
		end
	elseif finalizedResult.ReachedActive == false then
		-- Pre-start abort/no-contest: no ordinary rewards and no invented consolation.
		for _, participant in ipairs(finalizedResult.Participants) do
			if typeof(participant) ~= "table" or not isFinite(participant.UserId)
				or participant.UserId <= 0 or participant.UserId % 1 ~= 0 or seen[participant.UserId] then
				return "Rejected", nil, "InvalidOrDuplicateRewardParticipant"
			end
			seen[participant.UserId] = true
		end
	else
		return "Pending", nil, "MatchActiveReachabilityNotFinalized"
	end

	table.sort(planGrants, function(a, b) return a.UserId < b.UserId end)
	local planEnvelope = {
		RewardPlanId = finalizedResult.MatchId .. ":reward-plan:" .. self._config.Version,
		RewardDefinitionVersion = self._config.Version,
		MatchId = finalizedResult.MatchId,
		ResultId = finalizedResult.ResultId,
		ResultRevision = finalizedResult.ResultRevision,
		ResultFingerprint = finalizedResult.ResultFingerprint,
		Grants = table.freeze(planGrants),
	}
	local fingerprintOk, planFingerprint = pcall(self._fingerprint, planEnvelope)
	if not fingerprintOk or not nonEmpty(planFingerprint) then
		return "Unavailable", nil, "RewardPlanFingerprintUnavailable"
	end
	planEnvelope.Fingerprint = planFingerprint
	return "Calculated", table.freeze(planEnvelope), nil
end

function Policy:BuildRewardPlan(finalizedResult: any)
	local version = self._config and self._config.Version or nil
	if not nonEmpty(version) then
		return nil, self._configError or "RewardDefinitionUnavailable", "Unavailable"
	end
	local status, plan, reason = self:Calculate(finalizedResult, version)
	if status ~= "Calculated" then return nil, reason or status, status end
	return plan, nil, "Calculated"
end

function Policy:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	self._config = nil
	return true
end

return Policy
