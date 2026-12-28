--!strict
-- FormingMatch cancellation and all-source-lock readiness regression.
local ServerScriptService = game:GetService("ServerScriptService")
local RepositoryModule = require(ServerScriptService:WaitForChild("RuinedSeasonServices"):WaitForChild("MatchmakingQueueRepository"))

local now = 4000
local data = {}
local store = {}
function store:GetAsync(key: string) return data[key] end
function store:UpdateAsync(key: string, transform: (any) -> any)
	local nextValue = transform(data[key])
	data[key] = nextValue
	return nextValue
end
local dataStoreService = {}
function dataStoreService:GetDataStore(_name: string) return store end
local repository = RepositoryModule.new({
	DataStoreService = dataStoreService,
	Config = { MatchMinimumPlayers = 2, MatchMaximumPlayers = 12 },
	Clock = function() return now end,
	IsMapRuntimeReady = function(_mapId: string) return true end,
})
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
local function group(groupId: string, lobbyId: string, jobId: string, firstUserId: number, queuedAt: number)
	return {
		GroupId = groupId,
		GroupKind = "Party",
		GroupGeneration = 1,
		GroupRevision = 2,
		RoleEligibility = "ControllerOrSurvivor",
		LobbyId = lobbyId,
		LobbyRevision = 4,
		MapId = "HollowForest",
		SourcePlaceId = 100,
		SourceJobId = jobId,
		QueuedAt = queuedAt,
		Members = {
			{ UserId = firstUserId, JoinOrder = 1, JoinedAt = now + 1 },
			{ UserId = firstUserId + 1, JoinOrder = 2, JoinedAt = now + 2 },
		},
	}
end
local function lockAck(g: any, token: string)
	return {
		SourceJobId = g.SourceJobId,
		StartToken = token,
		ExpectedLobbyRevision = g.LobbyRevision,
		LockedLobbyRevision = g.LobbyRevision,
		ExpectedGroupRevision = g.GroupRevision,
		LockedGroupRevision = g.GroupRevision + 1,
		GroupGeneration = g.GroupGeneration,
		Members = g.Members,
	}
end
local ok, lease = repository:AcquireWorkerLease("MUTATION_WORKER", 120)
expect(ok, true, "worker lease")

run("removing a group recomputes remaining cohort age and is idempotent", function()
	local older = group("PARTY_REMOVE_A", "LOBBY_REMOVE_A", "JOB_REMOVE_A", 9101, 3900)
	local newer = group("PARTY_REMOVE_B", "LOBBY_REMOVE_B", "JOB_REMOVE_B", 9201, 3950)
	expect(repository:EnqueueGroup(older), true, "older group queued")
	expect(repository:EnqueueGroup(newer), true, "newer group queued")
	local created, forming = repository:CreateFormingMatch(lease.OwnerId, lease.Fence, {
		MatchId = "FORMING_REMOVE_A", MapId = "HollowForest", OperationId = "CREATE_REMOVE_A",
		GroupIds = { older.GroupId, newer.GroupId },
	})
	expect(created, true, "forming match created")
	expect(forming.CohortStartedAt, 3900, "initial cohort")
	local removed, updated = repository:RemoveGroupFromFormingMatch(
		lease.OwnerId, lease.Fence, forming.MatchId, forming.Revision, "REMOVE_OLDER_A", older.GroupId
	)
	expect(removed, true, "older group removed")
	expect(updated.RosterSize, 2, "remaining roster size")
	expect(updated.CohortStartedAt, 3950, "cohort recomputed from remaining group")
	local replay, replayed = repository:RemoveGroupFromFormingMatch(
		lease.OwnerId, lease.Fence, forming.MatchId, forming.Revision, "REMOVE_OLDER_A", older.GroupId
	)
	expect(replay, true, "same removal operation idempotent")
	expect(replayed.Revision, updated.Revision, "replay does not increment revision")
	local cancelled, terminal = repository:RemoveGroupFromFormingMatch(
		lease.OwnerId, lease.Fence, forming.MatchId, updated.Revision, "REMOVE_LAST_B", newer.GroupId
	)
	expect(cancelled, true, "last group removed")
	expect(terminal.State, "Cancelled", "empty FormingMatch cancelled")
	expect(#repository:GetFormingMatches(), 0, "cancelled match not allocatable")
end)

run("reservation is ready only after every exact source group lock is acknowledged", function()
	local a = group("PARTY_READY_A", "LOBBY_READY_A", "JOB_READY_A", 9301, 3980)
	local b = group("PARTY_READY_B", "LOBBY_READY_B", "JOB_READY_B", 9401, 3990)
	expect(repository:EnqueueGroup(a), true, "ready group A queued")
	expect(repository:EnqueueGroup(b), true, "ready group B queued")
	local created, forming = repository:CreateFormingMatch(lease.OwnerId, lease.Fence, {
		MatchId = "FORMING_READY_A", MapId = "HollowForest", OperationId = "CREATE_READY_A",
		GroupIds = { a.GroupId, b.GroupId },
	})
	expect(created, true, "ready match created")
	local begun, reservation = repository:BeginFormingMatchReservation(
		lease.OwnerId, lease.Fence, forming.MatchId, forming.Revision, "RES_READY_A"
	)
	expect(begun, true, "reservation begun")
	local readyBefore = repository:GetReadyReservations(lease.OwnerId, lease.Fence)
	expect(#readyBefore, 0, "no ready reservation before locks")
	for index, g in ipairs(reservation.SelectedGroups) do
		expect(repository:AcknowledgeGroupLock(lease.OwnerId, lease.Fence, reservation.ReservationId,
			g.GroupId, lockAck(g, "TOKEN_READY_" .. tostring(index) .. "_123456")), true, "lock ack")
	end
	local readyAfter = repository:GetReadyReservations(lease.OwnerId, lease.Fence)
	expect(#readyAfter, 1, "reservation ready after all locks")
	expect(readyAfter[1].ReservationId, reservation.ReservationId, "ready reservation identity")
end)

repository:Destroy()
print(string.format("FormingMatch queue mutation self-test: %d/2 passed", passed))
