--!strict
-- AFTERLIFE Dynamic Footstep Audio
-- Character footsteps driven by Humanoid movement and floor material.
-- Inject a SpatialAudioEmitterPool-compatible object and configure real,
-- owned/licensed SoundIds in the profile table before enabling playback.

local RunService = game:GetService("RunService")

local DynamicFootstepAudio = {}
DynamicFootstepAudio.__index = DynamicFootstepAudio

export type FootstepVariant = {
    SoundId: string,
    Volume: number?,
    PlaybackSpeed: number?,
    MinDistance: number?,
    MaxDistance: number?,
}

export type SurfaceProfile = {
    Walk: {FootstepVariant},
    Sprint: {FootstepVariant},
    Crouch: {FootstepVariant},
    IntervalScale: number?,
}

export type Config = {
    Pool: any,
    Profiles: {[string]: SurfaceProfile}?,
    BaseWalkInterval: number?,
    SprintIntervalScale: number?,
    CrouchIntervalScale: number?,
    SpeedThreshold: number?,
    VolumeScale: number?,
    IsCrouching: (() -> boolean)?,
}

local EMPTY: {FootstepVariant} = {}

local DEFAULT_PROFILES: {[string]: SurfaceProfile} = {
    Concrete = { Walk = EMPTY, Sprint = EMPTY, Crouch = EMPTY },
    Metal = { Walk = EMPTY, Sprint = EMPTY, Crouch = EMPTY },
    Wood = { Walk = EMPTY, Sprint = EMPTY, Crouch = EMPTY },
    Grass = { Walk = EMPTY, Sprint = EMPTY, Crouch = EMPTY },
    Dirt = { Walk = EMPTY, Sprint = EMPTY, Crouch = EMPTY },
    Gravel = { Walk = EMPTY, Sprint = EMPTY, Crouch = EMPTY },
    Water = { Walk = EMPTY, Sprint = EMPTY, Crouch = EMPTY },
    Tile = { Walk = EMPTY, Sprint = EMPTY, Crouch = EMPTY },
    Fabric = { Walk = EMPTY, Sprint = EMPTY, Crouch = EMPTY },
    Sand = { Walk = EMPTY, Sprint = EMPTY, Crouch = EMPTY },
}

local MATERIAL_MAP: {[Enum.Material]: string} = {
    [Enum.Material.Concrete] = "Concrete",
    [Enum.Material.Asphalt] = "Concrete",
    [Enum.Material.Brick] = "Concrete",
    [Enum.Material.Metal] = "Metal",
    [Enum.Material.DiamondPlate] = "Metal",
    [Enum.Material.CorrodedMetal] = "Metal",
    [Enum.Material.Wood] = "Wood",
    [Enum.Material.WoodPlanks] = "Wood",
    [Enum.Material.Grass] = "Grass",
    [Enum.Material.LeafyGrass] = "Grass",
    [Enum.Material.Ground] = "Dirt",
    [Enum.Material.Mud] = "Dirt",
    [Enum.Material.Gravel] = "Gravel",
    [Enum.Material.Sand] = "Sand",
    [Enum.Material.Snow] = "Sand",
    [Enum.Material.Fabric] = "Fabric",
    [Enum.Material.Foil] = "Metal",
    [Enum.Material.Marble] = "Tile",
    [Enum.Material.SmoothPlastic] = "Tile",
}

local function choose(variants: {FootstepVariant}): FootstepVariant?
    if #variants == 0 then
        return nil
    end
    return variants[math.random(1, #variants)]
end

function DynamicFootstepAudio.new(
    character: Model,
    config: Config
)
    assert(config.Pool, "DynamicFootstepAudio requires an emitter pool")

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local root = character:FindFirstChild("HumanoidRootPart")
    assert(humanoid and root and root:IsA("BasePart"), "Character requires Humanoid and HumanoidRootPart")

    local self = setmetatable({}, DynamicFootstepAudio)
    self._character = character
    self._humanoid = humanoid
    self._root = root
    self._pool = config.Pool
    self._profiles = config.Profiles or DEFAULT_PROFILES
    self._baseInterval = math.max(0.12, config.BaseWalkInterval or 0.48)
    self._sprintScale = math.clamp(config.SprintIntervalScale or 0.68, 0.3, 1)
    self._crouchScale = math.clamp(config.CrouchIntervalScale or 1.35, 1, 2.5)
    self._speedThreshold = config.SpeedThreshold or 1.5
    self._volumeScale = math.clamp(config.VolumeScale or 1, 0, 2)
    self._isCrouching = config.IsCrouching or function()
        return character:GetAttribute("IsCrouching") == true
    end
    self._lastStep = 0
    self._enabled = true
    self._connection = RunService.Heartbeat:Connect(function()
        self:_update()
    end)

    return self
end

function DynamicFootstepAudio:_getSurfaceProfile(): SurfaceProfile?
    local humanoid = self._humanoid
    local material = humanoid.FloorMaterial

    if material == Enum.Material.Air then
        return nil
    end

    local surfaceName = MATERIAL_MAP[material]
    if not surfaceName then
        return nil
    end

    return self._profiles[surfaceName]
end

function DynamicFootstepAudio:_update()
    if not self._enabled or not self._character.Parent then
        return
    end

    local humanoid = self._humanoid
    if humanoid.Health <= 0 or humanoid.FloorMaterial == Enum.Material.Air then
        return
    end

    local velocity = self._root.AssemblyLinearVelocity
    local horizontalSpeed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
    if horizontalSpeed < self._speedThreshold then
        return
    end

    local crouching = self._isCrouching()
    local sprinting = not crouching and (
        self._character:GetAttribute("IsSprinting") == true
        or horizontalSpeed >= humanoid.WalkSpeed * 0.82
    )

    local mode = if crouching then "Crouch" elseif sprinting then "Sprint" else "Walk"
    local interval = self._baseInterval
    if sprinting then
        interval *= self._sprintScale
    elseif crouching then
        interval *= self._crouchScale
    end

    local now = os.clock()
    if now - self._lastStep < interval then
        return
    end

    local profile = self:_getSurfaceProfile()
    if not profile then
        return
    end

    local variants = profile[mode]
    local variant = choose(variants)
    if not variant then
        return
    end

    self._lastStep = now
    local speedFactor = math.clamp(horizontalSpeed / math.max(1, humanoid.WalkSpeed), 0.45, 1.25)
    local crouchFactor = if crouching then 0.42 else 1

    self._pool:PlayAt(self._root.Position, {
        SoundId = variant.SoundId,
        Volume = (variant.Volume or 0.45) * speedFactor * crouchFactor * self._volumeScale,
        PlaybackSpeed = variant.PlaybackSpeed or 1,
        MinDistance = variant.MinDistance or 5,
        MaxDistance = variant.MaxDistance or 65,
        Priority = if sprinting then 2 else 1,
    })
end

function DynamicFootstepAudio:SetEnabled(enabled: boolean)
    self._enabled = enabled
end

function DynamicFootstepAudio:SetVolumeScale(scale: number)
    self._volumeScale = math.clamp(scale, 0, 2)
end

function DynamicFootstepAudio:Destroy()
    self._enabled = false
    if self._connection then
        self._connection:Disconnect()
        self._connection = nil
    end
end

return DynamicFootstepAudio
