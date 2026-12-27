--!strict
-- RUINED_SEASON | RoleService
-- Server-authoritative threat selection. Cross-server fairness is delegated to
-- an atomic HistoryStore compare-and-commit interface.

local RoleService = {}
RoleService.__index = RoleService

local THREAT_ROLE_BY_MAP = table.freeze({
	ForgottenValley = "DisasterController",
	HollowForest = "Warden",
})

local function isPlayer(players: any, player: any): boolean
	return typeof(player) == "Instance"
		and player:IsA("Player")
		and player.Parent == players
end

local function safeCopy(assignments: any): any
	local result = {}
	for userId, assignment in pairs(assignments) do
		result[userId] = {
			UserId = userId,
			Role = assignment.Role,
			ThreatRole = assignment.ThreatRole,
		}
	end
	return result
end

local function comparePriority(a: any, b: any): number
	if a.NeverThreat ~= b.NeverThreat then
		return if a.NeverThreat then 1 else -1
	end
	if a.LastThreatAt ~= b.LastThreatAt then
		return if a.LastThreatAt < b.LastThreatAt then 1 else -1
	end
	if a.WaitingSince ~= b.WaitingSince then
		return if a.WaitingSince < b.WaitingSince then 1 else -1
	end
	return 0
end

function RoleService.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.Players ~= nil, "PlayersRequired")
	assert(typeof(dependencies.Config) == "table", "ConfigRequired")
	assert(dependencies.HistoryStore ~= nil, "AtomicRoleHistoryStoreRequired")

	local self = setmetatable({}, RoleService)
	self._players = dependencies.Players
	self._config = dependencies.Config
	self._historyStore = dependencies.HistoryStore
	self._clock = dependencies.Clock or os.time
	self._random = dependencies.Random or Random.new()
	self._assignmentsByMatch = {}
	self._playerMatch = {}
	self._destroyed = false
	assert(typeof(self._clock) == "function", "InvalidClock")
	assert(typeof(self._random.NextInteger) == "function", "InvalidRandom")
	return self
end

function RoleService:_selectThreat(candidateUserIds: {number}, matchId: string, waitingSinceByUserId: any?)
	for _ = 1, 5 do
		local readOk, snapshot, readReason = pcall(function()
			return self._historyStore:GetSnapshot(candidateUserIds)
		end)
		if not readOk or typeof(snapshot) ~= "table"
			or typeof(snapshot.Version) ~= "table"
			or typeof(snapshot.Histories) ~= "table" then
			return nil, readReason or "RoleHistoryUnavailable"
		end

		local selectionOk, existingSelection, selectionReason = pcall(function()
			return self._historyStore:GetMatchSelection(matchId)
		end)
		if not selectionOk or selectionReason ~= nil then return nil, "RoleHistoryUnavailable" end
		if existingSelection ~= nil
			and (existingSelection.State == "Pending" or existingSelection.State == "Committed") then
			local selectedUserId = existingSelection.UserId
			local isEligible = false
			for _, userId in ipairs(candidateUserIds) do
				if userId == selectedUserId then isEligible = true break end
			end
			if not isEligible then return nil, "MatchSelectionRosterConflict" end
			local expectedVersion = snapshot.Version[tostring(selectedUserId)] or 0
			local commitOk, committed, committedUserId, commitReason = pcall(function()
				return self._historyStore:CommitSelection(
					expectedVersion,
					selectedUserId,
					matchId,
					self._clock()
				)
			end)
			if commitOk and committed then return committedUserId or selectedUserId, nil end
			if not commitOk then return nil, "RoleHistoryCommitFailed" end
			if commitReason ~= "VersionConflict" and commitReason ~= "MatchSelectionConflict" then
				return nil, commitReason or "RoleHistoryCommitFailed"
			end
			continue
		end

		local now = self._clock()
		local ranked = {}
		for _, userId in ipairs(candidateUserIds) do
			local history = snapshot.Histories[tostring(userId)] or {}
			table.insert(ranked, {
				UserId = userId,
				NeverThreat = (history.ThreatCount or 0) == 0,
				LastThreatAt = history.LastThreatAt or 0,
				WaitingSince = if typeof(waitingSinceByUserId) == "table"
					and typeof(waitingSinceByUserId[userId]) == "number"
					then waitingSinceByUserId[userId]
					else (history.WaitingSince or now),
			})
		end
		table.sort(ranked, function(a, b)
			return comparePriority(a, b) > 0
		end)
		local best = ranked[1]
		local tied = {}
		for _, candidate in ipairs(ranked) do
			if comparePriority(candidate, best) == 0 then
				table.insert(tied, candidate.UserId)
			else
				break
			end
		end
		table.sort(tied)
		local selectedUserId = tied[self._random:NextInteger(1, #tied)]
		local expectedVersion = snapshot.Version[tostring(selectedUserId)] or 0
		local commitOk, committed, committedUserId, commitReason = pcall(function()
			return self._historyStore:CommitSelection(
				expectedVersion,
				selectedUserId,
				matchId,
				now
			)
		end)
		if commitOk and committed then return committedUserId or selectedUserId, nil end
		if not commitOk then return nil, "RoleHistoryCommitFailed" end
		if commitReason ~= "VersionConflict" and commitReason ~= "MatchSelectionConflict" then
			return nil, commitReason or "RoleHistoryCommitFailed"
		end
	end
	return nil, "RoleHistoryBusy"
end

function RoleService:SelectThreatUserId(candidateUserIds: {number}, mapId: string, matchId: string, waitingSinceByUserId: any?)
	if self._destroyed then return nil, nil, "ServiceUnavailable" end
	if typeof(candidateUserIds) ~= "table" or #candidateUserIds < self._config.MinimumPlayers
		or #candidateUserIds > self._config.MaximumPlayers or THREAT_ROLE_BY_MAP[mapId] == nil
		or typeof(matchId) ~= "string" or matchId == "" then
		return nil, nil, "InvalidRoleSelection"
	end
	local seen = {}
	for _, userId in ipairs(candidateUserIds) do
		if typeof(userId) ~= "number" or userId <= 0 or userId % 1 ~= 0 or seen[userId] then
			return nil, nil, "InvalidCandidates"
		end
		seen[userId] = true
	end
	local selectedUserId, reason = self:_selectThreat(candidateUserIds, matchId, waitingSinceByUserId)
	if selectedUserId == nil then return nil, nil, reason or "ThreatSelectionFailed" end
	return selectedUserId, THREAT_ROLE_BY_MAP[mapId], nil
end

function RoleService:AssignRoles(players: any, mapId: string, matchId: string, waitingSinceByUserId: any?)
	if self._destroyed then return false, nil, "ServiceUnavailable" end
	if typeof(players) ~= "table" or typeof(matchId) ~= "string" or matchId == "" then
		return false, nil, "InvalidPlayers"
	end
	local threatRole = THREAT_ROLE_BY_MAP[mapId]
	if threatRole == nil then return false, nil, "InvalidMap" end
	if #players < self._config.MinimumPlayers or #players > self._config.MaximumPlayers then
		return false, nil, "InvalidMatchSize"
	end
	if self._assignmentsByMatch[matchId] ~= nil then
		return false, nil, "AssignmentAlreadyExists"
	end

	local candidateUserIds = {}
	local playerByUserId = {}
	local seen = {}
	for _, player in ipairs(players) do
		if not isPlayer(self._players, player) then return false, nil, "PlayerNotEligible" end
		local userId = player.UserId
		if typeof(userId) ~= "number" or userId <= 0 or userId % 1 ~= 0 then
			return false, nil, "InvalidPlayer"
		end
		if seen[userId] then return false, nil, "DuplicateUserId" end
		if self._playerMatch[userId] ~= nil then return false, nil, "AssignmentConflict" end
		seen[userId] = true
		playerByUserId[userId] = player
		table.insert(candidateUserIds, userId)
	end
	table.sort(candidateUserIds)

	local effectiveWaitingSince = {}
	for userId, player in pairs(playerByUserId) do
		local waitingSince = if typeof(waitingSinceByUserId) == "table"
			then waitingSinceByUserId[userId]
			else player:GetAttribute("RuinedSeasonLobbyJoinedAt")
		if typeof(waitingSince) == "number"
			and waitingSince == waitingSince
			and waitingSince ~= math.huge
			and waitingSince ~= -math.huge then
			effectiveWaitingSince[userId] = waitingSince
		end
	end
	local threatUserId, selectionReason = self:_selectThreat(candidateUserIds, matchId, effectiveWaitingSince)
	if threatUserId == nil or playerByUserId[threatUserId] == nil then
		return false, nil, selectionReason or "InvalidThreatSelection"
	end

	local assignments = {}
	for _, userId in ipairs(candidateUserIds) do
		local role = if userId == threatUserId then "Threat" else "Survivor"
		assignments[userId] = {
			UserId = userId,
			Player = playerByUserId[userId],
			Role = role,
			ThreatRole = if role == "Threat" then threatRole else nil,
		}
	end

	-- Commit the complete in-memory assignment only after the persistent
	-- fairness selection has been atomically committed.
	self._assignmentsByMatch[matchId] = assignments
	for userId in pairs(assignments) do
		self._playerMatch[userId] = matchId
	end
	return true, safeCopy(assignments), nil
end

local function validateFrozenAssignments(candidateUserIds: any, mapId: string, frozenAssignments: any)
	if typeof(candidateUserIds) ~= "table" or typeof(frozenAssignments) ~= "table" then
		return false, nil, "InvalidFrozenAssignments"
	end
	local expectedThreatRole = THREAT_ROLE_BY_MAP[mapId]
	if expectedThreatRole == nil then return false, nil, "InvalidMap" end
	local expected = {}
	local normalized = {}
	local threatCount = 0
	local survivorCount = 0
	for _, userId in ipairs(candidateUserIds) do
		if typeof(userId) ~= "number" or userId <= 0 or userId % 1 ~= 0 or expected[userId] then
			return false, nil, "InvalidRoster"
		end
		expected[userId] = true
		local frozen = frozenAssignments[tostring(userId)] or frozenAssignments[userId]
		if typeof(frozen) ~= "table" or (frozen.UserId ~= nil and frozen.UserId ~= userId) then
			return false, nil, "FrozenRoleMissing"
		end
		if frozen.Role == "Threat" then
			threatCount += 1
			if frozen.ThreatRole ~= expectedThreatRole then return false, nil, "FrozenThreatRoleMismatch" end
		elseif frozen.Role == "Survivor" then
			survivorCount += 1
			if frozen.ThreatRole ~= nil then return false, nil, "SurvivorHasThreatRole" end
		else
			return false, nil, "InvalidFrozenRole"
		end
		normalized[userId] = {
			UserId = userId,
			Role = frozen.Role,
			ThreatRole = frozen.ThreatRole,
		}
	end
	for key in pairs(frozenAssignments) do
		local userId = if typeof(key) == "number" then key else tonumber(key)
		if userId == nil or expected[userId] ~= true then return false, nil, "FrozenRoleOutsideRoster" end
	end
	if threatCount ~= 1 or survivorCount ~= #candidateUserIds - 1 then
		return false, nil, "InvalidFrozenRoleCardinality"
	end
	return true, normalized, nil
end

RoleService.ValidateFrozenAssignments = validateFrozenAssignments

function RoleService:ApplyFrozenAssignments(players: any, mapId: string, matchId: string, frozenAssignments: any)
	if self._destroyed then return false, nil, "ServiceUnavailable" end
	if typeof(players) ~= "table" or typeof(frozenAssignments) ~= "table"
		or typeof(matchId) ~= "string" or matchId == "" then
		return false, nil, "InvalidFrozenAssignments"
	end
	if #players < self._config.MinimumPlayers or #players > self._config.MaximumPlayers then
		return false, nil, "InvalidMatchSize"
	end
	if self._assignmentsByMatch[matchId] ~= nil then return false, nil, "AssignmentAlreadyExists" end

	local candidateUserIds = {}
	local playerByUserId = {}
	for _, player in ipairs(players) do
		if not isPlayer(self._players, player) then return false, nil, "PlayerNotEligible" end
		local userId = player.UserId
		if playerByUserId[userId] ~= nil or self._playerMatch[userId] ~= nil then
			return false, nil, "AssignmentConflict"
		end
		playerByUserId[userId] = player
		table.insert(candidateUserIds, userId)
	end
	local valid, normalized, validationReason = validateFrozenAssignments(candidateUserIds, mapId, frozenAssignments)
	if not valid then return false, nil, validationReason end

	local assignments = {}
	for userId, frozen in pairs(normalized) do
		assignments[userId] = {
			UserId = userId,
			Player = playerByUserId[userId],
			Role = frozen.Role,
			ThreatRole = frozen.ThreatRole,
		}
	end
	self._assignmentsByMatch[matchId] = assignments
	for userId in pairs(assignments) do self._playerMatch[userId] = matchId end
	return true, safeCopy(assignments), nil
end

function RoleService:GetPlayerRole(player: any)
	if typeof(player) ~= "Instance" or not player:IsA("Player") then return nil end
	local matchId = self._playerMatch[player.UserId]
	local assignments = matchId and self._assignmentsByMatch[matchId]
	local assignment = assignments and assignments[player.UserId]
	return assignment and assignment.Role or nil
end

function RoleService:GetAssignments(matchId: string)
	local assignments = self._assignmentsByMatch[matchId]
	if assignments == nil then return nil, "AssignmentsNotFound" end
	return safeCopy(assignments), nil
end

function RoleService:IsThreat(player: any): boolean
	return self:GetPlayerRole(player) == "Threat"
end

function RoleService:IsSurvivor(player: any): boolean
	return self:GetPlayerRole(player) == "Survivor"
end

function RoleService:ClearAssignments(matchId: string)
	local assignments = self._assignmentsByMatch[matchId]
	if assignments == nil then return true, nil end
	for userId in pairs(assignments) do
		if self._playerMatch[userId] == matchId then
			self._playerMatch[userId] = nil
		end
	end
	self._assignmentsByMatch[matchId] = nil
	return true, nil
end

function RoleService:GetAssignmentHistory(userId: number)
	if typeof(userId) ~= "number" or userId <= 0 or userId % 1 ~= 0 then
		return nil, "InvalidUserId"
	end
	local ok, history, reason = pcall(function()
		return self._historyStore:GetHistory(userId)
	end)
	if not ok then return nil, "RoleHistoryUnavailable" end
	return history, reason
end

function RoleService:FinalizeMatch(matchId: string)
	if typeof(matchId) ~= "string" or matchId == "" then return false, "InvalidMatchId" end
	local ok, success, reason = pcall(function()
		return self._historyStore:ClearMatchSelection(matchId)
	end)
	if not ok or success ~= true then return false, reason or "RoleHistoryCleanupPending" end
	return true, nil
end

function RoleService:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	table.clear(self._assignmentsByMatch)
	table.clear(self._playerMatch)
	return true
end

return RoleService
