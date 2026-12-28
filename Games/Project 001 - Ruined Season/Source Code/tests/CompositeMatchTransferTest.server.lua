--!strict
-- Composite transfer V2 group-scope and arrival regression.
local ServerScriptService = game:GetService("ServerScriptService")
local Composite = require(ServerScriptService:WaitForChild("RuinedSeasonServices"):WaitForChild("CompositeMatchTransfer"))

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
local function party(groupId: string, firstUserId: number, token: string)
	return {
		GroupId = groupId,
		GroupKind = "Party",
		GroupGeneration = 1,
		RoleEligibility = "ControllerOrSurvivor",
		LobbyId = "LOBBY_SHARED",
		MapId = "HollowForest",
		ExpectedLobbyRevision = 4,
		LockedLobbyRevision = 4,
		ExpectedGroupRevision = 2,
		LockedGroupRevision = 3,
		ReservationId = "RES_COMPOSITE_A",
		StartToken = token,
		SourceJobId = "JOB_SHARED",
		SourcePlaceId = 100,
		UserIds = { firstUserId, firstUserId + 1 },
		Members = {
			{ UserId = firstUserId, JoinOrder = 1, JoinedAt = 100 + firstUserId, Ready = true },
			{ UserId = firstUserId + 1, JoinOrder = 2, JoinedAt = 101 + firstUserId, Ready = true },
		},
	}
end
local function createInput(groups: {any})
	return {
		MatchId = "MATCH_COMPOSITE_A",
		AllocationId = "ALLOC_COMPOSITE_A",
		ReservationId = "RES_COMPOSITE_A",
		PlaceId = 200,
		ReservedServerId = "PRIVATE_SERVER_COMPOSITE_A",
		MapId = "HollowForest",
		MaximumPlayers = 12,
		Groups = groups,
		CreatedAt = 2000,
	}
end

run("two independent parties in one social lobby are valid composite groups", function()
	local a = party("PARTY_SHARED_A", 8001, "TOKEN_PARTY_SHARED_A_123456")
	local b = party("PARTY_SHARED_B", 8003, "TOKEN_PARTY_SHARED_B_123456")
	local created, record = Composite.Create(createInput({ a, b }))
	expect(created, true, "composite created")
	expect(#record.Groups, 2, "two group records")
	expect(record.Groups[1].LobbyId, record.Groups[2].LobbyId, "same social lobby is permitted")
	expect(#record.RosterUserIds, 4, "complete combined roster")
	local valid = Composite.Validate(record, "MATCH_COMPOSITE_A", "PRIVATE_SERVER_COMPOSITE_A")
	expect(valid, true, "record validates")
end)

run("group claim and launched state bind exact per-player transfer attempts", function()
	local a = party("PARTY_SHARED_A", 8101, "TOKEN_PARTY_SHARED_A_123456")
	local b = party("PARTY_SHARED_B", 8103, "TOKEN_PARTY_SHARED_B_123456")
	local _, record = Composite.Create(createInput({ a, b }))
	local attempts = { ["8101"] = "ATTEMPT_8101", ["8102"] = "ATTEMPT_8102" }
	local claimed, claimedRecord = Composite.ClaimGroup(record, a.GroupId, a.SourceJobId, "LAUNCH_ATTEMPT_A", attempts, 2010)
	expect(claimed, true, "group claim")
	local launched, launchedRecord = Composite.MarkGroupLaunched(claimedRecord, a.GroupId, "LAUNCH_ATTEMPT_A", attempts, 2011)
	expect(launched, true, "group launched")
	local valid = Composite.Validate(launchedRecord)
	expect(valid, true, "launched record validates")
	local player = launchedRecord.Players["8101"]
	expect(player.PlayerTransferAttemptId, "ATTEMPT_8101", "player attempt persisted")
end)

run("LaunchUnknown accepts the exact later arrival and rejects stale attempts", function()
	local a = party("PARTY_UNKNOWN_A", 8201, "TOKEN_PARTY_UNKNOWN_A_123456")
	local b = party("PARTY_UNKNOWN_B", 8203, "TOKEN_PARTY_UNKNOWN_B_123456")
	local input = createInput({ a, b })
	input.MatchId = "MATCH_COMPOSITE_UNKNOWN"
	local _, record = Composite.Create(input)
	local attempts = { ["8201"] = "ATTEMPT_8201", ["8202"] = "ATTEMPT_8202" }
	local claimed, nextRecord = Composite.ClaimGroup(record, a.GroupId, a.SourceJobId, "LAUNCH_UNKNOWN_A", attempts, 2020)
	expect(claimed, true, "unknown group claimed")
	local unknown, unknownRecord = Composite.MarkLaunchUnknown(nextRecord, a.GroupId, "LAUNCH_UNKNOWN_A", 2021)
	expect(unknown, true, "launch marked unknown")
	local stale, _, staleReason = Composite.RecordArrival(unknownRecord, input.MatchId, a.GroupId, 8201,
		input.ReservedServerId, "STALE_ATTEMPT", 2022)
	expect(stale, false, "stale attempt rejected")
	expect(staleReason, "StaleTransferAttempt", "stale reason")
	local arrived, arrivedRecord = Composite.RecordArrival(unknownRecord, input.MatchId, a.GroupId, 8201,
		input.ReservedServerId, "ATTEMPT_8201", 2023)
	expect(arrived, true, "valid uncertain arrival accepted")
	expect(arrivedRecord.Players["8201"].State, "ArrivalVerified", "arrival recorded")
end)

run("complete composite roster requires every group and exact member arrival", function()
	local a = party("PARTY_SHARED_A", 8301, "TOKEN_PARTY_SHARED_A_123456")
	local b = party("PARTY_SHARED_B", 8303, "TOKEN_PARTY_SHARED_B_123456")
	local input = createInput({ a, b })
	local _, record = Composite.Create(input)
	local function launchGroup(current: any, groupRecord: any, suffix: string)
		local attempts = {}
		for _, userId in ipairs(groupRecord.UserIds) do attempts[tostring(userId)] = "ATTEMPT_" .. tostring(userId) end
		local ok, nextRecord = Composite.ClaimGroup(current, groupRecord.GroupId, groupRecord.SourceJobId,
			"LAUNCH_" .. suffix, attempts, 2030)
		expect(ok, true, "claim " .. suffix)
		local launched, launchedRecord = Composite.MarkGroupLaunched(nextRecord, groupRecord.GroupId,
			"LAUNCH_" .. suffix, attempts, 2031)
		expect(launched, true, "launch " .. suffix)
		for _, userId in ipairs(groupRecord.UserIds) do
			local arrived, arrivedRecord = Composite.RecordArrival(launchedRecord, input.MatchId, groupRecord.GroupId,
				userId, input.ReservedServerId, "ATTEMPT_" .. tostring(userId), 2032 + userId)
			expect(arrived, true, "arrival " .. tostring(userId))
			launchedRecord = arrivedRecord
		end
		return launchedRecord
	end
	local first = launchGroup(record, a, "A")
	expect(first.State ~= "Completed", true, "first group alone cannot complete match")
	local complete = launchGroup(first, b, "B")
	expect(complete.State, "Completed", "all groups arrived")
	local snapshot = Composite.ToAdmissionSnapshot(complete, input.ReservedServerId)
	expect(snapshot ~= nil, true, "admission snapshot available")
	expect(#snapshot.RosterUserIds, 4, "admission roster exact")
end)

run("invalid party sizes, duplicate users, wrong reservation and stale group lock fail closed", function()
	local a = party("PARTY_INVALID_A", 8401, "TOKEN_PARTY_INVALID_A_123456")
	local badSize = table.clone(a)
	badSize.UserIds = { 8401 }
	badSize.Members = { { UserId = 8401, JoinOrder = 1, JoinedAt = 1, Ready = true } }
	local created = Composite.Create(createInput({ badSize }))
	expect(created, false, "one-member Party rejected")
	local b = party("PARTY_INVALID_B", 8401, "TOKEN_PARTY_INVALID_B_123456")
	local duplicate = Composite.Create(createInput({ a, b }))
	expect(duplicate, false, "duplicate user across groups rejected")
	local wrongReservation = party("PARTY_WRONG_RES", 8501, "TOKEN_PARTY_WRONG_RES_123456")
	wrongReservation.ReservationId = "RES_OTHER"
	local mismatch = Composite.Create(createInput({ wrongReservation }))
	expect(mismatch, false, "wrong reservation rejected")
	local staleLock = party("PARTY_STALE_LOCK", 8601, "TOKEN_PARTY_STALE_LOCK_123456")
	staleLock.LockedGroupRevision = staleLock.ExpectedGroupRevision
	local stale = Composite.Create(createInput({ staleLock }))
	expect(stale, false, "non-advanced group lock revision rejected")
	local roleRestricted = party("PARTY_ROLE_RESTRICTED", 8701, "TOKEN_PARTY_ROLE_RESTRICTED_123456")
	roleRestricted.RoleEligibility = "SurvivorOnly"
	local roleResult = Composite.Create(createInput({ roleRestricted }))
	expect(roleResult, false, "party role eligibility cannot exclude Threat")
end)

print(string.format("CompositeMatchTransfer self-test: %d/5 passed", passed))
