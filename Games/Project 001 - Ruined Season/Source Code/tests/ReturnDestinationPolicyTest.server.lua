--!strict
-- Deterministic destination-policy tests; no live teleport is performed.
local Services = game:GetService("ServerScriptService"):WaitForChild("RuinedSeasonServices")
local Policy = require(Services:WaitForChild("ReturnDestinationPolicy"))

local policy = Policy.new({
	LobbyPlaceId = 12345,
	MatchPlaceId = 54321,
	ApprovedDestinationPlaceIds = { 12345 },
	AllowPublicFallback = false,
})
assert(policy.Version == "RS_RETURN_DESTINATION_V1", "Policy version mismatch")
assert(policy.Deterministic == true and table.isfrozen(policy), "Policy must be immutable")

local aggregate = {
	Result = {
		MatchId = "match-return-01",
		ResultId = "result-01",
		Participants = { { UserId = 1001 } },
	},
	ReturnPolicyVersion = policy.Version,
}
local matchRecord = {
	MatchId = "match-return-01",
	SourcePlaceId = 12345,
	SourceJobId = "original-lobby-job",
}
local participant = { UserId = 1001 }
local destination, reason = policy:ResolveDestination(matchRecord, participant, aggregate)
assert(destination ~= nil and reason == nil, "Original lobby should resolve")
assert(destination.Approved == true, "Destination must carry explicit approval")
assert(destination.DestinationPlaceId == 12345, "Wrong original place")
assert(destination.ServerInstanceId == "original-lobby-job", "Wrong original server")

local entry = {
	MatchId = "match-return-01",
	ResultId = "result-01",
	ReturnId = "return-01",
	UserId = 1001,
	ReturnAttemptId = "attempt-01",
	TargetDestinationPolicyVersion = policy.Version,
	TargetDestinationPlaceId = destination.DestinationPlaceId,
	TargetDestinationServerId = destination.ServerInstanceId,
	State = "Claimed",
}
local context = {
	MatchId = "match-return-01",
	ResultId = "result-01",
	ReturnId = "return-01",
	UserId = 1001,
	ReturnAttemptId = "attempt-01",
	DestinationPlaceId = 12345,
	DestinationJobId = "original-lobby-job",
	DestinationPolicyVersion = policy.Version,
}
local accepted, validationReason = policy:ValidateArrival(context, entry, aggregate)
assert(accepted == true and validationReason == nil, "Matching arrival should be accepted")
context.DestinationJobId = "different-server"
accepted = policy:ValidateArrival(context, entry, aggregate)
assert(accepted == false, "Wrong destination server must be rejected")

local missingSource = { MatchId = "match-return-01" }
destination, reason = policy:ResolveDestination(missingSource, participant, aggregate)
assert(destination == nil and reason == "OriginalLobbyServerUnavailableAndFallbackNotApproved",
	"Missing original server must fail closed when fallback is disabled")

print("ReturnDestinationPolicyTest passed")
