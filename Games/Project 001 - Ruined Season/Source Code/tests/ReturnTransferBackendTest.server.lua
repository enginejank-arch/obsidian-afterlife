--!strict
-- Deterministic adapter tests. TeleportService is a fake; no real teleport is performed.
local Services = game:GetService("ServerScriptService"):WaitForChild("RuinedSeasonServices")
local Backend = require(Services:WaitForChild("ReturnTransferBackend"))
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
local function fixture()
	local player = { UserId = 10 }
	local players = {}; function players:GetPlayerByUserId(userId) return if userId == 10 then player else nil end
	local failedEvent = Instance.new("BindableEvent")
	local teleport = { TeleportInitFailed = failedEvent, Calls = 0, ShouldFail = false }
	function teleport:TeleportAsync(placeId, roster, options)
		self.Calls += 1; self.LastPlaceId = placeId; self.LastRoster = roster; self.LastOptions = options
		if self.ShouldFail then error("simulated teleport failure") end
	end
	local optionsList = {}
	local config = {
		LobbyPlaceId = 2000,
		ApprovedDestinationPlaceIds = { [2000] = true },
		BuildTeleportOptions = function(destination, snapshot, identity)
			local options = { TeleportData = nil }
			function options:SetTeleportData(data) self.TeleportData = data end
			function options:GetTeleportData() return self.TeleportData end
			table.insert(optionsList, options)
			return options
		end,
		ClassifyFailure = function(teleportResult, errorMessage, context) return "TRANSIENT_TELEPORT_FAILURE" end,
	}
	local http = { GenerateGUID = function() return "ATTEMPT_RECORD_1" end }
	local logger = { Warn = function() end }
	local backend = Backend.new({
		TeleportService = teleport, Players = players, HttpService = http,
		Config = config, Clock = function() return 100 end, Logger = logger,
	})
	backend:Start()
	local snapshot = {
		MatchId = "M1", ResultId = "R1", ReturnId = "RET1", UserId = 10,
		Destination = { Approved = true, PolicyVersion = "POLICY1", DestinationPlaceId = 2000 },
	}
	local identity = { ReturnAttemptId = "ATTEMPT1", ClaimIdentity = "CLAIM1" }
	return backend, teleport, failedEvent, player, optionsList, snapshot, identity
end
run("approved destination builds exact attempt data and invokes TeleportAsync", function()
	local backend, teleport, _, player, optionsList, snapshot, identity = fixture()
	local status, attempt = backend:LaunchReturn(player, snapshot, identity)
	expect(status, "TeleportRequested", "launch")
	expect(teleport.Calls, 1, "teleport calls")
	expect(teleport.LastPlaceId, 2000, "destination")
	expect(optionsList[1].TeleportData.ReturnAttemptId, "ATTEMPT1", "attempt data")
	expect(optionsList[1].TeleportData.ReturnId, "RET1", "return id")
	local attemptStatus, current = backend:GetAttemptStatus("RET1", "ATTEMPT1")
	expect(attemptStatus, "Found", "attempt lookup")
	expect(current.State, "TeleportRequested", "attempt state")
	backend:Destroy()
end)
run("unapproved destination fails closed before teleport", function()
	local backend, teleport, _, player, _, snapshot, identity = fixture()
	snapshot.Destination.Approved = false
	local status, _, reason = backend:LaunchReturn(player, snapshot, identity)
	expect(status, "Rejected", "status")
	expect(reason, "ReturnDestinationNotApproved", "reason")
	expect(teleport.Calls, 0, "teleport calls")
	backend:Destroy()
end)
run("immediate teleport exception is classified for repository failure policy", function()
	local backend, teleport, _, player, _, snapshot, identity = fixture()
	teleport.ShouldFail = true
	local status, attempt, failureClass = backend:LaunchReturn(player, snapshot, identity)
	expect(status, "Rejected", "status")
	expect(attempt.FailureClass, "TRANSIENT_TELEPORT_FAILURE", "snapshot failure")
	expect(failureClass, "TRANSIENT_TELEPORT_FAILURE", "failure class")
	local attemptStatus, current = backend:GetAttemptStatus("RET1", "ATTEMPT1")
	expect(attemptStatus, "Found", "attempt lookup")
	expect(current.State, "LaunchFailed", "attempt state")
	backend:Destroy()
end)
run("asynchronous TeleportInitFailed is correlated to exact active attempt", function()
	local backend, _, failedEvent, player, optionsList, snapshot, identity = fixture()
	local status = backend:LaunchReturn(player, snapshot, identity)
	expect(status, "TeleportRequested", "launch")
	failedEvent:Fire(player, "Failure", "simulated init failure", 2000, optionsList[1])
	local attemptStatus, current = backend:GetAttemptStatus("RET1", "ATTEMPT1")
	expect(attemptStatus, "Found", "attempt lookup")
	expect(current.State, "LaunchFailed", "attempt state")
	expect(current.FailureClass, "TRANSIENT_TELEPORT_FAILURE", "failure class")
	backend:Destroy()
end)
run("unknown attempt remains NotFound and is never declared safe to relaunch", function()
	local backend = fixture()
	local status = backend:GetAttemptStatus("RET1", "MISSING")
	expect(status, "NotFound", "attempt status")
	backend:Destroy()
end)
run("unavailable teleport options do not fall back to public destination", function()
	local backend, teleport, _, player, _, snapshot, identity = fixture()
	backend._config.BuildTeleportOptions = function() error("no approved options") end
	local status, _, reason = backend:LaunchReturn(player, snapshot, identity)
	expect(status, "Rejected", "status")
	expect(reason, "ReturnTeleportOptionsUnavailable", "reason")
	expect(teleport.Calls, 0, "teleport calls")
	backend:Destroy()
end)
run("stale TeleportInitFailed event cannot poison a newer return attempt", function()
	local backend, _, failedEvent, player, optionsList, snapshot, identity = fixture()
	backend:LaunchReturn(player, snapshot, identity)
	local staleOptions = optionsList[1]
	local nextIdentity = { ReturnAttemptId = "ATTEMPT2", ClaimIdentity = "CLAIM2" }
	backend:LaunchReturn(player, snapshot, nextIdentity)
	failedEvent:Fire(player, "Failure", "old attempt failed", 2000, staleOptions)
	local status, current = backend:GetAttemptStatus("RET1", "ATTEMPT2")
	expect(status, "Found", "attempt lookup")
	expect(current.State, "TeleportRequested", "new attempt remains requested")
	backend:Destroy()
end)

run("unclassified raw error text remains LaunchUnknown and is not persisted", function()
	local backend, teleport, _, player, _, snapshot, identity = fixture()
	teleport.ShouldFail = true
	backend._config.ClassifyFailure = function() return "raw error details must not persist" end
	local status, attempt = backend:LaunchReturn(player, snapshot, identity)
	expect(status, "LaunchUnknown", "status")
	expect(attempt.State, "LaunchUnknown", "attempt state")
	expect(attempt.FailureClass, nil, "no raw failure class")
	backend:Destroy()
end)

print(string.format("ReturnTransferBackend self-test: %d/8 passed", passed))
