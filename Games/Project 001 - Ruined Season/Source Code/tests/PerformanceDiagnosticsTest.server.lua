--!strict
-- Validates disabled pass-through, bounded timing samples, counters and error propagation.
local ServerScriptService = game:GetService("ServerScriptService")
local Services = ServerScriptService:WaitForChild("RuinedSeasonServices")
local diagnosticModule = Services:WaitForChild("PerformanceDiagnostics"):Clone()
diagnosticModule.Name = "PerformanceDiagnostics_IsolatedTest"
diagnosticModule.Parent = ServerScriptService
local Diagnostics = require(diagnosticModule)

local previousEnabled = Diagnostics.Enabled
Diagnostics.Reset()
Diagnostics.Enabled = false

local passthrough = Diagnostics.Measure("Tests.DisabledPassThrough", function()
	return "preserved"
end)
assert(passthrough == "preserved", "Disabled Measure must preserve callback results")
assert(next(Diagnostics.GetSnapshot().Metrics) == nil, "Disabled Measure must not record timing samples")

Diagnostics.Enabled = true
local first, second = Diagnostics.Measure("Tests.MultiReturn", function()
	return "first", 42
end)
assert(first == "first" and second == 42, "Measure must preserve multiple return values")

local errorCaught = pcall(function()
	Diagnostics.Measure("Tests.ExpectedError", function()
		error("InjectedDiagnosticError")
	end)
end)
assert(not errorCaught, "Measure must rethrow operation errors")

Diagnostics.Increment("Tests.Counter", 3)
local snapshot = Diagnostics.GetSnapshot()
local measured = snapshot.Metrics["Tests.MultiReturn"]
local failed = snapshot.Metrics["Tests.ExpectedError"]
assert(measured ~= nil and measured.Count == 1 and measured.SampleCount == 1, "Successful duration must be recorded")
assert(measured.P95Ms >= 0 and measured.MaxMs >= measured.LastMs, "Timing distribution must be non-negative")
assert(failed ~= nil and failed.Count == 1, "Failed duration must also be recorded")
assert(snapshot.Counters["Tests.Counter"] == 3, "Counters must aggregate values")

for _ = 1, 125 do
	Diagnostics.Measure("Tests.BoundedRing", function() end)
end
local ringMetric = Diagnostics.GetSnapshot().Metrics["Tests.BoundedRing"]
assert(ringMetric ~= nil and ringMetric.Count == 125, "Ring metric must retain cumulative operation count")
assert(ringMetric.SampleCount == 120, "Timing sample storage must remain bounded")

local budgets = Diagnostics.GetDataStoreBudgetSnapshot({
	GetRequestBudgetForRequestType = function(_self, _requestType)
		return 17
	end,
})
assert(budgets.Budgets.StandardRead == 17, "DataStore budget adapter must query supported request types")

Diagnostics.Reset()
Diagnostics.Enabled = previousEnabled
diagnosticModule:Destroy()
print("PerformanceDiagnosticsTest: disabled path, multi-return, error propagation, bounded samples, counters and budget adapter passed")
