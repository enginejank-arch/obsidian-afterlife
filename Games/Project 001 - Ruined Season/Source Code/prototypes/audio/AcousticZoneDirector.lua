-- RUINED_SEASON | AcousticZoneDirector
-- Client-side acoustic zone transitions for interiors, tunnels, halls, and open air.
-- Adds/reuses SoundGroup effects and smoothly blends zone profiles.
-- This module does not create audio assets. Integrate with zone detection via SetZone().

local AcousticZoneDirector = {}
AcousticZoneDirector.__index = AcousticZoneDirector

local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local DEFAULTS = {
    MasterWet = 0.55,
    TransitionTime = 1.8,
    DefaultGroupName = "RUINED_SEASON_World",
}

local PROFILES = {
    Outdoor = {
        DecayTime = 0.7,
        Density = 0.35,
        Diffusion = 0.45,
        WetLevel = -17,
        DryLevel = 0,
        HighCut = 18000,
    },
    SmallRoom = {
        DecayTime = 1.15,
        Density = 0.65,
        Diffusion = 0.72,
        WetLevel = -12,
        DryLevel = 0,
        HighCut = 10500,
    },
    LargeHall = {
        DecayTime = 2.8,
        Density = 0.82,
        Diffusion = 0.88,
        WetLevel = -8,
        DryLevel = 0,
        HighCut = 12500,
    },
    Tunnel = {
        DecayTime = 2.1,
        Density = 0.72,
        Diffusion = 0.5,
        WetLevel = -9,
        DryLevel = 0,
        HighCut = 7200,
    },
    SafeRoom = {
        DecayTime = 0.95,
        Density = 0.55,
        Diffusion = 0.7,
        WetLevel = -15,
        DryLevel = 0,
        HighCut = 14000,
    },
    Facility = {
        DecayTime = 1.65,
        Density = 0.78,
        Diffusion = 0.6,
        WetLevel = -11,
        DryLevel = 0,
        HighCut = 8500,
    },
}

local function tweenProperties(instance, properties, duration)
    TweenService:Create(
        instance,
        TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
        properties
    ):Play()
end

function AcousticZoneDirector.new(config)
    local self = setmetatable({}, AcousticZoneDirector)
    self.Config = table.clone(DEFAULTS)
    for key, value in pairs(config or {}) do
        self.Config[key] = value
    end

    self.Group = SoundService:FindFirstChild(self.Config.DefaultGroupName)
    if not self.Group then
        self.Group = Instance.new("SoundGroup")
        self.Group.Name = self.Config.DefaultGroupName
        self.Group.Parent = SoundService
    end

    self.Reverb = self.Group:FindFirstChild("RUINED_SEASON_Reverb")
    if not self.Reverb then
        self.Reverb = Instance.new("ReverbSoundEffect")
        self.Reverb.Name = "RUINED_SEASON_Reverb"
        self.Reverb.Parent = self.Group
    end

    self.Equalizer = self.Group:FindFirstChild("RUINED_SEASON_AcousticEQ")
    if not self.Equalizer then
        self.Equalizer = Instance.new("EqualizerSoundEffect")
        self.Equalizer.Name = "RUINED_SEASON_AcousticEQ"
        self.Equalizer.Parent = self.Group
    end

    self.CurrentZone = nil
    self.Destroyed = false
    self:SetZone("Outdoor", 0)
    return self
end

function AcousticZoneDirector:SetZone(zoneName, customTransition)
    if self.Destroyed then return false end
    local profile = PROFILES[zoneName]
    if not profile then
        warn("[RUINED_SEASON] Unknown acoustic profile:", zoneName)
        return false
    end

    self.CurrentZone = zoneName
    local duration = customTransition or self.Config.TransitionTime
    local wet = profile.WetLevel * math.clamp(self.Config.MasterWet, 0, 1)

    tweenProperties(self.Reverb, {
        DecayTime = profile.DecayTime,
        Density = profile.Density,
        Diffusion = profile.Diffusion,
        WetLevel = wet,
        DryLevel = profile.DryLevel,
    }, duration)

    tweenProperties(self.Equalizer, {
        HighGain = profile.HighCut >= 15000 and 0 or -2,
        MidGain = profile.HighCut <= 8000 and -4 or -1,
        LowGain = 0,
    }, duration)

    return true
end

function AcousticZoneDirector:SetWetIntensity(value)
    self.Config.MasterWet = math.clamp(tonumber(value) or 0, 0, 1)
    if self.CurrentZone then
        self:SetZone(self.CurrentZone, 0.25)
    end
end

function AcousticZoneDirector:GetCurrentZone()
    return self.CurrentZone
end

function AcousticZoneDirector:Destroy()
    if self.Destroyed then return end
    self.Destroyed = true
    -- Effects are retained on the shared SoundGroup so other systems are not disrupted.
    -- The owning audio bootstrap may remove the group when the entire audio stack shuts down.
end

return AcousticZoneDirector
