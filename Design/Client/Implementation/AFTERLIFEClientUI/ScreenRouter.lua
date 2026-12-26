--!strict
-- Minimal screen composition router. State acquisition, revision validation, remotes,
-- input actions and lifecycle ownership are intentionally injected by a later integration layer.

local LobbyScreen = require(script.Parent.Screens.LobbyScreen)
local MatchHUD = require(script.Parent.Screens.MatchHUD)

local ScreenRouter = {}
local activeRoot: Instance? = nil

function ScreenRouter.Mount(screenGui: ScreenGui, screenName: string, viewModel: {[string]: any}, actions: {[string]: any}?)
    if activeRoot then
        activeRoot:Destroy()
        activeRoot = nil
    end

    if screenName == "Lobby" then
        activeRoot = LobbyScreen.Mount(screenGui, viewModel, actions)
    elseif screenName == "MatchHUD" then
        activeRoot = MatchHUD.Mount(screenGui, viewModel)
    else
        error("Unsupported AFTERLIFE screen: " .. tostring(screenName))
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
