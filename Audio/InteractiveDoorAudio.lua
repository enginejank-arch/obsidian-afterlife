--!strict
-- AFTERLIFE Interactive Door Audio
-- State-driven positional audio for doors, gates, lockers, drawers, and hatches.
-- Configure SoundIds with assets you own or are licensed to use.
-- Pool must expose PlayAt(position, cue).

local InteractiveDoorAudio = {}
InteractiveDoorAudio.__index = InteractiveDoorAudio

export type Cue = {
    SoundId: string,
    Volume: number?,
    PlaybackSpeed: number?,
    MinDistance: number?,
    MaxDistance: number?,
    Priority: number?,
}

export type DoorProfile = {
    Open: {Cue},
    Close: {Cue},
    Locked: {Cue},
    Unlock: {Cue},
    Slam: {Cue},
    Creak: {Cue}?,
    VolumeScale: number?,
    Cooldown: number?,
}

export type Config = {
    Pool: any,
    Profiles: {[string]: DoorProfile}?,
    DefaultProfile: string?,
    AttributePrefix: string?,
}

local EMPTY: {Cue} = {}
local DEFAULT_PROFILES: {[string]: DoorProfile} = {
    HeavyMetal = { Open = EMPTY, Close = EMPTY, Locked = EMPTY, Unlock = EMPTY, Slam = EMPTY, Creak = EMPTY, VolumeScale = 1, Cooldown = 0.18 },
    Wooden = { Open = EMPTY, Close = EMPTY, Locked = EMPTY, Unlock = EMPTY, Slam = EMPTY, Creak = EMPTY, VolumeScale = 0.9, Cooldown = 0.2 },
    Security = { Open = EMPTY, Close = EMPTY, Locked = EMPTY, Unlock = EMPTY, Slam = EMPTY, Creak = EMPTY, VolumeScale = 0.85, Cooldown = 0.15 },
    Locker = { Open = EMPTY, Close = EMPTY, Locked = EMPTY, Unlock = EMPTY, Slam = EMPTY, Creak = EMPTY, VolumeScale = 0.65, Cooldown = 0.12 },
}

local function choose(cues: {Cue}): Cue?
    if #cues == 0 then return nil end
    return cues[math.random(1, #cues)]
end

function InteractiveDoorAudio.new(config: Config)
    assert(config.Pool, "InteractiveDoorAudio requires an audio emitter pool")
    local self = setmetatable({}, InteractiveDoorAudio)
    self._pool = config.Pool
    self._profiles = config.Profiles or DEFAULT_PROFILES
    self._defaultProfile = config.DefaultProfile or "Wooden"
    self._prefix = config.AttributePrefix or "Audio"
    self._lastPlayed = setmetatable({}, { __mode = "k" })
    self._enabled = true
    return self
end

function InteractiveDoorAudio:_getProfile(door: Instance): DoorProfile?
    local name = door:GetAttribute(self._prefix .. "Profile")
    if typeof(name) ~= "string" then name = self._defaultProfile end
    return self._profiles[name]
end

function InteractiveDoorAudio:Play(door: Instance, action: string, intensity: number?): Sound?
    if not self._enabled or not door or not door.Parent then return nil end
    local valid = { Open = true, Close = true, Locked = true, Unlock = true, Slam = true, Creak = true }
    if not valid[action] then return nil end

    local profile = self:_getProfile(door)
    if not profile then return nil end
    local now = os.clock()
    if now - (self._lastPlayed[door] or 0) < (profile.Cooldown or 0.18) then return nil end

    local cues = profile[action]
    if not cues then return nil end
    local cue = choose(cues)
    if not cue or cue.SoundId == "" or cue.SoundId == "rbxassetid://0" then return nil end

    local anchor: BasePart? = nil
    if door:IsA("BasePart") then
        anchor = door
    elseif door:IsA("Model") then
        anchor = door.PrimaryPart or door:FindFirstChildWhichIsA("BasePart", true)
    else
        anchor = door:FindFirstAncestorWhichIsA("BasePart")
    end
    if not anchor then return nil end

    self._lastPlayed[door] = now
    local power = math.clamp(intensity or 1, 0.2, 1.5)
    return self._pool:PlayAt(anchor.Position, {
        SoundId = cue.SoundId,
        Volume = (cue.Volume or 0.55) * (profile.VolumeScale or 1) * power,
        PlaybackSpeed = cue.PlaybackSpeed or 1,
        MinDistance = cue.MinDistance or 6,
        MaxDistance = cue.MaxDistance or 90,
        Priority = cue.Priority or (if action == "Slam" then 4 else 2),
    })
end

function InteractiveDoorAudio:Bind(door: Instance)
    local connections = {}
    local prefix = self._prefix
    local function bindFlag(flag: string, action: string)
        table.insert(connections, door:GetAttributeChangedSignal(flag):Connect(function()
            if door:GetAttribute(flag) == true then
                self:Play(door, action)
                door:SetAttribute(flag, false)
            end
        end))
    end

    bindFlag(prefix .. "PlayOpen", "Open")
    bindFlag(prefix .. "PlayClose", "Close")
    bindFlag(prefix .. "PlayLocked", "Locked")
    bindFlag(prefix .. "PlayUnlock", "Unlock")
    bindFlag(prefix .. "PlaySlam", "Slam")
    bindFlag(prefix .. "PlayCreak", "Creak")

    return {
        Disconnect = function()
            for _, connection in ipairs(connections) do connection:Disconnect() end
            table.clear(connections)
        end,
    }
end

function InteractiveDoorAudio:SetEnabled(enabled: boolean)
    self._enabled = enabled
end

function InteractiveDoorAudio:Destroy()
    self._enabled = false
    table.clear(self._lastPlayed)
end

return InteractiveDoorAudio
