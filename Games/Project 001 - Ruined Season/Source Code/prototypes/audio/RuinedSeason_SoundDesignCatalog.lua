--!strict
-- RUINED_SEASON Sound Design Catalog
-- Vault-side production source: original audio direction + Roblox-ready cue definitions.
-- This file contains CODE AND DESIGN DATA ONLY. It does not contain recordings.
-- Replace every placeholder SoundId with an owned, commissioned, or licensed Roblox asset.
--
-- Production philosophy:
--   * Threat cues communicate state and urgency, never exact hidden-player location.
--   * Every critical audio cue must have a visual/text equivalent.
--   * Keep essential cues intelligible on phone speakers and in mono.
--   * Avoid harsh transients, excessive repetition, and ambience that masks footsteps.

export type Layer = {
    Name: string,
    SoundId: string,
    Volume: number,
    PlaybackSpeedMin: number,
    PlaybackSpeedMax: number,
    Delay: number,
    Required: boolean?,
}

export type Cue = {
    Category: string,
    Intent: string,
    Layers: {Layer},
    Cooldown: number,
    MaxDistance: number?,
    Loop: boolean?,
    Priority: number,
    DuckAmbience: boolean?,
    Notes: string,
}

local function layer(name: string, volume: number, delay: number?, speedMin: number?, speedMax: number?): Layer
    return {
        Name = name,
        SoundId = "rbxassetid://0",
        Volume = volume,
        PlaybackSpeedMin = speedMin or 0.96,
        PlaybackSpeedMax = speedMax or 1.04,
        Delay = delay or 0,
    }
end

local Cues: {[string]: Cue} = {
    -- SIGNATURE THREAT LANGUAGE
    WardenPresence = {
        Category = "Threat",
        Intent = "A distant, almost sub-audible metallic resonance that makes the Warden feel present.",
        Layers = {
            layer("SubsonicRoomTone", 0.24, 0, 0.94, 1.02),
            layer("DistantMetalGroan", 0.18, 0.12, 0.92, 1.06),
        },
        Cooldown = 7, MaxDistance = 180, Loop = true, Priority = 2,
        Notes = "Use sparingly. Never reveal the Warden's precise position.",
    },
    ThreatFar = {
        Category = "Threat",
        Intent = "Low, spacious warning texture. Unease, not panic.",
        Layers = { layer("FarHeartbeat", 0.20), layer("AirPressure", 0.12, 0.08) },
        Cooldown = 0.5, MaxDistance = 150, Loop = true, Priority = 2,
        Notes = "Very low density; leave room for environmental detail.",
    },
    ThreatMid = {
        Category = "Threat",
        Intent = "Heartbeat becomes more defined and gains a muted pulse.",
        Layers = { layer("MidHeartbeat", 0.30), layer("MutedPulse", 0.16, 0.10) },
        Cooldown = 0.5, MaxDistance = 95, Loop = true, Priority = 3,
        Notes = "Crossfade from Far; do not stack distance bands.",
    },
    ThreatNear = {
        Category = "Threat",
        Intent = "Close pressure pulse with a short high-frequency tension layer.",
        Layers = { layer("NearHeartbeat", 0.40), layer("NerveWhine", 0.12, 0.05) },
        Cooldown = 0.5, MaxDistance = 45, Loop = true, Priority = 4,
        Notes = "Do not become louder than attack telegraphs or player movement.",
    },
    EnemyDetected = {
        Category = "Threat",
        Intent = "A brief rising metallic sting confirms the enemy has detected the player.",
        Layers = { layer("DetectionRise", 0.56), layer("MetalTick", 0.22, 0.10) },
        Cooldown = 2.0, Priority = 5, DuckAmbience = true,
        Notes = "One-shot. Avoid alarm-like repetition.",
    },
    AttackWindup = {
        Category = "Threat",
        Intent = "Readable warning before an attack: inhale-like swell followed by a dry click.",
        Layers = { layer("WindupSwell", 0.48), layer("WarningClick", 0.38, 0.34) },
        Cooldown = 0.8, Priority = 6, DuckAmbience = true,
        Notes = "Timing must match the actual gameplay attack window.",
    },
    AttackRelease = {
        Category = "Threat",
        Intent = "Short, forceful release transient with a low body.",
        Layers = { layer("AttackWhoosh", 0.50), layer("ImpactBody", 0.42, 0.04) },
        Cooldown = 0.45, Priority = 6, DuckAmbience = true,
        Notes = "Avoid painful high-frequency peaks.",
    },
    ChasePressure = {
        Category = "Threat",
        Intent = "A pulsing low drone and filtered air layer that intensifies chase tension.",
        Layers = { layer("ChaseDrone", 0.28), layer("ChaseAir", 0.16, 0.08) },
        Cooldown = 1, Loop = true, Priority = 4,
        Notes = "Escalate with controlled volume/pitch steps, not continuous loudness growth.",
    },
    ChaseEscalation = {
        Category = "Threat",
        Intent = "A short tonal shift when chase intensity increases.",
        Layers = { layer("EscalationTone", 0.34), layer("LowHit", 0.28, 0.06) },
        Cooldown = 4, Priority = 5, DuckAmbience = true,
        Notes = "Use only on meaningful state changes.",
    },
    LostSight = {
        Category = "Threat",
        Intent = "A soft downward tonal release when the threat loses sight.",
        Layers = { layer("SearchFade", 0.25), layer("DistantRattle", 0.10, 0.14) },
        Cooldown = 3, Priority = 2,
        Notes = "Do not imply the player is safe until the game state confirms it.",
    },

    -- OBJECTIVES AND PLAYER FEEDBACK
    ObjectiveStart = {
        Category = "Objective",
        Intent = "A clean two-tone activation with a tactile mechanical click.",
        Layers = { layer("ActivationToneA", 0.32), layer("ActivationToneB", 0.30, 0.14), layer("SwitchClick", 0.22, 0.02) },
        Cooldown = 0.35, Priority = 3,
        Notes = "Positive, clear, and short.",
    },
    ObjectiveProgress = {
        Category = "Objective",
        Intent = "A quiet progress tick that does not interrupt movement audio.",
        Layers = { layer("ProgressTick", 0.18) },
        Cooldown = 1.2, Priority = 1,
        Notes = "Rate-limit; never play every frame or every tiny progress increment.",
    },
    ObjectiveInterrupted = {
        Category = "Objective",
        Intent = "A descending two-note interruption with a muted mechanical stop.",
        Layers = { layer("InterruptedTone", 0.34), layer("MechanismStop", 0.24, 0.08) },
        Cooldown = 0.6, Priority = 4, DuckAmbience = true,
        Notes = "Must be distinct from failure/death audio.",
    },
    ObjectiveComplete = {
        Category = "Objective",
        Intent = "A warm ascending glassy chord and a restrained confirmation thump.",
        Layers = { layer("CompletionChord", 0.42), layer("SoftConfirm", 0.20, 0.12) },
        Cooldown = 0.6, Priority = 5, DuckAmbience = true,
        Notes = "Rewarding without sounding cheerful or arcade-like.",
    },
    ResourcePickup = {
        Category = "Interaction",
        Intent = "A small tactile pickup click with a tiny tonal glint.",
        Layers = { layer("PickupClick", 0.20), layer("PickupGlint", 0.12, 0.03) },
        Cooldown = 0.08, Priority = 1,
        Notes = "Keep quiet; repeated pickups must not become a wall of sound.",
    },
    DoorOpen = {
        Category = "Interaction",
        Intent = "Handle movement, latch release, then weighted door movement.",
        Layers = { layer("DoorHandle", 0.24), layer("LatchRelease", 0.30, 0.12), layer("DoorCreak", 0.28, 0.20) },
        Cooldown = 0.25, MaxDistance = 70, Priority = 2,
        Notes = "Use spatial audio at the door, not as a global UI sound.",
    },
    GeneratorStart = {
        Category = "Interaction",
        Intent = "Switch clack, sputtering ignition, then stable electrical hum.",
        Layers = { layer("GeneratorSwitch", 0.28), layer("IgnitionStutter", 0.30, 0.14), layer("MotorCatch", 0.34, 0.62) },
        Cooldown = 1, MaxDistance = 90, Priority = 3,
        Notes = "Motor loop should be a separate controllable emitter.",
    },
    EscapeActivated = {
        Category = "Objective",
        Intent = "A powerful mechanical confirmation with a rising escape signal.",
        Layers = { layer("EscapeMechanism", 0.48), layer("EscapeSignal", 0.34, 0.28) },
        Cooldown = 2, Priority = 6, DuckAmbience = true,
        Notes = "Must communicate a real state change, not merely proximity.",
    },

    -- MAP IDENTITIES
    ForgottenValleyBed = {
        Category = "Ambience",
        Intent = "Open-air valley wind, distant loose structures, and a faint low environmental tone.",
        Layers = { layer("ValleyWind", 0.22), layer("DistantStructureRattle", 0.08, 0.5), layer("ValleyLowTone", 0.07, 0.2) },
        Cooldown = 1, Loop = true, Priority = 1,
        Notes = "Wide and exposed. Preserve quiet pockets between gusts.",
    },
    HollowForestBed = {
        Category = "Ambience",
        Intent = "Dense soft wind, distant insect-like texture, and rare branch creaks.",
        Layers = { layer("ForestWind", 0.20), layer("NightInsects", 0.08, 0.15), layer("BranchCreaks", 0.10, 0.7) },
        Cooldown = 1, Loop = true, Priority = 1,
        Notes = "Avoid constant loud wildlife. Silence is part of this soundscape.",
    },
    SafeRoomBed = {
        Category = "Ambience",
        Intent = "Muffled room tone, gentle electrical hum, and a subtle sense of shelter.",
        Layers = { layer("SafeRoomRoomTone", 0.13), layer("SafeRoomHum", 0.08, 0.1) },
        Cooldown = 1, Loop = true, Priority = 1,
        Notes = "Reduce threat density; do not imply absolute safety unless gameplay grants it.",
    },

    -- MATCH PRESENTATION
    MatchCountdown = {
        Category = "Match",
        Intent = "Three restrained countdown impacts, each slightly more present.",
        Layers = { layer("CountdownImpact", 0.30), layer("CountdownTail", 0.12, 0.08) },
        Cooldown = 0.8, Priority = 4,
        Notes = "Trigger once per count from the match state machine.",
    },
    MatchStart = {
        Category = "Match",
        Intent = "A low cinematic impact followed by a short airy release.",
        Layers = { layer("MatchStartImpact", 0.38), layer("MatchStartAir", 0.18, 0.08) },
        Cooldown = 1, Priority = 5, DuckAmbience = true,
        Notes = "Do not overpower the first seconds of player movement.",
    },
    EscapeSuccess = {
        Category = "Match",
        Intent = "A restrained release chord with a soft upward tail.",
        Layers = { layer("EscapeRelease", 0.42), layer("SuccessHarmonic", 0.24, 0.12) },
        Cooldown = 1, Priority = 6, DuckAmbience = true,
        Notes = "Distinct from objective completion.",
    },
    MatchDefeat = {
        Category = "Match",
        Intent = "A descending low resonance that resolves into silence.",
        Layers = { layer("DefeatFall", 0.38), layer("DefeatTail", 0.20, 0.12) },
        Cooldown = 1, Priority = 5, DuckAmbience = true,
        Notes = "Avoid jump-scare volume or prolonged punishment.",
    },
}

local Catalog = {}

function Catalog.Get(cueName: string): Cue?
    return Cues[cueName]
end

function Catalog.GetAll(): {[string]: Cue}
    return Cues
end

function Catalog.GetNamesByCategory(category: string): {string}
    local names = {}
    for name, cue in pairs(Cues) do
        if cue.Category == category then
            table.insert(names, name)
        end
    end
    table.sort(names)
    return names
end

function Catalog.Validate(): {string}
    local issues = {}
    for cueName, cue in pairs(Cues) do
        if #cue.Layers == 0 then
            table.insert(issues, cueName .. ": cue has no layers")
        end
        if cue.Cooldown < 0 then
            table.insert(issues, cueName .. ": cooldown cannot be negative")
        end
        for _, item in ipairs(cue.Layers) do
            if item.Volume < 0 or item.Volume > 1 then
                table.insert(issues, cueName .. "/" .. item.Name .. ": volume must be 0..1")
            end
            if item.SoundId == "" or item.SoundId == "rbxassetid://0" then
                table.insert(issues, cueName .. "/" .. item.Name .. ": SoundId is still a placeholder")
            end
            if item.PlaybackSpeedMin <= 0 or item.PlaybackSpeedMax < item.PlaybackSpeedMin then
                table.insert(issues, cueName .. "/" .. item.Name .. ": invalid playback speed range")
            end
        end
    end
    table.sort(issues)
    return issues
end

return Catalog
