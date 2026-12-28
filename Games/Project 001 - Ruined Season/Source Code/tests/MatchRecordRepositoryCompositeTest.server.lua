--!strict
-- V1 L_<LobbyId> and V2 M_<MatchId> namespace compatibility.
local ServerScriptService = game:GetService("ServerScriptService")
local RepositoryModule = require(ServerScriptService:WaitForChild("RuinedSeasonServices"):WaitForChild("MatchRecordRepository"))

local data = {}
local store = {}
function store:GetAsync(key: string)
	return data[key]
end
function store:UpdateAsync(key: string, transform: (any) -> any)
	local nextValue = transform(data[key])
	data[key] = nextValue
	return nextValue
end
local dataStoreService = {}
function dataStoreService:GetDataStore(_name: string)
	return store
end

local repository = RepositoryModule.new({ DataStoreService = dataStoreService })
local passed = 0
local function expect(actual: any, expected: any, label: string)
	if actual ~= expected then error(string.format("%s: expected %s, got %s", label, tostring(expected), tostring(actual))) end
end
local function run(name: string, callback: () -> ())
	local ok, reason = pcall(callback)
	if not ok then error("FAIL " .. name .. ": " .. tostring(reason)) end
	passed += 1
	print("PASS " .. name)
end

run("legacy lobby records retain L_ key namespace", function()
	local written = repository:Update("LOBBY_NAMESPACE_A", function(previous)
		if previous ~= nil then return previous end
		return { Version = 1, LobbyId = "LOBBY_NAMESPACE_A", State = "Prepared" }
	end)
	expect(written.LobbyId, "LOBBY_NAMESPACE_A", "legacy record written")
	expect(data["L_LOBBY_NAMESPACE_A"].State, "Prepared", "legacy L_ key")
	expect(data["M_LOBBY_NAMESPACE_A"], nil, "no M_ key written by V1")
end)

run("composite records use M_ key namespace and cannot collide with L_ records", function()
	local written = repository:UpdateMatch("LOBBY_NAMESPACE_A", function(previous)
		if previous ~= nil then return previous end
		return { Version = 2, MatchId = "LOBBY_NAMESPACE_A", Schema = "CompositeMatchTransfer", State = "Prepared" }
	end)
	expect(written.MatchId, "LOBBY_NAMESPACE_A", "composite record written")
	expect(data["M_LOBBY_NAMESPACE_A"].Schema, "CompositeMatchTransfer", "composite M_ key")
	expect(data["L_LOBBY_NAMESPACE_A"].Version, 1, "legacy L_ record preserved")
	local legacy = repository:Read("LOBBY_NAMESPACE_A")
	local composite = repository:ReadMatch("LOBBY_NAMESPACE_A")
	expect(legacy.Version, 1, "legacy read remains L_")
	expect(composite.Version, 2, "composite read uses M_")
end)

run("namespace reads do not fall back across record types", function()
	expect(repository:Read("MATCH_ONLY_V2"), nil, "missing L_ record remains missing")
	expect(repository:ReadMatch("LOBBY_ONLY_V1"), nil, "missing M_ record remains missing")
end)

repository:Destroy()
print(string.format("MatchRecordRepository composite self-test: %d/3 passed", passed))
