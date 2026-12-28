--!strict
-- RUINED SEASON | Agent 06 visual and landmark prototype safety validator
-- Run manually from Roblox Studio Command Bar after both prototype builders.
-- Read-only: never edits, repairs, deletes, or promotes instances.
-- A pass proves prototype isolation only, not art quality, performance, traversal or readiness.

local RunService = game:GetService("RunService")
assert(RunService:IsStudio(), "VisualPassValidatorStudioOnly")

local EXPECTED_MAP_IDS = {
    HollowForest = true,
    RookeryFairgrounds = true,
    AshglassFoundry = true,
    ForgottenValley = true,
    CinderlineRidge = true,
}
local root = workspace:FindFirstChild("AfterlifeGreyboxMaps")
assert(root ~= nil and root:IsA("Folder"), "FiveMapGreyboxRootMissing")

local function fail(message: string)
    error("[RuinedSeasonVisualPassValidator] " .. message, 2)
end

local function containsForbiddenName(name: string): boolean
    local upper = string.upper(name)
    local semanticTokens = {
        "SPAWN", "OBJECTIVE", "EXTRACTION", "RESOURCE", "SHELTER",
        "HAZARD", "THREAT", "CONTROLLER", "INTERACTION",
    }
    local gameplayIdentifiers = {
        "MARKER", "VOLUME", "ZONE", "TRIGGER", "ANCHOR", "NODE",
        "TARGET", "POINT", "PICKUP", "SPAWN", "INTERACTABLE", "INTERACTION",
        "PROMPT", "BOUNDARY", "ROUTE", "EXIT", "CHECKPOINT", "GATE",
    }
    for _, token in ipairs(semanticTokens) do
        if upper == token then
            return true
        end
        if string.find(upper, token, 1, true) then
            for _, identifier in ipairs(gameplayIdentifiers) do
                if string.find(upper, identifier, 1, true) then
                    return true
                end
            end
        end
    end
    return false
end

assert(containsForbiddenName("ThreatSpawnMarker"), "GameplayNameClassifierMissedThreatSpawn")
assert(containsForbiddenName("ObjectiveNode"), "GameplayNameClassifierMissedObjectiveNode")
assert(containsForbiddenName("HazardBoundary"), "GameplayNameClassifierMissedHazardBoundary")
assert(containsForbiddenName("InteractionPrompt"), "GameplayNameClassifierMissedInteractionPrompt")
assert(not containsForbiddenName("CampgroundShelterSign"), "GameplayNameClassifierRejectedDescriptiveSignage")

local totalParts, totalLights, totalGui, totalTransparentParts, totalDescendants = 0, 0, 0, 0, 0
local seenMaps: {[string]: boolean} = {}

local function validatePrototypeFolder(mapModel: Model, mapId: string, folderName: string): number
    local candidate = mapModel:FindFirstChild(folderName)
    if candidate == nil or not candidate:IsA("Folder") then
        fail("PrototypeFolderMissing:" .. mapId .. "/" .. folderName)
    end
    local folder = candidate :: Folder
    if folder:GetAttribute("PrototypeOnly") ~= true then
        fail("PrototypeFlagMissing:" .. mapId .. "/" .. folderName)
    end
    if folder:GetAttribute("RuntimeReady") ~= false then
        fail("RuntimeReadyMustRemainFalse:" .. mapId .. "/" .. folderName)
    end

    local partCount = 0
    for _, instance in ipairs(folder:GetDescendants()) do
        totalDescendants += 1
        if instance:IsA("BasePart") and containsForbiddenName(instance.Name) then
            fail("GameplayLikePartName:" .. mapId .. "/" .. instance:GetFullName())
        end
        if instance:IsA("Script") or instance:IsA("LocalScript") or instance:IsA("ModuleScript") then
            fail("ExecutableCodeInPrototype:" .. mapId .. "/" .. instance:GetFullName())
        elseif instance:IsA("ProximityPrompt") or instance:IsA("ClickDetector") then
            fail("InteractiveInstanceInPrototype:" .. mapId .. "/" .. instance:GetFullName())
        elseif instance:IsA("Sound") then
            fail("AudioInstanceInPrototype:" .. mapId .. "/" .. instance:GetFullName())
        elseif instance:IsA("Humanoid") or instance:IsA("AnimationController") or instance:IsA("Animator") then
            fail("CharacterRuntimeControllerInPrototype:" .. mapId .. "/" .. instance:GetFullName())
        elseif instance:IsA("Model") and folderName ~= "VisualPass_PrototypeOnly" then
            local modelId = instance:GetAttribute("ModelId")
            if type(modelId) ~= "string" or modelId == "" then
                fail("PrototypeModelIdMissing:" .. mapId .. "/" .. instance:GetFullName())
            end
        elseif instance:IsA("BasePart") then
            partCount += 1
            totalParts += 1
            if not instance.Anchored then
                fail("DecorativePartMustBeAnchored:" .. mapId .. "/" .. instance:GetFullName())
            end
            if instance:GetAttribute("PrototypeOnly") ~= true then
                fail("PartMissingPrototypeFlag:" .. mapId .. "/" .. instance:GetFullName())
            end
            if instance.CanCollide or instance.CanTouch or instance.CanQuery then
                fail("DecorativePartHasGameplayPhysicsOrQuery:" .. mapId .. "/" .. instance:GetFullName())
            end
            if instance.Transparency > 0 then
                totalTransparentParts += 1
            end
        elseif instance:IsA("PointLight") or instance:IsA("SpotLight") or instance:IsA("SurfaceLight") then
            totalLights += 1
            if instance.Shadows then
                fail("PrototypeLightShadowsMustBeDisabled:" .. mapId .. "/" .. instance:GetFullName())
            end
        elseif instance:IsA("SurfaceGui") or instance:IsA("BillboardGui") then
            totalGui += 1
        end
    end
    if partCount == 0 then
        fail("PrototypeFolderContainsNoParts:" .. mapId .. "/" .. folderName)
    end
    return partCount
end

for _, mapModel in ipairs(root:GetChildren()) do
    if not mapModel:IsA("Model") then
        fail("UnexpectedNonModelRootChild:" .. mapModel.Name)
    end
    local mapId = mapModel:GetAttribute("MapId")
    if typeof(mapId) ~= "string" or not EXPECTED_MAP_IDS[mapId] then
        fail("UnexpectedMapModel:" .. mapModel.Name)
    end
    if seenMaps[mapId] then
        fail("DuplicateMapId:" .. mapId)
    end
    seenMaps[mapId] = true
    if mapModel:GetAttribute("RuntimeReady") ~= false then
        fail("MapRuntimeReadyMustRemainFalse:" .. mapId)
    end
    if mapModel:GetAttribute("VisualPassStatus") ~= "PrototypeOnly" then
        fail("VisualPassStatusMismatch:" .. mapId)
    end
    if mapModel:GetAttribute("LandmarkPassStatus") ~= "PrototypeOnly" then
        fail("LandmarkPassStatusMismatch:" .. mapId)
    end
    if mapModel:GetAttribute("ThreatPresentationStatus") ~= "PrototypeOnly" then
        fail("ThreatPresentationStatusMismatch:" .. mapId)
    end
    local visualParts = validatePrototypeFolder(mapModel, mapId, "VisualPass_PrototypeOnly")
    local landmarkParts = validatePrototypeFolder(mapModel, mapId, "LandmarkPass_PrototypeOnly")
    local presentationParts = validatePrototypeFolder(mapModel, mapId, "ThreatPresentation_PrototypeOnly")
    print(string.format(
        "[RuinedSeasonVisualPassValidator] %s: %d visual-pass parts; %d landmark parts; %d presentation parts; prototype-only.",
        mapId, visualParts, landmarkParts, presentationParts
    ))
end

local mapCount = 0
for mapId in pairs(EXPECTED_MAP_IDS) do
    if not seenMaps[mapId] then
        fail("RequiredMapMissing:" .. mapId)
    end
    mapCount += 1
end
if #root:GetChildren() ~= mapCount then
    fail("UnexpectedRootChildCount")
end

print(string.format(
    "[RuinedSeasonVisualPassValidator] PASS: %d maps, %d parts, %d lights, %d GUIs, %d transparent parts, %d descendants.",
    mapCount, totalParts, totalLights, totalGui, totalTransparentParts, totalDescendants
))
print("[RuinedSeasonVisualPassValidator] Prototype-isolation evidence only; no map is RuntimeReady.")
