-- RUINED_SEASON | EnvironmentalSoundscape
-- Client-side adaptive ambience director for location, weather, threat pressure,
-- and world events. SoundIds are intentionally placeholders.
-- Place in a ModuleScript and call Start() from a client controller.

local EnvironmentalSoundscape = {}
EnvironmentalSoundscape.__index = EnvironmentalSoundscape

local SoundService = game:GetService("SoundService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local CONFIG = {
    MasterVolume = 0.7,
    FadeTime = 2.5,
    UpdateInterval = 0.25,
    ThreatDuck = 0.45,
    ZoneAttribute = "RUINED_SEASON_AmbienceZone",
    ThreatAttribute = "RUINED_SEASON_ThreatLevel",
    WeatherAttribute = "RUINED_SEASON_Weather",
}

local BANK = {
    GlobalDrone = "rbxassetid://0",
    Zones = {
        ForgottenValley = "rbxassetid://0",
        HollowForest = "rbxassetid://0",
        AbandonedFacility = "rbxassetid://0",
        SafeRoom = "rbxassetid://0",
        Unknown = "rbxassetid://0",
    },
    Weather = {
        Clear = "rbxassetid://0",
        Rain = "rbxassetid://0",
        Storm = "rbxassetid://0",
        Fog = "rbxassetid://0",
    },
    Threat = {
        Low = "rbxassetid://0",
        Medium = "rbxassetid://0",
        High = "rbxassetid://0",
        Critical = "rbxassetid://0",
    },
    Stingers = {
        DistantImpact = "rbxassetid://0",
        MetallicGroan = "rbxassetid://0",
        Whisper = "rbxassetid://0",
        PowerSurge = "rbxassetid://0",
    },
}

local function makeLoop(parent, name)
    local sound = Instance.new("Sound")
    sound.Name = name
    sound.Looped = true
    sound.Volume = 0
    sound.Parent = parent
    return sound
end

local function tier(value)
    if value >= 0.8 then return "Critical" end
    if value >= 0.55 then return "High" end
    if value >= 0.25 then return "Medium" end
    return "Low"
end

function EnvironmentalSoundscape.new(config)
    local self = setmetatable({}, EnvironmentalSoundscape)
    self.Config = table.clone(CONFIG)
    for key, value in pairs(config or {}) do
        self.Config[key] = value
    end

    self.Player = game:GetService("Players").LocalPlayer
    self.Folder = Instance.new("Folder")
    self.Folder.Name = "RUINED_SEASON_EnvironmentalAudio"
    self.Folder.Parent = SoundService

    self.ZoneLoop = makeLoop(self.Folder, "ZoneAmbience")
    self.WeatherLoop = makeLoop(self.Folder, "WeatherAmbience")
    self.ThreatLoop = makeLoop(self.Folder, "ThreatBed")
    self.GlobalLoop = makeLoop(self.Folder, "GlobalAtmosphere")

    self.ActiveZone = nil
    self.ActiveWeather = nil
    self.ActiveThreat = nil
    self.LastStingerAt = 0
    self.LastUpdateAt = 0
    self.Connections = {}
    self.Running = false
    self.Random = Random.new()

    return self
end

function EnvironmentalSoundscape:_fade(sound, target, duration)
    if not sound then return end
    local tween = TweenService:Create(
        sound,
        TweenInfo.new(duration or self.Config.FadeTime, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
        { Volume = target * self.Config.MasterVolume }
    )
    tween:Play()
end

function EnvironmentalSoundscape:_setLoop(sound, soundId, volume)
    if not soundId or soundId == "rbxassetid://0" then
        self:_fade(sound, 0)
        if sound.IsPlaying then
            task.delay(self.Config.FadeTime + 0.1, function()
                if sound and sound.Parent and sound.Volume <= 0.01 then
                    sound:Stop()
                end
            end)
        end
        return
    end

    if sound.SoundId ~= soundId then
        sound:Stop()
        sound.SoundId = soundId
        sound.TimePosition = 0
    end

    if not sound.IsPlaying then
        sound.Volume = 0
        sound:Play()
    end
    self:_fade(sound, volume)
end

function EnvironmentalSoundscape:_getAttributes()
    local character = self.Player.Character
    local zone = character and character:GetAttribute(self.Config.ZoneAttribute)
    local threat = character and character:GetAttribute(self.Config.ThreatAttribute)
    local weather = workspace:GetAttribute(self.Config.WeatherAttribute)

    if typeof(zone) ~= "string" or not BANK.Zones[zone] then
        zone = "Unknown"
    end
    if typeof(weather) ~= "string" or not BANK.Weather[weather] then
        weather = "Clear"
    end
    if typeof(threat) ~= "number" then
        threat = 0
    end

    return zone, weather, math.clamp(threat, 0, 1)
end

function EnvironmentalSoundscape:_refresh()
    local zone, weather, threat = self:_getAttributes()
    local threatTier = tier(threat)

    if zone ~= self.ActiveZone then
        self.ActiveZone = zone
        self:_setLoop(self.ZoneLoop, BANK.Zones[zone], zone == "SafeRoom" and 0.42 or 0.3)
    end

    if weather ~= self.ActiveWeather then
        self.ActiveWeather = weather
        local weatherVolume = weather == "Clear" and 0.08 or 0.3
        self:_setLoop(self.WeatherLoop, BANK.Weather[weather], weatherVolume)
    end

    if threatTier ~= self.ActiveThreat then
        self.ActiveThreat = threatTier
        local threatVolume = threat <= 0.05 and 0 or (0.08 + threat * 0.3)
        self:_setLoop(self.ThreatLoop, BANK.Threat[threatTier], threatVolume)
    end

    local duck = 1 - (threat * self.Config.ThreatDuck)
    self:_fade(self.ZoneLoop, (zone == "SafeRoom" and 0.42 or 0.3) * duck, self.Config.UpdateInterval)
    self:_fade(self.WeatherLoop, (weather == "Clear" and 0.08 or 0.3) * duck, self.Config.UpdateInterval)
end

function EnvironmentalSoundscape:PlayStinger(name, volume, cooldown)
    local soundId = BANK.Stingers[name]
    if not soundId or soundId == "rbxassetid://0" then
        return false
    end

    local now = os.clock()
    local waitTime = cooldown or 12
    if now - self.LastStingerAt < waitTime then
        return false
    end
    self.LastStingerAt = now

    local sound = Instance.new("Sound")
    sound.Name = "Stinger_" .. name
    sound.SoundId = soundId
    sound.Volume = math.clamp(volume or 0.45, 0, 1) * self.Config.MasterVolume
    sound.Parent = self.Folder
    sound.Ended:Connect(function()
        sound:Destroy()
    end)
    sound:Play()
    return true
end

function EnvironmentalSoundscape:PlayRandomWorldEvent()
    local choices = { "DistantImpact", "MetallicGroan", "Whisper", "PowerSurge" }
    local name = choices[self.Random:NextInteger(1, #choices)]
    return self:PlayStinger(name, 0.35, 18)
end

function EnvironmentalSoundscape:SetMasterVolume(value)
    self.Config.MasterVolume = math.clamp(value, 0, 1)
    self:_refresh()
end

function EnvironmentalSoundscape:Start()
    if self.Running then return end
    self.Running = true
    self:_refresh()

    table.insert(self.Connections, RunService.Heartbeat:Connect(function()
        local now = os.clock()
        if now - self.LastUpdateAt < self.Config.UpdateInterval then
            return
        end
        self.LastUpdateAt = now
        self:_refresh()
    end))
end

function EnvironmentalSoundscape:Stop()
    self.Running = false
    for _, sound in ipairs({
        self.ZoneLoop,
        self.WeatherLoop,
        self.ThreatLoop,
        self.GlobalLoop,
    }) do
        if sound then
            sound:Stop()
        end
    end
end

function EnvironmentalSoundscape:Destroy()
    self:Stop()
    for _, connection in ipairs(self.Connections) do
        connection:Disconnect()
    end
    self.Connections = {}
    if self.Folder then
        self.Folder:Destroy()
        self.Folder = nil
    end
end

return EnvironmentalSoundscape
