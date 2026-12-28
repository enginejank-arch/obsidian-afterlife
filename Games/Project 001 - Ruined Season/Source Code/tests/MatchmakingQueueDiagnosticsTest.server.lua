--!strict
-- Verifies that the matchmaking worker's MessagingService publish path is measured
-- and that instrumentation does not alter success/failure return values.
local ServerScriptService = game:GetService("ServerScriptService")
local Services = ServerScriptService:WaitForChild("RuinedSeasonServices")
local testModules = Instance.new("Folder")
testModules.Name = "MatchmakingQueueDiagnosticsTestModules"
testModules.Parent = ServerScriptService

local diagnosticsModule = Services:WaitForChild("PerformanceDiagnostics"):Clone()
diagnosticsModule.Parent = testModules
local queueModule = Services:WaitForChild("MatchmakingQueueService"):Clone()
queueModule.Parent = testModules

local Diagnostics = require(diagnosticsModule)
local QueueService = require(queueModule)

local function newService(publishShouldFail: boolean, calls: {any})
	return QueueService.new({
		QueueRepository = {},
		PartyService = {},
		LobbyService = { GetPlayerLobbyId = function() return "LOBBY_TEST" end },
		MatchmakingAllocator = { Plan = function() return true, { ExistingMatchAssignments = {}, NewMatchPlans = {} } end },
		MatchmakingPolicy = { BuildRoster = function() return true, { Launch = false } end },
		MatchBackend = {},
		MatchCoordinator = {},
		MessagingService = {
			PublishAsync = function(_self, topic, payload)
				table.insert(calls, { Topic = topic, Payload = payload })
				if publishShouldFail then error("InjectedMessagingFailure") end
			end,
			SubscribeAsync = function()
				return { Disconnect = function() end }
			end,
		},
		HttpService = { GenerateGUID = function() return "queue-diagnostics-test-id" end },
		Config = {
			MatchMinimumPlayers = 2,
			MatchMaximumPlayers = 12,
			PreferredPlayers = 12,
			MatchmakingFillSeconds = 30,
		},
		MapCatalog = { IsRuntimeReady = function() return false end },
		JobId = "QUEUE_DIAGNOSTICS_TEST_JOB",
		WorkerId = "QUEUE_DIAGNOSTICS_TEST_WORKER",
		PlaceId = 100,
		Clock = function() return 100 end,
		Spawn = function(callback) callback() end,
		Wait = function() end,
	})
end

local previousEnabled = Diagnostics.Enabled
Diagnostics.Reset()
Diagnostics.Enabled = true
local sent = {}
local successService = newService(false, sent)
local success = successService:_publish("RS_Queue_Test", { OperationId = "OP_1" })
assert(success == true, "Successful publish result must be preserved")
assert(#sent == 1 and sent[1].Topic == "RS_Queue_Test", "MessagingService must receive the original topic")

local successSnapshot = Diagnostics.GetSnapshot()
assert(successSnapshot.Metrics["MatchmakingQueue.PublishAsync"] ~= nil,
	"Publish duration must be captured")
assert(successSnapshot.Metrics["MatchmakingQueue.PublishAsync"].Count == 1,
	"One publish must yield one timing sample")
assert(successSnapshot.Counters["MatchmakingQueue.MessagesPublished"] == 1,
	"Successful publish counter must increment")

Diagnostics.Reset()
local failed = {}
local failureService = newService(true, failed)
local failure = failureService:_publish("RS_Queue_Test_Failure", { OperationId = "OP_2" })
assert(failure == false, "Failed publish must remain false")
assert(#failed == 1, "Failed publish must still attempt the original message")
local failureSnapshot = Diagnostics.GetSnapshot()
assert(failureSnapshot.Counters["MatchmakingQueue.MessagePublishFailures"] == 1,
	"Failed publish counter must increment")
assert(failureSnapshot.Metrics["MatchmakingQueue.PublishAsync"].Count == 1,
	"Failed publish duration must be recorded")

Diagnostics.Reset()
Diagnostics.Enabled = previousEnabled
testModules:Destroy()
print("MatchmakingQueueDiagnosticsTest: publish pass-through, timing and success/failure counters passed")
