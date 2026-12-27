--!strict
-- RUINED_SEASON | SoundscapeTransitionPolicy
-- Purpose: Coordinate the continuous map bed and sparse local ambience through authored states.
-- Execution side: Client presentation policy; an approved Audio Objects adapter consumes plans.
-- Dependencies: None. The caller supplies authoritative snapshots and monotonic time.
-- Status: Vault-side prototype; not integrated, tested, or runtime-verified.
-- Promotion blockers: Owner approval, current Audio Objects adapter review, asset rights/IDs,
-- map-state integration, mobile/mono listening, accessibility and performance review.
--
-- Model:
--   * One low-density 2D map bed establishes identity.
--   * A small capped set of approved 3D spot ambiences adds local texture.
--   * Phase/shelter transitions are eased, never hard-cut.
--   * Critical cues can temporarily lower ambience, never the reverse.
--   * This policy never reads positions, chooses emitter locations, or reveals hidden actors.

export type MapId = "ForgottenValley" | "HollowForest"
export type Phase = "Lobby" | "Exploration" | "Objective" | "Danger" | "Chase" | "Shelter" | "Extraction" | "Results"
export type ShelterState = "Inside" | "Outside" | "Unknown"

export type Snapshot = {
    mapId: MapId,
    phase: Phase,
    shelter: ShelterState?,
    criticalCueActive: boolean?,
}

export type MixTarget = {
    bed: number,
    spots: number,
    music: number,
    transitionSeconds: number,
    maxConcurrentSpots: number,
    profileId: string,
}

export type MixPlan = {
    bed: number,
    spots: number,
    music: number,
    transitionSeconds: number,
    maxConcurrentSpots: number,
    profileId: string,
    criticalDuck: number,
}

local Policy = {}

local PHASE_TARGETS: {[Phase]: {bed: number, spots: number, music: number}} = {
    Lobby =       {bed = 0.38, spots = 0.32, music = 0.34},
    Exploration = {bed = 0.56, spots = 0.52, music = 0.22},
    Objective =   {bed = 0.43, spots = 0.36, music = 0.16},
    Danger =      {bed = 0.28, spots = 0.18, music = 0.08},
    Chase =       {bed = 0.18, spots = 0.10, music = 0.10},
    Shelter =     {bed = 0.36, spots = 0.20, music = 0.24},
    Extraction =  {bed = 0.24, spots = 0.16, music = 0.18},
    Results =     {bed = 0.18, spots = 0.08, music = 0.38},
}

local MAP_PROFILES: {[MapId]: {id: string, maxSpots: number}} = {
    ForgottenValley = {id = "ForgottenValley.TwoLayerBed", maxSpots = 3},
    HollowForest = {id = "HollowForest.TwoLayerBed", maxSpots = 3},
}

local function clamp01(value: number): number
    return math.max(0, math.min(1, value))
end

local function finite(value: number): boolean
    return value == value and value > -math.huge and value < math.huge
end

local function shelterScale(snapshot: Snapshot): number
    if snapshot.phase == "Shelter" or snapshot.shelter == "Inside" then
        return 0.78
    end
    if snapshot.shelter == "Outside" then
        return 1
    end
    return 0.9
end

-- Returns a target only. The adapter owns interpolation and Audio Objects.
function Policy.GetTarget(snapshot: Snapshot): MixTarget?
    local map = MAP_PROFILES[snapshot.mapId]
    local phase = PHASE_TARGETS[snapshot.phase]
    if map == nil or phase == nil then
        return nil
    end

    local shelter = shelterScale(snapshot)
    return {
        bed = clamp01(phase.bed * shelter),
        spots = clamp01(phase.spots * shelter),
        music = clamp01(phase.music),
        transitionSeconds = snapshot.phase == "Chase" and 0.8 or 2.4,
        maxConcurrentSpots = map.maxSpots,
        profileId = map.id,
    }
end

-- A caller may blend current and target values over elapsed/transitionSeconds.
-- This helper is deterministic and deliberately owns no clock or tween.
function Policy.Interpolate(
    current: MixTarget,
    target: MixTarget,
    elapsedSeconds: number
): MixPlan?
    if not finite(elapsedSeconds) or elapsedSeconds < 0 then
        return nil
    end

    local duration = math.max(target.transitionSeconds, 0.05)
    local alpha = clamp01(elapsedSeconds / duration)
    -- Smoothstep avoids abrupt starts/stops while keeping the duration explicit.
    local eased = alpha * alpha * (3 - 2 * alpha)
    local function mix(a: number, b: number): number
        return a + (b - a) * eased
    end

    return {
        bed = clamp01(mix(current.bed, target.bed)),
        spots = clamp01(mix(current.spots, target.spots)),
        music = clamp01(mix(current.music, target.music)),
        transitionSeconds = target.transitionSeconds,
        maxConcurrentSpots = target.maxConcurrentSpots,
        profileId = target.profileId,
        criticalDuck = 1,
    }
end

-- Critical cues only reduce non-critical layers. This never changes cue priority
-- or cue loudness; the mixer must preserve the critical cue's authored level.
function Policy.ApplyCriticalDuck(plan: MixPlan, criticalCueActive: boolean): MixPlan
    local result = table.clone(plan)
    if criticalCueActive then
        result.bed = clamp01(result.bed * 0.58)
        result.spots = clamp01(result.spots * 0.35)
        result.music = clamp01(result.music * 0.42)
        result.criticalDuck = 0.58
    end
    return result
end

-- Spot ambience is intentionally sparse. The caller supplies already-approved
-- candidates; this function does not discover world objects or inspect positions.
function Policy.LimitSpotCandidates(candidateIds: {string}, maxConcurrent: number): {string}
    local result = {}
    local limit = math.max(0, math.min(3, math.floor(maxConcurrent)))
    local seen: {[string]: boolean} = {}

    for _, id in ipairs(candidateIds) do
        if #result >= limit then
            break
        end
        if id ~= "" and not seen[id] then
            seen[id] = true
            table.insert(result, id)
        end
    end
    return result
end

function Policy.Validate(): {string}
    local issues = {}
    for phase, target in pairs(PHASE_TARGETS) do
        for key, value in pairs(target) do
            if not finite(value) or value < 0 or value > 1 then
                table.insert(issues, phase .. "." .. key .. " must be in 0..1")
            end
        end
    end
    for mapId, profile in pairs(MAP_PROFILES) do
        if profile.id == "" then
            table.insert(issues, mapId .. ": profile id is empty")
        end
        if profile.maxSpots < 0 or profile.maxSpots > 3 then
            table.insert(issues, mapId .. ": maxSpots must be in 0..3")
        end
    end
    table.sort(issues)
    return issues
end

return Policy
