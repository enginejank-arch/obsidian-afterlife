--!strict
-- RUINED SEASON | RewardInboxStoreProvider
-- Opens a dedicated user-keyed inbox DataStore. Does not grant or validate rewards.

local Provider = {}
Provider.__index = Provider

local function nonEmpty(value: any): boolean
	return typeof(value) == "string" and value ~= ""
end

function Provider.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.DataStoreService ~= nil, "DataStoreServiceRequired")
	assert(typeof(dependencies.Config) == "table", "RewardInboxStoreConfigRequired")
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
	local config = self._config
	if config.Enabled ~= true then
		self._lastFailure = "RewardInboxStoreDisabled"
		return false, self._lastFailure
	end
	if not nonEmpty(config.StoreName) or not nonEmpty(config.Scope)
		or not nonEmpty(config.KeyPrefix) or not nonEmpty(config.SchemaVersion) then
		self._lastFailure = "RewardInboxStoreConfigurationInvalid"
		return false, self._lastFailure
	end
	local ok, store = pcall(function()
		return self._dataStoreService:GetDataStore(config.StoreName, config.Scope)
	end)
	if not ok or store == nil
		or typeof(store.GetAsync) ~= "function"
		or typeof(store.UpdateAsync) ~= "function" then
		self._lastFailure = "RewardInboxDataStoreUnavailable"
		return false, self._lastFailure
	end
	self._store = store
	self._opened = true
	self._lastFailure = nil
	return true, nil
end

function Provider:GetRepositoryDependencies()
	if self._destroyed or not self._opened or self._store == nil then
		return nil, self._lastFailure or "RewardInboxStoreNotOpened"
	end
	local prefix = self._config.KeyPrefix
	return {
		Store = self._store,
		SchemaVersion = self._config.SchemaVersion,
		KeyBuilder = function(userId: number)
			if typeof(userId) ~= "number" or userId <= 0 or userId % 1 ~= 0 then return nil end
			return prefix .. tostring(userId)
		end,
	}, nil
end

function Provider:GetStoreIdentity()
	if not nonEmpty(self._config.StoreName) or not nonEmpty(self._config.Scope)
		or not nonEmpty(self._config.SchemaVersion) then return nil end
	return {
		StoreName = self._config.StoreName,
		Scope = self._config.Scope,
		KeyPrefix = self._config.KeyPrefix,
		SchemaVersion = self._config.SchemaVersion,
	}, nil
end

function Provider:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	self._store = nil
	self._opened = false
	return true
end

return Provider
