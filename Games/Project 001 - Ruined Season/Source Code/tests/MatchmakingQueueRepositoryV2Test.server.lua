--!strict
-- OD-060/065/066/067/070 durable party queue repository contract tests.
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

local config = { MatchMinimumPlayers = 2, MatchMaximumPlayers = 12 }
local repository = RepositoryModule.new({
	DataStoreService = dataStoreService,
	Config = config,
	Clock = function() return now end,
	IsMapRuntimeReady = function(_mapId: string) return true end,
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
		table.insert(members, { UserId = userId + index - 1, JoinOrder = index * 2, JoinedAt = now + index })
	end
	local kind = if size == 1 then "Solo" else "Party"
	return {
		GroupId = groupId,
		GroupKind = kind,
		GroupGeneration = 1,
		GroupRevision = 2,
		RoleEligibility = "ControllerOrSurvivor",
		LobbyId = lobbyId,
		LobbyRevision = 4,
		MapId = mapId or "HollowForest",
		SourcePlaceId = 100,
		SourceJobId = jobId,
		QueuedAt = now,
		Members = members,
	}
end
local function lockAck(groupRecord: any, token: string)
	return {
		SourceJobId = groupRecord.SourceJobId,
		StartToken = token,
		ExpectedLobbyRevision = groupRecord.LobbyRevision,
		LockedLobbyRevision = groupRecord.LobbyRevision + 1,
		ExpectedGroupRevision = groupRecord.GroupRevision,
		LockedGroupRevision = groupRecord.GroupRevision + 1,
		GroupGeneration = groupRecord.GroupGeneration,
		Members = groupRecord.Members,
	}
end
local function rosterEntry(groupRecord: any, member: any)
	return {
		UserId = member.UserId,
		GroupId = groupRecord.GroupId,
		GroupKind = groupRecord.GroupKind,
		GroupGeneration = groupRecord.GroupGeneration,
		RoleEligibility = groupRecord.RoleEligibility,
		JoinOrder = member.JoinOrder,
		JoinedAt = member.JoinedAt,
	}
end

run("party and solo queue groups are stored independently from their social lobby", function()
	local party = group("PARTY_ABC", "LOBBY_SHARED", "JOB_PARTY", 2000, 3, "HollowForest")
	local solo = group("SOLO_2003", "LOBBY_SHARED", "JOB_SOLO", 2003, 1, "HollowForest")
	expect(repository:EnqueueGroup(party), true, "party enqueue")
	expect(repository:EnqueueGroup(solo), true, "solo enqueue")
	local queued = repository:GetQueuedGroups()
	expect(#queued, 2, "two independent groups")
	expect(queued[1].LobbyId, "LOBBY_SHARED", "social lobby identity")
	expect(queued[1].GroupId ~= queued[1].LobbyId, true, "party id differs from lobby id")
	expect(queued[1].RoleEligibility, "ControllerOrSurvivor", "party is initially Threat-eligible")
end)

run("legacy SurvivorOnly party metadata is accepted and normalized for initial role selection", function()
	local legacy = group("PARTY_LEGACY", "LOBBY_LEGACY", "JOB_LEGACY", 3500, 2, "HollowForest")
	legacy.RoleEligibility = "SurvivorOnly"
	expect(repository:EnqueueGroup(legacy), true, "legacy party enqueue")
	local queued = repository:GetQueuedGroups()
	local normalized = nil
	for _, candidate in ipairs(queued) do
		if candidate.GroupId == "PARTY_LEGACY" then normalized = candidate end
	end
	expect(normalized ~= nil, true, "legacy party stored")
	expect(normalized.RoleEligibility, "ControllerOrSurvivor", "legacy party normalized")
end)

run("social lobby cannot be enqueued as a 24-member matchmaking group", function()
	local invalid = group("LOBBY_24", "LOBBY_24", "JOB_24", 3000, 24, "RookeryFairgrounds")
	local ok, _, reason = repository:EnqueueGroup(invalid)
	expect(ok, false, "24-member social lobby enqueue")
	expect(reason, "InvalidQueueGroup", "social lobby rejection")
end)

run("duplicate users cannot be queued in another party or solo group", function()
	local ok, _, reason = repository:EnqueueGroup(group("SOLO_DUP", "LOBBY_DUP", "JOB_DUP", 2000, 1, "AshglassFoundry"))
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
	local g1 = group("SOLO_A", "LOBBY_A", "JOB_A", 4001, 1)
	local g2 = group("SOLO_B", "LOBBY_B", "JOB_B", 4002, 1)
	expect(repository:EnqueueGroup(g1), true, "enqueue solo A")
	expect(repository:EnqueueGroup(g2), true, "enqueue solo B")
	local lease = repository:Read().WorkerLease
	local begun, reservation = repository:BeginReservation(lease.OwnerId, lease.Fence, {
		ReservationId = "RES_1", MatchId = "MATCH_1", MapId = "HollowForest",
		GroupIds = { "SOLO_A", "SOLO_B" },
	})
	expect(begun, true, "begin reservation")
	local premature, _, prematureReason = repository:CommitReservation(
		lease.OwnerId, lease.Fence, reservation.ReservationId, {}
	)
	expect(premature, false, "premature commit")
	expect(prematureReason, "ReservationNotReadyOrInvalidRoster", "premature reason")
end)

run("exact group locks and frozen party metadata permit a valid 1v1 commit", function()
	local oldLease = repository:Read().WorkerLease
	local reservation = repository:Read().Reservations.RES_1
	local a = reservation.SelectedGroups[1]
	local b = reservation.SelectedGroups[2]
	local ackA = repository:AcknowledgeGroupLock(oldLease.OwnerId, oldLease.Fence, "RES_1", a.GroupId, lockAck(a, "TOKEN_A"))
	expect(ackA, true, "ack solo A")
	now += 31
	local takeover, newLease = repository:AcquireWorkerLease("WORKER_D", 30)
	expect(takeover, true, "replacement worker lease")
	local pendingLocks = repository:GetPendingLockRequests(newLease.OwnerId, newLease.Fence)
	expect(#pendingLocks, 1, "only unacknowledged group lock is replayed")
	expect(pendingLocks[1].GroupId, b.GroupId, "pending group identity")
	local ackB = repository:AcknowledgeGroupLock(newLease.OwnerId, newLease.Fence, "RES_1", b.GroupId, lockAck(b, "TOKEN_B"))
	expect(ackB, true, "ack solo B after worker restart")
	local roster = {
		rosterEntry(a, a.Members[1]),
		rosterEntry(b, b.Members[1]),
	}
	local committed, saved = repository:CommitReservation(newLease.OwnerId, newLease.Fence, "RES_1", roster)
	expect(committed, true, "commit reservation")
	expect(saved.State, "Committed", "committed state")
	expect(saved.Roster[1].RoleEligibility, "ControllerOrSurvivor", "solo role eligibility persisted")
	local outbox = repository:GetPendingDispatches(newLease.OwnerId, newLease.Fence)
	expect(#outbox, 2, "one dispatch per source group")
end)

run("dispatch acknowledgements are source-job and attempt fenced", function()
	local lease = repository:Read().WorkerLease
	local outbox = repository:GetPendingDispatches(lease.OwnerId, lease.Fence)
	local item = outbox[1]
	local claimed = repository:ClaimDispatch(lease.OwnerId, lease.Fence, item.OutboxId, "ATTEMPT_A", 30)
	expect(claimed, true, "dispatch claim")
	local wrongSource = repository:AcknowledgeDispatch("OTHER_JOB", item.OutboxId, "ATTEMPT_A", "TRANSFER_A")
	expect(wrongSource, false, "wrong source rejected")
	local acknowledged = repository:AcknowledgeDispatch(item.SourceJobId, item.OutboxId, "ATTEMPT_A", "TRANSFER_A")
	expect(acknowledged, true, "valid acknowledgement")
	local replay = repository:AcknowledgeDispatch(item.SourceJobId, item.OutboxId, "ATTEMPT_A", "TRANSFER_A")
	expect(replay, true, "idempotent acknowledgement")
end)

run("abort creates unlock work for every selected group including an unacknowledged lock", function()
	local party = group("PARTY_ABORT", "LOBBY_ABORT", "JOB_PARTY_ABORT", 5001, 2, "ForgottenValley")
	local solo = group("SOLO_ABORT", "LOBBY_ABORT", "JOB_SOLO_ABORT", 5003, 1, "ForgottenValley")
	expect(repository:EnqueueGroup(party), true, "enqueue abort party")
	expect(repository:EnqueueGroup(solo), true, "enqueue abort solo")
	local lease = repository:Read().WorkerLease
	local begun, reservation = repository:BeginReservation(lease.OwnerId, lease.Fence, {
		ReservationId = "RES_ABORT", MatchId = "MATCH_ABORT", MapId = "ForgottenValley",
		GroupIds = { "PARTY_ABORT", "SOLO_ABORT" },
	})
	expect(begun, true, "begin abort reservation")
	local savedParty = reservation.SelectedGroups[1]
	expect(repository:AcknowledgeGroupLock(lease.OwnerId, lease.Fence, "RES_ABORT", "PARTY_ABORT", lockAck(savedParty, "TOKEN_ABORT")), true, "ack party lock")
	local aborted, unlocks = repository:AbortReservation(lease.OwnerId, lease.Fence, "RES_ABORT", "SourceRevisionConflict")
	expect(aborted, true, "abort reservation")
	expect(#unlocks, 2, "unlock outbox includes both selected groups")
	local queuedBeforeUnlock = repository:GetQueuedGroups()
	local presentBeforeUnlock = false
	for _, candidate in ipairs(queuedBeforeUnlock) do
		if candidate.GroupId == "PARTY_ABORT" or candidate.GroupId == "SOLO_ABORT" then presentBeforeUnlock = true end
	end
	expect(presentBeforeUnlock, false, "groups withheld until source unlock")
	local partyUnlock = unlocks[1]
	local soloUnlock = unlocks[2]
	expect(repository:AcknowledgeUnlock("JOB_PARTY_ABORT", partyUnlock.UnlockId, "TOKEN_ABORT",
		savedParty.LobbyRevision + 1, savedParty.GroupRevision + 1, savedParty.GroupGeneration, true), true, "party unlock ack")
	local savedSolo = reservation.SelectedGroups[2]
	expect(repository:AcknowledgeUnlock("JOB_SOLO_ABORT", soloUnlock.UnlockId, "",
		savedSolo.LobbyRevision, savedSolo.GroupRevision, savedSolo.GroupGeneration, true), true, "unacknowledged solo no-op unlock ack")
	local queuedAfterUnlock = repository:GetQueuedGroups()
	local restoredParty, restoredSolo = nil, nil
	for _, candidate in ipairs(queuedAfterUnlock) do
		if candidate.GroupId == "PARTY_ABORT" then restoredParty = candidate end
		if candidate.GroupId == "SOLO_ABORT" then restoredSolo = candidate end
	end
	expect(restoredParty ~= nil, true, "party restored")
	expect(restoredSolo ~= nil, true, "solo restored")
	expect(restoredParty.QueuedAt, party.QueuedAt, "party queue age preserved")
	expect(restoredSolo.QueuedAt, solo.QueuedAt, "solo queue age preserved")
end)

repository:Destroy()
print(string.format("MatchmakingQueueRepository V2 self-test: %d/8 passed", passed))
