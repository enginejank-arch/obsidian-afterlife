--!strict
-- RUINED_SEASON audio design manifest
-- Source of truth for sound-asset production and the future runtime audio adapter.
-- This file defines sound recipes and gameplay contracts; it does not synthesize or play audio.
-- Use Roblox's current audio-object workflow in the runtime adapter. Do not build new
-- systems around legacy SoundGroup routing.
--
-- Production rules:
--   * Critical information must have a visual/text equivalent.
--   * Cosmetic audio must never add gameplay information.
--   * Footstep/trace cues must follow approved detection and fairness rules.
--   * Keep essential midrange information audible on phone speakers and in mono.
--   * Replace every "TODO_ASSET" value with an approved, uploaded asset ID.

export type Bus = "Critical" | "Gameplay" | "Character" | "Ambience" | "Music" | "UI"
export type SpatialMode = "2D" | "3D"
export type Phase = "Lobby" | "Exploration" | "Objective" | "Danger" | "Chase" | "Shelter" | "Extraction" | "Results"
export type Cue = {
    id: string,
    assetId: string,
    bus: Bus,
    spatial: SpatialMode,
    priority: number,
    volume: number,
    playbackSpeedMin: number,
    playbackSpeedMax: number,
    cooldown: number,
    maxConcurrent: number,
    maxDistance: number?,
    caption: string?,
    visualEquivalent: string?,
    fairInformation: boolean,
    notes: string,
}

local Manifest = {}

Manifest.Version = 1

-- Mix priority: higher values win. The runtime mixer should duck only non-critical
-- layers, use short smooth envelopes, and never duck one critical cue beneath another.
Manifest.BusPriority = {
    Critical = 100,
    Gameplay = 80,
    UI = 75,
    Character = 60,
    Ambience = 30,
    Music = 20,
} :: {[Bus]: number}

Manifest.PhaseMix = {
    Lobby =       { ambience = 0.45, music = 0.32, gameplay = 0.65 },
    Exploration = { ambience = 0.55, music = 0.22, gameplay = 0.75 },
    Objective =   { ambience = 0.42, music = 0.16, gameplay = 0.90 },
    Danger =      { ambience = 0.28, music = 0.08, gameplay = 1.00 },
    Chase =       { ambience = 0.18, music = 0.10, gameplay = 1.00 },
    Shelter =     { ambience = 0.38, music = 0.24, gameplay = 0.70 },
    Extraction =  { ambience = 0.24, music = 0.18, gameplay = 1.00 },
    Results =     { ambience = 0.18, music = 0.38, gameplay = 0.55 },
} :: {[Phase]: {ambience: number, music: number, gameplay: number}}

-- Sound asset production direction. These are intentionally concise, repeatable recipes:
-- create several takes per family, then select at runtime with controlled variation.
Manifest.Recipes = {
    WorldBed = {
        ForgottenValley = {
            layers = {
                { name = "WindPressure", description = "Low, broad wind through broken structures; no tonal drone that masks warnings." },
                { name = "StructuralStress", description = "Rare distant timber/metal strain with long irregular gaps." },
                { name = "WeatherAir", description = "Soft rain or dry air texture, selected by approved map weather state." },
            },
            density = "Low",
            spatial = "2D",
        },
        HollowForest = {
            layers = {
                { name = "CanopyAir", description = "Soft canopy movement with restrained high frequencies." },
                { name = "FoliageBed", description = "Sparse leaf movement, never a continuous noisy hiss." },
                { name = "DistantOrganic", description = "Rare ambiguous calls; never imitate a critical threat cue." },
            },
            density = "Low",
            spatial = "2D",
        },
    },

    LocalAmbience = {
        TimberInterior = "Short dry creaks, subtle room tone, restrained early reflections.",
        StoneInterior = "Cool short reflections; preserve footstep transients and dialogue intelligibility.",
        FoliageEdge = "Sparse leaf displacement localized to a real source.",
        WaterEdge = "Narrow-band water movement; no excessive broadband masking.",
        RuinedMetal = "Occasional resonant settling with long cooldown and low peak level.",
    },

    CharacterSignatures = {
        SurvivorMove = "Readable cloth/gear movement; light, human, non-directional layers excluded.",
        SurvivorInteract = "Two-part tactile confirmation: contact followed by mechanism response.",
        ThreatMove = "Distinct mass/material signature without granting exact location through walls.",
        ThreatAction = "Short recognizable attack/action onset; pair with fair visual telegraph.",
    },

    MusicStems = {
        Exploration = "Sparse texture, no dominant melody; leave midrange space for world cues.",
        Objective = "Add restrained pulse only while objective state is active.",
        Danger = "Tension layer with no sharp transient that resembles a warning.",
        Extraction = "Brief earned forward motion; resolve only on authoritative extraction state.",
        Results = "Short emotional resolution; no randomized reward or gambling-like stinger.",
    },
} 

Manifest.Cues = {
    -- Threat/counterplay: top implementation priority.
    {
        id = "Threat.Warning",
        assetId = "TODO_ASSET_THREAT_WARNING",
        bus = "Critical",
        spatial = "2D",
        priority = 100,
        volume = 0.72,
        playbackSpeedMin = 0.98,
        playbackSpeedMax = 1.02,
        cooldown = 3.0,
        maxConcurrent = 1,
        caption = "Danger nearby",
        visualEquivalent = "ThreatTelegraph",
        fairInformation = true,
        notes = "Communicates danger state only; never exact position. Match the approved threat telegraph.",
    },
    {
        id = "Threat.CounterplayReady",
        assetId = "TODO_ASSET_COUNTERPLAY_READY",
        bus = "Critical",
        spatial = "2D",
        priority = 96,
        volume = 0.68,
        playbackSpeedMin = 0.99,
        playbackSpeedMax = 1.01,
        cooldown = 1.5,
        maxConcurrent = 1,
        caption = "Counterplay available",
        visualEquivalent = "CounterplayPrompt",
        fairInformation = true,
        notes = "Play only when the corresponding action is genuinely available to that role.",
    },
    {
        id = "Threat.AttackCommit",
        assetId = "TODO_ASSET_ATTACK_COMMIT",
        bus = "Critical",
        spatial = "3D",
        priority = 98,
        volume = 0.78,
        playbackSpeedMin = 0.97,
        playbackSpeedMax = 1.03,
        cooldown = 0.8,
        maxConcurrent = 2,
        maxDistance = 90,
        caption = "Threat attack",
        visualEquivalent = "AttackTelegraph",
        fairInformation = true,
        notes = "Use source position only when the attack itself is legitimately perceptible.",
    },

    -- Character actions: recognizable but not a hidden tracking system.
    {
        id = "Character.Footstep.Wood",
        assetId = "TODO_ASSET_STEP_WOOD",
        bus = "Character",
        spatial = "3D",
        priority = 62,
        volume = 0.42,
        playbackSpeedMin = 0.94,
        playbackSpeedMax = 1.06,
        cooldown = 0.12,
        maxConcurrent = 4,
        maxDistance = 55,
        fairInformation = true,
        notes = "Material identity only. Visibility, occlusion and detection range belong to approved gameplay rules.",
    },
    {
        id = "Character.Footstep.Stone",
        assetId = "TODO_ASSET_STEP_STONE",
        bus = "Character",
        spatial = "3D",
        priority = 62,
        volume = 0.40,
        playbackSpeedMin = 0.94,
        playbackSpeedMax = 1.06,
        cooldown = 0.12,
        maxConcurrent = 4,
        maxDistance = 55,
        fairInformation = true,
        notes = "Keep transient distinct from wood in mono and at low phone volume.",
    },
    {
        id = "Character.Footstep.Foliage",
        assetId = "TODO_ASSET_STEP_FOLIAGE",
        bus = "Character",
        spatial = "3D",
        priority = 60,
        volume = 0.36,
        playbackSpeedMin = 0.92,
        playbackSpeedMax = 1.08,
        cooldown = 0.12,
        maxConcurrent = 4,
        maxDistance = 42,
        fairInformation = true,
        notes = "Soft high-frequency detail; do not make foliage footsteps louder than hard surfaces.",
    },
    {
        id = "Character.Interact",
        assetId = "TODO_ASSET_INTERACT",
        bus = "Gameplay",
        spatial = "2D",
        priority = 82,
        volume = 0.58,
        playbackSpeedMin = 0.98,
        playbackSpeedMax = 1.02,
        cooldown = 0.25,
        maxConcurrent = 2,
        caption = "Interaction confirmed",
        visualEquivalent = "InteractionProgressOrSuccess",
        fairInformation = true,
        notes = "Separate start, progress and success states in the final authored cue family.",
    },

    -- Objective feedback.
    {
        id = "Objective.Progress",
        assetId = "TODO_ASSET_OBJECTIVE_PROGRESS",
        bus = "Gameplay",
        spatial = "2D",
        priority = 84,
        volume = 0.54,
        playbackSpeedMin = 0.99,
        playbackSpeedMax = 1.01,
        cooldown = 1.0,
        maxConcurrent = 1,
        caption = "Objective progress",
        visualEquivalent = "ObjectiveProgress",
        fairInformation = true,
        notes = "Rate-limit progress feedback; never repeat on every frame or tiny progress increment.",
    },
    {
        id = "Objective.Completed",
        assetId = "TODO_ASSET_OBJECTIVE_COMPLETE",
        bus = "Critical",
        spatial = "2D",
        priority = 94,
        volume = 0.66,
        playbackSpeedMin = 0.99,
        playbackSpeedMax = 1.01,
        cooldown = 2.0,
        maxConcurrent = 1,
        caption = "Objective completed",
        visualEquivalent = "ObjectiveComplete",
        fairInformation = true,
        notes = "Authoritative state transition only; one clear positive cadence.",
    },
    {
        id = "Objective.Failed",
        assetId = "TODO_ASSET_OBJECTIVE_FAILED",
        bus = "Gameplay",
        spatial = "2D",
        priority = 86,
        volume = 0.58,
        playbackSpeedMin = 0.99,
        playbackSpeedMax = 1.01,
        cooldown = 2.0,
        maxConcurrent = 1,
        caption = "Objective failed",
        visualEquivalent = "ObjectiveFailure",
        fairInformation = true,
        notes = "Clear and calm; avoid punitive volume or startling transients.",
    },

    -- Match closure and interface.
    {
        id = "Match.ExtractionStart",
        assetId = "TODO_ASSET_EXTRACTION_START",
        bus = "Critical",
        spatial = "2D",
        priority = 95,
        volume = 0.70,
        playbackSpeedMin = 0.99,
        playbackSpeedMax = 1.01,
        cooldown = 5.0,
        maxConcurrent = 1,
        caption = "Extraction started",
        visualEquivalent = "ExtractionState",
        fairInformation = true,
        notes = "Play on server-authoritative phase transition, not on local prediction.",
    },
    {
        id = "Match.ResultsResolve",
        assetId = "TODO_ASSET_RESULTS_RESOLVE",
        bus = "UI",
        spatial = "2D",
        priority = 76,
        volume = 0.52,
        playbackSpeedMin = 0.99,
        playbackSpeedMax = 1.01,
        cooldown = 5.0,
        maxConcurrent = 1,
        caption = "Match results",
        visualEquivalent = "ResultsPanel",
        fairInformation = true,
        notes = "Short earned resolution; no loot-box, near-miss or variable-ratio reward language.",
    },
    {
        id = "UI.Confirm",
        assetId = "TODO_ASSET_UI_CONFIRM",
        bus = "UI",
        spatial = "2D",
        priority = 74,
        volume = 0.42,
        playbackSpeedMin = 0.99,
        playbackSpeedMax = 1.01,
        cooldown = 0.10,
        maxConcurrent = 2,
        fairInformation = true,
        notes = "Soft tactile confirmation with a restrained transient.",
    },
    {
        id = "UI.Deny",
        assetId = "TODO_ASSET_UI_DENY",
        bus = "UI",
        spatial = "2D",
        priority = 74,
        volume = 0.38,
        playbackSpeedMin = 0.99,
        playbackSpeedMax = 1.01,
        cooldown = 0.20,
        maxConcurrent = 1,
        caption = "Unavailable",
        visualEquivalent = "DisabledOrErrorState",
        fairInformation = true,
        notes = "Neutral unavailable feedback; avoid harsh error buzzer.",
    },
} :: {Cue}

-- Runtime adapters should validate this manifest before creating emitters/players.
function Manifest.Validate(): {string}
    local errors = {}
    local seen = {}

    for _, cue in ipairs(Manifest.Cues) do
        if seen[cue.id] then
            table.insert(errors, "Duplicate cue id: " .. cue.id)
        end
        seen[cue.id] = true

        if cue.assetId:sub(1, 10) == "TODO_ASSET" then
            table.insert(errors, "Missing approved asset: " .. cue.id)
        end
        if cue.volume < 0 or cue.volume > 1 then
            table.insert(errors, "Volume outside 0..1: " .. cue.id)
        end
        if cue.priority < 0 or cue.priority > 100 then
            table.insert(errors, "Priority outside 0..100: " .. cue.id)
        end
        if cue.cooldown < 0 or cue.maxConcurrent < 1 then
            table.insert(errors, "Invalid fatigue/concurrency budget: " .. cue.id)
        end
        if cue.fairInformation and cue.caption == nil and cue.visualEquivalent == nil then
            table.insert(errors, "Fairness/accessibility equivalent missing: " .. cue.id)
        end
    end

    return errors
end

function Manifest.GetCue(id: string): Cue?
    for _, cue in ipairs(Manifest.Cues) do
        if cue.id == id then
            return cue
        end
    end
    return nil
end

return Manifest
