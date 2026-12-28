--!strict
-- RUINED SEASON | Explicitly configured durable results-store provider.
-- Store identity, scope, key prefix, schema and lease window are never defaulted.
-- This module supplies storage dependencies; MatchResultsRepository owns record logic.

local Provider = {}
Provider.__index = Provider

local function nonEmpty(value: any): boolean
	return typeof(value) == "string" and value ~= ""
end

local function isFinitePositive(value: any): boolean
	return typeof(value) == "number" and value == value
		and value > 0 and value < math.huge
end

local function validateConfig(config: any)
	if typeof(config) ~= "table" then return false, "MatchResultsStoreConfigurationRequired" end
	if not nonEmpty(config.StoreName) then return false, "MatchResultsStoreNameRequired" end
	if not nonEmpty(config.Scope) then return false, "MatchResultsStoreScopeRequired" end
	if not nonEmpty(config.KeyPrefix) then return false, "MatchResultsKeyPrefixRequired" end
	if not nonEmpty(config.SchemaVersion) then return false, "MatchResultsSchemaVersionRequired" end
	if not isFinitePositive(config.ClaimLeaseSeconds) then return false, "MatchResultsClaimLeaseSecondsRequired" end
	return true, nil
end

function Provider.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.DataStoreService ~= nil, "DataStoreServiceRequired")
	assert(dependencies.Config ~= nil, "MatchResultsStoreConfigurationRequired")
	local self = setmetatable({}, Provider)
	self._dataStoreService = dependencies.DataStoreService
	self._config = dependencies.Config
	self._store = nil
	self._opened = false
	self._destroyed = false
	self._lastFailure = nil
	return self
end

function Provider:Open()
	if self._destroyed then return false, "ServiceUnavailable" end
	if self._opened then return true, nil end
	local valid, reason = validateConfig(self._config)
	if not valid then
		self._lastFailure = reason
		return false, reason
	end
	if typeof(self._dataStoreService.GetDataStore) ~= "function" then
		self._lastFailure = "DataStoreServiceUnavailable"
		return false, self._lastFailure
	end
	local ok, store = pcall(function()
		return self._dataStoreService:GetDataStore(self._config.StoreName, self._config.Scope)
	end)
	local contractOk, hasRequiredMethods = pcall(function()
		return typeof(store) ~= "nil"
			and typeof(store.GetAsync) == "function"
			and typeof(store.UpdateAsync) == "function"
	end)
	if not ok or not contractOk or hasRequiredMethods ~= true then
		self._lastFailure = "MatchResultsDataStoreUnavailable"
		return false, self._lastFailure
	end
	self._store = store
	self._opened = true
	self._lastFailure = nil
	return true, nil
end

function Provider:GetReadiness()
	if self._destroyed then return false, "ServiceUnavailable" end
	if not self._opened or self._store == nil then
		return false, self._lastFailure or "MatchResultsStoreNotOpened"
	end
	local ok, valid = pcall(function()
		return typeof(self._store.GetAsync) == "function"
			and typeof(self._store.UpdateAsync) == "function"
	end)
	if not ok or not valid then return false, "MatchResultsStoreContractInvalid" end
	return true, nil
end

function Provider:GetRepositoryDependencies()
	local ready, reason = self:GetReadiness()
	if not ready then return nil, reason end
	local keyPrefix = self._config.KeyPrefix
	local schemaVersion = self._config.SchemaVersion
	local claimLeaseSeconds = self._config.ClaimLeaseSeconds
	local keyBuilder = function(matchId: string)
		if not nonEmpty(matchId) then return nil end
		if #matchId > 64 then return nil end
		return keyPrefix .. matchId
	end
	return {
		Store = self._store,
		KeyBuilder = keyBuilder,
		SchemaVersion = schemaVersion,
		ClaimLeaseSeconds = claimLeaseSeconds,
	}, nil
end

function Provider:GetStoreIdentity()
	local valid, reason = validateConfig(self._config)
	if not valid then return nil, reason end
	return {
		StoreName = self._config.StoreName,
		Scope = self._config.Scope,
		KeyPrefix = self._config.KeyPrefix,
		SchemaVersion = self._config.SchemaVersion,
	}, nil
end

function Provider:Destroy()
	if self._destroyed then return true, nil end
	self._destroyed = true
	self._opened = false
	self._store = nil
	return true, nil
end

return Provider
