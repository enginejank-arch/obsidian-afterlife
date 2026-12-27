--!strict
-- RUINED_SEASON | MatchmakingQueueDispatchService
-- Source-server subscriber. A party is always teleported as one unit; if some
-- members have already arrived after a retry, only the still-pending members move.

local Dispatch = {}
Dispatch.__index = Dispatch

local function topic(prefix: string, sourceServerId: string): string
	return prefix .. sourceServerId
end

local function isString(value: any, maximum: number): boolean
	return typeof(value) == "string" and #value > 0 and #value <= maximum
end

function Dispatch.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.Repository ~= nil, "RepositoryRequired")
	assert(dependencies.MessagingService ~= nil, "MessagingServiceRequired")
	assert(dependencies.TeleportService ~= nil, "TeleportServiceRequired")
	assert(dependencies.Players ~= nil, "PlayersRequired")
	assert(dependencies.LobbyService ~= nil, "LobbyServiceRequired")
	assert(dependencies.HttpService ~= nil, "HttpServiceRequired")
	assert(typeof(dependencies.Config) == "table", "ConfigRequired")
	assert(isString(dependencies.SourceServerId, 96), "SourceServerIdRequired")
	local self = setmetatable({}, Dispatch)
	self._repository = dependencies.Repository
	self._messaging = dependencies.MessagingService
	self._teleport = dependencies.TeleportService
	self._players = dependencies.Players
	self._lobbies = dependencies.LobbyService
	self._http = dependencies.HttpService
	self._config = dependencies.Config
	self._sourceServerId = dependencies.SourceServerId
	self._subscriptions = {}
	self._inFlight = {}
	self._destroyed = false
	self._started = false
	return self
end

function Dispatch:_handleDispatch(message: any)
	if self._destroyed or typeof(message) ~= "table" then return end
	local queueId = message.QueueId
	local outboxId = message.OutboxId
	local attemptId = message.AttemptId
	local reservationId = message.ReservationId
	if not isString(queueId, 48) or not isString(outboxId, 256)
		or not isString(attemptId, 96) or not isString(reservationId, 96)
		or message.SourceServerId ~= self._sourceServerId then return end
	local operationKey = queueId .. ":" .. outboxId .. ":" .. attemptId
	if self._inFlight[operationKey] then return end
	self._inFlight[operationKey] = true
	task.spawn(function()
		local ok, reason = pcall(function()
			local pending, pendingReason = self._repository:GetPendingDispatches(queueId)
			if pending == nil then error(pendingReason or "OutboxReadPending") end
			local outbox = nil
			for _, item in ipairs(pending) do
				if item.OutboxId == outboxId then outbox = item break end
			end
			if outbox == nil or outbox.State ~= "Dispatching" or outbox.AttemptId ~= attemptId
				or outbox.SourceServerId ~= self._sourceServerId then return end
			local reservation, reservationReason = self._repository:GetReservation(queueId, reservationId)
			if reservation == nil then error(reservationReason or "ReservationReadPending") end
			if reservation.MatchId ~= outbox.MatchId or reservation.ReservedServerId == nil
				or reservation.PlaceId ~= self._config.MatchPlaceId then error("ReservationDestinationMissing") end

			local playersToTeleport = {}
			for _, userId in ipairs(outbox.UserIds) do
				if reservation.Arrivals[tostring(userId)] ~= true then
					local member = self._players:GetPlayerByUserId(userId)
					if member == nil or member.Parent ~= self._players then
						error("WholePartyNotPresent")
					end
					table.insert(playersToTeleport, member)
				end
			end
			if #playersToTeleport == 0 then return end

			local lobbySnapshot, lobbyReason = self._lobbies:GetSnapshot(outbox.PartyId)
			if lobbySnapshot == nil then error(lobbyReason or "PartyLobbyUnavailable") end
			if lobbySnapshot.StartToken ~= outbox.StartToken
				or (lobbySnapshot.State ~= "Locked" and lobbySnapshot.State ~= "Transferring") then
				error("PartyLobbyNoLongerLocked")
			end
			if #lobbySnapshot.Members ~= #outbox.UserIds then error("PartyMembershipChanged") end
			for index, member in ipairs(lobbySnapshot.Members) do
				if member.UserId ~= outbox.UserIds[index] then
					-- UserIds in the outbox retain the exact source ticket order.
					local found = false
					for _, expectedId in ipairs(outbox.UserIds) do if expectedId == member.UserId then found = true break end end
					if not found then error("PartyMembershipChanged") end
				end
			end
			if lobbySnapshot.State == "Locked" then
				local marked, _, markReason = self._lobbies:MarkTransferring(outbox.PartyId, outbox.StartToken)
				if not marked then error(markReason or "PartyTransferLockFailed") end
			end

			local options = Instance.new("TeleportOptions")
			options.ReservedServerId = reservation.ReservedServerId
			options:SetTeleportData({
				QueueId = queueId,
				ReservationId = reservationId,
				MatchId = reservation.MatchId,
				TicketId = outbox.TicketId,
				OutboxId = outbox.OutboxId,
				AttemptId = attemptId,
				SourceServerId = self._sourceServerId,
			})
			self._teleport:TeleportAsync(reservation.PlaceId, playersToTeleport, options)
		end)
		if not ok then
			-- No acknowledgement is written here. MatchPlace arrival is the only
			-- authority allowed to complete the outbox; the worker replays after
			-- the dispatch lease expires.
			if reason ~= "WholePartyNotPresent" then
				warn("RUINED_SEASON queue dispatch pending: " .. tostring(reason))
			end
		end
		self._inFlight[operationKey] = nil
	end)
end

function Dispatch:_handleCompletion(message: any)
	if self._destroyed or typeof(message) ~= "table" or message.Type ~= "PartyArrived"
		or message.SourceServerId ~= self._sourceServerId
		or not isString(message.PartyId, 96) or not isString(message.StartToken, 128) then return end
		local completed, _, reason = self._lobbies:CompleteTransfer(message.PartyId, message.StartToken, true)
		if not completed and reason ~= "LobbyNotFound" then
			warn("RUINED_SEASON queue party completion pending: " .. tostring(reason))
		end
end

function Dispatch:Start()
	if self._destroyed then return false, "ServiceUnavailable" end
	if self._started then return false, "AlreadyStarted" end
	local dispatchOk, dispatchSubscription = pcall(function()
		return self._messaging:SubscribeAsync(topic("RS_MQ_D_", self._sourceServerId), function(envelope)
			self:_handleDispatch(envelope.Data)
		end)
	end)
	if not dispatchOk or dispatchSubscription == nil then return false, "DispatchSubscriptionFailed" end
	local completionOk, completionSubscription = pcall(function()
		return self._messaging:SubscribeAsync(topic("RS_MQ_C_", self._sourceServerId), function(envelope)
			self:_handleCompletion(envelope.Data)
		end)
	end)
	if not completionOk or completionSubscription == nil then
		dispatchSubscription:Disconnect()
		return false, "CompletionSubscriptionFailed"
	end
	table.insert(self._subscriptions, dispatchSubscription)
	table.insert(self._subscriptions, completionSubscription)
	self._started = true
	return true, nil
end

function Dispatch:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	for _, subscription in ipairs(self._subscriptions) do
		pcall(function() subscription:Disconnect() end)
	end
	table.clear(self._subscriptions)
	table.clear(self._inFlight)
	return true
end

return Dispatch
