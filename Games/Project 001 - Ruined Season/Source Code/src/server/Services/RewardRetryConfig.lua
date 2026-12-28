--!strict
-- Retry interval intentionally exceeds the durable grant claim lease.
-- A second dispatcher must not contend with an unexpired claim.
return table.freeze({
	Version = "RS_REWARD_RETRY_V1",
	IntervalSeconds = 130,
	MaximumAttempts = 24,
})
