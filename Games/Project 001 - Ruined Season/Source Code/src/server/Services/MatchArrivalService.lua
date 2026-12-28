--!strict
-- RUINED_SEASON | MatchArrivalService
-- Validates incoming players against the durable MatchBackend record.

local MatchArrivalService = {}
MatchArrivalService.__index = MatchArrivalService

function MatchArrivalService.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.Players ~= nil, "PlayersRequired")
	assert(dependencies.Backend ~= nil, "BackendRequired")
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
	self._privateServerId = dependencies.PrivateServerId
	self._placeId = dependencies.PlaceId
	self._expectedPlaceId = dependencies.ExpectedPlaceId
	self._expectedSourcePlaceId = dependencies.ExpectedSourcePlaceId
	self._expectedGameId = dependencies.ExpectedGameId
	self._retryAttempts = dependencies.RetryAttempts or 5
	self._retryBaseDelay = dependencies.RetryBaseDelaySeconds or 1
	self._connection = nil
	self._admitting = {}
	self._rosterCompletedMatches = {}
	self._rosterCompletingMatches = {}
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
	if typeof(transferData.MatchId) ~= "string" then return false, "InvalidTransferData" end
	local isComposite = typeof(transferData.GroupId) == "string"
		and typeof(transferData.PlayerTransferAttemptIds) == "table"
	if not isComposite and typeof(transferData.LobbyId) ~= "string" then
		return false, "InvalidTransferData"
	end

	-- TeleportData is only a lookup hint. MatchBackend verifies the durable
	-- roster, group, exact player attempt and actual reserved-server identity.
	if isComposite then
		local transferAttemptId = transferData.PlayerTransferAttemptIds[tostring(player.UserId)]
		if typeof(transferAttemptId) ~= "string" or transferAttemptId == "" then
			return false, "InvalidTransferData"
		end
		local lastCompositeReason = "Pending"
		for attempt = 1, self._retryAttempts do
			local accepted, result = self._backend:RecordCompositeArrival(
				transferData.MatchId,
				transferData.GroupId,
				player,
				self._privateServerId,
				transferAttemptId
			)
			if accepted then
				if typeof(result) == "table" then
					player:SetAttribute("RuinedSeasonLobbyJoinedAt", result.JoinedAt)
					player:SetAttribute("RuinedSeasonLobbyJoinOrder", result.JoinOrder)
					if result.Status == "Completed"
						and not self._rosterCompletedMatches[transferData.MatchId]
						and not self._rosterCompletingMatches[transferData.MatchId] then
						self._rosterCompletingMatches[transferData.MatchId] = true
						local matchRecord, recordReason = self._backend:GetCompositeMatchRecord(
							transferData.MatchId, self._privateServerId
						)
						self._rosterCompletingMatches[transferData.MatchId] = nil
						if matchRecord == nil then return false, recordReason or "Pending" end
						self._rosterCompletedMatches[transferData.MatchId] = true
						self.RosterCompleted:Fire(matchRecord)
					end
					return true, result
				end
				return true, result
			end
			lastCompositeReason = result or "Pending"
			if lastCompositeReason ~= "Pending" or attempt == self._retryAttempts then break end
			task.wait(math.min(8, self._retryBaseDelay * (2 ^ (attempt - 1))))
		end
		return false, lastCompositeReason
	end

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
