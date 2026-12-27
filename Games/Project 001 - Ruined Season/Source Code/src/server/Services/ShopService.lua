--!strict
-- Ruined Season | Server-authoritative shop snapshot and cosmetic equip boundary.

local ShopService = {}
ShopService.__index = ShopService

local MAX_REQUEST_TOKENS = 10
local REFILL_PER_SECOND = 2

local function isBoundedString(value: any, maximum: number): boolean
	return typeof(value) == "string" and value ~= "" and #value <= maximum
end

local function isInteger(value: any): boolean
	return typeof(value) == "number"
		and value == value
		and value > 0
		and value < math.huge
		and value % 1 == 0
end

local PURCHASE_PROMPT_COOLDOWN = 5

local function response(success: boolean, snapshot: any?, reason: string?)
	return {
		Success = success,
		Snapshot = snapshot,
		Reason = reason,
	}
end

local function isPublicItemStatus(status: any, owned: boolean): boolean
	return status == "Active" or (status == "Retired" and owned)
end

local THREAT_IDS = table.freeze({
	Warden = true,
	Bellman = true,
	Breaker = true,
	Tempest = true,
	Wildfire = true,
})

local function isCompatible(definition: any, slot: string): boolean
	local compatibility = definition.Compatibility
	if typeof(compatibility) ~= "table" then return false end
	if slot == "SurvivorOutfit" then
		return compatibility.Survivor == true
	elseif slot == "ThreatAppearance" then
		return compatibility.Threat == true and THREAT_IDS[definition.ThreatId] == true
	elseif slot == "LobbyEmote" then
		return compatibility.Lobby == true
	elseif slot == "ProfileBanner" then
		return compatibility.Profile == true
	end
	return false
end

function ShopService.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.Players ~= nil, "PlayersRequired")
	assert(dependencies.ReplicatedStorage ~= nil, "ReplicatedStorageRequired")
	assert(dependencies.CollectionService ~= nil, "CollectionServiceRequired")
	assert(dependencies.PlayerDataService ~= nil, "PlayerDataServiceRequired")
	assert(dependencies.ProfileSessionService ~= nil, "ProfileSessionServiceRequired")
	assert(dependencies.MonetizationService ~= nil, "MonetizationServiceRequired")
	assert(dependencies.MarketplaceService ~= nil, "MarketplaceServiceRequired")
	assert(typeof(dependencies.GamePassCatalog) == "table", "GamePassCatalogRequired")
	assert(typeof(dependencies.CommerceEnabled) == "boolean", "CommerceEnabledRequired")
	assert(typeof(dependencies.CosmeticCatalog) == "table", "CosmeticCatalogRequired")

	local self = setmetatable({}, ShopService)
	self._players = dependencies.Players
	self._replicatedStorage = dependencies.ReplicatedStorage
	self._collectionService = dependencies.CollectionService
	self._playerData = dependencies.PlayerDataService
	self._profileSessions = dependencies.ProfileSessionService
	self._monetization = dependencies.MonetizationService
	self._marketplace = dependencies.MarketplaceService
	self._gamePassCatalog = dependencies.GamePassCatalog
	self._commerceEnabled = dependencies.CommerceEnabled
	self._catalog = dependencies.CosmeticCatalog
	self._clock = dependencies.Clock or os.clock
	self._buckets = {}
	self._purchasePromptAt = {}
	self._connections = {}
	self._counterBindings = {}
	self._createdPrompts = {}
	self._started = false
	self._destroyed = false
	return self
end

function ShopService:_consumeRateLimit(player: any): boolean
	local userId = player.UserId
	local now = self._clock()
	local bucket = self._buckets[userId]
	if bucket == nil then
		bucket = { Tokens = MAX_REQUEST_TOKENS, UpdatedAt = now }
		self._buckets[userId] = bucket
	end
	local elapsed = math.max(0, now - bucket.UpdatedAt)
	bucket.Tokens = math.min(MAX_REQUEST_TOKENS, bucket.Tokens + elapsed * REFILL_PER_SECOND)
	bucket.UpdatedAt = now
	if bucket.Tokens < 1 then return false end
	bucket.Tokens -= 1
	return true
end

function ShopService:_buildSnapshot(player: any)
	if not self._profileSessions:IsLoaded(player) then
		return nil, "ProfileLoading"
	end
	local profile, profileReason = self._playerData:GetProfile(player.UserId)
	if profile == nil then return nil, profileReason or "ProfileUnavailable" end

	local items = {}
	local owned = {}
	local liveProductCount = 0
	for cosmeticId, definition in pairs(self._catalog.Items) do
		if typeof(cosmeticId) == "string" and typeof(definition) == "table" then
			local purchase = definition.Purchase
			local passId = if typeof(purchase) == "table"
				and purchase.Type == "Pass" then purchase.PassId else nil
			local passBenefit = if isInteger(passId)
				then self._gamePassCatalog[passId] else nil
			local mappedPass = typeof(passBenefit) == "table"
				and passBenefit.CosmeticId == cosmeticId
			local isOwned = profile.OwnedCosmetics[cosmeticId] == true

			if not isOwned and mappedPass and isInteger(passId) then
				local ownership = self._monetization:GetGamePassOwnership(player, passId)
				isOwned = ownership ~= nil and ownership.Owned == true
			end

			local isPublishedForSale = self._commerceEnabled == true
				and definition.Status == "Active"
				and mappedPass == true
				and isInteger(passId)
			local isEarnable = definition.Status == "Active"
				and definition.AcquisitionType == "Earned"
			-- Draft/unmapped paid entries must never leak into the public storefront.
			-- Earnable items and previously owned cosmetics remain visible.
			if isOwned or isPublishedForSale or isEarnable then
				local availability = if isOwned then "Owned"
					elseif isPublishedForSale then "ForSale"
					else "Earnable"
				local hasLivePurchase = isPublishedForSale
				if hasLivePurchase then liveProductCount += 1 end
				if isOwned then owned[cosmeticId] = true end
				table.insert(items, {
					CosmeticId = cosmeticId,
					DisplayName = definition.DisplayName or cosmeticId,
					Description = definition.Description or "",
					Category = definition.Category or "Featured",
					EquipSlot = definition.EquipSlot,
					Compatibility = definition.Compatibility,
					Status = definition.Status,
					Availability = availability,
					Owned = isOwned,
					Equipped = isOwned and definition.EquipSlot ~= nil
						and profile.EquippedCosmetics[definition.EquipSlot] == cosmeticId,
					PreviewImageAssetId = if typeof(definition.Preview) == "table"
						and isInteger(definition.Preview.ImageAssetId)
						then definition.Preview.ImageAssetId else nil,
					PreviewAltText = if typeof(definition.Preview) == "table"
						and isBoundedString(definition.Preview.AltText, 160)
						then definition.Preview.AltText else nil,
					GamePassId = if hasLivePurchase then passId else nil,
				})
			end
		end
	end
	table.sort(items, function(a, b)
		return a.DisplayName < b.DisplayName
	end)

	for cosmeticId, isOwned in pairs(profile.OwnedCosmetics) do
		if typeof(cosmeticId) == "string" and isOwned == true then
			owned[cosmeticId] = true
		end
	end
	local equipped = {}
	for slot, cosmeticId in pairs(profile.EquippedCosmetics) do
		if typeof(slot) == "string" and typeof(cosmeticId) == "string" then
			equipped[slot] = cosmeticId
		end
	end

	return {
		CatalogVersion = self._catalog.Version,
		Categories = self._catalog.Categories,
		Items = items,
		OwnedCosmetics = owned,
		EquippedCosmetics = equipped,
		HasLiveProducts = self._commerceEnabled and liveProductCount > 0,
	}, nil
end

function ShopService:_handle(player: any, request: any)
	if self._destroyed or not self._started then return response(false, nil, "ServiceUnavailable") end
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= self._players then
		return response(false, nil, "InvalidPlayer")
	end
	if typeof(request) ~= "table" or typeof(request.Action) ~= "string" then
		return response(false, nil, "InvalidRequest")
	end
	if not self:_consumeRateLimit(player) then return response(false, nil, "RateLimited") end

	local action = request.Action
	local allowedFields = {
		GetSnapshot = { Action = true },
		EquipCosmetic = { Action = true, CosmeticId = true },
		UnequipCosmetic = { Action = true, Slot = true },
		PurchaseCosmetic = { Action = true, CosmeticId = true },
	}
	local schema = allowedFields[action]
	if schema == nil then return response(false, nil, "UnknownAction") end
	for key in pairs(request) do
		if schema[key] ~= true then return response(false, nil, "InvalidRequest") end
	end
	if not self._profileSessions:IsLoaded(player) then return response(false, nil, "ProfileLoading") end

	if action == "GetSnapshot" then
		local snapshot, reason = self:_buildSnapshot(player)
		if snapshot == nil then return response(false, nil, reason) end
		return response(true, snapshot, nil)
	end

	if action == "PurchaseCosmetic" then
		if not self._commerceEnabled or not isBoundedString(request.CosmeticId, 64) then
			return response(false, nil, "CosmeticUnavailable")
		end
		local now = self._clock()
		local lastPromptAt = self._purchasePromptAt[player.UserId]
		if lastPromptAt ~= nil and now - lastPromptAt < PURCHASE_PROMPT_COOLDOWN then
			return response(false, nil, "PurchasePromptCooldown")
		end
		-- Reserve the prompt slot before yielding to MarketplaceService so concurrent
		-- remote invocations cannot open overlapping purchase prompts.
		self._purchasePromptAt[player.UserId] = now
		local definition = self._catalog.Items[request.CosmeticId]
		if typeof(definition) ~= "table" or definition.Status ~= "Active" then
			return response(false, nil, "CosmeticUnavailable")
		end
		local purchase = definition.Purchase
		local passId = if typeof(purchase) == "table" and purchase.Type == "Pass"
			then purchase.PassId else nil
		local benefit = if isInteger(passId) then self._gamePassCatalog[passId] else nil
		if not isInteger(passId) or typeof(benefit) ~= "table"
			or benefit.CosmeticId ~= request.CosmeticId then
			return response(false, nil, "PurchaseMappingUnavailable")
		end
		local profile, profileReason = self._playerData:GetProfile(player.UserId)
		if profile == nil then return response(false, nil, profileReason or "ProfileUnavailable") end
		if profile.OwnedCosmetics[request.CosmeticId] == true then
			if self._refreshRemote ~= nil then self._refreshRemote:FireClient(player) end
			return response(true, nil, "AlreadyOwned")
		end
		local ownership, ownershipReason = self._monetization:GetGamePassOwnership(player, passId)
		if ownership == nil then return response(false, nil, ownershipReason or "OwnershipUnavailable") end
		if ownership.Owned == true then
			if self._refreshRemote ~= nil then self._refreshRemote:FireClient(player) end
			return response(true, nil, "AlreadyOwned")
		end
		if ownership.Active == true then
			return response(false, nil, "PassTrialActive")
		end
		local infoOk, productInfo = pcall(function()
			return self._marketplace:GetProductInfoAsync(passId, Enum.InfoType.GamePass)
		end)
		if not infoOk or typeof(productInfo) ~= "table"
			or productInfo.TargetId ~= passId or productInfo.IsForSale ~= true then
			return response(false, nil, "ProductUnavailable")
		end
		local promptOk = pcall(function()
			self._marketplace:PromptGamePassPurchase(player, passId)
		end)
		if not promptOk then return response(false, nil, "PurchasePromptUnavailable") end
		return response(true, nil, "PurchasePromptOpened")
	end

	if action == "EquipCosmetic" then
		if not isBoundedString(request.CosmeticId, 64) then
			return response(false, nil, "InvalidCosmetic")
		end
		local definition = self._catalog.Items[request.CosmeticId]
		if typeof(definition) ~= "table"
			or not isPublicItemStatus(definition.Status, true)
			or not isBoundedString(definition.EquipSlot, 32)
			or self._catalog.EquipSlots[definition.EquipSlot] ~= true
			or not isCompatible(definition, definition.EquipSlot) then
			return response(false, nil, "CosmeticUnavailable")
		end
		local profile, profileReason = self._playerData:GetProfile(player.UserId)
		if profile == nil then return response(false, nil, profileReason or "ProfileUnavailable") end
		local verifiedPassEntitlement = false
		if profile.OwnedCosmetics[request.CosmeticId] ~= true then
			local purchase = definition.Purchase
			local passId = if typeof(purchase) == "table"
				and purchase.Type == "Pass" then purchase.PassId else nil
			local passBenefit = if isInteger(passId)
				then self._gamePassCatalog[passId] else nil
			if not isInteger(passId)
				or typeof(passBenefit) ~= "table"
				or passBenefit.CosmeticId ~= request.CosmeticId then
				return response(false, nil, "CosmeticNotOwned")
			end
			local ownership, ownershipReason = self._monetization:GetGamePassOwnership(player, passId)
			if ownership == nil then
				return response(false, nil, ownershipReason or "OwnershipUnavailable")
			end
			if ownership.Owned ~= true then
				return response(false, nil, "CosmeticNotOwned")
			end
			verifiedPassEntitlement = true
		end
		local equipped, equipReason = self._playerData:EquipCosmetic(
			player.UserId,
			definition.EquipSlot,
			request.CosmeticId,
			verifiedPassEntitlement
		)
		if not equipped then return response(false, nil, equipReason or "EquipFailed") end
	elseif action == "UnequipCosmetic" then
		if not isBoundedString(request.Slot, 32) or self._catalog.EquipSlots[request.Slot] ~= true then
			return response(false, nil, "InvalidEquipSlot")
		end
		local unequipped, unequipReason = self._playerData:EquipCosmetic(player.UserId, request.Slot, nil)
		if not unequipped then return response(false, nil, unequipReason or "UnequipFailed") end
	end

	local snapshot, reason = self:_buildSnapshot(player)
	if snapshot == nil then return response(false, nil, reason) end
	return response(true, snapshot, nil)
end

function ShopService:_attachCounter(instance: Instance)
	local host: BasePart? = nil
	if instance:IsA("BasePart") then
		host = instance
	elseif instance:IsA("Model") then
		host = instance.PrimaryPart or (instance:FindFirstChildWhichIsA("BasePart", true) :: BasePart?)
	end
	if host == nil or self._counterBindings[instance] ~= nil then return end

	local existing = host:FindFirstChild("JunctionShopPrompt")
	local prompt: ProximityPrompt
	if existing ~= nil then
		if not existing:IsA("ProximityPrompt") then
			warn("JunctionShopCounter has a conflicting JunctionShopPrompt child")
			return
		end
		prompt = existing
	else
		local created = Instance.new("ProximityPrompt")
		created.Name = "JunctionShopPrompt"
		created.ActionText = "Browse"
		created.ObjectText = "Outfitter & Exchange"
		created.HoldDuration = 0
		created.MaxActivationDistance = 10
		created.RequiresLineOfSight = true
		created.Parent = host
		prompt = created
		self._createdPrompts[prompt] = true
	end

	prompt.ActionText = "Browse"
	prompt.ObjectText = "Outfitter & Exchange"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = true

	local connection = prompt.Triggered:Connect(function(player)
		if self._destroyed or not self._started
			or typeof(player) ~= "Instance" or not player:IsA("Player")
			or player.Parent ~= self._players
			or not self._profileSessions:IsLoaded(player) then
			return
		end
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if root == nil or not root:IsA("BasePart") then return end
		local direction = host.Position - root.Position
		if direction.Magnitude > prompt.MaxActivationDistance then return end
		if prompt.RequiresLineOfSight then
			local raycastParams = RaycastParams.new()
			raycastParams.FilterType = Enum.RaycastFilterType.Exclude
			raycastParams.FilterDescendantsInstances = { character }
			raycastParams.IgnoreWater = true
			local hit = workspace:Raycast(root.Position, direction, raycastParams)
			if hit ~= nil and hit.Instance ~= host and not hit.Instance:IsDescendantOf(instance) then
				return
			end
		end
		if self._openRemote ~= nil then
			self._openRemote:FireClient(player)
		end
	end)
	self._counterBindings[instance] = {
		Prompt = prompt,
		Connection = connection,
	}
end

function ShopService:_detachCounter(instance: Instance)
	local binding = self._counterBindings[instance]
	if binding == nil then return end
	binding.Connection:Disconnect()
	if self._createdPrompts[binding.Prompt] == true then
		binding.Prompt:Destroy()
		self._createdPrompts[binding.Prompt] = nil
	end
	self._counterBindings[instance] = nil
end

function ShopService:Start()
	if self._destroyed then return false, "ServiceUnavailable" end
	if self._started then return false, "AlreadyStarted" end

	local folder = self._replicatedStorage:FindFirstChild("AfterlifeRemotes")
	if folder == nil then
		folder = Instance.new("Folder")
		folder.Name = "AfterlifeRemotes"
		folder.Parent = self._replicatedStorage
	elseif not folder:IsA("Folder") then
		return false, "RemoteFolderConflict"
	end
	local remote = folder:FindFirstChild("ShopRequest")
	if remote == nil then
		remote = Instance.new("RemoteFunction")
		remote.Name = "ShopRequest"
		remote.Parent = folder
	elseif not remote:IsA("RemoteFunction") then
		return false, "ShopRemoteConflict"
	end
	local openRemote = folder:FindFirstChild("ShopOpen")
	if openRemote == nil then
		openRemote = Instance.new("RemoteEvent")
		openRemote.Name = "ShopOpen"
		openRemote.Parent = folder
	elseif not openRemote:IsA("RemoteEvent") then
		return false, "ShopOpenRemoteConflict"
	end
	local refreshRemote = folder:FindFirstChild("ShopRefresh")
	if refreshRemote == nil then
		refreshRemote = Instance.new("RemoteEvent")
		refreshRemote.Name = "ShopRefresh"
		refreshRemote.Parent = folder
	elseif not refreshRemote:IsA("RemoteEvent") then
		return false, "ShopRefreshRemoteConflict"
	end

	self._folder = folder
	self._remote = remote
	self._openRemote = openRemote
	self._refreshRemote = refreshRemote
	remote.OnServerInvoke = function(player, request)
		return self:_handle(player, request)
	end
	self._started = true
	for _, counter in ipairs(self._collectionService:GetTagged("JunctionShopCounter")) do
		self:_attachCounter(counter)
	end
	table.insert(self._connections, self._collectionService:GetInstanceAddedSignal("JunctionShopCounter"):Connect(function(counter)
		self:_attachCounter(counter)
	end))
	table.insert(self._connections, self._collectionService:GetInstanceRemovedSignal("JunctionShopCounter"):Connect(function(counter)
		self:_detachCounter(counter)
	end))
	table.insert(self._connections, self._players.PlayerRemoving:Connect(function(player)
		self._buckets[player.UserId] = nil
		self._purchasePromptAt[player.UserId] = nil
	end))
	-- This server-side event is authoritative. A free-trial start also fires
	-- PromptGamePassPurchaseFinished, so refresh only after Owned == true.
	table.insert(self._connections, self._marketplace.PromptGamePassPurchaseFinished:Connect(function(player, passId, wasPurchased)
		if not wasPurchased or player.Parent ~= self._players then return end
		local benefit = self._gamePassCatalog[passId]
		if typeof(benefit) ~= "table" or typeof(benefit.CosmeticId) ~= "string" then return end
		task.spawn(function()
			for attempt = 1, 3 do
				if player.Parent ~= self._players or self._destroyed then return end
				local ownership = self._monetization:GetGamePassOwnership(player, passId)
				if ownership ~= nil and ownership.Owned == true then
					if self._refreshRemote ~= nil then self._refreshRemote:FireClient(player) end
					return
				end
				task.wait(attempt)
			end
		end)
	end))
	return true, nil
end

function ShopService:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	self._started = false
	for _, connection in ipairs(self._connections) do
		connection:Disconnect()
	end
	table.clear(self._connections)
	for instance in pairs(self._counterBindings) do
		self:_detachCounter(instance)
	end
	for prompt in pairs(self._createdPrompts) do
		prompt:Destroy()
	end
	table.clear(self._createdPrompts)
	if self._remote ~= nil then self._remote.OnServerInvoke = nil end
	self._remote = nil
	self._openRemote = nil
	self._refreshRemote = nil
	self._folder = nil
	table.clear(self._buckets)
	table.clear(self._purchasePromptAt)
	return true
end

return ShopService
