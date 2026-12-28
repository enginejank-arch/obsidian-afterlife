--!strict
-- Dedicated result aggregate store. Values identify this subsystem's schema;
-- operators must set DataStore access and migration/rollback gates before runtime use.
return table.freeze({
	StoreName = "RS_MatchResults_v1",
	Scope = "global",
	KeyPrefix = "M_",
	SchemaVersion = "RS_MATCH_RESULTS_V1",
	ClaimLeaseSeconds = 120,
	Enabled = false, -- fail closed until production DataStore setup and recovery scans are verified.
})
