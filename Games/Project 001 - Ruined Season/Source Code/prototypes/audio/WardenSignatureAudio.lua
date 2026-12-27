--!strict
-- RUINED_SEASON: Warden Signature Audio Director
-- Vault-only Luau source. This module defines playback behavior and sound identity.
-- It does NOT synthesize or contain recordings. Replace all placeholder IDs with
-- original commissioned recordings or properly licensed Roblox audio assets.
--
-- Intended integration:
--   local WardenAudio = require(path.To.WardenSignatureAudio)
--   WardenAudio:Init()
--   WardenAudio:SetState("Stalking")
--   WardenAudio:SetDistance(62, 180)
--   WardenAudio:PlayAttackTelegraph()
--   WardenAudio:PlayAttackImpact()
--   WardenAudio:SetState("Dormant")
--
-- Keep all gameplay-critical warnings paired with visual/text cues.
-- Run on the client. Server should replicate validated Warden state, not Sound objects.

local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

type SoundSpec = {
    Id: string,
    Volume: number,
    Loop: boolean?,
    Speed: number?,
    Group: string,
}

local CONFIG = {
    Master = 0.78,
    Presence = 0.34,
    Stalking = 0.42,
    Pursuit = 0.50,
    Stinger = 0.72,
    FadeIn = 0.7,
    FadeOut = 0.9,
    TelegraphCooldown = 1.1,
    ImpactCooldown = 0.45,
    StateCooldown = 0.35,
    DistanceNear = 0.22,
    DistanceMid = 0.58,
    DistanceHysteresis = 0.045,
}

-- Sound palette:
-- Presence: bowed metal + low room resonance, no recognizable melody.
-- Stalking: irregular breath-like noise + distant hollow footfall.
-- Pursuit: pulsing low drone + thin unstable harmonic.
-- Telegraph: inhale swell followed by a distinct dry warning transient.
-- Impact: short low body with a restrained tearing/air-release texture.
local SOUND_SPECS: {[string]: SoundSpec} = {
    PresenceDrone = { Id = "rbxassetid://0", Volume = 0.24, Loop = true, Group = "Presence" },
    PresenceMetal = { Id = "rbxassetid://0", Volume = 0.14, Loop = true, Group = "Presence" },
    StalkingBreath = { Id = "rbxassetid://0", Volume = 0.22, Loop = true, Group = "Stalking" },
    StalkingFootfall = { Id = "rbxassetid://0", Volume = 0.16, Loop = true, Group = "Stalking" },
    PursuitPulse = { Id = "rbxassetid://0", Volume = 0.30, Loop = true, Group = "Pursuit" },
    PursuitHarmonic = { Id = "rbxassetid://0", Volume = 0.13, Loop = true, Group = "Pursuit" },
    TelegraphSwell = { Id = "rbxassetid://0", Volume = 0.55, Group = "Stinger" },
    TelegraphClick = { Id = "rbxassetid://0", Volume = 0.46, Group = "Stinger" },
    AttackImpact = { Id = "rbxassetid://0", Volume = 0.58, Group = "Stinger" },
    VanishRelease = { Id = "rbxassetid://0", Volume = 0.36, Group = "Stinger" },
    LostPlayerSearch = { Id = "rbxassetid://0", Volume = 0.20, Loop = true, Group = "Stalking" },
}

local GROUP_BASE = {
    Presence = CONFIG.Presence,
    Stalking = CONFIG.Stalking,
    Pursuit = CONFIG.Pursuit,
    Stinger = CONFIG.Stinger,
}

local VALID_STATES = {
    Dormant = true,
    Presence = true,
    Stalking = true,
    Pursuit = true,
    Searching = true,
}

local Director = {}
Director.__index = Director

local function configured(id: string): boolean
    return id ~= "" and id ~= "rbxassetid://0"
end

local function makeFolder(parent: Instance, name: string): Folder
    local existing = parent:FindFirstChild(name)
    if existing and existing:IsA("Folder") then
        return existing
    end
    local folder = Instance.new("Folder")
    folder.Name = name
    folder.Parent = parent
    return folder
end

local function now(): number
    return os.clock()
end

function Director.new()
    local self = setmetatable({}, Director)
    self._initialized = false
    self._sounds = {} :: {[string]: Sound}
    self._groups = {} :: {[string]: SoundGroup}
    self._state = "Dormant"
    self._distanceBand = "Far"
    self._lastTelegraph = -math.huge
    self._lastImpact = -math.huge
    self._stateChangedAt = 0
    self._master = CONFIG.Master
    self._tweens = {} :: {[string]: Tween}
    return self
end

function Director:Init()
    if self._initialized then
        return self
    end

    local root = makeFolder(SoundService, "RUINED_SEASON_WardenAudio")
    for groupName, baseVolume in pairs(GROUP_BASE) do
        local group = Instance.new("SoundGroup")
        group.Name = "Warden_" .. groupName
        group.Volume = baseVolume * self._master
        group.Parent = SoundService
        self._groups[groupName] = group
    end

    for soundName, spec in pairs(SOUND_SPECS) do
        if configured(spec.Id) then
            local sound = Instance.new("Sound")
            sound.Name = soundName
            sound.SoundId = spec.Id
            sound.Volume = 0
            sound.Looped = spec.Loop == true
            sound.PlaybackSpeed = spec.Speed or 1
            sound.SoundGroup = self._groups[spec.Group]
            sound.Parent = root
            self._sounds[soundName] = sound
        end
    end

    self._initialized = true
    self:SetState("Dormant")
    return self
end

function Director:_fade(soundName: string, target: number, duration: number?)
    local sound = self._sounds[soundName]
    local spec = SOUND_SPECS[soundName]
    if not sound or not spec then
        return
    end

    local oldTween = self._tweens[soundName]
    if oldTween then
        oldTween:Cancel()
    end

    if target > 0 and not sound.IsPlaying then
        sound.Volume = 0
        sound:Play()
    end

    local tween = TweenService:Create(
        sound,
        TweenInfo.new(duration or CONFIG.FadeIn, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
        { Volume = spec.Volume * target }
    )
    self._tweens[soundName] = tween
    tween:Play()

    if target <= 0 then
        tween.Completed:Once(function()
            if sound.Volume <= 0.01 and sound.IsPlaying then
                sound:Stop()
            end
        end)
    end
end

function Director:_setLoop(soundName: string, enabled: boolean, scale: number?)
    self:_fade(soundName, enabled and (scale or 1) or 0, enabled and CONFIG.FadeIn or CONFIG.FadeOut)
end

function Director:_stopGroup(groupName: string)
    local specGroup = groupName
    for soundName, spec in pairs(SOUND_SPECS) do
        if spec.Group == specGroup and spec.Loop then
            self:_setLoop(soundName, false)
        end
    end
end

function Director:SetState(stateName: string)
    if not self._initialized then
        self:Init()
    end
    if not VALID_STATES[stateName] then
        warn("RUINED_SEASON WardenAudio: rejected unknown state", stateName)
        return false
    end
    if self._state == stateName then
        return true
    end
    if now() - self._stateChangedAt < CONFIG.StateCooldown and self._state ~= "Dormant" then
        return false
    end

    self._state = stateName
    self._stateChangedAt = now()

    -- Clear state loops before enabling the new state to prevent accidental layering.
    for _, groupName in ipairs({ "Presence", "Stalking", "Pursuit" }) do
        self:_stopGroup(groupName)
    end

    if stateName == "Dormant" then
        return true
    elseif stateName == "Presence" then
        self:_setLoop("PresenceDrone", true)
        self:_setLoop("PresenceMetal", true, 0.7)
    elseif stateName == "Stalking" then
        self:_setLoop("PresenceDrone", true, 0.55)
        self:_setLoop("StalkingBreath", true)
        self:_setLoop("StalkingFootfall", true, 0.65)
    elseif stateName == "Pursuit" then
        self:_setLoop("PursuitPulse", true)
        self:_setLoop("PursuitHarmonic", true)
    elseif stateName == "Searching" then
        self:_setLoop("PresenceDrone", true, 0.45)
        self:_setLoop("LostPlayerSearch", true)
    end
    return true
end

function Director:SetDistance(distanceStuds: number, maxDistanceStuds: number)
    if not self._initialized then
        self:Init()
    end
    if typeof(distanceStuds) ~= "number" or typeof(maxDistanceStuds) ~= "number" or maxDistanceStuds <= 0 then
        return
    end

    local ratio = math.clamp(distanceStuds / maxDistanceStuds, 0, 1)
    local nextBand = ratio <= CONFIG.DistanceNear and "Near"
        or (ratio <= CONFIG.DistanceMid and "Mid" or "Far")

    if nextBand == self._distanceBand then
        return
    end

    local boundary = (self._distanceBand == "Near" or nextBand == "Near")
        and CONFIG.DistanceNear or CONFIG.DistanceMid
    if math.abs(ratio - boundary) < CONFIG.DistanceHysteresis then
        return
    end

    self._distanceBand = nextBand

    -- Distance modifies the existing state texture only. It does not create a locator ping.
    if self._state == "Presence" then
        local scale = nextBand == "Near" and 1 or (nextBand == "Mid" and 0.72 or 0.42)
        self:_setLoop("PresenceDrone", true, scale)
        self:_setLoop("PresenceMetal", true, scale * 0.72)
    elseif self._state == "Stalking" then
        local scale = nextBand == "Near" and 1 or (nextBand == "Mid" and 0.78 or 0.55)
        self:_setLoop("StalkingBreath", true, scale)
    end
end

function Director:_playOneShot(soundName: string, cooldown: number, lastField: string): boolean
    if not self._initialized then
        self:Init()
    end
    local sound = self._sounds[soundName]
    if not sound then
        return false -- Safe no-op until a real asset is assigned.
    end
    local last = self[lastField] or -math.huge
    if now() - last < cooldown then
        return false
    end
    self[lastField] = now()
    sound.TimePosition = 0
    sound:Play()
    return true
end

function Director:PlayAttackTelegraph(): boolean
    if not self:_playOneShot("TelegraphSwell", CONFIG.TelegraphCooldown, "_lastTelegraph") then
        return false
    end
    local click = self._sounds.TelegraphClick
    if click then
        task.delay(0.34, function()
            if self._initialized and self._state ~= "Dormant" then
                click.TimePosition = 0
                click:Play()
            end
        end)
    end
    return true
end

function Director:PlayAttackImpact(): boolean
    return self:_playOneShot("AttackImpact", CONFIG.ImpactCooldown, "_lastImpact")
end

function Director:PlayVanish(): boolean
    if not self:_playOneShot("VanishRelease", 1.5, "_lastVanish") then
        return false
    end
    self:SetState("Dormant")
    return true
end

function Director:SetMasterVolume(volume: number)
    if not self._initialized then
        self:Init()
    end
    self._master = math.clamp(volume, 0, 1)
    for groupName, baseVolume in pairs(GROUP_BASE) do
        local group = self._groups[groupName]
        if group then
            group.Volume = baseVolume * self._master
        end
    end
end

function Director:Stop()
    for _, sound in pairs(self._sounds) do
        sound:Stop()
    end
    self._state = "Dormant"
    self._distanceBand = "Far"
end

function Director:Destroy()
    self:Stop()
    local root = SoundService:FindFirstChild("RUINED_SEASON_WardenAudio")
    if root then
        root:Destroy()
    end
    for _, group in pairs(self._groups) do
        group:Destroy()
    end
    self._sounds = {}
    self._groups = {}
    self._initialized = false
end

local singleton = Director.new()
return singleton
