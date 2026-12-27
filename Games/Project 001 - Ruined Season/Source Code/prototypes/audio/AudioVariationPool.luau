--!strict
-- RUINED_SEASON | AudioVariationPool
-- Deterministic-policy wrapper for selecting approved takes without immediate repeats.
-- The caller owns asset IDs, playback, time, and per-listener pool lifetime.
-- This module never creates or plays audio and never changes gameplay information.
-- Status: vault-side prototype; not integrated, tested, or runtime-verified.
--
-- Use separate pools for semantically equivalent takes only. Do not mix cues whose
-- timing or meaning communicates different gameplay states.

export type PoolDefinition = {
    id: string,
    takes: {string},
    cooldownSeconds: number,
    noImmediateRepeat: boolean?,
}

export type Selection = {
    poolId: string,
    takeId: string,
}

type PoolState = {
    lastSelected: string?,
    lastSelectedAt: number?,
    cursor: number,
}

local Selector = {}
Selector.__index = Selector

export type SelectorType = typeof(setmetatable({} :: {
    _definitions: {[string]: PoolDefinition},
    _states: {[string]: PoolState},
    _randomIndex: ((minimum: number, maximum: number) -> number)?,
    _destroyed: boolean,
}, Selector))

local function finite(value: number): boolean
    return value == value and value > -math.huge and value < math.huge
end

local function validDefinition(definition: PoolDefinition): boolean
    if definition.id == "" or #definition.takes == 0 then
        return false
    end
    if not finite(definition.cooldownSeconds) or definition.cooldownSeconds < 0 then
        return false
    end
    local seen = {}
    for _, takeId in ipairs(definition.takes) do
        if type(takeId) ~= "string" or takeId == "" or seen[takeId] then
            return false
        end
        seen[takeId] = true
    end
    return true
end

function Selector.new(
    definitions: {PoolDefinition},
    randomIndex: ((minimum: number, maximum: number) -> number)?
): SelectorType
    local indexed = {}
    for _, definition in ipairs(definitions) do
        assert(validDefinition(definition), "AudioVariationPool: invalid pool " .. tostring(definition.id))
        assert(indexed[definition.id] == nil, "AudioVariationPool: duplicate pool " .. definition.id)
        indexed[definition.id] = table.clone(definition)
        indexed[definition.id].takes = table.clone(definition.takes)
    end

    return setmetatable({
        _definitions = indexed,
        _states = {},
        _randomIndex = randomIndex,
        _destroyed = false,
    }, Selector)
end

function Selector.Select(self: SelectorType, poolId: string, now: number): Selection?
    if self._destroyed or not finite(now) then
        return nil
    end

    local definition = self._definitions[poolId]
    if not definition then
        return nil
    end

    local state = self._states[poolId]
    if not state then
        state = {lastSelected = nil, lastSelectedAt = nil, cursor = 0}
        self._states[poolId] = state
    end

    if state.lastSelectedAt ~= nil and now - state.lastSelectedAt < definition.cooldownSeconds then
        return nil
    end

    local count = #definition.takes
    local index: number
    if self._randomIndex then
        index = self._randomIndex(1, count)
    else
        state.cursor = (state.cursor % count) + 1
        index = state.cursor
    end

    if type(index) ~= "number" or index % 1 ~= 0 or index < 1 or index > count then
        return nil
    end

    local takeId = definition.takes[index]
    if definition.noImmediateRepeat ~= false and count > 1 and takeId == state.lastSelected then
        index = (index % count) + 1
        takeId = definition.takes[index]
    end

    state.lastSelected = takeId
    state.lastSelectedAt = now
    return {poolId = poolId, takeId = takeId}
end

function Selector.Reset(self: SelectorType, poolId: string?)
    if self._destroyed then return end
    if poolId then
        self._states[poolId] = nil
    else
        table.clear(self._states)
    end
end

function Selector.Destroy(self: SelectorType)
    if self._destroyed then return end
    self._destroyed = true
    table.clear(self._states)
    table.clear(self._definitions)
end

return Selector
