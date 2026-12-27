--!strict
-- Durable matchmaking queue repository contract tests.
-- Run through test.project.json in Roblox Studio or the project CI harness.

local RepositoryModule = require("../src/server/Services/MatchmakingQueueRepository")
local Policy = require("../src/server/Services/MatchmakingPolicy")

local now = 1000
local data = {}
local fakeStore = {}

function fakeStore:GetAsync(key)
	return data[key]
end

function fakeStore:UpdateAsync(key, transform)
	local nextValue = transform(data[key])
	data[key] = nextValue
	return nextValue
end

local fakeDataStoreService = {}
function fakeDataStoreService:GetDataStore(_name)
	return fakeStore
end

local Config = {
	MinimumPlayers = 2,
	PreferredPlayers = 12,
	MaximumPlayers = 12,
	MatchmakingFillSeconds = 30,
}

local repository = RepositoryModule.new({
	DataStoreService = fakeDataStoreService,
	Config = Config,
	Clock = function() return now end,
})

local passed = 0
local function expectEqual(actual: any, expected: any, label: string)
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

local function party(ticketId: string, partyId: string, sourceServerId: string, firstUserId: number, size: number)
	local members = {}
	for index = 1, size do
		table.insert(members, { UserId = firstUserId + index - 1, JoinedAt = now + index })
	end
	return {
		TicketId = ticketId,
		PartyId = partyId,
		PartyRevision = 1,
		SourceServerId = sourceServerId,
		Members = members,
	}
end

run("party ticket persists idempotently and keeps whole party", function()
	local ticket = party("TICKET_A", "PARTY_A", "JOB_A", 1001, 2)
	local ok, saved = repository:EnqueueParty("HollowForest", ticket)
	expectEqual(ok, true, "first enqueue")
	expectEqual(#saved.Members, 2, "party member count")
	local again, same = repository:EnqueueParty("HollowForest", ticket)
	expectEqual(again, true, "idempotent enqueue")
	expectEqual(same.TicketId, "TICKET_A", "same ticket")
end)

run("duplicate user cannot enter a second ticket", function()
	local ok, _, reason = repository:EnqueueParty(
		"HollowForest",
		party("TICKET_B", "PARTY_B", "JOB_B", 1002, 1)
	)
	expectEqual(ok, false, "duplicate enqueue")
	expectEqual(reason, "PlayerAlreadyQueuedOrCapacityReached", "duplicate reason")
end)

run("worker lease takeover increments fence and rejects stale owner", function()
	local acquiredA, leaseA = repository:AcquireWorkerLease("HollowForest", "WORKER_A", 30)
	expectEqual(acquiredA, true, "worker A lease")
	local acquiredB, _, reasonB = repository:AcquireWorkerLease("HollowForest", "WORKER_B", 30)
	expectEqual(acquiredB, false, "worker B blocked")
	expectEqual(reasonB, "LeaseHeld", "worker B reason")
	now += 31
	local takeover, leaseB = repository:AcquireWorkerLease("HollowForest", "WORKER_B", 30)
	expectEqual(takeover, true, "worker B takeover")
	expectEqual(leaseB.Fence > leaseA.Fence, true, "fence increases")
	local renewed, renewReason = repository:RenewWorkerLease("HollowForest", "WORKER_A", leaseA.Fence, 30)
	expectEqual(renewed, false, "stale renewal rejected")
	expectEqual(renewReason, "FenceRejected", "stale renewal reason")
end)

run("frozen reservation validates roles and creates per-source-server outbox", function()
	local ticketB = party("TICKET_B", "PARTY_B", "JOB_B", 1010, 5)
	local ticketC = party("TICKET_C", "PARTY_C", "JOB_C", 1020, 5)
	local ticketD = party("TICKET_D", "PARTY_D", "JOB_D", 1030, 1)
	local okB = repository:EnqueueParty("HollowForest", ticketB)
	local okC = repository:EnqueueParty("HollowForest", ticketC)
	local okD = repository:EnqueueParty("HollowForest", ticketD)
	expectEqual(okB and okC and okD, true, "enqueue full cohort")
	local state = repository:Read("HollowForest")
	local packedOk, packed = Policy.BuildRoster(state.Tickets, state.CohortStartedAt, now, Config)
	expectEqual(packedOk, true, "pack roster")
	expectEqual(packed.Launch, true, "full roster launches")
	local roles = {}
	for index, member in ipairs(packed.Roster) do
		roles[tostring(member.UserId)] = { Role = if index == 1 then "Threat" else "Survivor", ThreatRole = if index == 1 then "Warden" else nil }
	end
	local reservation = {
		ReservationId = "RESERVATION_1",
		MatchId = "MATCH_1",
		MapId = "HollowForest",
		SelectedTicketIds = {},
		Roster = packed.Roster,
		RoleAssignments = roles,
	}
	for _, selected in ipairs(packed.SelectedTickets) do table.insert(reservation.SelectedTicketIds, selected.TicketId) end
	local lease = repository:Read("HollowForest").WorkerLease
	local committed, saved = repository:CommitReservation("HollowForest", lease.OwnerId, lease.Fence, reservation)
	expectEqual(committed, true, "reservation commit")
	expectEqual(#saved.Roster, 12, "roster frozen")
	local dispatches = repository:GetPendingDispatches("HollowForest")
	expectEqual(#dispatches, 3, "one outbox per source server")
end)

run("destination is immutable and only frozen-roster arrivals complete dispatch", function()
	local lease = repository:Read("HollowForest").WorkerLease
	local reservation = repository:Read("HollowForest").Reservations.RESERVATION_1
	local destinationOk, destination = repository:SetReservationDestination(
		"HollowForest", lease.OwnerId, lease.Fence, "RESERVATION_1",
		{ ReservedServerId = "PRIVATE_SERVER_1", PlaceId = 12345 }
	)
	expectEqual(destinationOk, true, "destination committed")
	expectEqual(destination.ReservedServerId, "PRIVATE_SERVER_1", "destination identity")
	local conflict = repository:SetReservationDestination(
		"HollowForest", lease.OwnerId, lease.Fence, "RESERVATION_1",
		{ ReservedServerId = "PRIVATE_SERVER_2", PlaceId = 12345 }
	)
	expectEqual(conflict, false, "destination cannot be replaced")
	local dispatches = repository:GetPendingDispatches("HollowForest")
	local first = dispatches[1]
	local claimed, claim = repository:ClaimDispatch("HollowForest", lease.OwnerId, lease.Fence, first.OutboxId, "ATTEMPT_1")
	expectEqual(claimed, true, "dispatch claim")
	local staleClaim = repository:ClaimDispatch("HollowForest", lease.OwnerId, lease.Fence, first.OutboxId, "ATTEMPT_2")
	expectEqual(staleClaim, false, "active dispatch lease blocks duplicate claim")
	local prematureCompletion = repository:CompleteReservation(
		"HollowForest", "RESERVATION_1", "MATCH_1", "RESULT_TOO_EARLY"
	)
	expectEqual(prematureCompletion, false, "reservation cannot complete before all arrivals")
	local prematureRequeue = repository:EnqueueParty(
		"HollowForest",
		party("TICKET_REQUEUE", "PARTY_REQUEUE", "JOB_REQUEUE", reservation.Roster[1].UserId, 1)
	)
	expectEqual(prematureRequeue, false, "active match participants cannot requeue before result commit")

	local rosterComplete = false
	for _, dispatch in ipairs(dispatches) do
		if dispatch.OutboxId ~= first.OutboxId then
			local ok, _ = repository:ClaimDispatch(
				"HollowForest", lease.OwnerId, lease.Fence, dispatch.OutboxId, "ATTEMPT_" .. dispatch.TicketId
			)
			expectEqual(ok, true, "other party dispatch claim")
		end
		for _, userId in ipairs(dispatch.UserIds) do
			local accepted, arrival = repository:RecordArrival(
				"HollowForest", "RESERVATION_1", "MATCH_1", userId,
				"PRIVATE_SERVER_1", dispatch.TicketId, dispatch.SourceServerId
			)
			expectEqual(accepted, true, "frozen roster arrival")
			if arrival.RosterComplete then rosterComplete = true end
		end
	end
	expectEqual(rosterComplete, true, "entire frozen roster arrived")
	local finalReservation = repository:GetReservation("HollowForest", "RESERVATION_1")
	expectEqual(finalReservation.State, "Arrived", "reservation arrival state")
	expectEqual(#repository:GetPendingDispatches("HollowForest"), 0, "all party outboxes acknowledged by arrivals")
	local resultCommitId = "RESULT_COMMIT_1"
	local completed, completedRecord = repository:CompleteReservation(
		"HollowForest", "RESERVATION_1", "MATCH_1", resultCommitId
	)
	expectEqual(completed, true, "result commit completes arrived reservation")
	expectEqual(completedRecord.State, "Completed", "reservation terminal state")
	local idempotent = repository:CompleteReservation(
		"HollowForest", "RESERVATION_1", "MATCH_1", resultCommitId
	)
	expectEqual(idempotent, true, "same result commit is idempotent")
	local conflicting = repository:CompleteReservation(
		"HollowForest", "RESERVATION_1", "MATCH_1", "RESULT_COMMIT_2"
	)
	expectEqual(conflicting, false, "different result commit cannot overwrite completion")
	local requeued = repository:EnqueueParty(
		"HollowForest",
		party("TICKET_REQUEUE", "PARTY_REQUEUE", "JOB_REQUEUE", reservation.Roster[1].UserId, 1)
	)
	expectEqual(requeued, true, "completed match participant can enter a new queue ticket")
end)


run("unacknowledged reservation rollback restores whole party tickets once", function()
	local queueId = "ForgottenValley"
	local partyA = party("ROLLBACK_A", "ROLLBACK_PARTY_A", "JOB_RA", 2001, 2)
	local partyB = party("ROLLBACK_B", "ROLLBACK_PARTY_B", "JOB_RB", 2010, 1)
	expectEqual(repository:EnqueueParty(queueId, partyA), true, "rollback party A enqueue")
	expectEqual(repository:EnqueueParty(queueId, partyB), true, "rollback party B enqueue")
	now += 30
	local leaseOk, lease = repository:AcquireWorkerLease(queueId, "ROLLBACK_WORKER", 30)
	expectEqual(leaseOk, true, "rollback worker lease")
	local state = repository:Read(queueId)
	local packedOk, packed = Policy.BuildRoster(state.Tickets, state.CohortStartedAt, now, Config)
	expectEqual(packedOk and packed.Launch, true, "underfilled cohort eligible after fill window")
	local roles = {}
	for index, member in ipairs(packed.Roster) do
		roles[tostring(member.UserId)] = { Role = if index == 1 then "Threat" else "Survivor", ThreatRole = if index == 1 then "Tempest" else nil }
	end
	local selectedIds = {}
	for _, ticket in ipairs(packed.SelectedTickets) do table.insert(selectedIds, ticket.TicketId) end
	local reservation = {
		ReservationId = "ROLLBACK_RESERVATION",
		MatchId = "ROLLBACK_MATCH",
		MapId = "ForgottenValley",
		SelectedTicketIds = selectedIds,
		Roster = packed.Roster,
		RoleAssignments = roles,
	}
	local committed = repository:CommitReservation(queueId, lease.OwnerId, lease.Fence, reservation)
	expectEqual(committed, true, "rollback reservation commit")
	local released = repository:ReleaseReservation(queueId, lease.OwnerId, lease.Fence, reservation.ReservationId, "DispatchNotStarted")
	expectEqual(released, true, "reservation released")
	local releasedAgain = repository:ReleaseReservation(queueId, lease.OwnerId, lease.Fence, reservation.ReservationId, "DuplicateRelease")
	expectEqual(releasedAgain, true, "release idempotency")
	local restored = repository:Read(queueId)
	expectEqual(#restored.Tickets, 2, "whole tickets restored once")
	local restoredMembers = 0
	for _, ticket in ipairs(restored.Tickets) do restoredMembers += #ticket.Members end
	expectEqual(restoredMembers, 3, "all party members restored")
end)

run("expired dispatch can be rebound to a reconvened whole party under a new worker fence", function()
	local queueId = "RecoveryQueue"
	local ticketA = party("RECOVERY_A", "RECOVERY_PARTY_A", "JOB_OLD", 3001, 1)
	local ticketB = party("RECOVERY_B", "RECOVERY_PARTY_B", "JOB_OLD", 3002, 1)
	expectEqual(repository:EnqueueParty(queueId, ticketA), true, "recovery ticket A")
	expectEqual(repository:EnqueueParty(queueId, ticketB), true, "recovery ticket B")
	now += 30
	local leaseAOk, leaseA = repository:AcquireWorkerLease(queueId, "RECOVERY_WORKER_A", 30)
	expectEqual(leaseAOk, true, "recovery worker A lease")
	local state = repository:Read(queueId)
	local packedOk, packed = Policy.BuildRoster(state.Tickets, state.CohortStartedAt, now, Config)
	expectEqual(packedOk and packed.Launch, true, "recovery roster launch")
	local roleAssignments = {}
	for index, member in ipairs(packed.Roster) do
		roleAssignments[tostring(member.UserId)] = {
			Role = if index == 1 then "Threat" else "Survivor",
			ThreatRole = if index == 1 then "Warden" else nil,
		}
	end
	local selectedIds = {}
	for _, selected in ipairs(packed.SelectedTickets) do table.insert(selectedIds, selected.TicketId) end
	local reservation = {
		ReservationId = "RECOVERY_RESERVATION",
		MatchId = "RECOVERY_MATCH",
		MapId = queueId,
		SelectedTicketIds = selectedIds,
		Roster = packed.Roster,
		RoleAssignments = roleAssignments,
	}
	local committed = repository:CommitReservation(queueId, leaseA.OwnerId, leaseA.Fence, reservation)
	expectEqual(committed, true, "recovery reservation commit")
	local destination = repository:SetReservationDestination(queueId, leaseA.OwnerId, leaseA.Fence,
		reservation.ReservationId, { ReservedServerId = "RECOVERY_PRIVATE", PlaceId = 12345 })
	expectEqual(destination, true, "recovery destination")
	local dispatches = repository:GetPendingDispatches(queueId)
	local first = dispatches[1]
	local claimed = repository:ClaimDispatch(queueId, leaseA.OwnerId, leaseA.Fence, first.OutboxId, "OLD_ATTEMPT")
	expectEqual(claimed, true, "old source dispatch claimed")
	now += 91
	local leaseBOk, leaseB = repository:AcquireWorkerLease(queueId, "RECOVERY_WORKER_B", 30)
	expectEqual(leaseBOk, true, "recovery worker B takes over")
	local rebound, rebindReason = repository:RebindDispatchSource(
		queueId, leaseB.OwnerId, leaseB.Fence, first.OutboxId, "JOB_OLD", "JOB_NEW"
	)
	expectEqual(rebound, true, "expired dispatch source rebound")
	local reboundDispatches = repository:GetPendingDispatches(queueId)
	local reboundItem = nil
	for _, item in ipairs(reboundDispatches) do if item.OutboxId == first.OutboxId then reboundItem = item break end end
	expectEqual(reboundItem.SourceServerId, "JOB_NEW", "new source server")
	expectEqual(reboundItem.RecoveryDispatch, true, "recovery dispatch marker")
	expectEqual(reboundItem.State, "Pending", "dispatch reset for new source")
end)

repository:Destroy()
print(string.format("MatchmakingQueueRepository self-test: %d/7 passed", passed))

return true
