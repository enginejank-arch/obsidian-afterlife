--!strict
-- RUINED_SEASON | TrustedInteractionAdapter
-- Client sends intent identifiers only. World identity and all outcomes are server-derived.

local TrustedInteractionAdapter = {}
TrustedInteractionAdapter.__index = TrustedInteractionAdapter

local MAX_REQUEST_ID = 40
local MAX_TARGET_ID = 128
local MAX_ENTITY_ID = 128
local MAX_OPERATIONS = 512

local function copy(value: any): any
	if typeof(value) ~= "table" then return value end
	local result = {}
	for key, child in pairs(value) do result[key] = copy(child) end
	return result
end

local function canonical(value: any): string?
	if value == nil then return "nil" end
	if typeof(value) == "Vector3" or typeof(value) == "CFrame" then return typeof(value) .. ":" .. tostring(value) end
	if typeof(value) ~= "table" then
		if typeof(value) == "string" then return "s" .. #value .. ":" .. value end
		if typeof(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge then
			return "n" .. string.format("%.17g", value)
		end
		if typeof(value) == "boolean" then return if value then "b1" else "b0" end
		return nil
	end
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

local function validToken(value: any, maxLength: number): boolean
	return typeof(value) == "string" and #value > 0 and #value <= maxLength
		and string.match(value, "^[%w_%-:%.]+$") ~= nil
end

function TrustedInteractionAdapter.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.Players ~= nil, "PlayersRequired")
	assert(typeof(dependencies.Clock or os.clock) == "function", "InvalidClock")
	local self = setmetatable({}, TrustedInteractionAdapter)
	self._players = dependencies.Players
	self._workspace = dependencies.Workspace or workspace
	self._allowRequest = dependencies.AllowRequest
	self._clock = dependencies.Clock or os.clock
	self._getContext = dependencies.GetMatchContext
	self._registry = {}
	self._services = {}
	self._operations = {}
	self._lastAction = {}
	self._rateConfig = dependencies.RateConfig or {}
	self._initialized = false
	self._destroyed = false
	self.ActionChanged = Instance.new("BindableEvent")
	return self
end

function TrustedInteractionAdapter:Initialize(matchContext: any, mapContext: any, manifest: any,
	objectiveService: any, resourceService: any, craftingService: any, shelterService: any)
	if self._destroyed then return false, nil, "ServiceUnavailable" end
	if self._initialized then return false, nil, "AlreadyInitialized" end
	if typeof(self._getContext) ~= "function" or typeof(self._allowRequest) ~= "function" then return false, nil, "InteractionPolicyDependenciesRequired" end
	if typeof(matchContext) ~= "table" or typeof(matchContext.MatchId) ~= "string"
		or typeof(matchContext.MapId) ~= "string" or typeof(matchContext.MapVersion) ~= "string"
		or typeof(mapContext) ~= "table" or typeof(mapContext.Model) ~= "Instance"
		or typeof(manifest) ~= "table" or typeof(manifest.Interactions) ~= "table" then
		return false, nil, "InvalidInteractionContext"
	end
	local registry = {}
	for interactionId, definition in pairs(manifest.Interactions) do
		if not validToken(interactionId, MAX_TARGET_ID) or typeof(definition) ~= "table"
			or not validToken(definition.TargetStableId, MAX_TARGET_ID)
			or typeof(definition.IntentType) ~= "string" then
			return false, nil, "InvalidInteractionDefinition"
		end
		local interactionInstance = definition.Instance
		if definition.IntentType == "Resource" then
			if resourceService == nil or typeof(definition.ResourceNodeId) ~= "string" then
				return false, nil, "ResourceInteractionDependencyMissing"
			end
			interactionInstance = resourceService:GetNodeInstance(definition.ResourceNodeId)
		end
		if typeof(interactionInstance) ~= "Instance" or not interactionInstance:IsDescendantOf(mapContext.Model) then
			return false, nil, "InvalidInteractionInstance"
		end
		if registry[definition.TargetStableId] ~= nil then return false, nil, "DuplicateTargetStableId" end
		registry[definition.TargetStableId] = {
			InteractionId = interactionId, TargetStableId = definition.TargetStableId,
			Instance = interactionInstance, IntentType = definition.IntentType,
			ObjectiveId = definition.ObjectiveId, ProgressAmount = definition.ProgressAmount,
			ResourceNodeId = definition.ResourceNodeId, RecipeId = definition.RecipeId,
			BuildableId = definition.BuildableId, AllowedPhases = copy(definition.AllowedPhases),
			AllowedRoles = copy(definition.AllowedRoles), MaxDistance = definition.MaxDistance,
			CooldownSeconds = definition.CooldownSeconds, Generation = definition.Generation or 1,
			StationContext = copy(definition.StationContext), Placement = copy(definition.Placement),
		}
	end
	self._context = { MatchId = matchContext.MatchId, MapId = matchContext.MapId, MapVersion = matchContext.MapVersion, Model = mapContext.Model }
	self._registry = registry
	self._services = {
		Objective = objectiveService, Resource = resourceService,
		Crafting = craftingService, Shelter = shelterService,
	}
	self._initialized = true
	return true, self:GetReadiness(matchContext.MatchId), nil
end

function TrustedInteractionAdapter:_validateWorld(player: any, definition: any)
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= self._players then
		return false, "InvalidPlayer"
	end
	if definition.Instance.Parent == nil or not definition.Instance:IsDescendantOf(self._context.Model) then
		return false, "StaleWorldTarget"
	end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if root == nil or not root:IsA("BasePart") or humanoid == nil or humanoid.Health <= 0 then
		return false, "CharacterUnavailable"
	end
	local maxDistance = definition.MaxDistance
	if typeof(maxDistance) ~= "number" or maxDistance <= 0 or maxDistance ~= maxDistance or maxDistance == math.huge then
		return false, "InvalidInteractionRange"
	end
	local targetPart = if definition.Instance:IsA("BasePart") then definition.Instance else definition.Instance:FindFirstChildWhichIsA("BasePart", true)
	if targetPart == nil then return false, "InteractionTargetMissingPart" end
	local delta = targetPart.Position - root.Position
	if delta.Magnitude > maxDistance then return false, "OutOfRange" end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	local hit = self._workspace:Raycast(root.Position, delta, params)
	if hit ~= nil and hit.Instance ~= definition.Instance and not hit.Instance:IsDescendantOf(definition.Instance) then return false, "LineOfSightBlocked" end
	return true, nil
end

function TrustedInteractionAdapter:HandleInteraction(player: any, requestEnvelope: any)
	if not self._initialized or self._destroyed then return "Unavailable", nil, "ServiceUnavailable" end
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= self._players then
		return "Rejected", nil, "InvalidPlayer"
	end
	if typeof(requestEnvelope) ~= "table" or not validToken(requestEnvelope.RequestId, MAX_REQUEST_ID)
		or not validToken(requestEnvelope.TargetStableId, MAX_TARGET_ID)
		or typeof(requestEnvelope.IntentType) ~= "string" then
		return "Rejected", nil, "InvalidInteractionEnvelope"
	end
	local definition = self._registry[requestEnvelope.TargetStableId]
	if definition == nil then return "Rejected", nil, "TargetNotRegistered" end
	if requestEnvelope.IntentType ~= definition.IntentType then return "Rejected", nil, "IntentMismatch" end
	local key = tostring(player.UserId) .. "|" .. requestEnvelope.RequestId
	local fingerprint = canonical({
		TargetStableId = requestEnvelope.TargetStableId,
		IntentType = requestEnvelope.IntentType,
		Placement = requestEnvelope.Placement,
		ReservationId = requestEnvelope.ReservationId,
		CraftRequestId = requestEnvelope.CraftRequestId,
		StructureId = requestEnvelope.StructureId,
		RepairRequestId = requestEnvelope.RepairRequestId,
	})
	if fingerprint == nil then return "Rejected", nil, "InvalidInteractionOptions" end
	local previous = self._operations[key]
	if previous ~= nil then
		if previous.Fingerprint ~= fingerprint then
			return "Conflict", copy(previous), "RequestPayloadMismatch"
		end
		return previous.Status, copy(previous), previous.Reason
	end
	local count = 0
	for _ in pairs(self._operations) do count += 1 end
	if count >= MAX_OPERATIONS then return "Unavailable", nil, "InteractionLedgerFull" end
	local worldOk, worldReason = self:_validateWorld(player, definition)
	if not worldOk then return "Rejected", nil, worldReason end
	local policyCallOk, allowed, policyReason = pcall(self._allowRequest, player, definition, requestEnvelope)
	if not policyCallOk then return "Unavailable", nil, "InteractionPolicyUnavailable" end
	if not allowed then return "Rejected", nil, policyReason or "InteractionRateLimited" end
	local contextCallOk, context = pcall(self._getContext, player)
	if not contextCallOk then return "Unavailable", nil, "MatchContextUnavailable" end
	if typeof(context) ~= "table" or context.MatchId ~= self._context.MatchId
		or context.MapVersion ~= self._context.MapVersion or context.InRoster ~= true then
		return "Rejected", nil, "PlayerNotInActiveMatch"
	end
	if typeof(definition.AllowedPhases) == "table" and definition.AllowedPhases[context.Phase] ~= true then
		return "Rejected", nil, "PhaseNotAllowed"
	end
	if typeof(definition.AllowedRoles) == "table" and definition.AllowedRoles[context.Role] ~= true then
		return "Rejected", nil, "RoleNotAllowed"
	end
	local now = self._clock()
	local playerState = self._lastAction[player.UserId] or {}
	local cooldown = definition.CooldownSeconds or 0
	if typeof(cooldown) ~= "number" or cooldown < 0 or cooldown ~= cooldown or cooldown == math.huge then return "Rejected", nil, "InvalidCooldown" end
	local lastAt = playerState[definition.InteractionId] or 0
	if now - lastAt < cooldown then return "Rejected", nil, "InteractionCoolingDown" end

	local operationId = self._context.MatchId .. ":i:" .. tostring(player.UserId) .. ":" .. requestEnvelope.RequestId
	local status, result, reason
	if definition.IntentType == "Objective" then
		local objective = self._services.Objective
		if objective == nil then return "Unavailable", nil, "ObjectiveServiceUnavailable" end
		local ok, snapshot, objectiveReason = objective:UpdateProgress(
			player, definition.ObjectiveId, definition.ProgressAmount, operationId, self._context.MatchId
		)
		status, result, reason = if ok then "Succeeded" else "Rejected", snapshot, objectiveReason
	elseif definition.IntentType == "Resource" then
		local resource = self._services.Resource
		if resource == nil then return "Unavailable", nil, "ResourceServiceUnavailable" end
		status, result, reason = resource:CollectResource(player, definition.ResourceNodeId, requestEnvelope.RequestId)
	elseif definition.IntentType == "Craft" or definition.IntentType == "CraftBegin" then
		local crafting = self._services.Crafting
		if crafting == nil then return "Unavailable", nil, "CraftingServiceUnavailable" end
		status, result, reason = crafting:BeginCraft(player, definition.RecipeId, definition.StationContext, requestEnvelope.RequestId)
	elseif definition.IntentType == "CraftCommit" then
		local crafting = self._services.Crafting
		if crafting == nil then return "Unavailable", nil, "CraftingServiceUnavailable" end
		if not validToken(requestEnvelope.CraftRequestId, MAX_REQUEST_ID) then return "Rejected", nil, "InvalidCraftRequestId" end
		status, result, reason = crafting:CommitCraft(player, requestEnvelope.CraftRequestId)
	elseif definition.IntentType == "ShelterCommit" then
		local shelter = self._services.Shelter
		if shelter == nil then return "Unavailable", nil, "ShelterServiceUnavailable" end
		if not validToken(requestEnvelope.ReservationId, MAX_ENTITY_ID) then return "Rejected", nil, "InvalidReservationId" end
		status, result, reason = shelter:CommitPlacement(player, requestEnvelope.ReservationId)
	elseif definition.IntentType == "ShelterRepair" then
		local shelter = self._services.Shelter
		if shelter == nil then return "Unavailable", nil, "ShelterServiceUnavailable" end
		if not validToken(requestEnvelope.StructureId, MAX_TARGET_ID) or not validToken(requestEnvelope.RepairRequestId, MAX_REQUEST_ID) then
			return "Rejected", nil, "InvalidRepairRequest"
		end
		status, result, reason = shelter:RepairStructure(player, requestEnvelope.StructureId, requestEnvelope.RepairRequestId)
	elseif definition.IntentType == "ShelterPlace" then
		local shelter = self._services.Shelter
		if shelter == nil then return "Unavailable", nil, "ShelterServiceUnavailable" end
		status, result, reason = shelter:ReservePlacement(player, definition.BuildableId, requestEnvelope.Placement or definition.Placement, requestEnvelope.RequestId)
	else
		return "Rejected", nil, "UnsupportedIntentType"
	end
	local record = {
		MatchId = self._context.MatchId, UserId = player.UserId,
		RequestId = requestEnvelope.RequestId, OperationId = operationId,
		TargetStableId = definition.TargetStableId, IntentType = definition.IntentType,
		Fingerprint = fingerprint, Status = status, Result = copy(result), Reason = reason, CreatedAt = now,
	}
	self._operations[key] = record
	if status == "Succeeded" or status == "AlreadyApplied" then
		playerState[definition.InteractionId] = now
		self._lastAction[player.UserId] = playerState
	end
	self.ActionChanged:Fire(copy(record))
	return status, copy(record), reason
end

function TrustedInteractionAdapter:GetInteractionStatus(matchId: string, userId: number, operationId: string)
	if self._context == nil or matchId ~= self._context.MatchId then return "Rejected", nil, "MatchIdMismatch" end
	for _, record in pairs(self._operations) do
		if record.UserId == userId and record.OperationId == operationId then
			return record.Status, copy(record), record.Reason
		end
	end
	return "Rejected", nil, "OperationNotFound"
end

function TrustedInteractionAdapter:GetReadiness(matchId: string)
	if not self._initialized or self._destroyed or matchId ~= self._context.MatchId then
		return { Ready = false, Reason = "NotInitialized" }
	end
	local count = 0
	for _ in pairs(self._registry) do count += 1 end
	return { Ready = count > 0, MatchId = matchId, InteractionCount = count }
end

function TrustedInteractionAdapter:DestroyMatch(matchId: string, reason: string)
	if self._context == nil or matchId ~= self._context.MatchId then return false, "MatchIdMismatch" end
	self._initialized = false
	table.clear(self._registry)
	return true, nil
end

function TrustedInteractionAdapter:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	table.clear(self._registry)
	table.clear(self._operations)
	table.clear(self._lastAction)
	self.ActionChanged:Destroy()
	return true
end

return TrustedInteractionAdapter
