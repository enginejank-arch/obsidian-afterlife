-- RUINED_SEASON | SurvivorBodyAudio
-- Client-side survivor movement and body-state audio director.
-- Replace every placeholder SoundId with an owned or properly licensed Roblox asset.
-- Intended for a LocalScript / client audio service. No audio assets are included.

local SurvivorBodyAudio = {}
SurvivorBodyAudio.__index = SurvivorBodyAudio

local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local RunService = game:GetService("RunService")

local DEFAULTS = {
    MasterVolume = 0.8,
    FootstepVolume = 0.72,
    BreathVolume = 0.55,
    HeartbeatVolume = 0.48,
    UpdateRate = 0.08,
    WalkSpeed = 8,
    SprintSpeed = 15,
    CrouchSpeed = 5,
    LowHealthThreshold = 0.3,
    CriticalHealthThreshold = 0.15,
    HeartbeatStartStress = 0.35,
}

local SOUND_IDS = {
    Footsteps = {
        Default = "rbxassetid://0",
        Concrete = "rbxassetid://0",
        Wood = "rbxassetid://0",
        Metal = "rbxassetid://0",
        Grass = "rbxassetid://0",
        Gravel = "rbxassetid://0",
        Water = "rbxassetid://0",
    },
    Breath = {
        Calm = "rbxassetid://0",
        Exerted = "rbxassetid://0",
        Panicked = "rbxassetid://0",
    },
    Heartbeat = {
        Steady = "rbxassetid://0",
        Elevated = "rbxassetid://0",
        Critical = "rbxassetid://0",
    },
    Cough = "rbxassetid://0",
    Pain = "rbxassetid://0",
}

local MATERIAL_MAP = {
    [Enum.Material.Concrete] = "Concrete",
    [Enum.Material.Asphalt] = "Concrete",
    [Enum.Material.Brick] = "Concrete",
    [Enum.Material.Cobblestone] = "Concrete",
    [Enum.Material.Wood] = "Wood",
    [Enum.Material.WoodPlanks] = "Wood",
    [Enum.Material.Metal] = "Metal",
    [Enum.Material.DiamondPlate] = "Metal",
    [Enum.Material.CorrodedMetal] = "Metal",
    [Enum.Material.Grass] = "Grass",
    [Enum.Material.LeafyGrass] = "Grass",
    [Enum.Material.Ground] = "Gravel",
    [Enum.Material.Pebble] = "Gravel",
    [Enum.Material.Sand] = "Gravel",
    [Enum.Material.Snow] = "Gravel",
    [Enum.Material.Water] = "Water",
}

local function makeSound(parent, name, soundId, volume, looped)
    local sound = Instance.new("Sound")
    sound.Name = name
    sound.SoundId = soundId
    sound.Volume = volume
    sound.Looped = looped or false
    sound.RollOffMode = Enum.RollOffMode.InverseTapered
    sound.Parent = parent
    return sound
end

local function lerp(a, b, alpha)
    return a + (b - a) * math.clamp(alpha, 0, 1)
end

function SurvivorBodyAudio.new(config)
    local self = setmetatable({}, SurvivorBodyAudio)
    self.Config = table.clone(DEFAULTS)
    for key, value in pairs(config or {}) do
        self.Config[key] = value
    end

    self.Player = Players.LocalPlayer
    self.Character = nil
    self.Humanoid = nil
    self.Root = nil
    self.Connections = {}
    self.Running = false
    self.Stamina = 1
    self.Stress = 0
    self.Injured = false
    self.LastStep = 0
    self.StepIndex = 0
    self.Accumulator = 0
    self.CurrentBreath = "Calm"
    self.CurrentHeartbeat = "Steady"

    self.Folder = Instance.new("Folder")
    self.Folder.Name = "RUINED_SEASON_SurvivorBodyAudio"
    self.Folder.Parent = SoundService

    self.StepA = makeSound(self.Folder, "Footstep_A", SOUND_IDS.Footsteps.Default, 0, false)
    self.StepB = makeSound(self.Folder, "Footstep_B", SOUND_IDS.Footsteps.Default, 0, false)
    self.Breath = makeSound(self.Folder, "Breathing", SOUND_IDS.Breath.Calm, 0, true)
    self.Heartbeat = makeSound(self.Folder, "Heartbeat", SOUND_IDS.Heartbeat.Steady, 0, true)
    self.Cough = makeSound(self.Folder, "Cough", SOUND_IDS.Cough, 0.5, false)
    self.Pain = makeSound(self.Folder, "Pain", SOUND_IDS.Pain, 0.5, false)

    self:_bindCharacter(self.Player.Character or self.Player.CharacterAdded:Wait())
    table.insert(self.Connections, self.Player.CharacterAdded:Connect(function(character)
        self:_bindCharacter(character)
    end))

    return self
end

function SurvivorBodyAudio:_bindCharacter(character)
    self.Character = character
    self.Humanoid = character:WaitForChild("Humanoid")
    self.Root = character:WaitForChild("HumanoidRootPart")
    self.LastStep = 0
    self.StepIndex = 0

    if self.HealthConnection then
        self.HealthConnection:Disconnect()
    end
    self.HealthConnection = self.Humanoid.HealthChanged:Connect(function(health)
        local maxHealth = math.max(self.Humanoid.MaxHealth, 1)
        local ratio = health / maxHealth
        self.Injured = ratio <= self.Config.LowHealthThreshold
        if ratio <= self.Config.CriticalHealthThreshold then
            self:_playOneShot(self.Pain, 0.65)
        end
    end)
end

function SurvivorBodyAudio:SetStamina(value)
    self.Stamina = math.clamp(value, 0, 1)
end

function SurvivorBodyAudio:SetStress(value)
    self.Stress = math.clamp(value, 0, 1)
end

function SurvivorBodyAudio:PlayCough()
    self:_playOneShot(self.Cough, 0.55)
end

function SurvivorBodyAudio:PlayPain()
    self:_playOneShot(self.Pain, 0.65)
end

function SurvivorBodyAudio:_playOneShot(sound, volume)
    if not sound or sound.SoundId == "rbxassetid://0" then
        return
    end
    sound:Stop()
    sound.Volume = volume * self.Config.MasterVolume
    sound:Play()
end

function SurvivorBodyAudio:_surfaceSound()
    if not self.Root then
        return SOUND_IDS.Footsteps.Default
    end

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { self.Character }

    local result = workspace:Raycast(
        self.Root.Position,
        Vector3.new(0, -5, 0),
        params
    )

    if not result then
        return SOUND_IDS.Footsteps.Default
    end

    local surface = MATERIAL_MAP[result.Material] or "Default"
    return SOUND_IDS.Footsteps[surface] or SOUND_IDS.Footsteps.Default
end

function SurvivorBodyAudio:_footstep(speed, isCrouching)
    local now = os.clock()
    local interval = isCrouching and 0.62 or (speed >= self.Config.SprintSpeed and 0.29 or 0.43)
    if now - self.LastStep < interval then
        return
    end
    self.LastStep = now
    self.StepIndex += 1

    local sound = self.StepIndex % 2 == 0 and self.StepA or self.StepB
    local soundId = self:_surfaceSound()
    if soundId == "rbxassetid://0" then
        return
    end

    sound:Stop()
    sound.SoundId = soundId
    local speedFactor = math.clamp(speed / math.max(self.Config.SprintSpeed, 1), 0.65, 1.25)
    sound.PlaybackSpeed = speedFactor + (self.StepIndex % 3) * 0.025
    sound.Volume = self.Config.FootstepVolume * self.Config.MasterVolume
    sound:Play()
end

function SurvivorBodyAudio:_setLoop(sound, soundId, volume, playbackSpeed)
    if sound.SoundId ~= soundId then
        sound:Stop()
        sound.SoundId = soundId
    end
    sound.Volume = volume * self.Config.MasterVolume
    sound.PlaybackSpeed = playbackSpeed or 1

    if soundId ~= "rbxassetid://0" and not sound.IsPlaying then
        sound:Play()
    elseif soundId == "rbxassetid://0" and sound.IsPlaying then
        sound:Stop()
    end
end

function SurvivorBodyAudio:_updateBodyAudio(dt)
    if not self.Humanoid or not self.Root or self.Humanoid.Health <= 0 then
        self.Breath.Volume = 0
        self.Heartbeat.Volume = 0
        return
    end

    local speed = self.Root.AssemblyLinearVelocity.Magnitude
    local moving = self.Humanoid.MoveDirection.Magnitude > 0.08
    local sprinting = moving and speed >= self.Config.SprintSpeed * 0.78
    local crouching = self.Humanoid:GetAttribute("IsCrouching") == true

    if moving and speed > 1 then
        self:_footstep(speed, crouching)
    end

    local exertion = math.clamp((speed - self.Config.WalkSpeed) / 9, 0, 1)
    local fatigue = 1 - self.Stamina
    local healthRatio = self.Humanoid.Health / math.max(self.Humanoid.MaxHealth, 1)
    local injuryStress = self.Injured and (1 - healthRatio) * 0.35 or 0
    local bodyStress = math.clamp(
        self.Stress * 0.55 + fatigue * 0.3 + exertion * 0.25 + injuryStress,
        0,
        1
    )

    local breathName = "Calm"
    if bodyStress >= 0.72 then
        breathName = "Panicked"
    elseif bodyStress >= 0.3 then
        breathName = "Exerted"
    end

    local breathVolume = lerp(0.12, self.Config.BreathVolume, bodyStress)
    local breathRate = lerp(0.88, 1.22, bodyStress)
    self:_setLoop(
        self.Breath,
        SOUND_IDS.Breath[breathName],
        breathVolume,
        breathRate
    )
    self.CurrentBreath = breathName

    local heartbeatName = "Steady"
    if bodyStress >= 0.78 or healthRatio <= self.Config.CriticalHealthThreshold then
        heartbeatName = "Critical"
    elseif bodyStress >= self.Config.HeartbeatStartStress or healthRatio <= self.Config.LowHealthThreshold then
        heartbeatName = "Elevated"
    end

    local heartbeatVolume = lerp(0.08, self.Config.HeartbeatVolume, bodyStress)
    local heartbeatRate = heartbeatName == "Critical" and 1.3
        or (heartbeatName == "Elevated" and 1.12 or 1)

    self:_setLoop(
        self.Heartbeat,
        SOUND_IDS.Heartbeat[heartbeatName],
        heartbeatVolume,
        heartbeatRate
    )
    self.CurrentHeartbeat = heartbeatName
end

function SurvivorBodyAudio:Start()
    if self.Running then
        return
    end
    self.Running = true

    table.insert(self.Connections, RunService.Heartbeat:Connect(function(dt)
        self.Accumulator += dt
        if self.Accumulator < self.Config.UpdateRate then
            return
        end
        local elapsed = self.Accumulator
        self.Accumulator = 0
        self:_updateBodyAudio(elapsed)
    end))
end

function SurvivorBodyAudio:Stop()
    self.Running = false
    for _, sound in ipairs({
        self.StepA,
        self.StepB,
        self.Breath,
        self.Heartbeat,
        self.Cough,
        self.Pain,
    }) do
        sound:Stop()
    end
end

function SurvivorBodyAudio:Destroy()
    self:Stop()
    for _, connection in ipairs(self.Connections) do
        connection:Disconnect()
    end
    self.Connections = {}

    if self.HealthConnection then
        self.HealthConnection:Disconnect()
        self.HealthConnection = nil
    end

    if self.Folder then
        self.Folder:Destroy()
        self.Folder = nil
    end
end

return SurvivorBodyAudio
