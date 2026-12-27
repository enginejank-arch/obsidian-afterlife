--!strict
-- RUINED_SEASON audio event budget
-- Per-listener admission policy for dense soundscapes.
-- Pure policy: the runtime adapter owns playback, clocks, and listener state.
--
-- Design goals:
--   * Never reject a critical gameplay cue because cosmetic audio is busy.
--   * Prevent repeated ambience/foley from becoming a wall of noise.
--   * Prefer the clearest representative event when several similar events arrive.
--   * Do not use this module to infer or reveal hidden actor positions.

export type Tier = "Critical" | "Gameplay" | "Character" | "Ambience" | "Music" | "UI"
export type Request = {
    id: string,
    tier: Tier,
    group: string,
    priority: number,
    timestamp: number,
    estimatedDuration: number,
    coalesceKey: string?,
    sourceKey: string?,
    fairInformation: boolean?,
}
export type Decision = {
    accepted: boolean,
    reason: string,
    budgetCost: number,
    replacesId: string?,
}
export type Config = {
    windowSeconds: number,
    totalBudget: number,
    tierBudgets: {[Tier]: number},
    groupCooldowns: {[string]: number},
    maxPerSource: number,
    maxDuration: number,
}

local Budget = {}
Budget.__index = Budget

local DEFAULT_CONFIG: Config = {
    windowSeconds = 1,
    totalBudget = 18,
    tierBudgets = {
        Critical = 1000,
        Gameplay = 9,
        Character = 5,
        Ambience = 2,
        Music = 2,
        UI = 4,
    },
    groupCooldowns = {
        Footstep = 0.075,
        Cloth = 0.12,
        Debris = 0.18,
        Environment = 0.25,
        Mechanism = 0.08,
    },
    maxPerSource = 3,
    maxDuration = 12,
}

local TIER_COST: {[Tier]: number} = {
    Critical = 0,
    Gameplay = 1.0,
    Character = 1.0,
    Ambience = 1.0,
    Music = 0.5,
    UI = 0.5,
}

local TIER_ORDER: {[Tier]: number} = {
    Critical = 100,
    Gameplay = 80,
    UI = 75,
    Character = 60,
    Ambience = 30,
    Music = 20,
}

type HistoryEntry = {
    id: string,
    group: string,
    sourceKey: string?,
    coalesceKey: string?,
    tier: Tier,
    priority: number,
    timestamp: number,
    cost: number,
}

export type BudgetType = typeof(setmetatable({} :: {
    _config: Config,
    _history: {HistoryEntry},
    _lastGroupAt: {[string]: number},
    _lastCoalesceAt: {[string]: number},
    _destroyed: boolean,
}, Budget))

local function finite(value: number): boolean
    return value == value and value > -math.huge and value < math.huge
end

local function nonNegative(value: number): number
    if not finite(value) then return 0 end
    return math.max(0, value)
end

local function copyConfig(config: Config?): Config
    local result = table.clone(DEFAULT_CONFIG)
    result.tierBudgets = table.clone(DEFAULT_CONFIG.tierBudgets)
    result.groupCooldowns = table.clone(DEFAULT_CONFIG.groupCooldowns)
    if not config then return result end

    if finite(config.windowSeconds) then
        result.windowSeconds = math.clamp(config.windowSeconds, 0.1, 10)
    end
    if finite(config.totalBudget) then
        result.totalBudget = math.clamp(config.totalBudget, 1, 100)
    end
    if finite(config.maxPerSource) then
        result.maxPerSource = math.clamp(math.floor(config.maxPerSource), 1, 20)
    end
    if finite(config.maxDuration) then
        result.maxDuration = math.clamp(config.maxDuration, 0.1, 60)
    end
    for tier, value in pairs(config.tierBudgets) do
        if result.tierBudgets[tier] ~= nil and finite(value) then
            result.tierBudgets[tier] = math.max(0, value)
        end
    end
    for group, value in pairs(config.groupCooldowns) do
        if type(group) == "string" and finite(value) then
            result.groupCooldowns[group] = math.max(0, value)
        end
    end
    return result
end

function Budget.new(config: Config?): BudgetType
    return setmetatable({
        _config = copyConfig(config),
        _history = {},
        _lastGroupAt = {},
        _lastCoalesceAt = {},
        _destroyed = false,
    }, Budget)
end

function Budget._prune(self: BudgetType, now: number)
    local cutoff = now - self._config.windowSeconds
    local kept = {}
    for _, entry in ipairs(self._history) do
        if entry.timestamp >= cutoff then
            table.insert(kept, entry)
        end
    end
    self._history = kept
end

function Budget._usage(self: BudgetType, now: number): (number, {[Tier]: number}, {[string]: number})
    self:_prune(now)
    local total = 0
    local byTier: {[Tier]: number} = {
        Critical = 0, Gameplay = 0, Character = 0,
        Ambience = 0, Music = 0, UI = 0,
    }
    local bySource: {[string]: number} = {}
    for _, entry in ipairs(self._history) do
        total += entry.cost
        byTier[entry.tier] += entry.cost
        if entry.sourceKey then
            bySource[entry.sourceKey] = (bySource[entry.sourceKey] or 0) + 1
        end
    end
    return total, byTier, bySource
end

function Budget.Evaluate(self: BudgetType, request: Request, now: number): Decision
    local function reject(reason: string): Decision
        return {accepted = false, reason = reason, budgetCost = 0}
    end

    if self._destroyed then return reject("Destroyed") end
    if type(request.id) ~= "string" or request.id == "" then return reject("InvalidId") end
    if type(request.group) ~= "string" or request.group == "" then return reject("InvalidGroup") end
    if not finite(now) or not finite(request.timestamp) then return reject("InvalidClock") end
    if math.abs(now - request.timestamp) > 2 then return reject("StaleRequest") end
    if not finite(request.priority) then return reject("InvalidPriority") end
    if not finite(request.estimatedDuration) or request.estimatedDuration <= 0 then
        return reject("InvalidDuration")
    end
    if request.estimatedDuration > self._config.maxDuration then return reject("DurationLimit") end

    -- Critical cues bypass cosmetic budgets and group cooldowns. The caller must
    -- separately validate that the cue is authorized and genuinely critical.
    if request.tier == "Critical" then
        return {accepted = true, reason = "CriticalBypass", budgetCost = 0}
    end

    local groupKey = request.group
    local cooldown = self._config.groupCooldowns[groupKey] or 0
    local lastGroupAt = self._lastGroupAt[groupKey]
    if lastGroupAt and now - lastGroupAt < cooldown then
        return reject("GroupCooldown")
    end

    if request.coalesceKey then
        local lastAt = self._lastCoalesceAt[request.coalesceKey]
        if lastAt and now - lastAt < 0.035 then
            return reject("Coalesced")
        end
    end

    local total, byTier, bySource = self:_usage(now)
    if request.sourceKey and (bySource[request.sourceKey] or 0) >= self._config.maxPerSource then
        return reject("SourceDensityLimit")
    end

    local cost = TIER_COST[request.tier] * math.clamp(request.estimatedDuration, 0.1, 3)
    local tierLimit = self._config.tierBudgets[request.tier]
    if byTier[request.tier] + cost > tierLimit then
        return reject("TierBudget")
    end
    if total + cost > self._config.totalBudget then
        return reject("ListenerBudget")
    end

    return {accepted = true, reason = "Accepted", budgetCost = cost}
end

function Budget.Commit(self: BudgetType, request: Request, now: number): Decision
    local decision = self:Evaluate(request, now)
    if not decision.accepted then return decision end

    -- Critical requests are admitted without consuming a cosmetic budget.
    if request.tier == "Critical" then return decision end

    local cost = decision.budgetCost
    table.insert(self._history, {
        id = request.id,
        group = request.group,
        sourceKey = request.sourceKey,
        coalesceKey = request.coalesceKey,
        tier = request.tier,
        priority = request.priority,
        timestamp = now,
        cost = cost,
    })
    self._lastGroupAt[request.group] = now
    if request.coalesceKey then self._lastCoalesceAt[request.coalesceKey] = now end
    return decision
end

function Budget.Reset(self: BudgetType)
    table.clear(self._history)
    table.clear(self._lastGroupAt)
    table.clear(self._lastCoalesceAt)
end

function Budget.GetSnapshot(self: BudgetType, now: number): {[string]: any}
    local total, byTier = self:_usage(now)
    return {
        totalUsage = total,
        totalBudget = self._config.totalBudget,
        tierUsage = table.clone(byTier),
        activeEvents = #self._history,
        destroyed = self._destroyed,
    }
end

function Budget.Destroy(self: BudgetType)
    if self._destroyed then return end
    self._destroyed = true
    self:Reset()
end

return Budget
