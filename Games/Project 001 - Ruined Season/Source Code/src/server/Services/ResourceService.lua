--!strict
-- RUINED_SEASON | ResourceService
-- Match-local resource nodes; InventoryService is the sole item owner.

local ResourceService = {}
ResourceService.__index = ResourceService

local MAX_REQUEST_ID = 40
local MAX_NODE_ID = 48
local MAX_OPERATIONS = 512

local function isPositiveInteger(value: any): boolean
	return typeof(value) == "number" and value == value
		and value ~= math.huge and value ~= -math.huge
		and value > 0 and value % 1 == 0
end

local function copy(value: any): any
	if typeof(value) ~= "table" then return value end
	local result = {}
	for key, child in pairs(value) do result[key] = copy(child) end
	return result
end

local function validRequestId(value: any): boolean
	return typeof(value) == "string" and #value > 0 and #value <= MAX_REQUEST_ID
		and string.match(value, "^[%w_%-:%.]+$") ~= nil
end

local function validNodeId(value: any): boolean
	return typeof(value) == "string" and #value > 0 and #value <= MAX_NODE_ID
		and string.match(value, "^[%w_%-:%.]+$") ~= nil
end

function ResourceService.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.Players ~= nil, "PlayersRequired")
	assert(dependencies.InventoryService ~= nil, "InventoryServiceRequired")
	assert(typeof(dependencies.ValidateCollector) == "function", "ValidateCollectorRequired")
	assert(typeof(dependencies.MatchId) == "string" and dependencies.MatchId ~= "", "MatchIdRequired")
	local self = setmetatable({}, ResourceService)
	self._players = dependencies.Players
	self._inventory = dependencies.InventoryService
	self._matchId = dependencies.MatchId
	self._validateCollector = dependencies.ValidateCollector
	self._clock = dependencies.Clock or os.time
	self._nodes = {}
	self._requests = {}
	self._initialized = false
	self._destroyed = false
	self.ResourceChanged = Instance.new("BindableEvent")
	return self
end

function ResourceService:Initialize(matchContext: any, mapContext: any, definitions: any)
	if self._destroyed then return false, nil, "ServiceUnavailable" end
	if self._initialized then return false, nil, "AlreadyInitialized" end
	if typeof(matchContext) ~= "table" or matchContext.MatchId ~= self._matchId
		or typeof(matchContext.MapId) ~= "string" or typeof(matchContext.MapVersion) ~= "string"
		or typeof(mapContext) ~= "table" or typeof(mapContext.Model) ~= "Instance"
		or typeof(mapContext.ResourceSpawns) ~= "Instance" or not mapContext.ResourceSpawns:IsA("Folder") or typeof(definitions) ~= "table" then
		return false, nil, "InvalidResourceContext"
	end
	local nodes = {}
	local createdInstances = {}
	local activeFolder = mapContext.Model:FindFirstChild("ResourceNodes")
	if activeFolder == nil then
		activeFolder = Instance.new("Folder")
		activeFolder.Name = "ResourceNodes"
		activeFolder.Parent = mapContext.Model
	end
	if not activeFolder:IsA("Folder") then return false, nil, "ResourceNodesFolderInvalid" end
	for _, definition in ipairs(definitions) do
		if typeof(definition) ~= "table" or not validNodeId(definition.NodeInstanceId)
			or typeof(definition.ItemId) ~= "string" or not isPositiveInteger(definition.Quantity)
			or typeof(definition.Instance) ~= "Instance"
			or not definition.Instance:IsA("BasePart")
			or not definition.Instance:IsDescendantOf(mapContext.ResourceSpawns)
			or nodes[definition.NodeInstanceId] ~= nil then
			for _, created in ipairs(createdInstances) do
				if created.Parent ~= nil then created:Destroy() end
			end
			return false, nil, "InvalidResourceNodeDefinition"
		end
		local activeInstance = definition.Instance:Clone()
		activeInstance.Parent = activeFolder
		table.insert(createdInstances, activeInstance)
		nodes[definition.NodeInstanceId] = {
			NodeInstanceId = definition.NodeInstanceId, ItemId = definition.ItemId,
			Quantity = definition.Quantity, Instance = activeInstance,
			RequiredTool = definition.RequiredTool, RespawnPolicy = definition.RespawnPolicy or "Never",
			RespawnDelaySeconds = definition.RespawnDelaySeconds,
			Generation = 1, Revision = 0, State = if definition.Enabled == false then "Disabled" else "Available",
			DefinitionVersion = definition.DefinitionVersion or "1",
		}
	end
	self._context = {
		MatchId = self._matchId, MapId = matchContext.MapId, MapVersion = matchContext.MapVersion,
		Model = mapContext.Model,
	}
	self._nodes = nodes
	self._initialized = true
	return true, self:GetReadiness(self._matchId), nil
end

function ResourceService:_snapshot(node: any)
	return {
		MatchId = self._matchId, MapId = self._context.MapId, MapVersion = self._context.MapVersion,
		NodeInstanceId = node.NodeInstanceId, ItemId = node.ItemId, Quantity = node.Quantity,
		State = node.State, Generation = node.Generation, Revision = node.Revision,
		DefinitionVersion = node.DefinitionVersion,
	}
end

function ResourceService:GetNodeInstance(nodeInstanceId: string)
	local node = self._nodes[nodeInstanceId]
	if node == nil or node.Instance.Parent == nil then return nil, "ResourceNodeNotFound" end
	return node.Instance, nil
end

function ResourceService:GetNodeSnapshot(nodeInstanceId: string)
	local node = self._nodes[nodeInstanceId]
	if node == nil then return nil, "ResourceNodeNotFound" end
	return self:_snapshot(node), nil
end

function ResourceService:GetResourceSnapshot(regionId: string?)
	local result = {}
	for _, node in pairs(self._nodes) do
		table.insert(result, self:_snapshot(node))
	end
	table.sort(result, function(a, b) return a.NodeInstanceId < b.NodeInstanceId end)
	return result, nil
end

function ResourceService:CollectResource(player: any, nodeInstanceId: string, clientRequestId: string)
	if not self._initialized or self._destroyed then return "Unavailable", nil, "ServiceUnavailable" end
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= self._players
		or not validNodeId(nodeInstanceId) or not validRequestId(clientRequestId) then
		return "Rejected", nil, "InvalidCollectionRequest"
	end
	local requestKey = tostring(player.UserId) .. "|" .. clientRequestId
	local previous = self._requests[requestKey]
	if previous ~= nil then
		if previous.NodeInstanceId ~= nodeInstanceId then return "Conflict", copy(previous), "RequestPayloadMismatch" end
		local replayStatus = if previous.Status == "Succeeded" then "AlreadyApplied" else previous.Status
		return replayStatus, copy(previous), previous.Reason
	end
	local operationCount = 0
	for _ in pairs(self._requests) do operationCount += 1 end
	if operationCount >= MAX_OPERATIONS then return "Unavailable", nil, "CollectionLedgerFull" end
	local node = self._nodes[nodeInstanceId]
	if node == nil then return "Rejected", nil, "ResourceNodeNotFound" end
	if node.Instance.Parent == nil or not node.Instance:IsDescendantOf(self._context.Model) then
		return "Rejected", self:_snapshot(node), "ResourceNodeInstanceUnavailable"
	end
	if node.State ~= "Available" then return "Rejected", self:_snapshot(node), "ResourceNodeUnavailable" end

	-- Claim before calling injected policy or inventory code. Those adapters may
	-- yield; a second collector must observe Claimed rather than race the grant.
	node.State = "Claimed"
	node.Revision += 1
	local generation = node.Generation
	local operationId = self._matchId .. ":r:" .. node.NodeInstanceId .. ":"
		.. tostring(generation) .. ":" .. tostring(player.UserId)
	local record = {
		MatchId = self._matchId, UserId = player.UserId, ClientRequestId = clientRequestId,
		CollectionOperationId = operationId, NodeInstanceId = node.NodeInstanceId,
		CollectionGeneration = generation, Status = "Pending", Reason = "CollectionInProgress",
		CreatedAt = self._clock(),
	}
	self._requests[requestKey] = record

	local function releaseClaim(status: string, reason: string)
		if node.State == "Claimed" and node.Generation == generation then
			node.State = "Available"
			node.Generation += 1
			node.Revision += 1
		end
		record.Status = status
		record.Reason = reason
		self.ResourceChanged:Fire("CollectionUpdated", self:_snapshot(node), copy(record))
		return status, copy(record), reason
	end

	if self._validateCollector ~= nil then
		local policyOk, ok, reason = pcall(self._validateCollector, player, node)
		if not policyOk then return releaseClaim("Unavailable", "CollectorPolicyError") end
		if not ok then return releaseClaim("Rejected", reason or "CollectorNotEligible") end
	end
	local inventorySnapshot, inventoryReason = self._inventory:GetInventorySnapshot(player)
	if inventorySnapshot == nil then return releaseClaim("Unavailable", inventoryReason or "InventoryUnavailable") end

	local outputs = { { ItemId = node.ItemId, Quantity = node.Quantity } }
	local relatedContext = { ResourceNodeId = node.NodeInstanceId, CollectionGeneration = generation }
	local status, updatedInventory, result = self._inventory:ApplyInventoryTransaction(
		player, operationId, inventorySnapshot.Revision, {}, outputs,
		"ResourceService", relatedContext
	)
	if status == "Conflict" then
		local refreshed = self._inventory:GetInventorySnapshot(player)
		if refreshed ~= nil then
			status, updatedInventory, result = self._inventory:ApplyInventoryTransaction(
				player, operationId, refreshed.Revision, {}, outputs, "ResourceService", relatedContext
			)
		end
	end
	record.Status = status
	record.InventoryRevision = if updatedInventory then updatedInventory.Revision else nil
	record.Reason = if status == "Succeeded" or status == "AlreadyApplied" then nil else result
	if status == "Succeeded" or status == "AlreadyApplied" then
		node.State = "Depleted"
		node.Revision += 1
		self.ResourceChanged:Fire("ResourceCollected", {
			MatchId = self._matchId, MapId = self._context.MapId, MapVersion = self._context.MapVersion,
			NodeInstanceId = node.NodeInstanceId, PlayerUserId = player.UserId,
			ItemId = node.ItemId, Quantity = node.Quantity, NodeRevision = node.Revision,
			OperationId = operationId, CollectionGeneration = generation,
		})
	elseif status == "Rejected" then
		if node.State == "Claimed" and node.Generation == generation then
			node.State = "Available"
			node.Generation += 1
			node.Revision += 1
		end
	elseif status == "Conflict" or status == "Pending" or status == "Unavailable" then
		node.State = "Claimed"
	end
	self.ResourceChanged:Fire("CollectionUpdated", self:_snapshot(node), copy(record))
	return status, copy(record), record.Reason
end

function ResourceService:GetCollectionStatus(matchId: string, userId: number, collectionOperationId: string)
	if matchId ~= self._matchId or not isPositiveInteger(userId) or typeof(collectionOperationId) ~= "string" then
		return "Rejected", nil, "InvalidCollectionIdentity"
	end
	for _, record in pairs(self._requests) do
		if record.UserId == userId and record.CollectionOperationId == collectionOperationId then
			return record.Status, copy(record), record.Reason
		end
	end
	return "Rejected", nil, "OperationNotFound"
end

function ResourceService:ReconcilePendingCollections()
	local reconciled = {}
	for _, record in pairs(self._requests) do
		if record.Status == "Pending" or record.Status == "Unavailable" or record.Status == "Conflict" then
			local player = self._players:GetPlayerByUserId(record.UserId)
			local node = self._nodes[record.NodeInstanceId]
			if player ~= nil and node ~= nil then
				local status, snapshot, result = self._inventory:GetTransactionStatus(player, record.CollectionOperationId)
				if status == "Succeeded" or status == "AlreadyApplied" then
					if node.State == "Claimed" and node.Generation == record.CollectionGeneration then
						node.State = "Depleted"
						node.Revision += 1
					end
					record.Status = "Succeeded"
					record.InventoryRevision = if snapshot then snapshot.Revision else record.InventoryRevision
					record.Reason = nil
					self.ResourceChanged:Fire("ResourceCollected", {
						MatchId = self._matchId, MapId = self._context.MapId, MapVersion = self._context.MapVersion,
						NodeInstanceId = node.NodeInstanceId, PlayerUserId = record.UserId,
						ItemId = node.ItemId, Quantity = node.Quantity, NodeRevision = node.Revision,
						OperationId = record.CollectionOperationId, CollectionGeneration = record.CollectionGeneration,
					})
				elseif status == "Rejected" then
					if node.State == "Claimed" and node.Generation == record.CollectionGeneration then
						node.State = "Available"
						node.Generation += 1
						node.Revision += 1
					end
					record.Status = "Rejected"
					record.Reason = result
				end
				table.insert(reconciled, copy(record))
			end
		end
	end
	return reconciled, nil
end

function ResourceService:ApplyPhaseModifier(matchId: string, phase: string, configRevision: number)
	if matchId ~= self._matchId then return false, "MatchIdMismatch" end
	return false, "PhaseModifiersNotConfigured"
end

function ResourceService:GetReadiness(matchId: string)
	if not self._initialized or self._destroyed or matchId ~= self._matchId then
		return { Ready = false, Reason = "NotInitialized" }
	end
	local count = 0
	for _ in pairs(self._nodes) do count += 1 end
	return { Ready = count > 0, MatchId = self._matchId, MapId = self._context.MapId, NodeCount = count,
		Reason = if count > 0 then nil else "ResourceCatalogEmpty" }
end

function ResourceService:DestroyMatch(matchId: string, reason: string)
	if matchId ~= self._matchId then return false, "MatchIdMismatch" end
	for _, node in pairs(self._nodes) do
		node.State = "Disabled"
		node.Revision += 1
		if node.Instance.Parent ~= nil then node.Instance:Destroy() end
	end
	self._initialized = false
	return true, nil
end

function ResourceService:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	for _, node in pairs(self._nodes) do
		if node.Instance.Parent ~= nil then node.Instance:Destroy() end
	end
	table.clear(self._nodes)
	table.clear(self._requests)
	self.ResourceChanged:Destroy()
	return true
end

return ResourceService
