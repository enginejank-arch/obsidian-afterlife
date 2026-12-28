--!strict
-- Server-only return transport settings. Destination PlaceIds are sourced from MultiplayerConfig.
-- No PlaceId or private-server credential is fabricated here.
local MultiplayerConfig = require(script.Parent:WaitForChild("MultiplayerConfig"))

local Config = {
	LobbyPlaceId = MultiplayerConfig.LobbyPlaceId,
	MatchPlaceId = MultiplayerConfig.MatchPlaceId,
	ApprovedDestinationPlaceIds = { MultiplayerConfig.LobbyPlaceId },
	AllowPublicFallback = false,
	FallbackPublicLobbyPlaceId = nil,
	BuildTeleportOptions = function(destination: any, _returnSnapshot: any, _attemptIdentity: any)
		local options = Instance.new("TeleportOptions")
		if typeof(destination) ~= "table" or typeof(destination.DestinationPlaceId) ~= "number" then
			error("InvalidReturnDestination")
		end
		if typeof(destination.ServerInstanceId) == "string" and destination.ServerInstanceId ~= "" then
			options.ServerInstanceId = destination.ServerInstanceId
		elseif destination.DestinationKind == "ApprovedPublicFallback" then
			options.ForcePublicServer = true
		else
			error("ReturnDestinationMustSpecifyOriginalServerOrApprovedFallback")
		end
		return options
	end,
	ClassifyFailure = function(teleportResult: any, errorMessage: any, _returnSnapshot: any, _attemptIdentity: any)
		local text = string.upper(tostring(teleportResult) .. " " .. tostring(errorMessage))
		if string.find(text, "BUSY", 1, true) or string.find(text, "THROTT", 1, true) then return "TELEPORT_BUSY" end
		if string.find(text, "RESERVED", 1, true) or string.find(text, "SERVER", 1, true) then return "RESERVED_SERVER_UNAVAILABLE" end
		if string.find(text, "NETWORK", 1, true) or string.find(text, "TIMEOUT", 1, true) then return "NETWORK_ERROR" end
		return nil
	end,
}
return table.freeze(Config)
