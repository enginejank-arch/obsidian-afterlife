--!strict
-- RUINED_SEASON | AudioMixPolicy
-- Pure mix-resolution policy for the client audio layer.
-- This module contains no Roblox instances and performs no playback.
--
-- Design goals:
--   * Protect attack telegraphs, detection, hazard, and escape-state cues.
--   * Preserve footstep/detail intelligibility on small speakers and mono output.
--   * Reduce competing layers during chase/objective moments without hard muting.
--   * Keep accessibility caption/visual channels independent of volume preferences.
--
-- Integration: resolve a profile + gameplay state, then tween the returned bus gains
-- in the audio controller. Do not call this every frame; resolve on state changes.

export type BusName = "Master" | "Music" | "Ambience" | "WorldSFX" | "Character" | "Threat" | "Critical" | "UI"
export type DeviceProfile = "Headphones" | "Speakers" | "Mobile" | "Mono"
export type Intensity = "Calm" | "Tension" | "Chase" | "Critical"

export type MixState = {
    intensity: Intensity?,
    indoors: boolean?,
    objectiveActive: boolean?,
    safeRoom: boolean?,
    voiceActive: boolean?,
    userScale: {[string]: number}?,
}

type Gains = {[string]: number}

local BASE: Gains = {
    Master = 1.0,
    Music = 0.48,
    Ambience = 0.52,
    WorldSFX = 0.82,
    Character = 0.88,
    Threat = 0.68,
    Critical = 1.0,
    UI = 0.82,
}

local DEVICE: {[string]: Gains} = {
    Headphones = {
        Music = 0.92, Ambience = 1.0, WorldSFX = 1.0,
        Character = 1.0, Threat = 0.92, Critical = 1.0, UI = 0.92,
    },
    Speakers = {
        Music = 0.82, Ambience = 0.72, WorldSFX = 1.0,
        Character = 1.0, Threat = 0.84, Critical = 1.0, UI = 1.0,
    },
    Mobile = {
        Music = 0.70, Ambience = 0.58, WorldSFX = 1.0,
        Character = 1.0, Threat = 0.88, Critical = 1.0, UI = 1.0,
    },
    Mono = {
        Music = 0.62, Ambience = 0.48, WorldSFX = 1.0,
        Character = 1.0, Threat = 0.82, Critical = 1.0, UI = 1.0,
    },
}

local INTENSITY: {[string]: Gains} = {
    Calm = {},
    Tension = {
        Music = 0.82, Ambience = 0.86, Threat = 1.06,
    },
    Chase = {
        Music = 0.62, Ambience = 0.58, WorldSFX = 0.94,
        Character = 1.08, Threat = 1.12,
    },
    Critical = {
        Music = 0.42, Ambience = 0.42, WorldSFX = 0.90,
        Character = 1.06, Threat = 0.92,
    },
}

local POLICY = {
    MinimumGain = 0,
    MaximumGain = 1,
    CriticalFloor = 0.92,
    UIIndependentOfWorldDucking = true,
    PreserveCaptionsAtZeroVolume = true,
}

local MixPolicy = {}

local function clamp(value: number, low: number, high: number): number
    return math.max(low, math.min(high, value))
end

local function multiplyInto(target: Gains, source: Gains?)
    if not source then
        return
    end
    for bus, multiplier in pairs(source) do
        if target[bus] ~= nil then
            target[bus] *= multiplier
        end
    end
end

function MixPolicy.Resolve(profile: DeviceProfile?, state: MixState?): Gains
    local selectedProfile = profile or "Speakers"
    local currentState = state or {}
    local gains: Gains = table.clone(BASE)

    multiplyInto(gains, DEVICE[selectedProfile] or DEVICE.Speakers)
    multiplyInto(gains, INTENSITY[currentState.intensity or "Calm"])

    if currentState.indoors then
        gains.Ambience *= 0.78
        gains.WorldSFX *= 0.94
    end

    if currentState.objectiveActive then
        gains.Music *= 0.82
        gains.Ambience *= 0.88
        gains.Character *= 1.04
    end

    if currentState.safeRoom then
        gains.Threat *= 0.35
        gains.Music *= 0.92
        gains.Ambience *= 0.86
    end

    if currentState.voiceActive then
        -- Voice/chat is intentionally not a managed bus here. Make space without
        -- suppressing critical cues or UI confirmations.
        gains.Music *= 0.68
        gains.Ambience *= 0.72
        gains.WorldSFX *= 0.88
    end

    local userScale = currentState.userScale
    if userScale then
        for bus, scale in pairs(userScale) do
            if gains[bus] ~= nil and type(scale) == "number" then
                gains[bus] *= clamp(scale, 0, 1)
            end
        end
    end

    -- Critical and UI are deliberately protected from state-based ducking.
    gains.Critical = math.max(gains.Critical, POLICY.CriticalFloor)
    if POLICY.UIIndependentOfWorldDucking then
        gains.UI = math.max(gains.UI, BASE.UI * (DEVICE[selectedProfile] or DEVICE.Speakers).UI)
    end

    for bus, value in pairs(gains) do
        gains[bus] = clamp(value, POLICY.MinimumGain, POLICY.MaximumGain)
    end

    return gains
end

function MixPolicy.GetBase(): Gains
    return table.clone(BASE)
end

function MixPolicy.GetDeviceProfiles(): {string}
    return { "Headphones", "Speakers", "Mobile", "Mono" }
end

function MixPolicy.GetPolicy()
    return table.clone(POLICY)
end

function MixPolicy.Validate(): {string}
    local issues = {}
    for profileName, profile in pairs(DEVICE) do
        for bus, multiplier in pairs(profile) do
            if BASE[bus] == nil then
                table.insert(issues, profileName .. ": unknown bus " .. bus)
            end
            if multiplier < 0 or multiplier > 1.5 then
                table.insert(issues, profileName .. "/" .. bus .. ": multiplier outside 0..1.5")
            end
        end
    end
    for intensityName, modifiers in pairs(INTENSITY) do
        for bus, multiplier in pairs(modifiers) do
            if BASE[bus] == nil then
                table.insert(issues, intensityName .. ": unknown bus " .. bus)
            end
            if multiplier < 0 or multiplier > 1.5 then
                table.insert(issues, intensityName .. "/" .. bus .. ": multiplier outside 0..1.5")
            end
        end
    end
    table.sort(issues)
    return issues
end

return MixPolicy
