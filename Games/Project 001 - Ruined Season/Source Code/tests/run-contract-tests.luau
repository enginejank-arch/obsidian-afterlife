--!nonstrict
-- Official Luau VM runner for deterministic queue contract tests.
-- Roblox services are replaced with minimal deterministic doubles in each test.

local nativeRequire = require
local modulePaths = {
	MatchmakingPolicy = "./src/server/Services/MatchmakingPolicy.lua",
	MatchmakingQueueRepository = "./src/server/Services/MatchmakingQueueRepository.lua",
	MatchmakingQueueWorker = "./src/server/Services/MatchmakingQueueWorker.lua",
	MatchmakingQueueDispatchService = "./src/server/Services/MatchmakingQueueDispatchService.lua",
}
local serviceFolder = {}
local moduleObjects = {}
for name, path in pairs(modulePaths) do
	local object = { __modulePath = path, Parent = serviceFolder }
	moduleObjects[name] = object
	serviceFolder[name] = object
end
function serviceFolder:WaitForChild(name)
	return moduleObjects[name]
end

local ServerScriptService = {}
function ServerScriptService:WaitForChild(name)
	if name == "RuinedSeasonServices" then return serviceFolder end
	error("Unexpected service lookup: " .. tostring(name))
end

game = {
	GetService = function(_, name)
		if name == "ServerScriptService" then return ServerScriptService end
		error("Unexpected Roblox service lookup: " .. tostring(name))
	end,
}
task = {
	spawn = function(callback) callback() end,
	wait = function() end,
	defer = function(callback) callback() end,
	delay = function(_, callback) callback() end,
}
warn = print
script = nil

local moduleCache = {}
require = function(target)
	if typeof(target) == "table" and target.__modulePath ~= nil then
		local cached = moduleCache[target.__modulePath]
		if cached ~= nil then return cached end
		local previousScript = script
		script = target
		local ok, result = pcall(nativeRequire, target.__modulePath)
		script = previousScript
		if not ok then error(result) end
		moduleCache[target.__modulePath] = result
		return result
	end
	return nativeRequire(target)
end

local tests = {
	"./tests/MatchmakingPolicyTest.server.lua",
	"./tests/MatchmakingQueueRepositoryTest.server.lua",
	"./tests/MatchmakingQueueWorkerTest.server.lua",
	"./tests/MatchmakingQueueDispatchServiceTest.server.lua",
}
for _, path in ipairs(tests) do
	local ok, result = pcall(nativeRequire, path)
	if not ok then error("Contract test failed: " .. path .. ": " .. tostring(result)) end
	print("EXECUTED " .. path)
end
print(string.format("Ruined Season matchmaking contract suite: %d/%d scripts executed", #tests, #tests))
