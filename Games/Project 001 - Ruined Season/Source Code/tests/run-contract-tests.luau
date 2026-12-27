--!nonstrict
-- Runs deterministic contract tests under the official Luau VM.
-- Roblox engine services are replaced by test-local dependency doubles.

local tests = {
	"./MatchmakingPolicyTest.server",
	"./MatchmakingQueueRepositoryTest.server",
	"./MatchmakingQueueWorkerTest.server",
	"./MatchmakingQueueDispatchServiceTest.server",
	"./RoleServiceFrozenAssignmentsTest.server",
	"./MatchArrivalRecordAdapterTest.server",
}
for _, path in ipairs(tests) do
	local ok, result = pcall(require, path)
	if not ok then error("Contract test failed: " .. path .. ": " .. tostring(result)) end
	print("EXECUTED " .. path)
end
print(string.format("Ruined Season matchmaking contract suite: %d/%d scripts executed", #tests, #tests))
