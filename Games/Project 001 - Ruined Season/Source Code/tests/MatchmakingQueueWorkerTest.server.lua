--!strict
-- MatchmakingQueueWorker contract test with deterministic service doubles.

local ServerScriptService = game:GetService("ServerScriptService")
local WorkerModule = require(ServerScriptService:WaitForChild("RuinedSeasonServices"):WaitForChild("MatchmakingQueueWorker"))

local now = 130
local tickets = {
	{
		TicketId = "TICKET_A",
		PartyId = "PARTY_A",
		PartyRevision = 1,
		EnqueuedAt = 100,
		SourceServerId = "JOB_A",
		Members = { { UserId = 101, JoinedAt = 100 } },
	},
	{
		TicketId = "TICKET_B",
		PartyId = "PARTY_B",
		PartyRevision = 1,
		EnqueuedAt = 101,
		SourceServerId = "JOB_B",
		Members = { { UserId = 102, JoinedAt = 101 } },
	},
}
local state = { Tickets = tickets, CohortStartedAt = 100, Reservations = {} }
local lease = { Fence = 7 }
local reservation = nil
local outbox = {}
local published = {}

local repository = {}
function repository:AcquireWorkerLease(_queueId, _workerId, _seconds) return true, lease, nil end
function repository:RenewWorkerLease(_queueId, _workerId, _fence, _seconds) return true, nil end
function repository:Read(_queueId) return state, nil end
function repository:CommitReservation(_queueId, _workerId, _fence, proposed)
	reservation = proposed
	reservation.State = "Reserved"
	reservation.Arrivals = {}
	for _, ticketId in ipairs(proposed.SelectedTicketIds) do
		local selected = nil
		for _, ticket in ipairs(tickets) do if ticket.TicketId == ticketId then selected = ticket break end end
		local userIds = {}
		for _, member in ipairs(selected.Members) do table.insert(userIds, member.UserId) end
		table.insert(outbox, {
			OutboxId = "OUT_" .. ticketId,
			ReservationId = proposed.ReservationId,
			MatchId = proposed.MatchId,
			TicketId = ticketId,
			SourceServerId = selected.SourceServerId,
			UserIds = userIds,
			State = "Pending",
		})
	end
	return true, reservation, nil
end
function repository:SetReservationDestination(_queueId, _workerId, _fence, _reservationId, destination)
	reservation.ReservedServerId = destination.ReservedServerId
	reservation.PlaceId = destination.PlaceId
	reservation.State = "DispatchReady"
	return true, reservation, nil
end
function repository:GetReservation() return reservation, nil end
function repository:GetPendingDispatches() return outbox, nil end
function repository:ClaimDispatch(_queueId, _workerId, _fence, outboxId, attemptId)
	for _, item in ipairs(outbox) do
		if item.OutboxId == outboxId then
			item.State = "Dispatching"
			item.AttemptId = attemptId
			return true, item, nil
		end
	end
	return false, nil, "DispatchNotClaimable"
end

local players = {}
function players:GetPlayerByUserId(_userId) return nil end

local roleService = {}
function roleService:SelectThreatUserId(userIds, _mapId, _matchId, _waitingSince)
	return userIds[1], "Warden", nil
end
local messaging = {}
function messaging:PublishAsync(topic, payload)
	table.insert(published, { Topic = topic, Payload = payload })
	return true
end
local guidCounter = 0
local http = {}
function http:GenerateGUID(_wrap)
	guidCounter += 1
	return "GUID_" .. tostring(guidCounter)
end

local worker = WorkerModule.new({
	Repository = repository,
	RoleService = roleService,
	Players = players,
	MessagingService = messaging,
	HttpService = http,
	Config = {
		MinimumPlayers = 2,
		PreferredPlayers = 12,
		MaximumPlayers = 12,
		MatchmakingFillSeconds = 30,
		MatchPlaceId = 98765,
	},
	WorkerId = "WORKER_A",
	QueueIds = { "HollowForest" },
	Clock = function() return now end,
	IntervalSeconds = 5,
	LeaseSeconds = 30,
})

local ok, reason = worker:ProcessOnce()
if not ok then error("Worker process failed: " .. tostring(reason)) end
if reservation == nil then error("Expected a committed reservation") end
if #reservation.Roster ~= 2 then error("Expected a two-player underfilled roster") end
if reservation.RoleAssignments["101"].Role ~= "Threat"
	or reservation.RoleAssignments["102"].Role ~= "Survivor" then
	error("Expected exactly one Threat and one Survivor assignment")
end
if reservation.ReservedServerId == nil or reservation.PlaceId ~= 98765 then
	error("Expected durable reserved-server destination")
end
if #published ~= 2 then error("Expected one dispatch publication per source server") end
for _, item in ipairs(published) do
	if item.Payload.MatchId ~= reservation.MatchId or item.Payload.ReservationId ~= reservation.ReservationId then
		error("Dispatch payload does not reference frozen reservation")
	end
end
worker:Destroy()
print("MatchmakingQueueWorker self-test: 1/1 passed")
