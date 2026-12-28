--!strict
-- RUINED_SEASON | MapGreyboxFactory
-- Procedural, server-authored greybox templates for the five V1 pairings.
-- These are playable-space foundations, not final art or a RuntimeReady grant.

local MapCatalog = require(script.Parent.MapCatalog)
local MapManifestCatalog = require(script.Parent.MapManifestCatalog)
local RunService = game:GetService("RunService")

local MapGreyboxFactory = {}

local PALETTES = {
	HollowForest = { floor = Color3.fromRGB(37, 55, 43), wall = Color3.fromRGB(66, 79, 65), accent = Color3.fromRGB(129, 105, 70) },
	ForgottenValley = { floor = Color3.fromRGB(65, 76, 83), wall = Color3.fromRGB(91, 105, 111), accent = Color3.fromRGB(105, 151, 170) },
	RookeryFairgrounds = { floor = Color3.fromRGB(67, 48, 63), wall = Color3.fromRGB(101, 70, 91), accent = Color3.fromRGB(194, 146, 91) },
	AshglassFoundry = { floor = Color3.fromRGB(55, 55, 58), wall = Color3.fromRGB(92, 91, 89), accent = Color3.fromRGB(194, 91, 48) },
	CinderlineRidge = { floor = Color3.fromRGB(78, 64, 49), wall = Color3.fromRGB(105, 86, 65), accent = Color3.fromRGB(185, 95, 45) },
}

local REGION_LABELS = {
	HollowForest = {"Forest Edge", "Deep Woodland", "Facility Exterior", "Facility Interior", "Underground Facility", "Shelter Clearings", "Extraction Corridor"},
	ForgottenValley = {"Residential District", "Civic Emergency District", "Utility District", "Flood Corridor", "Mountain Evacuation Route", "High Ground Shelters", "Underground Shelter"},
	RookeryFairgrounds = {"Main Gate", "Midway", "Mirror Pavilion", "Carousel Grandstand", "Service Yard", "Maintenance Tunnel", "First Aid Pavilion", "Perimeter Gate"},
	AshglassFoundry = {"Receiving Yard", "Furnace Hall", "Casting Floor", "Pump Cooling Plant", "Maintenance Tunnel", "Control Loft", "Shipping Bay", "Break Room Shelter"},
	CinderlineRidge = {"Ranger Station", "Water Tank Creek", "North Firebreak", "Quarry", "Ridge Road", "Lookout", "Campground Shelter", "Evacuation Staging"},
}

local function makePart(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material, transparency: number?): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cf
	part.Anchored = true
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Color = color
	part.Material = material
	part.Transparency = transparency or 0
	part.Parent = parent
	return part
end

local function folder(parent: Instance, name: string): Folder
	local result = Instance.new("Folder")
	result.Name = name
	result.Parent = parent
	return result
end

local function marker(parent: Instance, name: string, position: Vector3, size: Vector3, color: Color3)
	local part = makePart(parent, name, size, CFrame.new(position), color, Enum.Material.Neon, 0.72)
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part:SetAttribute("ServerAuthoredMarker", true)
	return part
end

local function buildLandmarks(model: Model, mapId: string, palette: any)
	local labels = REGION_LABELS[mapId]
	for index, label in ipairs(labels) do
		local x = ((index - 1) % 4) * 92 - 138
		local z = math.floor((index - 1) / 4) * 112 - 56
		local center = Vector3.new(x, 0, z)
		makePart(model, "Region_" .. tostring(index) .. "_Ground", Vector3.new(72, 2, 82), CFrame.new(center), palette.floor, Enum.Material.Ground)
		local height = 18 + ((index * 7) % 19)
		local building = makePart(model, "Landmark_" .. tostring(index) .. "_" .. string.gsub(label, "%W+", ""), Vector3.new(28, height, 24), CFrame.new(center + Vector3.new(0, height / 2 + 1, 0)), palette.wall, Enum.Material.Concrete)
		building:SetAttribute("RegionLabel", label)
		makePart(model, "LandmarkAccent_" .. tostring(index), Vector3.new(30, 2, 2), building.CFrame * CFrame.new(0, height / 2 - 3, -13), palette.accent, Enum.Material.Metal)
	end
end

local function buildIdentityGeometry(model: Model, mapId: string, palette: any)
	if mapId == "HollowForest" then
		for index = 1, 7 do
			local x = -155 + index * 48
			local trunk = makePart(model, "AncientTree_" .. index, Vector3.new(10, 46 + (index % 3) * 8, 10), CFrame.new(x, 22, -18 + (index % 2) * 70), palette.wall, Enum.Material.Wood)
			trunk.Shape = Enum.PartType.Cylinder
			local root = makePart(model, "ExposedRoot_" .. index, Vector3.new(34, 3, 5), CFrame.new(x + 10, 2, 5) * CFrame.Angles(0, 0, math.rad(12)), palette.accent, Enum.Material.Wood)
		end
		makePart(model, "ResearchOutpost", Vector3.new(58, 20, 42), CFrame.new(-62, 10, 62), palette.wall, Enum.Material.Metal)
		makePart(model, "CommunicationsDish", Vector3.new(4, 28, 4), CFrame.new(112, 14, -82), palette.accent, Enum.Material.Metal)
	elseif mapId == "ForgottenValley" then
		makePart(model, "FloodChannel", Vector3.new(360, 1, 34), CFrame.new(0, -0.8, 16), Color3.fromRGB(55, 116, 145), Enum.Material.Glass, 0.28)
		makePart(model, "EmergencyBridge", Vector3.new(92, 4, 16), CFrame.new(12, 3, 16), palette.accent, Enum.Material.Metal)
		makePart(model, "RelayTower", Vector3.new(12, 48, 12), CFrame.new(140, 24, -70), palette.wall, Enum.Material.Metal)
		makePart(model, "WaterControlStation", Vector3.new(48, 16, 30), CFrame.new(-105, 8, 70), palette.wall, Enum.Material.Concrete)
	elseif mapId == "RookeryFairgrounds" then
		local carousel = makePart(model, "CarouselPlatform", Vector3.new(54, 3, 54), CFrame.new(0, 2, 0), palette.accent, Enum.Material.Metal)
		carousel.Shape = Enum.PartType.Cylinder
		local canopy = makePart(model, "CarouselCanopy", Vector3.new(62, 3, 62), CFrame.new(0, 23, 0), palette.wall, Enum.Material.Fabric)
		canopy.Shape = Enum.PartType.Cylinder
		for index = 1, 4 do
			local angle = math.rad(index * 90)
			local x, z = math.cos(angle) * 48, math.sin(angle) * 48
			makePart(model, "MirrorPavilion_" .. index, Vector3.new(22, 18, 22), CFrame.new(x, 9, z), palette.wall, Enum.Material.Glass, 0.35)
			makePart(model, "MidwayBooth_" .. index, Vector3.new(24, 10, 16), CFrame.new(x * 1.7, 5, z * 1.7), palette.accent, Enum.Material.Wood)
		end
	elseif mapId == "AshglassFoundry" then
		for index = 1, 3 do
			local stack = makePart(model, "FurnaceStack_" .. index, Vector3.new(16, 54 + index * 8, 16), CFrame.new(-100 + index * 92, 30, -36), palette.wall, Enum.Material.Metal)
			stack.Shape = Enum.PartType.Cylinder
			makePart(model, "Conveyor_" .. index, Vector3.new(74, 4, 12), CFrame.new(-80 + index * 72, 7, 52), palette.accent, Enum.Material.Metal)
		end
		makePart(model, "CastingPit", Vector3.new(62, 2, 42), CFrame.new(35, 0, -82), Color3.fromRGB(210, 89, 42), Enum.Material.Neon, 0.45)
	elseif mapId == "CinderlineRidge" then
		for index = 1, 6 do
			local boulder = makePart(model, "RidgeBoulder_" .. index, Vector3.new(26, 14 + (index % 3) * 4, 24), CFrame.new(-150 + index * 52, 7, -55 + (index % 2) * 92), palette.wall, Enum.Material.Rock)
			boulder.Shape = Enum.PartType.Ball
		end
		makePart(model, "FirebreakNorth", Vector3.new(320, 1, 18), CFrame.new(0, 0.2, -92), Color3.fromRGB(111, 91, 67), Enum.Material.Ground)
		makePart(model, "RangerLookout", Vector3.new(18, 42, 18), CFrame.new(142, 21, 80), palette.accent, Enum.Material.Wood)
		makePart(model, "WaterTank", Vector3.new(22, 30, 22), CFrame.new(-120, 15, 70), palette.wall, Enum.Material.Metal)
	end
end

function MapGreyboxFactory.Build(mapId: string): (Model?, string?)
	if not RunService:IsStudio() then return nil, "StudioOnly" end
	local definition = MapCatalog.Get(mapId)
	local manifest = MapManifestCatalog.Get(mapId)
	if definition == nil or manifest == nil then return nil, "InvalidMap" end
	local palette = PALETTES[mapId]
	if palette == nil then return nil, "MissingPalette" end

	local model = Instance.new("Model")
	model.Name = definition.TemplateName
	model:SetAttribute("GreyboxOnly", true)
	model:SetAttribute("GreyboxRevision", 1)
	model:SetAttribute("MapId", mapId)
	model:SetAttribute("GreyboxRevision", 1)
	model:SetAttribute("ProductionArtApproved", false)

	makePart(model, "PlayableBase", Vector3.new(440, 4, 280), CFrame.new(0, -3, 0), palette.floor, Enum.Material.Ground)
	buildLandmarks(model, mapId, palette)
	buildIdentityGeometry(model, mapId, palette)

	local spawns = folder(model, "SurvivorSpawns")
	for index, spawnId in ipairs(manifest.SurvivorSpawnCandidates) do
		marker(spawns, spawnId, Vector3.new(-175 + (index - 1) * 26, 3, -105), Vector3.new(5, 1, 5), Color3.fromRGB(80, 220, 140))
	end

	local protected = folder(model, "ProtectedVolumes")
	for _, volumeId in ipairs(manifest.ProtectedVolumes) do
		local position = if string.find(volumeId, "FIRST_OBJECTIVE") then Vector3.new(-80, 5, -35) else Vector3.new(-175, 5, -105)
		local part = marker(protected, volumeId, position, Vector3.new(42, 14, 42), Color3.fromRGB(80, 160, 255))
		part.Transparency = 1
		part.CanQuery = true
	end

	local extraction = folder(model, "ExtractionMarkers")
	local extractionMarker = marker(extraction, manifest.ExtractionMarkerId, Vector3.new(175, 4, 92), Vector3.new(12, 2, 12), Color3.fromRGB(255, 220, 90))
	extractionMarker.CanQuery = true

	local objectives = folder(model, "ObjectiveDefinitions")
	for _, node in ipairs(manifest.RequiredObjectives) do
		local config = Instance.new("Configuration")
		config.Name = node.ObjectiveId
		config:SetAttribute("ObjectiveId", node.ObjectiveId)
		config:SetAttribute("Name", node.Name)
		config:SetAttribute("Description", "Server-validated objective interaction.")
		config:SetAttribute("ObjectiveType", node.ObjectiveType)
		config:SetAttribute("RequiredProgress", 1)
		config:SetAttribute("RequiredPlayers", 1)
		config:SetAttribute("Dependencies", table.concat(node.Dependencies, ","))
		config:SetAttribute("IsFinalEscape", node.ObjectiveType == "FinalEscape")
		config.Parent = objectives
	end

	local interactionMarkers = folder(model, "ObjectiveInteractionMarkers")
	for index, node in ipairs(manifest.RequiredObjectives) do
		local position = Vector3.new(-150 + (index - 1) * 60, 3, 35 + (index % 2) * 48)
		local station = marker(interactionMarkers, node.ObjectiveId, position, Vector3.new(7, 1, 7), Color3.fromRGB(95, 205, 170))
		station.CanQuery = true
		station:SetAttribute("ObjectiveId", node.ObjectiveId)
		station:SetAttribute("GreyboxOnly", true)
	end

	local resources = folder(model, "ResourceSpawns")
	for index, label in ipairs(REGION_LABELS[mapId]) do
		local node = marker(resources, "RESOURCE_NODE_" .. tostring(index), Vector3.new(-120 + index * 30, 2, 55), Vector3.new(3, 3, 3), palette.accent)
		node:SetAttribute("RegionIndex", index)
		node:SetAttribute("ResourceCatalogStatus", "Placeholder")
	end
	local shelters = folder(model, "ShelterZones")
	for index = 1, 2 do
		local zone = marker(shelters, "SHELTER_ZONE_" .. tostring(index), Vector3.new(20 + index * 45, 2, -90), Vector3.new(18, 1, 18), Color3.fromRGB(100, 190, 220))
		zone:SetAttribute("ShelterStatus", "GreyboxOnly")
	end

	if definition.ControllerMode == "EmbodiedHunter" then
		local threatMarkers = folder(model, "ThreatSpawnMarkers")
		local threatId = manifest.ThreatStartMarkerId
		marker(threatMarkers, threatId, Vector3.new(150, 4, -100), Vector3.new(6, 2, 6), Color3.fromRGB(220, 70, 70))
	else
		local anchorId = manifest.ControllerAnchorMarkerId
		marker(model, anchorId, Vector3.new(0, 35, 0), Vector3.new(5, 5, 5), Color3.fromRGB(190, 100, 255))
		local hazards = folder(model, manifest.HazardRegionFolder or "HazardRegions")
		for index, label in ipairs(REGION_LABELS[mapId]) do
			local region = marker(hazards, "HAZARD_REGION_" .. tostring(index), Vector3.new(-130 + index * 38, 5, 25), Vector3.new(52, 18, 48), palette.accent)
			region:SetAttribute("RegionIndex", index)
			region:SetAttribute("RegionLabel", label)
			region.Transparency = 1
			region.CanQuery = true
			region:SetAttribute("HazardEligible", true)
		end
	end

	return model, nil
end

function MapGreyboxFactory.EnsureTemplates(serverStorage: Instance): (boolean, string?)
	if not RunService:IsStudio() then return false, "StudioOnly" end
	if typeof(serverStorage) ~= "Instance" then return false, "InvalidServerStorage" end
	local root = serverStorage:FindFirstChild("RuinedSeasonMaps")
	if root == nil then
		root = Instance.new("Folder")
		root.Name = "RuinedSeasonMaps"
		root.Parent = serverStorage
	end
	if not root:IsA("Folder") then return false, "InvalidTemplateRoot" end
	for _, mapId in ipairs(MapCatalog.GetIds(true)) do
		local definition = MapCatalog.Get(mapId)
		local existing = root:FindFirstChild(definition.TemplateName)
		if existing ~= nil then
			if not existing:IsA("Model") then return false, "InvalidExistingMapTemplate" end
			if existing:GetAttribute("GreyboxOnly") == true then
				if existing:GetAttribute("GreyboxRevision") ~= 1 then
					existing:Destroy()
					existing = nil
				end
			elseif existing:GetAttribute("ProductionArtApproved") ~= true then
				return false, "MapTemplateApprovalMetadataMissing"
			end
		end
		if existing == nil then
			local template, reason = MapGreyboxFactory.Build(mapId)
			if template == nil then return false, reason end
			template.Parent = root
		end
	end
	return true, nil
end

return table.freeze(MapGreyboxFactory)
