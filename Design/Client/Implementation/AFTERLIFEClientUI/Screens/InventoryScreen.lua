--!strict
-- Inventory presentation only. Item ownership, capacity, selection and use outcomes
-- must be supplied by a revision-checked server snapshot.

local Theme = require(script.Parent.Parent.Theme)
local UI = require(script.Parent.Parent.Components)

local InventoryScreen = {}

function InventoryScreen.Mount(screenGui: ScreenGui, viewModel: {[string]: any}, actions: {[string]: any}?)
    local root = Instance.new("Frame")
    root.Name = "InventoryScreen"
    root.Size = UDim2.fromScale(1, 1)
    root.BackgroundColor3 = Theme.Color.Canvas
    root.BackgroundTransparency = 0.08
    root.BorderSizePixel = 0
    root.Parent = screenGui

    local panel = UI.Panel(root, "InventoryPanel", UDim2.new(0, 480, 0, 420), UDim2.new(0.5, -240, 0.5, -210))
    UI.Inset(panel, 18)
    UI.VerticalStack(panel, 10)
    UI.SectionTitle(panel, "Field inventory", UDim2.new(1, 0, 0, 22))

    local capacity = UI.Label(panel, "Capacity", viewModel.capacityLabel or "Capacity unavailable", UDim2.new(1, 0, 0, 26), 12, Theme.Color.TextMuted)
    capacity.LayoutOrder = 1

    local items = Instance.new("ScrollingFrame")
    items.Name = "ItemList"
    items.Size = UDim2.new(1, 0, 1, -112)
    items.BackgroundTransparency = 1
    items.BorderSizePixel = 0
    items.ScrollBarThickness = 4
    items.AutomaticCanvasSize = Enum.AutomaticSize.Y
    items.CanvasSize = UDim2.fromOffset(0, 0)
    items.LayoutOrder = 2
    items.Parent = panel
    UI.VerticalStack(items, 7)

    for index, item in ipairs(viewModel.items or {}) do
        local row = UI.Panel(items, "Item" .. index, UDim2.new(1, -8, 0, 58))
        UI.Inset(row, 9)
        local name = UI.Label(row, "ItemName", tostring(item.name or "Unknown item"), UDim2.new(0.62, 0, 1, 0), 13, Theme.Color.Text)
        name.Font = Theme.Font.Strong
        local quantity = UI.Label(row, "Quantity", tostring(item.quantityLabel or ""), UDim2.new(0.34, 0, 1, 0), 12, Theme.Color.TextMuted)
        quantity.Position = UDim2.new(0.66, 0, 0, 0)
        quantity.TextXAlignment = Enum.TextXAlignment.Right
    end

    local selected = UI.Label(panel, "Selection", viewModel.selectionLabel or "No item selected", UDim2.new(1, 0, 0, 24), 11, Theme.Color.Teal)
    selected.LayoutOrder = 3
    local close = UI.ActionButton(panel, "Close", "CLOSE", actions and actions.onClose)
    close.LayoutOrder = 4
    return root
end

return InventoryScreen
