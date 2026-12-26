--!strict
-- Role reveal presents only the role assigned to the local player by the server.
-- It intentionally contains no opponent roster, hidden identity or invented ability data.

local Theme = require(script.Parent.Parent.Theme)
local UI = require(script.Parent.Parent.Components)

local RoleRevealScreen = {}

function RoleRevealScreen.Mount(screenGui: ScreenGui, viewModel: {[string]: any}, actions: {[string]: any}?)
    local root = Instance.new("Frame")
    root.Name = "RoleRevealScreen"
    root.Size = UDim2.fromScale(1, 1)
    root.BackgroundColor3 = Theme.Color.Canvas
    root.BorderSizePixel = 0
    root.Parent = screenGui

    local eyebrow = UI.Label(root, "Eyebrow", "EXPEDITION // IDENTITY CONFIRMED", UDim2.new(1, -48, 0, 24), 10, Theme.Color.TextMuted)
    eyebrow.Position = UDim2.fromOffset(24, 28)
    eyebrow.Font = Theme.Font.Mono
    eyebrow.TextXAlignment = Enum.TextXAlignment.Center

    local card = UI.Panel(root, "RoleCard", UDim2.new(0, 440, 0, 310), UDim2.new(0.5, -220, 0.5, -155))
    UI.Inset(card, 24)
    UI.VerticalStack(card, 12)
    UI.SectionTitle(card, "Your assignment", UDim2.new(1, 0, 0, 22))

    local role = UI.Label(card, "RoleName", viewModel.roleName or "Assignment pending", UDim2.new(1, 0, 0, 64), 30, Theme.Color.Text)
    role.Font = Theme.Font.Display
    role.TextXAlignment = Enum.TextXAlignment.Center

    local description = UI.Label(card, "RoleDescription", viewModel.roleDescription or "Role briefing will appear when confirmed.", UDim2.new(1, 0, 0, 70), 14, Theme.Color.TextMuted)
    description.TextXAlignment = Enum.TextXAlignment.Center

    local state = UI.Status(card, "AssignmentState", viewModel.confirmationLabel or "Awaiting role confirmation", viewModel.confirmed and "Completed" or "Pending", UDim2.new(1, 0, 0, 38))
    state.LayoutOrder = 10

    local hint = UI.Label(card, "ControlHint", viewModel.controlHint or "Control guidance unavailable", UDim2.new(1, 0, 0, 34), 12, Theme.Color.Teal)
    hint.TextXAlignment = Enum.TextXAlignment.Center
    hint.LayoutOrder = 11

    local continueButton = UI.ActionButton(card, "Continue", viewModel.continueLabel or "CONTINUE", actions and actions.onContinue, "primary")
    continueButton.LayoutOrder = 12
    if not (actions and actions.onContinue) or viewModel.confirmed ~= true then
        continueButton.Active = false
        continueButton.AutoButtonColor = false
        continueButton.BackgroundTransparency = 0.4
    end

    return root
end

return RoleRevealScreen
