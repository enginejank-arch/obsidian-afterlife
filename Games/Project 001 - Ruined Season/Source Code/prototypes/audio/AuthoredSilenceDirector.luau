--!strict
-- RUINED_SEASON | AuthoredSilenceDirector
-- Purpose: create intentional, reversible ambience dropouts for meaningful state changes.
-- Intended execution side: client presentation adapter, driven only by server-confirmed state.
-- Dependencies: monotonic clock supplied by caller; no Roblox instances are created here.
-- Authority boundary: never infers threat location, distance, visibility, or hidden actor state.
-- Status: vault-side prototype; not integrated, tested, or runtime-verified.
-- Promotion blockers: owner approval, listening tests, accessibility parity, runtime adapter review.
--
-- Design intent:
--   * Silence is a composed layer, not an audio failure.
--   * Critical/gameplay cues are never attenuated by this module.
--   * Only named, authoritative moments may request an ambience envelope.
--   * Repeated requests refresh the same moment instead of stacking envelopes.

export type MomentKey = "ThreatStateShift" | "PowerGridFailure" | "ExtractionTransition"

export type MomentDefinition = {
    targetGain: number,
    fadeInSeconds: number,
    holdSeconds: number,
    fadeOutSeconds: number,
    priority: number,
}

export type Snapshot = {
    ambienceGain: number,
    activeMoment: MomentKey?,
    remainingHold: number,
    transitioning: boolean,
}

type ActiveMoment = {
    key: MomentKey,
    startedAt: number,
    definition: MomentDefinition,
}

local DEFINITIONS: {[MomentKey]: MomentDefinition} = {
    -- A short perceptual gap marks a confirmed threat-state change.
    -- It conveys state change only, never a directional or distance hint.
    ThreatStateShift = {
        targetGain = 0.22,
        fadeInSeconds = 0.18,
        holdSeconds = 0.55,
        fadeOutSeconds = 2.4,
        priority = 3,
    },

    -- Power failure removes electrical ambience before the emergency bed settles in.
    PowerGridFailure = {
        targetGain = 0.12,
        fadeInSeconds = 0.12,
        holdSeconds = 0.9,
        fadeOutSeconds = 3.2,
        priority = 4,
    },

    -- Extraction changes the emotional frame without masking critical signals.
    ExtractionTransition = {
        targetGain = 0.38,
        fadeInSeconds = 0.45,
        holdSeconds = 0.35,
        fadeOutSeconds = 2.8,
        priority = 2,
    },
}

local Director = {}
Director.__index = Director

export type DirectorType = typeof(setmetatable({} :: {
    _active: ActiveMoment?,
    _gain: number,
    _destroyed: boolean,
}, Director))

local function finite(value: number): boolean
    return value == value and value > -math.huge and value < math.huge
end

local function clamp01(value: number): number
    return math.clamp(value, 0, 1)
end

local function smoothstep(value: number): number
    local x = clamp01(value)
    return x * x * (3 - 2 * x)
end

local function envelope(definition: MomentDefinition, elapsed: number): number
    local fadeIn = math.max(0.001, definition.fadeInSeconds)
    local holdEnd = fadeIn + math.max(0, definition.holdSeconds)
    local fadeOut = math.max(0.001, definition.fadeOutSeconds)

    if elapsed <= fadeIn then
        return 1 + (definition.targetGain - 1) * smoothstep(elapsed / fadeIn)
    end
    if elapsed <= holdEnd then
        return definition.targetGain
    end
    if elapsed <= holdEnd + fadeOut then
        local alpha = smoothstep((elapsed - holdEnd) / fadeOut)
        return definition.targetGain + (1 - definition.targetGain) * alpha
    end
    return 1
end

function Director.new(): DirectorType
    return setmetatable({
        _active = nil,
        _gain = 1,
        _destroyed = false,
    }, Director)
end

-- Call only after the authoritative gameplay snapshot confirms the named transition.
-- A repeated request for the same moment refreshes it; lower-priority requests cannot
-- interrupt a stronger active moment.
function Director.BeginMoment(self: DirectorType, key: MomentKey, now: number): (boolean, string?)
    if self._destroyed then return false, "Destroyed" end
    if type(key) ~= "string" or DEFINITIONS[key] == nil then
        return false, "UnknownMoment"
    end
    if not finite(now) then return false, "InvalidClock" end

    local definition = DEFINITIONS[key]
    local active = self._active
    if active and active.key ~= key and active.definition.priority > definition.priority then
        return false, "HigherPriorityMomentActive"
    end

    self._active = {
        key = key,
        startedAt = now,
        definition = definition,
    }
    return true, nil
end

-- Returns an ambience-only gain. The caller must keep Critical and Gameplay buses
-- outside this control path. Pass a monotonic timestamp in seconds.
function Director.Update(self: DirectorType, now: number): Snapshot
    if self._destroyed or not finite(now) then
        return {
            ambienceGain = self._gain,
            activeMoment = nil,
            remainingHold = 0,
            transitioning = false,
        }
    end

    local active = self._active
    if not active then
        self._gain = 1
        return {
            ambienceGain = 1,
            activeMoment = nil,
            remainingHold = 0,
            transitioning = false,
        }
    end

    local elapsed = math.max(0, now - active.startedAt)
    local fadeIn = math.max(0.001, active.definition.fadeInSeconds)
    local holdEnd = fadeIn + math.max(0, active.definition.holdSeconds)
    local total = holdEnd + math.max(0.001, active.definition.fadeOutSeconds)

    self._gain = clamp01(envelope(active.definition, elapsed))
    if elapsed >= total then
        self._active = nil
        self._gain = 1
        return {
            ambienceGain = 1,
            activeMoment = nil,
            remainingHold = 0,
            transitioning = false,
        }
    end

    return {
        ambienceGain = self._gain,
        activeMoment = active.key,
        remainingHold = math.max(0, holdEnd - elapsed),
        transitioning = elapsed < fadeIn or elapsed > holdEnd,
    }
end

function Director.Cancel(self: DirectorType)
    if self._destroyed then return end
    self._active = nil
    self._gain = 1
end

function Director.GetDefinitions(): {[MomentKey]: MomentDefinition}
    return table.clone(DEFINITIONS)
end

function Director.Destroy(self: DirectorType)
    if self._destroyed then return end
    self._destroyed = true
    self._active = nil
    self._gain = 1
end

return Director
