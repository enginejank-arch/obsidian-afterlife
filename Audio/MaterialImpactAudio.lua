--!strict
-- AFTERLIFE Material Impact Audio
-- Converts physical impacts into material-aware positional sound cues.
-- Supply real, owned/licensed SoundIds in Profiles before use.
-- Designed to work with SpatialAudioEmitterPool.lua through an injected pool.

local MaterialImpactAudio = {}
MaterialImpactAudio.__index = MaterialImpactAudio

export type ImpactVariant = {
    SoundId: string,
    Volume: number?,
    PlaybackSpeed: number?,
    MinDistance: number?,
    MaxDistance: number?,
    Priority: number?,
}

export type MaterialProfile = {
    Light: {ImpactVariant},
    Heavy: {ImpactVariant},
    MinimumSpeed: number?,
    HeavySpeed: number?,
    Cooldown: number?,
}

export type EmitterPool = {
    PlayAt: (self: any, position: Vector3, cue: any) -> Sound?,
}

export type Config = {
    Pool: EmitterPool,
    Profiles: {[string]: MaterialProfile}?,
    GlobalCooldown: number?,
    VolumeScale: number?,
}

local DEFAULT_PROFILES: {[string]: MaterialProfile} = {
    Concrete = {
        Light = {},
        Heavy = {},
        MinimumSpeed = 5,
        HeavySpeed = 24,
        Cooldown = 0.12,
    },
    Metal = {
        Light = {},
        Heavy = {},
        MinimumSpeed = 4,
        HeavySpeed = 20,
        Cooldown = 0.1,
    },
    Wood = {
        Light = {},
        Heavy = {},
        MinimumSpeed = 5,
        HeavySpeed = 22,
        Cooldown = 0.12,
    },
    Glass = {
        Light = {},
        Heavy = {},
        MinimumSpeed = 3,
        HeavySpeed = 16,
        Cooldown = 0.18,
    },
    Fabric = {
        Light = {},
        Heavy = {},
        MinimumSpeed = 7,
        HeavySpeed = 28,
        Cooldown = 0.16,
    },
    Stone = {
        Light = {},
        Heavy = {},
        MinimumSpeed = 5,
        HeavySpeed = 24,
        Cooldown = 0.12,
    },
}

local MATERIAL_TO_PROFILE: {[Enum.Material]: string} = {
    [Enum.Material.Concrete] = "Concrete",
    [Enum.Material.Asphalt] = "Concrete",
    [Enum.Material.Brick] = "Concrete",
    [Enum.Material.Metal] = "Metal",
    [Enum.Material.DiamondPlate] = "Metal",
    [Enum.Material.CorrodedMetal] = "Metal",
    [Enum.Material.Wood] = "Wood",
    [Enum.Material.WoodPlanks] = "Wood",
    [Enum.Material.Glass] = "Glass",
    [Enum.Material.Fabric] = "Fabric",
    [Enum.Material.Slate] = "Stone",
    [Enum.Material.Rock] = "Stone",
    [Enum.Material.Granite] = "Stone",
    [Enum.Material.Marble] = "Stone",
}

local function chooseVariant(variants: {ImpactVariant}): ImpactVariant?
    if #variants == 0 then
        return nil
    end
    return variants[math.random(1, #variants)]
end

function MaterialImpactAudio.new(config: Config)
    assert(config.Pool, "MaterialImpactAudio requires an audio emitter pool")

    local self = setmetatable({}, MaterialImpactAudio)
    self._pool = config.Pool
    self._profiles = config.Profiles or DEFAULT_PROFILES
    self._globalCooldown = math.max(0, config.GlobalCooldown or 0.04)
    self._volumeScale = math.clamp(config.VolumeScale or 1, 0, 2)
    self._lastByPart = setmetatable({}, { __mode = "k" })
    self._lastGlobal = 0
    self._enabled = true

    return self
end

function MaterialImpactAudio:SetEnabled(enabled: boolean)
    self._enabled = enabled
end

function MaterialImpactAudio:SetVolumeScale(scale: number)
    self._volumeScale = math.clamp(scale, 0, 2)
end

function MaterialImpactAudio:PlayImpact(
    part: BasePart,
    impactSpeed: number,
    worldPosition: Vector3?,
    customMaterial: Enum.Material?
): Sound?
    if not self._enabled or not part or not part.Parent then
        return nil
    end

    local now = os.clock()
    if now - self._lastGlobal < self._globalCooldown then
        return nil
    end

    local material = customMaterial or part.Material
    local profileName = MATERIAL_TO_PROFILE[material]
    if not profileName then
        return nil
    end

    local profile = self._profiles[profileName]
    if not profile then
        return nil
    end

    local minimumSpeed = profile.MinimumSpeed or 5
    if impactSpeed < minimumSpeed then
        return nil
    end

    local lastPartTime = self._lastByPart[part] or 0
    local partCooldown = profile.Cooldown or 0.12
    if now - lastPartTime < partCooldown then
        return nil
    end

    local isHeavy = impactSpeed >= (profile.HeavySpeed or 22)
    local variant = chooseVariant(if isHeavy then profile.Heavy else profile.Light)
    if not variant then
        return nil
    end

    local intensity = math.clamp(
        (impactSpeed - minimumSpeed) / math.max(1, (profile.HeavySpeed or 22) - minimumSpeed),
        0.25,
        1
    )

    self._lastByPart[part] = now
    self._lastGlobal = now

    return self._pool:PlayAt(worldPosition or part.Position, {
        SoundId = variant.SoundId,
        Volume = (variant.Volume or 0.55) * intensity * self._volumeScale,
        PlaybackSpeed = variant.PlaybackSpeed or 1,
        MinDistance = variant.MinDistance or 7,
        MaxDistance = variant.MaxDistance or 85,
        Priority = variant.Priority or (if isHeavy then 3 else 1),
    })
end

function MaterialImpactAudio:Destroy()
    self._enabled = false
    table.clear(self._lastByPart)
end

return MaterialImpactAudio
