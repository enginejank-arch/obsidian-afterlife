--!strict
-- AFTERLIFE | PlayerDataService
-- Versioned profile storage, session leases, and idempotent reward/purchase grants.

local PlayerDataService = {}
PlayerDataService.__index = PlayerDataService

local PurchaseFingerprint = require(script.Parent:WaitForChild("PurchaseFingerprint"))

local SCHEMA_VERSION = 3
local LEASE_SECONDS = 120
local MAX_RETRIES = 3
local MAX_QUEUE_WAITERS = 32
local DEFAULT_SHUTDOWN_DRAIN_SECONDS = 25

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
		DurableRewardGrants = {},
		QuestProgress = {},
		QuestOperations = {},
		QuestClaims = {},
		PlaytimeSecondsByDay = {},
		PlaytimeOperations = {},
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
	if source.SessionLock ~= nil then
		if typeof(source.SessionLock) ~= "table"
			or typeof(source.SessionLock.JobId) ~= "string"
			or source.SessionLock.JobId == ""
			or not isFinite(source.SessionLock.ExpiresAt) then
			return nil, "CorruptProfile"
		end
		local leaseToken = source.SessionLock.LeaseToken
		if leaseToken ~= nil
			and (typeof(leaseToken) ~= "string" or leaseToken == "" or #leaseToken > 128) then
			return nil, "CorruptProfile"
		end
		-- A missing token is a legacy v1 lock. Preserve it as occupied until
		-- expiry; never infer ownership from JobId alone.
		profile.SessionLock = {
			JobId = source.SessionLock.JobId,
			LeaseToken = leaseToken,
			ExpiresAt = source.SessionLock.ExpiresAt,
		}
	end

	if typeof(source.Stats) == "table" then
		for key in pairs(STAT_KEYS) do
			local value = source.Stats[key]
			if isNonNegative(value) then profile.Stats[key] = value end
		end
	end
	for _, field in ipairs({
		"OwnedCosmetics", "EquippedCosmetics", "RewardTransactions", "DurableRewardGrants",
		"QuestProgress", "QuestOperations", "QuestClaims", "PlaytimeSecondsByDay",
		"PlaytimeOperations", "Receipts",
	}) do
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
		QuestProgress = table.clone(profile.QuestProgress),
		PlaytimeSecondsByDay = table.clone(profile.PlaytimeSecondsByDay),
	}
end

local function userKey(userId: number): string
	return "U_" .. tostring(userId)
end

function PlayerDataService.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.DataStoreService ~= nil, "DataStoreServiceRequired")
	assert(dependencies.Players ~= nil, "PlayersRequired")
	assert(dependencies.HttpService ~= nil, "HttpServiceRequired")
	local self = setmetatable({}, PlayerDataService)
	self._players = dependencies.Players
	self._httpService = dependencies.HttpService
	self._progressionPolicy = dependencies.ProgressionPolicy
	if self._progressionPolicy ~= nil then
		assert(typeof(self._progressionPolicy.GetLevelForExperience) == "function", "ProgressionPolicyContractRequired")
	end
	self._clock = dependencies.Clock or os.time
	self._jobId = dependencies.JobId or game.JobId
	self._leaseSeconds = dependencies.LeaseSeconds or LEASE_SECONDS
	self._store = dependencies.DataStoreService:GetDataStore("AFTERLIFE_PlayerProfiles_v1")
	self._profiles = {}
	self._playersByUserId = {}
	self._leaseTokens = {}
	self._sessionGenerations = {}
	self._mutationQueues = {}
	self._pendingReleaseFailures = {}
	self._shutdownDrainBudgetSeconds = dependencies.ShutdownDrainBudgetSeconds or DEFAULT_SHUTDOWN_DRAIN_SECONDS
	self._shutdownComplete = nil
	self._shutdownReason = nil
	self._closing = false
	self._destroyed = false
	assert(typeof(self._clock) == "function", "InvalidClock")
	assert(typeof(self._jobId) == "string" and self._jobId ~= "", "InvalidJobId")
	assert(isFinite(self._leaseSeconds) and self._leaseSeconds >= 30, "InvalidLeaseSeconds")
	assert(isFinite(self._shutdownDrainBudgetSeconds)
		and self._shutdownDrainBudgetSeconds >= 1 and self._shutdownDrainBudgetSeconds <= 25,
		"InvalidShutdownDrainBudget")
	return self
end

function PlayerDataService:_now(): number
	return self._clock()
end

function PlayerDataService:_recalculateLevel(profile: any)
	if self._progressionPolicy == nil then return end
	local ok, level = pcall(function()
		return self._progressionPolicy:GetLevelForExperience(profile.Experience)
	end)
	if ok and isFinite(level) and level >= 1 then
		profile.Level = math.floor(level)
	end
end

function PlayerDataService:_enqueue(userId: number, operation: any, allowClosing: boolean?)
	if self._destroyed or (self._closing and allowClosing ~= true) then
		return nil, "ServiceUnavailable"
	end
	local queue = self._mutationQueues[userId]
	if queue == nil then
		queue = { Busy = false, Waiters = {} }
		self._mutationQueues[userId] = queue
	end

	if queue.Busy then
		if #queue.Waiters >= MAX_QUEUE_WAITERS then
			return nil, "QueueFull"
		end
		local gate = Instance.new("BindableEvent")
		table.insert(queue.Waiters, gate)
		gate.Event:Wait()
		gate:Destroy()
	else
		queue.Busy = true
	end

	local packed = table.pack(pcall(operation))
	local nextGate = table.remove(queue.Waiters, 1)
	if nextGate ~= nil then
		-- Keep Busy true while transferring ownership to the next FIFO waiter.
		nextGate:Fire()
	else
		queue.Busy = false
		self._mutationQueues[userId] = nil
	end

	if not packed[1] then
		return nil, "DataStoreUnavailable"
	end
	return table.unpack(packed, 2, packed.n)
end

-- Caller must already own the UserId queue. Retries remain inside that slot.
function PlayerDataService:_updateUnqueued(userId: number, transform: (any, any?) -> any)
	for attempt = 1, MAX_RETRIES do
		local normalizeFailure = nil
		local ok, result = pcall(function()
			return self._store:UpdateAsync(userKey(userId), function(previous)
				normalizeFailure = nil
				local profile, reason = normalizeProfile(previous)
				if profile == nil then
					normalizeFailure = reason or "CorruptProfile"
					return previous
				end
				return transform(profile, previous)
			end)
		end)
		if ok then
			if normalizeFailure ~= nil then return nil, normalizeFailure end
			return result, nil
		end
		if attempt < MAX_RETRIES then task.wait(attempt) end
	end
	return nil, "DataStoreUnavailable"
end

function PlayerDataService:_updateOwnedSession(userId: number, transform: (any) -> any)
	return self:_enqueue(userId, function()
		if self._destroyed then return nil, "ServiceUnavailable" end
		local player = self._playersByUserId[userId]
		local leaseToken = self._leaseTokens[userId]
		local generation = self._sessionGenerations[userId]
		if player == nil or player.Parent ~= self._players
			or self._profiles[userId] == nil or leaseToken == nil then
			return nil, "ProfileNotLoaded"
		end

		local sessionLost = false
		local profile, reason = self:_updateUnqueued(userId, function(current)
			sessionLost = false
			local lock = current.SessionLock
			local now = self:_now()
			if lock == nil or lock.JobId ~= self._jobId
				or lock.LeaseToken ~= leaseToken
				or not isFinite(lock.ExpiresAt) or lock.ExpiresAt <= now then
				sessionLost = true
				return current
			end
			return transform(current)
		end)
		if profile == nil then return nil, reason or "PersistencePending" end
		if sessionLost then return nil, "SessionLost" end
		if self._playersByUserId[userId] ~= player
			or self._leaseTokens[userId] ~= leaseToken
			or self._sessionGenerations[userId] ~= generation
			or player.Parent ~= self._players then
			return nil, "SessionLost"
		end

		local normalized, normalizeReason = normalizeProfile(profile)
		if normalized == nil then return nil, normalizeReason or "CorruptProfile" end
		-- Publish the committed snapshot before this UserId queue advances.
		self._profiles[userId] = normalized
		return normalized, nil
	end)
end

function PlayerDataService:_startHeartbeat(player: any)
	local userId = player.UserId
	local generation = (self._sessionGenerations[userId] or 0) + 1
	self._sessionGenerations[userId] = generation
	task.spawn(function()
		local lastSuccessfulRenewal = self:_now()
		local waitSeconds = self._leaseSeconds / 3
		while not self._destroyed and not self._closing
			and player.Parent == self._players
			and self._sessionGenerations[userId] == generation do
			task.wait(waitSeconds)
			if self._destroyed or self._closing or player.Parent ~= self._players
				or self._sessionGenerations[userId] ~= generation then
				break
			end
			local renewed, reason = self:RenewSession(player)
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
	if self._destroyed or self._closing then return false, nil, "ServiceUnavailable" end
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= self._players then
		return false, nil, "InvalidPlayer"
	end
	local userId = player.UserId
	local queued = table.pack(self:_enqueue(userId, function()
		if self._destroyed or self._closing then return false, nil, "ServiceUnavailable" end
		if player.Parent ~= self._players then return false, nil, "InvalidPlayer" end
		if self._profiles[userId] ~= nil then
			if self._playersByUserId[userId] == player then
				return true, safeProfile(self._profiles[userId]), nil
			end
			return false, nil, "ProfileAlreadyLoaded"
		end

		-- Generate once per acquisition and reuse across every retry/reconciliation.
		local leaseToken = self._httpService:GenerateGUID(false)
		if typeof(leaseToken) ~= "string" or leaseToken == "" then
			return false, nil, "LeaseTokenUnavailable"
		end
		local lastReason = "ProfileLocked"
		for attempt = 1, 8 do
			if self._destroyed or self._closing then return false, nil, "ServiceUnavailable" end
			if player.Parent ~= self._players then return false, nil, "InvalidPlayer" end
			local blocked = false
			local profile, updateReason = self:_updateUnqueued(userId, function(current, previous)
				blocked = false
				local lock = current.SessionLock
				local now = self:_now()
				if lock ~= nil and isFinite(lock.ExpiresAt) and lock.ExpiresAt > now then
					-- A retry after an unknown write outcome may observe our own token.
					if lock.JobId == self._jobId and lock.LeaseToken == leaseToken then
						return previous
					end
					-- Preserve an active legacy/new lock byte-for-byte. In particular,
					-- do not migrate a v1 profile while an old server still owns it.
					blocked = true
					return previous
				end
				current.SessionLock = {
					JobId = self._jobId,
					LeaseToken = leaseToken,
					ExpiresAt = now + self._leaseSeconds,
				}
				current.Revision += 1
				current.LastUpdatedAt = now
				return current
			end)

			if self._closing or self._destroyed then
				-- If acquisition committed with an unknown response, reconcile and
				-- release only this exact token. Otherwise let any unknown lease expire.
				self:_updateUnqueued(userId, function(current)
					local currentLock = current.SessionLock
					if currentLock ~= nil and currentLock.JobId == self._jobId
						and currentLock.LeaseToken == leaseToken then
						current.SessionLock = nil
						current.Revision += 1
						current.LastUpdatedAt = self:_now()
					end
					return current
				end)
				return false, nil, "ServiceUnavailable"
			end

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
			else
				local lock = profile.SessionLock
				local ownsReturnedLock = not blocked
					and lock ~= nil
					and lock.JobId == self._jobId
					and lock.LeaseToken == leaseToken
					and isFinite(lock.ExpiresAt)
					and lock.ExpiresAt > self:_now()
				if ownsReturnedLock then
					if player.Parent ~= self._players then
						self:_updateUnqueued(userId, function(current)
							local currentLock = current.SessionLock
							if currentLock ~= nil and currentLock.JobId == self._jobId
								and currentLock.LeaseToken == leaseToken then
								current.SessionLock = nil
								current.Revision += 1
								current.LastUpdatedAt = self:_now()
							end
							return current
						end)
						return false, nil, "InvalidPlayer"
					end
					local normalized, normalizeReason = normalizeProfile(profile)
					if normalized == nil then return false, nil, normalizeReason end
					self._profiles[userId] = normalized
					self._playersByUserId[userId] = player
					self._leaseTokens[userId] = leaseToken
					-- A newly acquired lease supersedes any older unresolved release
					-- record for this UserId; the new token is now authoritative.
					self._pendingReleaseFailures[userId] = nil
					self:_startHeartbeat(player)
					return true, safeProfile(normalized), nil
				end
				lastReason = "ProfileLocked"
			end
			if attempt < 8 then task.wait(math.min(8, attempt)) end
		end
		return false, nil, lastReason
	end))
	if queued[1] == nil and typeof(queued[2]) == "string" then
		return false, nil, queued[2]
	end
	return table.unpack(queued, 1, queued.n)
end

function PlayerDataService:RenewSession(player: any)
	if typeof(player) ~= "Instance" or not player:IsA("Player") then return false, "InvalidPlayer" end
	local userId = player.UserId
	return self:_enqueue(userId, function()
		local leaseToken = self._leaseTokens[userId]
		local generation = self._sessionGenerations[userId]
		if leaseToken == nil or self._playersByUserId[userId] ~= player
			or player.Parent ~= self._players then
			return false, "SessionLost"
		end

		local lost = false
		local profile, reason = self:_updateUnqueued(userId, function(current)
			lost = false
			local lock = current.SessionLock
			local now = self:_now()
			if lock == nil or lock.JobId ~= self._jobId
				or lock.LeaseToken ~= leaseToken
				or not isFinite(lock.ExpiresAt) or lock.ExpiresAt <= now then
				lost = true
				return current
			end
			current.SessionLock = {
				JobId = self._jobId,
				LeaseToken = leaseToken,
				ExpiresAt = now + self._leaseSeconds,
			}
			current.Revision += 1
			current.LastUpdatedAt = now
			return current
		end)
		if profile == nil then return false, reason or "PersistencePending" end
		if lost then return false, "SessionLost" end
		if self._playersByUserId[userId] ~= player
			or self._leaseTokens[userId] ~= leaseToken
			or self._sessionGenerations[userId] ~= generation
			or player.Parent ~= self._players then
			return false, "SessionLost"
		end
		local normalized, normalizeReason = normalizeProfile(profile)
		if normalized == nil then return false, normalizeReason or "CorruptProfile" end
		self._profiles[userId] = normalized
		return true, nil
	end)
end

function PlayerDataService:ReleaseProfile(player: any)
	if typeof(player) ~= "Instance" or not player:IsA("Player") then return false, "InvalidPlayer" end
	local userId = player.UserId
	local leaseToken = self._leaseTokens[userId]
	if leaseToken == nil or self._playersByUserId[userId] ~= player then
		return false, "SessionLost"
	end
	-- Invalidate an in-flight heartbeat/mutation's local publication immediately.
	self._sessionGenerations[userId] = (self._sessionGenerations[userId] or 0) + 1
	local released, reason = self:_enqueue(userId, function()
		local releaseConflict = false
		local profile, updateReason = self:_updateUnqueued(userId, function(current)
			local lock = current.SessionLock
			if lock == nil then
				-- Idempotent retry after an unknown successful release.
				return current
			end
			if lock.JobId == self._jobId and lock.LeaseToken == leaseToken then
				current.SessionLock = nil
				current.Revision += 1
				current.LastUpdatedAt = self:_now()
			else
				releaseConflict = true
			end
			return current
		end)

		if self._playersByUserId[userId] == player and self._leaseTokens[userId] == leaseToken then
			self._profiles[userId] = nil
			self._playersByUserId[userId] = nil
			self._leaseTokens[userId] = nil
		end
		if profile == nil then return false, updateReason or "PersistencePending" end
		if releaseConflict then return false, "SessionLost" end
		return true, nil
	end, true)
	if released == nil and reason == "QueueFull"
		and self._playersByUserId[userId] == player and self._leaseTokens[userId] == leaseToken then
		-- Do not hold local authority when release could not enter the bounded queue.
		self._profiles[userId] = nil
		self._playersByUserId[userId] = nil
		self._leaseTokens[userId] = nil
	end
	if released ~= true and reason ~= "SessionLost" then
		self._pendingReleaseFailures[userId] = reason or "ReleaseUnconfirmed"
	else
		self._pendingReleaseFailures[userId] = nil
	end
	return released, reason
end

function PlayerDataService:IsLoaded(player: any): boolean
	if typeof(player) ~= "Instance" or not player:IsA("Player") then return false end
	return self._profiles[player.UserId] ~= nil
		and self._playersByUserId[player.UserId] == player
		and self._leaseTokens[player.UserId] ~= nil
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
		or not isNonNegative(if grant.Currency == nil then 0 else grant.Currency)
		or not isNonNegative(if grant.Experience == nil then 0 else grant.Experience)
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
		self:_recalculateLevel(current)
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
	return true, nil
end


-- Applies a result-ledger grant only under the currently loaded Player session.
-- GrantId + PayloadFingerprint are persisted atomically with the profile delta.
function PlayerDataService:ApplyDurableRewardGrant(player: any, envelope: any)
	if self._destroyed or self._closing then return false, nil, "ServiceUnavailable" end
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= self._players then return false, nil, "InvalidPlayer" end
	if typeof(envelope) ~= "table" or envelope.UserId ~= player.UserId
		or typeof(envelope.GrantId) ~= "string" or envelope.GrantId == "" or #envelope.GrantId > 128
		or typeof(envelope.PayloadFingerprint) ~= "string" or envelope.PayloadFingerprint == ""
		or typeof(envelope.Payload) ~= "table" then return false, nil, "InvalidDurableGrant" end
	local grant = envelope.Payload
	if not isNonNegative(if grant.Currency == nil then 0 else grant.Currency)
		or not isNonNegative(if grant.Experience == nil then 0 else grant.Experience)
		or (grant.CosmeticId ~= nil and (typeof(grant.CosmeticId) ~= "string" or grant.CosmeticId == "" or #grant.CosmeticId > 64)) then
		return false, nil, "InvalidDurableGrantPayload"
	end
	if typeof(grant.Stats) == "table" then
		for statName, amount in pairs(grant.Stats) do
			if STAT_KEYS[statName] ~= true or not isNonNegative(amount) then return false, nil, "InvalidDurableGrantPayload" end
		end
	elseif grant.Stats ~= nil then return false, nil, "InvalidDurableGrantPayload" end
	local conflict = false
	local now = self:_now()
	local profile, reason = self:_updateOwnedSession(player.UserId, function(current)
		conflict = false
		local existing = current.DurableRewardGrants[envelope.GrantId]
		if existing ~= nil then
			if existing.PayloadFingerprint ~= envelope.PayloadFingerprint then conflict = true end
			return current
		end
		current.Currency += grant.Currency or 0
		current.Experience += grant.Experience or 0
		self:_recalculateLevel(current)
		if typeof(grant.Stats) == "table" then
			for statName, amount in pairs(grant.Stats) do current.Stats[statName] += amount end
		end
		if typeof(grant.CosmeticId) == "string" and grant.CosmeticId ~= "" then current.OwnedCosmetics[grant.CosmeticId] = true end
		current.DurableRewardGrants[envelope.GrantId] = { PayloadFingerprint = envelope.PayloadFingerprint, AppliedAt = now }
		current.Revision += 1
		current.LastUpdatedAt = now
		return current
	end)
	if profile == nil then return false, nil, reason or "PersistencePending" end
	if conflict then return false, nil, "DurableGrantFingerprintConflict" end
	return true, profile.Revision, nil
end

function PlayerDataService:GrantPurchase(
	userId: number,
	purchaseId: string,
	productId: number,
	grant: any,
	metadata: any
)
	if self._destroyed or self._closing then return false, "ServiceUnavailable" end
	if typeof(userId) ~= "number" or userId <= 0 or userId % 1 ~= 0
		or typeof(purchaseId) ~= "string" or purchaseId == "" or #purchaseId > 128
		or typeof(productId) ~= "number" or productId <= 0 or productId % 1 ~= 0
		or typeof(grant) ~= "table"
		or not isNonNegative(if grant.Currency == nil then 0 else grant.Currency)
		or not isNonNegative(if grant.Experience == nil then 0 else grant.Experience)
		or (grant.CosmeticId ~= nil and (typeof(grant.CosmeticId) ~= "string" or grant.CosmeticId == "" or #grant.CosmeticId > 64))
		or typeof(metadata) ~= "table"
		or typeof(metadata.ProductKey) ~= "string" or metadata.ProductKey == "" or #metadata.ProductKey > 64
		or not isFinite(metadata.CatalogVersion) or metadata.CatalogVersion <= 0 or metadata.CatalogVersion % 1 ~= 0
		or not isFinite(metadata.GrantDefinitionVersion) or metadata.GrantDefinitionVersion <= 0
		or metadata.GrantDefinitionVersion % 1 ~= 0
		or typeof(metadata.PayloadFingerprint) ~= "string"
		or metadata.PayloadFingerprint == "" or #metadata.PayloadFingerprint > 1024 then
		return false, "InvalidPurchaseGrant"
	end
	for key in pairs(grant) do
		if key ~= "Currency" and key ~= "Experience" and key ~= "CosmeticId" then
			return false, "InvalidPurchaseGrant"
		end
	end
	local expectedFingerprint = PurchaseFingerprint.Compute(
		self._httpService,
		productId,
		metadata.ProductKey,
		metadata.CatalogVersion,
		metadata.GrantDefinitionVersion,
		grant
	)
	if expectedFingerprint == nil or expectedFingerprint ~= metadata.PayloadFingerprint then
		return false, "InvalidPurchaseGrant"
	end

	local purchaseConflict = false
	local profile, reason = self:_updateOwnedSession(userId, function(current)
		purchaseConflict = false
		local existing = current.Receipts[purchaseId]
		if existing ~= nil then
			if typeof(existing) ~= "table"
				or existing.ProductId ~= productId
				or existing.ProductKey ~= metadata.ProductKey
				or existing.CatalogVersion ~= metadata.CatalogVersion
				or existing.GrantDefinitionVersion ~= metadata.GrantDefinitionVersion
				or existing.PayloadFingerprint ~= metadata.PayloadFingerprint then
				-- Legacy tombstones without fingerprints are conflicts until
				-- explicitly reconciled; never assume an old payload matches.
				purchaseConflict = true
			end
			return current
		end

		current.Currency += grant.Currency or 0
		current.Experience += grant.Experience or 0
		self:_recalculateLevel(current)
		if typeof(grant.CosmeticId) == "string" and grant.CosmeticId ~= "" then
			current.OwnedCosmetics[grant.CosmeticId] = true
		end
		current.Revision += 1
		current.Receipts[purchaseId] = {
			ProductId = productId,
			ProductKey = metadata.ProductKey,
			CatalogVersion = metadata.CatalogVersion,
			GrantDefinitionVersion = metadata.GrantDefinitionVersion,
			PayloadFingerprint = metadata.PayloadFingerprint,
			GrantedAt = self:_now(),
			AppliedProfileRevision = current.Revision,
		}
		current.LastUpdatedAt = self:_now()
		return current
	end)
	if profile == nil then return false, reason or "PersistencePending" end
	if purchaseConflict then return false, "PurchaseIdConflict" end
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
	return true, nil
end

function PlayerDataService:EquipCosmetic(userId: number, slot: string, cosmeticId: string?, allowVerifiedEntitlement: boolean?)
	if self._destroyed then return false, "ServiceUnavailable" end
	if typeof(userId) ~= "number" or userId <= 0 or userId % 1 ~= 0
		or typeof(slot) ~= "string" or slot == "" or #slot > 32
		or (cosmeticId ~= nil and (typeof(cosmeticId) ~= "string" or cosmeticId == "" or #cosmeticId > 64)) then
		return false, "InvalidCosmetic"
	end
	local invalidOwnership = false
	local profile, reason = self:_updateOwnedSession(userId, function(current)
		invalidOwnership = false
		if cosmeticId ~= nil and current.OwnedCosmetics[cosmeticId] ~= true and allowVerifiedEntitlement ~= true then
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
	return true, nil
end

function PlayerDataService:Destroy(remainingSeconds: number?)
	if self._destroyed then
		return self._shutdownComplete == true, self._shutdownReason
	end
	self._closing = true
	local loadedPlayers = {}
	for _, player in pairs(self._playersByUserId) do
		table.insert(loadedPlayers, player)
	end
	for _, player in ipairs(loadedPlayers) do
		local released, reason = self:ReleaseProfile(player)
		if released ~= true and reason ~= "SessionLost" then
			self._pendingReleaseFailures[player.UserId] = reason or "ReleaseUnconfirmed"
		end
	end

	-- Use the smaller of this service's configured cap and the coordinator's
	-- remaining global budget. Never clear an unresolved mutation queue.
	local budget = self._shutdownDrainBudgetSeconds
	if isFinite(remainingSeconds) then budget = math.max(0, math.min(budget, remainingSeconds)) end
	local deadline = os.clock() + budget
	while next(self._mutationQueues) ~= nil and os.clock() < deadline do
		task.wait(math.min(0.05, math.max(0, deadline - os.clock())))
	end
	local queuesPending = next(self._mutationQueues) ~= nil
	local releasesPending = next(self._pendingReleaseFailures) ~= nil

	-- Revoke local authority even when durable release is unresolved. A lease
	-- that could not be released is left to expire naturally and is reported.
	self._destroyed = true
	table.clear(self._profiles)
	table.clear(self._playersByUserId)
	table.clear(self._leaseTokens)
	table.clear(self._sessionGenerations)
	if queuesPending or releasesPending then
		self._shutdownComplete = false
		local reasons = {}
		if queuesPending then table.insert(reasons, "MutationQueuePending") end
		for userId, reason in pairs(self._pendingReleaseFailures) do
			table.insert(reasons, "LeaseReleasePending:" .. tostring(userId) .. ":" .. tostring(reason))
		end
		self._shutdownReason = table.concat(reasons, ";")
		return false, self._shutdownReason
	end

	table.clear(self._mutationQueues)
	table.clear(self._pendingReleaseFailures)
	self._shutdownComplete = true
	self._shutdownReason = nil
	return true, nil
end

return PlayerDataService
