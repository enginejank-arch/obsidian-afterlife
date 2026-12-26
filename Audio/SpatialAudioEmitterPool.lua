--!strict
-- AFTERLIFE Spatial Audio Emitter Pool
-- Reusable positional one-shot audio with concurrency limits and priority stealing.
-- Replace placeholder SoundIds with owned or properly licensed Roblox assets.

local Debris = game:GetService("Debris")

local SpatialAudioEmitterPool = {}
SpatialAudioEmitterPool.__index = SpatialAudioEmitterPool

export type Cue = {
    SoundId: string,
    Volume: number?,
    PlaybackSpeed: number?,
    MinDistance: number?,
    MaxDistance: number?,
    Priority: number?,
}

export type Config = {
    Parent: Instance?,
    Capacity: number?,
    DefaultMinDistance: number?,
    DefaultMaxDistance: number?,
    DefaultVolume: number?,
}

local function createEmitter(parent: Instance): Sound
    local sound = Instance.new("Sound")
    sound.Name = "AFTERLIFE_PooledEmitter"
    sound.RollOffMode = Enum.RollOffMode.InverseTapered
    sound.Parent = parent
    return sound
end

function SpatialAudioEmitterPool.new(config: Config?)
    local settings = config or {}
    local self = setmetatable({}, SpatialAudioEmitterPool)

    self._parent = settings.Parent or workspace
    self._capacity = math.max(1, settings.Capacity or 24)
    self._minDistance = settings.DefaultMinDistance or 8
    self._maxDistance = settings.DefaultMaxDistance or 110
    self._defaultVolume = settings.DefaultVolume or 0.7
    self._emitters = {}
    self._active = {}
    self._destroyed = false

    for _ = 1, self._capacity do
        table.insert(self._emitters, createEmitter(self._parent))
    end

    return self
end

function SpatialAudioEmitterPool:_release(sound: Sound)
    self._active[sound] = nil
    sound:Stop()
    sound.SoundId = ""
    sound.Volume = 0
    sound.PlaybackSpeed = 1
    sound.TimePosition = 0
    sound.Parent = self._parent
end

function SpatialAudioEmitterPool:_acquire(priority: number): Sound?
    for _, sound in ipairs(self._emitters) do
        if not self._active[sound] then
            return sound
        end
    end

    local weakestSound: Sound? = nil
    local weakestPriority = math.huge
    local oldestStart = math.huge

    for sound, data in pairs(self._active) do
        if data.Priority < weakestPriority
            or (data.Priority == weakestPriority and data.StartedAt < oldestStart) then
            weakestSound = sound
            weakestPriority = data.Priority
            oldestStart = data.StartedAt
        end
    end

    if weakestSound and priority > weakestPriority then
        self:_release(weakestSound)
        return weakestSound
    end

    return nil
end

function SpatialAudioEmitterPool:PlayAt(position: Vector3, cue: Cue): Sound?
    if self._destroyed or cue.SoundId == "" or cue.SoundId == "rbxassetid://0" then
        return nil
    end

    local priority = cue.Priority or 1
    local sound = self:_acquire(priority)
    if not sound then
        return nil
    end

    local anchor = Instance.new("Part")
    anchor.Name = "AFTERLIFE_AudioAnchor"
    anchor.Size = Vector3.new(0.1, 0.1, 0.1)
    anchor.Transparency = 1
    anchor.Anchored = true
    anchor.CanCollide = false
    anchor.CanTouch = false
    anchor.CanQuery = false
    anchor.CFrame = CFrame.new(position)
    anchor.Parent = workspace

    sound.Parent = anchor
    sound.SoundId = cue.SoundId
    sound.Volume = math.max(0, cue.Volume or self._defaultVolume)
    sound.PlaybackSpeed = math.clamp(cue.PlaybackSpeed or 1, 0.5, 2)
    sound.RollOffMinDistance = cue.MinDistance or self._minDistance
    sound.RollOffMaxDistance = math.max(
        sound.RollOffMinDistance,
        cue.MaxDistance or self._maxDistance
    )

    self._active[sound] = {
        Priority = priority,
        StartedAt = os.clock(),
        Anchor = anchor,
    }

    sound:Play()

    local endedConnection
    endedConnection = sound.Ended:Connect(function()
        if endedConnection then
            endedConnection:Disconnect()
        end
        local data = self._active[sound]
        if data and data.Anchor == anchor then
            self:_release(sound)
            anchor:Destroy()
        end
    end)

    Debris:AddItem(anchor, 30)
    return sound
end

function SpatialAudioEmitterPool:StopAll()
    for sound, data in pairs(self._active) do
        self:_release(sound)
        if data.Anchor and data.Anchor.Parent then
            data.Anchor:Destroy()
        end
    end
end

function SpatialAudioEmitterPool:GetActiveCount(): number
    local count = 0
    for _ in pairs(self._active) do
        count += 1
    end
    return count
end

function SpatialAudioEmitterPool:Destroy()
    if self._destroyed then
        return
    end
    self._destroyed = true
    self:StopAll()

    for _, sound in ipairs(self._emitters) do
        sound:Destroy()
    end

    table.clear(self._emitters)
    table.clear(self._active)
end

return SpatialAudioEmitterPool
