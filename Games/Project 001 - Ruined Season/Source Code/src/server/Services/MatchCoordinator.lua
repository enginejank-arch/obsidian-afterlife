--!strict
-- RUINED_SEASON | MatchCoordinator
-- Owns start preparation and transfer orchestration. Backend state is authoritative
-- for transfer reconciliation; LobbyService remains the only lobby-state owner.

local MatchCoordinator = {}
MatchCoordinator.__index = MatchCoordinator

local function operationKey(lobbyId: string, startToken: string): string
	return lobbyId .. ":" .. startToken
end

function MatchCoordinator.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.LobbyService ~= nil, "LobbyServiceRequired")
	assert(dependencies.Backend ~= nil, "BackendRequired")
	assert(dependencies.Players ~= nil, "PlayersRequired")
	assert(typeof(dependencies.Config) == "table", "ConfigRequired")

	local self = setmetatable({}, MatchCoordinator)
	self._lobbies = dependencies.LobbyService
	self._backend = dependencies.Backend
	self._players = dependencies.Players
	self._config = dependencies.Config
	self._jobId = dependencies.JobId or game.JobId
	self._placeId = dependencies.PlaceId or game.PlaceId
	self._logger = dependencies.Logger
	self._accepting = {}
	self._inFlight = {}
	self._prepared = {}
	self._snapshots = {}
	self._watchingStart = {}
	self._watchingTransfer = {}
	self._destroyed = false
	return self
end

function MatchCoordinator:_isAvailable(): boolean
	return not self._destroyed
end

function MatchCoordinator:_log(eventName: string, reason: string?)
	if typeof(self._logger) == "function" then
		task.defer(function()
			pcall(self._logger, eventName, reason)
		end)
	end
end

function MatchCoordinator:_watchStart(player: any, lobbyId: string, startToken: string)
	local key = operationKey(lobbyId, startToken)
	if self._watchingStart[key] then return end
	self._watchingStart[key] = true
	task.spawn(function()
		local attempts = self._config.TransferRecovery.StartReconcileAttempts
		local interval = self._config.TransferRecovery.IntervalSeconds
		local resolved = false
		for _ = 1, attempts do
			task.wait(interval)
			if not self:_isAvailable() then break end
			local status, prepared, reason = self:ReconcileStart(lobbyId, startToken)
			if status == "Accepted" and prepared ~= nil then
				local validateOk, valid, snapshot = pcall(function()
					return self._lobbies:ValidateStartToken(lobbyId, startToken, nil)
				end)
				if validateOk and valid then
					self._prepared[key] = prepared
					self._snapshots[key] = snapshot
					self:BeginTransfer(lobbyId, startToken, prepared, snapshot)
				end
				resolved = true
				break
			elseif status == "Rejected" then
				local validateOk, valid, snapshot = pcall(function()
					return self._lobbies:ValidateStartToken(lobbyId, startToken, nil)
				end)
				if validateOk and valid and player.Parent == self._players then
					pcall(function() self._lobbies:CancelStart(player, snapshot.Revision) end)
				end
				resolved = true
				break
			elseif status ~= "Pending" then
				self:_log("UnexpectedStartReconcileStatus", tostring(status))
				break
			end
			if reason ~= nil then self:_log("StartReconcilePending", tostring(reason)) end
		end
		if not resolved and self:_isAvailable() then
			self:_log("StartReconcileWindowExhausted", lobbyId)
		end
		self._watchingStart[key] = nil
	end)
end

function MatchCoordinator:_watchTransfer(lobbyId: string, startToken: string)
	local key = operationKey(lobbyId, startToken)
	if self._watchingTransfer[key] then return end
	self._watchingTransfer[key] = true
	task.spawn(function()
		local attempts = self._config.TransferRecovery.TransferReconcileAttempts
		local interval = self._config.TransferRecovery.IntervalSeconds
		local resolved = false
		for _ = 1, attempts do
			task.wait(interval)
			if not self:_isAvailable() then break end
			local reconcileOk, status, reason = pcall(function()
				return self._backend:ReconcileTransfer(lobbyId, startToken)
			end)
			if not reconcileOk then
				status = "Pending"
				reason = "BackendUnavailable"
			end
			if status == "Completed" then
				local completeOk, completed, completeReason = pcall(function()
					return self:_completeLobby(lobbyId, startToken)
				end)
				if not completeOk or not completed then
					self:_log("LobbyCompletionPending", tostring(completeReason))
				else
					resolved = true
					break
				end
			elseif status == "NotLaunched" then
				local prepared = self._prepared[key]
				local validateOk, valid, snapshot = pcall(function()
					return self._lobbies:ValidateStartToken(lobbyId, startToken, nil)
				end)
				if prepared ~= nil and validateOk and valid then
					self._snapshots[key] = snapshot
					self:BeginTransfer(lobbyId, startToken, prepared, snapshot)
				else
					resolved = true
					break
				end
			elseif status == "Launched" or status == "Pending" then
				local prepared = self._prepared[key]
				if prepared ~= nil then
					local retryCallOk, retryOk, retryReason = pcall(function()
						return self._backend:RetryFailedPlayers(
							lobbyId,
							startToken,
							prepared
						)
					end)
					if not retryCallOk or (not retryOk and retryReason ~= "Pending") then
						self:_log("PartialTransferRetryPending", tostring(retryReason))
					end
				end
			elseif status == "RetryLimitReached" then
				self:_log("TransferRetryLimitReached", tostring(reason or lobbyId))
				resolved = true
				break
			else
				self:_log("UnexpectedTransferReconcileStatus", tostring(reason or status))
				resolved = true
				break
			end
		end
		if not resolved and self:_isAvailable() then
			self:_log("TransferReconcileWindowExhausted", lobbyId)
		end
		self._watchingTransfer[key] = nil
	end)
end

function MatchCoordinator:AcceptStart(player: any, suppliedSnapshot: any, startToken: string)
	if not self:_isAvailable() then return "Pending", nil, "CoordinatorUnavailable" end
	if typeof(player) ~= "Instance" or not player:IsA("Player") then
		return false, nil, "InvalidPlayer"
	end
	if typeof(suppliedSnapshot) ~= "table"
		or typeof(suppliedSnapshot.Id) ~= "string"
		or typeof(suppliedSnapshot.Revision) ~= "number"
		or typeof(startToken) ~= "string" then
		return false, nil, "InvalidStartRequest"
	end
	local lobbyId = suppliedSnapshot.Id
	local key = operationKey(lobbyId, startToken)
	if self._accepting[key] then return "Pending", nil, "StartAlreadyProcessing" end
	self._accepting[key] = true

	local ok, result, prepared, reason = pcall(function()
		local valid, authoritativeSnapshot, validationReason = self._lobbies:ValidateStartToken(
			lobbyId,
			startToken,
			suppliedSnapshot.Revision
		)
		if not valid then return false, nil, validationReason end
		if authoritativeSnapshot.HostUserId ~= player.UserId then
			return false, nil, "NotHost"
		end
		if player.Parent ~= self._players then return false, nil, "InvalidPlayer" end
		local preparedOk, preparedMatch, backendReason = self._backend:PrepareMatch(
			player,
			authoritativeSnapshot,
			startToken
		)
		if preparedOk then return true, preparedMatch, nil end
		if backendReason == "Pending" or backendReason == "BackendUnavailable" then
			return "Pending", nil, backendReason
		end
		return false, nil, backendReason
	end)

	self._accepting[key] = nil
	if not ok then
		self:_watchStart(player, lobbyId, startToken)
		return "Pending", nil, "StartPreparationUncertain"
	end
	if result == true then
		self._prepared[key] = prepared
		return true, prepared, nil
	end
	if result == "Pending" then
		self:_watchStart(player, lobbyId, startToken)
	end
	return result, nil, reason
end

function MatchCoordinator:ReconcileStart(lobbyId: string, startToken: string)
	if not self:_isAvailable() then return "Pending", nil, "CoordinatorUnavailable" end
	local ok, status, prepared, reason = pcall(function()
		return self._backend:ReconcileStart(lobbyId, startToken)
	end)
	if not ok then return "Pending", nil, "BackendUnavailable" end
	if status == "Accepted" and prepared ~= nil then
		self._prepared[operationKey(lobbyId, startToken)] = prepared
	end
	if status ~= "Accepted" and status ~= "Rejected" and status ~= "Pending" then
		return "Pending", nil, "UnknownBackendStartStatus"
	end
	return status, prepared, reason
end

function MatchCoordinator:_completeLobby(lobbyId: string, startToken: string)
	local completed, _, reason = self._lobbies:CompleteTransfer(lobbyId, startToken, true)
	if completed then return true, nil end
	-- A lobby record can be absent after its Waiting Room server has restarted.
	-- Durable backend completion remains authoritative; absence must not trigger
	-- another launch or fabricate a new lobby record.
	if reason == "LobbyNotFound" then return true, nil end
	return false, reason or "LobbyCompletionPending"
end

function MatchCoordinator:BeginCompositeTransfer(matchId: string, sourceGroupSnapshot: any)
	if not self:_isAvailable() then return false, "CoordinatorUnavailable" end
	if typeof(matchId) ~= "string" or matchId == "" or typeof(sourceGroupSnapshot) ~= "table"
		or typeof(sourceGroupSnapshot.GroupId) ~= "string" or sourceGroupSnapshot.GroupId == ""
		or typeof(sourceGroupSnapshot.StartToken) ~= "string"
		or sourceGroupSnapshot.SourceJobId ~= self._jobId
		or sourceGroupSnapshot.SourcePlaceId ~= self._placeId
		or self._placeId ~= self._config.LobbyPlaceId then
		return false, "InvalidLocalGroupDispatch"
	end
	local key = matchId .. ":" .. sourceGroupSnapshot.GroupId .. ":" .. sourceGroupSnapshot.StartToken
	if self._inFlight[key] then return true, "Pending" end
	self._inFlight[key] = true
	local ok, launched, outcome = pcall(function()
		return self._backend:LaunchCompositeGroup(matchId, sourceGroupSnapshot)
	end)
	self._inFlight[key] = nil
	if ok and launched then return true, outcome or "Pending" end
	-- A thrown/uncertain call is acknowledged only when the durable M_ record
	-- proves that this group has already been claimed. Never replay TeleportAsync
	-- merely because a source-server call timed out.
	local reconcileOk, status, summary = pcall(function()
		return self._backend:ReconcileCompositeTransfer(matchId)
	end)
	if reconcileOk and typeof(summary) == "table" and typeof(summary.Groups) == "table" then
		for _, group in ipairs(summary.Groups) do
			if group.GroupId == sourceGroupSnapshot.GroupId and group.State ~= "Pending" then
				return true, "Pending"
			end
		end
	end
	if not ok then self:_log("CompositeGroupDispatchUncertain", matchId .. ":" .. sourceGroupSnapshot.GroupId) end
	return false, outcome or (if not ok then "Pending" else "CompositeGroupDispatchRejected")
end

function MatchCoordinator:BeginTransfer(lobbyId: string, startToken: string, preparedMatch: any, snapshot: any)
	if not self:_isAvailable() then return false, "CoordinatorUnavailable" end
	if typeof(lobbyId) ~= "string" or typeof(startToken) ~= "string"
		or typeof(preparedMatch) ~= "table" or typeof(snapshot) ~= "table"
		or snapshot.Id ~= lobbyId then
		return false, "InvalidTransferRequest"
	end
	local key = operationKey(lobbyId, startToken)
	if self._inFlight[key] then return false, "Pending" end
	self._inFlight[key] = true

	local ok, success, outcome = pcall(function()
		local marked, authoritativeSnapshot, markReason = self._lobbies:MarkTransferring(lobbyId, startToken)
		if not marked then
			local existingStatus = self._backend:ReconcileTransfer(lobbyId, startToken)
			if existingStatus == "Completed" then
				local completed, completeReason = self:_completeLobby(lobbyId, startToken)
				return completed, if completed then "Completed" else completeReason
			end
			return false, markReason or "TransferNotAuthorized"
		end

		self._snapshots[key] = authoritativeSnapshot
		local status, reconcileReason = self._backend:ReconcileTransfer(lobbyId, startToken)
		if status == "Completed" then
			local completed, completeReason = self:_completeLobby(lobbyId, startToken)
			return completed, if completed then "Completed" else completeReason
		end
		if status == "Launched" or status == "Pending" then
			return true, status
		end
		if status ~= "NotLaunched" then
			return false, reconcileReason or "Pending"
		end

		local launched, launchStatus = self._backend:LaunchTransfer(
			lobbyId,
			startToken,
			preparedMatch,
			authoritativeSnapshot
		)
		if launched and launchStatus == "Completed" then
			local completed, completeReason = self:_completeLobby(lobbyId, startToken)
			return completed, if completed then "Completed" else completeReason
		end
		if launched then return true, launchStatus or "Launched" end
		return false, launchStatus or "Pending"
	end)

	self._inFlight[key] = nil
	if not ok then
		self:_watchTransfer(lobbyId, startToken)
		return false, "Pending"
	end
	if (success and outcome ~= "Completed") or (not success and outcome == "Pending") then
		self:_watchTransfer(lobbyId, startToken)
	end
	return success, outcome
end

function MatchCoordinator:RecoverTransfer(lobbyId: string, startToken: string, snapshot: any)
	if not self:_isAvailable() then return false, "CoordinatorUnavailable" end
	local status, prepared, reason = self:ReconcileStart(lobbyId, startToken)
	if status ~= "Accepted" or prepared == nil then
		return false, reason or status
	end
	return self:BeginTransfer(lobbyId, startToken, prepared, snapshot)
end

function MatchCoordinator:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	-- Pending backend records and active guards are not rewritten or marked complete.
	table.clear(self._prepared)
	table.clear(self._snapshots)
	table.clear(self._watchingStart)
	table.clear(self._watchingTransfer)
	return true
end

return MatchCoordinator
