--!strict
-- RUINED_SEASON | MatchRecordRepository
-- Private durable writer for MatchBackend. Legacy Phase A records retain
-- AFTERLIFE_MatchTransfers_v1 and L_<LobbyId>; composite V2 attempts use M_<MatchId>.
-- Both namespaces share one DataStore and one repository writer. No dual writer.

local MatchRecordRepository = {}
MatchRecordRepository.__index = MatchRecordRepository

local STORE_NAME = "AFTERLIFE_MatchTransfers_v1"

local function isValidIdentity(value: any): boolean
	return typeof(value) == "string" and value ~= "" and #value <= 48
end

local function lobbyRecordKey(lobbyId: string): string
	return "L_" .. lobbyId
end

local function matchRecordKey(matchId: string): string
	return "M_" .. matchId
end

function MatchRecordRepository.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.DataStoreService ~= nil, "DataStoreServiceRequired")

	local self = setmetatable({}, MatchRecordRepository)
	self._store = dependencies.DataStoreService:GetDataStore(STORE_NAME)
	self._queues = {}
	self._destroyed = false
	return self
end

-- Serialize operations per physical DataStore key in this server process.
-- UpdateAsync remains the cross-server atomic boundary. Different source
-- lobbies may safely update one shared composite MatchId record in order.
function MatchRecordRepository:_withKeyQueue(key: string, callback: (string) -> (any, string?))
	if self._destroyed then return nil, "Unavailable" end
	if typeof(key) ~= "string" or key == "" or #key > 64 then
		return nil, "InvalidRecordKey"
	end

	local queue = self._queues[key]
	if queue == nil then
		queue = { Waiters = {} }
		self._queues[key] = queue
	else
		local waiter = Instance.new("BindableEvent")
		table.insert(queue.Waiters, waiter)
		waiter.Event:Wait()
		waiter:Destroy()
	end

	local result = nil
	local reason = nil
	if self._destroyed then
		reason = "Unavailable"
	else
		local ok, value, valueReason = pcall(callback, key)
		if ok then
			result = value
			reason = valueReason
		else
			reason = "Pending"
		end
	end

	local nextWaiter = table.remove(queue.Waiters, 1)
	if nextWaiter ~= nil then
		nextWaiter:Fire()
	else
		self._queues[key] = nil
	end
	return result, reason
end

-- Compatibility wrapper: preserve the exact legacy L_<LobbyId> key.
function MatchRecordRepository:_withLobbyQueue(lobbyId: string, callback: (string) -> (any, string?))
	if not isValidIdentity(lobbyId) then return nil, "InvalidLobbyId" end
	return self:_withKeyQueue(lobbyRecordKey(lobbyId), callback)
end

-- New V2 composite key namespace. This is not a second writer or DataStore.
function MatchRecordRepository:_withMatchQueue(matchId: string, callback: (string) -> (any, string?))
	if not isValidIdentity(matchId) then return nil, "InvalidMatchId" end
	return self:_withKeyQueue(matchRecordKey(matchId), callback)
end

-- Private Phase A adapter API used only by MatchBackend.
function MatchRecordRepository:Read(lobbyId: string)
	return self:_withLobbyQueue(lobbyId, function(key)
		local ok, result = pcall(function()
			return self._store:GetAsync(key)
		end)
		if not ok then return nil, "Pending" end
		return result, nil
	end)
end

function MatchRecordRepository:Update(lobbyId: string, transform: (any) -> any)
	if typeof(transform) ~= "function" then return nil, "InvalidTransform" end
	return self:_withLobbyQueue(lobbyId, function(key)
		local ok, result = pcall(function()
			return self._store:UpdateAsync(key, transform)
		end)
		if not ok then return nil, "Pending" end
		return result, nil
	end)
end

-- Private V2 adapter API used only by MatchBackend. The record is keyed by
-- MatchId so every source server contributes to the same composite aggregate.
function MatchRecordRepository:ReadMatch(matchId: string)
	return self:_withMatchQueue(matchId, function(key)
		local ok, result = pcall(function()
			return self._store:GetAsync(key)
		end)
		if not ok then return nil, "Pending" end
		return result, nil
	end)
end

function MatchRecordRepository:UpdateMatch(matchId: string, transform: (any) -> any)
	if typeof(transform) ~= "function" then return nil, "InvalidTransform" end
	return self:_withMatchQueue(matchId, function(key)
		local ok, result = pcall(function()
			return self._store:UpdateAsync(key, transform)
		end)
		if not ok then return nil, "Pending" end
		return result, nil
	end)
end

function MatchRecordRepository:Destroy()
	if self._destroyed then return true end
	-- Do not delete durable records or clear queues owned by in-flight operations.
	self._destroyed = true
	return true
end

return MatchRecordRepository
