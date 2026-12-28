--!strict
-- RUINED SEASON | MatchClosureRuntime
-- Composes immutable result finalization with the already-running durable reward runtime.
-- All outcome/contribution facts and the return coordinator are injected from their owners.
-- This runtime fails closed until production policies and DataStore recovery are approved.

local Runtime = {}
Runtime.__index = Runtime

local MatchResultsService = require(script.Parent:WaitForChild("MatchResultsService"))
local MatchClosureCoordinator = require(script.Parent:WaitForChild("MatchClosureCoordinator"))
local MatchServiceRecordProvider = require(script.Parent:WaitForChild("MatchServiceRecordProvider"))
local MatchServiceFinalizationDataProvider = require(script.Parent:WaitForChild("MatchServiceFinalizationDataProvider"))
local MatchFinalizationContextProvider = require(script.Parent:WaitForChild("MatchFinalizationContextProvider"))
local RewardPolicy = require(script.Parent:WaitForChild("RewardPolicy"))
local StableFingerprint = require(script.Parent:WaitForChild("StableFingerprint"))
local ResultBuilder = require(script.Parent:WaitForChild("ResultBuilder"))
local ResultValidator = require(script.Parent:WaitForChild("ResultValidator"))
local ResultRetryScheduler = require(script.Parent:WaitForChild("ResultRetryScheduler"))

local function destroyQuietly(item: any)
	if item ~= nil and typeof(item.Destroy) == "function" then
		pcall(function() item:Destroy() end)
	end
end

function Runtime.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.MatchService ~= nil, "MatchServiceRequired")
	assert(dependencies.ObjectiveService ~= nil, "ObjectiveServiceRequired")
	assert(dependencies.RewardDeliveryRuntime ~= nil
		and typeof(dependencies.RewardDeliveryRuntime.GetComponents) == "function",
		"RewardDeliveryRuntimeRequired")
	assert(dependencies.ReturnCoordinator ~= nil
		and typeof(dependencies.ReturnCoordinator.BeginReturn) == "function",
		"ReturnCoordinatorRequired")
	assert(dependencies.ParticipantOutcomeProvider ~= nil, "ParticipantOutcomeProviderRequired")
	assert(dependencies.MatchFinalizationFactsProvider ~= nil, "MatchFinalizationFactsProviderRequired")
	assert(typeof(dependencies.Config) == "table", "MatchClosureRuntimeConfigRequired")
	assert(typeof(dependencies.RewardDefinition) == "table", "RewardDefinitionRequired")
	assert(typeof(dependencies.ResultRetryConfig) == "table", "ResultRetryConfigRequired")
	assert(typeof(dependencies.ResultDefinitionVersion) == "string"
		and dependencies.ResultDefinitionVersion ~= "", "ResultDefinitionVersionRequired")
	assert(dependencies.HttpService ~= nil
		and typeof(dependencies.HttpService.GenerateGUID) == "function", "HttpServiceRequired")

	return setmetatable({
		_dependencies = dependencies,
		_started = false,
		_destroyed = false,
		_lastFailure = nil,
		_components = nil,
		_recordProvider = nil,
		_dataProvider = nil,
		_contextProvider = nil,
		_rewardPolicy = nil,
		_resultRetryScheduler = nil,
		_matchResultsService = nil,
		_closureCoordinator = nil,
	}, Runtime)
end

function Runtime:_cleanupPartial()
	local d = self._dependencies
	if self._closureCoordinator ~= nil then
		if d.RewardDeliveryRuntime ~= nil then
			local components = d.RewardDeliveryRuntime:GetComponents()
			if components ~= nil and components.RewardService ~= nil
				and typeof(components.RewardService.ClearMatchClosureCoordinator) == "function" then
				components.RewardService:ClearMatchClosureCoordinator(self._closureCoordinator)
			end
		end
	end
	destroyQuietly(self._closureCoordinator)
	destroyQuietly(self._matchResultsService)
	destroyQuietly(self._resultRetryScheduler)
	destroyQuietly(self._contextProvider)
	destroyQuietly(self._dataProvider)
	destroyQuietly(self._recordProvider)
	destroyQuietly(self._rewardPolicy)
	self._closureCoordinator = nil
	self._matchResultsService = nil
	self._resultRetryScheduler = nil
	self._contextProvider = nil
	self._dataProvider = nil
	self._recordProvider = nil
	self._rewardPolicy = nil
	self._components = nil
end

function Runtime:Start()
	if self._destroyed then return false, "ServiceUnavailable" end
	if self._started then return false, "AlreadyStarted" end
	local d = self._dependencies
	if d.Config.Enabled ~= true then
		self._lastFailure = "MatchClosureRuntimeDisabled"
		return false, self._lastFailure
	end
	local components, componentReason = d.RewardDeliveryRuntime:GetComponents()
	if components == nil then
		self._lastFailure = componentReason or "RewardDeliveryRuntimeNotReady"
		return false, self._lastFailure
	end
	if components.RewardService == nil or components.MatchResultsRepository == nil
		or components.RewardInboxRepository == nil then
		self._lastFailure = "RewardDeliveryComponentsIncomplete"
		return false, self._lastFailure
	end

	local ok, reason = pcall(function()
		self._components = components
		self._recordProvider = MatchServiceRecordProvider.new({
			MatchService = d.MatchService,
		})
		self._dataProvider = MatchServiceFinalizationDataProvider.new({
			ObjectiveService = d.ObjectiveService,
			ParticipantOutcomeProvider = d.ParticipantOutcomeProvider,
			MatchFinalizationFactsProvider = d.MatchFinalizationFactsProvider,
		})
		self._contextProvider = MatchFinalizationContextProvider.new({
			MatchRecordProvider = self._recordProvider,
			FinalizationDataProvider = self._dataProvider,
			ResultDefinitionVersion = d.ResultDefinitionVersion,
			Fingerprint = function(value)
				return StableFingerprint.Compute(value)
			end,
			ResultValidator = ResultValidator,
		})
		self._rewardPolicy = RewardPolicy.new({
			Config = d.RewardDefinition,
			Fingerprint = function(value)
				return StableFingerprint.Compute(value)
			end,
		})
		local policyReady, policyReason = self._rewardPolicy:GetReadiness()
		if not policyReady then error(policyReason or "RewardPolicyNotReady") end

		self._resultRetryScheduler = ResultRetryScheduler.new({
			Config = d.ResultRetryConfig,
			ScheduleDelay = d.ScheduleDelay,
			CancelDelay = d.CancelDelay,
		})
		self._matchResultsService = MatchResultsService.new({
			Repository = components.MatchResultsRepository,
			RewardInboxRepository = components.RewardInboxRepository,
			BuildCandidate = ResultBuilder.BuildCandidate,
			ValidateCandidate = ResultValidator.ValidateCandidate,
			RewardPolicy = self._rewardPolicy,
			OperationIdFactory = function()
				return d.HttpService:GenerateGUID(false)
			end,
		})
		self._closureCoordinator = MatchClosureCoordinator.new({
			MatchResultsService = self._matchResultsService,
			RewardService = components.RewardService,
			ReturnCoordinator = d.ReturnCoordinator,
			ResultRetryScheduler = self._resultRetryScheduler,
		})
		local configured, configureReason = components.RewardService:SetMatchClosureCoordinator(
			self._closureCoordinator, self._contextProvider
		)
		if configured ~= true then error(configureReason or "RewardClosureBridgeFailed") end
	end)
	if not ok then
		self._lastFailure = tostring(reason)
		self:_cleanupPartial()
		return false, self._lastFailure
	end
	self._started = true
	self._lastFailure = nil
	return true, nil
end

function Runtime:GetReadiness()
	if self._destroyed then return false, "ServiceUnavailable" end
	if not self._started or self._closureCoordinator == nil then
		return false, self._lastFailure or "MatchClosureRuntimeNotStarted"
	end
	return true, nil
end

function Runtime:GetClosureCoordinator()
	if self._destroyed or not self._started then return nil, "MatchClosureRuntimeNotStarted" end
	return self._closureCoordinator, nil
end

function Runtime:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	self._started = false
	-- Result/Reward repositories are owned by RewardDeliveryRuntime and are not destroyed here.
	self:_cleanupPartial()
	return true
end

return Runtime
