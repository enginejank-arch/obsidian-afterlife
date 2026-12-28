--!strict
-- RUINED SEASON | Durable RewardPlan outbox dispatcher.
-- MatchResultsRepository owns grant delivery claims; PlayerDataService owns the
-- profile lease and idempotent GrantId + PayloadFingerprint application.
-- This service never recalculates reward values or writes directly to profiles.

local RewardService = {}
RewardService.__index = RewardService

local RETRYABLE_APPLY_FAILURES = table.freeze({
	ProfileNotLoaded = true,
	ProfileSessionNotOwned = true,
	ProfileLeaseLost = true,
	PersistencePending = true,
	DataStoreUnavailable = true,
	ProfileLocked = true,
})

local function nonEmpty(value: any): boolean
	return typeof(value) == "string" and value ~= ""
end

local function isPositiveInteger(value: any): boolean
	return typeof(value) == "number" and value == value
		and value > 0 and value < math.huge and value % 1 == 0
end

local function isFinite(value: any): boolean
	return typeof(value) == "number" and value == value
		and value ~= math.huge and value ~= -math.huge
end

local function findGrant(grants: any, grantId: string): any?
	if typeof(grants) ~= "table" then return nil end
	for _, grant in ipairs(grants) do
		if typeof(grant) == "table" and grant.GrantId == grantId then
			return grant
		end
	end
	return nil
end

function RewardService.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.Repository ~= nil, "MatchResultsRepositoryRequired")
	assert(typeof(dependencies.Repository.GetResult) == "function", "MatchResultsRepositoryGetResultRequired")
	assert(typeof(dependencies.Repository.ClaimGrant) == "function", "MatchResultsRepositoryClaimGrantRequired")
	assert(typeof(dependencies.Repository.MarkGrantApplied) == "function", "MatchResultsRepositoryMarkGrantAppliedRequired")
	assert(typeof(dependencies.Repository.MarkGrantConflict) == "function", "MatchResultsRepositoryMarkGrantConflictRequired")
	assert(typeof(dependencies.Repository.ReleaseGrantClaim) == "function", "MatchResultsRepositoryReleaseGrantClaimRequired")
	assert(dependencies.PlayerDataService ~= nil
		and typeof(dependencies.PlayerDataService.ApplyDurableRewardGrant) == "function",
		"DurableProfileRewardGrantRequired")
	assert(dependencies.Players ~= nil and typeof(dependencies.Players.GetPlayerByUserId) == "function",
		"PlayersServiceRequired")
	assert(dependencies.HttpService ~= nil
		and typeof(dependencies.HttpService.GenerateGUID) == "function", "HttpServiceRequired")
	assert(dependencies.RewardRetryScheduler ~= nil
		and typeof(dependencies.RewardRetryScheduler.ScheduleRewardRetry) == "function"
		and typeof(dependencies.RewardRetryScheduler.GetStatus) == "function"
		and typeof(dependencies.RewardRetryScheduler.GetIntervalSeconds) == "function",
		"RewardRetrySchedulerRequired")
	local inbox = dependencies.RewardInboxRepository
	if inbox ~= nil then
		assert(typeof(inbox.GetPending) == "function"
			and typeof(inbox.MarkApplied) == "function"
			and typeof(inbox.MarkConflict) == "function", "RewardInboxRepositoryContractRequired")
	end
	assert(isFinite(dependencies.ClaimLeaseSeconds) and dependencies.ClaimLeaseSeconds > 0,
		"ClaimLeaseSecondsRequired")
	local retryInterval = dependencies.RewardRetryScheduler:GetIntervalSeconds()
	assert(isFinite(retryInterval) and retryInterval >= dependencies.ClaimLeaseSeconds,
		"RewardRetryIntervalMustCoverClaimLease")

	local self = setmetatable({}, RewardService)
	self._repository = dependencies.Repository
	self._playerData = dependencies.PlayerDataService
	self._players = dependencies.Players
	self._http = dependencies.HttpService
	self._retry = dependencies.RewardRetryScheduler
	self._inbox = inbox
	self._closureCoordinator = dependencies.MatchClosureCoordinator
	self._finalizationContextProvider = dependencies.MatchFinalizationContextProvider
	self._claimLeaseSeconds = dependencies.ClaimLeaseSeconds
	self._clock = dependencies.Clock or os.time
	self._activeMatches = {}
	self._delivering = {}
	self._lastFailure = {}
	self._destroyed = false
	return self
end

function RewardService:ClearMatchClosureCoordinator(coordinator: any)
	if self._destroyed then return false, "ServiceUnavailable" end
	if self._closureCoordinator ~= coordinator then return false, "ClosureCoordinatorMismatch" end
	self._closureCoordinator = nil
	self._finalizationContextProvider = nil
	return true, nil
end

function RewardService:SetMatchClosureCoordinator(coordinator: any, contextProvider: any)
	if self._destroyed then return false, "ServiceUnavailable" end
	if coordinator == nil or typeof(coordinator.FinalizeMatch) ~= "function"
		or contextProvider == nil or typeof(contextProvider.BuildFinalizationContext) ~= "function" then
		return false, "ImmutableMatchClosureDependenciesRequired"
	end
	if self._closureCoordinator ~= nil or self._finalizationContextProvider ~= nil then
		return false, "MatchClosureAlreadyConfigured"
	end
	self._closureCoordinator = coordinator
	self._finalizationContextProvider = contextProvider
	return true, nil
end

-- Compatibility boundary for MatchService. RewardService never calculates a
-- result from its mutable HUD snapshot; an injected context provider must return
-- the immutable, server-authored MatchRecord + terminal result facts.
function RewardService:AwardMatchRewards(matchId: string, outcome: string, matchSnapshot: any)
	if self._destroyed then return false, "ServiceUnavailable" end
	if not nonEmpty(matchId) or not nonEmpty(outcome) or typeof(matchSnapshot) ~= "table" then
		return false, "InvalidMatchFinalizationRequest"
	end
	if self._closureCoordinator == nil or self._finalizationContextProvider == nil then
		return false, "ImmutableMatchClosureNotConfigured"
	end
	local contextOk, contextStatus, matchRecord, terminalSnapshot, contextReason = pcall(function()
		return self._finalizationContextProvider:BuildFinalizationContext(matchId, outcome, matchSnapshot)
	end)
	if not contextOk then return false, "MatchFinalizationContextProviderFailed" end
	if contextStatus ~= "Ready" or typeof(matchRecord) ~= "table"
		or typeof(terminalSnapshot) ~= "table" or matchRecord.MatchId ~= matchId then
		return false, contextReason or "MatchFinalizationContextUnavailable"
	end
	local closureOk, closureStatus, _, closureReason = pcall(function()
		return self._closureCoordinator:FinalizeMatch(matchRecord, outcome, terminalSnapshot)
	end)
	if not closureOk then return false, "ImmutableMatchClosureFailed" end
	if closureStatus == "PlanDurable" then return true, nil end
	return false, closureReason or closureStatus or "ImmutableMatchClosurePending"
end

function RewardService:SetActiveMatch(matchId: string)
	if self._destroyed then return false, "ServiceUnavailable" end
	if not nonEmpty(matchId) or #matchId > 64 then return false, "InvalidMatchId" end
	self._activeMatches[matchId] = true
	return true, nil
end

function RewardService:_schedule(matchId: string, grantId: string)
	if self._destroyed then return false, "ServiceUnavailable" end
	local retryStatusOk, retryStatus = pcall(function()
		return self._retry:GetStatus(matchId, grantId)
	end)
	if not retryStatusOk or typeof(retryStatus) ~= "table" then
		return false, "RewardRetryStatusUnavailable"
	end
	local nextAttempt = (retryStatus.LastAttempt or 0) + 1
	local scheduled, reason = self._retry:ScheduleRewardRetry(
		matchId,
		grantId,
		nextAttempt,
		function()
			if not self._destroyed then
				self:DeliverPending(matchId)
			end
		end
	)
	if scheduled ~= true then
		self._lastFailure[matchId .. ":" .. grantId] = reason or "RewardRetryUnavailable"
		return false, reason or "RewardRetryUnavailable"
	end
	return true, nil
end

function RewardService:_releaseAndSchedule(matchId: string, grantId: string, claimIdentity: string, aggregate: any, reasonCode: string)
	local released, updated, releaseReason = self._repository:ReleaseGrantClaim(
		matchId, grantId, claimIdentity, reasonCode, aggregate.RecordRevision
	)
	if released == "AlreadyApplied" then return true, nil, updated end
	if released ~= "Released" or typeof(updated) ~= "table" then
		return false, releaseReason or released or "RewardClaimReleasePending", updated
	end
	local scheduled, scheduleReason = self:_schedule(matchId, grantId)
	if not scheduled then
		return false, scheduleReason or "RewardRetryUnavailable", updated
	end
	return true, nil, updated
end

function RewardService:_syncAppliedInboxEntries(aggregate: any): boolean
	if self._inbox == nil or typeof(aggregate) ~= "table" then return true end
	local grants = aggregate.RewardPlan and aggregate.RewardPlan.Grants
	local ledger = aggregate.GrantDeliveryLedger
	if typeof(grants) ~= "table" or typeof(ledger) ~= "table" then return false end
	local allSynced = true
	for _, grant in ipairs(grants) do
		local entry = ledger[grant.GrantId]
		if typeof(entry) == "table" and nonEmpty(grant.PayloadFingerprint) then
			local ok, status
			if entry.State == "Applied" and isFinite(entry.ProfileRevision) then
				ok, status = pcall(function()
					return self._inbox:MarkApplied(
						grant.UserId, grant.GrantId, grant.PayloadFingerprint, entry.ProfileRevision
					)
				end)
			elseif entry.State == "Conflict" then
				ok, status = pcall(function()
					return self._inbox:MarkConflict(
						grant.UserId, grant.GrantId, grant.PayloadFingerprint,
						entry.LastReason or "AuthoritativeRewardLedgerConflict"
					)
				end)
			end
			-- The match aggregate remains authoritative. A failed inbox acknowledgement
			-- is retried on the player's next profile load and never re-grants currency.
			local accepted = ok == true and (
				status == "Applied" or status == "AlreadyApplied" or status == "Conflict"
			)
			if (entry.State == "Applied" or entry.State == "Conflict") and not accepted then
				allSynced = false
				self._lastFailure[aggregate.Result.MatchId .. ":" .. grant.GrantId] =
					"RewardInboxAcknowledgementPending"
			end
		end
	end
	return allSynced
end

function RewardService:_deliverGrant(matchId: string, grant: any, aggregate: any)
	local grantId = grant.GrantId
	if not nonEmpty(grantId) or not isPositiveInteger(grant.UserId)
		or not nonEmpty(grant.PayloadFingerprint) or typeof(grant.Payload) ~= "table" then
		return "Conflict", aggregate, "InvalidDurableRewardEnvelope"
	end
	local ledger = aggregate.GrantDeliveryLedger and aggregate.GrantDeliveryLedger[grantId]
	if typeof(ledger) ~= "table" then return "Conflict", aggregate, "RewardGrantLedgerEntryMissing" end
	if ledger.State == "Applied" then return "Applied", aggregate, nil end
	if ledger.State == "Conflict" then return "Conflict", aggregate, ledger.LastReason or "RewardGrantConflict" end

	local player = self._players:GetPlayerByUserId(grant.UserId)
	if player == nil or player.Parent ~= self._players then
		local scheduled, reason = self:_schedule(matchId, grantId)
		return "Pending", aggregate, reason or (if scheduled then "ParticipantOffline" else "RewardRetryUnavailable")
	end
	if ledger.State == "Claimed" and isFinite(ledger.ClaimUntil) and ledger.ClaimUntil > self._clock() then
		local scheduled, reason = self:_schedule(matchId, grantId)
		return "Pending", aggregate, reason or (if scheduled then "GrantClaimHeldByAnotherWorker" else "RewardRetryUnavailable")
	end

	local claimIdentityOk, claimIdentity = pcall(function()
		return self._http:GenerateGUID(false)
	end)
	if not claimIdentityOk or not nonEmpty(claimIdentity) then
		return "Pending", aggregate, "RewardClaimIdentityUnavailable"
	end
	local claimStatus, claimed, claimReason = self._repository:ClaimGrant(
		matchId, grantId, claimIdentity, aggregate.RecordRevision
	)
	if claimStatus == "Applied" or claimStatus == "AlreadyApplied" then
		return "Applied", claimed or aggregate, nil
	end
	if claimStatus == "AlreadyClaimed" then
		local scheduled, scheduleReason = self:_schedule(matchId, grantId)
		return "Pending", claimed or aggregate, scheduleReason or (if scheduled then "GrantClaimHeldByAnotherWorker" else "RewardRetryUnavailable")
	end
	if claimStatus == "Conflict" and claimReason == "RevisionMismatch" then
		local scheduled, scheduleReason = self:_schedule(matchId, grantId)
		return "Pending", claimed or aggregate, scheduleReason or "RewardAggregateRevisionChanged"
	end
	if claimStatus == "Pending" or claimStatus == "Unavailable" then
		local scheduled, scheduleReason = self:_schedule(matchId, grantId)
		return "Pending", claimed or aggregate, scheduleReason or claimReason or "RewardClaimPersistencePending"
	end
	if claimStatus ~= "Claimed" or typeof(claimed) ~= "table" then
		return "Conflict", claimed or aggregate, claimReason or claimStatus or "RewardClaimRejected"
	end
	local claimedEntry = claimed.GrantDeliveryLedger and claimed.GrantDeliveryLedger[grantId]
	if typeof(claimedEntry) ~= "table" or claimedEntry.ClaimIdentity ~= claimIdentity
		or claimedEntry.State ~= "Claimed" then
		return "Pending", claimed, "RewardClaimIdentityMismatch"
	end

	local currentGrant = findGrant(claimed.RewardPlan and claimed.RewardPlan.Grants, grantId)
	if currentGrant == nil
		or currentGrant.UserId ~= grant.UserId
		or currentGrant.PayloadFingerprint ~= grant.PayloadFingerprint then
		local status, updated = self._repository:MarkGrantConflict(
			matchId, grantId, "ImmutableRewardEnvelopeMismatch", claimed.RecordRevision
		)
		return "Conflict", updated or claimed, status
	end

	local applyOk, applied, profileRevision, applyReason = pcall(function()
		return self._playerData:ApplyDurableRewardGrant(player, {
			GrantId = currentGrant.GrantId,
			UserId = currentGrant.UserId,
			PayloadFingerprint = currentGrant.PayloadFingerprint,
			Payload = currentGrant.Payload,
		})
	end)
	if not applyOk then
		applyReason = "ProfileGrantCallFailed"
		applied = false
	end
	if applied ~= true then
		if applyReason == "DurableGrantFingerprintConflict"
			or applyReason == "InvalidDurableGrant"
			or applyReason == "InvalidDurableGrantPayload" then
			local conflictStatus, updated, conflictReason = self._repository:MarkGrantConflict(
				matchId, grantId, applyReason, claimed.RecordRevision
			)
			return "Conflict", updated or claimed, conflictReason or conflictStatus
		end
		if RETRYABLE_APPLY_FAILURES[applyReason] then
			local released, releaseReason, updated = self:_releaseAndSchedule(
				matchId, grantId, claimIdentity, claimed, applyReason
			)
			if not released then return "Pending", updated or claimed, releaseReason or applyReason end
			return "Pending", updated or claimed, applyReason
		end
		-- Unknown outcomes are ambiguous: the profile transaction may have committed.
		-- Keep the claim until its lease expires, then replay the same GrantId and
		-- PayloadFingerprint. Never release an unclassified outcome as definitely unapplied.
		local scheduled, scheduleReason = self:_schedule(matchId, grantId)
		return "Pending", claimed, applyReason or scheduleReason or "ProfileGrantOutcomeUncertain"
	end
	if not isFinite(profileRevision) or profileRevision < 0 then
		-- Profile application may already have committed. Keep the claim until lease
		-- expiry so the next worker can replay safely through GrantId/fingerprint.
		local scheduled, reason = self:_schedule(matchId, grantId)
		return "Pending", claimed, reason or (if scheduled then "ProfileRevisionUnavailable" else "RewardRetryUnavailable")
	end

	local appliedStatus, updated, appliedReason = self._repository:MarkGrantApplied(
		matchId, grantId, claimIdentity, profileRevision, claimed.RecordRevision
	)
	if appliedStatus == "Applied" or appliedStatus == "AlreadyApplied" then
		return "Applied", updated or claimed, nil
	end
	-- The profile transaction is idempotent. Keep the durable claim to expire and
	-- let a later worker replay the same fingerprint before completing the ledger.
	local scheduled, scheduleReason = self:_schedule(matchId, grantId)
	return "Pending", updated or claimed, appliedReason or scheduleReason or appliedStatus or "RewardLedgerCompletionPending"
end

function RewardService:DeliverPending(matchId: string)
	if self._destroyed then return "Unavailable", nil, "ServiceUnavailable" end
	if not nonEmpty(matchId) or #matchId > 64 then return "Invalid", nil, "InvalidMatchId" end
	if not self._activeMatches[matchId] then return "Unavailable", nil, "MatchNotActivated" end
	if self._delivering[matchId] then return "Pending", nil, "DeliveryAlreadyRunning" end
	self._delivering[matchId] = true

	local ok, status, summary, reason = pcall(function()
		local readStatus, aggregate, readReason = self._repository:GetResult(matchId)
		if readStatus ~= "Found" or typeof(aggregate) ~= "table" then
			return "Pending", nil, readReason or readStatus or "RewardAggregateUnavailable"
		end
		local grants = aggregate.RewardPlan and aggregate.RewardPlan.Grants
		local ledger = aggregate.GrantDeliveryLedger
		if typeof(grants) ~= "table" or typeof(ledger) ~= "table" then
			return "Conflict", nil, "RewardAggregateContractInvalid"
		end

		local appliedCount, pendingCount, conflictCount, inboxPendingCount = 0, 0, 0, 0
		local currentAggregate = aggregate
		for _, grant in ipairs(grants) do
			local grantStatus, updated, grantReason = self:_deliverGrant(matchId, grant, currentAggregate)
			if typeof(updated) == "table" then currentAggregate = updated end
			if grantStatus == "Applied" then
				appliedCount += 1
				if not self:_syncAppliedInboxEntries(currentAggregate) then inboxPendingCount += 1 end
			elseif grantStatus == "Conflict" then
				conflictCount += 1
				if not self:_syncAppliedInboxEntries(currentAggregate) then inboxPendingCount += 1 end
			else
				pendingCount += 1
			end
			if grantReason ~= nil then self._lastFailure[matchId .. ":" .. tostring(grant.GrantId)] = grantReason end
		end
		local result = {
			MatchId = matchId,
			Total = #grants,
			Applied = appliedCount,
			Pending = pendingCount,
			InboxPending = inboxPendingCount,
			Conflicts = conflictCount,
			RecordRevision = currentAggregate.RecordRevision,
		}
		if conflictCount > 0 then return "RecoveryRequired", result, "RewardGrantConflict" end
		if pendingCount > 0 or inboxPendingCount > 0 then return "Pending", result, "RewardDeliveryPending" end
		return "Complete", result, nil
	end)
	self._delivering[matchId] = nil
	if not ok then return "Pending", nil, "RewardDeliveryCoordinatorFailed" end
	return status, summary, reason
end

function RewardService:OnProfileLoaded(player: any)
	if self._destroyed or player == nil or player.Parent ~= self._players then
		return "Unavailable", nil, "ProfileSessionUnavailable"
	end
	local attempted = 0
	local pending = 0
	local visited = {}
	for matchId in pairs(self._activeMatches) do
		visited[matchId] = true
		local readStatus, aggregate = self._repository:GetResult(matchId)
		if readStatus == "Found" and typeof(aggregate) == "table"
			and aggregate.RewardPlan and typeof(aggregate.RewardPlan.Grants) == "table" then
			local hasGrant = false
			for _, grant in ipairs(aggregate.RewardPlan.Grants) do
				if grant.UserId == player.UserId then
					local entry = aggregate.GrantDeliveryLedger
						and aggregate.GrantDeliveryLedger[grant.GrantId]
					if typeof(entry) == "table" and entry.State ~= "Applied" then
						hasGrant = true
						break
					end
				end
			end
			if hasGrant then
				attempted += 1
				local status = self:DeliverPending(matchId)
				if status ~= "Complete" then pending += 1 end
			end
		end
	end

	-- Durable inbox discovery survives MatchPlace shutdown. The inbox is only an
	-- index: never deliver until the immutable per-MatchId result/RewardPlan confirms
	-- the same GrantId, UserId and payload fingerprint.
	local inboxAttempted, inboxPending, inboxConflicts = 0, 0, 0
	if self._inbox ~= nil then
		local inboxStatus, entries = self._inbox:GetPending(player.UserId)
		if inboxStatus == "Found" and typeof(entries) == "table" then
			for _, inboxEntry in ipairs(entries) do
				local matchId = inboxEntry.MatchId
				local readStatus, aggregate = self._repository:GetResult(matchId)
				if readStatus == "Found" and typeof(aggregate) == "table"
					and typeof(aggregate.RewardPlan) == "table" then
					local grant = findGrant(aggregate.RewardPlan.Grants, inboxEntry.GrantId)
					if grant == nil then
						-- A finalized plan is immutable: a missing indexed grant is a conflict.
						self._inbox:MarkConflict(player.UserId, inboxEntry.GrantId,
							inboxEntry.PayloadFingerprint, "GrantMissingFromImmutableRewardPlan")
						inboxConflicts += 1
					elseif grant.UserId ~= player.UserId
						or grant.PayloadFingerprint ~= inboxEntry.PayloadFingerprint then
						self._inbox:MarkConflict(player.UserId, inboxEntry.GrantId,
							inboxEntry.PayloadFingerprint, "RewardInboxImmutableFingerprintMismatch")
						inboxConflicts += 1
					else
						local ledger = aggregate.GrantDeliveryLedger
						local ledgerEntry = typeof(ledger) == "table" and ledger[grant.GrantId] or nil
						if typeof(ledgerEntry) == "table" and ledgerEntry.State == "Applied" then
							if not self:_syncAppliedInboxEntries(aggregate) then inboxPending += 1 end
						elseif typeof(ledgerEntry) == "table" and ledgerEntry.State == "Conflict" then
							if not self:_syncAppliedInboxEntries(aggregate) then inboxPending += 1 end
							inboxConflicts += 1
						elseif ledgerEntry == nil then
							self._inbox:MarkConflict(player.UserId, grant.GrantId,
								inboxEntry.PayloadFingerprint, "ImmutableGrantLedgerEntryMissing")
							inboxConflicts += 1
						else
							if not visited[matchId] then
								visited[matchId] = true
								self:SetActiveMatch(matchId)
							end
							inboxAttempted += 1
							local deliveryStatus = self:DeliverPending(matchId)
						if deliveryStatus ~= "Complete" then inboxPending += 1 end
						end
					end
				else
					-- NotFound/Pending reads are deliberately left unresolved. A pre-result
					-- inbox entry is not authority to grant and may be a recoverable write.
					inboxPending += 1
				end
			end
		end
	end

	return if pending + inboxPending > 0 then "Pending"
		else if inboxConflicts > 0 then "RecoveryRequired" else "Reconciled", {
		AttemptedMatches = attempted + inboxAttempted,
		PendingMatches = pending + inboxPending,
		Conflicts = inboxConflicts,
	}, nil
end

function RewardService:GetStatus(matchId: string, grantId: string?)
	if not nonEmpty(matchId) then return nil end
	if grantId ~= nil then
		return self._lastFailure[matchId .. ":" .. grantId]
	end
	local readStatus, aggregate = self._repository:GetResult(matchId)
	if readStatus ~= "Found" or aggregate == nil then return nil end
	local total, applied, pending, conflicts = 0, 0, 0, 0
	for _, entry in pairs(aggregate.GrantDeliveryLedger or {}) do
		total += 1
		if entry.State == "Applied" then applied += 1
		elseif entry.State == "Conflict" then conflicts += 1
		else pending += 1 end
	end
	return { Total = total, Applied = applied, Pending = pending, Conflicts = conflicts }
end

function RewardService:DestroyMatch(matchId: string)
	if not nonEmpty(matchId) then return true end
	self._activeMatches[matchId] = nil
	self._delivering[matchId] = nil
	return true
end

function RewardService:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	table.clear(self._activeMatches)
	table.clear(self._delivering)
	return true
end

return RewardService
