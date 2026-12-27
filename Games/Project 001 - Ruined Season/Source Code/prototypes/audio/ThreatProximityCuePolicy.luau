--!strict
-- RUINED_SEASON | ThreatProximityCuePolicy
-- Pure policy for fair, server-authorized threat-proximity cue selection.
-- Vault-side prototype: not integrated, tested, or runtime-verified.
--
-- Input must be a coarse perception band already approved for this listener by
-- authoritative gameplay/detection rules. Never pass raw distance, hidden actor
-- positions, wall-penetrating probes, or client-side guesses.
-- This cue communicates only an approved band, never a bearing or exact location.
-- Pair critical cues with their visual and caption equivalents.

export type PerceptionBand = "Unaware" | "Aware" | "Near" | "Immediate"
export type Result = {
    band: PerceptionBand,
    previousBand: PerceptionBand,
    cue: string?,
    changed: boolean,
    visualEquivalent: string?,
}
export type Config = {
    minimumCueGap: number,
    repeatInterval: number,
    immediateRepeatInterval: number,
}

local DEFAULTS: Config = {
    minimumCueGap = 1.0,
    repeatInterval = 7.0,
    immediateRepeatInterval = 3.5,
}
local CUE_BY_BAND: {[PerceptionBand]: string?} = {
    Unaware = nil,
    Aware = "Threat.Warning",
    Near = "Threat.ProximityNear",
    Immediate = "Threat.ProximityImmediate",
}
local VISUAL_BY_BAND: {[PerceptionBand]: string?} = {
    Unaware = nil,
    Aware = "ThreatTelegraph",
    Near = "ThreatProximityIndicator",
    Immediate = "ThreatImmediateWarning",
}
local ORDER: {[PerceptionBand]: number} = {
    Unaware = 0,
    Aware = 1,
    Near = 2,
    Immediate = 3,
}
local Policy = {}
Policy.__index = Policy

local function finite(value: number): boolean
    return value == value and value > -math.huge and value < math.huge
end

local function validBand(value: string): boolean
    return ORDER[value :: PerceptionBand] ~= nil
end

function Policy.new(config: Config?)
    local merged = table.clone(DEFAULTS)
    for key, value in pairs(config or {}) do
        (merged :: any)[key] = value
    end
    assert(merged.minimumCueGap >= 0 and merged.repeatInterval > 0
        and merged.immediateRepeatInterval > 0, "invalid cue timing")
    return setmetatable({
        _config = merged,
        _band = "Unaware" :: PerceptionBand,
        _lastCueAt = -math.huge,
        _destroyed = false,
    }, Policy)
end

-- The band is an authorization result, not a measurement. Call only when the
-- server has confirmed this listener's current perception state.
function Policy:Update(band: string, now: number): Result?
    if self._destroyed or not validBand(band) or not finite(now) then
        return nil
    end
    local nextBand = band :: PerceptionBand
    local previous = self._band
    local changed = nextBand ~= previous
    self._band = nextBand

    local cue: string? = nil
    local visual: string? = nil
    local escalation = ORDER[nextBand] > ORDER[previous]
    local reminder = not changed and nextBand ~= "Unaware"
    local interval = nextBand == "Immediate"
        and self._config.immediateRepeatInterval or self._config.repeatInterval
    local canEmit = now - self._lastCueAt >= self._config.minimumCueGap

    if changed and escalation and canEmit then
        cue = CUE_BY_BAND[nextBand]
        visual = VISUAL_BY_BAND[nextBand]
    elseif reminder and canEmit and now - self._lastCueAt >= interval then
        cue = CUE_BY_BAND[nextBand]
        visual = VISUAL_BY_BAND[nextBand]
    end
    if cue ~= nil then
        self._lastCueAt = now
    end
    return {
        band = nextBand,
        previousBand = previous,
        cue = cue,
        changed = changed,
        visualEquivalent = visual,
    }
end

function Policy:GetBand(): PerceptionBand
    return self._band
end

function Policy:Reset()
    self._band = "Unaware"
    self._lastCueAt = -math.huge
end

function Policy:Destroy()
    self._destroyed = true
end

return Policy
