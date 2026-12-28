--!strict
-- OD-060/065 durable FormingMatch index, append and reservation regression.
-- Run with test.project.json; fake DataStore only.

local ServerScriptService = game:GetService("ServerScriptService")
local RepositoryModule = require(ServerScriptService:WaitForChild("RuinedSeasonServices"):WaitForChild("MatchmakingQueueRepository"))

local now = 2000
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
local repository = RepositoryModule.new({
	DataStoreService = dataStoreService,
	Config = { MatchMinimumPlayers = 2, MatchMaximumPlayers = 12 },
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
local function group(groupId: string, lobbyId: string, jobId: string, firstUserId: number, size: number, queuedAt: number?)
	local members = {}
	for index = 1, size do
		table.insert(members, { UserId = firstUserId + index - 1, JoinOrder = index, JoinedAt = now + index })
	end
	return {
		GroupId = groupId,
		GroupKind = if size == 1 then "Solo" else "Party",
		GroupGeneration = 1,
		GroupRevision = 2,
		RoleEligibility = "ControllerOrSurvivor",
		LobbyId = lobbyId,
		LobbyRevision = 4,
		MapId = "HollowForest",
		SourcePlaceId = 100,
		SourceJobId = jobId,
		QueuedAt = queuedAt or now,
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
local function rosterEntries(groups: {any})
	local roster = {}
	for _, groupRecord in ipairs(groups) do
		for _, member in ipairs(groupRecord.Members) do
			table.insert(roster, {
				UserId = member.UserId,
				GroupId = groupRecord.GroupId,
				GroupKind = groupRecord.GroupKind,
				GroupGeneration = groupRecord.GroupGeneration,
				RoleEligibility = groupRecord.RoleEligibility,
				JoinOrder = member.JoinOrder,
				JoinedAt = member.JoinedAt,
			})
		end
	end
	return roster
end

local acquired, lease = repository:AcquireWorkerLease("FORMING_WORKER", 120)
expect(acquired, true, "worker lease acquired")

run("create moves whole queued groups into a durable FormingMatch", function()
	local party = group("PARTY_FORM_A", "LOBBY_FORM_A", "JOB_FORM_A", 6001, 3, 1980)
	local solo = group("SOLO_FORM_B", "LOBBY_FORM_B", "JOB_FORM_B", 6004, 1, 1990)
	expect(repository:EnqueueGroup(party), true, "party enqueued")
	expect(repository:EnqueueGroup(solo), true, "solo enqueued")
	local created, forming = repository:CreateFormingMatch(lease.OwnerId, lease.Fence, {
		MatchId = "FORMING_MATCH_A",
		MapId = "HollowForest",
		OperationId = "CREATE_FORM_A",
		GroupIds = { "PARTY_FORM_A", "SOLO_FORM_B" },
	})
	expect(created, true, "FormingMatch created")
	expect(forming.State, "Forming", "Forming state")
	expect(forming.RosterSize, 4, "initial roster size")
	expect(forming.CohortStartedAt, 1980, "oldest queued time anchors fill window")
	expect(#repository:GetQueuedGroups(), 0, "groups removed from queue ledger")
	local listed = repository:GetFormingMatches("HollowForest")
	expect(#listed, 1, "FormingMatch indexed by map")
	local replay, same = repository:CreateFormingMatch(lease.OwnerId, lease.Fence, {
		MatchId = "FORMING_MATCH_A",
		MapId = "HollowForest",
		OperationId = "CREATE_FORM_A",
		GroupIds = { "SOLO_FORM_B", "PARTY_FORM_A" },
	})
	expect(replay, true, "create retry idempotent")
	expect(same.Revision, forming.Revision, "idempotent create preserves revision")
end)

run("append is atomic, idempotent, revision-fenced and preserves cohort time", function()
	local forming = repository:GetFormingMatches()[1]
	local added = group("PARTY_FORM_C", "LOBBY_FORM_C", "JOB_FORM_C", 6005, 2, 1995)
	expect(repository:EnqueueGroup(added), true, "append group queued")
	local appended, updated = repository:AppendGroupsToFormingMatch(
		lease.OwnerId, lease.Fence, "FORMING_MATCH_A", forming.Revision, "APPEND_FORM_C", { "PARTY_FORM_C" }
	)
	expect(appended, true, "append succeeds")
	expect(updated.RosterSize, 6, "combined roster size")
	expect(updated.CohortStartedAt, 1980, "cohort start preserved")
	local replay, replayed = repository:AppendGroupsToFormingMatch(
		lease.OwnerId, lease.Fence, "FORMING_MATCH_A", forming.Revision, "APPEND_FORM_C", { "PARTY_FORM_C" }
	)
	expect(replay, true, "same append operation is idempotent")
	expect(replayed.Revision, updated.Revision, "replay does not increment revision")
	local stale, _, staleReason = repository:AppendGroupsToFormingMatch(
		lease.OwnerId, lease.Fence, "FORMING_MATCH_A", forming.Revision, "APPEND_STALE", { "PARTY_FORM_C" }
	)
	expect(stale, false, "stale revision rejected")
	expect(staleReason, "FormingMatchConflict", "stale append reason")
	local duplicateUser, _, duplicateReason = repository:EnqueueGroup(
		group("SOLO_FORM_DUP", "LOBBY_FORM_DUP", "JOB_FORM_DUP", 6001, 1)
	)
	expect(duplicateUser, false, "user already in FormingMatch cannot queue again")
	expect(duplicateReason, "GroupAlreadyQueuedOrReservedOrCapacityReached", "duplicate user reason")
end)

run("append rejects over-capacity whole groups without consuming queued groups", function()
	local g1 = group("PARTY_FORM_D", "LOBBY_FORM_D", "JOB_FORM_D", 6100, 3)
	local g2 = group("PARTY_FORM_E", "LOBBY_FORM_E", "JOB_FORM_E", 6103, 3)
	local g3 = group("PARTY_FORM_F", "LOBBY_FORM_F", "JOB_FORM_F", 6106, 3)
	expect(repository:EnqueueGroup(g1), true, "party D queued")
	expect(repository:EnqueueGroup(g2), true, "party E queued")
	expect(repository:EnqueueGroup(g3), true, "party F queued")
	local forming = repository:GetFormingMatches()[1]
	local appended, _, reason = repository:AppendGroupsToFormingMatch(
		lease.OwnerId, lease.Fence, "FORMING_MATCH_A", forming.Revision, "APPEND_OVER_CAP", { "PARTY_FORM_D", "PARTY_FORM_E", "PARTY_FORM_F" }
	)
	expect(appended, false, "over-capacity append rejected")
	expect(reason, "FormingMatchConflict", "over-capacity reason")
	expect(#repository:GetQueuedGroups(), 3, "rejected groups remain queued")
end)

run("FormingMatch reservation commits only after exact locks and links composite record", function()
	local forming = repository:GetFormingMatches()[1]
	local begun, reservation = repository:BeginFormingMatchReservation(
		lease.OwnerId, lease.Fence, forming.MatchId, forming.Revision, "RES_FORMING_A"
	)
	expect(begun, true, "reservation begun")
	expect(reservation.FormingMatchId, forming.MatchId, "reservation links FormingMatch")
	local pending = repository:GetPendingLockRequests(lease.OwnerId, lease.Fence)
	expect(#pending, 3, "one source lock request per group")
	for index, groupRecord in ipairs(reservation.SelectedGroups) do
		expect(repository:AcknowledgeGroupLock(lease.OwnerId, lease.Fence, "RES_FORMING_A",
			groupRecord.GroupId, lockAck(groupRecord, "TOKEN_FORM_" .. tostring(index))), true, "source group lock ack")
	end
	local roster = rosterEntries(reservation.SelectedGroups)
	local committed, saved = repository:CommitFormingMatchReservation(
		lease.OwnerId, lease.Fence, "RES_FORMING_A", roster, 7, "PRIVATE_SERVER_FORM_A"
	)
	expect(committed, true, "FormingMatch reservation committed")
	expect(saved.State, "Committed", "reservation committed state")
	local outbox = repository:GetPendingDispatches(lease.OwnerId, lease.Fence)
	expect(#outbox, 3, "per-group dispatch outbox")
	for _, item in ipairs(outbox) do
		expect(item.ReservedServerId, "PRIVATE_SERVER_FORM_A", "reserved server propagated")
		expect(item.CompositeRecordRevision, 7, "composite revision propagated")
	end
	for index, item in ipairs(outbox) do
		local attemptId = "ATTEMPT_FORM_" .. tostring(index)
		expect(repository:ClaimDispatch(lease.OwnerId, lease.Fence, item.OutboxId, attemptId, 30), true, "dispatch claimed")
		expect(repository:AcknowledgeDispatch(item.SourceJobId, item.OutboxId, attemptId, "TRANSFER_FORM_" .. tostring(index)), true, "dispatch acknowledged")
	end
	local state = repository:Read()
	expect(state.FormingMatches[forming.MatchId].State, "Dispatched", "FormingMatch terminal dispatch state")
end)

run("aborted FormingMatch requeues groups only after exact source unlock acknowledgements", function()
	local party = group("PARTY_FORM_ABORT", "LOBBY_FORM_ABORT", "JOB_FORM_ABORT", 7001, 2, 1970)
	local solo = group("SOLO_FORM_ABORT", "LOBBY_FORM_ABORT", "JOB_FORM_ABORT_SOLO", 7003, 1, 1975)
	expect(repository:EnqueueGroup(party), true, "abort party queued")
	expect(repository:EnqueueGroup(solo), true, "abort solo queued")
	local created, forming = repository:CreateFormingMatch(lease.OwnerId, lease.Fence, {
		MatchId = "FORMING_MATCH_ABORT",
		MapId = "HollowForest",
		OperationId = "CREATE_FORM_ABORT",
		GroupIds = { "PARTY_FORM_ABORT", "SOLO_FORM_ABORT" },
	})
	expect(created, true, "abort FormingMatch created")
	local begun, reservation = repository:BeginFormingMatchReservation(
		lease.OwnerId, lease.Fence, forming.MatchId, forming.Revision, "RES_FORMING_ABORT"
	)
	expect(begun, true, "abort reservation begun")
	local lockedGroup = reservation.SelectedGroups[1]
	expect(repository:AcknowledgeGroupLock(lease.OwnerId, lease.Fence, reservation.ReservationId,
		lockedGroup.GroupId, lockAck(lockedGroup, "TOKEN_FORM_ABORT")), true, "first group locked")
	local aborted, unlocks = repository:AbortReservation(
		lease.OwnerId, lease.Fence, reservation.ReservationId, "SourceRevisionConflict"
	)
	expect(aborted, true, "reservation aborted")
	expect(#unlocks, 2, "unlock outbox for every group")
	expect(#repository:GetQueuedGroups(), 0, "groups withheld until unlock")
	for _, unlock in ipairs(unlocks) do
		local selected = nil
		for _, groupRecord in ipairs(reservation.SelectedGroups) do
			if groupRecord.GroupId == unlock.GroupId then selected = groupRecord end
		end
		local acknowledged = repository:AcknowledgeUnlock(
			unlock.SourceJobId,
			unlock.UnlockId,
			if unlock.StartToken ~= nil then unlock.StartToken else "",
			if unlock.StartToken ~= nil then selected.LobbyRevision + 1 else selected.LobbyRevision,
			if unlock.StartToken ~= nil then selected.GroupRevision + 1 else selected.GroupRevision,
			selected.GroupGeneration,
			true
		)
		expect(acknowledged, true, "source unlock acknowledged")
	end
	local queued = repository:GetQueuedGroups()
	expect(#queued, 2, "both groups restored after unlock")
	local restoredParty, restoredSolo = nil, nil
	for _, groupRecord in ipairs(queued) do
		if groupRecord.GroupId == party.GroupId then restoredParty = groupRecord end
		if groupRecord.GroupId == solo.GroupId then restoredSolo = groupRecord end
	end
	expect(restoredParty.QueuedAt, party.QueuedAt, "party queue age preserved")
	expect(restoredSolo.QueuedAt, solo.QueuedAt, "solo queue age preserved")
	local state = repository:Read()
	expect(state.FormingMatches[forming.MatchId].State, "Aborted", "FormingMatch aborted state")
end)

repository:Destroy()
print(string.format("FormingMatch Queue Index self-test: %d/5 passed", passed))
