--!strict
-- Failure classification is explicit and versioned. Unknown classes remain unclassified/fail-closed.
return table.freeze({
	Version = "RS_RETURN_FAILURE_V1",
	Rules = table.freeze({
		NETWORK_ERROR = table.freeze({ Retryable = true, MaximumAttempts = 5 }),
		TELEPORT_BUSY = table.freeze({ Retryable = true, MaximumAttempts = 5 }),
		RESERVED_SERVER_UNAVAILABLE = table.freeze({ Retryable = true, MaximumAttempts = 5 }),
		DESTINATION_DISABLED = table.freeze({ Retryable = false, MaximumAttempts = 1 }),
		INVALID_DESTINATION = table.freeze({ Retryable = false, MaximumAttempts = 1 }),
		UNAUTHORIZED_DESTINATION = table.freeze({ Retryable = false, MaximumAttempts = 1 }),
	}),
})
