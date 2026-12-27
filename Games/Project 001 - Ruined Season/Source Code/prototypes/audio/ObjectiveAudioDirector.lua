-- RUINED_SEASON | ObjectiveAudioDirector
-- Event-driven audio for objectives, generators, switches, doors, and extraction.
-- SoundIds are placeholders. Replace with owned or properly licensed Roblox assets.
-- Server gameplay should validate objectives; this module only presents client audio.

local ObjectiveAudioDirector = {}
ObjectiveAudioDirector.__index = ObjectiveAudioDirector

local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")

local CONFIG = {
    MasterVolume = 0.8,
    DefaultVolume = 0.65,
    DefaultCooldown = 0.18,
    MaxConcurrent = 8,
    RollOffMinDistance = 8,
    RollOffMaxDistance = 90,
}

local CUES = {
    ObjectiveDiscovered = { id = "rbxassetid://0", volume = 0.55, cooldown = 2.0 },
    ObjectiveStarted = { id = "rbxassetid://0", volume = 0.65, cooldown = 1.0 },
    ObjectiveProgress = { id = "rbxassetid://0", volume = 0.35, cooldown = 0.4 },
    ObjectiveMilestone = { id = "rbxassetid://0", volume = 0.75, cooldown = 1.0 },
    ObjectiveCompleted = { id = "rbxassetid://0", volume = 0.9, cooldown = 2.0 },
    ObjectiveFailed = { id = "rbxassetid://0", volume = 0.8, cooldown = 1.5 },
    GeneratorStart = { id = "rbxassetid://0", volume = 0.7, cooldown = 1.0 },
    GeneratorStall = { id = "rbxassetid://0", volume = 0.6, cooldown = 0.8 },
    GeneratorRestart = { id = "rbxassetid://0", volume = 0.7, cooldown = 1.0 },
    SwitchOn = { id = "rbxassetid://0", volume = 0.55, cooldown = 0.25 },
    SwitchOff = { id = "rbxassetid://0", volume = 0.5, cooldown = 0.25 },
    DoorLocked = { id = "rbxassetid://0", volume = 0.55, cooldown = 0.6 },
    DoorUnlocked = { id = "rbxassetid://0", volume = 0.7, cooldown = 0.8 },
    DoorOpen = { id = "rbxassetid://0", volume = 0.55, cooldown = 0.2 },
    DoorClose = { id = "rbxassetid://0", volume = 0.5, cooldown = 0.2 },
    ExtractionPowered = { id = "rbxassetid://0", volume = 0.85, cooldown = 2.0 },
    ExtractionAvailable = { id = "rbxassetid://0", volume = 0.95, cooldown = 3.0 },
    EscapeCountdown = { id = "rbxassetid://0", volume = 0.75, cooldown = 0.8 },
    EscapeSuccess = { id = "rbxassetid://0", volume = 1.0, cooldown = 3.0 },
}

local function validParent(parent)
    return typeof(parent) == "Instance"
        and (parent:IsA("BasePart") or parent:IsA("Attachment") or parent:IsA("Model"))
end

local function soundParentFrom(instance)
    if instance:IsA("Model") then
        return instance.PrimaryPart or instance:FindFirstChildWhichIsA("BasePart")
    end
    return instance
end

function ObjectiveAudioDirector.new(config)
    local self = setmetatable({}, ObjectiveAudioDirector)
    self.Config = table.clone(CONFIG)
    for key, value in pairs(config or {}) do
        self.Config[key] = value
    end

    self.Folder = Instance.new("Folder")
    self.Folder.Name = "RUINED_SEASON_ObjectiveAudio"
    self.Folder.Parent = SoundService

    self.LastPlayed = {}
    self.ActiveSounds = {}
    self.Destroyed = false
    return self
end

function ObjectiveAudioDirector:_allow(cueName, cooldown)
    local now = os.clock()
    local last = self.LastPlayed[cueName] or -math.huge
    local cue = CUES[cueName]
    local waitTime = cooldown
    if waitTime == nil then
        waitTime = cue and cue.cooldown or self.Config.DefaultCooldown
    end

    if now - last < waitTime then
        return false
    end
    self.LastPlayed[cueName] = now
    return true
end

function ObjectiveAudioDirector:_makeSound(cueName, parent, options)
    local cue = CUES[cueName]
    if not cue or cue.id == "rbxassetid://0" then
        return nil
    end

    options = options or {}
    local sound = Instance.new("Sound")
    sound.Name = "Objective_" .. cueName
    sound.SoundId = cue.id
    sound.Volume = math.clamp(options.volume or cue.volume or self.Config.DefaultVolume, 0, 1)
        * self.Config.MasterVolume
    sound.PlaybackSpeed = math.clamp(options.playbackSpeed or 1, 0.5, 2)
    sound.RollOffMode = Enum.RollOffMode.InverseTapered
    sound.RollOffMinDistance = options.minDistance or self.Config.RollOffMinDistance
    sound.RollOffMaxDistance = options.maxDistance or self.Config.RollOffMaxDistance
    sound.Parent = parent or self.Folder

    table.insert(self.ActiveSounds, sound)
    sound.Ended:Connect(function()
        local index = table.find(self.ActiveSounds, sound)
        if index then
            table.remove(self.ActiveSounds, index)
        end
        sound:Destroy()
    end)

    return sound
end

function ObjectiveAudioDirector:Play(cueName, worldObject, options)
    if self.Destroyed or not CUES[cueName] then
        return false
    end
    options = options or {}

    if not self:_allow(cueName, options.cooldown) then
        return false
    end

    while #self.ActiveSounds >= self.Config.MaxConcurrent do
        local oldest = table.remove(self.ActiveSounds, 1)
        if oldest then
            oldest:Stop()
            oldest:Destroy()
        end
    end

    local parent = self.Folder
    if worldObject and validParent(worldObject) then
        parent = soundParentFrom(worldObject) or self.Folder
    end

    local sound = self:_makeSound(cueName, parent, options)
    if not sound then
        return false
    end
    sound:Play()
    return true
end

function ObjectiveAudioDirector:PlayProgress(progress, worldObject)
    progress = math.clamp(tonumber(progress) or 0, 0, 1)
    if progress >= 1 then
        return self:Play("ObjectiveCompleted", worldObject)
    end

    local previous = self.LastProgressMilestone or 0
    local milestone = math.floor(progress * 4)
    if milestone > previous then
        self.LastProgressMilestone = milestone
        return self:Play("ObjectiveMilestone", worldObject)
    end

    return self:Play("ObjectiveProgress", worldObject)
end

function ObjectiveAudioDirector:PlayDoor(action, door)
    local cueByAction = {
        Open = "DoorOpen",
        Close = "DoorClose",
        Locked = "DoorLocked",
        Unlocked = "DoorUnlocked",
    }
    local cue = cueByAction[action]
    if not cue then
        return false
    end
    return self:Play(cue, door)
end

function ObjectiveAudioDirector:PlayGenerator(state, generator)
    local cueByState = {
        Started = "GeneratorStart",
        Stalled = "GeneratorStall",
        Restarted = "GeneratorRestart",
    }
    local cue = cueByState[state]
    if not cue then
        return false
    end
    return self:Play(cue, generator)
end

function ObjectiveAudioDirector:SetMasterVolume(value)
    self.Config.MasterVolume = math.clamp(tonumber(value) or 0, 0, 1)
    for _, sound in ipairs(self.ActiveSounds) do
        if sound.Parent then
            local cueName = string.gsub(sound.Name, "^Objective_", "")
            local cue = CUES[cueName]
            if cue then
                sound.Volume = cue.volume * self.Config.MasterVolume
            end
        end
    end
end

function ObjectiveAudioDirector:StopAll()
    for _, sound in ipairs(self.ActiveSounds) do
        if sound and sound.Parent then
            sound:Stop()
            sound:Destroy()
        end
    end
    table.clear(self.ActiveSounds)
end

function ObjectiveAudioDirector:Destroy()
    if self.Destroyed then
        return
    end
    self.Destroyed = true
    self:StopAll()
    if self.Folder then
        self.Folder:Destroy()
        self.Folder = nil
    end
    table.clear(self.LastPlayed)
end

return ObjectiveAudioDirector
