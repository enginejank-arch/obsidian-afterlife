--!strict
-- RUINED_SEASON | InventoryService
-- Match-local, server-authoritative inventory with all-or-nothing mutations.
-- Persistent profiles are deliberately not used for transient match inventory.

local InventoryService = {}
InventoryService.__index = InventoryService

local ALLOWED_SOURCES = table.freeze({
	InventoryService = true,
	ResourceService = true,
	CraftingService = true,
	ShelterService = true,
	RewardService = true,
	System = true,
})

local MAX_ID_LENGTH = 128
local MAX_TRANSACTION_LINES = 64
local MAX_METADATA_DEPTH = 4
local WEIGHT_EPSILON = 1e-6

local function isFinite(value: any): boolean
	return typeof(value) == "number" and value == value
		and value ~= math.huge and value ~= -math.huge
end

local function isPositiveInteger(value: any): boolean
	return isFinite(value) and value > 0 and value % 1 == 0
end

local function copyValue(value: any, depth: number?): any
	local level = depth or 0
	if level > MAX_METADATA_DEPTH then return nil end
	if typeof(value) ~= "table" then return value end
	local result = {}
	for key, child in pairs(value) do
		if typeof(key) ~= "string" and typeof(key) ~= "number" then return nil end
		local copied = copyValue(child, level + 1)
		if copied == nil and child ~= nil then return nil end
		result[key] = copied
	end
	return result
end

local function canonical(value: any, depth: number?): string?
	local level = depth or 0
	if level > MAX_METADATA_DEPTH then return nil end
	local kind = typeof(value)
	if kind == "nil" then return "n" end
	if kind == "boolean" then return if value then "b1" else "b0" end
	if kind == "number" then
		if not isFinite(value) then return nil end
		return "d" .. string.format("%.17g", value)
	end
	if kind == "string" then return "s" .. #value .. ":" .. value end
	if kind ~= "table" then return nil end
	local keys = {}
	for key in pairs(value) do
		if typeof(key) ~= "string" and typeof(key) ~= "number" then return nil end
		table.insert(keys, key)
	end
	table.sort(keys, function(a, b)
		local aType, bType = typeof(a), typeof(b)
		if aType == bType then return tostring(a) < tostring(b) end
		return aType < bType
	end)
	local parts = { "t", tostring(#keys), ":" }
	for _, key in ipairs(keys) do
		local encodedKey = canonical(key, level + 1)
		local encodedValue = canonical(value[key], level + 1)
		if encodedKey == nil or encodedValue == nil then return nil end
		table.insert(parts, encodedKey .. encodedValue)
	end
	return table.concat(parts)
end

local function safeSnapshot(inventory: any): any
	local items = {}
	for _, stack in ipairs(inventory.Items) do
		table.insert(items, {
			UniqueId = stack.UniqueId,
			ItemId = stack.ItemId,
			Quantity = stack.Quantity,
			Metadata = copyValue(stack.Metadata),
		})
	end
	return {
		MatchId = inventory.MatchId,
		UserId = inventory.UserId,
		Items = items,
		CurrentWeight = inventory.CurrentWeight,
		MaxWeight = inventory.MaxWeight,
		Revision = inventory.Revision,
	}
end

local function normalizeLines(lines: any, definitions: any, allowEmpty: boolean): ({any}?, string?)
	if typeof(lines) ~= "table" or #lines > MAX_TRANSACTION_LINES then
		return nil, "InvalidTransactionLines"
	end
	if not allowEmpty and #lines == 0 then return nil, "EmptyTransactionLines" end
	local normalized = {}
	local seen = {}
	for _, line in ipairs(lines) do
		if typeof(line) ~= "table" or typeof(line.ItemId) ~= "string"
			or #line.ItemId == 0 or #line.ItemId > MAX_ID_LENGTH
			or not isPositiveInteger(line.Quantity) then
			return nil, "InvalidTransactionLine"
		end
		local definition = definitions[line.ItemId]
		if definition == nil then return nil, "UnknownItem" end
		local metadata = line.Metadata
		if metadata ~= nil and typeof(metadata) ~= "table" then return nil, "InvalidMetadata" end
		local copied = if metadata == nil then nil else copyValue(metadata)
		if metadata ~= nil and copied == nil then return nil, "InvalidMetadata" end
		local metaKey = canonical(copied)
		if metaKey == nil then return nil, "InvalidMetadata" end
		local key = line.ItemId .. "|" .. metaKey
		if seen[key] == nil then
			seen[key] = #normalized + 1
			table.insert(normalized, { ItemId = line.ItemId, Quantity = line.Quantity, Metadata = copied })
		else
			normalized[seen[key]].Quantity += line.Quantity
		end
	end
	table.sort(normalized, function(a, b)
		if a.ItemId == b.ItemId then
			return (canonical(a.Metadata) or "") < (canonical(b.Metadata) or "")
		end
		return a.ItemId < b.ItemId
	end)
	for _, line in ipairs(normalized) do
		local definition = definitions[line.ItemId]
		if line.Quantity > definition.MaxTransactionQuantity then
			return nil, "QuantityLimitExceeded"
		end
	end
	return normalized, nil
end

local function computeWeight(items: {any}, definitions: any): number
	local total = 0
	for _, stack in ipairs(items) do
		total += definitions[stack.ItemId].Weight * stack.Quantity
	end
	return total
end

function InventoryService.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.Players ~= nil, "PlayersRequired")
	assert(typeof(dependencies.Config) == "table", "ConfigRequired")
	assert(typeof(dependencies.ItemDefinitions) == "table", "ItemDefinitionsRequired")
	assert(typeof(dependencies.IsEligible) == "function", "InventoryEligibilityRequired")
	assert(typeof(dependencies.MatchId) == "string" and #dependencies.MatchId <= 48 and dependencies.MatchId ~= "", "MatchIdRequired")
	local config = dependencies.Config
	local maxWeight = config.MaxWeight
	local maxRecords = config.MaxOperationRecords or 512
	assert(isFinite(maxWeight) and maxWeight > 0, "InvalidMaxWeight")
	assert(isPositiveInteger(maxRecords), "InvalidOperationLedgerCapacity")

	local definitions = {}
	for itemId, definition in pairs(dependencies.ItemDefinitions) do
		assert(typeof(itemId) == "string" and typeof(definition) == "table", "InvalidItemDefinition")
		assert(definition.ItemId == nil or definition.ItemId == itemId, "ItemIdMismatch")
		assert(isPositiveInteger(definition.StackLimit), "InvalidStackLimit")
		assert(isFinite(definition.Weight) and definition.Weight >= 0, "InvalidItemWeight")
		local maxQuantity = definition.MaxTransactionQuantity or 100000
		assert(isPositiveInteger(maxQuantity), "InvalidMaxTransactionQuantity")
		definitions[itemId] = {
			ItemId = itemId,
			Name = definition.Name or itemId,
			Category = definition.Category or "Uncategorized",
			StackLimit = definition.StackLimit,
			Weight = definition.Weight,
			MaxTransactionQuantity = maxQuantity,
			Usable = definition.Usable == true,
		}
	end

	local self = setmetatable({}, InventoryService)
	self._players = dependencies.Players
	self._isEligible = dependencies.IsEligible
	self._matchId = dependencies.MatchId
	self._maxWeight = maxWeight
	self._maxRecords = maxRecords
	self._definitions = definitions
	self._inventories = {}
	self._ledgers = {}
	self._sequence = 0
	self._destroyed = false
	self.InventoryChanged = Instance.new("BindableEvent")
	return self
end

function InventoryService:_get(player: any)
	if self._destroyed then return nil, "ServiceUnavailable" end
	if typeof(player) ~= "Instance" or not player:IsA("Player")
		or player.Parent ~= self._players then return nil, "InvalidPlayer" end
	local inventory = self._inventories[player.UserId]
	if inventory == nil or inventory.Player ~= player then return nil, "InventoryNotFound" end
	return inventory, nil
end

function InventoryService:CreateInventory(player: any)
	if self._destroyed then return false, nil, "ServiceUnavailable" end
	if typeof(player) ~= "Instance" or not player:IsA("Player")
		or player.Parent ~= self._players then return false, nil, "InvalidPlayer" end
	if self._inventories[player.UserId] ~= nil then return false, nil, "InventoryAlreadyExists" end
	local policyOk, eligible, eligibilityReason = pcall(self._isEligible, player)
	if not policyOk or not eligible then return false, nil, eligibilityReason or "PlayerNotEligible" end
	local inventory = {
		MatchId = self._matchId, UserId = player.UserId, Player = player,
		Items = {}, CurrentWeight = 0, MaxWeight = self._maxWeight, Revision = 0,
	}
	self._inventories[player.UserId] = inventory
	self._ledgers[player.UserId] = {}
	return true, safeSnapshot(inventory), nil
end

function InventoryService:RemoveInventory(player: any)
	if typeof(player) ~= "Instance" or not player:IsA("Player") then return false, "InvalidPlayer" end
	local inventory = self._inventories[player.UserId]
	if inventory == nil then return true, nil end
	if inventory.Player ~= player then return false, "InventoryOwnerMismatch" end
	self._inventories[player.UserId] = nil
	-- Keep the bounded operation ledger until the owning match is destroyed.
	return true, nil
end

function InventoryService:GetInventory(player: any)
	local inventory, reason = self:_get(player)
	if inventory == nil then return nil, reason end
	return safeSnapshot(inventory), nil
end

function InventoryService:GetInventorySnapshot(player: any)
	return self:GetInventory(player)
end

function InventoryService:GetCurrentWeight(player: any)
	local inventory, reason = self:_get(player)
	if inventory == nil then return nil, reason end
	return inventory.CurrentWeight, nil
end

function InventoryService:HasItem(player: any, itemId: string, quantity: number)
	local inventory, reason = self:_get(player)
	if inventory == nil then return false, reason end
	if typeof(itemId) ~= "string" or not isPositiveInteger(quantity) then return false, "InvalidItemQuery" end
	local total = 0
	for _, stack in ipairs(inventory.Items) do
		if stack.ItemId == itemId then total += stack.Quantity end
	end
	return total >= quantity, nil
end

function InventoryService:_buildCandidate(inventory: any, inputs: {any}, outputs: {any})
	local items = {}
	for _, stack in ipairs(inventory.Items) do
		table.insert(items, {
			UniqueId = stack.UniqueId, ItemId = stack.ItemId,
			Quantity = stack.Quantity, Metadata = copyValue(stack.Metadata),
		})
	end

	for _, input in ipairs(inputs) do
		local remaining = input.Quantity
		local metadataKey = canonical(input.Metadata)
		for index = #items, 1, -1 do
			local stack = items[index]
			if stack.ItemId == input.ItemId
				and (input.Metadata == nil or canonical(stack.Metadata) == metadataKey) then
				local taken = math.min(remaining, stack.Quantity)
				stack.Quantity -= taken
				remaining -= taken
				if stack.Quantity == 0 then table.remove(items, index) end
				if remaining == 0 then break end
			end
		end
		if remaining > 0 then return nil, "InsufficientItems" end
	end

	for _, output in ipairs(outputs) do
		local definition = self._definitions[output.ItemId]
		local metadataKey = canonical(output.Metadata)
		local remaining = output.Quantity
		for _, stack in ipairs(items) do
			if stack.ItemId == output.ItemId and canonical(stack.Metadata) == metadataKey then
				local room = definition.StackLimit - stack.Quantity
				if room > 0 then
					local added = math.min(room, remaining)
					stack.Quantity += added
					remaining -= added
				end
				if remaining == 0 then break end
			end
		end
		while remaining > 0 do
			local added = math.min(definition.StackLimit, remaining)
			self._sequence += 1
			table.insert(items, {
				UniqueId = self._matchId .. ":" .. tostring(inventory.UserId) .. ":"
					.. tostring(inventory.Revision + 1) .. ":" .. tostring(self._sequence),
				ItemId = output.ItemId, Quantity = added, Metadata = copyValue(output.Metadata),
			})
			remaining -= added
		end
	end

	local weight = computeWeight(items, self._definitions)
	if weight > inventory.MaxWeight + WEIGHT_EPSILON then return nil, "InventoryCapacityExceeded" end
	return { Items = items, CurrentWeight = weight }, nil
end

function InventoryService:ApplyInventoryTransaction(
	player: any, operationId: string, expectedRevision: number,
	inputs: any, outputs: any, sourceService: string, relatedContext: any
)
	local inventory, getReason = self:_get(player)
	if inventory == nil then return "Unavailable", nil, getReason end
	if typeof(operationId) ~= "string" or #operationId == 0 or #operationId > MAX_ID_LENGTH
		or not isFinite(expectedRevision) or expectedRevision < 0 or expectedRevision % 1 ~= 0
		or ALLOWED_SOURCES[sourceService] ~= true then
		return "Rejected", safeSnapshot(inventory), "InvalidTransactionEnvelope"
	end
	local normalizedInputs, inputReason = normalizeLines(inputs, self._definitions, true)
	local normalizedOutputs, outputReason = normalizeLines(outputs, self._definitions, true)
	if normalizedInputs == nil or normalizedOutputs == nil then
		return "Rejected", safeSnapshot(inventory), inputReason or outputReason
	end
	if #normalizedInputs == 0 and #normalizedOutputs == 0 then
		return "Rejected", safeSnapshot(inventory), "EmptyTransaction"
	end
	local contextCopy = if relatedContext == nil then {} else copyValue(relatedContext)
	local contextKey = canonical(contextCopy)
	if contextCopy == nil or contextKey == nil then
		return "Rejected", safeSnapshot(inventory), "InvalidRelatedContext"
	end
	local payload = canonical({
		Inputs = normalizedInputs, Outputs = normalizedOutputs,
		SourceService = sourceService, RelatedContext = contextCopy,
	})
	if payload == nil then return "Rejected", safeSnapshot(inventory), "InvalidTransactionPayload" end
	local fingerprint = payload
	local ledger = self._ledgers[player.UserId]
	if ledger == nil then return "Unavailable", safeSnapshot(inventory), "OperationLedgerUnavailable" end
	local previous = ledger[operationId]
	if previous ~= nil then
		if previous.Fingerprint ~= fingerprint then
			return "Conflict", safeSnapshot(inventory), "OperationIdPayloadMismatch"
		end
		local replayStatus = if previous.Status == "Succeeded" then "AlreadyApplied" else previous.Status
		return replayStatus, copyValue(previous.Snapshot), copyValue(previous.Result)
	end
	if inventory.Revision ~= expectedRevision then
		return "Conflict", safeSnapshot(inventory), "InventoryRevisionConflict"
	end
	local count = 0
	for _ in pairs(ledger) do count += 1 end
	if count >= self._maxRecords then
		return "Unavailable", safeSnapshot(inventory), "OperationLedgerFull"
	end

	local candidate, candidateReason = self:_buildCandidate(inventory, normalizedInputs, normalizedOutputs)
	if candidate == nil then
		ledger[operationId] = {
			Fingerprint = fingerprint, Status = "Rejected",
			Snapshot = safeSnapshot(inventory), Result = candidateReason,
		}
		return "Rejected", safeSnapshot(inventory), candidateReason
	end

	-- Non-yielding commit boundary: no external calls occur between candidate
	-- validation, live-state replacement, and operation outcome recording.
	inventory.Items = candidate.Items
	inventory.CurrentWeight = candidate.CurrentWeight
	inventory.Revision += 1
	local snapshot = safeSnapshot(inventory)
	local result = {
		OperationId = operationId, SourceService = sourceService,
		Revision = inventory.Revision, InputLines = #normalizedInputs, OutputLines = #normalizedOutputs,
	}
	ledger[operationId] = { Fingerprint = fingerprint, Status = "Succeeded", Snapshot = copyValue(snapshot), Result = copyValue(result) }
	self.InventoryChanged:Fire(player, copyValue(snapshot), operationId, sourceService)
	return "Succeeded", snapshot, result
end

function InventoryService:GetTransactionStatus(player: any, operationId: string)
	local inventory, reason = self:_get(player)
	if inventory == nil then return "Unavailable", nil, reason end
	if typeof(operationId) ~= "string" or #operationId == 0 or #operationId > MAX_ID_LENGTH then
		return "Rejected", safeSnapshot(inventory), "InvalidOperationId"
	end
	local entry = self._ledgers[player.UserId] and self._ledgers[player.UserId][operationId]
	if entry == nil then return "Rejected", safeSnapshot(inventory), "OperationNotFound" end
	return entry.Status, copyValue(entry.Snapshot), copyValue(entry.Result)
end

function InventoryService:_legacyTransaction(player: any, inputs: {any}, outputs: {any}, source: string)
	local snapshot, reason = self:GetInventorySnapshot(player)
	if snapshot == nil then return false, nil, reason end
	self._sequence += 1
	local operationId = self._matchId .. ":inventory:" .. tostring(player.UserId) .. ":" .. tostring(self._sequence)
	local status, resultSnapshot, operationResult = self:ApplyInventoryTransaction(
		player, operationId, snapshot.Revision, inputs, outputs, source, {}
	)
	return status == "Succeeded" or status == "AlreadyApplied", resultSnapshot, operationResult
end

function InventoryService:AddItem(player: any, itemId: string, quantity: number, metadata: any)
	return self:_legacyTransaction(player, {}, { { ItemId = itemId, Quantity = quantity, Metadata = metadata } }, "InventoryService")
end

function InventoryService:RemoveItem(player: any, itemId: string, quantity: number)
	return self:_legacyTransaction(player, { { ItemId = itemId, Quantity = quantity } }, {}, "InventoryService")
end

function InventoryService:UseItem(player: any, uniqueId: string)
	local inventory, reason = self:_get(player)
	if inventory == nil then return false, nil, reason end
	if typeof(uniqueId) ~= "string" then return false, safeSnapshot(inventory), "InvalidUniqueId" end
	local stack = nil
	for _, candidate in ipairs(inventory.Items) do
		if candidate.UniqueId == uniqueId then stack = candidate break end
	end
	if stack == nil then return false, safeSnapshot(inventory), "ItemNotFound" end
	local definition = self._definitions[stack.ItemId]
	if not definition.Usable then return false, safeSnapshot(inventory), "ItemNotUsable" end
	return false, safeSnapshot(inventory), "UseEffectHandlerUnavailable"
end

function InventoryService:TransferItem(fromPlayer: any, toPlayer: any, itemId: string, quantity: number)
	-- OD-028 keeps player-to-player transfers disabled until a separately approved
	-- transfer policy and complete two-inventory commit contract are integrated.
	return false, nil, "ItemTransferDisabledByOD028"
end

function InventoryService:GetReadiness(matchId: string)
	if self._destroyed or matchId ~= self._matchId then return { Ready = false, Reason = "ServiceUnavailable" } end
	local count = 0
	for _ in pairs(self._definitions) do count += 1 end
	return { Ready = count > 0, MatchId = self._matchId, ItemDefinitionCount = count,
		Reason = if count > 0 then nil else "ItemCatalogEmpty" }
end

function InventoryService:DestroyMatch(matchId: string, reason: string)
	if matchId ~= self._matchId then return false, "MatchIdMismatch" end
	table.clear(self._inventories)
	table.clear(self._ledgers)
	return true, nil
end

function InventoryService:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	table.clear(self._inventories)
	table.clear(self._ledgers)
	self.InventoryChanged:Destroy()
	return true
end

return InventoryService
