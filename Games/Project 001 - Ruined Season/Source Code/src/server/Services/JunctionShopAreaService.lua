--!strict
-- Ruined Season | Junction physical shop area.
-- Builds a lightweight lobby greybox only when no authored shop area/counter exists.
-- The tagged counter is consumed by ShopService; this module does not own catalog or purchases.

local JunctionShopAreaService = {}
JunctionShopAreaService.__index = JunctionShopAreaService

local AREA_NAME = "JunctionShopArea"
local COUNTER_TAG = "JunctionShopCounter"
local ANCHOR_TAG = "JunctionShopAreaAnchor"

local COLORS = {
	Concrete = Color3.fromRGB(78, 82, 82),
	ConcreteLight = Color3.fromRGB(111, 113, 108),
	Metal = Color3.fromRGB(55, 62, 64),
	MetalLight = Color3.fromRGB(104, 111, 109),
	Warm = Color3.fromRGB(190, 139, 76),
	Canvas = Color3.fromRGB(105, 91, 72),
}

local function makePart(parent: Instance, name: string, size: Vector3, cframe: CFrame, material: Enum.Material, color: Color3): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cframe
	part.Anchored = true
	part.Material = material
	part.Color = color
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

local function addSign(signPart: BasePart)
	local surface = Instance.new("SurfaceGui")
	surface.Name = "OutfitterSign"
	surface.Face = Enum.NormalId.Back
	surface.LightInfluence = 0.35
	surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surface.PixelsPerStud = 42
	surface.Parent = signPart

	local label = Instance.new("TextLabel")
	label.Name = "Title"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = COLORS.Metal
	label.BackgroundTransparency = 0.08
	label.BorderSizePixel = 0
	label.Font = Enum.Font.GothamBold
	label.Text = "OUTFITTER  &  EXCHANGE"
	label.TextColor3 = Color3.fromRGB(232, 224, 207)
	label.TextScaled = true
	label.TextWrapped = true
	label.Parent = surface
end

local function resolveAnchor(workspaceService: Workspace, collectionService: any): (CFrame, boolean)
	for _, anchor in ipairs(collectionService:GetTagged(ANCHOR_TAG)) do
		if anchor:IsA("BasePart") then return anchor.CFrame, true end
	end

	local namedSpawn = workspaceService:FindFirstChild("JunctionLobbySpawn", true)
	if namedSpawn ~= nil and namedSpawn:IsA("BasePart") then return namedSpawn.CFrame, false end

	local spawn = workspaceService:FindFirstChildWhichIsA("SpawnLocation", true)
	if spawn ~= nil then return spawn.CFrame, false end

	local lobbyRoot = workspaceService:FindFirstChild("Junction")
	if lobbyRoot ~= nil and lobbyRoot:IsA("Model") then return lobbyRoot:GetPivot(), false end

	warn("JunctionShopArea: no lobby spawn/anchor found; using origin as a temporary greybox placement")
	return CFrame.new(0, 0, 0), false
end

function JunctionShopAreaService.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.Workspace ~= nil, "WorkspaceRequired")
	assert(dependencies.CollectionService ~= nil, "CollectionServiceRequired")

	local self = setmetatable({}, JunctionShopAreaService)
	self._workspace = dependencies.Workspace
	self._collectionService = dependencies.CollectionService
	self._generatedModel = nil
	self._started = false
	self._destroyed = false
	return self
end

function JunctionShopAreaService:_buildGreybox()
	local existingArea = self._workspace:FindFirstChild(AREA_NAME)
	if existingArea ~= nil then
		if existingArea:IsA("Model") then
			local counter = existingArea:FindFirstChild("OutfitterCounter", true)
			if counter ~= nil and counter:IsA("BasePart")
				and not self._collectionService:HasTag(counter, COUNTER_TAG) then
				self._collectionService:AddTag(counter, COUNTER_TAG)
			end
		end
		return false, "ExistingAreaPreserved"
	end

	if #self._collectionService:GetTagged(COUNTER_TAG) > 0 then
		return false, "ExistingTaggedCounterPreserved"
	end

	local anchor, isExplicitAnchor = resolveAnchor(self._workspace, self._collectionService)
	local origin = if isExplicitAnchor then anchor else anchor * CFrame.new(30, 0, -22)
	local model = Instance.new("Model")
	model.Name = AREA_NAME
	model:SetAttribute("GeneratedGreybox", true)
	model:SetAttribute("PlacementContract", "JunctionShopAreaAnchor-or-LobbySpawn")
	model.Parent = self._workspace

	local function cf(x: number, y: number, z: number): CFrame
		return origin * CFrame.new(x, y, z)
	end

	local floor = makePart(model, "ShopFloor", Vector3.new(34, 1, 24), cf(0, -0.5, 0), Enum.Material.Concrete, COLORS.Concrete)
	model.PrimaryPart = floor

	-- Open-front emergency-refuge storefront; the entrance is wide and has no corridor choke.
	makePart(model, "BackWall", Vector3.new(34, 13, 1), cf(0, 6.5, -11.5), Enum.Material.Concrete, COLORS.ConcreteLight)
	makePart(model, "LeftReturn", Vector3.new(1, 13, 24), cf(-16.5, 6.5, 0), Enum.Material.Metal, COLORS.Metal)
	makePart(model, "RightReturn", Vector3.new(1, 13, 24), cf(16.5, 6.5, 0), Enum.Material.Metal, COLORS.Metal)
	makePart(model, "HeaderBeam", Vector3.new(34, 1.5, 1.5), cf(0, 12.5, 11.5), Enum.Material.Metal, COLORS.Metal)
	makePart(model, "LeftSupport", Vector3.new(1.5, 13, 1.5), cf(-16, 6.5, 11), Enum.Material.Metal, COLORS.MetalLight)
	makePart(model, "RightSupport", Vector3.new(1.5, 13, 1.5), cf(16, 6.5, 11), Enum.Material.Metal, COLORS.MetalLight)

	local sign = makePart(model, "OutfitterSignPanel", Vector3.new(18, 3.2, 0.45), cf(0, 10.2, 10.55), Enum.Material.Metal, COLORS.Metal)
	addSign(sign)

	-- Display dressing is non-authoritative; owned items remain in PlayerDataService.
	for side = -1, 1, 2 do
		makePart(model, if side < 0 then "LeftDisplayLocker" else "RightDisplayLocker",
			Vector3.new(5, 7, 2), cf(side * 12, 3.5, -8.8), Enum.Material.Metal, COLORS.Metal)
		makePart(model, if side < 0 then "LeftDisplayShelf" else "RightDisplayShelf",
			Vector3.new(5.5, 0.35, 2.8), cf(side * 12, 7.2, -8.3), Enum.Material.Metal, COLORS.MetalLight)
	end

	local counter = makePart(model, "OutfitterCounter", Vector3.new(15, 3.2, 2.2), cf(0, 1.6, 4.2), Enum.Material.Metal, COLORS.Metal)
	counter:SetAttribute("InteractionPurpose", "OpenShop")
	counter:SetAttribute("DisplayName", "Outfitter & Exchange")
	self._collectionService:AddTag(counter, COUNTER_TAG)

	makePart(model, "CounterTop", Vector3.new(15.4, 0.35, 2.5), cf(0, 3.35, 4.2), Enum.Material.WoodPlanks, COLORS.Canvas)
	makePart(model, "TaskLight", Vector3.new(12, 0.2, 0.6), cf(0, 11.55, 9.8), Enum.Material.Neon, COLORS.Warm)
	makePart(model, "RearDisplayBoard", Vector3.new(20, 5, 0.35), cf(0, 7, -10.8), Enum.Material.Metal, COLORS.MetalLight)

	self._generatedModel = model
	return true, "GreyboxCreated"
end

function JunctionShopAreaService:Start()
	if self._destroyed then return false, "ServiceUnavailable" end
	if self._started then return false, "AlreadyStarted" end
	local ok, created, reason = pcall(function()
		local didCreate, result = self:_buildGreybox()
		return didCreate, result
	end)
	if not ok then return false, tostring(created) end
	self._started = true
	return true, reason
end

function JunctionShopAreaService:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	if self._generatedModel ~= nil and self._generatedModel.Parent ~= nil then
		local counter = self._generatedModel:FindFirstChild("OutfitterCounter", true)
		if counter ~= nil then self._collectionService:RemoveTag(counter, COUNTER_TAG) end
		self._generatedModel:Destroy()
		self._generatedModel = nil
	end
	self._started = false
	return true
end

return JunctionShopAreaService
