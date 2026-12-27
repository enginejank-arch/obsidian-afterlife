--!strict
-- RUINED_SEASON | ShelterAcousticBlend
-- Pure policy for easing between exposed exterior ambience and a calmer shelter bed.
-- The runtime adapter owns actual sounds, filters, and tweening.
-- Critical cues, UI, gameplay feedback, and character/footstep detail are never attenuated here.
-- Feed only an authoritative shelter occupancy state; do not infer gameplay state from audio.
-- Status: vault-side prototype; not integrated, tested, or runtime-verified.

export type Blend = {
    exteriorBedGain: number,
    shelterBedGain: number,
    exteriorHighCutHz: number,
    exteriorLowPassEnabled: boolean,
    ambienceBusGain: number,
    musicBusGain: number,
    protectedGameplayGain: number,
    transitionSeconds: number,
}

local Policy = {}

local OUTSIDE = {
    exterior = 1.0,
    shelter = 0.0,
    highCut = 18000,
    ambience = 1.0,
    music = 1.0,
}

local INSIDE = {
    exterior = 0.24,
    shelter = 0.72,
    highCut = 7600,
    ambience = 0.78,
    music = 0.92,
}

local function clamp01(value: number): number
    return math.max(0, math.min(1, value))
end

local function smoothstep(value: number): number
    local t = clamp01(value)
    return t * t * (3 - 2 * t)
end

function Policy.Resolve(shelterBlend: number, transitionSeconds: number?): Blend
    local t = smoothstep(shelterBlend)
    local function lerp(a: number, b: number): number
        return a + (b - a) * t
    end

    local duration = transitionSeconds or 1.35
    if duration ~= duration or duration == math.huge or duration == -math.huge then
        duration = 1.35
    end

    return {
        exteriorBedGain = lerp(OUTSIDE.exterior, INSIDE.exterior),
        shelterBedGain = lerp(OUTSIDE.shelter, INSIDE.shelter),
        exteriorHighCutHz = lerp(OUTSIDE.highCut, INSIDE.highCut),
        exteriorLowPassEnabled = t > 0.001,
        ambienceBusGain = lerp(OUTSIDE.ambience, INSIDE.ambience),
        musicBusGain = lerp(OUTSIDE.music, INSIDE.music),
        -- Keep the gameplay channel untouched. Critical/UI buses are not represented
        -- in this blend at all, preventing accidental attenuation by the adapter.
        protectedGameplayGain = 1.0,
        transitionSeconds = math.max(0, math.min(duration, 5)),
    }
end

function Policy.GetEndpoints(): {Outside: Blend, Inside: Blend}
    return {
        Outside = Policy.Resolve(0, 0),
        Inside = Policy.Resolve(1, 0),
    }
end

return Policy
