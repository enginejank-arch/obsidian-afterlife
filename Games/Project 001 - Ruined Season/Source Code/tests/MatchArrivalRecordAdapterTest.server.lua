--!strict
local MatchArrivalService = require("../src/server/Services/MatchArrivalService")

local function expect(value, message)
	if not value then error(message) end
end

local record = MatchArrivalService.BuildRuntimeMatchRecord({
	ReservationId = "RES_A",
	MatchId = "MATCH_A",
	MapId = "HollowForest",
	Roster = {
		{ UserId = 202, JoinedAt = 102, JoinOrder = 2, PartyId = "P_B", TicketId = "T_B", Role = "Survivor" },
		{ UserId = 201, JoinedAt = 101, JoinOrder = 1, PartyId = "P_A", TicketId = "T_A", Role = "Threat", ThreatRole = "Warden" },
	},
}, "HollowForest")
expect(record ~= nil, "valid reservation failed to produce match record")
expect(record.State == "Completed" and record.MatchId == "MATCH_A", "transfer-complete state missing")
expect(record.RosterUserIds[1] == 201 and record.RosterUserIds[2] == 202, "frozen join order not preserved")
expect(record.RoleAssignments["201"].Role == "Threat", "frozen Threat role missing")
expect(record.RoleAssignments["201"].ThreatRole == "Warden", "frozen ThreatRole missing")
expect(record.RoleAssignments["202"].Role == "Survivor", "frozen Survivor role missing")

local duplicate = MatchArrivalService.BuildRuntimeMatchRecord({
	ReservationId = "RES_B",
	MatchId = "MATCH_B",
	MapId = "HollowForest",
	Roster = {
		{ UserId = 201, JoinedAt = 101, JoinOrder = 1, Role = "Threat", ThreatRole = "Warden" },
		{ UserId = 201, JoinedAt = 102, JoinOrder = 2, Role = "Survivor" },
	},
}, "HollowForest")
expect(duplicate == nil, "duplicate user in frozen roster accepted")

local invalidRole = MatchArrivalService.BuildRuntimeMatchRecord({
	ReservationId = "RES_C",
	MatchId = "MATCH_C",
	MapId = "HollowForest",
	Roster = {
		{ UserId = 201, JoinedAt = 101, JoinOrder = 1, Role = "Monster" },
	},
}, "HollowForest")
expect(invalidRole == nil, "invalid role accepted by match-record adapter")

print("MatchArrival record adapter self-test: 3/3 passed")
return true
