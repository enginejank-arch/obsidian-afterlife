-- RUINED_SEASON | ThreatAudioDirector
-- Reactive danger cues for detection, pursuit, search, near-miss, and escape.
-- Client-side presentation only. Drive state changes from authoritative game events.
-- Replace placeholder SoundIds with owned or properly licensed Roblox audio assets.

local ThreatAudioDirector = {}
ThreatAudioDirector.__index = ThreatAudioDirector

local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local CONFIG = {
    MasterVolume = 0.82,
    FadeTime = 0.45,
    MinCueGap = 0.35,
    NearMissCooldown = 4,
    SearchPulseCooldown = 7,
    DistanceNear = 18,
    DistanceMid = 55,
    DistanceFar = 110,
}

local IDS = {
    Detection = "rbxassetid://0",
    PursuitStart = "rbxassetid://0",
    PursuitLoop = "rbxassetid://0",
    PursuitEnd = "rbxassetid://0",
    SearchLoop = "rbxassetid://0",
    NearMiss = "rbxassetid://0",
    HiddenBreath = "rbxassetid://0",
    WarningPulse = "rbxassetid://0",
    LostTarget = "rbxassetid://0",
    DangerSting = "rbxassetid://0",
}

local function newSound(parent, name, id, looped)
    local sound = Instance.new("Sound")
    sound.Name = name
    sound.SoundId = id
    sound.Looped = looped or false
    sound.Volume = 0
    sound.Parent = parent
    return sound
end

local function fade(sound, volume, duration)
    if not sound or not sound.Parent then return end
    TweenService:Create(
        sound,
        TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
        { Volume = volume }
    ):Play()
end

function ThreatAudioDirector.new(config)
    local self = setmetatable({}, ThreatAudioDirector)
    self.Config = table.clone(CONFIG)
    for key, value in pairs(config or {}) do
        self.Config[key] = value
    end

    self.Folder = Instance.new("Folder")
    self.Folder.Name = "RUINED_SEASON_ThreatAudio"
    self.Folder.Parent = SoundService

    self.Detection = newSound(self.Folder, "DetectionCue", IDS.Detection)
    self.PursuitStart = newSound(self.Folder, "PursuitStart", IDS.PursuitStart)
    self.PursuitLoop = newSound(self.Folder, "PursuitLoop", IDS.PursuitLoop, true)
    self.PursuitEnd = newSound(self.Folder, "PursuitEnd", IDS.PursuitEnd)
    self.SearchLoop = newSound(self.Folder, "SearchLoop", IDS.SearchLoop, true)
    self.HiddenBreath = newSound(self.Folder, "HiddenBreath", IDS.HiddenBreath, true)
    self.WarningPulse = newSound(self.Folder, "WarningPulse", IDS.WarningPulse, true)
    self.LostTarget = newSound(self.Folder, "LostTarget", IDS.LostTarget)
    self.DangerSting = newSound(self.Folder, "DangerSting", IDS.DangerSting)
    self.NearMiss = newSound(self.Folder, "NearMiss", IDS.NearMiss)

    self.State = "Calm"
    self.LastCueAt = {}
    self.LastNearMissAt = -math.huge
    self.Destroyed = false
    return self
end

function ThreatAudioDirector:_play(sound, volume, playbackSpeed)
    if self.Destroyed or not sound or sound.SoundId == "rbxassetid://0" then
        return false
    end
    sound:Stop()
    sound.Volume = math.clamp(volume, 0, 1) * self.Config.MasterVolume
    sound.PlaybackSpeed = playbackSpeed or 1
    sound:Play()
    return true
end

function ThreatAudioDirector:_loop(sound, volume, playbackSpeed)
    if self.Destroyed or not sound then return end
    if sound.SoundId == "rbxassetid://0" then
        sound:Stop()
        return
    end
    sound.PlaybackSpeed = playbackSpeed or 1
    if not sound.IsPlaying then
        sound.Volume = 0
        sound:Play()
    end
    fade(sound, math.clamp(volume, 0, 1) * self.Config.MasterVolume, self.Config.FadeTime)
end

function ThreatAudioDirector:_stopLoop(sound)
    if sound and sound.IsPlaying then
        fade(sound, 0, self.Config.FadeTime)
        task.delay(self.Config.FadeTime + 0.05, function()
            if sound.Parent and sound.Volume <= 0.02 then
                sound:Stop()
            end
        end)
    end
end

function ThreatAudioDirector:_cooldown(key, duration)
    local now = os.clock()
    if now - (self.LastCueAt[key] or -math.huge) < duration then
        return false
    end
    self.LastCueAt[key] = now
    return true
end

function ThreatAudioDirector:SetState(state, distance)
    if self.Destroyed then return end
    local allowed = {
        Calm = true,
        Detected = true,
        Searching = true,
        Pursuit = true,
        Hidden = true,
        Escaped = true,
    }
    if not allowed[state] then return end

    distance = math.max(0, tonumber(distance) or self.Config.DistanceFar)
    local previous = self.State
    self.State = state

    if state == "Detected" and previous ~= "Detected" then
        self:_play(self.Detection, 0.9)
        self:_play(self.DangerSting, 0.72)
    elseif state == "Pursuit" and previous ~= "Pursuit" then
        self:_play(self.PursuitStart, 0.9)
        self:_loop(self.PursuitLoop, 0.5, 1)
    elseif previous == "Pursuit" and state ~= "Pursuit" then
        self:_stopLoop(self.PursuitLoop)
        if state == "Escaped" then
            self:_play(self.PursuitEnd, 0.8)
        else
            self:_play(self.LostTarget, 0.55)
        end
    end

    if state == "Searching" then
        self:_loop(self.SearchLoop, 0.38, 1)
    else
        self:_stopLoop(self.SearchLoop)
    end

    if state == "Hidden" then
        self:_loop(self.HiddenBreath, 0.28, 1)
    else
        self:_stopLoop(self.HiddenBreath)
    end

    if state == "Detected" or state == "Searching" or state == "Pursuit" then
        local intensity = distance <= self.Config.DistanceNear and 0.75
            or (distance <= self.Config.DistanceMid and 0.42 or 0.2)
        local rate = distance <= self.Config.DistanceNear and 1.18
            or (distance <= self.Config.DistanceMid and 1.05 or 0.92)
        self:_loop(self.WarningPulse, intensity, rate)
    else
        self:_stopLoop(self.WarningPulse)
    end
end

function ThreatAudioDirector:PlayNearMiss()
    local now = os.clock()
    if now - self.LastNearMissAt < self.Config.NearMissCooldown then
        return false
    end
    self.LastNearMissAt = now
    return self:_play(self.NearMiss, 0.95)
end

function ThreatAudioDirector:PlaySearchPulse()
    if not self:_cooldown("SearchPulse", self.Config.SearchPulseCooldown) then
        return false
    end
    return self:_play(self.DangerSting, 0.45, 0.92)
end

function ThreatAudioDirector:SetMasterVolume(value)
    self.Config.MasterVolume = math.clamp(tonumber(value) or 0, 0, 1)
    local activeLoops = {
        self.PursuitLoop,
        self.SearchLoop,
        self.HiddenBreath,
        self.WarningPulse,
    }
    for _, sound in ipairs(activeLoops) do
        if sound.IsPlaying then
            sound.Volume = sound.Volume * self.Config.MasterVolume
        end
    end
end

function ThreatAudioDirector:Stop()
    for _, sound in ipairs(self.Folder:GetChildren()) do
        if sound:IsA("Sound") then
            sound:Stop()
        end
    end
    self.State = "Calm"
end

function ThreatAudioDirector:Destroy()
    if self.Destroyed then return end
    self.Destroyed = true
    self:Stop()
    if self.Folder then
        self.Folder:Destroy()
        self.Folder = nil
    end
    table.clear(self.LastCueAt)
end

return ThreatAudioDirector
