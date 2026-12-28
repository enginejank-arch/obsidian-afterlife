--!strict
-- RUINED SEASON | ReturnArrivalService
-- LobbyPlace-side verification of attempt-correlated returns.
-- Destination approval and party/lobby continuity are injected owner policies.

local Service = {}
Service.__index = Service

local function nonEmpty(value: any): boolean
	return typeof(value) == "string" and value ~= ""
end

local function positiveInteger(value: any): boolean
	return typeof(value) == "number" and value == value and value > 0
		and value ~= math.huge and value ~= -math.huge and value % 1 == 0
end

function Service.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.Players ~= nil, "PlayersRequired")
	assert(dependencies.Repository ~= nil, "MatchResultsRepositoryRequired")
	assert(positiveInteger(dependencies.PlaceId), "DestinationPlaceIdRequired")
	assert(positiveInteger(dependencies.ExpectedMatchPlaceId), "ExpectedMatchPlaceIdRequired")
	assert(positiveInteger(dependencies.GameId), "GameIdRequired")
	assert(nonEmpty(dependencies.JobId), "JobIdRequired")
	assert(dependencies.DestinationPolicy ~= nil and nonEmpty(dependencies.DestinationPolicy.Version), "ReturnDestinationPolicyRequired")
	assert(typeof(dependencies.DestinationPolicy.ValidateArrival) == "function", "ReturnArrivalValidatorRequired")
	assert(dependencies.ContinuityPolicy ~= nil and typeof(dependencies.ContinuityPolicy.Restore) == "function", "ReturnContinuityPolicyRequired")
	assert(dependencies.ContinuityPolicy.Idempotent == true, "ReturnContinuityRestoreMustBeIdempotent")
	assert(typeof(dependencies.ScheduleRetry) == "function", "ReturnArrivalRetrySchedulerRequired")

	local self = setmetatable({
		_players = dependencies.Players,
		_repository = dependencies.Repository,
		_placeId = dependencies.PlaceId,
		_expectedMatchPlaceId = dependencies.ExpectedMatchPlaceId,
		_gameId = dependencies.GameId,
		_jobId = dependencies.JobId,
		_destinationPolicy = dependencies.DestinationPolicy,
		_continuityPolicy = dependencies.ContinuityPolicy,
		_scheduleRetryPolicy = dependencies.ScheduleRetry,
		_retryScheduled = {},
		_connections = {},
		_destroyed = false,
	}, Service)
	self.PlayerReturned = Instance.new("BindableEvent")
	return self
end


function Service:_queueRetry(userId: number, transfer: any)
	local key = transfer.MatchId .. ":" .. transfer.ReturnId .. ":" .. transfer.ReturnAttemptId
	if self._retryScheduled[key] then return end
	local ok, scheduled = pcall(self._scheduleRetryPolicy, userId, transfer.ReturnAttemptId, function()
		self._retryScheduled[key] = nil
		if not self._destroyed then
			local currentPlayer = self._players:GetPlayerByUserId(userId)
			if currentPlayer ~= nil then self:HandlePlayerAdded(currentPlayer) end
		end
	end)
	self._retryScheduled[key] = ok and scheduled == true
end

function Service:HandleTransfer(userId: number, joinData: any)
	if self._destroyed then return false, "ServiceUnavailable" end
	if not positiveInteger(userId) or typeof(joinData) ~= "table"
		or joinData.SourcePlaceId ~= self._expectedMatchPlaceId
		or joinData.SourceGameId ~= self._gameId
		or typeof(joinData.TeleportData) ~= "table" then
		return false, "UntrustedReturnSource"
	end
	local transfer = joinData.TeleportData
	if transfer.UserId ~= userId or not nonEmpty(transfer.MatchId)
		or not nonEmpty(transfer.ResultId) or not nonEmpty(transfer.ReturnId)
		or not nonEmpty(transfer.ReturnAttemptId) then
		return false, "InvalidReturnTransferData"
	end
	local player = self._players:GetPlayerByUserId(userId)
	if player == nil or player.Parent ~= self._players then return false, "PlayerNotPresent" end

	local readStatus, aggregate, readReason = self._repository:GetResult(transfer.MatchId)
	if readStatus ~= "Found" or aggregate == nil then
		if readStatus == "Pending" or readStatus == "Unavailable" then self:_queueRetry(userId, transfer) end
		return false, readReason or readStatus
	end
	if aggregate.Result == nil or aggregate.Result.ResultId ~= transfer.ResultId then
		return false, "ReturnResultIdentityMismatch"
	end
	local participantFound = false
	for _, participant in ipairs(aggregate.Result.Participants or {}) do
		if participant.UserId == userId then participantFound = true break end
	end
	if not participantFound then return false, "ReturnParticipantNotFound" end

	local entry = aggregate.ReturnLedger and aggregate.ReturnLedger[tostring(userId)]
	if entry == nil or entry.ReturnId ~= transfer.ReturnId
		or entry.ResultId ~= transfer.ResultId or entry.MatchId ~= transfer.MatchId
		or entry.UserId ~= userId or entry.ReturnAttemptId ~= transfer.ReturnAttemptId then
		return false, "ReturnAttemptIdentityMismatch"
	end
	if aggregate.ReturnPolicyVersion ~= self._destinationPolicy.Version
		or entry.TargetDestinationPolicyVersion ~= self._destinationPolicy.Version then
		return false, "ReturnDestinationPolicyVersionMismatch"
	end
	if entry.State == "Completed" then return true, "AlreadyReturned" end
	if entry.State ~= "Claimed" then
		return false, "ReturnNotInFlight"
	end

	local context = {
		MatchId = transfer.MatchId,
		ResultId = transfer.ResultId,
		ReturnId = transfer.ReturnId,
		UserId = userId,
		ReturnAttemptId = transfer.ReturnAttemptId,
		DestinationPlaceId = self._placeId,
		DestinationJobId = self._jobId,
		DestinationPolicyVersion = self._destinationPolicy.Version,
	}
	local approvedOk, approved, approvalReason = pcall(
		self._destinationPolicy.ValidateArrival, context, entry, aggregate
	)
	if not approvedOk or approved ~= true then return false, approvalReason or "ReturnDestinationNotApproved" end

	local continuityOk, continuityStatus, continuityReason = pcall(
		self._continuityPolicy.Restore, player, context, entry, aggregate
	)
	if not continuityOk or continuityStatus ~= "Restored" then
		if continuityStatus == "Pending" or continuityOk == false then self:_queueRetry(userId, transfer, joinData) end
		return false, continuityReason or continuityStatus or "ReturnContinuityPending"
	end

	local status, updated, reason = self._repository:RecordReturnArrival(
		transfer.MatchId,
		userId,
		transfer.ReturnAttemptId,
		{
			ReturnId = transfer.ReturnId,
			ResultId = transfer.ResultId,
			MatchId = transfer.MatchId,
			UserId = userId,
			ReturnAttemptId = transfer.ReturnAttemptId,
			DestinationPlaceId = self._placeId,
			DestinationJobId = self._jobId,
		},
		aggregate.RecordRevision
	)
	if status == "Completed" then
		local key = transfer.MatchId .. ":" .. transfer.ReturnId .. ":" .. transfer.ReturnAttemptId
		self._retryScheduled[key] = nil
		self.PlayerReturned:Fire(player, context)
		return true, status
	elseif status == "AlreadyCompleted" then
		return true, status
	end
	if status == "Pending" or status == "Unavailable" or reason == "RevisionMismatch" then
		self:_queueRetry(userId, transfer, joinData)
	end
	return false, reason or status
end

function Service:HandlePlayerAdded(player: any)
	if self._destroyed then return false, "ServiceUnavailable" end
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= self._players then
		return false, "InvalidPlayer"
	end
	local ok, joinData = pcall(function() return player:GetJoinData() end)
	if not ok then return false, "ReturnJoinDataUnavailable" end
	return self:HandleTransfer(player.UserId, joinData)
end

function Service:Start()
	if self._destroyed then return false, "ServiceUnavailable" end
	if #self._connections > 0 then return false, "AlreadyStarted" end
	table.insert(self._connections, self._players.PlayerAdded:Connect(function(player)
		task.spawn(function() self:HandlePlayerAdded(player) end)
	end))
	for _, player in ipairs(self._players:GetPlayers()) do
		task.spawn(function() self:HandlePlayerAdded(player) end)
	end
	return true, nil
end

function Service:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	for _, connection in ipairs(self._connections) do connection:Disconnect() end
	table.clear(self._connections)
	table.clear(self._retryScheduled)
	self.PlayerReturned:Destroy()
	return true
end

return Service
