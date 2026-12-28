--!strict
-- A single PartyService group dispatch must not transition/complete the social lobby.
local ServerScriptService = game:GetService("ServerScriptService")
local CoordinatorModule = require(ServerScriptService:WaitForChild("RuinedSeasonServices"):WaitForChild("MatchCoordinator"))

local passed = 0
local function expect(actual: any, expected: any, label: string)
	if actual ~= expected then error(string.format("%s: expected %s, got %s", label, tostring(expected), tostring(actual))) end
end
local function run(name: string, callback: () -> ())
	local ok, reason = pcall(callback)
	if not ok then error("FAIL " .. name .. ": " .. tostring(reason)) end
	passed += 1
	print("PASS " .. name)
end
local lobbyCalls = 0
local backendCalls = 0
local lastSnapshot = nil
local backendMode = "Launched"
local backend = {}
function backend:LaunchCompositeGroup(_matchId: string, snapshot: any)
	backendCalls += 1
	lastSnapshot = snapshot
	if backendMode == "Throw" then error("uncertain source server call") end
	if backendMode == "Reject" then return false, "PlayerUnavailable" end
	return true, backendMode
end
function backend:ReconcileCompositeTransfer(_matchId: string)
	if backendMode == "Throw" then
		return "LaunchUnknown", { Groups = { { GroupId = "PARTY_LOCAL", State = "Claimed" } } }
	end
	return "Prepared", { Groups = { { GroupId = "PARTY_LOCAL", State = "Pending" } } }
end
local lobbyService = {
	ValidateStartToken = function() lobbyCalls += 1; error("composite dispatch must not validate a lobby-wide start token") end,
	MarkTransferring = function() lobbyCalls += 1; error("composite dispatch must not mark the entire lobby Transferring") end,
	CompleteTransfer = function() lobbyCalls += 1; error("composite dispatch must not complete the entire lobby") end,
}
local coordinator = CoordinatorModule.new({
	LobbyService = lobbyService,
	Backend = backend,
	Players = {},
	Config = { LobbyPlaceId = 100 },
	JobId = "JOB_LOCAL",
	PlaceId = 100,
})
local snapshot = {
	GroupId = "PARTY_LOCAL",
	GroupKind = "Party",
	GroupGeneration = 1,
	RoleEligibility = "ControllerOrSurvivor",
	LobbyId = "LOBBY_SHARED",
	MapId = "HollowForest",
	ExpectedLobbyRevision = 4,
	LockedLobbyRevision = 4,
	ExpectedGroupRevision = 2,
	LockedGroupRevision = 3,
	ReservationId = "RES_LOCAL",
	StartToken = "TOKEN_LOCAL_123456789",
	SourceJobId = "JOB_LOCAL",
	SourcePlaceId = 100,
	UserIds = { 9001, 9002 },
	Members = {
		{ UserId = 9001, JoinOrder = 1, JoinedAt = 1, Ready = true },
		{ UserId = 9002, JoinOrder = 2, JoinedAt = 2, Ready = true },
	},
}

run("group dispatch invokes backend and never changes social lobby state", function()
	backendMode = "Launched"
	local ok, status = coordinator:BeginCompositeTransfer("MATCH_LOCAL", snapshot)
	expect(ok, true, "dispatch accepted")
	expect(status, "Launched", "launch outcome")
	expect(backendCalls, 1, "backend called once")
	expect(lastSnapshot.GroupId, snapshot.GroupId, "exact group passed")
	expect(lobbyCalls, 0, "no lobby-wide state transition")
end)

run("wrong source JobId is rejected before backend invocation", function()
	local forged = table.clone(snapshot)
	forged.SourceJobId = "JOB_OTHER"
	local before = backendCalls
	local ok, reason = coordinator:BeginCompositeTransfer("MATCH_LOCAL", forged)
	expect(ok, false, "wrong source rejected")
	expect(reason, "InvalidLocalGroupDispatch", "wrong source reason")
	expect(backendCalls, before, "backend not called")
end)

run("uncertain dispatch is acknowledged only when durable composite claim exists", function()
	backendMode = "Throw"
	local ok, status = coordinator:BeginCompositeTransfer("MATCH_LOCAL", snapshot)
	expect(ok, true, "durable claim prevents blind retry")
	expect(status, "Pending", "uncertain outcome")
	expect(lobbyCalls, 0, "still no lobby-wide transition")
end)

run("definitive pre-claim rejection remains a failure", function()
	backendMode = "Reject"
	local ok, reason = coordinator:BeginCompositeTransfer("MATCH_LOCAL", snapshot)
	expect(ok, false, "pre-claim failure returned")
	expect(reason, "PlayerUnavailable", "failure reason preserved")
end)

coordinator:Destroy()
print(string.format("MatchCoordinator PartyGroup transfer self-test: %d/4 passed", passed))
