--!strict
-- RUINED SEASON | ReturnDestinationPolicy
-- Deterministic server-only destination policy. No destination is accepted from a client.
-- Original lobby continuity wins when its PlaceId is recorded and allowlisted.
-- Public-lobby fallback is disabled unless explicitly configured and allowlisted.

local Policy = {}
Policy.Version = "RS_RETURN_DESTINATION_V1"
Policy.Deterministic = true

local function positiveInteger(value: any): boolean
	return typeof(value) == "number" and value == value and value > 0
		and value < math.huge and value % 1 == 0
end

local function nonEmpty(value: any): boolean
	return typeof(value) == "string" and value ~= ""
end

local function allowlisted(config: any, placeId: number): boolean
	local list = config.ApprovedDestinationPlaceIds
	if typeof(list) ~= "table" then return false end
	if list[placeId] == true then return true end
	for _, candidate in ipairs(list) do
		if candidate == placeId then return true end
	end
	return false
end

function Policy.new(config: any)
	assert(typeof(config) == "table", "ReturnDestinationConfigRequired")
	assert(positiveInteger(config.LobbyPlaceId), "LobbyPlaceIdRequired")
	assert(positiveInteger(config.MatchPlaceId), "MatchPlaceIdRequired")
	assert(config.LobbyPlaceId ~= config.MatchPlaceId, "LobbyAndMatchPlacesMustDiffer")
	assert(typeof(config.ApprovedDestinationPlaceIds) == "table", "ReturnDestinationAllowlistRequired")
	assert(allowlisted(config, config.LobbyPlaceId), "LobbyPlaceMustBeAllowlisted")
	assert(typeof(config.AllowPublicFallback) == "boolean", "FallbackPolicyMustBeExplicit")
	if config.AllowPublicFallback then
		assert(positiveInteger(config.FallbackPublicLobbyPlaceId), "FallbackPublicLobbyPlaceIdRequired")
		assert(allowlisted(config, config.FallbackPublicLobbyPlaceId), "FallbackPlaceMustBeAllowlisted")
	end

	local instance = {
		Version = Policy.Version,
		Deterministic = true,
		_LobbyPlaceId = config.LobbyPlaceId,
		_MatchPlaceId = config.MatchPlaceId,
		_approved = table.clone(config.ApprovedDestinationPlaceIds),
		_allowPublicFallback = config.AllowPublicFallback,
		_fallbackPlaceId = config.FallbackPublicLobbyPlaceId,
	}

	function instance:ResolveDestination(matchRecord: any, participant: any, aggregate: any)
		if typeof(matchRecord) ~= "table" or not nonEmpty(matchRecord.MatchId)
			or typeof(participant) ~= "table" or not positiveInteger(participant.UserId)
			or typeof(aggregate) ~= "table" or typeof(aggregate.Result) ~= "table"
			or aggregate.Result.MatchId ~= matchRecord.MatchId then
			return nil, "InvalidReturnDestinationContext"
		end

		local memberFound = false
		for _, resultParticipant in ipairs(aggregate.Result.Participants or {}) do
			if typeof(resultParticipant) == "table" and resultParticipant.UserId == participant.UserId then
				memberFound = true
				break
			end
		end
		if not memberFound then return nil, "ReturnParticipantNotInResult" end

		local originalPlaceId = matchRecord.OriginalLobbyPlaceId
			or matchRecord.LobbyPlaceId
			or matchRecord.SourcePlaceId
		local destinationPlaceId = nil
		local destinationKind = nil
		if positiveInteger(originalPlaceId) and self._approved[originalPlaceId] == true then
			destinationPlaceId = originalPlaceId
			destinationKind = "OriginalLobby"
		elseif self._allowPublicFallback and positiveInteger(self._fallbackPlaceId)
			and self._approved[self._fallbackPlaceId] == true then
			destinationPlaceId = self._fallbackPlaceId
			destinationKind = "ApprovedPublicFallback"
		else
			return nil, "OriginalLobbyUnavailableAndFallbackNotApproved"
		end

		return {
			Approved = true,
			DestinationPlaceId = destinationPlaceId,
			PolicyVersion = self.Version,
			DestinationKind = destinationKind,
		}, nil
	end

	function instance:ValidateArrival(context: any, entry: any, aggregate: any)
		if typeof(context) ~= "table" or typeof(entry) ~= "table"
			or typeof(aggregate) ~= "table" or typeof(aggregate.Result) ~= "table" then
			return false, "InvalidReturnArrivalContext"
		end
		if context.MatchId ~= aggregate.Result.MatchId
			or context.ResultId ~= aggregate.Result.ResultId
			or context.MatchId ~= entry.MatchId
			or context.ResultId ~= entry.ResultId
			or context.ReturnId ~= entry.ReturnId
			or context.UserId ~= entry.UserId
			or context.ReturnAttemptId ~= entry.ReturnAttemptId then
			return false, "ReturnArrivalIdentityMismatch"
		end
		if aggregate.ReturnPolicyVersion ~= self.Version
			or entry.TargetDestinationPolicyVersion ~= self.Version
			or context.DestinationPolicyVersion ~= self.Version then
			return false, "ReturnDestinationPolicyVersionMismatch"
		end
		if entry.State ~= "Claimed" then return false, "ReturnNotInFlight" end
		if not positiveInteger(context.DestinationPlaceId)
			or self._approved[context.DestinationPlaceId] ~= true then
			return false, "ReturnDestinationNotAllowlisted"
		end
		if context.DestinationPlaceId ~= self._LobbyPlaceId
			and (not self._allowPublicFallback or context.DestinationPlaceId ~= self._fallbackPlaceId) then
			return false, "ReturnDestinationNotApprovedByPolicy"
		end
		return true, nil
	end

	return table.freeze(instance)
end

return table.freeze(Policy)
