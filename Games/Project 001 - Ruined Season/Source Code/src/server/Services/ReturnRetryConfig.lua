--!strict
-- Bounded in-process retry cadence. Unknown/ambiguous launches are reconciled, never blindly relaunched.
return table.freeze({
	Version = "RS_RETURN_RETRY_V1",
	IntervalSeconds = 15,
	MaximumAttempts = 24,
})
