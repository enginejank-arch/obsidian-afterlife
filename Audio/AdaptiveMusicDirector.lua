--!strict
-- AFTERLIFE Adaptive Music Director
-- Place as a ModuleScript in ReplicatedStorage or ServerScriptService.
-- Configure owned/licensed Roblox audio asset IDs before enabling playback.

local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local AdaptiveMusicDirector = {}
AdaptiveMusicDirector.__index = AdaptiveMusicDirector

export type TrackDefinition = {
    SoundId: string,
    Volume: number?,
    PlaybackSpeed: number?,
    Looped: boolean?,
}

export type Config = {
    Tracks: {[string]: TrackDefinition},
    FadeTime: number?,
    MasterVolume: number?,
    AttributeName: string?,
}

local DEFAULT_TRACKS: {[string]: TrackDefinition} = {
    Exploration = { SoundId = "rbxassetid://0", Volume = 0.45, Looped = true },
    Unease = { SoundId = "rbxassetid://0", Volume = 0.5, Looped = true },
    Threat = { SoundId = "rbxassetid://0", Volume = 0.58, Looped = true },
    Pursuit = { SoundId = "rbxassetid://0", Volume = 0.65, Looped = true },
    LastStand = { SoundId = "rbxassetid://0", Volume = 0.7, Looped = true },
}

local VALID_STATES = {
    Exploration = true,
    Unease = true,
    Threat = true,
    Pursuit = true,
    LastStand = true,
    Silent = true,
}

local function makeSound(name: string, definition: TrackDefinition): Sound
    local sound = Instance.new("Sound")
    sound.Name = "AFTERLIFE_Music_" .. name
    sound.SoundId = definition.SoundId
    sound.Volume = 0
    sound.Looped = definition.Looped ~= false
    sound.PlaybackSpeed = definition.PlaybackSpeed or 1
    sound.Parent = SoundService
    return sound
end

function AdaptiveMusicDirector.new(config: Config?)
    local self = setmetatable({}, AdaptiveMusicDirector)
    local settings = config or {}
    self._tracks = settings.Tracks or DEFAULT_TRACKS
    self._fadeTime = math.max(0.1, settings.FadeTime or 2.5)
    self._masterVolume = math.clamp(settings.MasterVolume or 1, 0, 1)
    self._attributeName = settings.AttributeName or "AfterlifeMusicState"
    self._sounds = {}
    self._tweens = {}
    self._currentState = "Silent"
    self._destroyed = false
    self._generation = 0

    for name, definition in pairs(self._tracks) do
        self._sounds[name] = makeSound(name, definition)
    end

    return self
end

function AdaptiveMusicDirector:_fade(sound: Sound, targetVolume: number, duration: number)
    local previous = self._tweens[sound]
    if previous then
        previous:Cancel()
    end

    local tween = TweenService:Create(
        sound,
        TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
        { Volume = targetVolume }
    )
    self._tweens[sound] = tween
    tween:Play()
    return tween
end

function AdaptiveMusicDirector:SetState(state: string, intensity: number?)
    if self._destroyed or not VALID_STATES[state] then
        return false
    end

    intensity = math.clamp(intensity or 1, 0, 1)
    self._generation += 1
    local generation = self._generation
    self._currentState = state

    for name, sound in pairs(self._sounds) do
        local definition = self._tracks[name]
        local isTarget = name == state
        local baseVolume = definition.Volume or 0.5
        local targetVolume = if isTarget then baseVolume * intensity * self._masterVolume else 0

        if isTarget and not sound.IsPlaying then
            sound:Play()
        end

        local tween = self:_fade(sound, targetVolume, self._fadeTime)
        if not isTarget then
            task.spawn(function()
                tween.Completed:Wait()
                if generation == self._generation and sound.Volume <= 0.001 and sound.IsPlaying then
                    sound:Stop()
                end
            end)
        end
    end

    return true
end

function AdaptiveMusicDirector:SetIntensity(intensity: number)
    if self._currentState == "Silent" then
        return
    end
    self:SetState(self._currentState, intensity)
end

function AdaptiveMusicDirector:SetMasterVolume(volume: number)
    self._masterVolume = math.clamp(volume, 0, 1)
    if self._currentState ~= "Silent" then
        self:SetState(self._currentState, 1)
    end
end

function AdaptiveMusicDirector:BindToAttribute(instance: Instance)
    local function apply()
        local state = instance:GetAttribute(self._attributeName)
        if typeof(state) == "string" and VALID_STATES[state] then
            self:SetState(state)
        end
    end

    apply()
    local connection = instance:GetAttributeChangedSignal(self._attributeName):Connect(apply)
    return connection
end

function AdaptiveMusicDirector:GetState(): string
    return self._currentState
end

function AdaptiveMusicDirector:Destroy()
    if self._destroyed then
        return
    end
    self._destroyed = true
    self._generation += 1

    for sound, tween in pairs(self._tweens) do
        tween:Cancel()
        sound:Stop()
        sound:Destroy()
    end
    self._tweens = {}
    self._sounds = {}
end

return AdaptiveMusicDirector
