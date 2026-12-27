--!nonstrict
-- Official Luau VM runner for deterministic queue contract tests.
-- Modules and tests share a controlled environment with deterministic service doubles.

local environment = getfenv(0)
local modulePaths = {
	MatchmakingPolicy = "src/server/Services/MatchmakingPolicy.lua",
	MatchmakingQueueRepository = "src/server/Services/MatchmakingQueueRepository.lua",
	MatchmakingQueueWorker = "src/server/Services/MatchmakingQueueWorker.lua",
	MatchmakingQueueDispatchService = "src/server/Services/MatchmakingQueueDispatchService.lua",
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

environment.game = {
	GetService = function(_, name)
		if name == "ServerScriptService" then return ServerScriptService end
		error("Unexpected Roblox service lookup: " .. tostring(name))
	end,
}
environment.task = {
	spawn = function(callback) callback() end,
	wait = function() end,
	defer = function(callback) callback() end,
	delay = function(_, callback) callback() end,
}
environment.warn = print
environment.script = nil

local moduleCache = {}
local function executeFile(path: string, moduleScript: any?)
	local file, openError = io.open(path, "r")
	if file == nil then error("Unable to read " .. path .. ": " .. tostring(openError)) end
	local source = file:read("*a")
	file:close()
	local chunk, compileError = loadstring(source, "@" .. path)
	if chunk == nil then error("Unable to compile " .. path .. ": " .. tostring(compileError)) end
	setfenv(chunk, environment)
	local previousScript = environment.script
	environment.script = moduleScript
	local ok, result = pcall(chunk)
	environment.script = previousScript
	if not ok then error(result) end
	return result
end

environment.require = function(target)
	if typeof(target) == "table" and target.__modulePath ~= nil then
		local cached = moduleCache[target.__modulePath]
		if cached ~= nil then return cached end
		local result = executeFile(target.__modulePath, target)
		moduleCache[target.__modulePath] = result
		return result
	end
	error("Unexpected require target: " .. tostring(target))
end

local tests = {
	"tests/MatchmakingPolicyTest.server.lua",
	"tests/MatchmakingQueueRepositoryTest.server.lua",
	"tests/MatchmakingQueueWorkerTest.server.lua",
	"tests/MatchmakingQueueDispatchServiceTest.server.lua",
}
for _, path in ipairs(tests) do
	executeFile(path, nil)
	print("EXECUTED " .. path)
end
print(string.format("Ruined Season matchmaking contract suite: %d/%d scripts executed", #tests, #tests))
