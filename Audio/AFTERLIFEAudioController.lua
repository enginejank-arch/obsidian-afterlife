--!strict
-- AFTERLIFE Audio Controller
-- Vault-side Luau prototype. Copy into the game source only after architecture review.
-- Asset IDs are intentionally unset: this module never invents or claims to generate
-- audio recordings. Replace each rbxassetid://0 placeholder with an owned/licensed asset.
--
-- Design priorities drawn from the vault audio audit:
--   P0: threat distance bands, attack wind-up/release, detection, objective states,
--       quiet pickups, escape confirmation, rate limiting, critical-cue ducking.
--   P1: map-specific ambience and controlled chase escalation.
--
-- Client use:
--   local Audio = require(path.To.AFTERLIFEAudioController)
--   Audio:Init()
--   Audio:PlayCue("EnemyDetected")
--   Audio:SetThreatDistance(distanceStuds, maxDistanceStuds)
--   Audio:SetMapAmbience("HollowForest")
--   Audio:SetChaseActive(true)
--
-- Every critical gameplay event still needs a visual/text counterpart.
-- Do not use audio as the sole warning channel.

local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local AudioController = {}
AudioController.__index = AudioController

local CONFIG = {
    MasterVolume = 0.75,
    SFXVolume = 0.85,
    AmbienceVolume = 0.42,
    ThreatVolume = 0.62,
    CriticalDuckMultiplier = 0.45,
    DefaultCooldown = 0.12,
    MaxOneShotsPerKey = 3,
    FadeSeconds = 1.25,
    ThreatBandHysteresis = 0.06,
}

-- Replace placeholder IDs only with original, commissioned, or properly licensed assets.
-- Keep cues short and phone-speaker/mono intelligible.
local ASSETS = {
    -- P0 threat information. Proximity uses broad bands, not false exact-position pings.
    ThreatNear = { id = "rbxassetid://0", volume = 0.65, looped = true, group = "Threat" },
    ThreatMid = { id = "rbxassetid://0", volume = 0.48, looped = true, group = "Threat" },
    ThreatFar = { id = "rbxassetid://0", volume = 0.30, looped = true, group = "Threat" },
    AttackWindup = { id = "rbxassetid://0", volume = 0.78, cooldown = 0.8, group = "Critical" },
    AttackRelease = { id = "rbxassetid://0", volume = 0.72, cooldown = 0.5, group = "Critical" },
    EnemyDetected = { id = "rbxassetid://0", volume = 0.68, cooldown = 2.0, group = "Critical" },
    ChasePressure = { id = "rbxassetid://0", volume = 0.46, looped = true, group = "Threat" },

    -- P0 objective state machine: each state has a distinct, restrained cue.
    ObjectiveStart = { id = "rbxassetid://0", volume = 0.52, cooldown = 0.35, group = "SFX" },
    ObjectiveProgress = { id = "rbxassetid://0", volume = 0.28, cooldown = 0.8, group = "SFX" },
    ObjectiveInterrupted = { id = "rbxassetid://0", volume = 0.58, cooldown = 0.5, group = "SFX" },
    ObjectiveComplete = { id = "rbxassetid://0", volume = 0.64, cooldown = 0.5, group = "Critical" },
    ResourcePickup = { id = "rbxassetid://0", volume = 0.32, cooldown = 0.08, group = "SFX" },
    EscapeActivated = { id = "rbxassetid://0", volume = 0.72, cooldown = 2.0, group = "Critical" },
    HazardWarning = { id = "rbxassetid://0", volume = 0.68, cooldown = 2.5, group = "Critical" },

    -- P1 map signatures. Keep these beds low-density and preserve intentional silence.
    ForgottenValleyAmbience = { id = "rbxassetid://0", volume = 0.38, looped = true, group = "Ambience" },
    HollowForestAmbience = { id = "rbxassetid://0", volume = 0.34, looped = true, group = "Ambience" },
    SafeRoomAmbience = { id = "rbxassetid://0", volume = 0.24, looped = true, group = "Ambience" },

    -- Match presentation.
    MatchStart = { id = "rbxassetid://0", volume = 0.62, cooldown = 1.0, group = "Critical" },
    EscapeSuccess = { id = "rbxassetid://0", volume = 0.70, cooldown = 1.0, group = "Critical" },
    MatchDefeat = { id = "rbxassetid://0", volume = 0.62, cooldown = 1.0, group = "Critical" },
}

local function isConfigured(asset)
    return asset ~= nil
        and type(asset.id) == "string"
        and asset.id ~= ""
        and asset.id ~= "rbxassetid://0"
end

local function makeFolder(parent, name)
    local folder = parent:FindFirstChild(name)
    if not folder then
        folder = Instance.new("Folder")
        folder.Name = name
        folder.Parent = parent
    end
    return folder
end

function AudioController.new()
    local self = setmetatable({}, AudioController)
    self._initialized = false
    self._sounds = {}
    self._lastPlayed = {}
    self._oneShotCounts = {}
    self._activeAmbience = nil
    self._threatBand = nil
    self._criticalDuck = false
    self._groups = {}
    return self
end

function AudioController:Init()
    if self._initialized then
        return self
    end

    local root = makeFolder(SoundService, "AFTERLIFE_Audio")
    local groupNames = { "Master", "SFX", "Ambience", "Threat", "Critical" }

    for _, name in ipairs(groupNames) do
        local group = SoundService:FindFirstChild("AFTERLIFE_" .. name)
        if not group then
            group = Instance.new("SoundGroup")
            group.Name = "AFTERLIFE_" .. name
            group.Parent = SoundService
        end
        self._groups[name] = group
    end

    self._groups.SFX.Volume = CONFIG.SFXVolume
    self._groups.Ambience.Volume = CONFIG.AmbienceVolume
    self._groups.Threat.Volume = CONFIG.ThreatVolume
    self._groups.Critical.Volume = 1

    for key, data in pairs(ASSETS) do
        if isConfigured(data) then
            local sound = Instance.new("Sound")
            sound.Name = key
            sound.SoundId = data.id
            sound.Volume = data.volume or 0.5
            sound.Looped = data.looped == true
            sound.SoundGroup = self._groups[data.group or "SFX"]
            sound.RollOffMode = Enum.RollOffMode.InverseTapered
            sound.Parent = root
            self._sounds[key] = sound
        end
    end

    self._initialized = true
    return self
end

function AudioController:_duckCritical(shouldDuck)
    if self._criticalDuck == shouldDuck then
        return
    end
    self._criticalDuck = shouldDuck

    local target = shouldDuck and CONFIG.CriticalDuckMultiplier or 1
    for _, groupName in ipairs({ "Ambience", "Threat" }) do
        local group = self._groups[groupName]
        if group then
            TweenService:Create(
                group,
                TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                { Volume = (groupName == "Ambience" and CONFIG.AmbienceVolume or CONFIG.ThreatVolume) * target }
            ):Play()
        end
    end
end

function AudioController:PlayCue(key, options)
    if not self._initialized then
        self:Init()
    end

    local data = ASSETS[key]
    local sound = self._sounds[key]
    if not data or not sound then
        return false -- Missing asset is a safe no-op during content production.
    end

    options = options or {}
    local now = os.clock()
    local cooldown = options.cooldown or data.cooldown or CONFIG.DefaultCooldown
    if now - (self._lastPlayed[key] or -math.huge) < cooldown then
        return false
    end

    local count = self._oneShotCounts[key] or 0
    if count >= CONFIG.MaxOneShotsPerKey and sound.IsPlaying then
        return false
    end

    self._lastPlayed[key] = now
    self._oneShotCounts[key] = count + 1
    sound.TimePosition = 0
    sound.PlaybackSpeed = options.playbackSpeed or 1
    sound:Play()

    if data.group == "Critical" then
        self:_duckCritical(true)
        task.delay(options.duckDuration or 0.65, function()
            self:_duckCritical(false)
        end)
    end

    if not data.looped then
        sound.Ended:Once(function()
            self._oneShotCounts[key] = math.max(0, (self._oneShotCounts[key] or 1) - 1)
        end)
    end

    return true
end

function AudioController:_setLoop(key, enabled, volumeScale)
    local sound = self._sounds[key]
    if not sound then
        return
    end

    if enabled then
        sound.Volume = (ASSETS[key].volume or 0.5) * (volumeScale or 1)
        if not sound.IsPlaying then
            sound:Play()
        end
    elseif sound.IsPlaying then
        sound:Stop()
    end
end

function AudioController:SetThreatDistance(distanceStuds, maxDistanceStuds)
    if not self._initialized then
        self:Init()
    end
    if type(distanceStuds) ~= "number" or type(maxDistanceStuds) ~= "number" or maxDistanceStuds <= 0 then
        return
    end

    local ratio = math.clamp(distanceStuds / maxDistanceStuds, 0, 1)
    local band
    if ratio <= 0.28 then
        band = "Near"
    elseif ratio <= 0.62 then
        band = "Mid"
    else
        band = "Far"
    end

    -- Hysteresis avoids rapid band-flapping at thresholds.
    if self._threatBand and self._threatBand ~= band then
        local oldRank = ({ Near = 1, Mid = 2, Far = 3 })[self._threatBand]
        local newRank = ({ Near = 1, Mid = 2, Far = 3 })[band]
        local boundary = oldRank < newRank and 0.28 or 0.62
        if math.abs(ratio - boundary) < CONFIG.ThreatBandHysteresis then
            return
        end
    end

    if self._threatBand == band then
        return
    end

    for _, candidate in ipairs({ "Near", "Mid", "Far" }) do
        self:_setLoop("Threat" .. candidate, candidate == band)
    end
    self._threatBand = band
end

function AudioController:ClearThreatDistance()
    for _, band in ipairs({ "Near", "Mid", "Far" }) do
        self:_setLoop("Threat" .. band, false)
    end
    self._threatBand = nil
end

function AudioController:SetChaseActive(active)
    self:_setLoop("ChasePressure", active == true)
end

function AudioController:SetMapAmbience(mapName, safeRoom)
    local nextKey
    if safeRoom then
        nextKey = "SafeRoomAmbience"
    elseif mapName == "ForgottenValley" then
        nextKey = "ForgottenValleyAmbience"
    elseif mapName == "HollowForest" then
        nextKey = "HollowForestAmbience"
    else
        nextKey = nil
    end

    if self._activeAmbience == nextKey then
        return
    end

    if self._activeAmbience then
        self:_setLoop(self._activeAmbience, false)
    end

    self._activeAmbience = nextKey
    if nextKey then
        self:_setLoop(nextKey, true)
    end
end

function AudioController:SetMasterVolume(volume)
    if not self._initialized then
        self:Init()
    end
    self._groups.Master.Volume = math.clamp(volume, 0, 1)
    -- SoundGroups are assigned individually; expose the master preference as a
    -- multiplier on the managed groups rather than assuming nested SoundGroups.
    local master = self._groups.Master.Volume
    self._groups.SFX.Volume = CONFIG.SFXVolume * master
    self._groups.Ambience.Volume = CONFIG.AmbienceVolume * master
    self._groups.Threat.Volume = CONFIG.ThreatVolume * master
end

function AudioController:StopAll()
    for _, sound in pairs(self._sounds) do
        sound:Stop()
    end
    self._activeAmbience = nil
    self._threatBand = nil
    self._criticalDuck = false
end

function AudioController:Destroy()
    self:StopAll()
    local root = SoundService:FindFirstChild("AFTERLIFE_Audio")
    if root then
        root:Destroy()
    end
    self._sounds = {}
    self._initialized = false
end

local singleton = AudioController.new()
return singleton


---

## Static review of the vault-side audio prototype — Research/100 — 2026-12-26

Research/100 reviews Audio/AFTERLIFEAudioController.lua as a 332-line vault-side prototype only. It is not in the Afterlife game source, not referenced by Rojo, not integrated and not tested.

Static risks: legacy SoundGroup routing needs reconciliation with current Audio API guidance; Master group is not actually routing sound and Critical is not scaled by master; overlapping critical duck callbacks can restore mix too early; exact threat distance input could leak hidden positions; thresholds are hard-coded; numeric/options validation is incomplete; one-shot counter does not provide true polyphony; Destroy leaves SoundGroups and pending tweens/callbacks; captions/visual equivalents are external.

The HUD design system, Asset Pack 001, animation blueprint, Wave 2 product briefs and ranking-integrity re-audit are all authored design artifacts only. No assets, products, IDs, source integration or test evidence exist. Keep P0 ranking as heuristic, not measured preference.
