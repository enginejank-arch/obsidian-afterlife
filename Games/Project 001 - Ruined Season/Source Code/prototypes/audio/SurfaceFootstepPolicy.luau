--!strict
-- RUINED_SEASON | SurfaceFootstepPolicy
-- Resolves a perceived movement surface to an existing manifest cue and restrained
-- playback modifiers. Pure policy: no Roblox instances, raycasts, or playback.
-- The caller must supply a surface already legitimately observed by its movement
-- controller. This module must never determine detection, visibility, or actor location.
-- Status: vault-side prototype; not integrated, tested, or runtime-verified.
--
-- Current defaults intentionally use only cue IDs already present in SoundscapeManifest.
-- Add new surface cue IDs only after matching assets are approved and added to the manifest.

export type MovementState = "Walk" | "Run" | "Crouch"
export type SurfaceKey = "Wood" | "Stone" | "Foliage"

export type FootstepRequest = {
    material: string,
    movement: MovementState,
    wet: boolean?,
    loadScale: number?,
}

export type FootstepDecision = {
    cueId: string,
    volumeScale: number,
    playbackSpeedScale: number,
    surface: SurfaceKey,
}

local SURFACES: {[string]: SurfaceKey} = {
    Wood = "Wood",
    WoodPlanks = "Wood",
    WoodenFloor = "Wood",
    Stone = "Stone",
    Concrete = "Stone",
    Rock = "Stone",
    Slate = "Stone",
    Ground = "Foliage",
    Grass = "Foliage",
    LeafyGrass = "Foliage",
    Leaves = "Foliage",
    Mud = "Foliage",
    Sand = "Foliage",
}

local CUES: {[SurfaceKey]: string} = {
    Wood = "Character.Footstep.Wood",
    Stone = "Character.Footstep.Stone",
    Foliage = "Character.Footstep.Foliage",
}

local MOVEMENT: {[MovementState]: {volume: number, speed: number}} = {
    Walk = {volume = 1.0, speed = 1.0},
    Run = {volume = 1.12, speed = 1.10},
    Crouch = {volume = 0.62, speed = 0.88},
}

local Policy = {}

local function clamp(value: number, low: number, high: number): number
    return math.max(low, math.min(high, value))
end

local function finite(value: number): boolean
    return value == value and value > -math.huge and value < math.huge
end

function Policy.Resolve(request: FootstepRequest): FootstepDecision?
    local surface = SURFACES[request.material]
    if not surface then
        return nil
    end

    local movement = MOVEMENT[request.movement]
    if not movement then
        return nil
    end

    local loadScale = request.loadScale or 1
    if not finite(loadScale) then
        loadScale = 1
    end

    local wetScale = request.wet == true and 0.94 or 1
    local surfaceVolume = surface == "Foliage" and 0.92 or 1

    return {
        cueId = CUES[surface],
        volumeScale = clamp(movement.volume * wetScale * surfaceVolume * loadScale, 0.25, 1.25),
        playbackSpeedScale = clamp(movement.speed, 0.82, 1.18),
        surface = surface,
    }
end

function Policy.GetSupportedMaterials(): {string}
    local result = {}
    for material in pairs(SURFACES) do
        table.insert(result, material)
    end
    table.sort(result)
    return result
end

function Policy.Validate(): {string}
    local issues = {}
    for material, surface in pairs(SURFACES) do
        if CUES[surface] == nil then
            table.insert(issues, material .. ": no manifest cue for " .. surface)
        end
    end
    table.sort(issues)
    return issues
end

return Policy
