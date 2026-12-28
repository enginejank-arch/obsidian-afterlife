--!strict
-- RUINED_SEASON | WaitingRoomBootstrap
-- Owns exactly one instance of each Waiting Room service.

local ServerScriptService = game:GetService("ServerScriptService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local DataStoreService = game:GetService("DataStoreService")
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
local WaitingRoomServerModule = require(Services:WaitForChild("WaitingRoomServer"))
local RewardDeliveryRuntimeModule = require(Services:WaitForChild("RewardDeliveryRuntime"))
local RewardDeliveryRuntimeConfig = require(Services:WaitForChild("RewardDeliveryRuntimeConfig"))
local MatchResultsStoreConfig = require(Services:WaitForChild("MatchResultsStoreConfig"))
local RewardInboxStoreConfig = require(Services:WaitForChild("RewardInboxStoreConfig"))
local ReturnFailureConfig = require(Services:WaitForChild("ReturnFailureConfig"))
local RewardRetryConfig = require(Services:WaitForChild("RewardRetryConfig"))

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

	if RewardDeliveryRuntimeConfig.Enabled == true then
		local rewardDeliveryRuntime = RewardDeliveryRuntimeModule.new({
			DataStoreService = DataStoreService,
			Players = Players,
			HttpService = HttpService,
			PlayerDataService = playerDataService,
			ProfileSessionService = profileSessionService,
			ResultStoreConfig = MatchResultsStoreConfig,
			RewardInboxStoreConfig = RewardInboxStoreConfig,
			ReturnFailureConfig = ReturnFailureConfig,
			RewardRetryConfig = RewardRetryConfig,
			Clock = os.time,
		})
		table.insert(owned, rewardDeliveryRuntime)
		local rewardStarted, rewardStartReason = rewardDeliveryRuntime:Start()
		if not rewardStarted then error("Reward delivery runtime failed: " .. tostring(rewardStartReason)) end
	end

	local monetizationService = MonetizationServiceModule.new({
		MarketplaceService = MarketplaceService,
		HttpService = HttpService,
		CatalogVersion = MonetizationCatalog.CatalogVersion,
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

	local adapter = WaitingRoomServerModule.new({
		Players = Players,
		ReplicatedStorage = ReplicatedStorage,
		LobbyService = lobbyService,
		MatchCoordinator = coordinator,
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
