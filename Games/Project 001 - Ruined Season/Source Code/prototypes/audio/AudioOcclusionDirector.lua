-- RUINED_SEASON | AudioOcclusionDirector
-- Lightweight client-side audio obstruction and indoor/outdoor filtering.
-- Apply to positional sounds by calling Register(sound, sourcePositionProvider).
-- SoundIds are not required: this module adjusts existing Sound instances only.

local AudioOcclusionDirector = {}
AudioOcclusionDirector.__index = AudioOcclusionDirector

local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local DEFAULTS = {
    UpdateInterval = 0.12,
    MaxDistance = 140,
    RaycastPadding = 0.15,
    OccludedVolume = 0.32,
    ClearVolume = 1,
    OccludedLowPass = 650,
    ClearLowPass = 18000,
    FilterTweenSpeed = 9,
    IgnoreWater = true,
    Character = nil,
}

local function smooth(current, target, speed, dt)
    local alpha = 1 - math.exp(-speed * dt)
    return current + (target - current) * alpha
end

function AudioOcclusionDirector.new(config)
    local self = setmetatable({}, AudioOcclusionDirector)
    self.Config = table.clone(DEFAULTS)
    for key, value in pairs(config or {}) do
        self.Config[key] = value
    end

    self.Listener = Workspace.CurrentCamera
    self.Entries = {}
    self.Running = false
    self.Accumulator = 0
    self.Connection = nil
    self.Destroyed = false
    return self
end

function AudioOcclusionDirector:_listenerPosition()
    local camera = Workspace.CurrentCamera
    if camera then
        self.Listener = camera
        return camera.CFrame.Position
    end
    return nil
end

function AudioOcclusionDirector:_isObstructed(origin, destination, ignored)
    local direction = destination - origin
    if direction.Magnitude <= self.Config.RaycastPadding then
        return false
    end

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.IgnoreWater = self.Config.IgnoreWater
    local exclusions = {}
    if self.Config.Character then
        table.insert(exclusions, self.Config.Character)
    end
    if ignored then
        table.insert(exclusions, ignored)
    end
    params.FilterDescendantsInstances = exclusions

    local result = Workspace:Raycast(origin, direction, params)
    return result ~= nil, result
end

function AudioOcclusionDirector:Register(sound, sourceProvider, options)
    assert(sound and sound:IsA("Sound"), "Register expects a Sound")
    assert(typeof(sourceProvider) == "function", "sourceProvider must return a Vector3")

    options = options or {}
    local entry = {
        Sound = sound,
        SourceProvider = sourceProvider,
        BaseVolume = options.baseVolume or sound.Volume,
        MaxDistance = options.maxDistance or self.Config.MaxDistance,
        IgnoreInstance = options.ignoreInstance,
        LowPass = nil,
        CurrentOcclusion = 0,
    }

    local equalizer = sound:FindFirstChild("RUINED_SEASON_OcclusionEQ")
    if not equalizer then
        equalizer = Instance.new("EqualizerSoundEffect")
        equalizer.Name = "RUINED_SEASON_OcclusionEQ"
        equalizer.Parent = sound
    end
    entry.LowPass = equalizer
    table.insert(self.Entries, entry)

    return function()
        local index = table.find(self.Entries, entry)
        if index then
            table.remove(self.Entries, index)
        end
        if equalizer and equalizer.Parent then
            equalizer:Destroy()
        end
    end
end

function AudioOcclusionDirector:_updateEntry(entry, listenerPosition, dt)
    local sound = entry.Sound
    if not sound or not sound.Parent then
        return false
    end
    if not sound.IsPlaying then
        return true
    end

    local ok, sourcePosition = pcall(entry.SourceProvider)
    if not ok or typeof(sourcePosition) ~= "Vector3" then
        return true
    end

    local distance = (sourcePosition - listenerPosition).Magnitude
    local obstruction = false
    if distance <= entry.MaxDistance then
        obstruction = self:_isObstructed(listenerPosition, sourcePosition, entry.IgnoreInstance)
    end

    local targetOcclusion = obstruction and 1 or 0
    entry.CurrentOcclusion = smooth(
        entry.CurrentOcclusion,
        targetOcclusion,
        self.Config.FilterTweenSpeed,
        dt
    )

    local occlusion = entry.CurrentOcclusion
    local volumeScale = self.Config.ClearVolume
        + (self.Config.OccludedVolume - self.Config.ClearVolume) * occlusion
    sound.Volume = entry.BaseVolume * volumeScale

    if entry.LowPass then
        local cutoff = self.Config.ClearLowPass
            + (self.Config.OccludedLowPass - self.Config.ClearLowPass) * occlusion
        entry.LowPass.HighGain = -12 * occlusion
        entry.LowPass.MidGain = -7 * occlusion
        entry.LowPass.LowGain = -2 * occlusion
        entry.LowPass.Enabled = true
    end

    return true
end

function AudioOcclusionDirector:Step(dt)
    if self.Destroyed then return end
    local listenerPosition = self:_listenerPosition()
    if not listenerPosition then return end

    for index = #self.Entries, 1, -1 do
        if not self:_updateEntry(self.Entries[index], listenerPosition, dt) then
            table.remove(self.Entries, index)
        end
    end
end

function AudioOcclusionDirector:Start()
    if self.Running or self.Destroyed then return end
    self.Running = true
    self.Connection = RunService.Heartbeat:Connect(function(dt)
        self.Accumulator += dt
        if self.Accumulator < self.Config.UpdateInterval then
            return
        end
        local elapsed = self.Accumulator
        self.Accumulator = 0
        self:Step(elapsed)
    end)
end

function AudioOcclusionDirector:Stop()
    self.Running = false
    if self.Connection then
        self.Connection:Disconnect()
        self.Connection = nil
    end
    for _, entry in ipairs(self.Entries) do
        if entry.Sound and entry.Sound.Parent then
            entry.Sound.Volume = entry.BaseVolume
            if entry.LowPass then
                entry.LowPass.Enabled = false
            end
        end
    end
end

function AudioOcclusionDirector:Destroy()
    if self.Destroyed then return end
    self:Stop()
    for _, entry in ipairs(self.Entries) do
        if entry.LowPass and entry.LowPass.Parent then
            entry.LowPass:Destroy()
        end
    end
    table.clear(self.Entries)
    self.Destroyed = true
end

return AudioOcclusionDirector
