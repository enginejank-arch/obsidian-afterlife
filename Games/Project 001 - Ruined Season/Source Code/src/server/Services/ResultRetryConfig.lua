--!strict
-- Bounded in-process retry cadence. This is not a durable recovery index.
return table.freeze({
	Version = "RS_RESULT_RETRY_V1",
	IntervalSeconds = 8,
	MaximumAttempts = 12,
})
