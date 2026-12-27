--!strict
-- RUINED_SEASON | MapSoundscapeState
-- Selects restrained ambience-layer weights from approved map/world state.
-- Pure policy only: no sound creation, playback, random events, or asset IDs.
-- Map identity is decorative atmosphere, never a source of hidden gameplay information.
-- The caller must provide authoritative map/weather/power state.
-- Status: vault-side prototype; not integrated, tested, or runtime-verified.

export type MapId = "ForgottenValley" | "HollowForest"
export type Weather = "Clear" | "Rain" | "Storm"
export type PowerState = "Unknown" | "Online" | "Offline"

export type LayerWeights = {
    WindPressure: number,
    StructuralStress: number,
    WeatherAir: number,
    CanopyAir: number,
    FoliageBed: number,
    DistantOrganic: number,
    FacilityHum: number,
    ElectricalTexture: number,
}

local MapPolicy = {}

local ZERO: LayerWeights = {
    WindPressure = 0,
    StructuralStress = 0,
    WeatherAir = 0,
    CanopyAir = 0,
    FoliageBed = 0,
    DistantOrganic = 0,
    FacilityHum = 0,
    ElectricalTexture = 0,
}

local function clamp01(value: number): number
    return math.max(0, math.min(1, value))
end

function MapPolicy.Resolve(mapId: MapId, weather: Weather?, power: PowerState?): LayerWeights
    local result = table.clone(ZERO)
    local currentWeather = weather or "Clear"
    local currentPower = power or "Unknown"

    if mapId == "ForgottenValley" then
        result.WindPressure = 0.34
        result.StructuralStress = 0.12
        result.WeatherAir = currentWeather == "Storm" and 0.42
            or (currentWeather == "Rain" and 0.28 or 0.12)
        result.FacilityHum = currentPower == "Online" and 0.16 or 0
        result.ElectricalTexture = currentPower == "Offline" and 0.08 or 0
    elseif mapId == "HollowForest" then
        result.CanopyAir = currentWeather == "Storm" and 0.20 or 0.32
        result.FoliageBed = currentWeather == "Rain" and 0.22 or 0.16
        result.DistantOrganic = 0.06
        result.FacilityHum = currentPower == "Online" and 0.12 or 0
        result.ElectricalTexture = currentPower == "Offline" and 0.06 or 0
    end

    -- Headroom is intentional. These are layer targets, not permission to sum
    -- everything to full scale. The adapter should apply its own master ambience cap.
    for key, value in pairs(result) do
        result[key] = clamp01(value)
    end
    return result
end

function MapPolicy.GetSupportedMaps(): {MapId}
    return {"ForgottenValley", "HollowForest"}
end

function MapPolicy.Validate(): {string}
    local issues = {}
    for _, mapId in ipairs(MapPolicy.GetSupportedMaps()) do
        local weights = MapPolicy.Resolve(mapId, "Storm", "Offline")
        for layer, value in pairs(weights) do
            if value < 0 or value > 1 then
                table.insert(issues, mapId .. "/" .. layer .. ": gain outside 0..1")
            end
        end
    end
    table.sort(issues)
    return issues
end

return MapPolicy
