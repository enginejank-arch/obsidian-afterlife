--!strict
-- RUINED_SEASON | ObjectiveMilestonePolicy
-- Pure event policy for clear, fatigue-resistant objective feedback.
-- Vault-side prototype: not integrated, tested, or runtime-verified.
--
-- Feed only authoritative objective progress/state snapshots. This module does
-- not play audio, award progress, or decide whether an objective is valid.
-- Progress audio is deliberately sparse: meaningful milestones, state changes,
-- and completion. Never call this once per rendered frame.

export type ObjectiveState = "Inactive" | "Active" | "Interrupted" | "Completed" | "Failed"
export type EventKind = "Started" | "Milestone" | "Interrupted" | "Resumed" | "Completed" | "Failed"
export type Event = {
    kind: EventKind,
    progress: number,
    milestone: number?,
    cue: string,
    caption: string,
    visualEquivalent: string,
}

export type Config = {
    milestoneCount: number,
    minimumEventGap: number,
    regressionResetThreshold: number,
}

local DEFAULTS: Config = {
    milestoneCount = 4,
    minimumEventGap = 0.65,
    regressionResetThreshold = 0.08,
}

local Policy = {}
Policy.__index = Policy

local function finite(value: number): boolean
    return value == value and value > -math.huge and value < math.huge
end

local function clamp01(value: number): number
    return math.max(0, math.min(1, value))
end

function Policy.new(config: Config?)
    local merged = table.clone(DEFAULTS)
    for key, value in pairs(config or {}) do
        (merged :: any)[key] = value
    end
    assert(finite(merged.milestoneCount) and merged.milestoneCount >= 1
        and merged.milestoneCount <= 10, "milestoneCount must be 1..10")
    assert(finite(merged.minimumEventGap) and merged.minimumEventGap >= 0,
        "minimumEventGap must be non-negative")
    assert(finite(merged.regressionResetThreshold) and merged.regressionResetThreshold >= 0
        and merged.regressionResetThreshold <= 1, "invalid regressionResetThreshold")

    return setmetatable({
        _config = merged,
        _state = "Inactive" :: ObjectiveState,
        _progress = 0,
        _highestMilestone = 0,
        _lastEventAt = -math.huge,
        _destroyed = false,
    }, Policy)
end

function Policy:_emit(kind: EventKind, now: number, milestone: number?): Event?
    if now - self._lastEventAt < self._config.minimumEventGap then
        return nil
    end
    self._lastEventAt = now

    local definitions = {
        Started = {"Objective.Started", "Objective started", "ObjectiveStarted"},
        Milestone = {"Objective.ProgressMilestone", "Objective progress", "ObjectiveProgress"},
        Interrupted = {"Objective.Interrupted", "Objective interrupted", "ObjectiveInterrupted"},
        Resumed = {"Objective.Resumed", "Objective resumed", "ObjectiveResumed"},
        Completed = {"Objective.Completed", "Objective complete", "ObjectiveComplete"},
        Failed = {"Objective.Failed", "Objective failed", "ObjectiveFailure"},
    }
    local definition = definitions[kind]
    return {
        kind = kind,
        progress = self._progress,
        milestone = milestone,
        cue = definition[1],
        caption = definition[2],
        visualEquivalent = definition[3],
    }
end

-- Returns zero or one semantic event. A nil result means no new cue is due.
function Policy:Update(state: string, progress: number, now: number): Event?
    if self._destroyed or not finite(progress) or not finite(now) then
        return nil
    end
    if state ~= "Inactive" and state ~= "Active" and state ~= "Interrupted"
        and state ~= "Completed" and state ~= "Failed" then
        return nil
    end

    local nextState = state :: ObjectiveState
    self._progress = clamp01(progress)
    local previousState = self._state

    if nextState == "Inactive" then
        self:Reset()
        return nil
    end

    if nextState == "Completed" then
        if previousState == "Completed" then return nil end
        self._state = nextState
        self._progress = 1
        return self:_emit("Completed", now)
    end

    if nextState == "Failed" then
        if previousState == "Failed" or previousState == "Completed" then return nil end
        self._state = nextState
        return self:_emit("Failed", now)
    end

    if nextState == "Interrupted" then
        if previousState == "Interrupted" then return nil end
        self._state = nextState
        return self:_emit("Interrupted", now)
    end

    if previousState == "Inactive" then
        self._state = "Active"
        self._highestMilestone = math.floor(self._progress * self._config.milestoneCount)
        return self:_emit("Started", now)
    end

    if previousState == "Interrupted" then
        self._state = "Active"
        return self:_emit("Resumed", now)
    end

    if previousState == "Completed" or previousState == "Failed" then
        -- A terminal objective must be explicitly reset before it can restart.
        return nil
    end

    self._state = "Active"
    local currentMilestone = math.floor(self._progress * self._config.milestoneCount)
    if self._progress < (self._lastProgress or 0) - self._config.regressionResetThreshold then
        self._highestMilestone = math.min(self._highestMilestone, currentMilestone)
    end
    self._lastProgress = self._progress

    if currentMilestone > self._highestMilestone then
        self._highestMilestone = currentMilestone
        return self:_emit("Milestone", now, currentMilestone)
    end
    return nil
end

function Policy:GetSnapshot()
    return {
        state = self._state,
        progress = self._progress,
        highestMilestone = self._highestMilestone,
        destroyed = self._destroyed,
    }
end

function Policy:Reset()
    self._state = "Inactive"
    self._progress = 0
    self._highestMilestone = 0
    self._lastProgress = 0
    self._lastEventAt = -math.huge
end

function Policy:Destroy()
    if self._destroyed then return end
    self._destroyed = true
    self:Reset()
end

return Policy
