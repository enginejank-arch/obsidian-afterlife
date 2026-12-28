--!strict
-- RUINED SEASON | ReturnTransferBackend
-- Implements the transport-only boundary in the Obsidian ReturnTransferBackend contract.
-- It never owns ReturnLedger, selects a destination, or declares arrival complete.

local Backend = {}
Backend.__index = Backend

local function nonEmpty(value: any): boolean
	return typeof(value) == "string" and value ~= ""
end
local function positiveInteger(value: any): boolean
	return typeof(value) == "number" and value == value and value > 0
		and value ~= math.huge and value ~= -math.huge and value % 1 == 0
end
local function safeFailureClass(value: any): boolean
	return typeof(value) == "string" and #value > 0 and #value <= 64
		and string.match(value, "^[A-Z0-9_%-]+$") ~= nil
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

function Backend.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.TeleportService ~= nil, "TeleportServiceRequired")
	assert(dependencies.Players ~= nil, "PlayersRequired")
	assert(dependencies.HttpService ~= nil, "HttpServiceRequired")
	assert(typeof(dependencies.Config) == "table", "ReturnTransferConfigRequired")
	assert(positiveInteger(dependencies.Config.LobbyPlaceId), "LobbyPlaceIdRequired")
	assert(allowlisted(dependencies.Config, dependencies.Config.LobbyPlaceId), "LobbyPlaceIdMustBeAllowlisted")
	assert(typeof(dependencies.Config.BuildTeleportOptions) == "function", "ReturnTeleportOptionsFactoryRequired")
	assert(typeof(dependencies.Config.ClassifyFailure) == "function", "ReturnTeleportFailureClassifierRequired")
	assert(typeof(dependencies.Clock) == "function", "ClockRequired")
	assert(dependencies.Logger ~= nil, "LoggerRequired")

	local self = setmetatable({
		_teleport = dependencies.TeleportService,
		_players = dependencies.Players,
		_http = dependencies.HttpService,
		_config = dependencies.Config,
		_clock = dependencies.Clock,
		_logger = dependencies.Logger,
		_attemptsByKey = {},
		_attemptKeyByUserId = {},
		_started = false,
		_destroyed = false,
	}, Backend)
	return self
end

function Backend:_logWarning(message: string, context: any)
	pcall(function()
		self._logger:Warn(message, {
			MatchId = context.MatchId,
			ReturnId = context.ReturnId,
			ReturnAttemptId = context.ReturnAttemptId,
			ReasonCode = message,
		})
	end)
end

function Backend:Start()
	if self._destroyed then return "ServiceUnavailable", nil, "ServiceUnavailable" end
	if self._started then return "AlreadyStarted", nil, nil end
	self._failureConnection = self._teleport.TeleportInitFailed:Connect(function(
		player, teleportResult, errorMessage, placeId, teleportOptions
	)
		self:OnTeleportInitFailed(player, teleportOptions, errorMessage, placeId, teleportResult)
	end)
	self._started = true
	return "Started", nil, nil
end

function Backend:LaunchReturn(player: any, returnSnapshot: any, attemptIdentity: any)
	if self._destroyed or not self._started then return "Rejected", nil, "ServiceUnavailable" end
	if player == nil or typeof(returnSnapshot) ~= "table" or typeof(attemptIdentity) ~= "table"
		or not positiveInteger(returnSnapshot.UserId) or player.UserId ~= returnSnapshot.UserId
		or self._players:GetPlayerByUserId(returnSnapshot.UserId) ~= player then
		return "Rejected", nil, "InvalidReturnPlayer"
	end
	if not nonEmpty(returnSnapshot.MatchId) or not nonEmpty(returnSnapshot.ResultId)
		or not nonEmpty(returnSnapshot.ReturnId) or not nonEmpty(attemptIdentity.ReturnAttemptId) then
		return "Rejected", nil, "InvalidReturnAttempt"
	end
	local destination = returnSnapshot.Destination
	local placeId = if typeof(destination) == "table" then destination.DestinationPlaceId else nil
	if typeof(destination) ~= "table" or destination.Approved ~= true
		or not nonEmpty(destination.PolicyVersion) or not positiveInteger(placeId)
		or not allowlisted(self._config, placeId) then
		return "Rejected", nil, "ReturnDestinationNotApproved"
	end

	local optionsOk, options = pcall(self._config.BuildTeleportOptions, destination, returnSnapshot, attemptIdentity)
	if not optionsOk or options == nil or typeof(options.SetTeleportData) ~= "function" then
		return "Rejected", nil, "ReturnTeleportOptionsUnavailable"
	end
	local teleportData = {
		MatchId = returnSnapshot.MatchId,
		ResultId = returnSnapshot.ResultId,
		ReturnId = returnSnapshot.ReturnId,
		UserId = returnSnapshot.UserId,
		ReturnAttemptId = attemptIdentity.ReturnAttemptId,
		DestinationPolicyVersion = destination.PolicyVersion,
	}
	local dataOk = pcall(function() options:SetTeleportData(teleportData) end)
	if not dataOk then return "Rejected", nil, "ReturnTeleportDataRejected" end

	local attemptRecordId = self._http:GenerateGUID(false)
	if not nonEmpty(attemptRecordId) then return "Rejected", nil, "ReturnAttemptCorrelationUnavailable" end
	local key = returnSnapshot.ReturnId .. ":" .. attemptIdentity.ReturnAttemptId
	local snapshot = {
		AttemptRecordId = attemptRecordId,
		MatchId = returnSnapshot.MatchId,
		ResultId = returnSnapshot.ResultId,
		ReturnId = returnSnapshot.ReturnId,
		UserId = returnSnapshot.UserId,
		ReturnAttemptId = attemptIdentity.ReturnAttemptId,
		DestinationPlaceId = placeId,
		DestinationPolicyVersion = destination.PolicyVersion,
		State = "Starting",
		StartedAt = self._clock(),
	}
	local active = { Snapshot = snapshot, Options = options, ReturnSnapshot = returnSnapshot }
	self._attemptsByKey[key] = active
	self._attemptKeyByUserId[returnSnapshot.UserId] = key

	local launchOk, launchError = pcall(function()
		self._teleport:TeleportAsync(placeId, { player }, options)
	end)
	if launchOk then
		snapshot.State = "TeleportRequested"
		snapshot.RequestedAt = self._clock()
		return "TeleportRequested", table.clone(snapshot), nil
	end

	local classifyOk, failureClass = pcall(self._config.ClassifyFailure, "ImmediateFailure", launchError, returnSnapshot, attemptIdentity)
	if classifyOk and safeFailureClass(failureClass) then
		snapshot.State = "LaunchFailed"
		snapshot.FailureClass = failureClass
		snapshot.FailedAt = self._clock()
		return "Rejected", table.clone(snapshot), failureClass
	end
	snapshot.State = "LaunchUnknown"
	snapshot.UpdatedAt = self._clock()
	self:_logWarning("ReturnLaunchUnknown", snapshot)
	return "LaunchUnknown", table.clone(snapshot), "ReturnLaunchOutcomeUnknown"
end

function Backend:GetAttemptStatus(returnId: string, returnAttemptId: string)
	if self._destroyed then return "Unavailable", nil, "ServiceUnavailable" end
	if not nonEmpty(returnId) or not nonEmpty(returnAttemptId) then return "NotFound", nil, "InvalidAttemptIdentity" end
	local active = self._attemptsByKey[returnId .. ":" .. returnAttemptId]
	if active == nil then return "NotFound", nil, nil end
	if active.Snapshot.State == "LaunchUnknown" or active.Snapshot.State == "Starting" then
		return "Pending", table.clone(active.Snapshot), nil
	end
	return "Found", table.clone(active.Snapshot), nil
end

function Backend:ReconcileReturnAttempt(returnId: string, returnAttemptId: string)
	-- Compatibility name required by ReturnToHubCoordinator's transport contract.
	-- This is an in-process observation only; NotFound after restart remains ambiguous
	-- because the durable ReturnLedger is authoritative and must not be relaunched blindly.
	return self:GetAttemptStatus(returnId, returnAttemptId)
end

function Backend:OnTeleportInitFailed(player: any, teleportOptions: any, errorMessage: string, placeId: number, teleportResult: any?)
	if player == nil or not positiveInteger(player.UserId) then return "StaleEvent", "InvalidPlayer" end
	local key = self._attemptKeyByUserId[player.UserId]
	local active = if key ~= nil then self._attemptsByKey[key] else nil
	if active == nil or active.Snapshot.DestinationPlaceId ~= placeId then
		return "StaleEvent", "AttemptMismatch"
	end
	-- Roblox supplies a new TeleportOptions instance to TeleportInitFailed.
	-- Correlate by the immutable, non-secret attempt envelope, never Instance identity.
	local dataOk, eventData = pcall(function() return teleportOptions:GetTeleportData() end)
	if not dataOk or typeof(eventData) ~= "table"
		or eventData.MatchId ~= active.Snapshot.MatchId
		or eventData.ResultId ~= active.Snapshot.ResultId
		or eventData.ReturnId ~= active.Snapshot.ReturnId
		or eventData.UserId ~= active.Snapshot.UserId
		or eventData.ReturnAttemptId ~= active.Snapshot.ReturnAttemptId
		or eventData.DestinationPolicyVersion ~= active.Snapshot.DestinationPolicyVersion then
		return "StaleEvent", "AttemptDataMismatch"
	end
	local classifyOk, failureClass = pcall(
		self._config.ClassifyFailure, teleportResult, errorMessage, active.ReturnSnapshot,
		{ ReturnAttemptId = active.Snapshot.ReturnAttemptId }
	)
	if not classifyOk or not safeFailureClass(failureClass) then
		active.Snapshot.State = "LaunchUnknown"
		active.Snapshot.UpdatedAt = self._clock()
		self:_logWarning("ReturnLaunchUnknown", active.Snapshot)
		return "Pending", "FailureClassificationUnavailable"
	end
	active.Snapshot.State = "LaunchFailed"
	active.Snapshot.FailureClass = failureClass
	active.Snapshot.FailedAt = self._clock()
	return "MatchedFailure", failureClass
end

function Backend:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	if self._failureConnection then self._failureConnection:Disconnect() end
	table.clear(self._attemptsByKey)
	table.clear(self._attemptKeyByUserId)
	return true
end

return Backend
