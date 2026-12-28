--!strict
-- RUINED_SEASON | CraftingService
-- Server-authored recipes; every craft is one atomic InventoryService transaction.

local CraftingService = {}
CraftingService.__index = CraftingService

local MAX_REQUEST_ID = 96
local MAX_OPERATIONS = 512

local function isInteger(value: any): boolean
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

local function validId(value: any): boolean
	return typeof(value) == "string" and #value > 0 and #value <= MAX_REQUEST_ID
		and string.match(value, "^[%w_%-:%.]+$") ~= nil
end

function CraftingService.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.Players ~= nil, "PlayersRequired")
	assert(dependencies.InventoryService ~= nil, "InventoryServiceRequired")
	assert(typeof(dependencies.MatchId) == "string" and dependencies.MatchId ~= "", "MatchIdRequired")
	assert(typeof(dependencies.Clock or os.time) == "function", "InvalidClock")
	local self = setmetatable({}, CraftingService)
	self._players = dependencies.Players
	self._inventory = dependencies.InventoryService
	self._matchId = dependencies.MatchId
	self._clock = dependencies.Clock or os.time
	self._validatePlayer = dependencies.ValidatePlayer
	self._validateStation = dependencies.ValidateStation
	self._getPhase = dependencies.GetPhase
	self._catalog = {}
	self._operations = {}
	self._initialized = false
	self._destroyed = false
	self.CraftChanged = Instance.new("BindableEvent")
	return self
end

function CraftingService:Initialize(matchContext: any, recipeCatalog: any)
	if self._destroyed then return false, nil, "ServiceUnavailable" end
	if self._initialized then return false, nil, "AlreadyInitialized" end
	if typeof(matchContext) ~= "table" or matchContext.MatchId ~= self._matchId
		or typeof(matchContext.MapId) ~= "string" or typeof(matchContext.MapVersion) ~= "string"
		or typeof(recipeCatalog) ~= "table" then
		return false, nil, "InvalidMatchContext"
	end
	local catalog = {}
	for recipeId, recipe in pairs(recipeCatalog) do
		if typeof(recipeId) ~= "string" or typeof(recipe) ~= "table"
			or recipe.RecipeId ~= recipeId or typeof(recipe.RecipeVersion) ~= "string"
			or typeof(recipe.Inputs) ~= "table" or typeof(recipe.Outputs) ~= "table"
			or #recipe.Inputs == 0 or #recipe.Outputs == 0 then
			return false, nil, "InvalidRecipeDefinition"
		end
		for _, line in ipairs(recipe.Inputs) do
			if typeof(line) ~= "table" or typeof(line.ItemId) ~= "string" or not isInteger(line.Quantity) then
				return false, nil, "InvalidRecipeInputs"
			end
		end
		for _, line in ipairs(recipe.Outputs) do
			if typeof(line) ~= "table" or typeof(line.ItemId) ~= "string" or not isInteger(line.Quantity) then
				return false, nil, "InvalidRecipeOutputs"
			end
		end
		catalog[recipeId] = copy(recipe)
	end
	self._context = {
		MatchId = self._matchId, MapId = matchContext.MapId,
		MapVersion = matchContext.MapVersion, ConfigVersion = matchContext.ConfigVersion,
	}
	self._catalog = catalog
	self._initialized = true
	return true, self:GetReadiness(self._matchId), nil
end

function CraftingService:_eligible(player: any, recipe: any, stationContext: any)
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= self._players then
		return false, "InvalidPlayer"
	end
	if self._validatePlayer ~= nil then
		local ok, reason = self._validatePlayer(player, recipe)
		if not ok then return false, reason or "PlayerNotEligible" end
	end
	if self._getPhase ~= nil then
		local phase = self._getPhase()
		if typeof(recipe.AllowedPhases) == "table" and recipe.AllowedPhases[phase] ~= true then
			return false, "PhaseNotAllowed"
		end
	end
	if self._validateStation ~= nil then
		local ok, reason = self._validateStation(player, stationContext, recipe)
		if not ok then return false, reason or "InvalidStation" end
	elseif recipe.RequiredStationTag ~= nil then
		return false, "StationValidatorUnavailable"
	end
	return true, nil
end

function CraftingService:GetRecipeSnapshot(recipeId: string, playerContext: any)
	if not self._initialized or self._destroyed then return nil, "ServiceUnavailable" end
	local recipe = self._catalog[recipeId]
	if recipe == nil then return nil, "RecipeNotFound" end
	return {
		RecipeId = recipe.RecipeId, RecipeVersion = recipe.RecipeVersion,
		DisplayName = recipe.DisplayName or recipeId, Description = recipe.Description or "",
		Category = recipe.Category or "General", Inputs = copy(recipe.Inputs),
		Outputs = copy(recipe.Outputs), RequiredStationTag = recipe.RequiredStationTag,
	}, nil
end

function CraftingService:GetAvailableRecipeSnapshots(player: any)
	if not self._initialized then return nil, "ServiceUnavailable" end
	local result = {}
	for recipeId in pairs(self._catalog) do
		local snapshot = self:GetRecipeSnapshot(recipeId, nil)
		if snapshot ~= nil then table.insert(result, snapshot) end
	end
	table.sort(result, function(a, b) return a.RecipeId < b.RecipeId end)
	return result, nil
end

function CraftingService:CanCraft(player: any, recipeId: string, stationContext: any)
	if not self._initialized or self._destroyed then return false, "ServiceUnavailable" end
	local recipe = self._catalog[recipeId]
	if recipe == nil then return false, "RecipeNotFound" end
	local eligible, reason = self:_eligible(player, recipe, stationContext)
	if not eligible then return false, reason end
	local snapshot, inventoryReason = self._inventory:GetInventorySnapshot(player)
	if snapshot == nil then return false, inventoryReason end
	local totals = {}
	for _, stack in ipairs(snapshot.Items) do totals[stack.ItemId] = (totals[stack.ItemId] or 0) + stack.Quantity end
	for _, input in ipairs(recipe.Inputs) do
		if (totals[input.ItemId] or 0) < input.Quantity then return false, "InsufficientItems" end
	end
	return true, nil
end

function CraftingService:BeginCraft(player: any, recipeId: string, stationContext: any, requestId: string)
	if not self._initialized or self._destroyed then return "Unavailable", nil, "ServiceUnavailable" end
	if not validId(requestId) then return "Rejected", nil, "InvalidRequestId" end
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= self._players then
		return "Rejected", nil, "InvalidPlayer"
	end
	local key = tostring(player.UserId) .. "|" .. requestId
	local previous = self._operations[key]
	if previous ~= nil then
		if previous.RecipeId ~= recipeId then return "Conflict", copy(previous), "RequestPayloadMismatch" end
		return previous.Status, copy(previous), previous.Reason
	end
	local count = 0
	for _ in pairs(self._operations) do count += 1 end
	if count >= MAX_OPERATIONS then return "Unavailable", nil, "CraftLedgerFull" end
	local recipe = self._catalog[recipeId]
	if recipe == nil then return "Rejected", nil, "RecipeNotFound" end
	local eligible, eligibleReason = self:_eligible(player, recipe, stationContext)
	if not eligible then return "Rejected", nil, eligibleReason end
	local inventorySnapshot, snapshotReason = self._inventory:GetInventorySnapshot(player)
	if inventorySnapshot == nil then return "Unavailable", nil, snapshotReason end
	local operationId = self._matchId .. ":craft:" .. tostring(player.UserId) .. ":" .. requestId
	local status, newSnapshot, operationResult = self._inventory:ApplyInventoryTransaction(
		player, operationId, inventorySnapshot.Revision,
		recipe.Inputs, recipe.Outputs, "CraftingService",
		{ RecipeId = recipeId, RecipeVersion = recipe.RecipeVersion }
	)
	local record = {
		MatchId = self._matchId, UserId = player.UserId, RequestId = requestId,
		OperationId = operationId, RecipeId = recipeId, RecipeVersion = recipe.RecipeVersion,
		Status = status, InventoryRevision = if newSnapshot then newSnapshot.Revision else nil,
		Reason = if status == "Succeeded" or status == "AlreadyApplied" then nil else operationResult,
		CreatedAt = self._clock(),
	}
	self._operations[key] = record
	if status == "Succeeded" then
		self.CraftChanged:Fire("CraftCompleted", copy(record))
	elseif status == "Pending" or status == "Unavailable" then
		self.CraftChanged:Fire("CraftPendingReconciliation", copy(record))
	else
		self.CraftChanged:Fire("CraftRejected", copy(record))
	end
	return status, copy(record), record.Reason
end

function CraftingService:GetCraftStatus(matchId: string, userId: number, requestId: string)
	if matchId ~= self._matchId or not isInteger(userId) or not validId(requestId) then
		return "Rejected", nil, "InvalidCraftIdentity"
	end
	local record = self._operations[tostring(userId) .. "|" .. requestId]
	if record == nil then return "Rejected", nil, "OperationNotFound" end
	return record.Status, copy(record), record.Reason
end

function CraftingService:CancelCraft(player: any, requestId: string, reason: string)
	-- Crafts commit synchronously through one inventory transaction; cancellation
	-- after BeginCraft cannot safely reverse a completed transaction.
	return "Rejected", nil, "CraftAlreadyAtomic"
end

function CraftingService:CommitCraft(player: any, requestId: string)
	return self:GetCraftStatus(self._matchId, player.UserId, requestId)
end

function CraftingService:ReconcilePendingOperations()
	local pending = {}
	for _, record in pairs(self._operations) do
		if record.Status == "Pending" or record.Status == "Unavailable" then
			local player = self._players:GetPlayerByUserId(record.UserId)
			if player ~= nil then
				local status, snapshot, result = self._inventory:GetTransactionStatus(player, record.OperationId)
				if status ~= "Rejected" then
					record.Status = status
					record.InventoryRevision = if snapshot then snapshot.Revision else record.InventoryRevision
					record.Reason = if status == "Succeeded" or status == "AlreadyApplied" then nil else result
				end
			end
			table.insert(pending, copy(record))
		end
	end
	return pending, nil
end

function CraftingService:GetReadiness(matchId: string)
	if self._destroyed or not self._initialized or matchId ~= self._matchId then
		return { Ready = false, Reason = "NotInitialized" }
	end
	return { Ready = true, MatchId = self._matchId, MapId = self._context.MapId, RecipeCount = (function()
		local count = 0
		for _ in pairs(self._catalog) do count += 1 end
		return count
	end)() }
end

function CraftingService:DestroyMatch(matchId: string, reason: string)
	if matchId ~= self._matchId then return false, "MatchIdMismatch" end
	self._initialized = false
	table.clear(self._catalog)
	-- Keep operation results until Destroy so a late same-server retry can be answered.
	return true, nil
end

function CraftingService:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	table.clear(self._catalog)
	table.clear(self._operations)
	self.CraftChanged:Destroy()
	return true
end

return CraftingService
