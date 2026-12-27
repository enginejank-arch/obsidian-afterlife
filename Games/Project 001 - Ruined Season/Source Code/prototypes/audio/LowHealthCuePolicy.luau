--!strict
-- RUINED_SEASON | LowHealthCuePolicy
-- Pure policy for restrained, rate-limited low-health warning cues.
-- Vault-side prototype: not integrated, tested, or runtime-verified.
--
-- Feed only an authoritative health snapshot. This module selects semantic cue
-- events; it does not play audio, create UI, or decide whether a player is safe.
-- Pair every emitted cue with the existing visual/accessibility presentation.
-- Do not use this policy to reveal another actor's hidden state.

export type HealthBand = "Healthy" | "Wounded" | "Critical" | "Down"

export type Config = {
    woundedEnter: number,
    woundedExit: number,
    criticalEnter: number,
    criticalExit: number,
    repeatCooldown: number,
    recoveryCooldown: number,
}

export type Evaluation = {
    band: HealthBand,
    previousBand: HealthBand,
    cue: string?,
    changed: boolean,
}

local DEFAULTS: Config = {
    woundedEnter = 0.30,
    woundedExit = 0.36,
    criticalEnter = 0.15,
    criticalExit = 0.19,
    repeatCooldown = 18,
    recoveryCooldown = 8,
}

local Policy = {}
Policy.__index = Policy

local function finite(value: number): boolean
    return value == value and value > -math.huge and value < math.huge
end

local function clamp01(value: number): number
    return math.clamp(value, 0, 1)
end

local function resolveBand(ratio: number, previous: HealthBand, config: Config): HealthBand
    if ratio <= 0 then
        return "Down"
    end

    if previous == "Critical" and ratio < config.criticalExit then
        return "Critical"
    end
    if previous == "Wounded" and ratio < config.woundedExit then
        if ratio <= config.criticalEnter then
            return "Critical"
        end
        return "Wounded"
    end

    if ratio <= config.criticalEnter then
        return "Critical"
    end
    if ratio <= config.woundedEnter then
        return "Wounded"
    end
    return "Healthy"
end

function Policy.new(config: Config?)
    local merged = table.clone(DEFAULTS)
    for key, value in pairs(config or {}) do
        (merged :: any)[key] = value
    end

    assert(merged.criticalEnter >= 0 and merged.criticalEnter < merged.criticalExit,
        "critical thresholds must have hysteresis")
    assert(merged.criticalExit < merged.woundedEnter,
        "critical exit must be below wounded enter")
    assert(merged.woundedEnter < merged.woundedExit and merged.woundedExit <= 1,
        "wounded thresholds must have hysteresis")
    assert(merged.repeatCooldown >= 0 and merged.recoveryCooldown >= 0,
        "cooldowns must be non-negative")

    return setmetatable({
        _config = merged,
        _band = "Healthy" :: HealthBand,
        _lastCueAt = -math.huge,
        _lastRecoveryAt = -math.huge,
        _destroyed = false,
    }, Policy)
end

-- now must be monotonic seconds. health and maxHealth come from the same
-- authoritative snapshot; invalid values fail closed to the current band.
function Policy:Update(health: number, maxHealth: number, now: number): Evaluation?
    if self._destroyed then
        return nil
    end
    if not finite(health) or not finite(maxHealth) or not finite(now)
        or maxHealth <= 0 then
        return nil
    end

    local ratio = clamp01(health / maxHealth)
    local previous = self._band
    local nextBand = resolveBand(ratio, previous, self._config)
    local changed = nextBand ~= previous
    self._band = nextBand

    local cue: string? = nil
    if changed then
        if nextBand == "Critical" then
            cue = "Health.Critical"
        elseif nextBand == "Wounded" then
            cue = "Health.Wounded"
        elseif nextBand == "Down" then
            cue = "Health.Down"
        elseif previous ~= "Healthy" and now - self._lastRecoveryAt >= self._config.recoveryCooldown then
            cue = "Health.Recovered"
            self._lastRecoveryAt = now
        end
    elseif (nextBand == "Wounded" or nextBand == "Critical")
        and now - self._lastCueAt >= self._config.repeatCooldown then
        cue = nextBand == "Critical" and "Health.CriticalReminder" or "Health.WoundedReminder"
    end

    if cue ~= nil then
        self._lastCueAt = now
    end

    return {
        band = nextBand,
        previousBand = previous,
        cue = cue,
        changed = changed,
    }
end

function Policy:GetBand(): HealthBand
    return self._band
end

function Policy:Reset()
    self._band = "Healthy"
    self._lastCueAt = -math.huge
    self._lastRecoveryAt = -math.huge
end

function Policy:Destroy()
    self._destroyed = true
end

return Policy
