--!strict
-- RUINED_SEASON | RadioDispatchPolicy
-- Pure queue policy for captioned, narrow-band radio transmissions.
-- Vault-side prototype: not integrated, tested, or runtime-verified.
--
-- Playback, EQ, static texture, and UI remain adapter responsibilities.
-- Every accepted transmission carries its transcript so muted players receive
-- the same information. Never put essential gameplay instructions only in audio.

export type Transmission = {
    id: string,
    transcript: string,
    priority: number,
    duration: number,
    expiresAt: number,
    category: string,
}

export type Config = {
    maxQueue: number,
    minGap: number,
    maxDuration: number,
    maxTranscriptLength: number,
}

local DEFAULTS: Config = {
    maxQueue = 4,
    minGap = 1.25,
    maxDuration = 18,
    maxTranscriptLength = 240,
}

local Policy = {}
Policy.__index = Policy

local function finite(value: number): boolean
    return value == value and value > -math.huge and value < math.huge
end

local function validText(value: string, limit: number): boolean
    return type(value) == "string" and #value > 0 and #value <= limit
end

local function higherPriority(a: Transmission, b: Transmission): boolean
    if a.priority == b.priority then
        if a.expiresAt == b.expiresAt then
            return a.id < b.id
        end
        return a.expiresAt < b.expiresAt
    end
    return a.priority > b.priority
end

function Policy.new(config: Config?)
    local merged = table.clone(DEFAULTS)
    for key, value in pairs(config or {}) do
        (merged :: any)[key] = value
    end
    assert(merged.maxQueue >= 1 and merged.maxQueue % 1 == 0, "maxQueue must be a positive integer")
    assert(merged.minGap >= 0 and merged.maxDuration > 0, "invalid timing configuration")
    assert(merged.maxTranscriptLength >= 1, "maxTranscriptLength must be positive")

    return setmetatable({
        _config = merged,
        _queue = {} :: {Transmission},
        _lastStartedAt = -math.huge,
        _activeId = nil :: string?,
        _destroyed = false,
    }, Policy)
end

-- Returns false with a reason when a transmission is invalid or cannot be queued.
-- expiresAt and now use the same monotonic clock.
function Policy:Enqueue(item: Transmission, now: number): (boolean, string?)
    if self._destroyed then
        return false, "Destroyed"
    end
    if not finite(now) or not finite(item.duration) or not finite(item.expiresAt)
        or not finite(item.priority) then
        return false, "InvalidNumber"
    end
    if not validText(item.id, 80) or not validText(item.transcript, self._config.maxTranscriptLength)
        or not validText(item.category, 48) then
        return false, "InvalidText"
    end
    if item.duration <= 0 or item.duration > self._config.maxDuration or item.expiresAt <= now then
        return false, "InvalidTiming"
    end
    if item.priority < 0 or item.priority > 100 then
        return false, "InvalidPriority"
    end
    if self._activeId == item.id then
        return false, "AlreadyActive"
    end
    for _, queued in ipairs(self._queue) do
        if queued.id == item.id then
            return false, "AlreadyQueued"
        end
    end

    if #self._queue >= self._config.maxQueue then
        table.sort(self._queue, higherPriority)
        local lowest = self._queue[#self._queue]
        if not lowest or item.priority <= lowest.priority then
            return false, "QueueFull"
        end
        table.remove(self._queue, #self._queue)
    end

    table.insert(self._queue, table.clone(item))
    table.sort(self._queue, higherPriority)
    return true, nil
end

-- Call when the playback adapter is ready for another line. The returned
-- transcript must be presented through captions regardless of audio settings.
function Policy:StartNext(now: number): (Transmission?, string?)
    if self._destroyed then
        return nil, "Destroyed"
    end
    if not finite(now) then
        return nil, "InvalidTime"
    end
    if self._activeId ~= nil then
        return nil, "TransmissionActive"
    end
    if now - self._lastStartedAt < self._config.minGap then
        return nil, "RateLimited"
    end

    for index = #self._queue, 1, -1 do
        if self._queue[index].expiresAt <= now then
            table.remove(self._queue, index)
        end
    end

    local nextItem = table.remove(self._queue, 1)
    if not nextItem then
        return nil, "QueueEmpty"
    end

    self._activeId = nextItem.id
    self._lastStartedAt = now
    return nextItem, nil
end

-- The adapter calls this only after the active transmission actually ends
-- or is explicitly stopped. Stale completion IDs cannot clear a newer line.
function Policy:Finish(id: string): boolean
    if self._destroyed or self._activeId ~= id then
        return false
    end
    self._activeId = nil
    return true
end

function Policy:CancelQueued(id: string): boolean
    for index, item in ipairs(self._queue) do
        if item.id == id then
            table.remove(self._queue, index)
            return true
        end
    end
    return false
end

function Policy:GetSnapshot()
    local queuedIds = {}
    for _, item in ipairs(self._queue) do
        table.insert(queuedIds, item.id)
    end
    return {
        activeId = self._activeId,
        queuedIds = queuedIds,
        queueCount = #self._queue,
        destroyed = self._destroyed,
    }
end

function Policy:Destroy()
    self._destroyed = true
    self._activeId = nil
    table.clear(self._queue)
end

return Policy
