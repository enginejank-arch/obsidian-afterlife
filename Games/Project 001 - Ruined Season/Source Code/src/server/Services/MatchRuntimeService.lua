--!strict
-- RUINED_SEASON | MatchRuntimeService
-- Starts the match only after the durable roster is complete and every player
-- has both passed transfer admission and loaded a profile session.

local MatchRuntimeService = {}
MatchRuntimeService.__index = MatchRuntimeService

local RETRYABLE = table.freeze({
	RoleHistoryUnavailable = true,
	RoleHistoryBusy = true,
	RoleHistoryCommitFailed = true,
	PersistencePending = true,
})

function MatchRuntimeService.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.Players ~= nil, "PlayersRequired")
	assert(dependencies.MatchArrivalService ~= nil, "MatchArrivalServiceRequired")
	assert(dependencies.ProfileSessionService ~= nil, "ProfileSessionServiceRequired")
	assert(dependencies.MatchService ~= nil, "MatchServiceRequired")

	local self = setmetatable({}, MatchRuntimeService)
	self._players = dependencies.Players
	self._arrival = dependencies.MatchArrivalService
	self._profiles = dependencies.ProfileSessionService
	self._matchService = dependencies.MatchService
	self._logger = dependencies.Logger
	self._matchRecord = nil
	self._initialized = false
	self._started = false
	self._starting = false
	self._destroyed = false
	self._connections = {}
	return self
end

function MatchRuntimeService:_log(eventName: string, reason: string?)
	if typeof(self._logger) == "function" then
		task.defer(function()
			pcall(self._logger, eventName, reason)
		end)
	end
end

function MatchRuntimeService:_allProfilesLoaded(): boolean
	if self._matchRecord == nil then return false end
	for _, userId in ipairs(self._matchRecord.RosterUserIds) do
		local player = self._players:GetPlayerByUserId(userId)
		if player == nil or player.Parent ~= self._players or not self._profiles:IsLoaded(player) then
			return false
		end
	end
	return true
end

function MatchRuntimeService:_rejectRoster(message: string)
	if self._matchRecord == nil then return end
	for _, userId in ipairs(self._matchRecord.RosterUserIds) do
		local player = self._players:GetPlayerByUserId(userId)
		if player ~= nil and player.Parent == self._players then
			player:Kick(message)
		end
	end
end

function MatchRuntimeService:_tryStart()
	if self._destroyed or self._started or self._starting or self._matchRecord == nil then return end
	if not self:_allProfilesLoaded() then return end
	self._starting = true

	task.spawn(function()
		local success = false
		local reason = nil
		if not self._initialized then
			local ok, initialized, _, initializeReason = pcall(function()
				return self._matchService:InitializeMatch(self._matchRecord)
			end)
			if not ok then
				reason = "MatchInitializationFailed"
			elseif not initialized then
				reason = initializeReason or "MatchInitializationFailed"
			else
				self._initialized = true
			end
		end

		if self._initialized then
			local ok, started, _, startReason = pcall(function()
				return self._matchService:StartMatch()
			end)
			if ok and started then
				success = true
			else
				reason = startReason or "MatchStartFailed"
			end
		end

		self._starting = false
		if success then
			self._started = true
			self:_log("MatchStarted", nil)
		elseif RETRYABLE[reason] then
			self:_log("MatchStartPending", reason)
			task.delay(5, function() self:_tryStart() end)
		else
			self:_log("MatchStartRejected", reason)
			self:_rejectRoster("The match could not be initialized.")
		end
	end)
end

function MatchRuntimeService:Start()
	if self._destroyed then return false, "ServiceUnavailable" end
	if self._started or #self._connections > 0 then return false, "AlreadyStarted" end

	table.insert(self._connections, self._arrival.RosterCompleted.Event:Connect(function(matchRecord)
		if self._matchRecord ~= nil and self._matchRecord.MatchId ~= matchRecord.MatchId then
			self:_log("UnexpectedSecondMatch", "MatchPlace accepts one match per reserved server")
			return
		end
		self._matchRecord = matchRecord
		self:_tryStart()
	end))
	table.insert(self._connections, self._profiles.ProfileLoaded.Event:Connect(function()
		self:_tryStart()
	end))
	table.insert(self._connections, self._players.PlayerRemoving:Connect(function(player)
		if self._started then
			self._matchService:HandlePlayerRemoving(player)
		end
	end))
	return true, nil
end

function MatchRuntimeService:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	for _, connection in ipairs(self._connections) do
		connection:Disconnect()
	end
	table.clear(self._connections)
	return true
end

return MatchRuntimeService
