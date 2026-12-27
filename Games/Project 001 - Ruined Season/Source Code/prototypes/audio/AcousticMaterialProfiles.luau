--!strict
-- RUINED_SEASON acoustic material profiles
-- Pure data/parameter resolution for surface-aware footsteps and world impacts.
-- This module does not create, load, synthesize, or play audio.
-- Keep material identity perceptible without turning sound into unfair wall tracking.

export type SurfaceKind = "Hard" | "Soft" | "Hollow" | "Wet" | "Loose" | "Metal"
export type EventKind = "Footstep" | "Landing" | "Impact" | "Drag"
export type Profile = {
    family: string,
    surface: SurfaceKind,
    transient: number,
    body: number,
    resonance: number,
    decay: number,
    highFrequency: number,
    variation: number,
    stepIntervalScale: number,
    maxAudibleDistance: number,
    description: string,
}

type Override = {
    transient: number?,
    body: number?,
    resonance: number?,
    decay: number?,
    highFrequency: number?,
    variation: number?,
    stepIntervalScale: number?,
    maxAudibleDistance: number?,
}

local Profiles = {}

Profiles.Version = 1

local DEFAULT: Profile = {
    family = "Generic",
    surface = "Hard",
    transient = 0.55,
    body = 0.45,
    resonance = 0.2,
    decay = 0.28,
    highFrequency = 0.45,
    variation = 0.08,
    stepIntervalScale = 1,
    maxAudibleDistance = 48,
    description = "Neutral dry surface; use only when no authored material profile exists.",
}

-- Values are relative design controls, not measured physical acoustics.
-- Distances are conservative gameplay caps and must still pass the server's
-- approved hearing/occlusion policy before a spatial cue is emitted.
Profiles.ByMaterial = {
    Wood = {
        family = "Wood", surface = "Hollow", transient = 0.62, body = 0.58,
        resonance = 0.34, decay = 0.38, highFrequency = 0.48, variation = 0.12,
        stepIntervalScale = 1, maxAudibleDistance = 42,
        description = "Warm plank contact with a restrained hollow knock.",
    },
    Stone = {
        family = "Stone", surface = "Hard", transient = 0.78, body = 0.38,
        resonance = 0.16, decay = 0.22, highFrequency = 0.58, variation = 0.07,
        stepIntervalScale = 1, maxAudibleDistance = 50,
        description = "Dry, crisp contact; preserve the initial transient.",
    },
    Concrete = {
        family = "Concrete", surface = "Hard", transient = 0.72, body = 0.48,
        resonance = 0.1, decay = 0.24, highFrequency = 0.42, variation = 0.06,
        stepIntervalScale = 1, maxAudibleDistance = 48,
        description = "Dense muted strike with little ringing.",
    },
    Metal = {
        family = "Metal", surface = "Metal", transient = 0.82, body = 0.34,
        resonance = 0.68, decay = 0.58, highFrequency = 0.62, variation = 0.1,
        stepIntervalScale = 1, maxAudibleDistance = 46,
        description = "Bright contact and short controlled metallic tail.",
    },
    Gravel = {
        family = "Gravel", surface = "Loose", transient = 0.48, body = 0.36,
        resonance = 0.04, decay = 0.18, highFrequency = 0.72, variation = 0.2,
        stepIntervalScale = 1.04, maxAudibleDistance = 34,
        description = "Small scattered grit with randomized fine detail.",
    },
    Dirt = {
        family = "Dirt", surface = "Soft", transient = 0.32, body = 0.42,
        resonance = 0.02, decay = 0.16, highFrequency = 0.28, variation = 0.13,
        stepIntervalScale = 1.02, maxAudibleDistance = 30,
        description = "Soft compacted contact with little top-end energy.",
    },
    Grass = {
        family = "Grass", surface = "Soft", transient = 0.24, body = 0.28,
        resonance = 0, decay = 0.14, highFrequency = 0.38, variation = 0.18,
        stepIntervalScale = 1.03, maxAudibleDistance = 26,
        description = "Quiet foliage brush layered over a subdued footfall.",
    },
    Mud = {
        family = "Mud", surface = "Wet", transient = 0.22, body = 0.54,
        resonance = 0.02, decay = 0.3, highFrequency = 0.18, variation = 0.16,
        stepIntervalScale = 1.08, maxAudibleDistance = 28,
        description = "Low suction-like movement without exaggerated cartoon effects.",
    },
    ShallowWater = {
        family = "Water", surface = "Wet", transient = 0.36, body = 0.3,
        resonance = 0.04, decay = 0.36, highFrequency = 0.66, variation = 0.22,
        stepIntervalScale = 1.06, maxAudibleDistance = 32,
        description = "Brief splash with a fast, soft ripple tail.",
    },
    Glass = {
        family = "Glass", surface = "Hard", transient = 0.76, body = 0.22,
        resonance = 0.42, decay = 0.34, highFrequency = 0.78, variation = 0.09,
        stepIntervalScale = 1, maxAudibleDistance = 38,
        description = "Thin brittle tick; never imply breakage unless breakage occurred.",
    },
    Fabric = {
        family = "Fabric", surface = "Soft", transient = 0.18, body = 0.2,
        resonance = 0, decay = 0.12, highFrequency = 0.24, variation = 0.1,
        stepIntervalScale = 1, maxAudibleDistance = 22,
        description = "Close soft rustle for rugs, cloth, and padded surfaces.",
    },
} :: {[string]: Profile}

local EVENT_SCALE: {[EventKind]: {transient: number, body: number, resonance: number, decay: number, distance: number}} = {
    Footstep = {transient = 1, body = 1, resonance = 0.7, decay = 0.85, distance = 1},
    Landing = {transient = 1.22, body = 1.35, resonance = 0.9, decay = 1.15, distance = 1.12},
    Impact = {transient = 1.3, body = 1.5, resonance = 1.15, decay = 1.2, distance = 1.18},
    Drag = {transient = 0.62, body = 0.92, resonance = 0.55, decay = 1.3, distance = 0.82},
}

local function clamp01(value: number): number
    return math.clamp(value, 0, 1)
end

local function finite(value: number): boolean
    return value == value and value > -math.huge and value < math.huge
end

local function applyOverride(profile: Profile, override: Override?): Profile
    local result = table.clone(profile)
    if not override then return result end

    for _, key in ipairs({
        "transient", "body", "resonance", "decay",
        "highFrequency", "variation",
    }) do
        local value = (override :: any)[key]
        if type(value) == "number" and finite(value) then
            (result :: any)[key] = clamp01(value)
        end
    end

    if type(override.stepIntervalScale) == "number" and finite(override.stepIntervalScale) then
        result.stepIntervalScale = math.clamp(override.stepIntervalScale, 0.75, 1.5)
    end
    if type(override.maxAudibleDistance) == "number" and finite(override.maxAudibleDistance) then
        result.maxAudibleDistance = math.clamp(override.maxAudibleDistance, 0, 100)
    end
    return result
end

function Profiles.Get(materialName: string, override: Override?): Profile
    local source = Profiles.ByMaterial[materialName] or DEFAULT
    return applyOverride(source, override)
end

function Profiles.Resolve(materialName: string, eventKind: EventKind, override: Override?): Profile
    local profile = Profiles.Get(materialName, override)
    local scale = EVENT_SCALE[eventKind] or EVENT_SCALE.Footstep

    profile.transient = clamp01(profile.transient * scale.transient)
    profile.body = clamp01(profile.body * scale.body)
    profile.resonance = clamp01(profile.resonance * scale.resonance)
    profile.decay = clamp01(profile.decay * scale.decay)
    profile.maxAudibleDistance = math.clamp(profile.maxAudibleDistance * scale.distance, 0, 100)

    -- Keep all movement families below critical gameplay cue prominence.
    if eventKind == "Footstep" or eventKind == "Drag" then
        profile.transient = math.min(profile.transient, 0.82)
        profile.body = math.min(profile.body, 0.72)
    end
    return profile
end

function Profiles.GetMaterialNames(): {string}
    local names = {}
    for name in pairs(Profiles.ByMaterial) do
        table.insert(names, name)
    end
    table.sort(names)
    return names
end

function Profiles.Validate(): (boolean, {string})
    local errors = {}
    for name, profile in pairs(Profiles.ByMaterial) do
        for _, key in ipairs({
            "transient", "body", "resonance", "decay",
            "highFrequency", "variation",
        }) do
            local value = (profile :: any)[key]
            if type(value) ~= "number" or not finite(value) or value < 0 or value > 1 then
                table.insert(errors, name .. "." .. key .. " must be between 0 and 1")
            end
        end
        if profile.maxAudibleDistance < 0 or profile.maxAudibleDistance > 100 then
            table.insert(errors, name .. ".maxAudibleDistance must be between 0 and 100")
        end
    end
    table.sort(errors)
    return #errors == 0, errors
end

return Profiles
