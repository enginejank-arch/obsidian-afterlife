--!strict
-- RUINED_SEASON | WaitingRoomBootstrap
-- Owns exactly one instance of each Waiting Room, party, shop and match-record service.

local ServerScriptService = game:GetService("ServerScriptService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local DataStoreService = game:GetService("DataStoreService")
local MessagingService = game:GetService("MessagingService")
local MarketplaceService = game:GetService("MarketplaceService")
local CollectionService = game:GetService("CollectionService")

local Services = script.Parent:WaitForChild("Services")
local Config = require(Services:WaitForChild("MultiplayerConfig"))
local LobbyServiceModule = require(Services:WaitForChild("LobbyService"))
local PartyServiceModule = require(Services:WaitForChild("PartyService"))
local MapCatalog = require(Services:WaitForChild("MapCatalog"))
local MapVoteServiceModule = require(Services:WaitForChild("MapVoteService"))
local PlayerDataServiceModule = require(Services:WaitForChild("PlayerDataService"))
local ProfileSessionServiceModule = require(Services:WaitForChild("PlayerProfileSessionService"))
local MonetizationServiceModule = require(Services:WaitForChild("MonetizationService"))
local MonetizationCatalog = require(Services:WaitForChild("MonetizationCatalog"))
local CosmeticCatalog = require(Services:WaitForChild("CosmeticCatalog"))
local CatalogPublicationValidator = require(Services:WaitForChild("CatalogPublicationValidator"))
local ShopServiceModule = require(Services:WaitForChild("ShopService"))
local JunctionShopAreaServiceModule = require(Services:WaitForChild("JunctionShopAreaService"))
local MatchRecordRepositoryModule = require(Services:WaitForChild("MatchRecordRepository"))
local MatchmakingQueueRepositoryModule = require(Services:WaitForChild("MatchmakingQueueRepository"))
local MatchmakingAllocator = require(Services:WaitForChild("MatchmakingAllocator"))
local MatchmakingPolicy = require(Services:WaitForChild("MatchmakingPolicy"))
local MatchmakingQueueServiceModule = require(Services:WaitForChild("MatchmakingQueueService"))
local MatchBackendModule = require(Services:WaitForChild("MatchBackend"))
local MatchCoordinatorModule = require(Services:WaitForChild("MatchCoordinator"))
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
	if runtimeLock.Parent ~= nil then runtimeLock:Destroy() end
end

local ok, startupError = pcall(function()
	local validConfig, configReason = Config.Validate(Config)
	if not validConfig then error("RUINED_SEASON configuration blocks startup: " .. tostring(configReason)) end
	if game.PlaceId ~= Config.LobbyPlaceId then error("WaitingRoomBootstrap is running in the wrong PlaceId") end

	local validCatalog, catalogReason = CatalogPublicationValidator.Validate(
		CosmeticCatalog,
		MonetizationCatalog.GamePasses
	)
	if not validCatalog then error("Cosmetic catalog blocks startup: " .. tostring(catalogReason)) end

	lobbyService = LobbyServiceModule.new({
		Players = Players,
		HttpService = HttpService,
		Clock = os.clock,
		WallClock = os.time,
		InviteTtlSeconds = Config.InviteTtlSeconds,
		ReadinessPolicy = Config.ReadinessPolicy,
	})
	table.insert(owned, lobbyService)

	local sourceJobId = if game.JobId ~= "" then game.JobId else HttpService:GenerateGUID(false)
	local partyService = PartyServiceModule.new({
		Players = Players,
		LobbyService = lobbyService,
		HttpService = HttpService,
		MapCatalog = MapCatalog,
		SourcePlaceId = game.PlaceId,
		SourceJobId = sourceJobId,
		InviteTtlSeconds = Config.InviteTtlSeconds,
		WallClock = os.time,
	})
	table.insert(owned, partyService)

	local matchmakingQueueRepository = MatchmakingQueueRepositoryModule.new({
		DataStoreService = DataStoreService,
		Config = Config,
		Clock = os.time,
		IsMapRuntimeReady = MapCatalog.IsRuntimeReady,
	})
	table.insert(owned, matchmakingQueueRepository)

	local mapVoteService = MapVoteServiceModule.new({
		Players = Players,
		LobbyService = lobbyService,
		Clock = os.clock,
	})
	table.insert(owned, mapVoteService)

	local playerDataService = PlayerDataServiceModule.new({
		Players = Players,
		DataStoreService = DataStoreService,
		HttpService = HttpService,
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
		HttpService = HttpService,
		CatalogVersion = MonetizationCatalog.Version,
		Players = Players,
		PlayerDataService = playerDataService,
		ProfileSessionService = profileSessionService,
		ProductCatalog = MonetizationCatalog.DeveloperProducts,
		GamePassCatalog = MonetizationCatalog.GamePasses,
	})
	table.insert(owned, monetizationService)
	local monetizationStarted, monetizationStartReason = monetizationService:Start()
	if not monetizationStarted then error("Monetization service failed: " .. tostring(monetizationStartReason)) end

	local shopService = ShopServiceModule.new({
		Players = Players,
		ReplicatedStorage = ReplicatedStorage,
		CollectionService = CollectionService,
		PlayerDataService = playerDataService,
		ProfileSessionService = profileSessionService,
		MonetizationService = monetizationService,
		GamePassCatalog = MonetizationCatalog.GamePasses,
		CommerceEnabled = MonetizationCatalog.CommerceEnabled,
		CosmeticCatalog = CosmeticCatalog,
		Clock = os.clock,
	})
	table.insert(owned, shopService)
	local shopStarted, shopStartReason = shopService:Start()
	if not shopStarted then error("Shop service failed: " .. tostring(shopStartReason)) end

	-- Start ShopService first so its tag listener binds the generated counter immediately.
	local shopAreaService = JunctionShopAreaServiceModule.new({
		Workspace = workspace,
		CollectionService = CollectionService,
	})
	table.insert(owned, shopAreaService)
	local shopAreaStarted, shopAreaStartReason = shopAreaService:Start()
	if not shopAreaStarted then error("Junction shop area failed: " .. tostring(shopAreaStartReason)) end

	-- Preserve the canonical MatchRecordRepository -> MatchBackend -> MatchCoordinator chain.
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
		JobId = sourceJobId,
	})
	table.insert(owned, backend)

	local coordinator = MatchCoordinatorModule.new({
		Players = Players,
		LobbyService = lobbyService,
		Backend = backend,
		Config = Config,
		JobId = sourceJobId,
	})
	table.insert(owned, coordinator)

	local matchmakingQueueService = MatchmakingQueueServiceModule.new({
		QueueRepository = matchmakingQueueRepository,
		PartyService = partyService,
		LobbyService = lobbyService,
		MatchmakingAllocator = MatchmakingAllocator,
		MatchmakingPolicy = MatchmakingPolicy,
		MatchBackend = backend,
		MatchCoordinator = coordinator,
		MessagingService = MessagingService,
		HttpService = HttpService,
		Config = Config,
		MapCatalog = MapCatalog,
		JobId = sourceJobId,
		PlaceId = game.PlaceId,
		Clock = os.time,
	})
	table.insert(owned, matchmakingQueueService)
	local queueStarted, queueStartReason = matchmakingQueueService:Start()
	if not queueStarted then error("MatchmakingQueueService failed to start: " .. tostring(queueStartReason)) end

	local adapter = WaitingRoomServerModule.new({
		Players = Players,
		ReplicatedStorage = ReplicatedStorage,
		LobbyService = lobbyService,
		PartyService = partyService,
		MatchCoordinator = coordinator,
		MatchmakingQueueService = matchmakingQueueService,
		MapVoteService = mapVoteService,
		ProfileSessionService = profileSessionService,
		Config = Config,
		Clock = os.clock,
	})
	table.insert(owned, adapter)

	local started, startReason = adapter:Start()
	if not started then error("WaitingRoomServer failed to start: " .. tostring(startReason)) end
end)

if not ok then
	cleanup()
	error(startupError)
end

game:BindToClose(function() cleanup() end)
