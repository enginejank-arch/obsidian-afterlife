--!strict
-- RUINED_SEASON | PlayerProfileSessionService
-- Coordinates profile leases with LobbyPlace join and verified MatchPlace admission.

local PlayerProfileSessionService = {}
PlayerProfileSessionService.__index = PlayerProfileSessionService

local RETRYABLE = table.freeze({
	ProfileLocked = true,
	DataStoreUnavailable = true,
	PersistencePending = true,
})

function PlayerProfileSessionService.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.Players ~= nil, "PlayersRequired")
	assert(dependencies.PlayerDataService ~= nil, "PlayerDataServiceRequired")
	assert(dependencies.Mode == "Lobby" or dependencies.Mode == "Match", "InvalidProfileSessionMode")
	if dependencies.Mode == "Match" then
		assert(dependencies.MatchArrivalService ~= nil, "MatchArrivalServiceRequired")
	end

	local self = setmetatable({}, PlayerProfileSessionService)
	self._players = dependencies.Players
	self._playerData = dependencies.PlayerDataService
	self._mode = dependencies.Mode
	self._arrival = dependencies.MatchArrivalService
	self._loading = {}
	self._connections = {}
	self._started = false
	self._destroyed = false
	self.ProfileLoaded = Instance.new("BindableEvent")
	return self
end

function PlayerProfileSessionService:_load(player: any)
	if self._destroyed or player.Parent ~= self._players or self._loading[player.UserId] then return end
	if self._playerData:IsLoaded(player) then
		player:SetAttribute("RuinedSeasonProfileLoaded", true)
		return
	end
	self._loading[player.UserId] = true
	task.spawn(function()
		local loaded = false
		local lastReason = "DataStoreUnavailable"
		for attempt = 1, 3 do
			if self._destroyed or player.Parent ~= self._players then break end
			local success, profile, reason = self._playerData:LoadProfile(player)
			if success then
				if self._destroyed or player.Parent ~= self._players then
					self._playerData:ReleaseProfile(player)
					break
				end
				loaded = true
				player:SetAttribute("RuinedSeasonProfileLoaded", true)
				self.ProfileLoaded:Fire(player, profile)
				break
			end
			lastReason = reason or "DataStoreUnavailable"
			if not RETRYABLE[lastReason] then break end
			if attempt < 3 then task.wait(10 * attempt) end
		end
		self._loading[player.UserId] = nil
		if not loaded and player.Parent == self._players and not self._destroyed then
			if RETRYABLE[lastReason] then
				-- Keep the player out of lobby/match actions while persistence is
				-- unavailable. A later server rejoin can recover the profile.
				player:SetAttribute("RuinedSeasonProfileLoaded", false)
				player:Kick("Your profile could not be loaded. Please rejoin.")
			else
				player:Kick("Your profile could not be loaded.")
			end
		end
	end)
end

function PlayerProfileSessionService:IsLoaded(player: any): boolean
	return not self._destroyed and self._playerData:IsLoaded(player)
end

function PlayerProfileSessionService:Start()
	if self._destroyed then return false, "ServiceUnavailable" end
	if self._started then return false, "AlreadyStarted" end
	self._started = true

	if self._mode == "Lobby" then
		table.insert(self._connections, self._players.PlayerAdded:Connect(function(player)
			self:_load(player)
		end))
		for _, player in ipairs(self._players:GetPlayers()) do
			self:_load(player)
		end
	else
		table.insert(self._connections, self._arrival.PlayerAdmitted.Event:Connect(function(player)
			self:_load(player)
		end))
	end

	table.insert(self._connections, self._players.PlayerRemoving:Connect(function(player)
		self._loading[player.UserId] = nil
		player:SetAttribute("RuinedSeasonProfileLoaded", false)
		self._playerData:ReleaseProfile(player)
	end))
	return true, nil
end

function PlayerProfileSessionService:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	for _, connection in ipairs(self._connections) do
		connection:Disconnect()
	end
	table.clear(self._connections)
	local loadedPlayers = {}
	for _, player in ipairs(self._players:GetPlayers()) do
		if self._playerData:IsLoaded(player) then table.insert(loadedPlayers, player) end
	end
	for _, player in ipairs(loadedPlayers) do
		self._playerData:ReleaseProfile(player)
	end
	table.clear(self._loading)
	self.ProfileLoaded:Destroy()
	return true
end

return PlayerProfileSessionService
