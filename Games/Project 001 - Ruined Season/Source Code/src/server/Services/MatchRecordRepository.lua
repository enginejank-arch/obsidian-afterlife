--!strict
-- RUINED_SEASON | MatchRecordRepository
-- Private durable writer for MatchBackend. Phase A preserves the legacy
-- AFTERLIFE_MatchTransfers_v1 store, L_<LobbyId> key and record shape.

local MatchRecordRepository = {}
MatchRecordRepository.__index = MatchRecordRepository

local STORE_NAME = "AFTERLIFE_MatchTransfers_v1"

local function isValidLobbyId(lobbyId: any): boolean
	return typeof(lobbyId) == "string" and lobbyId ~= "" and #lobbyId <= 48
end

local function recordKey(lobbyId: string): string
	return "L_" .. lobbyId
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

-- Serialize all reads and writes for a LobbyId in this server process. DataStore
-- UpdateAsync remains the cross-server atomic boundary. A waiter inherits the
-- queue's ownership when the previous operation signals it.
function MatchRecordRepository:_withLobbyQueue(lobbyId: string, callback: (string) -> (any, string?))
	if self._destroyed then return nil, "Unavailable" end
	if not isValidLobbyId(lobbyId) then return nil, "InvalidLobbyId" end

	local key = recordKey(lobbyId)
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

function MatchRecordRepository:Destroy()
	if self._destroyed then return true end
	-- Do not delete durable records or clear queues owned by in-flight operations.
	self._destroyed = true
	return true
end

return MatchRecordRepository
