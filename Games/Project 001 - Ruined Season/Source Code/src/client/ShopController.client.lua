--!strict
-- Ruined Season | The Junction shop client.
-- Presentation and purchase prompts only; ownership/equip authority remains on the server.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("AfterlifeRemotes")
local shopRequest = remotes:WaitForChild("ShopRequest") :: RemoteFunction
local shopOpen = remotes:WaitForChild("ShopOpen") :: RemoteEvent
local shopRefresh = remotes:WaitForChild("ShopRefresh") :: RemoteEvent

local COLORS = {
	Panel = Color3.fromRGB(27, 29, 30),
	PanelRaised = Color3.fromRGB(39, 42, 43),
	Text = Color3.fromRGB(232, 229, 219),
	Muted = Color3.fromRGB(160, 162, 157),
	Accent = Color3.fromRGB(191, 157, 104),
}

local screen = Instance.new("ScreenGui")
screen.Name = "AfterlifeShop"
screen.ResetOnSpawn = false
screen.DisplayOrder = 30
screen.IgnoreGuiInset = false
screen.Parent = player:WaitForChild("PlayerGui")

-- Public client-local navigation bridge. Lobby composition may fire this event
-- to open the one authoritative shop panel; it grants no server or purchase authority.
local openShopRequest = Instance.new("BindableEvent")
openShopRequest.Name = "OpenShopRequest"
openShopRequest.Parent = screen

local openButton = Instance.new("TextButton")
openButton.Name = "OpenShop"
openButton.Size = UDim2.fromOffset(116, 42)
openButton.Position = UDim2.new(1, -132, 1, -64)
openButton.BackgroundColor3 = COLORS.PanelRaised
openButton.TextColor3 = COLORS.Text
openButton.Text = "SHOP"
openButton.TextSize = 16
openButton.Font = Enum.Font.GothamBold
openButton.AutoButtonColor = true
openButton.Parent = screen
Instance.new("UICorner", openButton).CornerRadius = UDim.new(0, 6)

local panel = Instance.new("Frame")
panel.Name = "ShopPanel"
panel.Size = UDim2.new(0.94, 0, 0.82, 0)
panel.Position = UDim2.fromScale(0.5, 0.5)
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.BackgroundColor3 = COLORS.Panel
panel.Visible = false
panel.Parent = screen
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 8)
local sizeConstraint = Instance.new("UISizeConstraint")
sizeConstraint.MinSize = Vector2.new(320, 300)
sizeConstraint.MaxSize = Vector2.new(900, 620)
sizeConstraint.Parent = panel

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 58)
header.BackgroundTransparency = 1
header.Parent = panel

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Position = UDim2.fromOffset(20, 0)
title.Size = UDim2.new(0.65, 0, 1, 0)
title.Font = Enum.Font.GothamBold
title.Text = "THE OUTFITTER  /  EXCHANGE"
title.TextColor3 = COLORS.Text
title.TextSize = 18
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local closeButton = Instance.new("TextButton")
closeButton.Size = UDim2.fromOffset(42, 36)
closeButton.Position = UDim2.new(1, -52, 0, 11)
closeButton.BackgroundColor3 = COLORS.PanelRaised
closeButton.TextColor3 = COLORS.Text
closeButton.Text = "X"
closeButton.Font = Enum.Font.GothamBold
closeButton.TextSize = 16
closeButton.Parent = header
Instance.new("UICorner", closeButton).CornerRadius = UDim.new(0, 5)

local shopButton = Instance.new("TextButton")
shopButton.Size = UDim2.fromOffset(154, 36)
shopButton.Position = UDim2.new(1, -218, 0, 11)
shopButton.BackgroundColor3 = COLORS.Accent
shopButton.TextColor3 = Color3.fromRGB(25, 25, 24)
shopButton.Text = "ROBUX SHOP"
shopButton.Font = Enum.Font.GothamBold
shopButton.TextSize = 13
shopButton.Parent = header
Instance.new("UICorner", shopButton).CornerRadius = UDim.new(0, 5)

local body = Instance.new("Frame")
body.Position = UDim2.fromOffset(14, 62)
body.Size = UDim2.new(1, -28, 1, -76)
body.BackgroundTransparency = 1
body.Parent = panel

local categories = Instance.new("ScrollingFrame")
categories.Size = UDim2.new(0, 112, 1, 0)
categories.BackgroundColor3 = COLORS.PanelRaised
categories.BorderSizePixel = 0
categories.ScrollBarThickness = 4
categories.CanvasSize = UDim2.new()
categories.AutomaticCanvasSize = Enum.AutomaticSize.Y
categories.Parent = body
Instance.new("UICorner", categories).CornerRadius = UDim.new(0, 5)
local categoryLayout = Instance.new("UIListLayout")
categoryLayout.Padding = UDim.new(0, 5)
categoryLayout.SortOrder = Enum.SortOrder.LayoutOrder
categoryLayout.Parent = categories
local categoryPadding = Instance.new("UIPadding")
categoryPadding.PaddingTop = UDim.new(0, 8)
categoryPadding.PaddingLeft = UDim.new(0, 7)
categoryPadding.PaddingRight = UDim.new(0, 7)
categoryPadding.Parent = categories

local content = Instance.new("ScrollingFrame")
content.Position = UDim2.new(0, 122, 0, 0)
content.Size = UDim2.new(1, -122, 1, 0)
content.BackgroundTransparency = 1
content.BorderSizePixel = 0
content.ScrollBarThickness = 5
content.CanvasSize = UDim2.new()
content.AutomaticCanvasSize = Enum.AutomaticSize.Y
content.Parent = body
local contentLayout = Instance.new("UIListLayout")
contentLayout.Padding = UDim.new(0, 8)
contentLayout.SortOrder = Enum.SortOrder.LayoutOrder
contentLayout.Parent = content
local contentPadding = Instance.new("UIPadding")
contentPadding.PaddingBottom = UDim.new(0, 10)
contentPadding.PaddingRight = UDim.new(0, 8)
contentPadding.Parent = content

local detailPanel = Instance.new("ScrollingFrame")
detailPanel.Name = "ItemDetails"
detailPanel.Size = UDim2.fromScale(1, 1)
detailPanel.BackgroundColor3 = COLORS.PanelRaised
detailPanel.BorderSizePixel = 0
detailPanel.ScrollBarThickness = 5
detailPanel.CanvasSize = UDim2.new()
detailPanel.AutomaticCanvasSize = Enum.AutomaticSize.Y
detailPanel.ScrollingDirection = Enum.ScrollingDirection.Y
detailPanel.Visible = false
detailPanel.Parent = body
Instance.new("UICorner", detailPanel).CornerRadius = UDim.new(0, 6)

local detailBack = Instance.new("TextButton")
detailBack.Position = UDim2.fromOffset(12, 10)
detailBack.Size = UDim2.fromOffset(94, 32)
detailBack.BackgroundColor3 = COLORS.Panel
detailBack.TextColor3 = COLORS.Text
detailBack.Text = "BACK"
detailBack.Font = Enum.Font.GothamBold
detailBack.TextSize = 12
detailBack.Parent = detailPanel
Instance.new("UICorner", detailBack).CornerRadius = UDim.new(0, 4)

local previewFrame = Instance.new("Frame")
previewFrame.Position = UDim2.fromOffset(12, 54)
previewFrame.Size = UDim2.new(1, -24, 0.40, 0)
previewFrame.BackgroundColor3 = COLORS.Panel
previewFrame.ClipsDescendants = true
previewFrame.Parent = detailPanel
Instance.new("UICorner", previewFrame).CornerRadius = UDim.new(0, 5)

local previewViewport = Instance.new("ViewportFrame")
previewViewport.Name = "LocalModelPreview"
previewViewport.Size = UDim2.fromScale(1, 1)
previewViewport.BackgroundTransparency = 1
previewViewport.Visible = false
previewViewport.Ambient = Color3.fromRGB(170, 170, 170)
previewViewport.LightColor = Color3.fromRGB(255, 238, 210)
previewViewport.LightDirection = Vector3.new(-1, -1, -1)
previewViewport.Parent = previewFrame

local previewWorld = Instance.new("WorldModel")
previewWorld.Parent = previewViewport

local previewCamera = Instance.new("Camera")
previewCamera.FieldOfView = 35
previewCamera.Parent = previewViewport
previewViewport.CurrentCamera = previewCamera

local currentPreviewModel: Model? = nil
local previewModeLabel = Instance.new("TextLabel")
previewModeLabel.Name = "PreviewMode"
previewModeLabel.Position = UDim2.fromOffset(8, 7)
previewModeLabel.Size = UDim2.fromOffset(190, 20)
previewModeLabel.BackgroundColor3 = COLORS.Panel
previewModeLabel.BackgroundTransparency = 0.18
previewModeLabel.TextColor3 = COLORS.Accent
previewModeLabel.TextSize = 10
previewModeLabel.Font = Enum.Font.GothamBold
previewModeLabel.TextXAlignment = Enum.TextXAlignment.Left
previewModeLabel.Visible = false
previewModeLabel.Parent = previewFrame

local function clearLocalPreview()
	if currentPreviewModel ~= nil then
		currentPreviewModel:Destroy()
		currentPreviewModel = nil
	end
	previewViewport.Visible = false
	previewImage.Visible = false
	previewImage.Image = ""
	previewModeLabel.Visible = false
end

local function sanitizePreviewModel(model: Model)
	for _, descendant in ipairs(model:GetDescendants()) do
		if descendant:IsA("Script") or descendant:IsA("LocalScript")
			or descendant:IsA("ProximityPrompt") or descendant:IsA("ClickDetector") then
			descendant:Destroy()
		elseif descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			pcall(function() descendant.CanTouch = false end)
			pcall(function() descendant.CanQuery = false end)
		end
	end
end

local function buildLocalTryOn(accessory: Accessory): Model?
	local character = player.Character
	if character == nil then return nil end
	local wasArchivable = character.Archivable
	character.Archivable = true
	local ok, clone = pcall(function() return character:Clone() end)
	character.Archivable = wasArchivable
	if not ok or clone == nil or not clone:IsA("Model") then return nil end

	local humanoid = clone:FindFirstChildOfClass("Humanoid")
	local handle = accessory:FindFirstChild("Handle")
	local accessoryAttachment = if handle ~= nil and handle:IsA("BasePart")
		then handle:FindFirstChildWhichIsA("Attachment") else nil
	if humanoid == nil or accessoryAttachment == nil then
		clone:Destroy()
		return nil
	end
	local hasMatchingAttachment = false
	for _, descendant in ipairs(clone:GetDescendants()) do
		if descendant:IsA("Attachment") and descendant.Name == accessoryAttachment.Name then
			hasMatchingAttachment = true
			break
		end
	end
	if not hasMatchingAttachment then
		clone:Destroy()
		return nil
	end

	sanitizePreviewModel(clone)
	clone.Parent = previewWorld
	local accessoryClone = accessory:Clone()
	for _, descendant in ipairs(accessoryClone:GetDescendants()) do
		if descendant:IsA("Script") or descendant:IsA("LocalScript") then
			descendant:Destroy()
		elseif descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.Massless = true
			pcall(function() descendant.CanTouch = false end)
			pcall(function() descendant.CanQuery = false end)
		end
	end
	local attached = pcall(function() humanoid:AddAccessory(accessoryClone) end)
	if attached and accessoryClone.Parent == clone
		and accessoryClone:FindFirstChildWhichIsA("Weld", true) == nil then
		-- Roblox documents that client-side AddAccessory may not always create
		-- the expected weld; rebuild the cloned rig before accepting the preview.
		pcall(function() humanoid:BuildRigFromAttachments() end)
	end
	local hasAccessoryWeld = accessoryClone:FindFirstChildWhichIsA("Weld", true) ~= nil
	if not attached or accessoryClone.Parent ~= clone or not hasAccessoryWeld then
		accessoryClone:Destroy()
		clone:Destroy()
		return nil
	end
	return clone
end

local function renderLocalModelPreview(cosmeticId: string, allowAccessoryTryOn: boolean): (boolean, boolean)
	clearLocalPreview()
	local assetFolder = ReplicatedStorage:FindFirstChild("ShopPreviewAssets")
	if assetFolder == nil then return false, false end
	local source = assetFolder:FindFirstChild(cosmeticId)
	if source == nil then return false, false end

	local clone: Model? = nil
	local isTryOn = false
	if source:IsA("Accessory") and allowAccessoryTryOn then
		clone = buildLocalTryOn(source)
		isTryOn = clone ~= nil
	elseif source:IsA("Model") then
		clone = source:Clone()
		sanitizePreviewModel(clone)
	end
	if clone == nil then return false, false end
	clone.Parent = previewWorld

	local ok, boundsCFrame, boundsSize = pcall(function()
		return clone:GetBoundingBox()
	end)
	if not ok or typeof(boundsCFrame) ~= "CFrame" or typeof(boundsSize) ~= "Vector3"
		or boundsSize.Magnitude <= 0 then
		clone:Destroy()
		return false, false
	end

	local focus = boundsCFrame.Position
	local distance = math.max(boundsSize.Magnitude * 0.9, 4)
	previewCamera.CFrame = CFrame.lookAt(
		focus + Vector3.new(distance * 0.65, distance * 0.22, distance),
		focus
	)
	currentPreviewModel = clone
	previewViewport.Visible = true
	previewModeLabel.Text = if isTryOn then "LOCAL TRY-ON  /  NOT EQUIPPED" else "3D PREVIEW  /  LOCAL ONLY"
	previewModeLabel.Visible = true
	return true, isTryOn
end

local previewFallback = Instance.new("TextLabel")
previewFallback.Size = UDim2.new(1, -32, 1, -24)
previewFallback.Position = UDim2.fromOffset(16, 12)
previewFallback.BackgroundTransparency = 1
previewFallback.TextColor3 = COLORS.Muted
previewFallback.TextWrapped = true
previewFallback.TextSize = 13
previewFallback.Font = Enum.Font.Gotham
previewFallback.Text = "Preview unavailable. Final approved artwork will appear here."
previewFallback.Parent = previewFrame

local detailName = Instance.new("TextLabel")
detailName.Position = UDim2.new(0, 14, 0.40, 66)
detailName.Size = UDim2.new(1, -28, 0, 28)
detailName.BackgroundTransparency = 1
detailName.TextColor3 = COLORS.Text
detailName.TextXAlignment = Enum.TextXAlignment.Left
detailName.Font = Enum.Font.GothamBold
detailName.TextSize = 18
detailName.TextWrapped = true
detailName.Parent = detailPanel

local detailState = Instance.new("TextLabel")
detailState.Position = UDim2.new(0, 14, 0.40, 96)
detailState.Size = UDim2.new(1, -28, 0, 20)
detailState.BackgroundTransparency = 1
detailState.TextColor3 = COLORS.Accent
detailState.TextXAlignment = Enum.TextXAlignment.Left
detailState.Font = Enum.Font.GothamBold
detailState.TextSize = 11
detailState.Parent = detailPanel

local detailDescription = Instance.new("TextLabel")
detailDescription.Position = UDim2.new(0, 14, 0.40, 122)
detailDescription.Size = UDim2.new(1, -28, 0, 72)
detailDescription.BackgroundTransparency = 1
detailDescription.TextColor3 = COLORS.Muted
detailDescription.TextXAlignment = Enum.TextXAlignment.Left
detailDescription.TextYAlignment = Enum.TextYAlignment.Top
detailDescription.TextWrapped = true
detailDescription.Font = Enum.Font.Gotham
detailDescription.TextSize = 13
detailDescription.Parent = detailPanel

local detailFootnote = Instance.new("TextLabel")
detailFootnote.Position = UDim2.new(0, 14, 0, 390)
detailFootnote.Size = UDim2.new(1, -28, 0, 22)
detailFootnote.BackgroundTransparency = 1
detailFootnote.TextColor3 = COLORS.Muted
detailFootnote.TextXAlignment = Enum.TextXAlignment.Left
detailFootnote.TextWrapped = true
detailFootnote.Font = Enum.Font.Gotham
detailFootnote.TextSize = 10
detailFootnote.Parent = detailPanel

local detailPurchase = Instance.new("TextButton")
detailPurchase.Position = UDim2.fromOffset(14, 390)
detailPurchase.Size = UDim2.fromOffset(172, 38)
detailPurchase.BackgroundColor3 = COLORS.Accent
detailPurchase.TextColor3 = Color3.fromRGB(25, 25, 24)
detailPurchase.Text = "BUY"
detailPurchase.Font = Enum.Font.GothamBold
detailPurchase.TextSize = 12
detailPurchase.Visible = false
detailPurchase.Parent = detailPanel
Instance.new("UICorner", detailPurchase).CornerRadius = UDim.new(0, 5)

local detailPrice = Instance.new("TextLabel")
detailPrice.Position = UDim2.fromOffset(198, 390)
detailPrice.Size = UDim2.new(1, -212, 0, 38)
detailPrice.BackgroundTransparency = 1
detailPrice.TextColor3 = COLORS.Text
detailPrice.TextXAlignment = Enum.TextXAlignment.Left
detailPrice.TextYAlignment = Enum.TextYAlignment.Center
detailPrice.TextWrapped = true
detailPrice.Font = Enum.Font.GothamBold
detailPrice.TextSize = 13
detailPrice.Visible = false
detailPrice.Parent = detailPanel
detailFootnote.Position = UDim2.fromOffset(14, 438)
detailFootnote.Size = UDim2.new(1, -28, 0, 36)

local function updateLayout()
	local camera = workspace.CurrentCamera
	local viewportWidth = camera and camera.ViewportSize.X or 800
	local compact = viewportWidth < 560
	local categoryWidth = compact and 104 or 148
	local contentOffset = categoryWidth + 10
	categories.Size = UDim2.new(0, categoryWidth, 1, 0)
	content.Position = UDim2.new(0, contentOffset, 0, 0)
	content.Size = UDim2.new(1, -contentOffset, 1, 0)
	panel.Size = UDim2.new(compact and 0.96 or 0.86, 0, compact and 0.82 or 0.78, 0)
end
updateLayout()
if workspace.CurrentCamera ~= nil then
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateLayout)
end

local statusLabel = Instance.new("TextLabel")
statusLabel.Position = UDim2.new(0, 14, 1, -24)
statusLabel.Size = UDim2.new(1, -28, 0, 18)
statusLabel.BackgroundTransparency = 1
statusLabel.TextColor3 = COLORS.Muted
statusLabel.TextSize = 11
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextXAlignment = Enum.TextXAlignment.Left
statusLabel.Text = "Optional cosmetic items. No gameplay advantages are sold."
statusLabel.Parent = panel

local snapshot: any = nil
local selectedCategory = "Featured"
local selectedDetailCosmeticId: string? = nil
local detailRequestVersion = 0
local purchaseBusy = false
local purchaseBlocked = false
local priceCache: { [number]: { PriceInRobux: number, ExpiresAt: number } } = {}
local busy = false

local function invoke(request: any)
	local ok, result = pcall(function()
		return shopRequest:InvokeServer(request)
	end)
	if not ok or typeof(result) ~= "table" then
		return nil, "ShopUnavailable"
	end
	if result.Success ~= true then
		return nil, result.Reason or "RequestFailed"
	end
	return result.Snapshot, nil
end

local refresh: () -> ()

local function showItemDetails(item: any)
	detailRequestVersion += 1
	local requestVersion = detailRequestVersion
	selectedDetailCosmeticId = item.CosmeticId
	purchaseBlocked = false
	categories.Visible = false
	content.Visible = false
	detailPanel.Visible = true
	detailName.Text = item.DisplayName or "Cosmetic"
	detailDescription.Text = item.Description or "No description is available."
	local availabilityLabels = {
		ForSale = "AVAILABLE",
		Earnable = "EARNABLE",
		Owned = item.Equipped and "EQUIPPED" or "OWNED",
	}
	detailState.Text = availabilityLabels[item.Availability] or string.upper(item.Status or "UNAVAILABLE")
	local hasModelPreview, isLocalTryOn = renderLocalModelPreview(
		item.CosmeticId,
		typeof(item.Compatibility) == "table" and item.Compatibility.Survivor == true
	)
	local imageAssetId = item.PreviewImageAssetId
	local hasImagePreview = typeof(imageAssetId) == "number"
		and imageAssetId > 0 and imageAssetId % 1 == 0
	if not hasModelPreview and hasImagePreview then
		previewImage.Image = "rbxassetid://" .. tostring(imageAssetId)
		previewImage.ImageTransparency = 0
		previewImage:SetAttribute("AltText", item.PreviewAltText or item.DisplayName or "Cosmetic preview")
		previewImage.Visible = true
		previewFallback.Visible = false
	elseif hasModelPreview then
		previewImage.Visible = false
		previewImage.Image = ""
		previewImage:SetAttribute("AltText", nil)
		previewFallback.Visible = false
	else
		previewImage.Visible = false
		previewImage.Image = ""
		previewImage:SetAttribute("AltText", nil)
		previewFallback.Visible = true
		previewFallback.Text = "Preview unavailable. An approved preview image or local model asset has not been published."
	end
	detailPurchase.Visible = item.Availability == "ForSale" and typeof(item.GamePassId) == "number"
	detailPrice.Visible = detailPurchase.Visible
	detailPurchase.Active = false
	detailPurchase.AutoButtonColor = false
	detailPurchase.Text = "CHECKING PRICE"
	detailPrice.Text = "Checking your current Roblox price…"
	if detailPurchase.Visible then
		local passId = item.GamePassId
		local cached = priceCache[passId]
		local price = if cached ~= nil and cached.ExpiresAt > os.clock() then cached.PriceInRobux else nil
		if price ~= nil then
			detailPrice.Text = tostring(price) .. " Robux"
			detailPurchase.Text = "BUY FOR " .. tostring(price)
			detailPurchase.Active = not purchaseBusy
			detailPurchase.AutoButtonColor = not purchaseBusy
		else
			task.spawn(function()
				local ok, productInfo = pcall(function()
					return MarketplaceService:GetProductInfoAsync(passId, Enum.InfoType.GamePass)
				end)
				local livePrice = nil
				if ok and typeof(productInfo) == "table"
					and productInfo.TargetId == passId
					and productInfo.IsForSale == true
					and typeof(productInfo.PriceInRobux) == "number"
					and productInfo.PriceInRobux > 0
					and productInfo.PriceInRobux % 1 == 0 then
					livePrice = productInfo.PriceInRobux
					priceCache[passId] = { PriceInRobux = livePrice, ExpiresAt = os.clock() + 60 }
				end
				if requestVersion ~= detailRequestVersion or selectedDetailCosmeticId ~= item.CosmeticId then return end
				if livePrice ~= nil then
					detailPrice.Text = tostring(livePrice) .. " Robux"
					detailPurchase.Text = "BUY FOR " .. tostring(livePrice)
					detailPurchase.Active = not purchaseBusy
					detailPurchase.AutoButtonColor = not purchaseBusy
				else
					detailPrice.Text = "Current price unavailable. Try again shortly."
					detailPurchase.Text = "UNAVAILABLE"
				end
			end)
		end
	else
		detailPurchase.Visible = false
		detailPrice.Visible = false
	end
	if isLocalTryOn then
		detailFootnote.Text = "Local preview only. Your character, inventory and equipped items are unchanged."
	elseif item.Availability == "ForSale" then
		detailFootnote.Text = "Roblox confirms the final price and purchase. Prices may vary by account."
	elseif item.Availability == "Earnable" then
		detailFootnote.Text = "Unlock through in-game progression; no purchase is required."
	elseif item.Owned then
		detailFootnote.Text = "This item is in your collection. Equip availability depends on its slot."
	else
		detailFootnote.Text = "Availability details are not currently published."
	end
end

detailBack.Activated:Connect(function()
	detailRequestVersion += 1
	selectedDetailCosmeticId = nil
	detailPanel.Visible = false
	categories.Visible = true
	content.Visible = true
end)

detailPurchase.Activated:Connect(function()
	if purchaseBusy or selectedDetailCosmeticId == nil then return end
	local cosmeticId = selectedDetailCosmeticId
	purchaseBusy = true
	detailPurchase.Active = false
	detailPurchase.AutoButtonColor = false
	detailPurchase.Text = "OPENING ROBLOX…"
	detailPrice.Text = "Waiting for Roblox purchase confirmation…"
	local ok, result = pcall(function()
		return shopRequest:InvokeServer({ Action = "PurchaseCosmetic", CosmeticId = cosmeticId })
	end)
	if not ok or typeof(result) ~= "table" then
		detailPrice.Text = "Purchase service unavailable. Try again."
	elseif result.Success == true and result.Reason == "AlreadyOwned" then
		detailPrice.Text = "Ownership confirmed. Refreshing collection…"
		refresh()
		for _, item in ipairs(snapshot and snapshot.Items or {}) do
			if item.CosmeticId == cosmeticId then showItemDetails(item) break end
		end
	elseif result.Success == true and result.Reason == "PurchasePromptOpened" then
		detailPrice.Text = "Roblox purchase prompt opened. Complete or cancel it in Roblox."
	elseif result.Success ~= true and result.Reason == "PassTrialActive" then
		purchaseBlocked = true
		detailPurchase.Text = "TRIAL ACTIVE"
		detailPrice.Text = "Temporary trial access is active. Permanent ownership is not confirmed."
	else
		local reasons = {
			ProductUnavailable = "This pass is not currently for sale.",
			PurchasePromptCooldown = "Please wait before opening another purchase prompt.",
			OwnershipUnavailable = "Ownership could not be verified. Try again.",
			PurchasePromptUnavailable = "Roblox could not open the purchase prompt.",
			PurchaseMappingUnavailable = "This item is not configured for purchase.",
			CosmeticUnavailable = "This item is no longer available.",
		}
		detailPrice.Text = reasons[result.Reason] or "Purchase could not be started. Try again."
	end
	task.delay(5, function()
		purchaseBusy = false
		if detailPanel.Visible and selectedDetailCosmeticId == cosmeticId then
			local itemPassId = nil
			for _, item in ipairs(snapshot and snapshot.Items or {}) do
				if item.CosmeticId == cosmeticId then itemPassId = item.GamePassId break end
			end
			local cached = itemPassId and priceCache[itemPassId]
			if cached ~= nil and cached.ExpiresAt > os.clock() and not purchaseBlocked then
				detailPurchase.Text = "BUY FOR " .. tostring(cached.PriceInRobux)
				detailPurchase.Active = true
				detailPurchase.AutoButtonColor = true
			end
		end
	end)
end)

local function clearChildren(container: Instance, keep: { [Instance]: boolean })
	for _, child in ipairs(container:GetChildren()) do
		if keep[child] ~= true then child:Destroy() end
	end
end

local function addMessage(message: string)
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -8, 0, 70)
	label.BackgroundColor3 = COLORS.PanelRaised
	label.TextColor3 = COLORS.Muted
	label.TextWrapped = true
	label.TextSize = 14
	label.Font = Enum.Font.Gotham
	label.Text = message
	label.Parent = content
	Instance.new("UICorner", label).CornerRadius = UDim.new(0, 5)
end

local function renderItems()
	detailPanel.Visible = false
	categories.Visible = true
	content.Visible = true
	clearChildren(content, { [contentLayout] = true, [contentPadding] = true })
	if snapshot == nil then
		addMessage("The shop catalogue is temporarily unavailable. Please try again.")
		return
	end

	local visibleItems = {}
	local knownOwned = {}
	for _, item in ipairs(snapshot.Items or {}) do
		if item.Owned == true then knownOwned[item.CosmeticId] = true end
		local include = selectedCategory == "Owned"
			and item.Owned == true
			or selectedCategory == "Featured"
			and item.Status == "Active"
			or item.Category == selectedCategory
		if include then table.insert(visibleItems, item) end
	end
	if selectedCategory == "Owned" then
		for cosmeticId in pairs(snapshot.OwnedCosmetics or {}) do
			if knownOwned[cosmeticId] ~= true then
				table.insert(visibleItems, {
					CosmeticId = cosmeticId,
					DisplayName = "Previously owned cosmetic",
					Description = "This owned item is not currently in the public catalog.",
					Status = "OWNED",
					Owned = true,
					Equipped = false,
				})
			end
		end
	end

	if #visibleItems == 0 then
		if selectedCategory == "Owned" then
			addMessage("Your owned cosmetics will appear here. Items remain available in your inventory when the storefront is offline.")
		else
			addMessage("No items are published in this section yet. Approved cosmetic releases will appear here.")
		end
		return
	end

	for _, item in ipairs(visibleItems) do
		local card = Instance.new("Frame")
		card.Size = UDim2.new(1, -8, 0, 104)
		card.BackgroundColor3 = COLORS.PanelRaised
		card.Parent = content
		Instance.new("UICorner", card).CornerRadius = UDim.new(0, 5)

		local name = Instance.new("TextLabel")
		name.Position = UDim2.fromOffset(12, 8)
		name.Size = UDim2.new(1, -150, 0, 24)
		name.BackgroundTransparency = 1
		name.TextColor3 = COLORS.Text
		name.TextXAlignment = Enum.TextXAlignment.Left
		name.Font = Enum.Font.GothamBold
		name.TextSize = 15
		name.Text = item.DisplayName
		name.Parent = card

		local description = Instance.new("TextLabel")
		description.Position = UDim2.fromOffset(12, 34)
		description.Size = UDim2.new(1, -150, 0, 42)
		description.BackgroundTransparency = 1
		description.TextColor3 = COLORS.Muted
		description.TextXAlignment = Enum.TextXAlignment.Left
		description.TextYAlignment = Enum.TextYAlignment.Top
		description.TextWrapped = true
		description.Font = Enum.Font.Gotham
		description.TextSize = 12
		description.Text = item.Description
		description.Parent = card

		local detailsButton = Instance.new("TextButton")
		detailsButton.Position = UDim2.fromOffset(12, 78)
		detailsButton.Size = UDim2.fromOffset(112, 20)
		detailsButton.BackgroundColor3 = COLORS.Panel
		detailsButton.TextColor3 = COLORS.Text
		detailsButton.Text = "VIEW DETAILS"
		detailsButton.Font = Enum.Font.GothamBold
		detailsButton.TextSize = 9
		detailsButton.Parent = card
		Instance.new("UICorner", detailsButton).CornerRadius = UDim.new(0, 3)
		detailsButton.Activated:Connect(function()
			showItemDetails(item)
		end)

		local state = Instance.new("TextLabel")
		state.Position = UDim2.new(1, -126, 0, 12)
		state.Size = UDim2.fromOffset(112, 22)
		state.BackgroundTransparency = 1
		state.TextColor3 = item.Owned and COLORS.Accent or COLORS.Muted
		state.Font = Enum.Font.GothamBold
		state.TextSize = 11
		local availabilityLabels = {
			ForSale = "FOR SALE",
			Earnable = "EARNABLE",
			Owned = "OWNED",
		}
		state.Text = item.Equipped and "EQUIPPED"
			or availabilityLabels[item.Availability] or string.upper(item.Status)
		state.Parent = card

		if item.Owned and item.EquipSlot then
			local action = Instance.new("TextButton")
			action.Position = UDim2.new(1, -126, 0, 54)
			action.Size = UDim2.fromOffset(112, 32)
			action.BackgroundColor3 = COLORS.Accent
			action.TextColor3 = Color3.fromRGB(25, 25, 24)
			action.Text = item.Equipped and "UNEQUIP" or "EQUIP"
			action.Font = Enum.Font.GothamBold
			action.TextSize = 11
			action.Active = not busy and item.EquipSlot ~= nil
			action.AutoButtonColor = action.Active
			action.Parent = card
			action.Activated:Connect(function()
				if busy or item.EquipSlot == nil then return end
				busy = true
				local request = if item.Equipped
					then { Action = "UnequipCosmetic", Slot = item.EquipSlot }
					else { Action = "EquipCosmetic", CosmeticId = item.CosmeticId }
				local nextSnapshot, reason = invoke(request)
				if nextSnapshot then snapshot = nextSnapshot end
				statusLabel.Text = reason or "Cosmetic loadout updated."
				busy = false
				renderItems()
			end)
		end
	end
end

local function getVisibleCategories()
	local visibleById = {}
	local hasOwned = false
	local hasActive = false
	for _, item in ipairs(snapshot and snapshot.Items or {}) do
		if item.Owned == true then hasOwned = true end
		if item.Status == "Active" then hasActive = true end
		if typeof(item.Category) == "string"
			and (item.Status == "Active" or item.Owned == true) then
			visibleById[item.Category] = true
		end
	end
	for _, isOwned in pairs(snapshot and snapshot.OwnedCosmetics or {}) do
		if isOwned == true then
			hasOwned = true
			break
		end
	end

	local visible = {}
	for _, category in ipairs(snapshot and snapshot.Categories or {}) do
		local shouldShow = if category.Id == "Featured" then hasActive
			elseif category.Id == "Owned" then hasOwned
			else visibleById[category.Id] == true
		if shouldShow then table.insert(visible, category) end
	end
	return visible
end

local function renderCategories()
	clearChildren(categories, { [categoryLayout] = true, [categoryPadding] = true })
	local visibleCategories = getVisibleCategories()
	local selectedIsVisible = false
	for _, category in ipairs(visibleCategories) do
		if category.Id == selectedCategory then
			selectedIsVisible = true
			break
		end
	end
	if not selectedIsVisible and #visibleCategories > 0 then
		selectedCategory = visibleCategories[1].Id
	end

	for index, category in ipairs(visibleCategories) do
		local button = Instance.new("TextButton")
		button.LayoutOrder = index
		button.Size = UDim2.new(1, -2, 0, 38)
		button.BackgroundColor3 = category.Id == selectedCategory and COLORS.Accent or COLORS.Panel
		button.TextColor3 = category.Id == selectedCategory and Color3.fromRGB(25, 25, 24) or COLORS.Text
		button.Text = category.DisplayName
		button.TextSize = 12
		button.Font = Enum.Font.GothamBold
		button.Parent = categories
		Instance.new("UICorner", button).CornerRadius = UDim.new(0, 4)
		button.Activated:Connect(function()
			selectedCategory = category.Id
			renderCategories()
			renderItems()
		end)
	end
end

refresh = function()
	local nextSnapshot, reason = invoke({ Action = "GetSnapshot" })
	if nextSnapshot == nil then
		snapshot = nil
		statusLabel.Text = reason or "Shop unavailable."
		shopButton.Active = false
		shopButton.Text = "UNAVAILABLE"
	else
		snapshot = nextSnapshot
		shopButton.Active = snapshot.HasLiveProducts == true
		shopButton.AutoButtonColor = shopButton.Active
		shopButton.Text = shopButton.Active and "ROBUX SHOP" or "COMING SOON"
		statusLabel.Text = "Optional cosmetics only. No gameplay advantages are sold."
	end
	renderCategories()
	renderItems()
end

local function openShopPanel()
	panel.Visible = true
	refresh()
end

openShopRequest.Event:Connect(openShopPanel)

openButton.Activated:Connect(function()
	if panel.Visible then
		panel.Visible = false
	else
		openShopPanel()
	end
end)
closeButton.Activated:Connect(function()
	panel.Visible = false
end)
shopOpen.OnClientEvent:Connect(openShopPanel)
shopButton.Activated:Connect(function()
	if snapshot == nil or snapshot.HasLiveProducts ~= true then return end
	-- Native Roblox purchase surface; current prices and prompts remain platform-owned.
	MarketplaceService:OpenShop(player)
end)

shopRefresh.OnClientEvent:Connect(function()
	if panel.Visible then
		local detailId = selectedDetailCosmeticId
		refresh()
		if detailId ~= nil then
			for _, item in ipairs(snapshot and snapshot.Items or {}) do
				if item.CosmeticId == detailId then
					showItemDetails(item)
					break
				end
			end
		end
	end
end)

