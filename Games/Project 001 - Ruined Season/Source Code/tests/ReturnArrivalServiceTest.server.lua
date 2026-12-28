--!strict
-- Deterministic service-double tests; these do not exercise TeleportService or live multiplayer.
local Services = game:GetService("ServerScriptService"):WaitForChild("RuinedSeasonServices")
local ReturnArrivalService = require(Services:WaitForChild("ReturnArrivalService"))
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
	local aggregate = {
		RecordRevision = 4,
		Result = { MatchId = "M1", ResultId = "R1", Participants = { { UserId = 10, Role = "Survivor" } } },
		ReturnLedger = { ["10"] = {
			ReturnId = "M1:return:10", MatchId = "M1", ResultId = "R1", UserId = 10,
			ReturnAttemptId = "ATTEMPT_1", TargetDestinationPolicyVersion = "POLICY_1", State = "Claimed",
		} },
	}
	local repository = {}
	function repository:GetResult(_) return "Found", aggregate, nil end
	function repository:RecordReturnArrival(matchId, userId, attemptId, context, expectedRevision)
		if expectedRevision ~= aggregate.RecordRevision then return "Conflict", nil, "RevisionMismatch" end
		local entry = aggregate.ReturnLedger[tostring(userId)]
		if entry.ReturnAttemptId ~= attemptId or entry.ReturnId ~= context.ReturnId then return "Conflict", nil, "ReturnAttemptIdentityMismatch" end
		entry.State = "Completed"; entry.DestinationPlaceId = context.DestinationPlaceId
		entry.DestinationJobId = context.DestinationJobId; aggregate.RecordRevision += 1
		return "Completed", aggregate, nil
	end
	local player = { UserId = 10 }
	local players = {}
	player.Parent = players
	function players:GetPlayerByUserId(userId) return if userId == 10 then player else nil end
	local policy = { Version = "POLICY_1", Approved = true }
	function policy.ValidateArrival(context, entry, current)
		return policy.Approved and context.DestinationPlaceId == 2000, if policy.Approved then nil else "DestinationNotApproved"
	end
	local continuity = { Status = "Restored", Calls = 0, Idempotent = true }
	local calls = { Scheduled = 0 }
	function continuity.Restore(_, context) continuity.Calls += 1; return continuity.Status, nil end
	local service = ReturnArrivalService.new({
		Players = players, Repository = repository, PlaceId = 2000, ExpectedMatchPlaceId = 1000,
		GameId = 77, JobId = "LOBBY_JOB", DestinationPolicy = policy, ContinuityPolicy = continuity,
		ScheduleRetry = function() calls.Scheduled += 1; return true end,
	})
	local joinData = { SourcePlaceId = 1000, SourceGameId = 77, TeleportData = {
		MatchId = "M1", ResultId = "R1", ReturnId = "M1:return:10", UserId = 10, ReturnAttemptId = "ATTEMPT_1",
	} }
	return service, aggregate, repository, players, policy, continuity, joinData, calls
end
run("verified destination arrival restores continuity then completes ledger", function()
	local service, aggregate, _, _, _, continuity, joinData = fixture()
	local ok, status = service:HandleTransfer(10, joinData)
	expect(ok, true, "arrival accepted"); expect(status, "Completed", "status")
	expect(continuity.Calls, 1, "continuity calls")
	expect(aggregate.ReturnLedger["10"].State, "Completed", "return ledger")
	expect(aggregate.ReturnLedger["10"].DestinationPlaceId, 2000, "destination")
	service:Destroy()
end)
run("wrong source place or game is rejected", function()
	local service, aggregate, _, _, _, continuity, joinData = fixture()
	joinData.SourcePlaceId = 999
	local ok, reason = service:HandleTransfer(10, joinData)
	expect(ok, false, "arrival")
	expect(reason, "UntrustedReturnSource", "reason")
	expect(continuity.Calls, 0, "continuity not called")
	expect(aggregate.ReturnLedger["10"].State, "Claimed", "ledger unchanged")
	service:Destroy()
end)
run("stale attempt identity cannot complete a return", function()
	local service, aggregate, _, _, _, continuity, joinData = fixture()
	joinData.TeleportData.ReturnAttemptId = "STALE"
	local ok, reason = service:HandleTransfer(10, joinData)
	expect(ok, false, "arrival")
	expect(reason, "ReturnAttemptIdentityMismatch", "reason")
	expect(continuity.Calls, 0, "continuity not called")
	expect(aggregate.ReturnLedger["10"].State, "Claimed", "ledger unchanged")
	service:Destroy()
end)
run("unapproved destination is rejected before continuity restoration", function()
	local service, aggregate, _, _, policy, continuity, joinData = fixture()
	policy.Approved = false
	local ok, reason = service:HandleTransfer(10, joinData)
	expect(ok, false, "arrival")
	expect(reason, "DestinationNotApproved", "reason")
	expect(continuity.Calls, 0, "continuity not called")
	expect(aggregate.ReturnLedger["10"].State, "Claimed", "ledger unchanged")
	service:Destroy()
end)
run("pending continuity does not mark destination arrival complete", function()
	local service, aggregate, _, _, _, continuity, joinData, calls = fixture()
	continuity.Status = "Pending"
	local ok, reason = service:HandleTransfer(10, joinData)
	expect(ok, false, "arrival")
	expect(reason, "Pending", "reason")
	expect(aggregate.ReturnLedger["10"].State, "Claimed", "ledger unchanged")
	expect(calls.Scheduled, 1, "continuity retry scheduled")
	service:Destroy()
end)
run("completed return is idempotently acknowledged", function()
	local service, aggregate, _, _, _, continuity, joinData = fixture()
	aggregate.ReturnLedger["10"].State = "Completed"
	local ok, status = service:HandleTransfer(10, joinData)
	expect(ok, true, "arrival")
	expect(status, "AlreadyReturned", "status")
	expect(continuity.Calls, 0, "continuity not repeated")
	service:Destroy()
end)
print(string.format("ReturnArrivalService self-test: %d/6 passed", passed))
