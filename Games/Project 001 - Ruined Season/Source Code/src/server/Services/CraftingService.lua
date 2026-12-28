--!strict
-- RUINED_SEASON | CraftingService
-- BeginCraft creates a non-consuming Ready operation. CommitCraft performs one
-- all-or-nothing InventoryService transaction. Timed crafting is intentionally absent.

local CraftingService = {}
CraftingService.__index = CraftingService

local MAX_REQUEST_ID = 40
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

local function canonical(value: any): string?
	if value == nil then return "nil" end
	local kind = typeof(value)
	if kind == "string" then return "s" .. #value .. ":" .. value end
	if kind == "number" then
		if value ~= value or value == math.huge or value == -math.huge then return nil end
		return "n" .. string.format("%.17g", value)
	end
	if kind == "boolean" then return if value then "b1" else "b0" end
	if kind ~= "table" then return nil end
	local keys = {}
	for key in pairs(value) do
		if typeof(key) ~= "string" then return nil end
		table.insert(keys, key)
	end
	table.sort(keys)
	local parts = {}
	for _, key in ipairs(keys) do
		local child = canonical(value[key])
		if child == nil then return nil end
		table.insert(parts, key .. "=" .. child)
	end
	return "{" .. table.concat(parts, ";") .. "}"
end

local function validId(value: any): boolean
	return typeof(value) == "string" and #value > 0 and #value <= MAX_REQUEST_ID
		and string.match(value, "^[%w_%-:%.]+$") ~= nil
end

function CraftingService.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.Players ~= nil, "PlayersRequired")
	assert(dependencies.InventoryService ~= nil, "InventoryServiceRequired")
	assert(typeof(dependencies.MatchId) == "string" and #dependencies.MatchId <= 48 and dependencies.MatchId ~= "", "MatchIdRequired")
	assert(typeof(dependencies.ValidatePlayer) == "function", "ValidatePlayerRequired")
	assert(typeof(dependencies.GetPhase) == "function", "GetPhaseRequired")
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
	local policyOk, ok, reason = pcall(self._validatePlayer, player, recipe)
	if not policyOk then return false, "PlayerEligibilityPolicyError" end
	if not ok then return false, reason or "PlayerNotEligible" end
	local phaseOk, phase = pcall(self._getPhase)
	if not phaseOk then return false, "MatchPhaseUnavailable" end
	if typeof(recipe.AllowedPhases) == "table" and recipe.AllowedPhases[phase] ~= true then
		return false, "PhaseNotAllowed"
	end
	if recipe.RequiredStationTag ~= nil then
		if self._validateStation == nil then return false, "StationValidatorUnavailable" end
		local stationCallOk, stationOk, stationReason = pcall(self._validateStation, player, stationContext, recipe)
		if not stationCallOk then return false, "StationPolicyError" end
		if not stationOk then return false, stationReason or "InvalidStation" end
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

function CraftingService:_operationSnapshot(record: any)
	return {
		MatchId = record.MatchId, UserId = record.UserId, RequestId = record.RequestId,
		OperationId = record.OperationId, RecipeId = record.RecipeId,
		RecipeVersion = record.RecipeVersion, State = record.State,
		Status = record.Status, InventoryRevision = record.InventoryRevision,
		CreatedAt = record.CreatedAt, CompletedAt = record.CompletedAt,
		Reason = record.Reason,
	}
end

function CraftingService:BeginCraft(player: any, recipeId: string, stationContext: any, requestId: string)
	if not self._initialized or self._destroyed then return "Unavailable", nil, "ServiceUnavailable" end
	if not validId(requestId) then return "Rejected", nil, "InvalidRequestId" end
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= self._players then
		return "Rejected", nil, "InvalidPlayer"
	end
	local recipe = self._catalog[recipeId]
	if recipe == nil then return "Rejected", nil, "RecipeNotFound" end
	local stationFingerprint = canonical(stationContext)
	if stationFingerprint == nil then return "Rejected", nil, "InvalidStationContext" end
	local fingerprint = recipeId .. "|" .. recipe.RecipeVersion .. "|" .. stationFingerprint
	local key = tostring(player.UserId) .. "|" .. requestId
	local previous = self._operations[key]
	if previous ~= nil then
		if previous.Fingerprint ~= fingerprint then return "Conflict", self:_operationSnapshot(previous), "RequestPayloadMismatch" end
		local replayStatus = if previous.State == "Ready" or previous.State == "Completed" or previous.State == "Cancelled"
			then "AlreadyApplied" else previous.Status
		return replayStatus, self:_operationSnapshot(previous), previous.Reason
	end
	local count = 0
	for _ in pairs(self._operations) do count += 1 end
	if count >= MAX_OPERATIONS then return "Unavailable", nil, "CraftLedgerFull" end
	local canCraft, canReason = self:CanCraft(player, recipeId, stationContext)
	if not canCraft then return "Rejected", nil, canReason end
	local inventorySnapshot, snapshotReason = self._inventory:GetInventorySnapshot(player)
	if inventorySnapshot == nil then return "Unavailable", nil, snapshotReason end
	local operationId = self._matchId .. ":craft:" .. tostring(player.UserId) .. ":" .. requestId
	local record = {
		MatchId = self._matchId, UserId = player.UserId, RequestId = requestId,
		OperationId = operationId, RecipeId = recipeId, RecipeVersion = recipe.RecipeVersion,
		Recipe = copy(recipe), StationContext = copy(stationContext),
		Fingerprint = fingerprint, Status = "Succeeded", State = "Ready",
		InventoryRevision = inventorySnapshot.Revision, CreatedAt = self._clock(),
	}
	self._operations[key] = record
	self.CraftChanged:Fire("CraftReady", self:_operationSnapshot(record))
	return "Succeeded", self:_operationSnapshot(record), nil
end

function CraftingService:CommitCraft(player: any, requestId: string)
	if not self._initialized or self._destroyed then return "Unavailable", nil, "ServiceUnavailable" end
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= self._players
		or not validId(requestId) then
		return "Rejected", nil, "InvalidCraftCommit"
	end
	local key = tostring(player.UserId) .. "|" .. requestId
	local record = self._operations[key]
	if record == nil then return "Rejected", nil, "CraftOperationNotFound" end
	if record.State == "Completed" then return "AlreadyApplied", self:_operationSnapshot(record), nil end
	if record.State == "Cancelled" then return "Rejected", self:_operationSnapshot(record), "CraftCancelled" end
	if record.State == "Rejected" then return "Rejected", self:_operationSnapshot(record), record.Reason or "CraftRejected" end
	if record.State == "Committing" then return "Pending", self:_operationSnapshot(record), "CraftCommitInProgress" end
	if record.State == "PendingReconciliation" then
		local status, snapshot, result = self._inventory:GetTransactionStatus(player, record.OperationId)
		if status == "Succeeded" or status == "AlreadyApplied" then
			record.Status = "Succeeded"
			record.State = "Completed"
			record.InventoryRevision = if snapshot then snapshot.Revision else record.InventoryRevision
			record.CompletedAt = self._clock()
			record.Reason = nil
			self.CraftChanged:Fire("CraftCompleted", self:_operationSnapshot(record))
			return "AlreadyApplied", self:_operationSnapshot(record), nil
		end
		if status == "Rejected" and result == "OperationNotFound" then
			record.Status = "Succeeded"
			record.State = "Ready"
			record.Reason = nil
			return self:CommitCraft(player, requestId)
		end
		if status == "Rejected" then
			record.Status = "Rejected"
			record.State = "Rejected"
			record.Reason = result
			return "Rejected", self:_operationSnapshot(record), result
		end
		return "Pending", self:_operationSnapshot(record), result or "CraftOutcomeUncertain"
	end
	if record.State ~= "Ready" then return "Conflict", self:_operationSnapshot(record), "CraftNotCommittable" end
	record.State = "Committing"
	record.Status = "Pending"
	local recipe = self._catalog[record.RecipeId]
	if recipe == nil or recipe.RecipeVersion ~= record.RecipeVersion then
		record.Status = "Rejected"
		record.State = "Rejected"
		record.Reason = "RecipeVersionUnavailable"
		return "Rejected", self:_operationSnapshot(record), record.Reason
	end
	local eligible, eligibleReason = self:_eligible(player, recipe, record.StationContext)
	if not eligible then
		record.Status = "Rejected"
		record.State = "Rejected"
		record.Reason = eligibleReason
		return "Rejected", self:_operationSnapshot(record), eligibleReason
	end
	local snapshot, snapshotReason = self._inventory:GetInventorySnapshot(player)
	if snapshot == nil then
		record.Status = "Unavailable"
		record.State = "Ready"
		record.Reason = snapshotReason
		return "Unavailable", self:_operationSnapshot(record), snapshotReason
	end
	local status, updatedSnapshot, result = self._inventory:ApplyInventoryTransaction(
		player, record.OperationId, snapshot.Revision, recipe.Inputs, recipe.Outputs,
		"CraftingService", { RecipeId = record.RecipeId, RecipeVersion = record.RecipeVersion }
	)
	if status == "Conflict" then
		local refreshed = self._inventory:GetInventorySnapshot(player)
		if refreshed ~= nil then
			status, updatedSnapshot, result = self._inventory:ApplyInventoryTransaction(
				player, record.OperationId, refreshed.Revision, recipe.Inputs, recipe.Outputs,
				"CraftingService", { RecipeId = record.RecipeId, RecipeVersion = record.RecipeVersion }
			)
		end
	end
	record.Status = status
	record.InventoryRevision = if updatedSnapshot then updatedSnapshot.Revision else record.InventoryRevision
	record.Reason = if status == "Succeeded" or status == "AlreadyApplied" then nil else result
	if status == "Succeeded" or status == "AlreadyApplied" then
		record.State = "Completed"
		record.CompletedAt = self._clock()
		self.CraftChanged:Fire("CraftCompleted", self:_operationSnapshot(record))
	elseif status == "Pending" or status == "Unavailable" then
		record.State = "PendingReconciliation"
		self.CraftChanged:Fire("CraftPendingReconciliation", self:_operationSnapshot(record))
	elseif status == "Conflict" then
		record.State = "Ready"
		self.CraftChanged:Fire("CraftConflict", self:_operationSnapshot(record))
	else
		record.State = "Rejected"
		self.CraftChanged:Fire("CraftRejected", self:_operationSnapshot(record))
	end
	return status, self:_operationSnapshot(record), record.Reason
end

function CraftingService:GetCraftStatus(matchId: string, userId: number, requestId: string)
	if matchId ~= self._matchId or not isInteger(userId) or not validId(requestId) then
		return "Rejected", nil, "InvalidCraftIdentity"
	end
	local record = self._operations[tostring(userId) .. "|" .. requestId]
	if record == nil then return "Rejected", nil, "OperationNotFound" end
	return record.Status, self:_operationSnapshot(record), record.Reason
end

function CraftingService:CancelCraft(player: any, requestId: string, reason: string)
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= self._players
		or not validId(requestId) then return "Rejected", nil, "InvalidCraftCancellation" end
	local record = self._operations[tostring(player.UserId) .. "|" .. requestId]
	if record == nil then return "Rejected", nil, "CraftOperationNotFound" end
	if record.State == "Ready" then
		record.State = "Cancelled"
		record.Status = "Succeeded"
		record.Reason = reason
		self.CraftChanged:Fire("CraftCancelled", self:_operationSnapshot(record))
		return "Succeeded", self:_operationSnapshot(record), nil
	end
	if record.State == "Completed" then return "Rejected", self:_operationSnapshot(record), "CraftAlreadyCommitted" end
	return "Conflict", self:_operationSnapshot(record), "CraftNotCancellable"
end

function CraftingService:ReconcilePendingOperations()
	local pending = {}
	for _, record in pairs(self._operations) do
		if record.State == "PendingReconciliation" then
			local player = self._players:GetPlayerByUserId(record.UserId)
			if player ~= nil then
				local status, snapshot, result = self._inventory:GetTransactionStatus(player, record.OperationId)
				if status == "Succeeded" or status == "AlreadyApplied" then
					record.Status = "Succeeded"
					record.State = "Completed"
					record.InventoryRevision = if snapshot then snapshot.Revision else record.InventoryRevision
					record.CompletedAt = self._clock()
					record.Reason = nil
				elseif status == "Rejected" and result == "OperationNotFound" then
					record.Status = "Succeeded"
					record.State = "Ready"
					record.Reason = nil
				elseif status == "Rejected" then
					record.Status = "Rejected"
					record.State = "Rejected"
					record.Reason = result
				end
			end
			table.insert(pending, self:_operationSnapshot(record))
		end
	end
	return pending, nil
end

function CraftingService:GetReadiness(matchId: string)
	if self._destroyed or not self._initialized or matchId ~= self._matchId then
		return { Ready = false, Reason = "NotInitialized" }
	end
	local count = 0
	for _ in pairs(self._catalog) do count += 1 end
	return { Ready = count > 0, MatchId = self._matchId, MapId = self._context.MapId, RecipeCount = count,
		Reason = if count > 0 then nil else "RecipeCatalogEmpty" }
end

function CraftingService:DestroyMatch(matchId: string, reason: string)
	if matchId ~= self._matchId then return false, "MatchIdMismatch" end
	self._initialized = false
	table.clear(self._catalog)
	-- Keep operation results until service destruction for same-server retries.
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
