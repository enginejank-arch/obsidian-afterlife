--!strict
local RoleService = require("../src/server/Services/RoleService")

local function expect(value, message)
	if not value then error(message) end
end

local ok, normalized, reason = RoleService.ValidateFrozenAssignments(
	{ 101, 102 },
	"HollowForest",
	{
		["101"] = { UserId = 101, Role = "Threat", ThreatRole = "Warden" },
		["102"] = { UserId = 102, Role = "Survivor" },
	}
)
expect(ok, "valid frozen role assignment rejected: " .. tostring(reason))
expect(normalized[101].Role == "Threat" and normalized[102].Role == "Survivor", "frozen roles changed")

local multipleThreats = RoleService.ValidateFrozenAssignments(
	{ 101, 102 },
	"HollowForest",
	{
		["101"] = { Role = "Threat", ThreatRole = "Warden" },
		["102"] = { Role = "Threat", ThreatRole = "Warden" },
	}
)
expect(multipleThreats == false, "multiple Threat assignments accepted")

local wrongThreat = RoleService.ValidateFrozenAssignments(
	{ 101, 102 },
	"ForgottenValley",
	{
		["101"] = { Role = "Threat", ThreatRole = "Warden" },
		["102"] = { Role = "Survivor" },
	}
)
expect(wrongThreat == false, "map-incompatible ThreatRole accepted")

local survivorWithThreatRole = RoleService.ValidateFrozenAssignments(
	{ 101, 102 },
	"HollowForest",
	{
		["101"] = { Role = "Threat", ThreatRole = "Warden" },
		["102"] = { Role = "Survivor", ThreatRole = "Warden" },
	}
)
expect(survivorWithThreatRole == false, "Survivor carrying ThreatRole accepted")

local extraAssignment = RoleService.ValidateFrozenAssignments(
	{ 101, 102 },
	"HollowForest",
	{
		["101"] = { Role = "Threat", ThreatRole = "Warden" },
		["102"] = { Role = "Survivor" },
		["103"] = { Role = "Survivor" },
	}
)
expect(extraAssignment == false, "role assignment outside frozen roster accepted")

local duplicateRoster = RoleService.ValidateFrozenAssignments(
	{ 101, 101 },
	"HollowForest",
	{
		["101"] = { Role = "Threat", ThreatRole = "Warden" },
	}
)
expect(duplicateRoster == false, "duplicate roster identity accepted")

print("RoleService frozen-role self-test: 6/6 passed")
return true
