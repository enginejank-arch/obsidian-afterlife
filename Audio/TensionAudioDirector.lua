--!strict
-- AFTERLIFE Procedural Audio Tension Director
-- Generates a continuously modulated tension bed from Roblox oscillator-like
-- Sound objects supplied by the project. This module does not synthesize raw
-- waveforms: configure licensed loop assets for DroneSoundId and PulseSoundId.
-- Intended for client-side use. Call SetTension(0..1) as gameplay pressure changes.

local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local TensionAudioDirector = {}
TensionAudioDirector.__index = TensionAudioDirector

export type Config = {
    DroneSoundId: string,
    PulseSoundId: string,
    Parent: Instance?,
    MaxVolume: number?,
    UpdateRate: number?,
    LowTensionCutoff: number?,
    HighTensionCutoff: number?,
}

local function createLoop(name: string, soundId: string, parent: Instance): Sound
    local sound = Instance.new("Sound")
    sound.Name = name
    sound.SoundId = soundId
    sound.Looped = true
    sound.Volume = 0
    sound.Parent = parent
    return sound
end

function TensionAudioDirector.new(config: Config)
    local parent = config.Parent or SoundService
    local self = setmetatable({}, TensionAudioDirector)

    self._drone = createLoop("AFTERLIFE_TensionDrone", config.DroneSoundId, parent)
    self._pulse = createLoop("AFTERLIFE_TensionPulse", config.PulseSoundId, parent)
    self._maxVolume = math.clamp(config.MaxVolume or 0.55, 0, 1)
    self._updateRate = math.max(0.03, config.UpdateRate or 0.12)
    self._lowCutoff = math.clamp(config.LowTensionCutoff or 0.18, 0, 1)
    self._highCutoff = math.clamp(config.HighTensionCutoff or 0.62, 0, 1)
    self._tension = 0
    self._enabled = true
    self._destroyed = false
    self._elapsed = 0
    self._connection = RunService.Heartbeat:Connect(function(dt)
        self._elapsed += dt
        if self._elapsed >= self._updateRate then
            self._elapsed = 0
            self:_apply()
        end
    end)

    if self._drone.SoundId ~= "" and self._drone.SoundId ~= "rbxassetid://0" then
        self._drone:Play()
    end
    if self._pulse.SoundId ~= "" and self._pulse.SoundId ~= "rbxassetid://0" then
        self._pulse:Play()
    end

    return self
end

function TensionAudioDirector:SetTension(value: number)
    if self._destroyed then return end
    self._tension = math.clamp(value, 0, 1)
end

function TensionAudioDirector:SetEnabled(enabled: boolean)
    self._enabled = enabled
    if not enabled then
        self._drone.Volume = 0
        self._pulse.Volume = 0
    else
        self:_apply()
    end
end

function TensionAudioDirector:_apply()
    if self._destroyed or not self._enabled then return end

    local tension = self._tension
    local droneTarget = 0
    local pulseTarget = 0

    if tension > self._lowCutoff then
        local normalized = (tension - self._lowCutoff) / (1 - self._lowCutoff)
        droneTarget = self._maxVolume * math.clamp(normalized, 0, 1) ^ 1.25
    end

    if tension > self._highCutoff then
        local normalized = (tension - self._highCutoff) / (1 - self._highCutoff)
        pulseTarget = self._maxVolume * 0.38 * math.clamp(normalized, 0, 1) ^ 1.7
    end

    local droneTween = TweenService:Create(
        self._drone,
        TweenInfo.new(self._updateRate * 1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
        { Volume = droneTarget }
    )
    local pulseTween = TweenService:Create(
        self._pulse,
        TweenInfo.new(self._updateRate * 1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
        { Volume = pulseTarget }
    )
    droneTween:Play()
    pulseTween:Play()

    self._drone.PlaybackSpeed = 0.92 + tension * 0.12
    self._pulse.PlaybackSpeed = 0.88 + tension * 0.2
end

function TensionAudioDirector:BindToAttribute(instance: Instance, attributeName: string?)
    local name = attributeName or "ThreatIntensity"
    local function update()
        local value = instance:GetAttribute(name)
        if typeof(value) == "number" then self:SetTension(value) end
    end
    update()
    return instance:GetAttributeChangedSignal(name):Connect(update)
end

function TensionAudioDirector:Destroy()
    if self._destroyed then return end
    self._destroyed = true
    if self._connection then self._connection:Disconnect() end
    self._drone:Stop()
    self._pulse:Stop()
    self._drone:Destroy()
    self._pulse:Destroy()
end

return TensionAudioDirector
