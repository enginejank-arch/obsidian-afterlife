--!strict
-- MatchmakingQueueDispatchService contract test. Teleport is mocked; no live teleport occurs.

local ServerScriptService = game:GetService("ServerScriptService")
local DispatchModule = require(ServerScriptService:WaitForChild("RuinedSeasonServices"):WaitForChild("MatchmakingQueueDispatchService"))

local subscriptions = {}
local messaging = {}
function messaging:SubscribeAsync(topic, callback)
	subscriptions[topic] = callback
	return { Disconnect = function() subscriptions[topic] = nil end }
end

local players = {}
local playerA = { UserId = 201, Parent = players }
local playerB = { UserId = 202, Parent = players }
function players:GetPlayerByUserId(userId)
	if userId == 201 then return playerA end
	if userId == 202 then return playerB end
	return nil
end

local outbox = {
	OutboxId = "OUTBOX_A",
	ReservationId = "RESERVATION_A",
	MatchId = "MATCH_A",
	TicketId = "TICKET_A",
	PartyId = "PARTY_A",
	StartToken = "SERVER_START_TOKEN",
	SourceServerId = "JOB_A",
	UserIds = { 201, 202 },
	State = "Dispatching",
	AttemptId = "ATTEMPT_A",
}
local reservation = {
	ReservationId = "RESERVATION_A",
	MatchId = "MATCH_A",
	ReservedServerId = "RESERVED_GUID_A",
	PlaceId = 98765,
	Arrivals = {},
}
local repository = {}
function repository:GetPendingDispatches(_queueId) return { outbox }, nil end
function repository:GetReservation(_queueId, _reservationId) return reservation, nil end

local lobbyService = {}
function lobbyService:ValidateQueueStart(partyId, startToken, userIds)
	if partyId ~= "PARTY_A" or startToken ~= "SERVER_START_TOKEN" then return false, nil, "TokenMismatch" end
	if #userIds ~= 2 or userIds[1] ~= 201 or userIds[2] ~= 202 then return false, nil, "RosterMismatch" end
	return true, { State = "Locked" }, nil
end
function lobbyService:MarkTransferring(_partyId, _startToken)
	return true, nil, nil
end

local teleports = {}
local backend = {}
function backend:DispatchQueueParty(queueId, suppliedReservation, suppliedOutbox, targetPlayers, attemptId, sourceServerId)
	table.insert(teleports, {
		QueueId = queueId,
		Reservation = suppliedReservation,
		Outbox = suppliedOutbox,
		Players = targetPlayers,
		AttemptId = attemptId,
		SourceServerId = sourceServerId,
	})
	return true, "DispatchStarted"
end

local dispatch = DispatchModule.new({
	Repository = repository,
	MessagingService = messaging,
	Backend = backend,
	Players = players,
	LobbyService = lobbyService,
	HttpService = {},
	Config = { MatchPlaceId = 98765 },
	SourceServerId = "JOB_A",
})
local started, startReason = dispatch:Start()
if not started then error("Dispatch service failed to subscribe: " .. tostring(startReason)) end
local callback = subscriptions["RS_MQ_D_JOB_A"]
if callback == nil then error("Missing source-server dispatch subscription") end
callback({ Data = {
	QueueId = "HollowForest",
	OutboxId = "OUTBOX_A",
	AttemptId = "ATTEMPT_A",
	ReservationId = "RESERVATION_A",
	MatchId = "MATCH_A",
	TicketId = "TICKET_A",
	SourceServerId = "JOB_A",
} })
task.wait(0.1)
if #teleports ~= 1 then error("Expected exactly one whole-party teleport") end
local transfer = teleports[1]
if transfer.Reservation.PlaceId ~= 98765 or transfer.Reservation.ReservedServerId ~= "RESERVED_GUID_A" then
	error("Transfer facade did not receive the durable reserved destination")
end
if #transfer.Players ~= 2 then error("Party was split during dispatch") end
if transfer.QueueId ~= "HollowForest" or transfer.Outbox.TicketId ~= "TICKET_A"
	or transfer.AttemptId ~= "ATTEMPT_A" or transfer.SourceServerId ~= "JOB_A" then
	error("Transfer facade did not receive the durable outbox identity")
end
dispatch:Destroy()
print("MatchmakingQueueDispatchService self-test: 1/1 passed")
