--!strict
-- RUINED SEASON | MatchResultsRepository
-- Sole durable owner of immutable Result + RewardPlan and mutable grant/return ledgers.
-- Store, key schema, claim lease and retry policy are injected; this module invents none.

local Repository = {}
Repository.__index = Repository

local function isFinite(value: any): boolean
	return typeof(value) == "number" and value == value
		and value ~= math.huge and value ~= -math.huge
end

local function isInteger(value: any): boolean
	return isFinite(value) and value % 1 == 0
end

local function nonEmpty(value: any): boolean
	return typeof(value) == "string" and value ~= ""
end

local function copy(value: any): any
	if typeof(value) ~= "table" then return value end
	local result = {}
	for key, child in pairs(value) do result[copy(key)] = copy(child) end
	return result
end

local function participantSet(participants: any)
	if typeof(participants) ~= "table" or #participants == 0 then return nil end
	local seen = {}
	for _, participant in ipairs(participants) do
		if typeof(participant) ~= "table" or not isInteger(participant.UserId)
			or participant.UserId <= 0 or not nonEmpty(participant.Role) then
			return nil
		end
		if seen[participant.UserId] then return nil end
		seen[participant.UserId] = true
	end
	return seen
end

local function validateFinalization(candidate: any, rewardPlan: any): (boolean, string?)
	if typeof(candidate) ~= "table" or not nonEmpty(candidate.MatchId)
		or not nonEmpty(candidate.ResultId) or not nonEmpty(candidate.ResultFingerprint)
		or not nonEmpty(candidate.ResultDefinitionVersion)
		or not isInteger(candidate.ResultRevision) or candidate.ResultRevision < 1
		or not isInteger(candidate.RosterRevision) or candidate.RosterRevision < 1 then
		return false, "InvalidResultCandidate"
	end
	local participants = participantSet(candidate.Participants)
	if participants == nil then return false, "InvalidResultParticipants" end
	if typeof(rewardPlan) ~= "table" or not nonEmpty(rewardPlan.RewardPlanId)
		or not nonEmpty(rewardPlan.RewardDefinitionVersion)
		or not nonEmpty(rewardPlan.Fingerprint)
		or typeof(rewardPlan.Grants) ~= "table" then
		return false, "InvalidRewardPlan"
	end
	local grantIds = {}
	for _, grant in ipairs(rewardPlan.Grants) do
		if typeof(grant) ~= "table" or not nonEmpty(grant.GrantId)
			or not isInteger(grant.UserId) or grant.UserId <= 0
			or not nonEmpty(grant.PayloadFingerprint) or typeof(grant.Payload) ~= "table"
			or not participants[grant.UserId] then
			return false, "InvalidRewardGrant"
		end
		if grantIds[grant.GrantId] then return false, "DuplicateGrantId" end
		grantIds[grant.GrantId] = true
	end
	return true, nil
end

function Repository.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.Store ~= nil, "StoreRequired")
	assert(typeof(dependencies.Store.GetAsync) == "function", "StoreGetAsyncRequired")
	assert(typeof(dependencies.Store.UpdateAsync) == "function", "StoreUpdateAsyncRequired")
	assert(typeof(dependencies.KeyBuilder) == "function", "KeyBuilderRequired")
	assert(nonEmpty(dependencies.SchemaVersion), "SchemaVersionRequired")
	assert(isFinite(dependencies.ClaimLeaseSeconds) and dependencies.ClaimLeaseSeconds > 0, "ClaimLeaseSecondsRequired")
	-- ReturnFailurePolicy is called inside UpdateAsync and must be pure, deterministic and non-yielding.
	assert(typeof(dependencies.ReturnFailurePolicy) == "function", "ReturnFailurePolicyRequired")
	assert(dependencies.Clock == nil or typeof(dependencies.Clock) == "function", "InvalidClock")

	local self = setmetatable({}, Repository)
	self._store = dependencies.Store
	self._keyBuilder = dependencies.KeyBuilder
	self._schemaVersion = dependencies.SchemaVersion
	self._claimLeaseSeconds = dependencies.ClaimLeaseSeconds
	self._returnFailurePolicy = dependencies.ReturnFailurePolicy
	self._clock = dependencies.Clock or os.time
	self._queues = {}
	self._destroyed = false
	return self
end

function Repository:_key(matchId: string)
	local ok, key = pcall(self._keyBuilder, matchId)
	if not ok or not nonEmpty(key) then return nil end
	return key
end

function Repository:_serialize(matchId: string, operation: () -> (any, any?, any?))
	if self._destroyed then return "Unavailable", nil, "ServiceUnavailable" end
	local queue = self._queues[matchId]
	if queue == nil then
		queue = { Items = {}, Running = false }
		self._queues[matchId] = queue
	end

	local signal = Instance.new("BindableEvent")
	local item = { Operation = operation, Signal = signal, Done = false, Result = nil }
	table.insert(queue.Items, item)

	if not queue.Running then
		queue.Running = true
		task.spawn(function()
			while #queue.Items > 0 do
				local current = table.remove(queue.Items, 1)
				current.Result = table.pack(pcall(current.Operation))
				current.Done = true
				current.Signal:Fire()
			end
			queue.Running = false
			if #queue.Items == 0 and self._queues[matchId] == queue then
				self._queues[matchId] = nil
			end
		end)
	end

	if not item.Done then signal.Event:Wait() end
	signal:Destroy()
	local result = item.Result
	if result == nil or result[1] ~= true then
		return "Pending", nil, if result then tostring(result[2]) else "OperationInterrupted"
	end
	return result[2], result[3], result[4]
end

function Repository:_read(matchId: string)
	local key = self:_key(matchId)
	if key == nil then return "Invalid", nil, "InvalidAggregateKey" end
	-- Bypass Roblox's four-second local GetAsync cache for reconciliation reads.
	-- A cached absence immediately after an ambiguous UpdateAsync failure is not authoritative.
	local options = Instance.new("DataStoreGetOptions")
	options.UseCache = false
	local ok, record = pcall(function() return self._store:GetAsync(key, options) end)
	if not ok then return "Pending", nil, "StoreReadUnavailable" end
	if record == nil then return "NotFound", nil, nil end
	if typeof(record) ~= "table" or record.MatchId ~= matchId then
		return "Conflict", nil, "AggregateIdentityMismatch"
	end
	if record.SchemaVersion ~= self._schemaVersion then
		return "UnsupportedSchema", nil, "UnsupportedSchema"
	end
	return "Found", copy(record), nil
end

function Repository:_update(matchId: string, transform: (any) -> (any, string, string?))
	local key = self:_key(matchId)
	if key == nil then return "Invalid", nil, "InvalidAggregateKey" end
	local decision = nil
	local ok, updated = pcall(function()
		return self._store:UpdateAsync(key, function(current)
			if current ~= nil and (typeof(current) ~= "table" or current.SchemaVersion ~= self._schemaVersion) then
				decision = { Status = "UnsupportedSchema", Reason = "UnsupportedSchema" }
				return current
			end
			local nextRecord, status, reason = transform(current)
			decision = { Status = status, Reason = reason }
			return nextRecord
		end)
	end)
	if not ok then return "Pending", nil, "StoreWriteUnavailable" end
	if updated == nil then
		if decision ~= nil and decision.Status ~= "Finalized" and decision.Status ~= "Claimed" then
			return decision.Status, nil, decision.Reason
		end
		return "Pending", nil, "WriteOutcomeUnknown"
	end
	if decision == nil then return "Pending", copy(updated), "MissingTransformDecision" end
	return decision.Status, copy(updated), decision.Reason
end

function Repository:FinalizeResult(candidate: any, rewardPlan: any, operationId: string, expectedRevision: number)
	if self._destroyed then return "Unavailable", nil, "ServiceUnavailable" end
	local valid, validationReason = validateFinalization(candidate, rewardPlan)
	if not valid or not nonEmpty(operationId) or not isInteger(expectedRevision) or expectedRevision < 0 then
		return "Invalid", nil, validationReason or "InvalidFinalizationRequest"
	end
	local matchId = candidate.MatchId
	return self:_serialize(matchId, function()
		local now = self._clock()
		local grantLedger = {}
		for _, grant in ipairs(rewardPlan.Grants) do
			grantLedger[grant.GrantId] = {
				GrantId = grant.GrantId,
				UserId = grant.UserId,
				PayloadFingerprint = grant.PayloadFingerprint,
				State = "Pending",
				AttemptCount = 0,
			}
		end
		local proposed = {
			SchemaVersion = self._schemaVersion,
			MatchId = matchId,
			RecordRevision = 1,
			CreatedAt = now,
			UpdatedAt = now,
			Result = copy(candidate),
			RewardPlan = copy(rewardPlan),
			GrantDeliveryLedger = grantLedger,
			ReturnLedger = {},
			FinalizeOperationId = operationId,
		}
		return self:_update(matchId, function(current)
			if current == nil then
				if expectedRevision ~= 0 then return nil, "Conflict", "RevisionMismatch" end
				return proposed, "Finalized", nil
			end
			if typeof(current) ~= "table" or current.MatchId ~= matchId then
				return current, "Conflict", "AggregateIdentityMismatch"
			end
			if current.SchemaVersion ~= self._schemaVersion then
				return current, "UnsupportedSchema", "UnsupportedSchema"
			end
			if current.Result ~= nil then
				if current.FinalizeOperationId == operationId
					and current.Result.ResultFingerprint == candidate.ResultFingerprint
					and current.RewardPlan ~= nil and current.RewardPlan.Fingerprint == rewardPlan.Fingerprint then
					return current, "AlreadyFinalized", nil
				end
				if current.Result.ResultFingerprint == candidate.ResultFingerprint
					and current.RewardPlan ~= nil and current.RewardPlan.Fingerprint == rewardPlan.Fingerprint then
					return current, "AlreadyFinalized", nil
				end
				return current, "Conflict", "ImmutableResultConflict"
			end
			if current.RecordRevision ~= expectedRevision then return current, "Conflict", "RevisionMismatch" end
			local nextRecord = copy(current)
			nextRecord.Result = copy(candidate)
			nextRecord.RewardPlan = copy(rewardPlan)
			nextRecord.GrantDeliveryLedger = grantLedger
			nextRecord.ReturnLedger = {}
			nextRecord.FinalizeOperationId = operationId
			nextRecord.RecordRevision = current.RecordRevision + 1
			nextRecord.UpdatedAt = now
			return nextRecord, "Finalized", nil
		end)
	end)
end

function Repository:GetResult(matchId: string)
	if not self:_validMatchId(matchId) then return "Invalid", nil, "InvalidMatchId" end
	return self:_serialize(matchId, function() return self:_read(matchId) end)
end

function Repository:_validMatchId(matchId: any): boolean
	return nonEmpty(matchId) and #matchId <= 128
end

function Repository:ClaimGrant(matchId: string, grantId: string, claimIdentity: string, expectedRevision: number)
	if not self:_validMatchId(matchId) or not nonEmpty(grantId) or not nonEmpty(claimIdentity)
		or not isInteger(expectedRevision) or expectedRevision < 1 then
		return "Invalid", nil, "InvalidGrantClaim"
	end
	return self:_serialize(matchId, function()
		local now = self._clock()
		return self:_update(matchId, function(current)
			if current == nil then return nil, "NotFound", nil end
			local grant = current.GrantDeliveryLedger and current.GrantDeliveryLedger[grantId]
			if grant == nil then return current, "NotFound", "GrantNotFound" end
			if grant.State == "Applied" then return current, "Applied", nil end
			if grant.State == "Conflict" then return current, "Conflict", grant.LastReason end
			if grant.State == "Claimed" then
				if not isFinite(grant.ClaimUntil) then return current, "RecoveryRequired", "GrantClaimLeaseInvalid" end
				if grant.ClaimUntil > now then return current, "AlreadyClaimed", nil end
			end
			if current.RecordRevision ~= expectedRevision then return current, "Conflict", "RevisionMismatch" end
			local nextRecord = copy(current)
			local nextGrant = nextRecord.GrantDeliveryLedger[grantId]
			nextGrant.State = "Claimed"
			nextGrant.ClaimIdentity = claimIdentity
			nextGrant.ClaimGeneration = (nextGrant.ClaimGeneration or 0) + 1
			nextGrant.ClaimUntil = now + self._claimLeaseSeconds
			nextGrant.AttemptCount += 1
			nextGrant.LastAttemptAt = now
			nextRecord.RecordRevision += 1
			nextRecord.UpdatedAt = now
			return nextRecord, "Claimed", nil
		end)
	end)
end

function Repository:MarkGrantApplied(matchId: string, grantId: string, claimIdentity: string, profileRevision: number, expectedRevision: number)
	if not self:_validMatchId(matchId) or not nonEmpty(grantId) or not nonEmpty(claimIdentity)
		or not isInteger(profileRevision) or profileRevision < 0
		or not isInteger(expectedRevision) or expectedRevision < 1 then
		return "Invalid", nil, "InvalidGrantApplied"
	end
	return self:_serialize(matchId, function()
		local now = self._clock()
		return self:_update(matchId, function(current)
			if current == nil then return nil, "NotFound", nil end
			local grant = current.GrantDeliveryLedger and current.GrantDeliveryLedger[grantId]
			if grant == nil then return current, "NotFound", "GrantNotFound" end
			if grant.State == "Applied" then return current, "AlreadyApplied", nil end
			if grant.State == "Conflict" or grant.ClaimIdentity ~= claimIdentity then
				return current, "Conflict", "GrantClaimMismatch"
			end
			if current.RecordRevision ~= expectedRevision then return current, "Conflict", "RevisionMismatch" end
			local nextRecord = copy(current)
			local nextGrant = nextRecord.GrantDeliveryLedger[grantId]
			nextGrant.State = "Applied"
			nextGrant.ProfileRevision = profileRevision
			nextGrant.AppliedAt = now
			nextGrant.ClaimUntil = nil
			nextGrant.LastReason = nil
			nextRecord.RecordRevision += 1
			nextRecord.UpdatedAt = now
			return nextRecord, "Applied", nil
		end)
	end)
end

function Repository:MarkGrantConflict(matchId: string, grantId: string, reasonCode: string, expectedRevision: number)
	if not self:_validMatchId(matchId) or not nonEmpty(grantId) or not nonEmpty(reasonCode)
		or not isInteger(expectedRevision) or expectedRevision < 1 then
		return "Invalid", nil, "InvalidGrantConflict"
	end
	return self:_serialize(matchId, function()
		local now = self._clock()
		return self:_update(matchId, function(current)
			if current == nil then return nil, "NotFound", nil end
			local grant = current.GrantDeliveryLedger and current.GrantDeliveryLedger[grantId]
			if grant == nil then return current, "NotFound", "GrantNotFound" end
			if grant.State == "Conflict" then return current, "AlreadyConflict", nil end
			if grant.State == "Applied" then return current, "Conflict", "GrantAlreadyApplied" end
			if current.RecordRevision ~= expectedRevision then return current, "Conflict", "RevisionMismatch" end
			local nextRecord = copy(current)
			local nextGrant = nextRecord.GrantDeliveryLedger[grantId]
			nextGrant.State = "Conflict"
			nextGrant.LastReason = reasonCode
			nextGrant.ClaimUntil = nil
			nextRecord.RecordRevision += 1
			nextRecord.UpdatedAt = now
			return nextRecord, "Conflict", nil
		end)
	end)
end

function Repository:ReleaseGrantClaim(
	matchId: string,
	grantId: string,
	claimIdentity: string,
	reasonCode: string,
	expectedRevision: number
)
	if not self:_validMatchId(matchId) or not nonEmpty(grantId) or not nonEmpty(claimIdentity)
		or not nonEmpty(reasonCode) or not isInteger(expectedRevision) or expectedRevision < 1 then
		return "Invalid", nil, "InvalidGrantRelease"
	end
	return self:_serialize(matchId, function()
		local now = self._clock()
		return self:_update(matchId, function(current)
			if current == nil then return nil, "NotFound", nil end
			local grant = current.GrantDeliveryLedger and current.GrantDeliveryLedger[grantId]
			if grant == nil then return current, "NotFound", "GrantNotFound" end
			if grant.State == "Applied" then return current, "AlreadyApplied", nil end
			if grant.State ~= "Claimed" or grant.ClaimIdentity ~= claimIdentity then
				return current, "Conflict", "GrantClaimMismatch"
			end
			if current.RecordRevision ~= expectedRevision then return current, "Conflict", "RevisionMismatch" end
			local nextRecord = copy(current)
			local nextGrant = nextRecord.GrantDeliveryLedger[grantId]
			nextGrant.State = "Pending"
			nextGrant.ClaimIdentity = nil
			nextGrant.ClaimUntil = nil
			nextGrant.LastReason = reasonCode
			nextGrant.LastReleasedAt = now
			nextRecord.RecordRevision += 1
			nextRecord.UpdatedAt = now
			return nextRecord, "Released", nil
		end)
	end)
end

function Repository:CreateReturnObligations(matchId: string, returnPolicyVersion: string, expectedRevision: number)
	if not self:_validMatchId(matchId) or not nonEmpty(returnPolicyVersion)
		or not isInteger(expectedRevision) or expectedRevision < 1 then
		return "Invalid", nil, "InvalidReturnObligations"
	end
	return self:_serialize(matchId, function()
		local now = self._clock()
		return self:_update(matchId, function(current)
			if current == nil then return nil, "NotFound", nil end
			if current.ReturnObligationsCreatedAt ~= nil then
				if current.ReturnPolicyVersion == returnPolicyVersion then return current, "AlreadyCreated", nil end
				return current, "Conflict", "ReturnPolicyVersionConflict"
			end
			if current.RecordRevision ~= expectedRevision then return current, "Conflict", "RevisionMismatch" end
			local participants = current.Result and current.Result.Participants
			local seen = participantSet(participants)
			if seen == nil then return current, "RecoveryRequired", "InvalidResultParticipants" end
			local nextRecord = copy(current)
			local ledger = {}
			for _, participant in ipairs(participants) do
				local userId = participant.UserId
				local returnId = matchId .. ":return:" .. tostring(userId)
				ledger[tostring(userId)] = {
					ReturnId = returnId,
					ResultId = current.Result.ResultId,
					MatchId = matchId,
					UserId = userId,
					TargetDestinationPolicyVersion = returnPolicyVersion,
					State = "Pending",
					AttemptCount = 0,
				}
			end
			nextRecord.ReturnLedger = ledger
			nextRecord.ReturnPolicyVersion = returnPolicyVersion
			nextRecord.ReturnObligationsCreatedAt = now
			nextRecord.RecordRevision += 1
			nextRecord.UpdatedAt = now
			return nextRecord, "Created", nil
		end)
	end)
end

function Repository:ClaimReturn(matchId: string, userId: number, returnAttemptId: string, claimIdentity: string, expectedRevision: number, destination: any?)
	if not self:_validMatchId(matchId) or not isInteger(userId) or userId <= 0
		or not nonEmpty(returnAttemptId) or not nonEmpty(claimIdentity)
		or not isInteger(expectedRevision) or expectedRevision < 1 then
		return "Invalid", nil, "InvalidReturnClaim"
	end
	return self:_serialize(matchId, function()
		local now = self._clock()
		return self:_update(matchId, function(current)
			if current == nil then return nil, "NotFound", nil end
			local entry = current.ReturnLedger and current.ReturnLedger[tostring(userId)]
			if entry == nil then return current, "NotFound", "ReturnNotFound" end
			if entry.State == "Completed" then return current, "Completed", nil end
			if entry.State == "Failed" then return current, "Conflict", "ReturnNotRetryable" end
			if entry.State == "Claimed" then
				if not isFinite(entry.ClaimUntil) then return current, "RecoveryRequired", "ReturnClaimLeaseInvalid" end
				if entry.ClaimUntil > now then return current, "AlreadyClaimed", nil end
			end
			if entry.State ~= "Pending" and entry.State ~= "RetryEligible" and entry.State ~= "Claimed" then
				return current, "Conflict", "ReturnStateConflict"
			end
			if current.RecordRevision ~= expectedRevision then return current, "Conflict", "RevisionMismatch" end
			local nextRecord = copy(current)
			local nextEntry = nextRecord.ReturnLedger[tostring(userId)]
			if destination ~= nil then
				if typeof(destination) ~= "table" or not isInteger(destination.DestinationPlaceId)
					or destination.DestinationPlaceId <= 0 then
					return current, "Invalid", "InvalidReturnDestinationSnapshot"
				end
				if destination.ServerInstanceId ~= nil and not nonEmpty(destination.ServerInstanceId) then
					return current, "Invalid", "InvalidReturnServerInstance"
				end
				nextEntry.TargetDestinationPlaceId = destination.DestinationPlaceId
				nextEntry.TargetDestinationServerId = destination.ServerInstanceId
				nextEntry.TargetDestinationKind = destination.DestinationKind
			end
			nextEntry.State = "Claimed"
			nextEntry.ReturnAttemptId = returnAttemptId
			nextEntry.ClaimIdentity = claimIdentity
			nextEntry.ClaimGeneration = (nextEntry.ClaimGeneration or 0) + 1
			nextEntry.ClaimUntil = now + self._claimLeaseSeconds
			nextEntry.AttemptCount += 1
			nextEntry.LastAttemptAt = now
			nextRecord.RecordRevision += 1
			nextRecord.UpdatedAt = now
			return nextRecord, "Claimed", nil
		end)
	end)
end

function Repository:RecordReturnArrival(matchId: string, userId: number, returnAttemptId: string, arrivalContext: any, expectedRevision: number)
	if not self:_validMatchId(matchId) or not isInteger(userId) or userId <= 0
		or not nonEmpty(returnAttemptId) or typeof(arrivalContext) ~= "table"
		or not isInteger(arrivalContext.DestinationPlaceId) or arrivalContext.DestinationPlaceId <= 0
		or not nonEmpty(arrivalContext.DestinationJobId)
		or not isInteger(expectedRevision) or expectedRevision < 1 then
		return "Invalid", nil, "InvalidReturnArrival"
	end
	return self:_serialize(matchId, function()
		local now = self._clock()
		return self:_update(matchId, function(current)
			if current == nil then return nil, "NotFound", nil end
			local entry = current.ReturnLedger and current.ReturnLedger[tostring(userId)]
			if entry == nil then return current, "NotFound", "ReturnNotFound" end
			if entry.State == "Completed" then return current, "AlreadyCompleted", nil end
			if entry.ReturnId ~= arrivalContext.ReturnId or entry.ResultId ~= arrivalContext.ResultId
				or entry.MatchId ~= arrivalContext.MatchId or entry.UserId ~= arrivalContext.UserId
				or entry.ReturnAttemptId ~= returnAttemptId
				or arrivalContext.ReturnAttemptId ~= returnAttemptId then
				return current, "Conflict", "ReturnArrivalIdentityMismatch"
			end
			if current.RecordRevision ~= expectedRevision then return current, "Conflict", "RevisionMismatch" end
			local nextRecord = copy(current)
			local nextEntry = nextRecord.ReturnLedger[tostring(userId)]
			nextEntry.State = "Completed"
			nextEntry.ArrivalVerifiedAt = now
			nextEntry.DestinationPlaceId = arrivalContext.DestinationPlaceId
			nextEntry.DestinationJobId = arrivalContext.DestinationJobId
			nextEntry.ClaimUntil = nil
			nextRecord.RecordRevision += 1
			nextRecord.UpdatedAt = now
			return nextRecord, "Completed", nil
		end)
	end)
end

function Repository:RecordReturnFailure(matchId: string, userId: number, returnAttemptId: string, failureClass: string, expectedRevision: number)
	if not self:_validMatchId(matchId) or not isInteger(userId) or userId <= 0
		or not nonEmpty(returnAttemptId) or not nonEmpty(failureClass)
		or not isInteger(expectedRevision) or expectedRevision < 1 then
		return "Invalid", nil, "InvalidReturnFailure"
	end
	return self:_serialize(matchId, function()
		local now = self._clock()
		return self:_update(matchId, function(current)
			if current == nil then return nil, "NotFound", nil end
			local entry = current.ReturnLedger and current.ReturnLedger[tostring(userId)]
			if entry == nil then return current, "NotFound", "ReturnNotFound" end
			if entry.State == "Completed" then return current, "Completed", nil end
			if entry.LastFailureAttemptId == returnAttemptId and entry.LastFailureClass == failureClass then
				return current, entry.State, nil
			end
			if entry.State ~= "Claimed" or entry.ReturnAttemptId ~= returnAttemptId then
				return current, "Conflict", "ReturnAttemptMismatch"
			end
			if current.RecordRevision ~= expectedRevision then return current, "Conflict", "RevisionMismatch" end
			-- ReturnFailurePolicy must be deterministic, pure and non-yielding because
			-- UpdateAsync may invoke this transform more than once.
			local ok, retryEligible = pcall(self._returnFailurePolicy, failureClass, entry.AttemptCount, copy(entry))
			if not ok or typeof(retryEligible) ~= "boolean" then
				return current, "Pending", "ReturnFailurePolicyUnavailable"
			end
			local nextRecord = copy(current)
			local nextEntry = nextRecord.ReturnLedger[tostring(userId)]
			nextEntry.State = if retryEligible then "RetryEligible" else "Failed"
			nextEntry.LastFailureClass = failureClass
			nextEntry.LastFailureAttemptId = returnAttemptId
			nextEntry.LastFailureAt = now
			nextEntry.ClaimUntil = nil
			nextRecord.RecordRevision += 1
			nextRecord.UpdatedAt = now
			return nextRecord, if retryEligible then "RetryEligible" else "Failed", nil
		end)
	end)
end

function Repository:ReconcileAggregate(matchId: string)
	local status, aggregate, reason = self:GetResult(matchId)
	if status == "Pending" or status == "Unavailable" then return "Pending", nil, reason end
	if status == "NotFound" then return "NotFound", nil, nil end
	if status ~= "Found" or aggregate == nil then return "RecoveryRequired", nil, reason or status end

	local participants = participantSet(aggregate.Result and aggregate.Result.Participants)
	if participants == nil or aggregate.Result.MatchId ~= matchId or not nonEmpty(aggregate.Result.ResultId)
		or not nonEmpty(aggregate.Result.ResultFingerprint)
		or typeof(aggregate.RewardPlan) ~= "table" or not nonEmpty(aggregate.RewardPlan.Fingerprint)
		or typeof(aggregate.GrantDeliveryLedger) ~= "table"
		or typeof(aggregate.ReturnLedger) ~= "table"
		or not isInteger(aggregate.RecordRevision) or aggregate.RecordRevision < 1
		or aggregate.SchemaVersion ~= self._schemaVersion then
		return "RecoveryRequired", nil, "AggregateShapeInvalid"
	end
	local validGrantStates = { Pending = true, Claimed = true, Applying = true, Applied = true, Conflict = true, RecoveryRequired = true }
	local validReturnStates = {
		Pending = true, Claimed = true, RetryEligible = true, TeleportRequested = true,
		ArrivalVerified = true, Completed = true, Failed = true, Disconnected = true,
		RecoveryRequired = true,
	}
	local grantCount, appliedCount, pendingGrantCount = 0, 0, 0
	local plannedGrantIds = {}
	for _, grant in ipairs(aggregate.RewardPlan.Grants or {}) do
		grantCount += 1
		if plannedGrantIds[grant.GrantId] then return "RecoveryRequired", nil, "DuplicatePlannedGrant" end
		plannedGrantIds[grant.GrantId] = true
		local ledger = aggregate.GrantDeliveryLedger[grant.GrantId]
		if ledger == nil or ledger.PayloadFingerprint ~= grant.PayloadFingerprint
			or not validGrantStates[ledger.State] then
			return "RecoveryRequired", nil, "GrantLedgerMismatch"
		end
		if ledger.State == "Applied" then appliedCount += 1
		elseif ledger.State == "Pending" or ledger.State == "Claimed" then pendingGrantCount += 1 end
	end
	for grantId in pairs(aggregate.GrantDeliveryLedger) do
		if not plannedGrantIds[grantId] then return "RecoveryRequired", nil, "UnexpectedGrantLedgerEntry" end
	end
	local returnCount, completedReturnCount = 0, 0
	for userKey, entry in pairs(aggregate.ReturnLedger) do
		returnCount += 1
		if not participants[entry.UserId] or userKey ~= tostring(entry.UserId) or not nonEmpty(entry.ReturnId)
			or entry.MatchId ~= matchId or entry.ResultId ~= aggregate.Result.ResultId
			or entry.TargetDestinationPolicyVersion ~= aggregate.ReturnPolicyVersion
			or not validReturnStates[entry.State] then
			return "RecoveryRequired", nil, "ReturnLedgerMismatch"
		end
		if entry.State == "Completed" then completedReturnCount += 1 end
	end
	if aggregate.ReturnObligationsCreatedAt ~= nil then
		if not nonEmpty(aggregate.ReturnPolicyVersion) then return "RecoveryRequired", nil, "ReturnPolicyVersionMissing" end
		for userId in pairs(participants) do
			if aggregate.ReturnLedger[tostring(userId)] == nil then
				return "RecoveryRequired", nil, "ReturnObligationMissing"
			end
		end
		if returnCount ~= #aggregate.Result.Participants then
			return "RecoveryRequired", nil, "ReturnLedgerCountMismatch"
		end
	elseif returnCount > 0 then
		return "RecoveryRequired", nil, "ReturnLedgerWithoutObligations"
	end
	return "Reconciled", {
		MatchId = matchId,
		RecordRevision = aggregate.RecordRevision,
		GrantCount = grantCount,
		AppliedGrantCount = appliedCount,
		PendingGrantCount = pendingGrantCount,
		ReturnCount = returnCount,
		CompletedReturnCount = completedReturnCount,
	}, nil
end

function Repository:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	return true
end

return Repository
