--!strict
-- Bounded in-process retry cadence. Durable grant obligations remain in MatchResultsRepository.
return table.freeze({
	Version = "RS_REWARD_RETRY_V1",
	IntervalSeconds = 20,
	MaximumAttempts = 24,
})
