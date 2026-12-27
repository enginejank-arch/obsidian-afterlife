--!strict
-- RUINED_SEASON | MatchService
-- Authoritative match phases, timers, outcome resolution, and disconnect routing.

local MatchService = {}
MatchService.__index = MatchService

local MapCatalog = require(script.Parent:WaitForChild("MapCatalog"))

local VALID_OUTCOMES = table.freeze({
	SurvivorVictory = true,
	ThreatVictory = true,
	Draw = true,
	InvalidMatch = true,
})

local ALLOWED_TRANSITIONS = table.freeze({
	Lobby = { Preparation = true, Results = true },
	Preparation = { Active = true, Results = true },
	Active = { Escalation = true, Results = true },
	Escalation = { FinalObjective = true, Results = true },
	FinalObjective = { Results = true },
	Results = { Returning = true },
	Returning = { Closed = true },
	Closed = {},
})

local function isInteger(value: any): boolean
	return typeof(value) == "number"
		and value == value
		and value ~= math.huge
		and value ~= -math.huge
		and value % 1 == 0
end

local function safeAssignments(assignments: any): any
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

function MatchService.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.Players ~= nil, "PlayersRequired")
	assert(typeof(dependencies.Config) == "table", "ConfigRequired")
	assert(dependencies.RoleService ~= nil, "RoleServiceRequired")
	assert(dependencies.MapLoader ~= nil, "MapLoaderRequired")
	assert(dependencies.ObjectiveService ~= nil, "ObjectiveServiceRequired")
	assert(dependencies.RewardService ~= nil, "RewardServiceRequired")
	assert(typeof(dependencies.DisconnectPolicy) == "function", "DisconnectPolicyRequired")

	local self = setmetatable({}, MatchService)
	self._players = dependencies.Players
	self._config = dependencies.Config
	self._roles = dependencies.RoleService
	self._mapLoader = dependencies.MapLoader
	self._objectives = dependencies.ObjectiveService
	self._rewards = dependencies.RewardService
	self._disconnectPolicy = dependencies.DisconnectPolicy
	self._clock = dependencies.Clock or os.time
	self._match = nil
	self._timerGeneration = 0
	self._destroyed = false
	self._resolving = false
	self._pendingOutcome = nil
	self._rewardAttempts = 0
	self._rewardRetryScheduled = false
	self._cleaned = false
	self.PhaseChanged = Instance.new("BindableEvent")
	self._objectiveConnection = self._objectives.ObjectiveChanged.Event:Connect(function(changeType, matchId)
		if changeType == "Completed" and self._match ~= nil and self._match.MatchId == matchId then
			self:EvaluateMatchOutcome()
		end
	end)
	assert(typeof(self._clock) == "function", "InvalidClock")
	local validConfig, reason = self._config.Validate(self._config)
	assert(validConfig, reason or "InvalidConfig")
	return self
end

function MatchService:_now(): number
	return self._clock()
end

function MatchService:_stopTimer()
	self._timerGeneration += 1
end

function MatchService:_snapshot()
	local match = self._match
	if match == nil then return nil end
	return {
		MatchId = match.MatchId,
		MapId = match.MapId,
		Phase = match.Phase,
		PhaseStartedAt = match.PhaseStartedAt,
		PhaseDeadline = match.PhaseDeadline,
		Outcome = match.Outcome,
		RosterUserIds = table.clone(match.RosterUserIds),
		ThreatUserId = match.ThreatUserId,
		ActiveSurvivorCount = match.ActiveSurvivorCount,
		Assignments = safeAssignments(match.Assignments),
	}
end

function MatchService:InitializeMatch(matchRecord: any)
	if self._destroyed then return false, nil, "ServiceUnavailable" end
	if self._match ~= nil then return false, nil, "MatchAlreadyInitialized" end
	if typeof(matchRecord) ~= "table"
		or typeof(matchRecord.MatchId) ~= "string"
		or typeof(matchRecord.MapId) ~= "string"
		or not MapCatalog.IsKnown(matchRecord.MapId)
		or not MapCatalog.IsRuntimeReady(matchRecord.MapId)
		or matchRecord.State ~= "Completed"
		or typeof(matchRecord.RosterUserIds) ~= "table"
		or typeof(matchRecord.Roster) ~= "table" then
		return false, nil, "InvalidMatchRecord"
	end
	if #matchRecord.RosterUserIds < self._config.MinimumPlayers
		or #matchRecord.RosterUserIds > self._config.MaximumPlayers
		or #matchRecord.Roster ~= #matchRecord.RosterUserIds then
		return false, nil, "InvalidMatchSize"
	end

	local players = {}
	local waitingSince = {}
	local roleEligibilityByUserId = {}
	local seen = {}
	local groups = {}
	local controllerCandidateCount = 0
	for _, entry in ipairs(matchRecord.Roster) do
		if typeof(entry) ~= "table" or not isInteger(entry.UserId) or seen[entry.UserId]
			or not isInteger(entry.JoinedAt) or entry.JoinedAt <= 0
			or typeof(entry.GroupId) ~= "string" or entry.GroupId == ""
			or not isInteger(entry.GroupGeneration) or entry.GroupGeneration < 1
			or (entry.GroupKind ~= "Party" and entry.GroupKind ~= "Solo")
			or (entry.RoleEligibility ~= "SurvivorOnly" and entry.RoleEligibility ~= "ControllerOrSurvivor") then
			return false, nil, "InvalidRoster"
		end
		if (entry.GroupKind == "Party" and entry.RoleEligibility ~= "SurvivorOnly")
			or (entry.GroupKind == "Solo" and entry.RoleEligibility ~= "ControllerOrSurvivor") then
			return false, nil, "InvalidRoleEligibility"
		end
		local group = groups[entry.GroupId]
		if group == nil then
			group = {
				GroupKind = entry.GroupKind,
				GroupGeneration = entry.GroupGeneration,
				RoleEligibility = entry.RoleEligibility,
				MemberCount = 0,
			}
			groups[entry.GroupId] = group
		elseif group.GroupKind ~= entry.GroupKind
			or group.GroupGeneration ~= entry.GroupGeneration
			or group.RoleEligibility ~= entry.RoleEligibility then
			return false, nil, "InconsistentPartySnapshot"
		end
		group.MemberCount += 1
		seen[entry.UserId] = true
		roleEligibilityByUserId[entry.UserId] = entry.RoleEligibility
		if entry.RoleEligibility == "ControllerOrSurvivor" then controllerCandidateCount += 1 end
		local player = self._players:GetPlayerByUserId(entry.UserId)
		if player == nil or player.Parent ~= self._players then
			return false, nil, "RosterIncomplete"
		end
		table.insert(players, player)
		waitingSince[entry.UserId] = entry.JoinedAt
	end
	for _, group in pairs(groups) do
		if (group.GroupKind == "Party" and (group.MemberCount < 2 or group.MemberCount > 3))
			or (group.GroupKind == "Solo" and group.MemberCount ~= 1) then
			return false, nil, "InvalidGroupSize"
		end
	end
	if controllerCandidateCount < 1 then return false, nil, "NoEligibleController" end
	if #players ~= #matchRecord.RosterUserIds then return false, nil, "InvalidRoster" end
	local seenRosterIds = {}
	for _, userId in ipairs(matchRecord.RosterUserIds) do
		if not isInteger(userId) or seenRosterIds[userId] or not seen[userId] then
			return false, nil, "InvalidRoster"
		end
		seenRosterIds[userId] = true
	end

	local mapLoaded, mapData, mapReason = self._mapLoader:LoadMap(matchRecord.MapId, matchRecord.MatchId)
	if not mapLoaded then return false, nil, mapReason end
	local objectivesInitialized, objectiveReason = self._objectives:InitializeObjectives(
		matchRecord.MapId,
		matchRecord.MatchId
	)
	if not objectivesInitialized then
		self._mapLoader:DestroyMap(matchRecord.MatchId)
		return false, nil, objectiveReason or "ObjectiveInitializationFailed"
	end

	local rolesAssigned, assignments, roleReason = self._roles:AssignRoles(
		players,
		matchRecord.MapId,
		matchRecord.MatchId,
		waitingSince,
		roleEligibilityByUserId
	)
	if not rolesAssigned then
		if typeof(self._objectives.ClearObjectives) == "function" then
			self._objectives:ClearObjectives(matchRecord.MatchId)
		end
		self._mapLoader:DestroyMap(matchRecord.MatchId)
		return false, nil, roleReason or "RoleAssignmentFailed"
	end

	local rosterSet, rosterReason = self._objectives:SetRoster(
		matchRecord.MatchId,
		matchRecord.RosterUserIds
	)
	if not rosterSet then
		self._roles:ClearAssignments(matchRecord.MatchId)
		self._objectives:ClearObjectives(matchRecord.MatchId)
		self._mapLoader:DestroyMap(matchRecord.MatchId)
		return false, nil, rosterReason or "ObjectiveRosterFailed"
	end

	local threatUserId = nil
	local activeSurvivorCount = 0
	for userId, assignment in pairs(assignments) do
		if assignment.Role == "Threat" then
			if threatUserId ~= nil then
				self._roles:ClearAssignments(matchRecord.MatchId)
				if typeof(self._objectives.ClearObjectives) == "function" then
					self._objectives:ClearObjectives(matchRecord.MatchId)
				end
				self._mapLoader:DestroyMap(matchRecord.MatchId)
				return false, nil, "MultipleThreats"
			end
			threatUserId = userId
		elseif assignment.Role == "Survivor" then
			activeSurvivorCount += 1
		end
	end
	if threatUserId == nil or activeSurvivorCount ~= #players - 1 then
		self._roles:ClearAssignments(matchRecord.MatchId)
		if typeof(self._objectives.ClearObjectives) == "function" then
			self._objectives:ClearObjectives(matchRecord.MatchId)
		end
		self._mapLoader:DestroyMap(matchRecord.MatchId)
		return false, nil, "InvalidRoleAssignments"
	end

	self._match = {
		MatchId = matchRecord.MatchId,
		MapId = matchRecord.MapId,
		Phase = "Lobby",
		PhaseStartedAt = self:_now(),
		PhaseDeadline = nil,
		Outcome = nil,
		RosterUserIds = table.clone(matchRecord.RosterUserIds),
		Assignments = assignments,
		ThreatUserId = threatUserId,
		ActiveSurvivorCount = activeSurvivorCount,
		DisconnectedUserIds = {},
		MapData = mapData,
	}
	return true, self:_snapshot(), nil
end

function MatchService:_schedulePhaseTimer(phase: string, duration: number)
	self:_stopTimer()
	local generation = self._timerGeneration
	local matchId = self._match.MatchId
	self._match.PhaseDeadline = self:_now() + duration
	task.delay(duration, function()
		if self._destroyed or self._match == nil
			or self._match.MatchId ~= matchId
			or self._timerGeneration ~= generation
			or self._match.Phase ~= phase then
			return
		end
		self:_onPhaseTimerExpired(phase)
	end)
end

function MatchService:_setPhase(nextPhase: string)
	local match = self._match
	if match == nil then return false, "MatchNotInitialized" end
	if not ALLOWED_TRANSITIONS[match.Phase] or ALLOWED_TRANSITIONS[match.Phase][nextPhase] ~= true then
		return false, "InvalidPhaseTransition"
	end
	match.Phase = nextPhase
	match.PhaseStartedAt = self:_now()
	match.PhaseDeadline = nil
	self:_stopTimer()
	self.PhaseChanged:Fire(nextPhase, self:_snapshot())

	local timings = self._config.MatchTimings
	if nextPhase == "Preparation" then
		self:_schedulePhaseTimer(nextPhase, timings.PreparationSeconds)
	elseif nextPhase == "Active" then
		self:_schedulePhaseTimer(nextPhase, timings.ActiveSeconds)
	elseif nextPhase == "Escalation" then
		self:_schedulePhaseTimer(nextPhase, timings.EscalationSeconds)
	elseif nextPhase == "FinalObjective" then
		self:_schedulePhaseTimer(nextPhase, timings.FinalObjectiveSeconds)
	elseif nextPhase == "Results" then
		self:_schedulePhaseTimer(nextPhase, timings.ResultsSeconds)
	elseif nextPhase == "Returning" then
		self:_schedulePhaseTimer(nextPhase, timings.ReturningSeconds)
	end
	if nextPhase == "Closed" then self:_cleanupMatch() end
	return true, nil
end

function MatchService:SetPhase(nextPhase: string)
	if self._destroyed then return false, "ServiceUnavailable" end
	return self:_setPhase(nextPhase)
end

function MatchService:StartMatch()
	if self._destroyed then return false, nil, "ServiceUnavailable" end
	if self._match == nil then return false, nil, "MatchNotInitialized" end
	if self._match.Phase ~= "Lobby" then return false, nil, "MatchAlreadyStarted" end
	local transitioned, reason = self:_setPhase("Preparation")
	if not transitioned then return false, nil, reason end
	return true, self:_snapshot(), nil
end

function MatchService:_onPhaseTimerExpired(phase: string)
	if self._match == nil then return end
	if phase == "Preparation" then
		self:_setPhase("Active")
	elseif phase == "Active" then
		self:_setPhase("Escalation")
	elseif phase == "Escalation" then
		self:_setPhase("FinalObjective")
	elseif phase == "FinalObjective" then
		self:ResolveMatch("ThreatVictory")
	elseif phase == "Results" then
		self:_setPhase("Returning")
	elseif phase == "Returning" then
		self:_setPhase("Closed")
		self:_cleanupMatch()
	end
end

function MatchService:EvaluateMatchOutcome()
	if self._destroyed then return false, "ServiceUnavailable" end
	if self._match == nil then return false, "MatchNotInitialized" end
	if self._match.Outcome ~= nil then return true, self._match.Outcome end
	local ok, outcomeSnapshot = pcall(function()
		return self._objectives:GetOutcomeSnapshot(self._match.MatchId)
	end)
	if not ok or typeof(outcomeSnapshot) ~= "table" then
		return false, "OutcomeUnavailable"
	end
	if outcomeSnapshot.SurvivorEscapeComplete == true then
		return self:ResolveMatch("SurvivorVictory")
	end
	if self._match.ActiveSurvivorCount <= 0 then
		return self:ResolveMatch("ThreatVictory")
	end
	if typeof(outcomeSnapshot.ActiveSurvivorCount) == "number" then
		self._match.ActiveSurvivorCount = math.min(
			self._match.ActiveSurvivorCount,
			math.max(0, outcomeSnapshot.ActiveSurvivorCount)
		)
		if self._match.ActiveSurvivorCount <= 0 then
			return self:ResolveMatch("ThreatVictory")
		end
	end
	return true, nil
end

function MatchService:_scheduleRewardRetry(outcome: string)
	if self._rewardRetryScheduled or self._destroyed or self._match == nil then return end
	if self._rewardAttempts >= self._config.RewardRecovery.MaxAttempts then
		self.PhaseChanged:Fire("RewardRecoveryExhausted", self:_snapshot())
		return
	end
	self._rewardRetryScheduled = true
	local matchId = self._match.MatchId
	task.delay(self._config.RewardRecovery.IntervalSeconds, function()
		self._rewardRetryScheduled = false
		if self._destroyed or self._match == nil or self._match.MatchId ~= matchId
			or self._pendingOutcome ~= outcome then
			return
		end
		self:ResolveMatch(outcome)
	end)
end

function MatchService:ResolveMatch(outcome: string)
	if self._destroyed then return false, "ServiceUnavailable" end
	if self._match == nil then return false, "MatchNotInitialized" end
	if self._match.Phase == "Returning" or self._match.Phase == "Closed" then
		return false, "MatchAlreadyClosed"
	end
	if not VALID_OUTCOMES[outcome] then return false, "InvalidOutcome" end
	if self._match.Outcome ~= nil then
		return self._match.Outcome == outcome, if self._match.Outcome == outcome then nil else "OutcomeAlreadyCommitted"
	end
	if self._pendingOutcome ~= nil and self._pendingOutcome ~= outcome then
		return false, "OutcomeAlreadyPending"
	end
	if self._resolving or self._rewardRetryScheduled then return false, "ResolutionPending" end
	if self._rewardAttempts >= self._config.RewardRecovery.MaxAttempts then
		return false, "RewardRetryLimitReached"
	end
	self._pendingOutcome = outcome
	self._resolving = true
	self:_stopTimer()

	local ok, granted, rewardReason = pcall(function()
		return self._rewards:AwardMatchRewards(self._match.MatchId, outcome, self:_snapshot())
	end)
	if not ok or granted ~= true then
		self._resolving = false
		self._rewardAttempts += 1
		self:_scheduleRewardRetry(outcome)
		return false, rewardReason or "RewardPending"
	end

	self._match.Outcome = outcome
	self._pendingOutcome = nil
	self._rewardAttempts = 0
	local transitioned, phaseReason = self:_setPhase("Results")
	self._resolving = false
	if not transitioned then return false, phaseReason end
	return true, nil
end

function MatchService:HandlePlayerRemoving(player: any)
	if self._match == nil or typeof(player) ~= "Instance" or not player:IsA("Player") then
		return true, nil
	end
	local userId = player.UserId
	if self._match.Assignments[userId] == nil then return true, nil end
	if self._match.DisconnectedUserIds[userId] then return true, nil end
	self._match.DisconnectedUserIds[userId] = true

	local assignment = self._match.Assignments[userId]
	if assignment.Role == "Threat" then
		local ok, policyOutcome = pcall(
			self._disconnectPolicy,
			self._match.MatchId,
			userId,
			self._match.Phase
		)
		if not ok or not VALID_OUTCOMES[policyOutcome] then
			return false, "ThreatDisconnectPolicyFailed"
		end
		self._match.DisconnectedUserIds[userId] = true
		return self:ResolveMatch(policyOutcome)
	end

	self._match.DisconnectedUserIds[userId] = true
	self._match.ActiveSurvivorCount = math.max(0, self._match.ActiveSurvivorCount - 1)
	return self:EvaluateMatchOutcome()
end

function MatchService:GetPhase()
	return self._match and self._match.Phase or nil
end

function MatchService:GetMatchSnapshot()
	if self._match == nil then return nil, "MatchNotInitialized" end
	return self:_snapshot(), nil
end

function MatchService:_cleanupMatch()
	if self._cleaned or self._match == nil then return true end
	self._cleaned = true
	if typeof(self._objectives.ClearObjectives) == "function" then
		pcall(function() self._objectives:ClearObjectives(self._match.MatchId) end)
	end
	pcall(function() self._roles:ClearAssignments(self._match.MatchId) end)
	pcall(function() self._roles:FinalizeMatch(self._match.MatchId) end)
	pcall(function() self._mapLoader:DestroyMap(self._match.MatchId) end)
	return true
end

function MatchService:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	self:_stopTimer()
	if self._match ~= nil and not self._cleaned then
		if typeof(self._objectives.ClearObjectives) == "function" then
			pcall(function() self._objectives:ClearObjectives(self._match.MatchId) end)
		end
		pcall(function() self._roles:ClearAssignments(self._match.MatchId) end)
		-- Preserve the durable match selection if shutdown interrupts an active
		-- match. Only the Closed phase calls FinalizeMatch and removes it.
		pcall(function() self._mapLoader:DestroyMap(self._match.MatchId) end)
	end
	self._match = nil
	if self._objectiveConnection then
		self._objectiveConnection:Disconnect()
		self._objectiveConnection = nil
	end
	self.PhaseChanged:Destroy()
	return true
end

return MatchService
