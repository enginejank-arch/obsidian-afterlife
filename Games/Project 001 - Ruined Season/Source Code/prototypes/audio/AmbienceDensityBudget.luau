--!strict
-- RUINED_SEASON | AmbienceDensityBudget
-- Purpose: Keep ambient events sparse, varied, and subordinate to gameplay information.
-- Execution side: Client presentation policy; call before scheduling an ambience-only cue.
-- Dependencies: Caller supplies monotonic time and an authored event cost.
-- Status: Vault-side prototype; not integrated, tested, or runtime-verified.
-- Promotion blockers: Owner approval, adapter review, telemetry/privacy review, listening tests,
-- accessibility review, and integration review.
--
-- This is a global fatigue guard complementary to per-event cooldowns in
-- EnvironmentalMemoryDirector. It prevents many individually-valid cues from
-- becoming a noisy cluster. It does not schedule sounds or create playback objects.

export type Request = {
    eventId: string,
    category: string,
    now: number,
    cost: number?,
    authoredSilence: number?,
    criticalCueActive: boolean?,
    phase: string?,
}

export type Decision = {
    allowed: boolean,
    scale: number,
    reason: string,
    retryAfter: number,
    remainingBudget: number,
}

type Record = {
    time: number,
    cost: number,
    category: string,
    eventId: string,
}

local Budget = {}

local WINDOW_SECONDS = 24
local MAX_WINDOW_COST = 1.65
local MIN_EVENT_GAP = 2.8
local CATEGORY_GAP = 6.5
local MAX_RECORDS = 48
local DEFAULT_COST = 0.22

local QUIET_PHASES: {[string]: boolean} = {
    Chase = true,
    Danger = true,
    Extraction = true,
}

local function finite(value: number): boolean
    return value == value and value > -math.huge and value < math.huge
end

local function clamp(value: number, low: number, high: number): number
    return math.max(low, math.min(high, value))
end

local function prune(records: {Record}, now: number)
    local firstValid = 1
    while firstValid <= #records and now - records[firstValid].time > WINDOW_SECONDS do
        firstValid += 1
    end
    if firstValid > 1 then
        for _ = 1, firstValid - 1 do
            table.remove(records, 1)
        end
    end
    while #records > MAX_RECORDS do
        table.remove(records, 1)
    end
end

local function summarize(records: {Record}, now: number): (number, number, {[string]: number}, {[string]: number})
    local total = 0
    local lastAny = -math.huge
    local lastCategory: {[string]: number} = {}
    local lastEvent: {[string]: number} = {}

    for _, record in ipairs(records) do
        if now - record.time <= WINDOW_SECONDS then
            total += record.cost
            lastAny = math.max(lastAny, record.time)
            lastCategory[record.category] = math.max(
                lastCategory[record.category] or -math.huge,
                record.time
            )
            lastEvent[record.eventId] = math.max(
                lastEvent[record.eventId] or -math.huge,
                record.time
            )
        end
    end
    return total, lastAny, lastCategory, lastEvent
end

-- State is explicit so the host owns lifecycle and can reset at round boundaries.
function Budget.CreateState()
    return {
        records = {} :: {Record},
        lastNow = -math.huge,
    }
end

function Budget.Evaluate(state: any, request: Request): Decision
    local denied = function(reason: string, retryAfter: number, remaining: number): Decision
        return {
            allowed = false,
            scale = 0,
            reason = reason,
            retryAfter = math.max(0, retryAfter),
            remainingBudget = math.max(0, remaining),
        }
    end

    if type(request.eventId) ~= "string" or request.eventId == ""
        or type(request.category) ~= "string" or request.category == "" then
        return denied("InvalidIdentity", 0, 0)
    end
    if not finite(request.now) then
        return denied("InvalidClock", 0, 0)
    end
    if request.now < state.lastNow then
        return denied("ClockMovedBackward", 0, 0)
    end

    state.lastNow = request.now
    prune(state.records, request.now)

    local total, lastAny, lastCategory, lastEvent =
        summarize(state.records, request.now)
    local remaining = MAX_WINDOW_COST - total

    if request.criticalCueActive == true then
        return denied("CriticalCueActive", 1.5, remaining)
    end

    local silence = request.authoredSilence or 0
    if not finite(silence) then
        return denied("InvalidSilence", 0, remaining)
    end
    if silence > 0 then
        return denied("AuthoredSilence", silence, remaining)
    end

    if request.phase and QUIET_PHASES[request.phase] then
        return denied("QuietGameplayPhase", 2.0, remaining)
    end

    local eventGap = request.now - (lastEvent[request.eventId] or -math.huge)
    if eventGap < WINDOW_SECONDS then
        return denied("RecentDuplicate", WINDOW_SECONDS - eventGap, remaining)
    end

    local globalGap = request.now - lastAny
    if globalGap < MIN_EVENT_GAP then
        return denied("GlobalDensityGap", MIN_EVENT_GAP - globalGap, remaining)
    end

    local categoryGap = request.now - (lastCategory[request.category] or -math.huge)
    if categoryGap < CATEGORY_GAP then
        return denied("CategoryDensityGap", CATEGORY_GAP - categoryGap, remaining)
    end

    local cost = request.cost or DEFAULT_COST
    if not finite(cost) or cost <= 0 then
        return denied("InvalidCost", 0, remaining)
    end
    cost = clamp(cost, 0.02, 0.75)

    if cost > remaining then
        return denied("RollingBudgetExhausted", WINDOW_SECONDS, remaining)
    end

    -- Reduce quieter events as the window fills, instead of making all accepted
    -- events equally prominent. The caller still applies the cue's authored cap.
    local utilization = clamp(total / MAX_WINDOW_COST, 0, 1)
    local scale = clamp(1 - utilization * 0.38, 0.52, 1)

    table.insert(state.records, {
        time = request.now,
        cost = cost,
        category = request.category,
        eventId = request.eventId,
    })
    prune(state.records, request.now)

    return {
        allowed = true,
        scale = scale,
        reason = "Accepted",
        retryAfter = 0,
        remainingBudget = math.max(0, remaining - cost),
    }
end

function Budget.Reset(state: any)
    table.clear(state.records)
    state.lastNow = -math.huge
end

function Budget.GetLimits()
    return {
        windowSeconds = WINDOW_SECONDS,
        maxWindowCost = MAX_WINDOW_COST,
        minEventGap = MIN_EVENT_GAP,
        categoryGap = CATEGORY_GAP,
        maxRecords = MAX_RECORDS,
    }
end

return Budget
