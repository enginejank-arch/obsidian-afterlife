--!strict
-- RUINED_SEASON audio cue scheduler
-- Runtime adapter for Code/Audio/SoundscapeManifest.luau.
-- No Roblox instances are created here; playback and mix routing are injected.
-- Enforces cue cooldowns, concurrency caps, phase mix targets and accessibility parity.

export type Cue = {
    id: string, assetId: string, bus: string, spatial: string,
    priority: number, volume: number,
    playbackSpeedMin: number, playbackSpeedMax: number,
    cooldown: number, maxConcurrent: number, maxDistance: number?,
    caption: string?, visualEquivalent: string?, fairInformation: boolean, notes: string,
}

export type Manifest = {
    Cues: {Cue},
    PhaseMix: {[string]: {ambience: number, music: number, gameplay: number}},
    GetCue: (id: string) -> Cue?,
}

export type PlaybackRequest = {
    cue: Cue, source: Instance?, volume: number, playbackSpeed: number, phase: string,
}

export type Dependencies = {
    now: () -> number,
    play: (request: PlaybackRequest, onFinished: () -> ()) -> boolean,
    setMix: (targets: {ambience: number, music: number, gameplay: number}, fadeSeconds: number) -> (),
    onCaption: ((text: string, cueId: string) -> ())?,
    onVisualEquivalent: ((key: string, cueId: string) -> ())?,
    randomNumber: ((minimum: number, maximum: number) -> number)?,
}

type ActiveCue = {count: number, lastStartedAt: number}
local Scheduler = {}
Scheduler.__index = Scheduler

export type SchedulerType = typeof(setmetatable({} :: {
    _manifest: Manifest, _deps: Dependencies,
    _active: {[string]: ActiveCue}, _lastPlayed: {[string]: number},
    _phase: string, _destroyed: boolean,
}, Scheduler))

local function clamp01(value: number): number
    return math.clamp(value, 0, 1)
end

local function finite(value: number): boolean
    return value == value and value > -math.huge and value < math.huge
end

function Scheduler.new(manifest: Manifest, dependencies: Dependencies): SchedulerType
    assert(type(dependencies.now) == "function", "AudioScheduler requires now()")
    assert(type(dependencies.play) == "function", "AudioScheduler requires play()")
    assert(type(dependencies.setMix) == "function", "AudioScheduler requires setMix()")
    return setmetatable({
        _manifest = manifest, _deps = dependencies,
        _active = {}, _lastPlayed = {}, _phase = "Exploration", _destroyed = false,
    }, Scheduler)
end

function Scheduler.SetPhase(self: SchedulerType, phase: string, fadeSeconds: number?)
    if self._destroyed or self._phase == phase then return end
    local target = self._manifest.PhaseMix[phase]
    if not target then
        warn("[RUINED_SEASON Audio] Ignoring unknown phase: " .. phase)
        return
    end
    self._phase = phase
    self._deps.setMix({
        ambience = clamp01(target.ambience),
        music = clamp01(target.music),
        gameplay = clamp01(target.gameplay),
    }, math.max(0, fadeSeconds or 1.25))
end

function Scheduler.GetPhase(self: SchedulerType): string
    return self._phase
end

function Scheduler.CanPlay(self: SchedulerType, cueId: string): (boolean, string?)
    if self._destroyed then return false, "Destroyed" end
    local cue = self._manifest.GetCue(cueId)
    if not cue then return false, "UnknownCue" end
    if cue.assetId == "" or string.sub(cue.assetId, 1, 10) == "TODO_ASSET" then
        return false, "AssetNotApproved"
    end
    local now = self._deps.now()
    if not finite(now) then return false, "InvalidClock" end
    local previous = self._lastPlayed[cueId]
    if previous and now - previous < cue.cooldown then return false, "Cooldown" end
    local active = self._active[cueId]
    if active and active.count >= cue.maxConcurrent then return false, "ConcurrencyLimit" end
    return true, nil
end

function Scheduler.Play(self: SchedulerType, cueId: string, source: Instance?, options: {volumeScale: number?}?): (boolean, string?)
    local allowed, reason = self:CanPlay(cueId)
    if not allowed then return false, reason end
    local cue = self._manifest.GetCue(cueId)
    if not cue then return false, "UnknownCue" end

    local randomNumber = self._deps.randomNumber or math.random
    local speed = randomNumber(cue.playbackSpeedMin, cue.playbackSpeedMax)
    local volumeScale = options and options.volumeScale or 1
    local volume = clamp01(cue.volume * math.max(0, volumeScale))

    local active = self._active[cueId]
    if not active then
        active = {count = 0, lastStartedAt = 0}
        self._active[cueId] = active
    end
    active.count += 1
    active.lastStartedAt = self._deps.now()
    self._lastPlayed[cueId] = active.lastStartedAt

    local finished = false
    local function onFinished()
        if finished then return end
        finished = true
        local current = self._active[cueId]
        if current then
            current.count = math.max(0, current.count - 1)
            if current.count == 0 then self._active[cueId] = nil end
        end
    end

    local ok, accepted = pcall(self._deps.play, {
        cue = cue, source = source, volume = volume,
        playbackSpeed = speed, phase = self._phase,
    }, onFinished)

    if not ok or accepted ~= true then
        onFinished()
        return false, "PlaybackRejected"
    end

    -- Critical cues share their semantic caption/visual fallback with the same accepted event.
    if cue.caption and self._deps.onCaption then
        self._deps.onCaption(cue.caption, cue.id)
    end
    if cue.visualEquivalent and self._deps.onVisualEquivalent then
        self._deps.onVisualEquivalent(cue.visualEquivalent, cue.id)
    end
    return true, nil
end

function Scheduler.StopTracking(self: SchedulerType, cueId: string)
    -- Call only after the adapter has authoritatively stopped every instance for this cue.
    self._active[cueId] = nil
end

function Scheduler.GetSnapshot(self: SchedulerType): {[string]: any}
    local activeCounts = {}
    for cueId, state in pairs(self._active) do activeCounts[cueId] = state.count end
    return {
        phase = self._phase,
        activeCounts = activeCounts,
        trackedCooldowns = table.clone(self._lastPlayed),
        destroyed = self._destroyed,
    }
end

function Scheduler.Destroy(self: SchedulerType)
    if self._destroyed then return end
    self._destroyed = true
    table.clear(self._active)
    table.clear(self._lastPlayed)
end

return Scheduler
