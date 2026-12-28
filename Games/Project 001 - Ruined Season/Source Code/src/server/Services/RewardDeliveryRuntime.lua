--!strict
-- RUINED SEASON | RewardDeliveryRuntime
-- Composes the durable result reader + per-user inbox + profile-lease grant dispatcher.
-- The inbox is a discovery index only; MatchResultsRepository remains authoritative.
-- Runtime remains disabled until both DataStore configs and recovery scans are approved.

local Runtime = {}
Runtime.__index = Runtime

local MatchResultsStoreProvider = require(script.Parent:WaitForChild("MatchResultsStoreProvider"))
local MatchResultsRepository = require(script.Parent:WaitForChild("MatchResultsRepository"))
local ReturnFailurePolicy = require(script.Parent:WaitForChild("ReturnFailurePolicy"))
local RewardInboxStoreProvider = require(script.Parent:WaitForChild("RewardInboxStoreProvider"))
local RewardInboxRepository = require(script.Parent:WaitForChild("RewardInboxRepository"))
local RewardRetryScheduler = require(script.Parent:WaitForChild("RewardRetryScheduler"))
local RewardService = require(script.Parent:WaitForChild("RewardService"))

local function destroyQuietly(item: any)
	if item ~= nil and typeof(item.Destroy) == "function" then
		pcall(function() item:Destroy() end)
	end
end

function Runtime.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.DataStoreService ~= nil, "DataStoreServiceRequired")
	assert(dependencies.Players ~= nil, "PlayersRequired")
	assert(dependencies.HttpService ~= nil, "HttpServiceRequired")
	assert(dependencies.PlayerDataService ~= nil, "PlayerDataServiceRequired")
	assert(dependencies.ProfileSessionService ~= nil, "ProfileSessionServiceRequired")
	assert(typeof(dependencies.ResultStoreConfig) == "table", "ResultStoreConfigRequired")
	assert(typeof(dependencies.RewardInboxStoreConfig) == "table", "RewardInboxStoreConfigRequired")
	assert(typeof(dependencies.ReturnFailureConfig) == "table", "ReturnFailureConfigRequired")
	assert(typeof(dependencies.RewardRetryConfig) == "table", "RewardRetryConfigRequired")

	return setmetatable({
		_dependencies = dependencies,
		_resultProvider = nil,
		_resultRepository = nil,
		_inboxProvider = nil,
		_inboxRepository = nil,
		_retryScheduler = nil,
		_rewardService = nil,
		_connections = {},
		_started = false,
		_destroyed = false,
		_lastFailure = nil,
	}, Runtime)
end

function Runtime:_cleanupPartial()
	for index = #self._connections, 1, -1 do
		pcall(function() self._connections[index]:Disconnect() end)
	end
	table.clear(self._connections)
	destroyQuietly(self._rewardService)
	destroyQuietly(self._retryScheduler)
	destroyQuietly(self._inboxRepository)
	destroyQuietly(self._inboxProvider)
	destroyQuietly(self._resultRepository)
	destroyQuietly(self._resultProvider)
	self._rewardService = nil
	self._retryScheduler = nil
	self._inboxRepository = nil
	self._inboxProvider = nil
	self._resultRepository = nil
	self._resultProvider = nil
end

function Runtime:Start()
	if self._destroyed then return false, "ServiceUnavailable" end
	if self._started then return false, "AlreadyStarted" end
	local d = self._dependencies
	if d.ResultStoreConfig.Enabled ~= true or d.RewardInboxStoreConfig.Enabled ~= true then
		self._lastFailure = "DurableRewardStoresNotEnabled"
		return false, self._lastFailure
	end

	local ok, reason = pcall(function()
		self._resultProvider = MatchResultsStoreProvider.new({
			DataStoreService = d.DataStoreService,
			Config = d.ResultStoreConfig,
		})
		local resultOpened, resultReason = self._resultProvider:Open()
		if not resultOpened then error(resultReason or "ResultStoreOpenFailed") end
		local resultDeps, resultDepsReason = self._resultProvider:GetRepositoryDependencies()
		if resultDeps == nil then error(resultDepsReason or "ResultRepositoryDependenciesUnavailable") end
		local returnFailureEvaluator, failureReason = ReturnFailurePolicy.CreateEvaluator(d.ReturnFailureConfig)
		if returnFailureEvaluator == nil then error(failureReason or "ReturnFailurePolicyInvalid") end
		resultDeps.ReturnFailurePolicy = returnFailureEvaluator
		resultDeps.Clock = d.Clock or os.time
		self._resultRepository = MatchResultsRepository.new(resultDeps)

		self._inboxProvider = RewardInboxStoreProvider.new({
			DataStoreService = d.DataStoreService,
			Config = d.RewardInboxStoreConfig,
		})
		local inboxOpened, inboxReason = self._inboxProvider:Open()
		if not inboxOpened then error(inboxReason or "RewardInboxStoreOpenFailed") end
		local inboxDeps, inboxDepsReason = self._inboxProvider:GetRepositoryDependencies()
		if inboxDeps == nil then error(inboxDepsReason or "RewardInboxRepositoryDependenciesUnavailable") end
		inboxDeps.Clock = d.Clock or os.time
		self._inboxRepository = RewardInboxRepository.new(inboxDeps)

		self._retryScheduler = RewardRetryScheduler.new({
			Config = d.RewardRetryConfig,
			ScheduleDelay = d.ScheduleDelay,
			CancelDelay = d.CancelDelay,
		})
		self._rewardService = RewardService.new({
			Repository = self._resultRepository,
			PlayerDataService = d.PlayerDataService,
			Players = d.Players,
			HttpService = d.HttpService,
			RewardRetryScheduler = self._retryScheduler,
			ClaimLeaseSeconds = d.ResultStoreConfig.ClaimLeaseSeconds,
			RewardInboxRepository = self._inboxRepository,
			Clock = d.Clock or os.time,
		})

		local profileLoaded = d.ProfileSessionService.ProfileLoaded
		assert(profileLoaded ~= nil and profileLoaded.Event ~= nil, "ProfileLoadedEventRequired")
		table.insert(self._connections, profileLoaded.Event:Connect(function(player)
			task.defer(function()
				if not self._destroyed and self._rewardService ~= nil then
					self._rewardService:OnProfileLoaded(player)
				end
			end)
		end))
	end)

	if not ok then
		self._lastFailure = tostring(reason)
		self:_cleanupPartial()
		return false, self._lastFailure
	end
	self._started = true
	self._lastFailure = nil

	-- Profile events can precede construction of this optional runtime. Reconcile
	-- already-loaded players so a reconnect is not required to collect a pending grant.
	for _, player in ipairs(d.Players:GetPlayers()) do
		if d.ProfileSessionService:IsLoaded(player) then
			task.defer(function()
				if not self._destroyed and self._rewardService ~= nil then
					self._rewardService:OnProfileLoaded(player)
				end
			end)
		end
	end
	return true, nil
end

function Runtime:GetRewardService()
	if self._destroyed or not self._started then return nil, "RuntimeNotStarted" end
	return self._rewardService, nil
end

-- Server-only shared components for MatchClosureRuntime. Callers receive the same
-- repository instances used by RewardService; no duplicate DataStore writer is created.
function Runtime:GetComponents()
	if self._destroyed or not self._started
		or self._resultRepository == nil or self._inboxRepository == nil
		or self._rewardService == nil then
		return nil, "RewardDeliveryRuntimeNotReady"
	end
	return {
		MatchResultsRepository = self._resultRepository,
		RewardInboxRepository = self._inboxRepository,
		RewardService = self._rewardService,
	}, nil
end

function Runtime:GetReadiness()
	if self._destroyed then return false, "ServiceUnavailable" end
	if not self._started or self._rewardService == nil then
		return false, self._lastFailure or "RewardDeliveryRuntimeNotStarted"
	end
	return true, nil
end

function Runtime:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	self._started = false
	-- Destroy only in-memory workers/connections. Durable result, inbox and grant records
	-- are intentionally retained for the next server/profile session.
	self:_cleanupPartial()
	return true
end

return Runtime
