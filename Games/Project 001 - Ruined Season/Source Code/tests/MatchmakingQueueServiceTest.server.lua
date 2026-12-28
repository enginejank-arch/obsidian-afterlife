--!strict
-- Deterministic queue service tests using fake cross-server and persistence boundaries.
local ServerScriptService = game:GetService("ServerScriptService")
local QueueServiceModule = require(ServerScriptService:WaitForChild("RuinedSeasonServices"):WaitForChild("MatchmakingQueueService"))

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
local function group(groupId: string, mapId: string, jobId: string, userId: number)
	return {
		GroupId = groupId, GroupKind = "Party", GroupGeneration = 1, GroupRevision = 2,
		RoleEligibility = "ControllerOrSurvivor", LobbyId = "LOBBY_" .. groupId,
		LobbyRevision = 4, MapId = mapId, SourcePlaceId = 100, SourceJobId = jobId,
		QueuedAt = 1000, Members = {
			{ UserId = userId, JoinOrder = 1, JoinedAt = 1001 },
			{ UserId = userId + 1, JoinOrder = 2, JoinedAt = 1002 },
		},
	}
end
local function makeHttp()
	local sequence = 0
	return { GenerateGUID = function()
		sequence += 1
		return "GUID_" .. tostring(sequence)
	end }
end
local function makeService(overrides: any)
	local queueRepo = overrides.QueueRepository or {}
	local party = overrides.PartyService or {}
	local lobby = overrides.LobbyService or { GetPlayerLobbyId = function() return "LOBBY_GROUP_A" end }
	local allocator = overrides.MatchmakingAllocator or { Plan = function() return true, { ExistingMatchAssignments = {}, NewMatchPlans = {} } end }
	local policy = overrides.MatchmakingPolicy or { BuildRoster = function() return true, { Launch = false } end }
	local backend = overrides.MatchBackend or {}
	local coordinator = overrides.MatchCoordinator or {}
	local messaging = overrides.MessagingService or { PublishAsync = function() end, SubscribeAsync = function() return { Disconnect = function() end } end }
	return QueueServiceModule.new({
		QueueRepository = queueRepo, PartyService = party, LobbyService = lobby,
		MatchmakingAllocator = allocator, MatchmakingPolicy = policy,
		MatchBackend = backend, MatchCoordinator = coordinator,
		MessagingService = messaging, HttpService = makeHttp(),
		Config = { MatchMinimumPlayers = 2, MatchMaximumPlayers = 12, PreferredPlayers = 12, MatchmakingFillSeconds = 30 },
		MapCatalog = overrides.MapCatalog or { IsRuntimeReady = function() return true end },
		JobId = "JOB_LOCAL", WorkerId = "WORKER_LOCAL", PlaceId = 100,
		Clock = function() return 2000 end, Spawn = function(callback) callback() end, Wait = function() end,
	})
end

run("allocator is invoked separately per MapId and appends existing matches first", function()
	local a, b = group("GROUP_A", "HollowForest", "JOB_A", 10001), group("GROUP_B", "AshglassFoundry", "JOB_B", 10003)
	local planCalls = {}
	local appended, created = nil, nil
	local repository = {
		GetQueuedGroups = function() return { a, b } end,
		GetFormingMatches = function()
			return { { MatchId = "FORMING_A", State = "Forming", MapId = "HollowForest", Capacity = 12,
				Revision = 5, UserIds = { 1001, 1002 }, Groups = { a } } }
		end,
		AppendGroupsToFormingMatch = function(_, _, matchId, revision, _, ids)
			appended = { MatchId = matchId, Revision = revision, GroupIds = ids }
			return true, {}
		end,
		CreateFormingMatch = function(_, _, input) created = input; return true, {} end,
	}
	local allocator = {
		Plan = function(groups, matches, maximumPlayers)
			table.insert(planCalls, { Groups = groups, Matches = matches, MaximumPlayers = maximumPlayers })
			if groups[1].GroupId == "GROUP_A" then
				return true, { ExistingMatchAssignments = {
					{ MatchId = "FORMING_A", AddedGroups = { { GroupId = "GROUP_A" } } },
				}, NewMatchPlans = {} }
			end
			return true, { ExistingMatchAssignments = {}, NewMatchPlans = { { GroupIds = { "GROUP_B" } } } }
		end,
	}
	local service = makeService({ QueueRepository = repository, MatchmakingAllocator = allocator })
	service:_allocateQueuedGroups()
	expect(#planCalls, 2, "two independent map planning passes")
	local hollowCall, ashglassCall = nil, nil
	for _, call in ipairs(planCalls) do
		if call.Groups[1].GroupId == "GROUP_A" then hollowCall = call else ashglassCall = call end
	end
	expect(hollowCall ~= nil, true, "Hollow Forest planning pass")
	expect(ashglassCall ~= nil, true, "Ashglass planning pass")
	expect(#ashglassCall.Matches, 0, "no cross-map existing match")
	expect(appended.MatchId, "FORMING_A", "existing match filled")
	expect(created.MapId, "AshglassFoundry", "new match preserves exact map")
end)

run("QueueGroup persists PartyService ticket and rolls back when map is not ready", function()
	local queuedCalls, unqueueCalls, enqueued = 0, 0, nil
	local ticket = group("GROUP_QUEUE", "HollowForest", "JOB_LOCAL", 11001)
	local party = {
		QueueGroup = function() queuedCalls += 1; return true, ticket end,
		UnqueueGroup = function() unqueueCalls += 1; return true, {} end,
	}
	local repository = {
		EnqueueGroup = function(_, value) enqueued = value; return true end,
	}
	local ready = true
	local service = makeService({
		PartyService = party, QueueRepository = repository,
		MapCatalog = { IsRuntimeReady = function() return ready end },
	})
	local ok, result = service:QueueGroup({ UserId = 11001 })
	expect(ok, true, "queue accepted")
	expect(result.GroupId, "GROUP_QUEUE", "group identity")
	expect(enqueued.GroupId, "GROUP_QUEUE", "durable ticket")
	ready = false
	local rejected, _, reason = service:QueueGroup({ UserId = 11001 })
	expect(rejected, false, "unready map rejected")
	expect(reason, "MapNotRuntimeReady", "fail-closed reason")
	expect(unqueueCalls, 1, "PartyService queue rolled back")
	expect(queuedCalls, 2, "PartyService checked both requests")
end)

run("source lock acknowledgement persists exact ready members", function()
	local captured = nil
	local groupSnapshot = group("GROUP_LOCK", "HollowForest", "JOB_LOCAL", 12001)
	local party = {
		LockQueueGroup = function()
			return true, {
				SourceJobId = "JOB_LOCAL", StartToken = "START_TOKEN_LOCK_123456",
				ExpectedLobbyRevision = 4, LockedLobbyRevision = 4,
				ExpectedGroupRevision = 2, LockedGroupRevision = 3, GroupGeneration = 1,
				Members = groupSnapshot.Members,
			}
		end,
	}
	local repository = {
		AcknowledgeGroupLock = function(_, _, _, _, _, ack) captured = ack; return true end,
	}
	local service = makeService({ PartyService = party, QueueRepository = repository })
	local ok = service:_handleLockGroup({
		WorkerId = "WORKER_LOCAL", Fence = 1, ReservationId = "RES_LOCK", Group = groupSnapshot,
	})
	expect(ok, true, "lock acknowledged")
	expect(captured.Members[1].Ready, true, "lock proves member readiness")
	expect(captured.LockedGroupRevision, 3, "locked revision persisted")
end)

run("dispatch uses exact outbox snapshot and acknowledges durable group transfer", function()
	local dispatched, acked = nil, false
	local item = {
		OutboxId = "OUTBOX_GROUP_A", ReservationId = "RES_GROUP_A", MatchId = "MATCH_GROUP_A",
		GroupId = "GROUP_DISPATCH", SourceJobId = "JOB_LOCAL", SourcePlaceId = 100,
		GroupKind = "Party", GroupGeneration = 1, RoleEligibility = "ControllerOrSurvivor",
		LobbyId = "LOBBY_GROUP_A", MapId = "HollowForest", ExpectedLobbyRevision = 4,
		LockedLobbyRevision = 4, ExpectedGroupRevision = 2, LockedGroupRevision = 3,
		StartToken = "START_TOKEN_DISPATCH_123456", UserIds = { 13001, 13002 },
		Members = {
			{ UserId = 13001, JoinOrder = 1, JoinedAt = 1, Ready = true },
			{ UserId = 13002, JoinOrder = 2, JoinedAt = 2, Ready = true },
		},
	}
	local repository = {
		ClaimDispatch = function() return true, item end,
		AcknowledgeDispatch = function(_, sourceJobId, outboxId, attemptId, transferId)
			acked = sourceJobId == "JOB_LOCAL" and outboxId == item.OutboxId
				and attemptId == "ATTEMPT_LOCAL" and transferId == "TRANSFER_LOCAL"
			return acked
		end,
	}
	local coordinator = {
		BeginCompositeTransfer = function(_, matchId, snapshot)
			dispatched = { MatchId = matchId, Snapshot = snapshot }
			return true, "Launched"
		end,
	}
	local service = makeService({ QueueRepository = repository, MatchCoordinator = coordinator })
	local ok = service:_handleDispatch({
		WorkerId = "WORKER_LOCAL", Fence = 1, OutboxId = item.OutboxId,
		AttemptId = "ATTEMPT_LOCAL", TransferId = "TRANSFER_LOCAL",
	})
	expect(ok, true, "dispatch acknowledged")
	expect(dispatched.MatchId, "MATCH_GROUP_A", "exact match")
	expect(dispatched.Snapshot.GroupId, "GROUP_DISPATCH", "exact group snapshot")
	expect(acked, true, "outbox completed")
end)

run("UnqueueGroup refuses a group already entering a reservation", function()
	local unqueueCalls = 0
	local ticket = group("GROUP_RESERVED", "HollowForest", "JOB_LOCAL", 14001)
	local party = {
		GetQueuedGroups = function() return { ticket } end,
		UnqueueGroup = function() unqueueCalls += 1; return true, {} end,
	}
	local repository = {
		Read = function()
			return { Reservations = {
				RES_ACTIVE = { State = "Reserving", SelectedGroups = { { GroupId = "GROUP_RESERVED" } } },
			} }
		end,
	}
	local service = makeService({ PartyService = party, QueueRepository = repository })
	local ok, _, reason = service:UnqueueGroup({ UserId = 14001 })
	expect(ok, false, "reservation transition blocks unqueue")
	expect(reason, "QueueTransitionInProgress", "transition reason")
	expect(unqueueCalls, 0, "party queue state not mutated")
end)

print(string.format("MatchmakingQueueService self-test: %d/5 passed", passed))
