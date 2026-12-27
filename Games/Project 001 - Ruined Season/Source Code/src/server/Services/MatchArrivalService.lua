--!strict
-- RUINED_SEASON | MatchArrivalService
-- Validates incoming players against the durable MatchBackend record.

local function buildRuntimeMatchRecord(reservation: any, queueId: string)
	if typeof(reservation) ~= "table" or typeof(reservation.Roster) ~= "table"
		or typeof(reservation.MatchId) ~= "string" or typeof(reservation.MapId) ~= "string" then
		return nil
	end
	local roster = {}
	local rosterUserIds = {}
	local roleAssignments = {}
	local seen = {}
	for _, sourceEntry in ipairs(reservation.Roster) do
		if typeof(sourceEntry) ~= "table" or typeof(sourceEntry.UserId) ~= "number"
			or sourceEntry.UserId <= 0 or seen[sourceEntry.UserId]
			or typeof(sourceEntry.JoinedAt) ~= "number"
			or typeof(sourceEntry.JoinOrder) ~= "number"
			or (sourceEntry.Role ~= "Threat" and sourceEntry.Role ~= "Survivor") then
			return nil
		end
		seen[sourceEntry.UserId] = true
		local entry = {
			UserId = sourceEntry.UserId,
			JoinedAt = sourceEntry.JoinedAt,
			JoinOrder = sourceEntry.JoinOrder,
			PartyId = sourceEntry.PartyId,
			TicketId = sourceEntry.TicketId,
			Role = sourceEntry.Role,
			ThreatRole = sourceEntry.ThreatRole,
		}
		table.insert(roster, entry)
		table.insert(rosterUserIds, entry.UserId)
		roleAssignments[tostring(entry.UserId)] = {
			UserId = entry.UserId,
			Role = entry.Role,
			ThreatRole = entry.ThreatRole,
		}
	end
	table.sort(roster, function(a, b) return a.JoinOrder < b.JoinOrder end)
	table.sort(rosterUserIds, function(a, b)
		local aEntry, bEntry
		for _, entry in ipairs(roster) do
			if entry.UserId == a then aEntry = entry end
			if entry.UserId == b then bEntry = entry end
		end
		return (aEntry and aEntry.JoinOrder or 0) < (bEntry and bEntry.JoinOrder or 0)
	end)
	return {
		State = "Completed",
		MatchId = reservation.MatchId,
		MapId = reservation.MapId,
		QueueId = queueId,
		ReservationId = reservation.ReservationId,
		Roster = roster,
		RosterUserIds = rosterUserIds,
		RoleAssignments = roleAssignments,
		TransferCompletedAt = reservation.ArrivedAt or os.time(),
	}
end

local MatchArrivalService = {}
MatchArrivalService.__index = MatchArrivalService

function MatchArrivalService.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.Players ~= nil, "PlayersRequired")
	assert(dependencies.Backend ~= nil, "BackendRequired")
	assert(dependencies.QueueRepository ~= nil, "QueueRepositoryRequired")
	assert(dependencies.MessagingService ~= nil, "MessagingServiceRequired")
	assert(typeof(dependencies.PrivateServerId) == "string", "PrivateServerIdRequired")
	assert(typeof(dependencies.PlaceId) == "number", "PlaceIdRequired")
	assert(typeof(dependencies.ExpectedPlaceId) == "number", "ExpectedPlaceIdRequired")
	assert(typeof(dependencies.ExpectedSourcePlaceId) == "number", "ExpectedSourcePlaceIdRequired")
	assert(typeof(dependencies.ExpectedGameId) == "number", "ExpectedGameIdRequired")
	assert(dependencies.PlaceId == dependencies.ExpectedPlaceId, "WrongMatchPlace")
	assert(typeof(dependencies.RetryAttempts or 5) == "number"
		and (dependencies.RetryAttempts or 5) % 1 == 0
		and (dependencies.RetryAttempts or 5) >= 1
		and (dependencies.RetryAttempts or 5) <= 10, "InvalidRetryAttempts")
	assert(typeof(dependencies.RetryBaseDelaySeconds or 1) == "number"
		and (dependencies.RetryBaseDelaySeconds or 1) > 0, "InvalidRetryDelay")

	local self = setmetatable({}, MatchArrivalService)
	self._players = dependencies.Players
	self._backend = dependencies.Backend
	self._queueRepository = dependencies.QueueRepository
	self._messaging = dependencies.MessagingService
	self._privateServerId = dependencies.PrivateServerId
	self._placeId = dependencies.PlaceId
	self._expectedPlaceId = dependencies.ExpectedPlaceId
	self._expectedSourcePlaceId = dependencies.ExpectedSourcePlaceId
	self._expectedGameId = dependencies.ExpectedGameId
	self._retryAttempts = dependencies.RetryAttempts or 5
	self._retryBaseDelay = dependencies.RetryBaseDelaySeconds or 1
	self._connection = nil
	self._admitting = {}
	self.PlayerAdmitted = Instance.new("BindableEvent")
	self.RosterCompleted = Instance.new("BindableEvent")
	self._started = false
	self._destroyed = false
	return self
end

function MatchArrivalService:HandlePlayerAdded(player: any)
	if self._destroyed then return false, "ServiceUnavailable" end
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= self._players then
		return false, "InvalidPlayer"
	end
	if self._privateServerId == "" or self._privateServerId == nil then
		return false, "NotReservedMatchServer"
	end
	if self._expectedPlaceId ~= nil and self._placeId ~= self._expectedPlaceId then
		return false, "WrongMatchPlace"
	end

	local ok, joinData = pcall(function()
		return player:GetJoinData()
	end)
	if not ok or typeof(joinData) ~= "table" or typeof(joinData.TeleportData) ~= "table" then
		return false, "MissingTransferData"
	end
	if joinData.SourcePlaceId ~= self._expectedSourcePlaceId
		or joinData.SourceGameId ~= self._expectedGameId then
		return false, "UntrustedTeleportSource"
	end
	local transferData = joinData.TeleportData
	if transferData.QueueId ~= nil then
		if typeof(transferData.QueueId) ~= "string" or typeof(transferData.ReservationId) ~= "string"
			or typeof(transferData.MatchId) ~= "string" or typeof(transferData.TicketId) ~= "string"
			or typeof(transferData.SourceServerId) ~= "string" then
			return false, "InvalidQueueTransferData"
		end
		local accepted, result, arrivalReason = self._queueRepository:RecordArrival(
			transferData.QueueId,
			transferData.ReservationId,
			transferData.MatchId,
			player.UserId,
			self._privateServerId,
			transferData.TicketId,
			transferData.SourceServerId
		)
		if not accepted then
			return false, if arrivalReason == "PersistencePending" then "Pending" else (arrivalReason or "QueueAdmissionRejected")
		end
		local entry = result.RosterEntry
		player:SetAttribute("RuinedSeasonLobbyJoinedAt", entry.JoinedAt)
		player:SetAttribute("RuinedSeasonLobbyJoinOrder", entry.JoinOrder)
		player:SetAttribute("RuinedSeasonRole", entry.Role)
		player:SetAttribute("RuinedSeasonThreatRole", entry.ThreatRole)
		player:SetAttribute("RuinedSeasonMapId", result.Reservation.MapId)
		player:SetAttribute("RuinedSeasonMatchId", result.Reservation.MatchId)
		player:SetAttribute("RuinedSeasonQueueId", transferData.QueueId)
		player:SetAttribute("RuinedSeasonReservationId", transferData.ReservationId)
		if result.PartyCompleted then
			local outbox = result.Outbox
			local completion = {
				Type = "PartyArrived",
				SourceServerId = outbox.SourceServerId,
				PartyId = outbox.PartyId,
				StartToken = outbox.StartToken,
			}
			for _ = 1, 3 do
				local publishOk = pcall(function()
					self._messaging:PublishAsync("RS_MQ_C_" .. outbox.SourceServerId, completion)
				end)
				if publishOk then break end
				task.wait(1)
			end
		end
		if result.RosterComplete then
			local matchRecord = buildRuntimeMatchRecord(result.Reservation, transferData.QueueId)
			if matchRecord == nil then return false, "FrozenRosterInvalid" end
			self.RosterCompleted:Fire(matchRecord)
		end
		return true, result
	end
	if typeof(transferData.LobbyId) ~= "string" or typeof(transferData.MatchId) ~= "string" then
		return false, "InvalidTransferData"
	end

	-- TeleportData is only a lookup hint. MatchBackend verifies the durable
	-- roster, MatchId, and actual reserved-server identity before admitting.
	local lastReason = "Pending"
	for attempt = 1, self._retryAttempts do
		local accepted, result = self._backend:RecordArrival(
			transferData.LobbyId,
			transferData.MatchId,
			player,
			self._privateServerId
		)
		if accepted then
			if typeof(result) == "table" then
				player:SetAttribute("RuinedSeasonLobbyJoinedAt", result.JoinedAt)
				player:SetAttribute("RuinedSeasonLobbyJoinOrder", result.JoinOrder)
				if result.Status == "Completed" then
					local matchRecord, recordReason = self._backend:GetMatchRecord(
						transferData.LobbyId,
						transferData.MatchId,
						self._privateServerId
					)
					if matchRecord == nil then return false, recordReason or "Pending" end
					self.RosterCompleted:Fire(matchRecord)
				end
				return true, result
			end
			return true, result
		end
		lastReason = result or "Pending"
		if lastReason ~= "Pending" or attempt == self._retryAttempts then
			break
		end
		task.wait(math.min(8, self._retryBaseDelay * (2 ^ (attempt - 1))))
	end
	return false, lastReason
end

function MatchArrivalService:Start()
	if self._destroyed then return false, "ServiceUnavailable" end
	if self._started then return false, "AlreadyStarted" end
	self._started = true
	local function admit(player)
		if self._destroyed or player.Parent ~= self._players or self._admitting[player.UserId] then
			return
		end
		self._admitting[player.UserId] = true
		local accepted, reason = self:HandlePlayerAdded(player)
		self._admitting[player.UserId] = nil
		if accepted then
			player:SetAttribute("RuinedSeasonMatchAdmission", "Accepted")
			self.PlayerAdmitted:Fire(player)
		elseif reason == "Pending" then
			-- A temporary DataStore outage is not proof of an invalid transfer.
			-- Keep the player unadmitted and retry; no match gameplay should load
			-- until the durable roster check succeeds.
			player:SetAttribute("RuinedSeasonMatchAdmission", "Pending")
			task.delay(10, function()
				admit(player)
			end)
		elseif player.Parent == self._players then
			player:Kick("Unable to validate match transfer.")
		end
	end

	self._connection = self._players.PlayerAdded:Connect(function(player)
		task.spawn(admit, player)
	end)
	for _, player in ipairs(self._players:GetPlayers()) do
		task.spawn(admit, player)
	end
	return true, nil
end

function MatchArrivalService:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	table.clear(self._admitting)
	if self._connection then
		self._connection:Disconnect()
		self._connection = nil
	end
	self.PlayerAdmitted:Destroy()
	self.RosterCompleted:Destroy()
	return true
end

return MatchArrivalService
