--!strict
-- Reward delivery stays disabled until result/inbox DataStore names, schemas,
-- shutdown/recovery scans, and staging-universe access have been approved and verified.
return table.freeze({
	Enabled = false,
	PolicyVersion = "RS_REWARD_DELIVERY_RUNTIME_V1",
})
