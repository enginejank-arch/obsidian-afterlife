--!strict
-- RUINED SEASON | RewardInboxRepository
-- Durable per-user discovery index for unpaid match grants.
-- MatchResultsRepository remains the authoritative result/plan/grant ledger.
-- Inbox entries are published before result finalization; they never authorize a grant
-- by themselves. Delivery must re-read the immutable match aggregate and use a live
-- PlayerDataService profile lease.

local Repository = {}
Repository.__index = Repository

local function positiveInteger(value: any): boolean
	return typeof(value) == "number" and value == value and value > 0
		and value < math.huge and value % 1 == 0
end
local function nonEmpty(value: any): boolean
	return typeof(value) == "string" and value ~= ""
end
local function isFinite(value: any): boolean
	return typeof(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function copyEntry(entry: any)
	return {
		UserId = entry.UserId,
		MatchId = entry.MatchId,
		GrantId = entry.GrantId,
		PayloadFingerprint = entry.PayloadFingerprint,
		State = entry.State,
		CreatedAt = entry.CreatedAt,
		AppliedAt = entry.AppliedAt,
		ProfileRevision = entry.ProfileRevision,
		LastReason = entry.LastReason,
	}
end

local function defaultRecord(userId: number, schemaVersion: string)
	return {
		SchemaVersion = schemaVersion,
		UserId = userId,
		Revision = 0,
		Entries = {},
		LastUpdatedAt = os.time(),
	}
end

local function normalizeRecord(previous: any, userId: number, schemaVersion: string)
	if previous == nil then return defaultRecord(userId, schemaVersion), nil end
	if typeof(previous) ~= "table" or previous.SchemaVersion ~= schemaVersion
		or previous.UserId ~= userId or typeof(previous.Entries) ~= "table"
		or not positiveInteger(previous.Revision) and previous.Revision ~= 0 then
		return nil, "RewardInboxRecordInvalid"
	end
	local normalized = {
		SchemaVersion = schemaVersion,
		UserId = userId,
		Revision = previous.Revision,
		Entries = {},
		LastUpdatedAt = if isFinite(previous.LastUpdatedAt) then previous.LastUpdatedAt else os.time(),
	}
	for grantId, entry in pairs(previous.Entries) do
		if not nonEmpty(grantId) or typeof(entry) ~= "table"
			or entry.UserId ~= userId or not nonEmpty(entry.MatchId)
			or entry.GrantId ~= grantId or not nonEmpty(entry.PayloadFingerprint)
			or (entry.State ~= "Pending" and entry.State ~= "Applied" and entry.State ~= "Conflict") then
			return nil, "RewardInboxEntryInvalid"
		end
		normalized.Entries[grantId] = copyEntry(entry)
	end
	return normalized, nil
end

function Repository.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.Store ~= nil and typeof(dependencies.Store.UpdateAsync) == "function"
		and typeof(dependencies.Store.GetAsync) == "function", "RewardInboxStoreRequired")
	assert(nonEmpty(dependencies.SchemaVersion), "RewardInboxSchemaVersionRequired")
	local self = setmetatable({}, Repository)
	self._store = dependencies.Store
	self._schemaVersion = dependencies.SchemaVersion
	self._keyBuilder = dependencies.KeyBuilder or function(userId: number)
		return "U_" .. tostring(userId)
	end
	self._clock = dependencies.Clock or os.time
	self._queues = {}
	self._destroyed = false
	assert(typeof(self._keyBuilder) == "function" and typeof(self._clock) == "function", "InvalidDependencies")
	return self
end

function Repository:_key(userId: number): string?
	if not positiveInteger(userId) then return nil end
	local ok, key = pcall(self._keyBuilder, userId)
	if not ok or not nonEmpty(key) or #key > 50 then return nil end
	return key
end

function Repository:_serialize(userId: number, operation: () -> (any, any?, any?))
	local queue = self._queues[userId]
	if queue == nil then
		self._queues[userId] = { Busy = true, Waiters = {} }
	else
		local event = Instance.new("BindableEvent")
		table.insert(queue.Waiters, event)
		event.Event:Wait()
		event:Destroy()
		local active = self._queues[userId]
		if self._destroyed or active == nil then
			return "Unavailable", nil, "ServiceUnavailable"
		end
		active.Busy = true
	end
	if self._destroyed then return "Unavailable", nil, "ServiceUnavailable" end
	local ok, status, value, reason = pcall(operation)
	local active = self._queues[userId]
	if active ~= nil then
		local nextEvent = table.remove(active.Waiters, 1)
		if nextEvent ~= nil then
			active.Busy = false
			task.defer(function() nextEvent:Fire() end)
		else
			self._queues[userId] = nil
		end
	end
	if not ok then return "Pending", nil, tostring(status) end
	return status, value, reason
end

function Repository:_read(userId: number)
	local key = self:_key(userId)
	if key == nil then return "Invalid", nil, "InvalidUserId" end
	-- Bypass local cache so a later session can see a newly published inbox entry.
	local options = Instance.new("DataStoreGetOptions")
	options.UseCache = false
	local ok, raw = pcall(function() return self._store:GetAsync(key, options) end)
	if not ok then return "Pending", nil, "RewardInboxReadPending" end
	local record, reason = normalizeRecord(raw, userId, self._schemaVersion)
	if record == nil then return "Conflict", nil, reason end
	return "Found", record, nil
end

function Repository:Publish(userId: number, matchId: string, grant: any)
	if self._destroyed then return "Unavailable", nil, "ServiceUnavailable" end
	if not positiveInteger(userId) or not nonEmpty(matchId) or #matchId > 64
		or typeof(grant) ~= "table" or grant.UserId ~= userId or grant.MatchId ~= matchId
		or not nonEmpty(grant.GrantId) or not nonEmpty(grant.PayloadFingerprint) then
		return "Invalid", nil, "InvalidRewardInboxEnvelope"
	end
	local key = self:_key(userId)
	if key == nil then return "Invalid", nil, "InvalidUserId" end
	return self:_serialize(userId, function()
		local decision = "Pending"
		local decisionReason = nil
		local ok, updated = pcall(function()
			return self._store:UpdateAsync(key, function(previous)
				decision = "Pending"
				decisionReason = nil
				local current, normalizeReason = normalizeRecord(previous, userId, self._schemaVersion)
				if current == nil then
					decision = "Conflict"
					decisionReason = normalizeReason
					return previous
				end
				local existing = current.Entries[grant.GrantId]
				if existing ~= nil then
					if existing.MatchId ~= matchId or existing.PayloadFingerprint ~= grant.PayloadFingerprint then
						decision = "Conflict"
						decisionReason = "RewardInboxGrantFingerprintConflict"
						return current
					end
					decision = if existing.State == "Conflict" then "Conflict" else "AlreadyPublished"
					decisionReason = existing.LastReason
					return current
				end
				local nextRecord = table.clone(current)
				nextRecord.Entries = table.clone(current.Entries)
			nextRecord.Entries[grant.GrantId] = {
					UserId = userId,
					MatchId = matchId,
					GrantId = grant.GrantId,
					PayloadFingerprint = grant.PayloadFingerprint,
					State = "Pending",
					CreatedAt = self._clock(),
				}
				nextRecord.Revision = current.Revision + 1
				nextRecord.LastUpdatedAt = self._clock()
				decision = "Published"
				return nextRecord
			end)
		end)
		if not ok then return "Pending", nil, "RewardInboxPublishOutcomeUnknown" end
		return decision, updated, decisionReason
	end)
end

function Repository:PublishPlan(matchId: string, rewardPlan: any)
	if self._destroyed then return "Unavailable", nil, "ServiceUnavailable" end
	if not nonEmpty(matchId) or typeof(rewardPlan) ~= "table"
		or rewardPlan.MatchId ~= matchId or typeof(rewardPlan.Grants) ~= "table" then
		return "Invalid", nil, "InvalidRewardPlan"
	end
	local published, already, pending = 0, 0, 0
	for _, grant in ipairs(rewardPlan.Grants) do
		if typeof(grant) ~= "table" then return "Conflict", nil, "InvalidRewardGrant" end
		local status, _, reason = self:Publish(grant.UserId, matchId, grant)
		if status == "Published" then published += 1
		elseif status == "AlreadyPublished" then already += 1
		elseif status == "Pending" or status == "Unavailable" then pending += 1
		else return "Conflict", nil, reason or status end
	end
	if pending > 0 then return "Pending", { Published = published, AlreadyPublished = already, Pending = pending }, "RewardInboxPublicationPending" end
	return "Published", { Published = published, AlreadyPublished = already, Pending = 0 }, nil
end

function Repository:GetPending(userId: number)
	if self._destroyed then return "Unavailable", nil, "ServiceUnavailable" end
	local status, record, reason = self:_read(userId)
	if status ~= "Found" or record == nil then return status, nil, reason end
	local entries = {}
	for _, entry in pairs(record.Entries) do
		if entry.State == "Pending" then table.insert(entries, copyEntry(entry)) end
	end
	table.sort(entries, function(a, b)
		if a.CreatedAt == b.CreatedAt then return a.GrantId < b.GrantId end
		return a.CreatedAt < b.CreatedAt
	end)
	return "Found", entries, nil
end

function Repository:MarkApplied(userId: number, grantId: string, fingerprint: string, profileRevision: number)
	if self._destroyed then return "Unavailable", nil, "ServiceUnavailable" end
	if not positiveInteger(userId) or not nonEmpty(grantId) or not nonEmpty(fingerprint)
		or not isFinite(profileRevision) or profileRevision < 0 then
		return "Invalid", nil, "InvalidRewardInboxApplication"
	end
	local key = self:_key(userId)
	if key == nil then return "Invalid", nil, "InvalidUserId" end
	return self:_serialize(userId, function()
		local decision, decisionReason = "Pending", nil
		local ok, updated = pcall(function()
			return self._store:UpdateAsync(key, function(previous)
				decision, decisionReason = "Pending", nil
				local current, normalizeReason = normalizeRecord(previous, userId, self._schemaVersion)
				if current == nil then decision, decisionReason = "Conflict", normalizeReason; return previous end
				local existing = current.Entries[grantId]
				if existing == nil then decision, decisionReason = "NotFound", "RewardInboxEntryMissing"; return current end
				if existing.PayloadFingerprint ~= fingerprint then
					decision, decisionReason = "Conflict", "RewardInboxFingerprintMismatch"
					return current
				end
				if existing.State == "Applied" then decision = "AlreadyApplied"; return current end
				if existing.State == "Conflict" then decision, decisionReason = "Conflict", existing.LastReason; return current end
				local nextRecord = table.clone(current)
				nextRecord.Entries = table.clone(current.Entries)
				local nextEntry = table.clone(existing)
				nextEntry.State = "Applied"
				nextEntry.AppliedAt = self._clock()
				nextEntry.ProfileRevision = profileRevision
				nextEntry.LastReason = nil
				nextRecord.Entries[grantId] = nextEntry
				nextRecord.Revision = current.Revision + 1
				nextRecord.LastUpdatedAt = self._clock()
				decision = "Applied"
				return nextRecord
			end)
		end)
		if not ok then return "Pending", nil, "RewardInboxApplyOutcomeUnknown" end
		return decision, updated, decisionReason
	end)
end

function Repository:MarkConflict(userId: number, grantId: string, fingerprint: string, reasonCode: string)
	if self._destroyed then return "Unavailable", nil, "ServiceUnavailable" end
	if not positiveInteger(userId) or not nonEmpty(grantId) or not nonEmpty(fingerprint)
		or not nonEmpty(reasonCode) then return "Invalid", nil, "InvalidRewardInboxConflict" end
	local key = self:_key(userId)
	if key == nil then return "Invalid", nil, "InvalidUserId" end
	return self:_serialize(userId, function()
		local decision, decisionReason = "Pending", nil
		local ok, updated = pcall(function()
			return self._store:UpdateAsync(key, function(previous)
				decision, decisionReason = "Pending", nil
				local current, normalizeReason = normalizeRecord(previous, userId, self._schemaVersion)
				if current == nil then decision, decisionReason = "Conflict", normalizeReason; return previous end
				local existing = current.Entries[grantId]
				if existing == nil then decision, decisionReason = "NotFound", "RewardInboxEntryMissing"; return current end
				if existing.PayloadFingerprint ~= fingerprint then decision, decisionReason = "Conflict", "RewardInboxFingerprintMismatch"; return current end
				local nextRecord = table.clone(current)
				nextRecord.Entries = table.clone(current.Entries)
				local nextEntry = table.clone(existing)
				nextEntry.State = "Conflict"
				nextEntry.LastReason = reasonCode
				nextRecord.Entries[grantId] = nextEntry
				nextRecord.Revision = current.Revision + 1
				nextRecord.LastUpdatedAt = self._clock()
				decision = "Conflict"
				decisionReason = reasonCode
				return nextRecord
			end)
		end)
		if not ok then return "Pending", nil, "RewardInboxConflictOutcomeUnknown" end
		return decision, updated, decisionReason
	end)
end

function Repository:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	-- Wake queued callers so shutdown cannot strand a coroutine waiting on a
	-- per-UserId FIFO event. Any in-flight DataStore outcome remains idempotent.
	for _, queue in pairs(self._queues) do
		for _, event in ipairs(queue.Waiters) do
			pcall(function() event:Fire() end)
		end
	end
	table.clear(self._queues)
	return true
end

return Repository
