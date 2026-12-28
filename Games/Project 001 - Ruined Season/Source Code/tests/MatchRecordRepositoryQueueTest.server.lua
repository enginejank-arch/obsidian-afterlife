--!strict
-- Verifies same-key operations are FIFO-serialized without front-removal shifts,
-- while distinct LobbyId keys can proceed concurrently.
local ServerScriptService = game:GetService("ServerScriptService")
local Services = ServerScriptService:WaitForChild("RuinedSeasonServices")
local testModules = Instance.new("Folder")
testModules.Name = "MatchRecordRepositoryQueueTestModules"
testModules.Parent = ServerScriptService
local diagnosticsModule = Services:WaitForChild("PerformanceDiagnostics"):Clone()
diagnosticsModule.Parent = testModules
local repositoryModule = Services:WaitForChild("MatchRecordRepository"):Clone()
repositoryModule.Parent = testModules
local Diagnostics = require(diagnosticsModule)
local MatchRecordRepository = require(repositoryModule)

local previousEnabled = Diagnostics.Enabled
Diagnostics.Reset()
Diagnostics.Enabled = true

local service = setmetatable({
	_queues = {},
	_destroyed = false,
}, MatchRecordRepository)

local perKeyActive = { A = 0, B = 0 }
local perKeyMaximum = { A = 0, B = 0 }
local perKeyCompleted = { A = 0, B = 0 }
local globalActive = 0
local globalMaximum = 0
local totalCompleted = 0
local totalOperations = 48

for index = 1, totalOperations do
	local operationId = index
	local lobbyId = if operationId % 2 == 0 then "QUEUE_B" else "QUEUE_A"
	local key = if operationId % 2 == 0 then "B" else "A"
	local queueLobbyId = lobbyId
	local queueKey = key
	task.spawn(function()
		local result, reason = service:_withLobbyQueue(queueLobbyId, function(recordKey)
			assert(recordKey == "L_" .. queueLobbyId, "Queue key mismatch")
			perKeyActive[queueKey] += 1
			globalActive += 1
			perKeyMaximum[queueKey] = math.max(perKeyMaximum[queueKey], perKeyActive[queueKey])
			globalMaximum = math.max(globalMaximum, globalActive)
			task.wait(0.01)
			perKeyActive[queueKey] -= 1
			globalActive -= 1
			return operationId, nil
		end)
		assert(result == operationId and reason == nil, "Queued operation result was not preserved")
		perKeyCompleted[queueKey] += 1
		totalCompleted += 1
	end)
end

local deadline = os.clock() + 15
while totalCompleted < totalOperations and os.clock() < deadline do
	task.wait(0.05)
end
assert(totalCompleted == totalOperations, "Repository FIFO queue did not drain")
assert(perKeyMaximum.A == 1 and perKeyMaximum.B == 1,
	"Same-key queue allowed concurrent operations")
assert(globalMaximum >= 2, "Independent LobbyId queues should not block one another")
assert(perKeyCompleted.A == totalOperations / 2 and perKeyCompleted.B == totalOperations / 2,
	"Unexpected completed operation counts")
assert(next(service._queues) == nil, "Completed per-key queues must be released")
local waitMetric = Diagnostics.GetSnapshot().Metrics["MatchRecordRepository.KeyQueueWait"]
assert(waitMetric ~= nil and waitMetric.Count > 0,
	"Yielded same-key waiters must record elapsed wait without profiler-spanning yields")

service._destroyed = true
Diagnostics.Reset()
Diagnostics.Enabled = previousEnabled
testModules:Destroy()
print(string.format(
	"MatchRecordRepositoryQueueTest: %d operations completed; same-key max concurrency A=%d B=%d; global concurrency=%d",
	totalOperations,
	perKeyMaximum.A,
	perKeyMaximum.B,
	globalMaximum
))
