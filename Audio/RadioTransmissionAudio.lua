--!strict
-- AFTERLIFE Radio Transmission Audio
-- Client-side radio tuning, signal quality, static bursts, and transmission ducking.
-- Configure SoundIds with audio assets you own or are licensed to use.

local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local RadioTransmissionAudio = {}
RadioTransmissionAudio.__index = RadioTransmissionAudio

export type Config = {
    StaticLoopId: string,
    TuneCueId: string,
    SignalDropCueId: string,
    Parent: Instance?,
    MaxStaticVolume: number?,
    TransitionTime: number?,
}

local function makeSound(name: string, soundId: string, parent: Instance, looped: boolean): Sound
    local sound = Instance.new("Sound")
    sound.Name = name
    sound.SoundId = soundId
    sound.Looped = looped
    sound.Volume = 0
    sound.Parent = parent
    return sound
end

function RadioTransmissionAudio.new(config: Config)
    local parent = config.Parent or SoundService
    local self = setmetatable({}, RadioTransmissionAudio)

    self._static = makeSound("AFTERLIFE_RadioStatic", config.StaticLoopId, parent, true)
    self._tune = makeSound("AFTERLIFE_RadioTune", config.TuneCueId, parent, false)
    self._drop = makeSound("AFTERLIFE_RadioSignalDrop", config.SignalDropCueId, parent, false)
    self._maxStatic = math.clamp(config.MaxStaticVolume or 0.42, 0, 1)
    self._transitionTime = math.max(0.05, config.TransitionTime or 0.35)
    self._signal = 1
    self._transmitting = false
    self._destroyed = false
    self._staticTween = nil

    return self
end

function RadioTransmissionAudio:_fadeStatic(target: number)
    if self._staticTween then
        self._staticTween:Cancel()
    end

    self._staticTween = TweenService:Create(
        self._static,
        TweenInfo.new(self._transitionTime, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
        { Volume = target }
    )
    self._staticTween:Play()
end

function RadioTransmissionAudio:SetSignalStrength(value: number)
    if self._destroyed then return end

    local previous = self._signal
    self._signal = math.clamp(value, 0, 1)

    if previous > 0.15 and self._signal <= 0.15 then
        if self._drop.SoundId ~= "" and self._drop.SoundId ~= "rbxassetid://0" then
            self._drop:Play()
        end
    end

    local staticLevel = (1 - self._signal) ^ 1.7 * self._maxStatic
    if self._transmitting then
        staticLevel *= 0.55
    end

    if staticLevel > 0.005 and self._static.SoundId ~= "" and self._static.SoundId ~= "rbxassetid://0" then
        if not self._static.IsPlaying then self._static:Play() end
    end

    self:_fadeStatic(staticLevel)
    self._static.PlaybackSpeed = 0.88 + (1 - self._signal) * 0.28
end

function RadioTransmissionAudio:BeginTransmission()
    if self._destroyed or self._transmitting then return end
    self._transmitting = true

    if self._tune.SoundId ~= "" and self._tune.SoundId ~= "rbxassetid://0" then
        self._tune:Play()
    end

    self:_fadeStatic((1 - self._signal) ^ 1.7 * self._maxStatic * 0.55)
end

function RadioTransmissionAudio:EndTransmission()
    if self._destroyed or not self._transmitting then return end
    self._transmitting = false
    self:SetSignalStrength(self._signal)
end

function RadioTransmissionAudio:PlayChannelChange()
    if self._destroyed then return end
    if self._tune.SoundId ~= "" and self._tune.SoundId ~= "rbxassetid://0" then
        self._tune:Play()
    end
end

function RadioTransmissionAudio:BindSignalAttribute(instance: Instance, attributeName: string?)
    local name = attributeName or "RadioSignal"
    local function update()
        local value = instance:GetAttribute(name)
        if typeof(value) == "number" then
            self:SetSignalStrength(value)
        end
    end

    update()
    return instance:GetAttributeChangedSignal(name):Connect(update)
end

function RadioTransmissionAudio:Destroy()
    if self._destroyed then return end
    self._destroyed = true

    if self._staticTween then self._staticTween:Cancel() end
    for _, sound in ipairs({ self._static, self._tune, self._drop }) do
        sound:Stop()
        sound:Destroy()
    end
end

return RadioTransmissionAudio
