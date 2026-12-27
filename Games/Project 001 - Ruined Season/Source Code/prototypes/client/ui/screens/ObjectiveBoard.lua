--!strict
-- Expanded objective overview. Objective names, dependencies, progress and visibility
-- must be supplied by the authoritative snapshot adapter.

local Theme = require(script.Parent.Parent.Theme)
local UI = require(script.Parent.Parent.Components)

local ObjectiveBoard = {}

function ObjectiveBoard.Mount(screenGui: ScreenGui, viewModel: {[string]: any}, actions: {[string]: any}?)
    local root = Instance.new("Frame")
    root.Name = "ObjectiveBoard"
    root.Size = UDim2.fromScale(1, 1)
    root.BackgroundColor3 = Theme.Color.Canvas
    root.BackgroundTransparency = 0.08
    root.BorderSizePixel = 0
    root.Parent = screenGui

    local panel = UI.Panel(root, "BoardPanel", UDim2.new(0, 520, 0.82, 0), UDim2.new(0.5, -260, 0.09, 0))
    UI.Inset(panel, 18)
    UI.VerticalStack(panel, 10)
    UI.SectionTitle(panel, "Expedition objectives", UDim2.new(1, 0, 0, 24))

    local summary = UI.Label(panel, "Summary", viewModel.summary or "Objective state unavailable", UDim2.new(1, 0, 0, 36), 13, Theme.Color.TextMuted)
    summary.LayoutOrder = 1

    local list = Instance.new("ScrollingFrame")
    list.Name = "ObjectiveList"
    list.Size = UDim2.new(1, 0, 1, -112)
    list.BackgroundTransparency = 1
    list.BorderSizePixel = 0
    list.ScrollBarThickness = 4
    list.AutomaticCanvasSize = Enum.AutomaticSize.Y
    list.CanvasSize = UDim2.fromOffset(0, 0)
    list.LayoutOrder = 2
    list.Parent = panel
    UI.VerticalStack(list, 8)

    for index, objective in ipairs(viewModel.objectives or {}) do
        local row = UI.Panel(list, "Objective" .. index, UDim2.new(1, -8, 0, 78))
        UI.Inset(row, 10)
        local title = UI.Label(row, "Title", tostring(objective.title or "Objective"), UDim2.new(1, -112, 0, 24), 14, Theme.Color.Text)
        title.Font = Theme.Font.Strong
        local detail = UI.Label(row, "Detail", tostring(objective.detail or ""), UDim2.new(1, -112, 0, 30), 11, Theme.Color.TextMuted)
        detail.Position = UDim2.fromOffset(0, 27)
        local status = UI.Label(row, "Status", tostring(objective.statusText or "Status unknown"), UDim2.fromOffset(100, 34), 10, Theme.Color.Teal)
        status.Position = UDim2.new(1, -100, 0.5, -17)
        status.TextXAlignment = Enum.TextXAlignment.Right
    end

    local close = UI.ActionButton(panel, "Close", "CLOSE", actions and actions.onClose)
    close.LayoutOrder = 3
    return root
end

return ObjectiveBoard
