--!strict
-- Reusable, presentation-only UI primitives. No gameplay authority or remotes live here.

local Theme = require(script.Parent.Theme)

local Components = {}

local function corner(parent: Instance, radius: UDim)
    local item = Instance.new("UICorner")
    item.CornerRadius = radius
    item.Parent = parent
    return item
end

local function stroke(parent: Instance, color: Color3?, transparency: number?)
    local item = Instance.new("UIStroke")
    item.Color = color or Theme.Color.Edge
    item.Transparency = transparency or 0.25
    item.Thickness = 1
    item.Parent = parent
    return item
end

function Components.Panel(parent: Instance, name: string, size: UDim2, position: UDim2?)
    local frame = Instance.new("Frame")
    frame.Name = name
    frame.Size = size
    frame.Position = position or UDim2.fromOffset(0, 0)
    frame.BackgroundColor3 = Theme.Color.Surface
    frame.BackgroundTransparency = 0.04
    frame.BorderSizePixel = 0
    frame.Parent = parent
    corner(frame, Theme.Radius.Medium)
    stroke(frame)
    return frame
end

function Components.Label(parent: Instance, name: string, value: string, size: UDim2, textSize: number?, color: Color3?)
    local label = Instance.new("TextLabel")
    label.Name = name
    label.Size = size
    label.BackgroundTransparency = 1
    label.Font = Theme.Font.Body
    label.Text = value
    label.TextColor3 = color or Theme.Color.Text
    label.TextSize = textSize or 16
    label.TextWrapped = true
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextYAlignment = Enum.TextYAlignment.Center
    label.Parent = parent
    return label
end

function Components.SectionTitle(parent: Instance, value: string, size: UDim2?)
    local label = Components.Label(parent, "SectionTitle", string.upper(value), size or UDim2.new(1, 0, 0, 22), 11, Theme.Color.TextMuted)
    label.Font = Theme.Font.Strong
    label.TextXAlignment = Enum.TextXAlignment.Left
    return label
end

function Components.ActionButton(parent: Instance, name: string, value: string, callback: (() -> ())?, style: string?)
    local button = Instance.new("TextButton")
    button.Name = name
    button.Size = UDim2.new(1, 0, 0, Theme.Layout.MinimumTouchTarget)
    button.BackgroundColor3 = style == "primary" and Theme.Color.Teal or Theme.Color.SurfaceRaised
    button.BorderSizePixel = 0
    button.AutoButtonColor = true
    button.Font = Theme.Font.Strong
    button.Text = value
    button.TextSize = 15
    button.TextColor3 = style == "primary" and Theme.Color.Canvas or Theme.Color.Text
    button.Parent = parent
    corner(button, Theme.Radius.Small)
    stroke(button, style == "primary" and Theme.Color.Teal or Theme.Color.Edge, 0.35)
    if callback then
        button.Activated:Connect(callback)
    end
    return button
end

function Components.Status(parent: Instance, name: string, value: string, state: string, size: UDim2?)
    local colors = {
        Available = Theme.Color.Teal,
        InProgress = Theme.Color.Amber,
        Pending = Theme.Color.Amber,
        Rejected = Theme.Color.Danger,
        Completed = Theme.Color.Moonlight,
        Unavailable = Theme.Color.TextMuted,
        Unknown = Theme.Color.TextMuted,
    }
    local frame = Components.Panel(parent, name, size or UDim2.new(1, 0, 0, 38))
    frame.BackgroundColor3 = Theme.Color.SurfaceInset
    local marker = Instance.new("Frame")
    marker.Name = "StateMarker"
    marker.Size = UDim2.fromOffset(3, 18)
    marker.Position = UDim2.fromOffset(10, 10)
    marker.BackgroundColor3 = colors[state] or Theme.Color.TextMuted
    marker.BorderSizePixel = 0
    marker.Parent = frame
    corner(marker, UDim.new(1, 0))
    local label = Components.Label(frame, "StatusText", value, UDim2.new(1, -28, 1, 0), 13, Theme.Color.Text)
    label.Position = UDim2.fromOffset(20, 0)
    return frame
end

function Components.VerticalStack(parent: Instance, padding: number?)
    local layout = Instance.new("UIListLayout")
    layout.FillDirection = Enum.FillDirection.Vertical
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, padding or 8)
    layout.Parent = parent
    return layout
end

function Components.Inset(parent: Instance, amount: number?)
    local inset = Instance.new("UIPadding")
    local value = amount or Theme.Layout.PanelPadding
    inset.PaddingTop = UDim.new(0, value)
    inset.PaddingBottom = UDim.new(0, value)
    inset.PaddingLeft = UDim.new(0, value)
    inset.PaddingRight = UDim.new(0, value)
    inset.Parent = parent
    return inset
end

return table.freeze(Components)
