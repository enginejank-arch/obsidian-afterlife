--!strict
-- RUINED_SEASON | FootstepVariationSelector
-- Purpose: Add authored variation to footsteps without changing detection/fairness rules.
-- Execution side: Client-side presentation policy for an already-approved audible event.
-- Dependencies: Caller supplies approved cue variants, monotonic time, and deterministic RNG.
-- Status: Vault-side prototype; not integrated, tested, or runtime-verified.
-- Promotion blockers: Owner approval, asset-rights/ID review, audio adapter review,
-- mono/mobile listening, accessibility review, and integration review.
--
-- Important boundaries:
--   * This module does not decide whether a footstep is audible or who can hear it.
--   * It must run only after the existing visibility/occlusion/hearing policy approves playback.
--   * It does not inspect player positions, roles, teams, or opponent state.
--   * Keep state scoped to the local presentation stream, never a global opponent tracker.
--   * Variation is intentionally subtle so material identity and gameplay readability survive.

export type Variant = {
    cueId: string,
    weight: number?,
    pitchMin: number?,
    pitchMax: number?,
    gainScale: number?,
}

export type Selection = {
    cueId: string,
    playbackRate: number,
    gainScale: number,
    variantIndex: number,
}

export type State = {
    lastIndexByFamily: {[string]: number},
    lastTimeByFamily: {[string]: number},
    sequenceByFamily: {[string]: number},
}

local Selector = {}

local DEFAULT_PITCH_MIN = 0.97
local DEFAULT_PITCH_MAX = 1.03
local DEFAULT_GAIN_MIN = 0.94
local DEFAULT_GAIN_MAX = 1.0
local MIN_REPEAT_GAP = 0.075

local function finite(value: number): boolean
    return value == value and value > -math.huge and value < math.huge
end

local function clamp(value: number, low: number, high: number): number
    return math.max(low, math.min(high, value))
end

local function validVariant(variant: Variant): boolean
    if type(variant.cueId) ~= "string" or variant.cueId == "" then
        return false
    end
    local weight = variant.weight or 1
    local pitchMin = variant.pitchMin or DEFAULT_PITCH_MIN
    local pitchMax = variant.pitchMax or DEFAULT_PITCH_MAX
    local gain = variant.gainScale or 1
    return finite(weight) and weight > 0
        and finite(pitchMin) and finite(pitchMax)
        and pitchMin >= 0.9 and pitchMax <= 1.1 and pitchMin <= pitchMax
        and finite(gain) and gain >= 0 and gain <= 1.1
end

function Selector.CreateState(): State
    return {
        lastIndexByFamily = {},
        lastTimeByFamily = {},
        sequenceByFamily = {},
    }
end

local function chooseIndex(
    variants: {Variant},
    previousIndex: number?,
    random01: () -> number
): number?
    local total = 0
    for _, variant in ipairs(variants) do
        total += variant.weight or 1
    end
    if total <= 0 then
        return nil
    end

    local roll = clamp(random01(), 0, 0.999999999) * total
    local selected = 1
    for index, variant in ipairs(variants) do
        roll -= variant.weight or 1
        if roll <= 0 then
            selected = index
            break
        end
    end

    -- Avoid an immediate identical take when alternatives exist. This is a
    -- presentation preference only; no artificial extra sound is generated.
    if #variants > 1 and selected == previousIndex then
        selected = (selected % #variants) + 1
    end
    return selected
end

function Selector.Select(
    state: State,
    family: string,
    variants: {Variant},
    now: number,
    random01: () -> number
): Selection?
    if family == "" or #variants == 0 or not finite(now) then
        return nil
    end

    local previousTime = state.lastTimeByFamily[family]
    if previousTime ~= nil then
        if now < previousTime or now - previousTime < MIN_REPEAT_GAP then
            return nil
        end
    end

    for _, variant in ipairs(variants) do
        if not validVariant(variant) then
            return nil
        end
    end

    local index = chooseIndex(variants, state.lastIndexByFamily[family], random01)
    if index == nil then
        return nil
    end

    local variant = variants[index]
    local pitchMin = variant.pitchMin or DEFAULT_PITCH_MIN
    local pitchMax = variant.pitchMax or DEFAULT_PITCH_MAX
    local pitchRoll = clamp(random01(), 0, 1)
    local pitch = pitchMin + (pitchMax - pitchMin) * pitchRoll

    -- A second, bounded gain roll prevents identical repetition without
    -- allowing cosmetic variation to exceed the authored source level.
    local gainRoll = clamp(random01(), 0, 1)
    local gainJitter = DEFAULT_GAIN_MIN + (DEFAULT_GAIN_MAX - DEFAULT_GAIN_MIN) * gainRoll
    local gain = clamp((variant.gainScale or 1) * gainJitter, 0, 1)

    state.lastIndexByFamily[family] = index
    state.lastTimeByFamily[family] = now
    state.sequenceByFamily[family] = (state.sequenceByFamily[family] or 0) + 1

    return {
        cueId = variant.cueId,
        playbackRate = pitch,
        gainScale = gain,
        variantIndex = index,
    }
end

function Selector.ResetFamily(state: State, family: string)
    state.lastIndexByFamily[family] = nil
    state.lastTimeByFamily[family] = nil
    state.sequenceByFamily[family] = nil
end

function Selector.ValidateVariants(variants: {Variant}): {string}
    local issues = {}
    if #variants == 0 then
        table.insert(issues, "At least one approved variant is required")
    end

    local seen: {[string]: boolean} = {}
    for index, variant in ipairs(variants) do
        if not validVariant(variant) then
            table.insert(issues, "Variant " .. index .. " has invalid cue or bounds")
        end
        if seen[variant.cueId] then
            table.insert(issues, "Duplicate cueId: " .. variant.cueId)
        end
        seen[variant.cueId] = true
    end
    table.sort(issues)
    return issues
end

return Selector
