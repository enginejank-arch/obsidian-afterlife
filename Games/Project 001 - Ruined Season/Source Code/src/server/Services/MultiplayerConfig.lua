--!strict
-- RUINED_SEASON | MultiplayerConfig
-- Central server-only configuration. Values marked PROVISIONAL require owner review.

local Config = {
	-- OD-060/OD-064: every V1 map must admit one Survivor + one human
	-- Threat Controller. The larger population envelope remains provisional.
	-- Social staging capacity and standard match capacity are separate contracts.
	LobbyMinimumMembers = 1,
	LobbyMaximumMembers = 24,
	MinimumPlayers = 2,
	PreferredPlayers = 12,
	MaximumPlayers = 12,
	ThreatCount = 1,
	MatchmakingFillSeconds = 30,
	MatchmakingQueueIds = table.freeze({ "ForgottenValley", "HollowForest" }),
	MatchmakingWorkerIntervalSeconds = 5,
	MatchmakingWorkerLeaseSeconds = 30,

	-- PROVISIONAL: selected to make the initial lobby flow explicit.
	-- Replace only through an approved design decision.
	ReadinessPolicy = "AllReady",
	ReadinessPolicyStatus = "Provisional",

	-- PROVISIONAL default; keep centralized so it can be changed without
	-- editing service logic.
	InviteTtlSeconds = 120,

	-- Both IDs are intentional invalid sentinels until the published experience exists.
	-- Production startup must reject zero and reject equal place IDs.
	LobbyPlaceId = 0,
	MatchPlaceId = 0,

	LobbyPrivacy = table.freeze({
		Public = "Public",
		Private = "Private",
	}),

	LobbyStates = table.freeze({
		Open = "Open",
		Locked = "Locked",
		Transferring = "Transferring",
		Closed = "Closed",
	}),

	-- PROVISIONAL initial phase durations, within the design target range.
	MatchTimings = table.freeze({
		PreparationSeconds = 75,
		ActiveSeconds = 720,
		EscalationSeconds = 180,
		FinalObjectiveSeconds = 180,
		ResultsSeconds = 15,
		ReturningSeconds = 10,
	}),

	-- PROVISIONAL bounded reconciliation windows for uncertain transfer states.
	RewardRecovery = table.freeze({
		MaxAttempts = 12,
		IntervalSeconds = 5,
	}),

	TransferRecovery = table.freeze({
		StartReconcileAttempts = 12,
		TransferReconcileAttempts = 24,
		IntervalSeconds = 5,
		RetryLeaseSeconds = 90,
		MaxPlayerTransferRetries = 3,
		MaxFullLaunchAttempts = 2,
	}),

	-- PROVISIONAL token-bucket limits. Tune only with production telemetry.
	RateLimits = table.freeze({
		CreateLobby = table.freeze({ Capacity = 2, RefillPerSecond = 1 / 30 }),
		JoinLobby = table.freeze({ Capacity = 4, RefillPerSecond = 1 / 5 }),
		JoinPrivateLobby = table.freeze({ Capacity = 3, RefillPerSecond = 1 / 10 }),
		LeaveLobby = table.freeze({ Capacity = 4, RefillPerSecond = 1 / 3 }),
		UpdateLobbySettings = table.freeze({ Capacity = 4, RefillPerSecond = 1 / 5 }),
		SetReady = table.freeze({ Capacity = 5, RefillPerSecond = 1 / 2 }),
		GrantPrivateInvite = table.freeze({ Capacity = 3, RefillPerSecond = 1 / 10 }),
		StartMapVote = table.freeze({ Capacity = 1, RefillPerSecond = 1 / 30 }),
		CastMapVote = table.freeze({ Capacity = 3, RefillPerSecond = 1 / 3 }),
		GetMapVote = table.freeze({ Capacity = 8, RefillPerSecond = 2 }),
		GetPublicLobbies = table.freeze({ Capacity = 6, RefillPerSecond = 1 }),
		GetLobbySnapshot = table.freeze({ Capacity = 8, RefillPerSecond = 2 }),
		StartLobby = table.freeze({ Capacity = 1, RefillPerSecond = 1 / 20 }),
		CancelStart = table.freeze({ Capacity = 2, RefillPerSecond = 1 / 10 }),
	}),
}

local function isFiniteNumber(number: any): boolean
	return typeof(number) == "number"
		and number == number
		and number ~= math.huge
		and number ~= -math.huge
end

function Config.Validate(config: any?): (boolean, string?)
	local value = config or Config
	if typeof(value) ~= "table" then return false, "InvalidConfig" end
	local numericFields = {
		"LobbyMinimumMembers",
		"LobbyMaximumMembers",
		"MinimumPlayers",
		"PreferredPlayers",
		"MaximumPlayers",
		"ThreatCount",
		"MatchmakingFillSeconds",
		"InviteTtlSeconds",
		"LobbyPlaceId",
		"MatchPlaceId",
	}
	for _, field in ipairs(numericFields) do
		local number = value[field]
		if typeof(number) ~= "number" or number ~= number or number == math.huge or number == -math.huge then
			return false, "InvalidConfig:" .. field
		end
	end
	-- The two-player floor is owner-approved. Preferred/max values are
	-- configurable provisional bounds until OD-060's population envelope is closed.
	if value.LobbyMinimumMembers ~= 1 or value.LobbyMaximumMembers ~= 24 then
		return false, "InvalidLobbyCapacityBounds"
	end
	if value.MinimumPlayers ~= 2 or value.MaximumPlayers ~= 12
		or value.PreferredPlayers ~= 12 then
		return false, "InvalidStandardMatchPopulation"
	end
	if value.MatchmakingFillSeconds ~= 30 then
		return false, "InvalidMatchmakingFillWindow"
	end
	if value.ThreatCount ~= 1 then return false, "InvalidThreatCount" end
	if value.InviteTtlSeconds <= 0 then return false, "InvalidInviteTtl" end
	if value.ReadinessPolicy ~= "AllReady" then return false, "ReadinessPolicyRequired" end
	if typeof(value.RewardRecovery) ~= "table"
		or not isFiniteNumber(value.RewardRecovery.MaxAttempts)
		or value.RewardRecovery.MaxAttempts < 1
		or value.RewardRecovery.MaxAttempts % 1 ~= 0
		or not isFiniteNumber(value.RewardRecovery.IntervalSeconds)
		or value.RewardRecovery.IntervalSeconds < 1 then
		return false, "InvalidRewardRecovery"
	end
	if typeof(value.MatchmakingQueueIds) ~= "table" or #value.MatchmakingQueueIds < 1
		or not isFiniteNumber(value.MatchmakingWorkerIntervalSeconds)
		or value.MatchmakingWorkerIntervalSeconds < 1 or value.MatchmakingWorkerIntervalSeconds % 1 ~= 0
		or not isFiniteNumber(value.MatchmakingWorkerLeaseSeconds)
		or value.MatchmakingWorkerLeaseSeconds < 10 or value.MatchmakingWorkerLeaseSeconds % 1 ~= 0 then
		return false, "InvalidMatchmakingWorkerConfig"
	end
	local queueIds = {}
	for _, queueId in ipairs(value.MatchmakingQueueIds) do
		if typeof(queueId) ~= "string" or (queueId ~= "ForgottenValley" and queueId ~= "HollowForest")
			or queueIds[queueId] then return false, "InvalidMatchmakingQueueId" end
		queueIds[queueId] = true
	end
	if typeof(value.TransferRecovery) ~= "table"
		or not isFiniteNumber(value.TransferRecovery.StartReconcileAttempts)
		or value.TransferRecovery.StartReconcileAttempts < 1
		or value.TransferRecovery.StartReconcileAttempts % 1 ~= 0
		or not isFiniteNumber(value.TransferRecovery.TransferReconcileAttempts)
		or value.TransferRecovery.TransferReconcileAttempts < 1
		or value.TransferRecovery.TransferReconcileAttempts % 1 ~= 0
		or not isFiniteNumber(value.TransferRecovery.IntervalSeconds)
		or value.TransferRecovery.IntervalSeconds < 1
		or not isFiniteNumber(value.TransferRecovery.RetryLeaseSeconds)
		or value.TransferRecovery.RetryLeaseSeconds < 10
		or not isFiniteNumber(value.TransferRecovery.MaxPlayerTransferRetries)
		or value.TransferRecovery.MaxPlayerTransferRetries < 1
		or value.TransferRecovery.MaxPlayerTransferRetries % 1 ~= 0
		or not isFiniteNumber(value.TransferRecovery.MaxFullLaunchAttempts)
		or value.TransferRecovery.MaxFullLaunchAttempts < 1
		or value.TransferRecovery.MaxFullLaunchAttempts % 1 ~= 0 then
		return false, "InvalidTransferRecovery"
	end
	if typeof(value.MatchTimings) ~= "table" then return false, "MatchTimingsRequired" end
	for _, field in ipairs({
		"PreparationSeconds",
		"ActiveSeconds",
		"EscalationSeconds",
		"FinalObjectiveSeconds",
		"ResultsSeconds",
		"ReturningSeconds",
	}) do
		local duration = value.MatchTimings[field]
		if not isFiniteNumber(duration) or duration <= 0 or duration % 1 ~= 0 then
			return false, "InvalidMatchTiming:" .. field
		end
	end
	if typeof(value.RateLimits) ~= "table" then return false, "RateLimitsRequired" end
	for action, limits in pairs(value.RateLimits) do
		if typeof(action) ~= "string" or typeof(limits) ~= "table"
			or not isFiniteNumber(limits.Capacity) or limits.Capacity < 1 or limits.Capacity % 1 ~= 0
			or not isFiniteNumber(limits.RefillPerSecond) or limits.RefillPerSecond <= 0 then
			return false, "InvalidRateLimit"
		end
	end
	if value.LobbyPlaceId <= 0 or value.LobbyPlaceId % 1 ~= 0 then
		return false, "LobbyPlaceIdRequired"
	end
	if value.MatchPlaceId <= 0 or value.MatchPlaceId % 1 ~= 0 then
		return false, "MatchPlaceIdRequired"
	end
	if value.LobbyPlaceId == value.MatchPlaceId then
		return false, "PlaceIdsMustDiffer"
	end
	return true, nil
end

return table.freeze(Config)
