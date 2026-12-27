--!strict
-- RUINED_SEASON | AudioAccessibilityMap
-- Semantic caption and visual-equivalent contract for gameplay audio.
-- This module does not create sounds or UI instances. The client presentation layer
-- consumes these definitions and renders captions/indicators using the game's UI system.
--
-- Accessibility rules:
--   * Important gameplay information is never audio-only.
--   * Captions describe meaning, not an exact hidden opponent position.
--   * Do not expose information the player has not legitimately perceived.
--   * Repeated low-priority events are coalesced to avoid caption spam.
--   * User audio volume/mute settings never disable visual equivalents.

export type CuePresentation = {
    caption: string,
    visual: string,
    priority: number,
    duration: number,
    coalesceKey: string?,
    maxRepeatWindow: number?,
    directional: boolean?,
    revealExactSource: boolean?,
}

local PRESENTATIONS: {[string]: CuePresentation} = {
    EnemyDetected = {
        caption = "A nearby threat has noticed you",
        visual = "THREAT_DETECTED",
        priority = 5,
        duration = 2.4,
        coalesceKey = "threat-detected",
        maxRepeatWindow = 2.5,
        directional = false,
        revealExactSource = false,
    },
    AttackWindup = {
        caption = "The enemy is preparing an attack",
        visual = "ATTACK_WARNING",
        priority = 6,
        duration = 1.2,
        coalesceKey = "attack-warning",
        maxRepeatWindow = 0.7,
        directional = false,
        revealExactSource = false,
    },
    AttackRelease = {
        caption = "The enemy has attacked",
        visual = "ATTACK_RELEASE",
        priority = 5,
        duration = 1.0,
        coalesceKey = "attack-release",
        maxRepeatWindow = 0.45,
        directional = false,
        revealExactSource = false,
    },
    ThreatNear = {
        caption = "A threat is very close",
        visual = "THREAT_NEAR",
        priority = 4,
        duration = 1.8,
        coalesceKey = "threat-distance",
        maxRepeatWindow = 1.0,
        directional = false,
        revealExactSource = false,
    },
    ThreatMid = {
        caption = "A threat is nearby",
        visual = "THREAT_MID",
        priority = 3,
        duration = 1.8,
        coalesceKey = "threat-distance",
        maxRepeatWindow = 1.0,
        directional = false,
        revealExactSource = false,
    },
    ThreatFar = {
        caption = "A distant threat may be present",
        visual = "THREAT_FAR",
        priority = 2,
        duration = 1.8,
        coalesceKey = "threat-distance",
        maxRepeatWindow = 1.0,
        directional = false,
        revealExactSource = false,
    },
    ObjectiveStart = {
        caption = "Objective started",
        visual = "OBJECTIVE_STARTED",
        priority = 3,
        duration = 1.6,
        coalesceKey = "objective-state",
        maxRepeatWindow = 0.5,
    },
    ObjectiveProgress = {
        caption = "Objective progress",
        visual = "OBJECTIVE_PROGRESS",
        priority = 1,
        duration = 0.9,
        coalesceKey = "objective-progress",
        maxRepeatWindow = 1.5,
    },
    ObjectiveInterrupted = {
        caption = "Objective interrupted",
        visual = "OBJECTIVE_INTERRUPTED",
        priority = 4,
        duration = 1.8,
        coalesceKey = "objective-state",
        maxRepeatWindow = 0.5,
    },
    ObjectiveComplete = {
        caption = "Objective complete",
        visual = "OBJECTIVE_COMPLETE",
        priority = 5,
        duration = 2.0,
        coalesceKey = "objective-state",
        maxRepeatWindow = 0.5,
    },
    ResourcePickup = {
        caption = "Item collected",
        visual = "ITEM_COLLECTED",
        priority = 1,
        duration = 0.8,
        coalesceKey = "item-collected",
        maxRepeatWindow = 0.35,
    },
    HazardWarning = {
        caption = "Hazard nearby",
        visual = "HAZARD_WARNING",
        priority = 6,
        duration = 2.0,
        coalesceKey = "hazard-warning",
        maxRepeatWindow = 1.5,
        directional = false,
        revealExactSource = false,
    },
    EscapeActivated = {
        caption = "Escape route activated",
        visual = "ESCAPE_ACTIVATED",
        priority = 6,
        duration = 2.5,
        coalesceKey = "escape-state",
        maxRepeatWindow = 1.0,
    },
    EscapeSuccess = {
        caption = "Escape successful",
        visual = "MATCH_SUCCESS",
        priority = 6,
        duration = 3.0,
        coalesceKey = "match-result",
        maxRepeatWindow = 1.0,
    },
    MatchDefeat = {
        caption = "Match over",
        visual = "MATCH_DEFEAT",
        priority = 6,
        duration = 3.0,
        coalesceKey = "match-result",
        maxRepeatWindow = 1.0,
    },
    DoorOpen = {
        caption = "Door opened",
        visual = "INTERACTION_CONFIRMED",
        priority = 1,
        duration = 0.9,
        coalesceKey = "interaction",
        maxRepeatWindow = 0.35,
    },
    GeneratorStart = {
        caption = "Generator started",
        visual = "INTERACTION_CONFIRMED",
        priority = 2,
        duration = 1.2,
        coalesceKey = "interaction",
        maxRepeatWindow = 0.5,
    },
}

local AccessibilityMap = {}

function AccessibilityMap.Get(cueName: string): CuePresentation?
    return PRESENTATIONS[cueName]
end

function AccessibilityMap.GetAll(): {[string]: CuePresentation}
    return PRESENTATIONS
end

function AccessibilityMap.GetCaption(cueName: string): string?
    local presentation = PRESENTATIONS[cueName]
    return presentation and presentation.caption or nil
end

function AccessibilityMap.GetVisualEquivalent(cueName: string): string?
    local presentation = PRESENTATIONS[cueName]
    return presentation and presentation.visual or nil
end

-- Returns true when the event should be presented again.
-- The caller owns the timestamp source and should pass monotonic seconds.
function AccessibilityMap.ShouldPresentAgain(
    cueName: string,
    now: number,
    lastPresentedAt: {[string]: number}
): boolean
    local presentation = PRESENTATIONS[cueName]
    if not presentation then
        return false
    end

    local key = presentation.coalesceKey or cueName
    local previous = lastPresentedAt[key]
    local window = presentation.maxRepeatWindow or 0

    if previous ~= nil and now - previous < window then
        return false
    end

    lastPresentedAt[key] = now
    return true
end

function AccessibilityMap.GetPriority(cueName: string): number
    local presentation = PRESENTATIONS[cueName]
    return presentation and presentation.priority or 0
end

function AccessibilityMap.Validate(): {string}
    local issues = {}
    for cueName, presentation in pairs(PRESENTATIONS) do
        if presentation.caption == "" then
            table.insert(issues, cueName .. ": missing caption")
        end
        if presentation.visual == "" then
            table.insert(issues, cueName .. ": missing visual equivalent")
        end
        if presentation.priority < 0 or presentation.priority > 6 then
            table.insert(issues, cueName .. ": priority must be 0..6")
        end
        if presentation.duration <= 0 then
            table.insert(issues, cueName .. ": duration must be positive")
        end
        if presentation.revealExactSource == true and presentation.directional ~= true then
            table.insert(issues, cueName .. ": exact source reveal requires explicit directional review")
        end
    end
    table.sort(issues)
    return issues
end

return AccessibilityMap
