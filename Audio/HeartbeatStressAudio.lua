-- AFTERLIFE: HeartbeatStressAudio
-- Client-side heartbeat layer driven by normalized stress and threat intensity.
-- Replace placeholder SoundIds with audio assets you own or are licensed to use.

local HeartbeatStressAudio = {}
HeartbeatStressAudio.__index = HeartbeatStressAudio

local DEFAULTS = {
    SoundId = "rbxassetid://0",
    MinInterval = 0.42,
    MaxInterval = 1.18,
    MinPlaybackSpeed = 0.88,
    MaxPlaybackSpeed = 1.22,
    MinVolume = 0.08,
    MaxVolume = 0.72,
    FadeTime = 0.35,
    StressSmoothing = 5,
    ThreatWeight = 0.65,
    StressWeight = 0.35,
    MaxDistance = 0,
    Looped = true,
    SoundName = "AFTERLIFE_Heartbeat",
}

local function clamp01(value)
    return math.clamp(tonumber(value) or 0, 0, 1)
end

local function approach(current, target, amount)
    if current < target then
        return math.min(current + amount, target)
    end
    return math.max(current - amount, target)
end

function HeartbeatStressAudio.new(config)
    config = config or {}
    local self = setmetatable({}, HeartbeatStressAudio)
    self.Config = table.clone(DEFAULTS)
    for key, value in pairs(config) do
        self.Config[key] = value
    end

    self.Sound = Instance.new("Sound")
    self.Sound.Name = self.Config.SoundName
    self.Sound.SoundId = self.Config.SoundId
    self.Sound.Looped = self.Config.Looped
    self.Sound.Volume = 0
    self.Sound.RollOffMaxDistance = self.Config.MaxDistance
    self.Sound.Parent = self.Config.Parent or game:GetService("SoundService")

    self.Stress = 0
    self.TargetStress = 0
    self.Enabled = true
    self.Destroyed = false
    self._connections = {}

    return self
end

function HeartbeatStressAudio:SetStress(stress)
    if self.Destroyed then return end
    self.TargetStress = clamp01(stress)
end

function HeartbeatStressAudio:SetThreatIntensity(intensity)
    if self.Destroyed then return end
    self.ThreatIntensity = clamp01(intensity)
end

function HeartbeatStressAudio:SetEnabled(enabled)
    self.Enabled = enabled == true
    if not self.Enabled and self.Sound then
        self.Sound:Stop()
        self.Sound.Volume = 0
    end
end

function HeartbeatStressAudio:BindAttributes(instance, stressAttribute, threatAttribute)
    if self.Destroyed or not instance then return end
    stressAttribute = stressAttribute or "Stress"
    threatAttribute = threatAttribute or "ThreatIntensity"

    local function refresh()
        self:SetStress(instance:GetAttribute(stressAttribute) or 0)
        self:SetThreatIntensity(instance:GetAttribute(threatAttribute) or 0)
    end

    refresh()
    table.insert(self._connections, instance:GetAttributeChangedSignal(stressAttribute):Connect(refresh))
    table.insert(self._connections, instance:GetAttributeChangedSignal(threatAttribute):Connect(refresh))
end

function HeartbeatStressAudio:Update(deltaTime)
    if self.Destroyed or not self.Enabled then return end
    deltaTime = math.max(tonumber(deltaTime) or 0, 0)

    local config = self.Config
    local threat = clamp01(self.ThreatIntensity or 0)
    local combined = clamp01(
        self.TargetStress * config.StressWeight
        + threat * config.ThreatWeight
    )

    local smoothing = math.max(config.StressSmoothing, 0.01)
    self.Stress = approach(self.Stress, combined, deltaTime * smoothing)

    local interval = config.MaxInterval
        + (config.MinInterval - config.MaxInterval) * self.Stress
    local speed = config.MinPlaybackSpeed
        + (config.MaxPlaybackSpeed - config.MinPlaybackSpeed) * self.Stress
    local targetVolume = config.MinVolume
        + (config.MaxVolume - config.MinVolume) * self.Stress

    self.Sound.PlaybackSpeed = speed
    self.Sound.Volume = approach(self.Sound.Volume, targetVolume, deltaTime / math.max(config.FadeTime, 0.01))

    if self.Stress <= 0.015 and self.Sound.IsPlaying then
        self.Sound:Stop()
    elseif self.Stress > 0.015 and not self.Sound.IsPlaying then
        self.Sound:Play()
    end

    -- Heartbeat is represented by a looped, authored heartbeat asset. PlaybackSpeed
    -- tightens the rhythm as stress rises without spawning overlapping instances.
    self.Sound:SetAttribute("HeartbeatInterval", interval)
end

function HeartbeatStressAudio:Reset()
    self.TargetStress = 0
    self.ThreatIntensity = 0
end

function HeartbeatStressAudio:Destroy()
    if self.Destroyed then return end
    self.Destroyed = true

    for _, connection in ipairs(self._connections) do
        connection:Disconnect()
    end
    table.clear(self._connections)

    if self.Sound then
        self.Sound:Stop()
        self.Sound:Destroy()
        self.Sound = nil
    end
end

return HeartbeatStressAudio
