--!strict
-- Active-match HUD renderer. All displayed gameplay facts must arrive in a normalized,
-- revision-checked view model derived from server snapshots. No local success prediction.

local Theme = require(script.Parent.Parent.Theme)
local UI = require(script.Parent.Parent.Components)

local MatchHUD = {}

local function line(parent: Instance, name: string, value: string, height: number?, color: Color3?)
    return UI.Label(parent, name, value, UDim2.new(1, 0, 0, height or 26), 13, color)
end

local function stateName(value: string?): string
    if value == "Available" or value == "InProgress" or value == "Pending" or value == "Rejected" or value == "Completed" or value == "Unavailable" then
        return value
    end
    return "Unknown"
end

function MatchHUD.Mount(screenGui: ScreenGui, viewModel: {[string]: any})
    local root = Instance.new("Frame")
    root.Name = "MatchHUD"
    root.Size = UDim2.fromScale(1, 1)
    root.BackgroundTransparency = 1
    root.Parent = screenGui

    local phase = UI.Panel(root, "PhasePanel", UDim2.fromOffset(220, 42), UDim2.new(0.5, -110, 0, 18))
    local phaseText = UI.Label(phase, "PhaseText", viewModel.phaseLabel or "PHASE UNKNOWN", UDim2.new(1, -20, 1, 0), 11, Theme.Color.TextMuted)
    phaseText.Position = UDim2.fromOffset(10, 0)
    phaseText.TextXAlignment = Enum.TextXAlignment.Center
    phaseText.Font = Theme.Font.Mono

    local objective = UI.Panel(root, "ObjectivePanel", UDim2.new(0, 280, 0, 142), UDim2.new(0, 18, 0, 76))
    UI.Inset(objective, 13)
    UI.VerticalStack(objective, 6)
    UI.SectionTitle(objective, "Current objective", UDim2.new(1, 0, 0, 18))
    line(objective, "ObjectiveTitle", viewModel.objective and viewModel.objective.title or "No confirmed objective", 32, Theme.Color.Text)
    line(objective, "ObjectiveStep", viewModel.objective and viewModel.objective.step or "Waiting for current task state", 34, Theme.Color.TextMuted)
    local objectiveState = viewModel.objective and stateName(viewModel.objective.state) or "Unknown"
    UI.Status(objective, "ObjectiveStatus", viewModel.objective and (viewModel.objective.statusText or objectiveState) or "Status unknown", objectiveState, UDim2.new(1, 0, 0, 32))

    local interaction = UI.Panel(root, "InteractionPanel", UDim2.new(0, 300, 0, 64), UDim2.new(0.5, -150, 1, -104))
    local interactionText = viewModel.interaction and viewModel.interaction.label or " "
    local inputText = viewModel.interaction and viewModel.interaction.inputLabel or ""
    local prompt = UI.Label(interaction, "InteractionPrompt", interactionText .. (inputText ~= "" and ("   [" .. inputText .. "]") or ""), UDim2.new(1, -20, 1, 0), 14, Theme.Color.Text)
    prompt.Position = UDim2.fromOffset(10, 0)
    prompt.TextXAlignment = Enum.TextXAlignment.Center
    interaction.Visible = viewModel.interaction ~= nil and viewModel.interaction.available == true

    local threat = viewModel.threat
    if threat then
        local threatPanel = UI.Panel(root, "ThreatCue", UDim2.new(0, 250, 0, 76), UDim2.new(1, -268, 0, 76))
        UI.Inset(threatPanel, 12)
        UI.SectionTitle(threatPanel, threat.heading or "Threat signal", UDim2.new(1, 0, 0, 16))
        line(threatPanel, "ThreatState", threat.stateLabel or "State unavailable", 32, Theme.Color.Amber)
        line(threatPanel, "ThreatDirection", threat.directionLabel or "", 18, Theme.Color.TextMuted)
    end

    local team = viewModel.teamStatus
    if type(team) == "table" and #team > 0 then
        local teamPanel = UI.Panel(root, "TeamPanel", UDim2.new(0, 220, 0, math.min(180, 42 + (#team * 30))), UDim2.new(1, -238, 1, -206))
        UI.Inset(teamPanel, 10)
        UI.VerticalStack(teamPanel, 4)
        UI.SectionTitle(teamPanel, "Team", UDim2.new(1, 0, 0, 18))
        for index, member in ipairs(team) do
            local label = tostring(member.label or "Teammate") .. "  ·  " .. tostring(member.stateLabel or "Unknown")
            line(teamPanel, "Member" .. index, label, 24, Theme.Color.TextMuted)
        end
    end

    local alerts = viewModel.alerts
    if type(alerts) == "table" and alerts[1] then
        local alert = alerts[1]
        local alertPanel = UI.Panel(root, "PriorityAlert", UDim2.new(0, 320, 0, 54), UDim2.new(0.5, -160, 0, 92))
        local alertLabel = UI.Label(alertPanel, "AlertText", tostring(alert.text or "Status update"), UDim2.new(1, -24, 1, 0), 13, Theme.Color.Amber)
        alertLabel.Position = UDim2.fromOffset(12, 0)
        alertLabel.TextXAlignment = Enum.TextXAlignment.Center
    end

    return root
end

return MatchHUD
