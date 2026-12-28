--!strict
-- RUINED_SEASON | ShelterService
-- Match-local structure ownership. Geometry and world creation are injected adapters.

local ShelterService = {}
ShelterService.__index = ShelterService

local function finite(value: any): boolean
	return typeof(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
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
	if kind == "Vector3" or kind == "CFrame" then return kind .. ":" .. tostring(value) end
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

function ShelterService.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.Players ~= nil, "PlayersRequired")
	assert(dependencies.InventoryService ~= nil, "InventoryServiceRequired")
	assert(typeof(dependencies.ValidatePlayer) == "function", "ValidatePlayerRequired")
	assert(typeof(dependencies.ValidatePlacement) == "function", "ValidatePlacementRequired")
	assert(typeof(dependencies.SpawnStructure) == "function", "SpawnStructureRequired")
	assert(typeof(dependencies.MatchId) == "string" and #dependencies.MatchId <= 48 and dependencies.MatchId ~= "", "MatchIdRequired")
	local self = setmetatable({}, ShelterService)
	self._players = dependencies.Players
	self._inventory = dependencies.InventoryService
	self._crafting = dependencies.CraftingService
	self._matchId = dependencies.MatchId
	self._validatePlayer = dependencies.ValidatePlayer
	self._validatePlacement = dependencies.ValidatePlacement
	self._spawnStructure = dependencies.SpawnStructure
	self._clock = dependencies.Clock or os.time
	self._definitions = {}
	self._structures = {}
	self._reservations = {}
	self._requests = {}
	self._effects = {}
	self._repairs = {}
	self._initialized = false
	self._destroyed = false
	self.StructureChanged = Instance.new("BindableEvent")
	return self
end

function ShelterService:Initialize(matchContext: any, mapContext: any, definitions: any)
	if self._destroyed then return false, nil, "ServiceUnavailable" end
	if self._initialized then return false, nil, "AlreadyInitialized" end
	if typeof(matchContext) ~= "table" or matchContext.MatchId ~= self._matchId
		or typeof(matchContext.MapId) ~= "string" or typeof(matchContext.MapVersion) ~= "string"
		or typeof(mapContext) ~= "table" or typeof(mapContext.Model) ~= "Instance"
		or typeof(mapContext.ShelterZones) ~= "Instance" or typeof(definitions) ~= "table" then
		return false, nil, "InvalidShelterContext"
	end
	for buildableId, definition in pairs(definitions) do
		if typeof(buildableId) ~= "string" or typeof(definition) ~= "table"
			or definition.BuildableId ~= buildableId
			or typeof(definition.RequiredRecipeId) ~= "string"
			or not finite(definition.MaximumHealth) or definition.MaximumHealth <= 0 then
			return false, nil, "InvalidBuildableDefinition"
		end
		self._definitions[buildableId] = copy(definition)
	end
	self._context = { MatchId = self._matchId, MapId = matchContext.MapId, MapVersion = matchContext.MapVersion, Model = mapContext.Model, ShelterZones = mapContext.ShelterZones, RegisteredDamageSources = copy(matchContext.RegisteredDamageSources or {}) }
	self._initialized = true
	return true, self:GetReadiness(self._matchId), nil
end

function ShelterService:_snapshot(structure: any)
	return {
		MatchId = self._matchId, StructureId = structure.StructureId,
		BuildableId = structure.BuildableId, DefinitionVersion = structure.DefinitionVersion,
		OwnerUserId = structure.OwnerUserId, RegionId = structure.RegionId,
		Transform = structure.Transform, Health = structure.Health,
		MaximumHealth = structure.MaximumHealth, State = structure.State,
		Revision = structure.Revision, CreatedAt = structure.CreatedAt,
	}
end

function ShelterService:_updatePlacementRecord(reservation: any, status: string, reason: string?)
	local key = tostring(reservation.OwnerUserId) .. "|" .. reservation.RequestId
	local record = self._requests[key]
	if record ~= nil then
		record.Status = status
		record.State = reservation.State
		record.Reason = reason
		record.ReservationId = reservation.ReservationId
		record.StructureId = reservation.StructureId
	end
	reservation.Reason = reason
end

function ShelterService:CanPlace(player: any, buildableId: string, placementRequest: any)
	if not self._initialized or self._destroyed then return "Rejected", nil, "ServiceUnavailable" end
	local definition = self._definitions[buildableId]
	if definition == nil then return "Rejected", nil, "BuildableNotFound" end
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= self._players then
		return "Rejected", nil, "InvalidPlayer"
	end
	local playerPolicyOk, eligible, eligibilityReason = pcall(self._validatePlayer, player, definition)
	if not playerPolicyOk then return "Unavailable", nil, "PlayerEligibilityPolicyError" end
	if not eligible then return "Rejected", nil, eligibilityReason or "PlayerNotEligible" end
	local placementPolicyOk, ok, validated, reason = pcall(self._validatePlacement, player, definition, placementRequest, self._context)
	if not placementPolicyOk then return "Unavailable", nil, "PlacementPolicyError" end
	if not ok then return "Rejected", nil, reason or "InvalidPlacement" end
	return "Allowed", copy(validated), nil
end

function ShelterService:ReservePlacement(player: any, buildableId: string, placementRequest: any, requestId: string)
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= self._players then
		return "Rejected", nil, "InvalidPlayer"
	end
	if typeof(requestId) ~= "string" or #requestId == 0 or #requestId > 40 then
		return "Rejected", nil, "InvalidRequestId"
	end
	local requestFingerprint = canonical({ BuildableId = buildableId, Placement = placementRequest })
	if requestFingerprint == nil then return "Rejected", nil, "InvalidPlacementRequest" end
	local requestKey = tostring(player.UserId) .. "|" .. requestId
	local prior = self._requests[requestKey]
	if prior ~= nil then
		if prior.Fingerprint ~= requestFingerprint then return "Conflict", copy(prior), "RequestPayloadMismatch" end
		if prior.State == "Validating" then return "Pending", copy(prior), "PlacementValidationInProgress" end
		return prior.Status, copy(prior), prior.Reason
	end

	-- Reserve the request identity before calling injected geometry policy, which
	-- may yield. Concurrent duplicates see this same in-flight request.
	local requestRecord = {
		BuildableId = buildableId, Fingerprint = requestFingerprint,
		Status = "Pending", State = "Validating", RequestId = requestId,
		OwnerUserId = player.UserId, CreatedAt = self._clock(),
	}
	self._requests[requestKey] = requestRecord
	local placementStatus, validated, reason = self:CanPlace(player, buildableId, placementRequest)
	if placementStatus ~= "Allowed" then
		requestRecord.Status = "Rejected"
		requestRecord.State = "Rejected"
		requestRecord.Reason = reason
		return "Rejected", copy(requestRecord), reason
	end
	local reservationId = self._matchId .. ":p:" .. tostring(player.UserId) .. ":" .. requestId
	local reservation = {
		ReservationId = reservationId, RequestId = requestId, BuildableId = buildableId,
		OwnerUserId = player.UserId, Placement = validated, State = "Reserved",
		CreatedAt = self._clock(), Revision = 1,
	}
	self._reservations[reservationId] = reservation
	requestRecord.Status = "Succeeded"
	requestRecord.State = "Reserved"
	requestRecord.ReservationId = reservationId
	requestRecord.Reason = nil
	self.StructureChanged:Fire("PlacementReserved", copy(reservation))
	return "Succeeded", copy(reservation), nil
end

function ShelterService:CommitPlacement(player: any, reservationId: string)
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= self._players then
		return "Rejected", nil, "InvalidPlayer"
	end
	local reservation = self._reservations[reservationId]
	if reservation == nil then return "Rejected", nil, "ReservationNotFound" end
	if reservation.OwnerUserId ~= player.UserId then return "Rejected", nil, "ReservationOwnerMismatch" end
	if reservation.State == "Committed" then
		local structure = self._structures[reservation.StructureId]
		return "AlreadyApplied", if structure then self:_snapshot(structure) else nil, nil
	end
	if reservation.State == "Committing" or reservation.State == "CompensationRequired" then
		return "Pending", copy(reservation), reservation.Reason or "PlacementOutcomeUncertain"
	end
	if reservation.State == "Rejected" then return "Rejected", copy(reservation), reservation.Reason end
	if reservation.State ~= "Reserved" and reservation.State ~= "PendingReconciliation" then
		return "Conflict", nil, "ReservationNotActive"
	end
	reservation.State = "Committing"
	self:_updatePlacementRecord(reservation, "Pending", "PlacementCommitInProgress")
	local definition = self._definitions[reservation.BuildableId]
	if self._crafting == nil then
		reservation.State = "Reserved"
		self:_updatePlacementRecord(reservation, "Unavailable", "CraftingServiceUnavailable")
		return "Unavailable", copy(reservation), "CraftingServiceUnavailable"
	end
	local tokenItemId = definition.BuildableTokenItemId
	if typeof(tokenItemId) ~= "string" then
		reservation.State = "Rejected"
		self:_updatePlacementRecord(reservation, "Rejected", "BuildableTokenNotConfigured")
		return "Rejected", copy(reservation), "BuildableTokenNotConfigured"
	end
	local recipeSnapshot, recipeReason = self._crafting:GetRecipeSnapshot(definition.RequiredRecipeId)
	if recipeSnapshot == nil then
		reservation.State = "Reserved"
		self:_updatePlacementRecord(reservation, "Unavailable", recipeReason)
		return "Unavailable", copy(reservation), recipeReason
	end
	if #recipeSnapshot.Outputs ~= 1 or recipeSnapshot.Outputs[1].ItemId ~= tokenItemId
		or recipeSnapshot.Outputs[1].Quantity ~= 1 then
		reservation.State = "Rejected"
		self:_updatePlacementRecord(reservation, "Rejected", "BuildableRecipeMustGrantOneToken")
		return "Rejected", copy(reservation), "BuildableRecipeMustGrantOneToken"
	end
	local craftRequestId = "place:" .. reservation.RequestId
	local beginStatus, craftPreview, beginReason = self._crafting:BeginCraft(
		player, definition.RequiredRecipeId, reservation.Placement.StationContext, craftRequestId
	)
	if beginStatus ~= "Succeeded" and beginStatus ~= "AlreadyApplied" then
		reservation.State = if beginStatus == "Unavailable" then "Reserved" else "Rejected"
		self:_updatePlacementRecord(reservation, beginStatus, beginReason)
		return beginStatus, copy(reservation), beginReason
	end
	local craftStatus, craftRecord, craftReason = self._crafting:CommitCraft(player, craftRequestId)
	if craftStatus ~= "Succeeded" and craftStatus ~= "AlreadyApplied" then
		reservation.State = if craftStatus == "Pending" or craftStatus == "Unavailable" then "PendingReconciliation"
			elseif craftStatus == "Conflict" then "Reserved" else "Rejected"
		self:_updatePlacementRecord(reservation, craftStatus, craftReason)
		return craftStatus, copy(reservation), craftReason
	end
	-- The craft recipe must output exactly one server-defined buildable token.
	-- Shelter consumes that token before spawning; it never edits inventory internals.
	local snapshot, snapshotReason = self._inventory:GetInventorySnapshot(player)
	if snapshot == nil then
		reservation.State = "PendingReconciliation"
		self:_updatePlacementRecord(reservation, "Unavailable", snapshotReason)
		return "Unavailable", copy(reservation), snapshotReason
	end
	local operationId = self._matchId .. ":st:" .. tostring(player.UserId) .. ":" .. reservation.RequestId
	local consumeStatus, newSnapshot, consumeResult = self._inventory:ApplyInventoryTransaction(
		player, operationId, snapshot.Revision,
		{ { ItemId = tokenItemId, Quantity = 1 } }, {},
		"ShelterService", { StructureRequestId = reservation.RequestId, CraftOperationId = craftRecord.OperationId }
	)
	if consumeStatus == "Conflict" then
		local refreshed = self._inventory:GetInventorySnapshot(player)
		if refreshed ~= nil then
			consumeStatus, newSnapshot, consumeResult = self._inventory:ApplyInventoryTransaction(
				player, operationId, refreshed.Revision,
				{ { ItemId = tokenItemId, Quantity = 1 } }, {},
				"ShelterService", { StructureRequestId = reservation.RequestId, CraftOperationId = craftRecord.OperationId }
			)
		end
	end
	if consumeStatus ~= "Succeeded" and consumeStatus ~= "AlreadyApplied" then
		reservation.State = if consumeStatus == "Pending" or consumeStatus == "Unavailable" then "PendingReconciliation" else "CompensationRequired"
		local publicStatus = if consumeStatus == "Rejected" then "Pending" else consumeStatus
		self:_updatePlacementRecord(reservation, publicStatus, consumeResult)
		return publicStatus, copy(reservation), consumeResult
	end
	if self._spawnStructure == nil then
		reservation.State = "CompensationRequired"
		return "Pending", copy(reservation), "StructureSpawnerUnavailable"
	end
	local structureId = self._matchId .. ":s:" .. tostring(player.UserId) .. ":" .. reservation.RequestId
	local ok, instanceOrReason = pcall(self._spawnStructure, definition, reservation.Placement, structureId, self._context)
	if not ok or typeof(instanceOrReason) ~= "Instance" or not instanceOrReason:IsDescendantOf(self._context.Model) then
		reservation.State = "CompensationRequired"
		reservation.ConsumedOperationId = operationId
		self:_updatePlacementRecord(reservation, "Pending", "StructureSpawnOutcomeUncertain")
		return "Pending", copy(reservation), "StructureSpawnOutcomeUncertain"
	end
	local structure = {
		StructureId = structureId, BuildableId = reservation.BuildableId,
		DefinitionVersion = definition.DefinitionVersion or "1",
		OwnerUserId = player.UserId, RegionId = reservation.Placement.RegionId,
		Transform = reservation.Placement.Transform, Health = definition.MaximumHealth,
		MaximumHealth = definition.MaximumHealth, State = "Active", Revision = 1,
		CreatedAt = self._clock(), Instance = instanceOrReason,
	}
	self._structures[structureId] = structure
	reservation.State = "Committed"
	reservation.StructureId = structureId
	local requestKey = tostring(player.UserId) .. "|" .. reservation.RequestId
	local requestRecord = self._requests[requestKey]
	if requestRecord ~= nil then
		requestRecord.Status = "Succeeded"
		requestRecord.State = "Committed"
		requestRecord.StructureId = structureId
		requestRecord.Reason = nil
		reservation.Reason = nil
	end
	self.StructureChanged:Fire("PlacementCommitted", self:_snapshot(structure))
	return "Succeeded", self:_snapshot(structure), nil
end

function ShelterService:CancelPlacement(player: any, reservationId: string, reason: string)
	if typeof(player) ~= "Instance" or not player:IsA("Player") then return false, "InvalidPlayer" end
	local reservation = self._reservations[reservationId]
	if reservation == nil then return true, nil end
	if reservation.OwnerUserId ~= player.UserId then return "Rejected", nil, "ReservationOwnerMismatch" end
	if reservation.State ~= "Reserved" then return "Conflict", copy(reservation), "ReservationNotCancellable" end
	reservation.State = "Cancelled"
	reservation.Reason = reason
	reservation.Revision += 1
	self:_updatePlacementRecord(reservation, "Succeeded", nil)
	return "Succeeded", copy(reservation), nil
end

function ShelterService:GetPlacementStatus(matchId: string, userId: number, requestId: string)
	if matchId ~= self._matchId then return "Rejected", nil, "MatchIdMismatch" end
	local record = self._requests[tostring(userId) .. "|" .. requestId]
	if record == nil then return "Rejected", nil, "OperationNotFound" end
	return record.Status, copy(record), record.Reason
end

function ShelterService:ApplyStructureDamage(structureId: string, effectId: string, amount: number, damageType: string, sourceService: string)
	if not self._initialized or self._destroyed then return "Unavailable", nil, "ServiceUnavailable" end
	if typeof(effectId) ~= "string" or #effectId == 0 or #effectId > 128
		or typeof(damageType) ~= "string" or not finite(amount) or amount <= 0 then
		return "Rejected", nil, "InvalidDamage"
	end
	local structure = self._structures[structureId]
	if structure == nil then return "Rejected", nil, "StructureNotFound" end
	if structure.State == "Destroyed" then return "Rejected", self:_snapshot(structure), "StructureAlreadyDestroyed" end
	local allowedSources = self._context.RegisteredDamageSources
	if typeof(sourceService) ~= "string" or typeof(allowedSources) ~= "table" or allowedSources[sourceService] ~= true then
		return "Rejected", self:_snapshot(structure), "DamageSourceNotAuthorized"
	end
	local effectKey = structureId .. "|" .. effectId
	local effectFingerprint = tostring(amount) .. "|" .. tostring(damageType) .. "|" .. sourceService
	local previousEffect = self._effects[effectKey]
	if previousEffect ~= nil then
		if previousEffect.Fingerprint ~= effectFingerprint then return "Conflict", self:_snapshot(structure), "EffectIdPayloadMismatch" end
		return "AlreadyApplied", self:_snapshot(structure), nil
	end
	structure.Health = math.max(0, structure.Health - amount)
	self._effects[effectKey] = { Fingerprint = effectFingerprint }
	structure.Revision += 1
	if structure.Health <= 0 then structure.State = "Destroyed"
	elseif structure.Health < structure.MaximumHealth then structure.State = "Damaged" end
	self.StructureChanged:Fire("StructureDamaged", self:_snapshot(structure), effectId, damageType)
	return "Succeeded", self:_snapshot(structure), nil
end

function ShelterService:ApplyDamage(structureId: string, effectId: string, amount: number, damageType: string, sourceService: string)
	return self:ApplyStructureDamage(structureId, effectId, amount, damageType, sourceService)
end

function ShelterService:RepairStructure(player: any, structureId: string, requestId: string)
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= self._players then
		return "Rejected", nil, "InvalidPlayer"
	end
	if typeof(requestId) ~= "string" or #requestId == 0 or #requestId > 40 then
		return "Rejected", nil, "InvalidRequestId"
	end
	local repairKey = tostring(player.UserId) .. "|" .. requestId
	local priorRepair = self._repairs[repairKey]
	if priorRepair ~= nil then
		if priorRepair.StructureId ~= structureId then return "Conflict", nil, "RepairRequestPayloadMismatch" end
		if priorRepair.State == "Committing" then
			return "Pending", self._structures[structureId] and self:_snapshot(self._structures[structureId]) or nil, "RepairCommitInProgress"
		end
		if priorRepair.State == "Completed" then
			local completedStructure = self._structures[priorRepair.StructureId]
			return "AlreadyApplied", if completedStructure then self:_snapshot(completedStructure) else nil, nil
		end
		if priorRepair.Status == "Pending" and priorRepair.CraftCommitted == true and priorRepair.ConsumeOperationId ~= nil then
			priorRepair.State = "Committing"
			local status = self._inventory:GetTransactionStatus(player, priorRepair.ConsumeOperationId)
			if status == "Succeeded" or status == "AlreadyApplied" then
				local priorStructure = self._structures[priorRepair.StructureId]
				if priorStructure ~= nil then
					priorStructure.Health = math.min(priorStructure.MaximumHealth, priorStructure.Health + priorRepair.RepairAmount)
					priorStructure.State = if priorStructure.Health >= priorStructure.MaximumHealth then "Active" else "Damaged"
					priorStructure.Revision += 1
					priorRepair.Status = "Succeeded"
					priorRepair.State = "Completed"
					self.StructureChanged:Fire("StructureRepaired", self:_snapshot(priorStructure), priorRepair.ConsumeOperationId)
					return "AlreadyApplied", self:_snapshot(priorStructure), nil
				end
			end
			priorRepair.State = "PendingReconciliation"
		end
		local priorStructure = self._structures[priorRepair.StructureId or structureId]
		return priorRepair.Status, if priorStructure then self:_snapshot(priorStructure) else nil, priorRepair.Reason
	end
	local structure = self._structures[structureId]
	if structure == nil then return "Rejected", nil, "StructureNotFound" end
	if structure.State == "Destroyed" or structure.Health >= structure.MaximumHealth then
		return "Rejected", self:_snapshot(structure), "StructureNotRepairable"
	end
	local definition = self._definitions[structure.BuildableId]
	if self._crafting == nil or typeof(definition.RepairRecipeId) ~= "string"
		or typeof(definition.RepairTokenItemId) ~= "string" then
		return "Unavailable", self:_snapshot(structure), "RepairRecipeUnavailable"
	end
	if not finite(definition.RepairAmount) or definition.RepairAmount <= 0 then
		return "Unavailable", self:_snapshot(structure), "RepairAmountNotConfigured"
	end
	local recipeSnapshot, recipeReason = self._crafting:GetRecipeSnapshot(definition.RepairRecipeId)
	if recipeSnapshot == nil then return "Unavailable", self:_snapshot(structure), recipeReason end
	if #recipeSnapshot.Outputs ~= 1 or recipeSnapshot.Outputs[1].ItemId ~= definition.RepairTokenItemId
		or recipeSnapshot.Outputs[1].Quantity ~= 1 then
		return "Rejected", self:_snapshot(structure), "RepairRecipeMustGrantOneToken"
	end
	local craftRequestId = "repair:" .. requestId
	local consumeId = self._matchId .. ":h:" .. tostring(player.UserId) .. ":" .. requestId
	local repairRecord = {
		Status = "Pending", State = "Committing", StructureId = structureId,
		RepairAmount = definition.RepairAmount, CraftRequestId = craftRequestId,
		ConsumeOperationId = consumeId, CraftCommitted = false,
	}
	self._repairs[repairKey] = repairRecord
	local beginStatus, craftPreview, beginReason = self._crafting:BeginCraft(player, definition.RepairRecipeId, nil, craftRequestId)
	if beginStatus ~= "Succeeded" and beginStatus ~= "AlreadyApplied" then
		repairRecord.Status = beginStatus
		repairRecord.State = if beginStatus == "Unavailable" or beginStatus == "Pending" then "PendingReconciliation" else "Rejected"
		repairRecord.Reason = beginReason
		return beginStatus, self:_snapshot(structure), beginReason
	end
	local status, record, reason = self._crafting:CommitCraft(player, craftRequestId)
	if status ~= "Succeeded" and status ~= "AlreadyApplied" then
		repairRecord.Status = status
		repairRecord.State = if status == "Unavailable" or status == "Pending" then "PendingReconciliation" else "Rejected"
		repairRecord.Reason = reason
		return status, self:_snapshot(structure), reason
	end
	repairRecord.CraftCommitted = true
	local inventorySnapshot, inventoryReason = self._inventory:GetInventorySnapshot(player)
	if inventorySnapshot == nil then
		repairRecord.Status = "Pending"
		repairRecord.State = "PendingReconciliation"
		repairRecord.Reason = inventoryReason
		return "Pending", self:_snapshot(structure), inventoryReason
	end
	local consumeStatus, consumeSnapshot, consumeResult = self._inventory:ApplyInventoryTransaction(
		player, consumeId, inventorySnapshot.Revision,
		{ { ItemId = definition.RepairTokenItemId, Quantity = 1 } }, {},
		"ShelterService", { StructureId = structureId, RepairRequestId = requestId }
	)
	if consumeStatus == "Conflict" then
		local refreshed = self._inventory:GetInventorySnapshot(player)
		if refreshed ~= nil then
			consumeStatus, consumeSnapshot, consumeResult = self._inventory:ApplyInventoryTransaction(
				player, consumeId, refreshed.Revision,
				{ { ItemId = definition.RepairTokenItemId, Quantity = 1 } }, {},
				"ShelterService", { StructureId = structureId, RepairRequestId = requestId }
			)
		end
	end
	if consumeStatus ~= "Succeeded" and consumeStatus ~= "AlreadyApplied" then
		repairRecord.Status = "Pending"
		repairRecord.State = "PendingReconciliation"
		repairRecord.Reason = consumeResult
		return "Pending", self:_snapshot(structure), consumeResult
	end
	structure.Health = math.min(structure.MaximumHealth, structure.Health + definition.RepairAmount)
	structure.State = if structure.Health >= structure.MaximumHealth then "Active" else "Damaged"
	structure.Revision += 1
	self.StructureChanged:Fire("StructureRepaired", self:_snapshot(structure), record.OperationId)
	repairRecord.Status = "Succeeded"
	repairRecord.State = "Completed"
	repairRecord.Reason = nil
	return "Succeeded", self:_snapshot(structure), nil
end

function ShelterService:GetStructureSnapshot(structureId: string)
	local structure = self._structures[structureId]
	if structure == nil then return nil, "StructureNotFound" end
	return self:_snapshot(structure), nil
end

function ShelterService:GetStructuresInRegion(regionId: string)
	local result = {}
	for _, structure in pairs(self._structures) do
		if structure.RegionId == regionId then table.insert(result, self:_snapshot(structure)) end
	end
	return result, nil
end

function ShelterService:GetProtectionSnapshot(context: any)
	local structures = {}
	for _, structure in pairs(self._structures) do
		if structure.State == "Active" or structure.State == "Damaged" then
			table.insert(structures, self:_snapshot(structure))
		end
	end
	return { MatchId = self._matchId, Context = copy(context), Structures = structures,
		ProtectionEvaluated = false, Reason = "ProtectionEvaluatorUnavailable" }, nil
end

function ShelterService:GetReadiness(matchId: string)
	if not self._initialized or self._destroyed or matchId ~= self._matchId then
		return { Ready = false, Reason = "NotInitialized" }
	end
	local count = 0
	for _ in pairs(self._definitions) do count += 1 end
	return { Ready = count > 0, MatchId = self._matchId, BuildableCount = count,
		Reason = if count > 0 then nil else "BuildableCatalogEmpty" }
end

function ShelterService:DestroyMatch(matchId: string, reason: string)
	if matchId ~= self._matchId then return false, "MatchIdMismatch" end
	for _, structure in pairs(self._structures) do
		if structure.Instance ~= nil and structure.Instance.Parent ~= nil then structure.Instance:Destroy() end
		structure.State = "Removing"
	end
	table.clear(self._structures)
	table.clear(self._reservations)
	table.clear(self._effects)
	table.clear(self._repairs)
	self._initialized = false
	return true, nil
end

function ShelterService:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	for _, structure in pairs(self._structures) do
		if structure.Instance ~= nil and structure.Instance.Parent ~= nil then structure.Instance:Destroy() end
	end
	table.clear(self._structures)
	table.clear(self._reservations)
	table.clear(self._effects)
	table.clear(self._repairs)
	table.clear(self._definitions)
	table.clear(self._requests)
	self.StructureChanged:Destroy()
	return true
end

return ShelterService
