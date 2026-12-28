--!strict
-- RUINED_SEASON | RoleHistoryStore
-- Persistent per-user threat history with compare-and-commit selection.
-- A stale concurrent match cannot commit the same candidate from an old version.

local PerformanceDiagnostics = require(script.Parent:WaitForChild("PerformanceDiagnostics"))

local RoleHistoryStore = {}
RoleHistoryStore.__index = RoleHistoryStore

local function keyFor(userId: number): string
	return "U_" .. tostring(userId)
end

local function defaultRecord()
	return {
		Version = 0,
		ThreatCount = 0,
		LastThreatAt = 0,
		LastThreatMatchId = nil,
		WaitingSince = 0,
	}
end

local function safeNonNegativeInteger(value: any, fallback: number): number
	if typeof(value) ~= "number" or value ~= value or value == math.huge
		or value == -math.huge or value < 0 or value % 1 ~= 0 then
		return fallback
	end
	return value
end

local function safeTimestamp(value: any): number
	if typeof(value) ~= "number" or value ~= value or value == math.huge
		or value == -math.huge or value < 0 then
		return 0
	end
	return value
end

local function copyRecord(record: any)
	local source = if typeof(record) == "table" then record else defaultRecord()
	return {
		Version = safeNonNegativeInteger(source.Version, 0),
		ThreatCount = safeNonNegativeInteger(source.ThreatCount, 0),
		LastThreatAt = safeTimestamp(source.LastThreatAt),
		LastThreatMatchId = if typeof(source.LastThreatMatchId) == "string" then source.LastThreatMatchId else nil,
		WaitingSince = safeTimestamp(source.WaitingSince),
	}
end

function RoleHistoryStore.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.DataStoreService ~= nil, "DataStoreServiceRequired")
	local self = setmetatable({}, RoleHistoryStore)
	self._clock = dependencies.Clock or os.time
-- Persisted legacy DataStore identifier retained for player/match continuity; do not rename without a staged data migration.
	self._store = dependencies.DataStoreService:GetDataStore("AFTERLIFE_RoleHistory_v1")
	self._destroyed = false
	assert(typeof(self._clock) == "function", "InvalidClock")
	return self
end

function RoleHistoryStore:_getAsync(key: string)
	if PerformanceDiagnostics.Enabled then
		return PerformanceDiagnostics.Measure("RoleHistoryStore.GetAsync", function()
			return pcall(function() return self._store:GetAsync(key) end)
		end)
	end
	return pcall(function() return self._store:GetAsync(key) end)
end

function RoleHistoryStore:_updateAsync(key: string, transform: (any) -> any)
	if PerformanceDiagnostics.Enabled then
		return PerformanceDiagnostics.Measure("RoleHistoryStore.UpdateAsync", function()
			return pcall(function() return self._store:UpdateAsync(key, transform) end)
		end)
	end
	return pcall(function() return self._store:UpdateAsync(key, transform) end)
end

function RoleHistoryStore:_removeAsync(key: string)
	if PerformanceDiagnostics.Enabled then
		return PerformanceDiagnostics.Measure("RoleHistoryStore.RemoveAsync", function()
			return pcall(function() self._store:RemoveAsync(key) end)
		end)
	end
	return pcall(function() self._store:RemoveAsync(key) end)
end

function RoleHistoryStore:GetSnapshot(candidateUserIds: {number})
	if self._destroyed then return nil, "StoreUnavailable" end
	if typeof(candidateUserIds) ~= "table" then return nil, "InvalidCandidates" end
	local histories = {}
	local versions = {}
	local seen = {}
	if PerformanceDiagnostics.Enabled then
		PerformanceDiagnostics.Increment("RoleHistoryStore.SnapshotCandidates", #candidateUserIds)
	end
	for _, userId in ipairs(candidateUserIds) do
		if typeof(userId) ~= "number" or userId <= 0 or userId % 1 ~= 0 or seen[userId] then
			return nil, "InvalidCandidates"
		end
		seen[userId] = true
		local record = nil
		local lastError = nil
		for attempt = 1, 3 do
			if PerformanceDiagnostics.Enabled then
				PerformanceDiagnostics.Increment("RoleHistoryStore.SnapshotReadAttempts")
			end
			local ok, result = self:_getAsync(keyFor(userId))
			if ok then
				record = result
				lastError = nil
				break
			end
			lastError = result
			if PerformanceDiagnostics.Enabled then
				PerformanceDiagnostics.Increment("RoleHistoryStore.SnapshotReadFailures")
			end
			if attempt < 3 then task.wait(attempt) end
		end
		if lastError ~= nil then return nil, "RoleHistoryUnavailable" end
		local history = copyRecord(record)
		histories[tostring(userId)] = history
		versions[tostring(userId)] = history.Version
	end
	return {
		Version = versions,
		Histories = histories,
	}, nil
end

function RoleHistoryStore:GetMatchSelection(matchId: string)
	if self._destroyed then return nil, "StoreUnavailable" end
	if typeof(matchId) ~= "string" or matchId == "" then return nil, "InvalidMatchId" end
	local ok, record = self:_getAsync("M_" .. matchId)
	if not ok then return nil, "RoleHistoryUnavailable" end
	if typeof(record) ~= "table" then return nil, nil end
	return {
		UserId = record.UserId,
		State = record.State,
	}, nil
end

function RoleHistoryStore:CommitSelection(expectedVersion: number, selectedUserId: number, matchId: string, assignedAt: number)
	if self._destroyed then return false, nil, "StoreUnavailable" end
	if typeof(expectedVersion) ~= "number" or expectedVersion < 0 or expectedVersion % 1 ~= 0
		or typeof(selectedUserId) ~= "number" or selectedUserId <= 0 or selectedUserId % 1 ~= 0
		or typeof(matchId) ~= "string" or matchId == ""
		or typeof(assignedAt) ~= "number" or assignedAt ~= assignedAt
		or assignedAt == math.huge or assignedAt == -math.huge then
		return false, nil, "InvalidSelection"
	end

	local matchKey = "M_" .. matchId
	local claim = nil
	local claimError = nil
	local claimAllowed = false
	local claimOk, claimResult = self:_updateAsync(matchKey, function(previous)
		claimAllowed = false
		if previous == nil or previous.State == "Retryable" then
			claimAllowed = true
			return {
				UserId = selectedUserId,
				State = "Pending",
				CreatedAt = assignedAt,
			}
		end
		if previous.UserId == selectedUserId then
			claimAllowed = true
		end
		return previous
	end)
	if claimOk then
		claim = claimResult
	else
		claimError = claimResult
	end
	if claimError ~= nil or claim == nil then return false, nil, "PersistencePending" end
	if not claimAllowed then
		if claim.State == "Committed" and claim.UserId == selectedUserId then
			return true, claim.UserId, nil
		end
		return false, nil, "MatchSelectionConflict"
	end
	if claim.UserId ~= selectedUserId then return false, nil, "MatchSelectionConflict" end
	if claim.State == "Committed" then return true, selectedUserId, nil end

	local latest = nil
	local lastError = nil
	local versionConflict = false
	for attempt = 1, 3 do
		versionConflict = false
		local ok, result = self:_updateAsync(keyFor(selectedUserId), function(previous)
			versionConflict = false
			local current = copyRecord(previous)
			if current.LastThreatMatchId == matchId then
				return current
			end
			if current.Version ~= expectedVersion then
				versionConflict = true
				return current
			end
			current.Version += 1
			current.ThreatCount += 1
			current.LastThreatAt = assignedAt
			current.LastThreatMatchId = matchId
			current.WaitingSince = assignedAt
			return current
		end)
		if ok then
			latest = result
			lastError = nil
			break
		end
		lastError = result
		if attempt < 3 then task.wait(attempt) end
	end
	if lastError ~= nil or latest == nil then return false, nil, "PersistencePending" end
	if latest.LastThreatMatchId ~= matchId then
		if versionConflict then
			self:_updateAsync(matchKey, function(previous)
				if previous and previous.UserId == selectedUserId and previous.State == "Pending" then
					local nextRecord = table.clone(previous)
					nextRecord.State = "Retryable"
					return nextRecord
				end
				return previous
			end)
			return false, nil, "VersionConflict"
		end
		return false, nil, "PersistencePending"
	end

	local finalizedOk, finalized = self:_updateAsync(matchKey, function(previous)
		if previous and previous.UserId == selectedUserId then
			local nextRecord = table.clone(previous)
			nextRecord.State = "Committed"
			nextRecord.CommittedAt = assignedAt
			return nextRecord
		end
		return previous
	end)
	if finalizedOk and finalized and finalized.UserId == selectedUserId and finalized.State == "Committed" then
		return true, selectedUserId, nil
	end
	-- The per-user history already contains MatchId, so a retry is idempotent
	-- and can finish the match-selection record without double-incrementing.
	return false, nil, "PersistencePending"
end

function RoleHistoryStore:GetHistory(userId: number)
	if self._destroyed then return nil, "StoreUnavailable" end
	if typeof(userId) ~= "number" or userId <= 0 or userId % 1 ~= 0 then
		return nil, "InvalidUserId"
	end
	local ok, record = self:_getAsync(keyFor(userId))
	if not ok then return nil, "RoleHistoryUnavailable" end
	return copyRecord(record), nil
end

function RoleHistoryStore:ClearMatchSelection(matchId: string)
	if self._destroyed then return false, "StoreUnavailable" end
	if typeof(matchId) ~= "string" or matchId == "" then return false, "InvalidMatchId" end
	local ok, err = self:_removeAsync("M_" .. matchId)
	if not ok then return false, "PersistencePending" end
	return true, nil
end

function RoleHistoryStore:Destroy()
	self._destroyed = true
	return true
end

return RoleHistoryStore
