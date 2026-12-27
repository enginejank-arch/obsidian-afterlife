--!strict
-- RUINED_SEASON | WaitingRoomBootstrap
-- Owns exactly one instance of each Waiting Room service.

local ServerScriptService = game:GetService("ServerScriptService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local DataStoreService = game:GetService("DataStoreService")
local MessagingService = game:GetService("MessagingService")
local MarketplaceService = game:GetService("MarketplaceService")

local Services = script.Parent:WaitForChild("Services")
local Config = require(Services:WaitForChild("MultiplayerConfig"))
local LobbyServiceModule = require(Services:WaitForChild("LobbyService"))
local MapVoteServiceModule = require(Services:WaitForChild("MapVoteService"))
local PlayerDataServiceModule = require(Services:WaitForChild("PlayerDataService"))
local ProfileSessionServiceModule = require(Services:WaitForChild("PlayerProfileSessionService"))
local MonetizationServiceModule = require(Services:WaitForChild("MonetizationService"))
local MonetizationCatalog = require(Services:WaitForChild("MonetizationCatalog"))
local MatchRecordRepositoryModule = require(Services:WaitForChild("MatchRecordRepository"))
local MatchBackendModule = require(Services:WaitForChild("MatchBackend"))
local MatchCoordinatorModule = require(Services:WaitForChild("MatchCoordinator"))
local QueueRepositoryModule = require(Services:WaitForChild("MatchmakingQueueRepository"))
local RoleHistoryStoreModule = require(Services:WaitForChild("RoleHistoryStore"))
local RoleServiceModule = require(Services:WaitForChild("RoleService"))
local QueueAdmissionModule = require(Services:WaitForChild("MatchmakingQueueAdmissionService"))
local QueueDispatchModule = require(Services:WaitForChild("MatchmakingQueueDispatchService"))
local QueueWorkerModule = require(Services:WaitForChild("MatchmakingQueueWorker"))
local WaitingRoomServerModule = require(Services:WaitForChild("WaitingRoomServer"))

local runtimeLock = ServerScriptService:FindFirstChild("RUINED_SEASON_RUNTIME_LOCK")
if runtimeLock ~= nil then
	error("RUINED_SEASON runtime is already initialized")
end
runtimeLock = Instance.new("Folder")
runtimeLock.Name = "RUINED_SEASON_RUNTIME_LOCK"
runtimeLock.Parent = ServerScriptService

local owned = {}
local lobbyService = nil

local function cleanup()
	for index = #owned, 1, -1 do
		local item = owned[index]
		pcall(function()
			if item == lobbyService then
				item:Destroy(true)
			else
				item:Destroy()
			end
		end)
	end
	table.clear(owned)
	if runtimeLock.Parent ~= nil then
		runtimeLock:Destroy()
	end
end

local ok, startupError = pcall(function()
	local validConfig, configReason = Config.Validate(Config)
	if not validConfig then
		error("RUINED_SEASON configuration blocks startup: " .. tostring(configReason))
	end
	if game.PlaceId ~= Config.LobbyPlaceId then
		error("WaitingRoomBootstrap is running in the wrong PlaceId")
	end

	lobbyService = LobbyServiceModule.new({
		Players = Players,
		HttpService = HttpService,
		Clock = os.clock,
		WallClock = os.time,
		InviteTtlSeconds = Config.InviteTtlSeconds,
		ReadinessPolicy = Config.ReadinessPolicy,
	})
	table.insert(owned, lobbyService)

	local mapVoteService = MapVoteServiceModule.new({
		Players = Players,
		LobbyService = lobbyService,
		Clock = os.clock,
	})
	table.insert(owned, mapVoteService)

	local playerDataService = PlayerDataServiceModule.new({
		Players = Players,
		DataStoreService = DataStoreService,
		Clock = os.time,
	})
	table.insert(owned, playerDataService)

	local profileSessionService = ProfileSessionServiceModule.new({
		Players = Players,
		PlayerDataService = playerDataService,
		Mode = "Lobby",
	})
	table.insert(owned, profileSessionService)
	local profilesStarted, profileStartReason = profileSessionService:Start()
	if not profilesStarted then error("Player profile sessions failed: " .. tostring(profileStartReason)) end

	local monetizationService = MonetizationServiceModule.new({
		MarketplaceService = MarketplaceService,
		Players = Players,
		PlayerDataService = playerDataService,
		ProfileSessionService = profileSessionService,
		ProductCatalog = MonetizationCatalog.DeveloperProducts,
		GamePassCatalog = MonetizationCatalog.GamePasses,
	})
	table.insert(owned, monetizationService)
	local monetizationStarted, monetizationStartReason = monetizationService:Start()
	if not monetizationStarted then error("Monetization service failed: " .. tostring(monetizationStartReason)) end

	local matchRecordRepository = MatchRecordRepositoryModule.new({
		DataStoreService = DataStoreService,
	})
	table.insert(owned, matchRecordRepository)

	local backend = MatchBackendModule.new({
		TeleportService = TeleportService,
		Players = Players,
		HttpService = HttpService,
		MatchRecordRepository = matchRecordRepository,
		Config = Config,
		Clock = os.time,
	})
	table.insert(owned, backend)

	local coordinator = MatchCoordinatorModule.new({
		Players = Players,
		LobbyService = lobbyService,
		Backend = backend,
		Config = Config,
	})
	table.insert(owned, coordinator)

	local sourceServerId = if game.JobId ~= "" then game.JobId else HttpService:GenerateGUID(false)
	local queueRepository = QueueRepositoryModule.new({
		DataStoreService = DataStoreService,
		Config = Config,
		Clock = os.time,
	})
	table.insert(owned, queueRepository)

	local roleHistoryStore = RoleHistoryStoreModule.new({
		DataStoreService = DataStoreService,
		Clock = os.time,
	})
	table.insert(owned, roleHistoryStore)
	local roleService = RoleServiceModule.new({
		Players = Players,
		Config = Config,
		HistoryStore = roleHistoryStore,
		Clock = os.time,
	})
	table.insert(owned, roleService)

	local queueAdmission = QueueAdmissionModule.new({
		Repository = queueRepository,
		LobbyService = lobbyService,
		HttpService = HttpService,
		SourceServerId = sourceServerId,
		QueueIds = Config.MatchmakingQueueIds,
		Config = Config,
	})
	table.insert(owned, queueAdmission)

	local queueDispatch = QueueDispatchModule.new({
		Repository = queueRepository,
		MessagingService = MessagingService,
		Backend = backend,
		Players = Players,
		LobbyService = lobbyService,
		HttpService = HttpService,
		Config = Config,
		SourceServerId = sourceServerId,
	})
	table.insert(owned, queueDispatch)
	local dispatchStarted, dispatchReason = queueDispatch:Start()
	if not dispatchStarted then error("Queue dispatch subscriber failed: " .. tostring(dispatchReason)) end

	local queueWorker = QueueWorkerModule.new({
		Repository = queueRepository,
		RoleService = roleService,
		Players = Players,
		MessagingService = MessagingService,
		HttpService = HttpService,
		Config = Config,
		WorkerId = sourceServerId,
		QueueIds = Config.MatchmakingQueueIds,
		IntervalSeconds = Config.MatchmakingWorkerIntervalSeconds,
		LeaseSeconds = Config.MatchmakingWorkerLeaseSeconds,
	})
	table.insert(owned, queueWorker)
	local workerStarted, workerReason = queueWorker:Start()
	if not workerStarted then error("Queue worker failed to start: " .. tostring(workerReason)) end

	local adapter = WaitingRoomServerModule.new({
		Players = Players,
		ReplicatedStorage = ReplicatedStorage,
		LobbyService = lobbyService,
		MatchCoordinator = coordinator,
		MatchmakingQueueService = queueAdmission,
		MapVoteService = mapVoteService,
		ProfileSessionService = profileSessionService,
		Config = Config,
		Clock = os.clock,
	})
	table.insert(owned, adapter)

	local started, startReason = adapter:Start()
	if not started then
		error("WaitingRoomServer failed to start: " .. tostring(startReason))
	end
end)

if not ok then
	cleanup()
	error(startupError)
end

game:BindToClose(function()
	cleanup()
end)
