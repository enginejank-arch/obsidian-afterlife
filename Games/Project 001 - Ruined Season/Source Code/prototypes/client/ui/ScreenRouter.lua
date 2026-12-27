--!strict
-- Minimal screen composition router. State acquisition, revision validation, remotes,
-- input actions and lifecycle ownership are intentionally injected by a later integration layer.

local LobbyScreen = require(script.Parent.Screens.LobbyScreen)
local MatchHUD = require(script.Parent.Screens.MatchHUD)
local RoleRevealScreen = require(script.Parent.Screens.RoleRevealScreen)
local ObjectiveBoard = require(script.Parent.Screens.ObjectiveBoard)
local InventoryScreen = require(script.Parent.Screens.InventoryScreen)

local ScreenRouter = {}
local activeRoot: Instance? = nil

function ScreenRouter.Mount(screenGui: ScreenGui, screenName: string, viewModel: {[string]: any}, actions: {[string]: any}?)
    if activeRoot then
        activeRoot:Destroy()
        activeRoot = nil
    end

    if screenName == "Lobby" then
        activeRoot = LobbyScreen.Mount(screenGui, viewModel, actions)
    elseif screenName == "RoleReveal" then
        activeRoot = RoleRevealScreen.Mount(screenGui, viewModel, actions)
    elseif screenName == "MatchHUD" then
        activeRoot = MatchHUD.Mount(screenGui, viewModel)
    elseif screenName == "ObjectiveBoard" then
        activeRoot = ObjectiveBoard.Mount(screenGui, viewModel, actions)
    elseif screenName == "Inventory" then
        activeRoot = InventoryScreen.Mount(screenGui, viewModel, actions)
    else
        error("Unsupported RUINED_SEASON screen: " .. tostring(screenName))
    end

    return activeRoot
end

function ScreenRouter.Unmount()
    if activeRoot then
        activeRoot:Destroy()
        activeRoot = nil
    end
end

return ScreenRouter
