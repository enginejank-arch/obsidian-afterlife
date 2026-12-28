--!strict
-- RUINED_SEASON | PlayerDataService
-- Versioned profile storage, session leases, and idempotent reward/purchase grants.

local PerformanceDiagnostics = require(script.Parent:WaitForChild("PerformanceDiagnostics"))

local PlayerDataService = {}
PlayerDataService.__index = PlayerDataService

local SCHEMA_VERSION = 1
local LEASE_SECONDS = 120
local MAX_RETRIES = 3

local STAT_KEYS = table.freeze({
	MatchesPlayed = true,
	SurvivorWins = true,
	ThreatWins = true,
	ThreatAssignments = true,
	Escapes = true,
	Rescues = true,
	ObjectivesCompleted = true,
})

local function isFinite(value: any): boolean
	return typeof(value) == "number"
		and value == value
		and value ~= math.huge
		and value ~= -math.huge
end

local function isNonNegative(value: any): boolean
	return isFinite(value) and value >= 0
end

local function defaultProfile()
	return {
		SchemaVersion = SCHEMA_VERSION,
		Revision = 0,
		Currency = 0,
		Experience = 0,
		Level = 1,
		Stats = {
			MatchesPlayed = 0,
			SurvivorWins = 0,
			ThreatWins = 0,
			ThreatAssignments = 0,
			Escapes = 0,
			Rescues = 0,
			ObjectivesCompleted = 0,
		},
		OwnedCosmetics = {},
		EquippedCosmetics = {},
		RewardTransactions = {},
		Receipts = {},
		SessionLock = nil,
		LastUpdatedAt = os.time(),
	}
end

local function normalizeProfile(source: any)
	if source == nil then return defaultProfile(), nil end
	if typeof(source) ~= "table" then return nil, "CorruptProfile" end
	if source.SchemaVersion ~= nil and typeof(source.SchemaVersion) ~= "number" then
		return nil, "CorruptProfile"
	end
	if typeof(source.SchemaVersion) == "number" and source.SchemaVersion > SCHEMA_VERSION then
		return nil, "UnsupportedProfileSchema"
	end
	local profile = defaultProfile()
	profile.SchemaVersion = SCHEMA_VERSION
	profile.Revision = if isNonNegative(source.Revision) then source.Revision else 0
	profile.Currency = if isNonNegative(source.Currency) then source.Currency else 0
	profile.Experience = if isNonNegative(source.Experience) then source.Experience else 0
	profile.Level = if isFinite(source.Level) and source.Level >= 1 then math.floor(source.Level) else 1
	profile.LastUpdatedAt = if isFinite(source.LastUpdatedAt) then source.LastUpdatedAt else os.time()
	if typeof(source.SessionLock) == "table"
		and typeof(source.SessionLock.JobId) == "string"
		and isFinite(source.SessionLock.ExpiresAt) then
		profile.SessionLock = {
			JobId = source.SessionLock.JobId,
			ExpiresAt = source.SessionLock.ExpiresAt,
		}
	else
		profile.SessionLock = nil
	end

	if typeof(source.Stats) == "table" then
		for key in pairs(STAT_KEYS) do
			local value = source.Stats[key]
			if isNonNegative(value) then profile.Stats[key] = value end
		end
	end
	for _, field in ipairs({ "OwnedCosmetics", "EquippedCosmetics", "RewardTransactions", "Receipts" }) do
		if typeof(source[field]) == "table" then profile[field] = table.clone(source[field]) end
	end
	return profile, nil
end

local function safeProfile(profile: any)
	return {
		SchemaVersion = profile.SchemaVersion,
		Revision = profile.Revision,
		Currency = profile.Currency,
		Experience = profile.Experience,
		Level = profile.Level,
		Stats = table.clone(profile.Stats),
		OwnedCosmetics = table.clone(profile.OwnedCosmetics),
		EquippedCosmetics = table.clone(profile.EquippedCosmetics),
	}
end

local function userKey(userId: number): string
	return "U_" .. tostring(userId)
end

function PlayerDataService.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.DataStoreService ~= nil, "DataStoreServiceRequired")
	assert(dependencies.Players ~= nil, "PlayersRequired")
	local self = setmetatable({}, PlayerDataService)
	self._players = dependencies.Players
	self._clock = dependencies.Clock or os.time
	self._jobId = dependencies.JobId or game.JobId
	self._leaseSeconds = dependencies.LeaseSeconds or LEASE_SECONDS
-- Persisted legacy DataStore identifier retained for player/match continuity; do not rename without a staged data migration.
	self._store = dependencies.DataStoreService:GetDataStore("AFTERLIFE_PlayerProfiles_v1")
	self._profiles = {}
	self._playersByUserId = {}
	self._sessionGenerations = {}
	self._destroyed = false
	assert(typeof(self._clock) == "function", "InvalidClock")
	assert(typeof(self._jobId) == "string" and self._jobId ~= "", "InvalidJobId")
	assert(isFinite(self._leaseSeconds) and self._leaseSeconds >= 30, "InvalidLeaseSeconds")
	return self
end

function PlayerDataService:_now(): number
	return self._clock()
end

function PlayerDataService:_update(userId: number, transform: (any) -> any)
	local lastError = nil
	for attempt = 1, MAX_RETRIES do
		local normalizeFailure = nil
		local ok, result
		if PerformanceDiagnostics.Enabled then
			ok, result = PerformanceDiagnostics.Measure("PlayerDataService.UpdateAsync", function()
				return pcall(function()
					return self._store:UpdateAsync(userKey(userId), function(previous)
						normalizeFailure = nil
						local profile, reason = normalizeProfile(previous)
						if profile == nil then
							normalizeFailure = reason or "CorruptProfile"
							return previous
						end
						return transform(profile)
					end)
				end)
			end)
		else
			ok, result = pcall(function()
				return self._store:UpdateAsync(userKey(userId), function(previous)
					normalizeFailure = nil
					local profile, reason = normalizeProfile(previous)
					if profile == nil then
						normalizeFailure = reason or "CorruptProfile"
						return previous
					end
					return transform(profile)
				end)
			end)
		end
		if ok then
			if PerformanceDiagnostics.Enabled then
				PerformanceDiagnostics.Increment("PlayerDataService.UpdateAsyncSuccesses")
			end
			if normalizeFailure ~= nil then return nil, normalizeFailure end
			return result, nil
		end
		if PerformanceDiagnostics.Enabled then
			PerformanceDiagnostics.Increment("PlayerDataService.UpdateAsyncFailures")
		end
		lastError = result
		if attempt < MAX_RETRIES then
			if PerformanceDiagnostics.Enabled then
				PerformanceDiagnostics.Increment("PlayerDataService.UpdateAsyncRetries")
			end
			task.wait(attempt)
		end
	end
	return nil, "DataStoreUnavailable"
end

function PlayerDataService:_updateOwnedSession(userId: number, transform: (any) -> any)
	local player = self._playersByUserId[userId]
	if player == nil or player.Parent ~= self._players or self._profiles[userId] == nil then
		return nil, "ProfileNotLoaded"
	end
	local now = self:_now()
	local sessionLost = false
	local profile, reason = self:_update(userId, function(current)
		sessionLost = false
		local lock = current.SessionLock
		if lock == nil or lock.JobId ~= self._jobId
			or not isFinite(lock.ExpiresAt) or lock.ExpiresAt <= now then
			sessionLost = true
			return current
		end
		return transform(current)
	end)
	if profile == nil then return nil, reason or "PersistencePending" end
	if sessionLost then return nil, "SessionLost" end
	if self._playersByUserId[userId] ~= player or player.Parent ~= self._players then
		return nil, "SessionLost"
	end
	return profile, nil
end

function PlayerDataService:_startHeartbeat(player: any)
	local userId = player.UserId
	local generation = (self._sessionGenerations[userId] or 0) + 1
	self._sessionGenerations[userId] = generation
	task.spawn(function()
		local lastSuccessfulRenewal = self:_now()
		local waitSeconds = self._leaseSeconds / 3
		while not self._destroyed
			and player.Parent == self._players
			and self._sessionGenerations[userId] == generation do
			task.wait(waitSeconds)
			if self._destroyed or player.Parent ~= self._players
				or self._sessionGenerations[userId] ~= generation then
				break
			end
			local renewed, reason = self:RenewSession(player)
			if PerformanceDiagnostics.Enabled then
				PerformanceDiagnostics.Increment(if renewed then "PlayerDataService.SessionRenewalSuccesses" else "PlayerDataService.SessionRenewalFailures")
			end
			if renewed then
				lastSuccessfulRenewal = self:_now()
				waitSeconds = self._leaseSeconds / 3
			elseif reason == "SessionLost" or self:_now() - lastSuccessfulRenewal >= self._leaseSeconds * 0.75 then
				if player.Parent == self._players then
					player:Kick("Your data session could not be secured.")
				end
				break
			else
				-- A transient DataStore error gets a short retry window instead
				-- of immediately disconnecting a player with a valid lease.
				waitSeconds = 5
			end
		end
	end)
end

function PlayerDataService:LoadProfile(player: any)
	if self._destroyed then return false, nil, "ServiceUnavailable" end
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= self._players then
		return false, nil, "InvalidPlayer"
	end
	local userId = player.UserId
	if self._profiles[userId] ~= nil then
		if self._playersByUserId[userId] == player then
			return true, safeProfile(self._profiles[userId]), nil
		end
		return false, nil, "ProfileAlreadyLoaded"
	end

	local lastReason = "ProfileLocked"
	for attempt = 1, 8 do
		local blocked = false
		local now = self:_now()
		local profile, updateReason = self:_update(userId, function(current)
			blocked = false
			local lock = current.SessionLock
			if lock ~= nil
				and lock.JobId ~= self._jobId
				and isFinite(lock.ExpiresAt)
				and lock.ExpiresAt > now then
				blocked = true
				return current
			end
			current.SessionLock = {
				JobId = self._jobId,
				ExpiresAt = now + self._leaseSeconds,
			}
			current.Revision += 1
			current.LastUpdatedAt = now
			return current
		end)
		if profile == nil then
			lastReason = updateReason or "DataStoreUnavailable"
			if lastReason ~= "DataStoreUnavailable" and lastReason ~= "PersistencePending" then
				return false, nil, lastReason
			end
		elseif typeof(profile) ~= "table"
			or (profile.SchemaVersion ~= nil and typeof(profile.SchemaVersion) ~= "number") then
			return false, nil, "CorruptProfile"
		elseif profile.SchemaVersion > SCHEMA_VERSION then
			return false, nil, "UnsupportedProfileSchema"
		elseif not blocked and profile.SessionLock ~= nil and profile.SessionLock.JobId == self._jobId then
			if player.Parent ~= self._players then
				self:ReleaseProfile(player)
				return false, nil, "InvalidPlayer"
			end
			local normalized, normalizeReason = normalizeProfile(profile)
			if normalized == nil then return false, nil, normalizeReason end
			self._profiles[userId] = normalized
			self._playersByUserId[userId] = player
			self:_startHeartbeat(player)
			return true, safeProfile(normalized), nil
		end
		if attempt < 8 then task.wait(math.min(8, attempt)) end
	end
	return false, nil, lastReason
end

function PlayerDataService:RenewSession(player: any)
	if typeof(player) ~= "Instance" or not player:IsA("Player") then return false, "InvalidPlayer" end
	local userId = player.UserId
	local now = self:_now()
	local lost = false
	local profile, reason = self:_update(userId, function(current)
		lost = false
		if current.SessionLock == nil or current.SessionLock.JobId ~= self._jobId then
			lost = true
			return current
		end
		current.SessionLock = { JobId = self._jobId, ExpiresAt = now + self._leaseSeconds }
		current.Revision += 1
		current.LastUpdatedAt = now
		return current
	end)
	if profile == nil then return false, reason or "PersistencePending" end
	if lost then return false, "SessionLost" end
	local normalized = normalizeProfile(profile)
	if normalized ~= nil then self._profiles[userId] = normalized end
	return true, nil
end

function PlayerDataService:ReleaseProfile(player: any)
	if typeof(player) ~= "Instance" or not player:IsA("Player") then return false, "InvalidPlayer" end
	local userId = player.UserId
	self._sessionGenerations[userId] = (self._sessionGenerations[userId] or 0) + 1
	local profile, reason = self:_update(userId, function(current)
		if current.SessionLock ~= nil and current.SessionLock.JobId == self._jobId then
			current.SessionLock = nil
			current.Revision += 1
			current.LastUpdatedAt = self:_now()
		end
		return current
	end)
	self._profiles[userId] = nil
	self._playersByUserId[userId] = nil
	if profile == nil then return false, reason or "PersistencePending" end
	return true, nil
end

function PlayerDataService:IsLoaded(player: any): boolean
	if typeof(player) ~= "Instance" or not player:IsA("Player") then return false end
	return self._profiles[player.UserId] ~= nil and self._playersByUserId[player.UserId] == player
end

function PlayerDataService:GetProfile(userId: number)
	local profile = self._profiles[userId]
	if profile == nil then return nil, "ProfileNotLoaded" end
	return safeProfile(profile), nil
end

function PlayerDataService:GrantRewardTransaction(userId: number, transactionId: string, grant: any)
	if self._destroyed then return false, "ServiceUnavailable" end
	if typeof(userId) ~= "number" or userId <= 0 or userId % 1 ~= 0
		or typeof(transactionId) ~= "string" or transactionId == "" or #transactionId > 128
		or typeof(grant) ~= "table"
		or not isNonNegative(grant.Currency or 0)
		or not isNonNegative(grant.Experience or 0)
		or (grant.CosmeticId ~= nil and (typeof(grant.CosmeticId) ~= "string" or grant.CosmeticId == "" or #grant.CosmeticId > 64)) then
		return false, "InvalidRewardGrant"
	end
	if typeof(grant.Stats) == "table" then
		for statName, amount in pairs(grant.Stats) do
			if STAT_KEYS[statName] ~= true or not isNonNegative(amount) then
				return false, "InvalidRewardGrant"
			end
		end
	elseif grant.Stats ~= nil then
		return false, "InvalidRewardGrant"
	end
	local now = self:_now()
	local transactionConflict = false
	local profile, reason = self:_updateOwnedSession(userId, function(current)
		transactionConflict = false
		local existing = current.RewardTransactions[transactionId]
		if existing ~= nil then
			if existing.Type ~= "Reward" then transactionConflict = true end
			return current
		end
		current.Currency += grant.Currency or 0
		current.Experience += grant.Experience or 0
		if typeof(grant.Stats) == "table" then
			for statName, amount in pairs(grant.Stats) do
				current.Stats[statName] += amount
			end
		end
		if typeof(grant.CosmeticId) == "string" and grant.CosmeticId ~= "" then
			current.OwnedCosmetics[grant.CosmeticId] = true
		end
		current.RewardTransactions[transactionId] = { Type = "Reward", AppliedAt = now }
		current.Revision += 1
		current.LastUpdatedAt = now
		return current
	end)
	if profile == nil then return false, reason or "PersistencePending" end
	if transactionConflict then return false, "TransactionConflict" end
	local normalized = normalizeProfile(profile)
	if normalized ~= nil and self._profiles[userId] ~= nil then self._profiles[userId] = normalized end
	return true, nil
end

function PlayerDataService:GrantPurchase(userId: number, purchaseId: string, productId: number, grant: any)
	if self._destroyed then return false, "ServiceUnavailable" end
	if typeof(userId) ~= "number" or userId <= 0 or userId % 1 ~= 0
		or typeof(purchaseId) ~= "string" or purchaseId == "" or #purchaseId > 128
		or typeof(productId) ~= "number" or productId <= 0 or productId % 1 ~= 0
		or typeof(grant) ~= "table"
		or not isNonNegative(grant.Currency or 0)
		or not isNonNegative(grant.Experience or 0)
		or (grant.CosmeticId ~= nil and (typeof(grant.CosmeticId) ~= "string" or grant.CosmeticId == "" or #grant.CosmeticId > 64)) then
		return false, "InvalidPurchaseGrant"
	end
	local now = self:_now()
	local purchaseConflict = false
	local profile, reason = self:_updateOwnedSession(userId, function(current)
		purchaseConflict = false
		local existing = current.Receipts[purchaseId]
		if existing ~= nil then
			if existing.ProductId ~= productId then purchaseConflict = true end
			return current
		end
		current.Currency += grant.Currency or 0
		current.Experience += grant.Experience or 0
		if typeof(grant.CosmeticId) == "string" and grant.CosmeticId ~= "" then
			current.OwnedCosmetics[grant.CosmeticId] = true
		end
		current.Receipts[purchaseId] = {
			ProductId = productId,
			GrantedAt = now,
		}
		current.Revision += 1
		current.LastUpdatedAt = now
		return current
	end)
	if profile == nil then return false, reason or "PersistencePending" end
	if purchaseConflict then return false, "PurchaseIdConflict" end
	local normalized = normalizeProfile(profile)
	if normalized ~= nil and self._profiles[userId] ~= nil then self._profiles[userId] = normalized end
	return true, nil
end

function PlayerDataService:SpendCurrency(userId: number, transactionId: string, amount: number)
	if self._destroyed then return false, "ServiceUnavailable" end
	if typeof(userId) ~= "number" or userId <= 0 or userId % 1 ~= 0
		or typeof(transactionId) ~= "string" or transactionId == "" or #transactionId > 128
		or not isNonNegative(amount) or amount <= 0 then
		return false, "InvalidSpend"
	end
	local now = self:_now()
	local insufficient = false
	local conflict = false
	local profile, reason = self:_updateOwnedSession(userId, function(current)
		insufficient = false
		conflict = false
		local existing = current.RewardTransactions[transactionId]
		if existing ~= nil then
			if existing.Type ~= "Spend" or existing.Amount ~= amount then conflict = true end
			return current
		end
		if current.Currency < amount then
			insufficient = true
			return current
		end
		current.Currency -= amount
		current.RewardTransactions[transactionId] = {
			Type = "Spend",
			Amount = amount,
			AppliedAt = now,
		}
		current.Revision += 1
		current.LastUpdatedAt = now
		return current
	end)
	if profile == nil then return false, reason or "PersistencePending" end
	if insufficient then return false, "InsufficientCurrency" end
	if conflict then return false, "TransactionConflict" end
	local normalized = normalizeProfile(profile)
	if normalized ~= nil and self._profiles[userId] ~= nil then self._profiles[userId] = normalized end
	return true, nil
end

function PlayerDataService:EquipCosmetic(userId: number, slot: string, cosmeticId: string?)
	if self._destroyed then return false, "ServiceUnavailable" end
	if typeof(userId) ~= "number" or userId <= 0 or userId % 1 ~= 0
		or typeof(slot) ~= "string" or slot == "" or #slot > 32
		or (cosmeticId ~= nil and (typeof(cosmeticId) ~= "string" or cosmeticId == "" or #cosmeticId > 64)) then
		return false, "InvalidCosmetic"
	end
	local invalidOwnership = false
	local profile, reason = self:_updateOwnedSession(userId, function(current)
		invalidOwnership = false
		if cosmeticId ~= nil and current.OwnedCosmetics[cosmeticId] ~= true then
			invalidOwnership = true
			return current
		end
		if cosmeticId == nil then
			current.EquippedCosmetics[slot] = nil
		else
			current.EquippedCosmetics[slot] = cosmeticId
		end
		current.Revision += 1
		current.LastUpdatedAt = self:_now()
		return current
	end)
	if profile == nil then return false, reason or "PersistencePending" end
	if invalidOwnership then return false, "CosmeticNotOwned" end
	local normalized = normalizeProfile(profile)
	if normalized ~= nil and self._profiles[userId] ~= nil then self._profiles[userId] = normalized end
	return true, nil
end

function PlayerDataService:_releaseLoadedProfiles()
	local loadedPlayers = {}
	for _, player in pairs(self._playersByUserId) do
		table.insert(loadedPlayers, player)
	end
	if PerformanceDiagnostics.Enabled then
		PerformanceDiagnostics.Increment("PlayerDataService.ShutdownProfilesToRelease", #loadedPlayers)
	end
	for _, player in ipairs(loadedPlayers) do
		local released = self:ReleaseProfile(player)
		if PerformanceDiagnostics.Enabled and not released then
			PerformanceDiagnostics.Increment("PlayerDataService.ShutdownProfileReleaseFailures")
		end
	end
	return true
end

function PlayerDataService:Destroy()
	if self._destroyed then return true end
	if PerformanceDiagnostics.Enabled then
		PerformanceDiagnostics.Measure("PlayerDataService.DestroyReleaseProfiles", function()
			self:_releaseLoadedProfiles()
		end)
	else
		self:_releaseLoadedProfiles()
	end
	self._destroyed = true
	table.clear(self._profiles)
	table.clear(self._playersByUserId)
	table.clear(self._sessionGenerations)
	return true
end

return PlayerDataService
