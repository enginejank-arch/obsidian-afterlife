--!strict
-- User-scoped durable grant discovery index. MatchResultsRepository remains the authority.
return table.freeze({
	StoreName = "RS_RewardInbox_v1",
	Scope = "global",
	KeyPrefix = "U_",
	SchemaVersion = "RS_REWARD_INBOX_V1",
	Enabled = false, -- enable only after Roblox DataStore and recovery tests are verified.
})
