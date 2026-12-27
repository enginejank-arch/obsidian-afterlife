--!strict
-- RUINED_SEASON client UI foundation.
-- Palette values are implementation candidates derived from the approved visual direction;
-- they do not change gameplay rules or communicate hidden server state.

local Theme = {
    Color = {
        Canvas = Color3.fromRGB(11, 17, 25),
        Surface = Color3.fromRGB(20, 29, 39),
        SurfaceRaised = Color3.fromRGB(29, 40, 50),
        SurfaceInset = Color3.fromRGB(14, 22, 30),
        Edge = Color3.fromRGB(65, 80, 91),
        Text = Color3.fromRGB(235, 239, 237),
        TextMuted = Color3.fromRGB(166, 179, 181),
        Teal = Color3.fromRGB(117, 174, 166),
        Amber = Color3.fromRGB(218, 157, 91),
        Danger = Color3.fromRGB(190, 103, 98),
        Moonlight = Color3.fromRGB(205, 214, 210),
        Focus = Color3.fromRGB(225, 190, 132),
    },
    Font = {
        Display = Enum.Font.GothamSemibold,
        Body = Enum.Font.Gotham,
        Strong = Enum.Font.GothamBold,
        Mono = Enum.Font.RobotoMono,
    },
    Radius = {
        Small = UDim.new(0, 5),
        Medium = UDim.new(0, 9),
        Large = UDim.new(0, 14),
    },
    Motion = {
        Fast = 0.12,
        Standard = 0.18,
        Slow = 0.26,
    },
    Layout = {
        Gutter = 18,
        PanelPadding = 14,
        MinimumTouchTarget = 44,
    },
}

return table.freeze(Theme)
