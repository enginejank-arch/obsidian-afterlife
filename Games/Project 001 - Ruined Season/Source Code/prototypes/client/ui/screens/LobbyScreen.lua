--!strict
-- Lobby composition. The caller supplies a normalized view model from approved lobby state.
-- This screen never invents queue, party, map-vote, or match-start status.

local Theme = require(script.Parent.Parent.Theme)
local UI = require(script.Parent.Parent.Components)

local LobbyScreen = {}

local function addText(parent: Instance, name: string, value: string, height: number, color: Color3?)
    return UI.Label(parent, name, value, UDim2.new(1, 0, 0, height), 14, color)
end

function LobbyScreen.Mount(screenGui: ScreenGui, viewModel: {[string]: any}, actions: {[string]: any}?)
    local root = Instance.new("Frame")
    root.Name = "LobbyScreen"
    root.Size = UDim2.fromScale(1, 1)
    root.BackgroundColor3 = Theme.Color.Canvas
    root.BorderSizePixel = 0
    root.Parent = screenGui

    local header = UI.Label(root, "Brand", "AFTERLIFE", UDim2.new(1, -180, 0, 42), 25, Theme.Color.Text)
    header.Position = UDim2.fromOffset(24, 18)
    header.Font = Theme.Font.Display

    local subtitle = UI.Label(root, "Subtitle", "SURVIVAL // FIELD BRIEFING", UDim2.new(1, -48, 0, 20), 10, Theme.Color.TextMuted)
    subtitle.Position = UDim2.fromOffset(26, 58)
    subtitle.Font = Theme.Font.Mono

    -- Shop is a first-class lobby destination. The composition root injects the
    -- local action that opens ShopController's existing panel; this screen owns
    -- navigation only, never catalog, pricing, entitlement or purchase behavior.
    local shopGui = screenGui.Parent and screenGui.Parent:FindFirstChild("AfterlifeShop")
    local shopRequest = shopGui and shopGui:FindFirstChild("OpenShopRequest")
    local openShop = actions and actions.onShop
    if typeof(openShop) ~= "function" and shopRequest and shopRequest:IsA("BindableEvent") then
        openShop = function()
            shopRequest:Fire()
        end
    end
    local shopAction = UI.ActionButton(root, "ShopNavigation", "SHOP", openShop, "secondary")
    shopAction.Size = UDim2.fromOffset(116, Theme.Layout.MinimumTouchTarget)
    shopAction.Position = UDim2.new(1, -140, 0, 18)
    shopAction.LayoutOrder = 4
    shopAction.Selectable = true
    shopAction.SelectionOrder = 4
    if not openShop then
        shopAction.Active = false
        shopAction.AutoButtonColor = false
        shopAction.BackgroundTransparency = 0.35
    end

    local party = UI.Panel(root, "PartyPanel", UDim2.new(0.58, -30, 0, 270), UDim2.new(0, 24, 0, 100))
    UI.Inset(party, 16)
    UI.VerticalStack(party, 10)
    UI.SectionTitle(party, "Expedition party", UDim2.new(1, 0, 0, 20))
    addText(party, "PartyState", viewModel.partyStatus or "Party status unavailable", 28, Theme.Color.Text)
    addText(party, "Roster", viewModel.rosterSummary or "Roster details will appear when confirmed.", 44, Theme.Color.TextMuted)
    addText(party, "QueueState", viewModel.queueStatus or "Not queued", 30, Theme.Color.Teal)

    local action = UI.ActionButton(party, "QueueAction", viewModel.primaryActionLabel or "CONTINUE", actions and actions.onPrimary, "primary")
    action.LayoutOrder = 20
    if not (actions and actions.onPrimary) then
        action.Active = false
        action.AutoButtonColor = false
        action.BackgroundTransparency = 0.35
    end

    local briefing = UI.Panel(root, "BriefingPanel", UDim2.new(0.34, -30, 0, 270), UDim2.new(0.66, 6, 0, 100))
    UI.Inset(briefing, 16)
    UI.VerticalStack(briefing, 10)
    UI.SectionTitle(briefing, "Field briefing", UDim2.new(1, 0, 0, 20))
    addText(briefing, "MapName", viewModel.mapName or "Location pending", 32)
    addText(briefing, "MapDescription", viewModel.mapDescription or "Briefing information is not yet available.", 90, Theme.Color.TextMuted)
    addText(briefing, "Readiness", viewModel.readinessText or "Awaiting confirmed session state", 42, Theme.Color.Amber)

    local footer = UI.Label(root, "Footer", "Stay together. Read the field. Trust confirmed signals.", UDim2.new(1, -48, 0, 24), 11, Theme.Color.TextMuted)
    footer.Position = UDim2.new(0, 24, 1, -38)

    return root
end

return LobbyScreen
