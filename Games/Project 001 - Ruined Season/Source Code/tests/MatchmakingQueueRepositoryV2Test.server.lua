--!strict
-- OD-065/066 durable queue repository contract tests.
-- Run with test.project.json in Roblox Studio; no production DataStore is touched.

local ServerScriptService = game:GetService("ServerScriptService")
local RepositoryModule = require(ServerScriptService:WaitForChild("RuinedSeasonServices"):WaitForChild("MatchmakingQueueRepository"))

local now = 1000
local data = {}
local store = {}
function store:GetAsync(key: string)
	return data[key]
end
function store:UpdateAsync(key: string, transform: (any) -> any)
	local nextValue = transform(data[key])
	data[key] = nextValue
	return nextValue
end
local dataStoreService = {}
function dataStoreService:GetDataStore(_name: string)
	return store
end

local config = { MinimumPlayers = 2, MaximumPlayers = 12 }
local repository = RepositoryModule.new({
	DataStoreService = dataStoreService,
	Config = config,
	Clock = function() return now end,
})

local passed = 0
local function expect(actual: any, expected: any, label: string)
	if actual ~= expected then
		error(string.format("%s: expected %s, got %s", label, tostring(expected), tostring(actual)))
	end
end
local function run(name: string, callback: () -> ())
	local ok, reason = pcall(callback)
	if not ok then error("FAIL " .. name .. ": " .. tostring(reason)) end
	passed += 1
	print("PASS " .. name)
end
local function group(groupId: string, lobbyId: string, jobId: string, userId: number, size: number, mapId: string?)
	local members = {}
	for index = 1, size do
		table.insert(members, { UserId = userId + index - 1, JoinOrder = index, JoinedAt = now + index })
	end
	return {
		GroupId = groupId,
		LobbyId = lobbyId,
		LobbyRevision = 4,
		MapId = mapId or "HollowForest",
		SourcePlaceId = 100,
		SourceJobId = jobId,
		QueuedAt = now,
		Members = members,
	}
end

run("social group queue accepts a full 24-member party", function()
	local ok = repository:EnqueueGroup(group("GROUP_24", "LOBBY_24", "JOB_24", 2000, 24, "RookeryFairgrounds"))
	expect(ok, true, "24-member enqueue")
end)

run("social group queue rejects more than 24 members", function()
	local oversized = group("GROUP_25", "LOBBY_25", "JOB_25", 3000, 24, "RookeryFairgrounds")
	table.insert(oversized.Members, { UserId = 3024, JoinOrder = 25, JoinedAt = now + 25 })
	local ok, _, reason = repository:EnqueueGroup(oversized)
	expect(ok, false, "25-member enqueue")
	expect(reason, "InvalidQueueGroup", "25-member rejection")
end)

run("duplicate users cannot be queued in another group", function()
	local ok, _, reason = repository:EnqueueGroup(group("GROUP_DUP", "LOBBY_DUP", "JOB_DUP", 2000, 1, "AshglassFoundry"))
	expect(ok, false, "duplicate user enqueue")
	expect(reason, "GroupAlreadyQueuedOrReservedOrCapacityReached", "duplicate reason")
end)

run("worker lease fencing rejects a stale worker", function()
	local okA, leaseA = repository:AcquireWorkerLease("WORKER_A", 30)
	expect(okA, true, "worker A lease")
	local okB, _, reasonB = repository:AcquireWorkerLease("WORKER_B", 30)
	expect(okB, false, "worker B blocked")
	expect(reasonB, "LeaseHeld", "worker B reason")
	now += 31
	local okC, leaseC = repository:AcquireWorkerLease("WORKER_C", 30)
	expect(okC, true, "worker C takeover")
	expect(leaseC.Fence > leaseA.Fence, true, "fence increments")
	local staleRenewal, staleReason = repository:RenewWorkerLease("WORKER_A", leaseA.Fence, 30)
	expect(staleRenewal, false, "stale worker renewal")
	expect(staleReason, "WorkerFenceRejected", "stale fence reason")
end)

run("reservation cannot commit before every source group lock is acknowledged", function()
	local g1 = group("GROUP_A", "LOBBY_A", "JOB_A", 4001, 1)
	local g2 = group("GROUP_B", "LOBBY_B", "JOB_B", 4002, 1)
	expect(repository:EnqueueGroup(g1), true, "enqueue group A")
	expect(repository:EnqueueGroup(g2), true, "enqueue group B")
	local lease = repository:Read().WorkerLease
	local begun, reservation = repository:BeginReservation(lease.OwnerId, lease.Fence, {
		ReservationId = "RES_1", MatchId = "MATCH_1", MapId = "HollowForest",
		GroupIds = { "GROUP_A", "GROUP_B" },
	})
	expect(begun, true, "begin reservation")
	local premature, _, prematureReason = repository:CommitReservation(
		lease.OwnerId, lease.Fence, reservation.ReservationId, {}
	)
	expect(premature, false, "premature commit")
	expect(prematureReason, "ReservationNotReadyOrInvalidRoster", "premature reason")
end)

run("exact group lock acknowledgements permit a valid 1v1 commit", function()
	local oldLease = repository:Read().WorkerLease
	local reservation = repository:Read().Reservations.RES_1
	local a = reservation.SelectedGroups[1]
	local b = reservation.SelectedGroups[2]
	local ackA = repository:AcknowledgeGroupLock(oldLease.OwnerId, oldLease.Fence, "RES_1", a.GroupId, {
		SourceJobId = a.SourceJobId, StartToken = "TOKEN_A",
		ExpectedLobbyRevision = a.LobbyRevision, LockedRevision = a.LobbyRevision + 1,
		Members = a.Members,
	})
	expect(ackA, true, "ack group A")
	now += 31
	local takeover, newLease = repository:AcquireWorkerLease("WORKER_D", 30)
	expect(takeover, true, "replacement worker lease")
	local pendingLocks = repository:GetPendingLockRequests(newLease.OwnerId, newLease.Fence)
	expect(#pendingLocks, 1, "only unacknowledged group lock is replayed")
	expect(pendingLocks[1].GroupId, b.GroupId, "pending group identity")
	local ackB = repository:AcknowledgeGroupLock(newLease.OwnerId, newLease.Fence, "RES_1", b.GroupId, {
		SourceJobId = b.SourceJobId, StartToken = "TOKEN_B",
		ExpectedLobbyRevision = b.LobbyRevision, LockedRevision = b.LobbyRevision + 1,
		Members = b.Members,
	})
	expect(ackB, true, "ack group B after worker restart")
	local roster = {
		{ UserId = a.Members[1].UserId, GroupId = a.GroupId, JoinOrder = 1, JoinedAt = a.Members[1].JoinedAt },
		{ UserId = b.Members[1].UserId, GroupId = b.GroupId, JoinOrder = 1, JoinedAt = b.Members[1].JoinedAt },
	}
	local committed, saved = repository:CommitReservation(newLease.OwnerId, newLease.Fence, "RES_1", roster)
	expect(committed, true, "commit reservation")
	expect(saved.State, "Committed", "committed state")
	local outbox = repository:GetPendingDispatches(lease.OwnerId, lease.Fence)
	expect(#outbox, 2, "one dispatch per source group")
end)

run("dispatch acknowledgements are source-job and attempt fenced", function()
	local lease = repository:Read().WorkerLease
	local outbox = repository:GetPendingDispatches(lease.OwnerId, lease.Fence)
	local item = outbox[1]
	local claimed, claim = repository:ClaimDispatch(lease.OwnerId, lease.Fence, item.OutboxId, "ATTEMPT_A", 30)
	expect(claimed, true, "dispatch claim")
	local wrongSource = repository:AcknowledgeDispatch("OTHER_JOB", item.OutboxId, "ATTEMPT_A", "TRANSFER_A")
	expect(wrongSource, false, "wrong source rejected")
	local acknowledged = repository:AcknowledgeDispatch(item.SourceJobId, item.OutboxId, "ATTEMPT_A", "TRANSFER_A")
	expect(acknowledged, true, "valid acknowledgement")
	local replay = repository:AcknowledgeDispatch(item.SourceJobId, item.OutboxId, "ATTEMPT_A", "TRANSFER_A")
	expect(replay, true, "idempotent acknowledgement")
end)

run("abort restores whole groups and emits exact unlock work", function()
	local g = group("GROUP_ABORT", "LOBBY_ABORT", "JOB_ABORT", 5001, 2, "ForgottenValley")
	expect(repository:EnqueueGroup(g), true, "enqueue abort group")
	local lease = repository:Read().WorkerLease
	local begun, reservation = repository:BeginReservation(lease.OwnerId, lease.Fence, {
		ReservationId = "RES_ABORT", MatchId = "MATCH_ABORT", MapId = "ForgottenValley",
		GroupIds = { "GROUP_ABORT" },
	})
	expect(begun, true, "begin abort reservation")
	local savedGroup = reservation.SelectedGroups[1]
	expect(repository:AcknowledgeGroupLock(lease.OwnerId, lease.Fence, "RES_ABORT", "GROUP_ABORT", {
		SourceJobId = savedGroup.SourceJobId, StartToken = "TOKEN_ABORT",
		ExpectedLobbyRevision = savedGroup.LobbyRevision, LockedRevision = savedGroup.LobbyRevision + 1,
		Members = savedGroup.Members,
	}), true, "ack abort lock")
	local aborted, unlocks = repository:AbortReservation(lease.OwnerId, lease.Fence, "RES_ABORT", "SourceRevisionConflict")
	expect(aborted, true, "abort reservation")
	expect(#unlocks, 1, "unlock outbox")
	local queuedBeforeUnlock = repository:GetQueuedGroups()
	local presentBeforeUnlock = false
	for _, candidate in ipairs(queuedBeforeUnlock) do
		if candidate.GroupId == "GROUP_ABORT" then presentBeforeUnlock = true end
	end
	expect(presentBeforeUnlock, false, "group withheld until source unlock")
	expect(repository:AcknowledgeUnlock("JOB_ABORT", unlocks[1].UnlockId, "TOKEN_ABORT", savedGroup.LobbyRevision + 2, true), true, "unlock ack")
	local queuedAfterUnlock = repository:GetQueuedGroups()
	local restored = nil
	for _, candidate in ipairs(queuedAfterUnlock) do if candidate.GroupId == "GROUP_ABORT" then restored = candidate end end
	expect(restored ~= nil, true, "group restored")
	expect(restored.QueuedAt, g.QueuedAt, "queue age preserved")
end)

repository:Destroy()
print(string.format("MatchmakingQueueRepository V2 self-test: %d/8 passed", passed))
