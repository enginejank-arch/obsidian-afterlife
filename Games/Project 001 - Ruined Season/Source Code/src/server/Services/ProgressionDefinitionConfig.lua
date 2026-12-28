--!strict
-- Initial progression curve selected for implementation; tune using first-party telemetry.
-- It controls only XP-to-level conversion, not currency, quest rewards or paid commerce.
return table.freeze({
	Version = "RS_PROGRESS_CURVE_V1",
	BaseExperiencePerLevel = 100,
	GrowthExponent = 1.28,
	MaximumLevel = 100,
	Status = "InitialImplementationBaseline",
})
