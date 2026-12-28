--!strict
-- Synthetic objective workload: reverse dependency chain, high fan-out, fan-in,
-- duplicate interaction rejection and the existing per-player ledger cap.
-- Requires one connected Studio test player because UpdateProgress validates the Player Instance.
local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")
local Services = ServerScriptService:WaitForChild("RuinedSeasonServices")
local testModules = Instance.new("Folder")
testModules.Name = "ObjectiveServicePerformanceTestModules"
testModules.Parent = ServerScriptService
local diagnosticsModule = Services:WaitForChild("PerformanceDiagnostics"):Clone()
diagnosticsModule.Parent = testModules
local objectiveModule = Services:WaitForChild("ObjectiveService"):Clone()
objectiveModule.Parent = testModules
local ObjectiveService = require(objectiveModule)
local Diagnostics = require(diagnosticsModule)

local player = Players:GetPlayers()[1]
assert(player ~= nil, "Run this server test with at least one connected test player")

local chainCount = 128
local fanoutCount = 64
local matchId = "agent8-objective-stress"
local template = Instance.new("Model")
local definitions = Instance.new("Folder")
definitions.Name = "ObjectiveDefinitions"
definitions.Parent = template

local function addDefinition(objectiveId: string, dependency: string?, requiredProgress: number)
	local definition = Instance.new("Configuration")
	definition.Name = objectiveId
	definition:SetAttribute("ObjectiveId", objectiveId)
	definition:SetAttribute("Name", objectiveId)
	definition:SetAttribute("Description", "")
	definition:SetAttribute("ObjectiveType", "Primary")
	definition:SetAttribute("RequiredProgress", requiredProgress)
	definition:SetAttribute("RequiredPlayers", 1)
	if dependency ~= nil then
		definition:SetAttribute("Dependencies", dependency)
	end
	definition.Parent = definitions
end

for index = 1, chainCount do
	local objectiveId = string.format("Chain%03d", index)
	local dependency = if index > 1 then string.format("Chain%03d", index - 1) else nil
	addDefinition(objectiveId, dependency, 1)
end

addDefinition("FanoutRoot", nil, 1)
for index = 1, fanoutCount do
	addDefinition(string.format("Fanout%03d", index), "FanoutRoot", 1)
end

addDefinition("FanInA", nil, 1)
addDefinition("FanInB", nil, 1)
addDefinition("FanInFinal", "FanInA,FanInB", 1)
addDefinition("LedgerObjective", nil, 1000)

local mapLoader = {}
function mapLoader:GetLoadedMap(_requestedMatchId: string)
	return { MatchId = _requestedMatchId }, nil
end
function mapLoader:GetTemplate(_mapId: string)
	return template, nil
end

local roleService = {}
function roleService:IsSurvivor(_player: Player): boolean return true end
function roleService:IsThreat(_player: Player): boolean return false end

local service = ObjectiveService.new({
	Players = Players,
	MapLoader = mapLoader,
	RoleService = roleService,
	Clock = os.time,
})

local diagnosticsWasEnabled = Diagnostics.Enabled
Diagnostics.Reset()
Diagnostics.Enabled = true

local startedAt = os.clock()
local initialized, initializeReason = service:InitializeObjectives("ForgottenValley", matchId)
assert(initialized, "Objective initialization failed: " .. tostring(initializeReason))
local rosterSet, rosterReason = service:SetRoster(matchId, { player.UserId })
assert(rosterSet, "Roster setup failed: " .. tostring(rosterReason))

for index = 1, chainCount do
	local objectiveId = string.format("Chain%03d", index)
	local applied, snapshot, reason = service:UpdateProgress(
		player,
		objectiveId,
		1,
		"chain-interaction-" .. tostring(index),
		matchId
	)
	assert(applied, "Dependency chain update failed at " .. objectiveId .. ": " .. tostring(reason))
	assert(snapshot.State == "Completed", "Chain objective did not complete: " .. objectiveId)
end
local chainElapsedMs = (os.clock() - startedAt) * 1000

local rootApplied, rootSnapshot, rootReason = service:UpdateProgress(
	player, "FanoutRoot", 1, "fanout-root-interaction", matchId
)
assert(rootApplied and rootSnapshot.State == "Completed", "Fan-out root failed: " .. tostring(rootReason))
for index = 1, fanoutCount do
	local fanoutObjective = service:GetObjectiveSnapshot(matchId, string.format("Fanout%03d", index))
	assert(fanoutObjective ~= nil and fanoutObjective.State == "Available",
		"Direct dependent failed to unlock: " .. tostring(index))
end

local fanInAOk, _, fanInAReason = service:UpdateProgress(player, "FanInA", 1, "fan-in-a", matchId)
assert(fanInAOk, "First fan-in prerequisite failed: " .. tostring(fanInAReason))
local fanInLocked = service:GetObjectiveSnapshot(matchId, "FanInFinal")
assert(fanInLocked ~= nil and fanInLocked.State == "Locked", "Fan-in node unlocked before all dependencies completed")
local fanInBOk, _, fanInBReason = service:UpdateProgress(player, "FanInB", 1, "fan-in-b", matchId)
assert(fanInBOk, "Second fan-in prerequisite failed: " .. tostring(fanInBReason))
local fanInAvailable = service:GetObjectiveSnapshot(matchId, "FanInFinal")
assert(fanInAvailable ~= nil and fanInAvailable.State == "Available", "Fan-in node did not unlock after all prerequisites")
local fanInFinalOk, fanInFinalSnapshot, fanInFinalReason = service:UpdateProgress(
	player, "FanInFinal", 1, "fan-in-final", matchId
)
assert(fanInFinalOk and fanInFinalSnapshot.State == "Completed",
	"Fan-in final objective failed: " .. tostring(fanInFinalReason))

local firstApplied, _, firstReason = service:UpdateProgress(
	player, "LedgerObjective", 1, "ledger-interaction-1", matchId
)
assert(firstApplied, "First ledger interaction failed: " .. tostring(firstReason))
local duplicateApplied, _, duplicateReason = service:UpdateProgress(
	player, "LedgerObjective", 1, "ledger-interaction-1", matchId
)
assert(not duplicateApplied and duplicateReason == "DuplicateInteraction",
	"Duplicate interaction must remain rejected")

for index = 2, 256 do
	local applied, _, reason = service:UpdateProgress(
		player,
		"LedgerObjective",
		1,
		"ledger-interaction-" .. tostring(index),
		matchId
	)
	assert(applied, "Interaction ledger rejected valid entry " .. tostring(index) .. ": " .. tostring(reason))
end
local overflowApplied, _, overflowReason = service:UpdateProgress(
	player, "LedgerObjective", 1, "ledger-interaction-257", matchId
)
assert(not overflowApplied and overflowReason == "InteractionLedgerFull",
	"Per-player interaction cap must remain enforced")

local expectedObjectiveCount = chainCount + fanoutCount + 1 + 3 + 1
local snapshots, snapshotReason = service:GetAllObjectiveSnapshots(matchId)
assert(snapshots ~= nil and #snapshots == expectedObjectiveCount,
	"Unexpected snapshot count: " .. tostring(snapshotReason))
local lastChainObjective = service:GetObjectiveSnapshot(matchId, string.format("Chain%03d", chainCount))
assert(lastChainObjective ~= nil and lastChainObjective.State == "Completed", "Final chain objective missing")
local ledgerObjective = service:GetObjectiveSnapshot(matchId, "LedgerObjective")
assert(ledgerObjective ~= nil and ledgerObjective.CurrentProgress == 256,
	"Ledger progress must exclude duplicate and overflow interactions")

local metrics = Diagnostics.GetSnapshot().Metrics
local updateMetric = metrics["ObjectiveService.UpdateProgress"]
assert(updateMetric ~= nil and updateMetric.Count == chainCount + 1 + 3 + 258,
	"Objective update call count mismatch")
local unlockMetric = metrics["ObjectiveService.UnlockDependents"]
assert(unlockMetric ~= nil and unlockMetric.Count == chainCount - 1 + 1 + 2,
	"Dependency completion fan-out count mismatch")

service:ClearObjectives(matchId)
service:Destroy()
template:Destroy()
Diagnostics.Reset()
Diagnostics.Enabled = diagnosticsWasEnabled
testModules:Destroy()

print(string.format(
	"ObjectiveServicePerformanceTest: %d chain nodes, %d direct dependents, fan-in behavior and 256 accepted ledger interactions passed; chain_ms=%.3f",
	chainCount,
	fanoutCount,
	chainElapsedMs
))
