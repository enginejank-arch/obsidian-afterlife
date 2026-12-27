--!strict
-- RUINED_SEASON | EnvironmentalMemoryDirector
-- Purpose: Select restrained, state-authored environmental sound events that make each
-- map feel as though its spaces retain traces of past activity.
-- Execution side: Client presentation policy; consume only approved, non-sensitive snapshots.
-- Dependencies: None. The caller supplies monotonic time, a random function, and approved cue IDs.
-- Authority boundary: This module never reads player/opponent positions, infers hidden actors,
-- creates Sound instances, or decides gameplay state. It selects ambience-only presentation.
-- Status: Vault-side prototype; not integrated, tested, or runtime-verified.
-- Promotion blockers: Owner approval, asset rights/IDs, audio API adapter review, accessibility
-- mapping, mobile/mono listening review, and integration review.
--
-- Design thesis:
--   Forgotten Valley remembers through stressed structures, failing infrastructure and weather.
--   Hollow Forest remembers through canopy movement, displaced foliage and distant organic texture.
--   These events are environmental color, never threat indicators or gameplay information.

export type MapId = "ForgottenValley" | "HollowForest"
export type Phase = "Lobby" | "Exploration" | "Objective" | "Danger" | "Chase" | "Shelter" | "Extraction" | "Results"
export type Weather = "Clear" | "Rain" | "Storm" | "Fog" | "Unknown"

export type Context = {
    mapId: MapId,
    phase: Phase,
    weather: Weather?,
    powerState: "Online" | "Unstable" | "Offline" | "Unknown"?,
    shelterState: "Inside" | "Outside" | "Unknown"?,
    authoredSilence: number?,
}

export type EventDefinition = {
    id: string,
    cueId: string,
    mapId: MapId,
    weight: number,
    cooldown: number,
    minGap: number,
    maxGap: number,
    phases: {[Phase]: boolean},
    weather: {[Weather]: boolean}?,
    powerStates: {[string]: boolean}?,
    shelterStates: {[string]: boolean}?,
    maxIntensity: number,
    notes: string,
}

export type Selection = {
    eventId: string,
    cueId: string,
    intensity: number,
    fadeIn: number,
    fadeOut: number,
}

local Director = {}

local PHASE_WEIGHT: {[Phase]: number} = {
    Lobby = 0.45,
    Exploration = 1.0,
    Objective = 0.72,
    Danger = 0.38,
    Chase = 0.22,
    Shelter = 0.62,
    Extraction = 0.30,
    Results = 0.18,
}

local EVENTS: {EventDefinition} = {
    {
        id = "FV.StructuralMemory",
        cueId = "Ambience.ForgottenValley.StructuralStress",
        mapId = "ForgottenValley",
        weight = 0.7,
        cooldown = 42,
        minGap = 18,
        maxGap = 34,
        phases = { Exploration = true, Objective = true, Shelter = true },
        shelterStates = { Inside = true, Outside = true, Unknown = true },
        maxIntensity = 0.34,
        notes = "A distant timber or metal settling event; never synchronized to threat activity.",
    },
    {
        id = "FV.GridMemory",
        cueId = "Ambience.ForgottenValley.GridResonance",
        mapId = "ForgottenValley",
        weight = 0.55,
        cooldown = 55,
        minGap = 24,
        maxGap = 42,
        phases = { Exploration = true, Objective = true, Shelter = true },
        powerStates = { Unstable = true, Offline = true },
        maxIntensity = 0.28,
        notes = "A faint electrical resonance only when the authoritative map power state permits it.",
    },
    {
        id = "FV.WeatherMemory",
        cueId = "Ambience.ForgottenValley.WeatherPressure",
        mapId = "ForgottenValley",
        weight = 0.8,
        cooldown = 30,
        minGap = 16,
        maxGap = 30,
        phases = { Exploration = true, Objective = true, Shelter = true },
        weather = { Rain = true, Storm = true, Fog = true },
        maxIntensity = 0.42,
        notes = "A slow weather texture; keep midrange clear for footsteps and critical cues.",
    },
    {
        id = "HF.CanopyMemory",
        cueId = "Ambience.HollowForest.CanopyShift",
        mapId = "HollowForest",
        weight = 0.85,
        cooldown = 34,
        minGap = 15,
        maxGap = 29,
        phases = { Exploration = true, Objective = true, Shelter = true },
        maxIntensity = 0.38,
        notes = "A broad canopy movement with soft transients and no directional threat implication.",
    },
    {
        id = "HF.FoliageMemory",
        cueId = "Ambience.HollowForest.FoliageDrift",
        mapId = "HollowForest",
        weight = 0.62,
        cooldown = 38,
        minGap = 17,
        maxGap = 32,
        phases = { Exploration = true, Objective = true },
        weather = { Clear = true, Fog = true, Rain = true, Unknown = true },
        maxIntensity = 0.30,
        notes = "Sparse foliage texture. Do not imitate footsteps, branch snaps or attack tells.",
    },
    {
        id = "HF.ResearchEcho",
        cueId = "Ambience.HollowForest.FacilityResonance",
        mapId = "HollowForest",
        weight = 0.42,
        cooldown = 58,
        minGap = 26,
        maxGap = 44,
        phases = { Exploration = true, Objective = true, Shelter = true },
        powerStates = { Unstable = true, Offline = true, Unknown = true },
        maxIntensity = 0.24,
        notes = "A distant facility room-tone shift, not intelligible speech or a hidden-player hint.",
    },
}

local function isAllowed(filter: {[string]: boolean}?, value: string?): boolean
    if filter == nil then
        return true
    end
    if value == nil then
        return filter.Unknown == true
    end
    return filter[value] == true
end

local function clamp(value: number, low: number, high: number): number
    return math.max(low, math.min(high, value))
end

local function validNumber(value: number?): boolean
    return value ~= nil and value == value and value > -math.huge and value < math.huge
end

function Director.GetDefinitions(): {EventDefinition}
    return EVENTS
end

-- Returns eligible event definitions without selecting or playing one.
function Director.GetEligible(context: Context): {EventDefinition}
    local eligible = {}
    for _, event in ipairs(EVENTS) do
        if event.mapId == context.mapId
            and event.phases[context.phase] == true
            and isAllowed(event.weather, context.weather or "Unknown")
            and isAllowed(event.powerStates, context.powerState or "Unknown")
            and isAllowed(event.shelterStates, context.shelterState or "Unknown") then
            table.insert(eligible, event)
        end
    end
    return eligible
end

-- Caller owns state and time. lastPlayed maps eventId -> monotonic seconds.
-- random01 must return a finite number in [0, 1]. No global random state is mutated.
function Director.Select(
    context: Context,
    now: number,
    lastPlayed: {[string]: number},
    random01: () -> number
): Selection?
    if not validNumber(now) then
        return nil
    end

    local silence = validNumber(context.authoredSilence) and clamp(context.authoredSilence :: number, 0, 1) or 0
    if silence >= 0.98 then
        return nil
    end

    local phaseScale = PHASE_WEIGHT[context.phase] or 0
    if phaseScale <= 0 then
        return nil
    end

    local candidates = {}
    local totalWeight = 0
    for _, event in ipairs(Director.GetEligible(context)) do
        local previous = lastPlayed[event.id]
        local coolingDown = previous ~= nil and now - previous < event.cooldown
        if not coolingDown then
            local weight = event.weight * phaseScale * (1 - silence)
            if weight > 0 then
                totalWeight += weight
                table.insert(candidates, { definition = event, weight = weight })
            end
        end
    end

    if totalWeight <= 0 then
        return nil
    end

    local roll = clamp(random01(), 0, 0.999999999) * totalWeight
    for _, candidate in ipairs(candidates) do
        roll -= candidate.weight
        if roll <= 0 then
            local event = candidate.definition
            local intensity = event.maxIntensity * phaseScale * (1 - silence)
            return {
                eventId = event.id,
                cueId = event.cueId,
                intensity = clamp(intensity, 0, event.maxIntensity),
                fadeIn = 2.5,
                fadeOut = 4.0,
            }
        end
    end

    return nil
end

-- Deterministic scheduling helper. The caller supplies a random value so tests/tools can
-- reproduce schedules without this module owning clocks or random state.
function Director.NextEligibleAt(
    eventId: string,
    now: number,
    lastPlayed: {[string]: number},
    random01: number
): number?
    if not validNumber(now) or not validNumber(random01) then
        return nil
    end

    for _, event in ipairs(EVENTS) do
        if event.id == eventId then
            local previous = lastPlayed[eventId]
            local cooldownEnd = previous ~= nil and (previous + event.cooldown) or now
            local base = math.max(now, cooldownEnd)
            local unit = clamp(random01, 0, 1)
            return base + event.minGap + (event.maxGap - event.minGap) * unit
        end
    end

    return nil
end

function Director.Validate(): {string}
    local issues = {}
    local seen: {[string]: boolean} = {}

    for _, event in ipairs(EVENTS) do
        if seen[event.id] then
            table.insert(issues, "Duplicate event id: " .. event.id)
        end
        seen[event.id] = true

        if event.id == "" or event.cueId == "" then
            table.insert(issues, "Event and cue IDs must be non-empty")
        end
        if event.weight <= 0 or event.cooldown < 0 then
            table.insert(issues, event.id .. ": invalid weight or cooldown")
        end
        if event.minGap < 0 or event.maxGap < event.minGap then
            table.insert(issues, event.id .. ": invalid scheduling gap")
        end
        if event.maxIntensity < 0 or event.maxIntensity > 1 then
            table.insert(issues, event.id .. ": intensity must be in 0..1")
        end
        if next(event.phases) == nil then
            table.insert(issues, event.id .. ": at least one phase is required")
        end
    end

    table.sort(issues)
    return issues
end

return Director
