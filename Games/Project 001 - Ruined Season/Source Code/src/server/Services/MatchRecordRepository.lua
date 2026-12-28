--!strict
-- RUINED_SEASON | MatchRecordRepository
-- Private durable writer for MatchBackend. Phase A preserves the legacy
-- AFTERLIFE_MatchTransfers_v1 store, L_<LobbyId> key and record shape.

local PerformanceDiagnostics = require(script.Parent:WaitForChild("PerformanceDiagnostics"))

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
		queue = {
			Waiters = {},
			Head = 1,
			Tail = 0,
			WaiterCount = 0,
		}
		self._queues[key] = queue
	else
		local waiter = Instance.new("BindableEvent")
		queue.Tail += 1
		queue.Waiters[queue.Tail] = waiter
		queue.WaiterCount += 1
		if PerformanceDiagnostics.Enabled then
			PerformanceDiagnostics.Increment("MatchRecordRepository.KeyQueueWaiters")
			PerformanceDiagnostics.Increment("MatchRecordRepository.KeyQueueDepthObserved", queue.WaiterCount)
			local waitStartedAt = os.clock()
			waiter.Event:Wait()
			PerformanceDiagnostics.ObserveDuration("MatchRecordRepository.KeyQueueWait", os.clock() - waitStartedAt)
		else
			waiter.Event:Wait()
		end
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

	local nextWaiter = queue.Waiters[queue.Head]
	if nextWaiter ~= nil then
		queue.Waiters[queue.Head] = nil
		queue.Head += 1
		queue.WaiterCount = math.max(0, queue.WaiterCount - 1)
		nextWaiter:Fire()
	else
		self._queues[key] = nil
	end
	return result, reason
end

-- Private Phase A adapter API used only by MatchBackend.
function MatchRecordRepository:Read(lobbyId: string)
	return self:_withLobbyQueue(lobbyId, function(key)
		local ok, result
		if PerformanceDiagnostics.Enabled then
			ok, result = PerformanceDiagnostics.Measure("MatchRecordRepository.GetAsync", function()
				return pcall(function() return self._store:GetAsync(key) end)
			end)
		else
			ok, result = pcall(function() return self._store:GetAsync(key) end)
		end
		if PerformanceDiagnostics.Enabled then
			PerformanceDiagnostics.Increment(if ok then "MatchRecordRepository.ReadSuccesses" else "MatchRecordRepository.ReadFailures")
		end
		if not ok then return nil, "Pending" end
		return result, nil
	end)
end

function MatchRecordRepository:Update(lobbyId: string, transform: (any) -> any)
	if typeof(transform) ~= "function" then return nil, "InvalidTransform" end
	return self:_withLobbyQueue(lobbyId, function(key)
		local ok, result
		if PerformanceDiagnostics.Enabled then
			ok, result = PerformanceDiagnostics.Measure("MatchRecordRepository.UpdateAsync", function()
				return pcall(function() return self._store:UpdateAsync(key, transform) end)
			end)
		else
			ok, result = pcall(function() return self._store:UpdateAsync(key, transform) end)
		end
		if PerformanceDiagnostics.Enabled then
			PerformanceDiagnostics.Increment(if ok then "MatchRecordRepository.UpdateSuccesses" else "MatchRecordRepository.UpdateFailures")
		end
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
