--!strict
-- RUINED_SEASON | MatchPlaceBootstrap
-- Admits only players whose transfer is confirmed by the durable backend record.

local ServerScriptService = game:GetService("ServerScriptService")
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local DataStoreService = game:GetService("DataStoreService")
local MarketplaceService = game:GetService("MarketplaceService")

local Services = ServerScriptService:WaitForChild("RuinedSeasonServices")
local Config = require(Services:WaitForChild("MultiplayerConfig"))
local MatchRecordRepositoryModule = require(Services:WaitForChild("MatchRecordRepository"))
local MatchBackendModule = require(Services:WaitForChild("MatchBackend"))
local MatchArrivalServiceModule = require(Services:WaitForChild("MatchArrivalService"))
local PlayerDataServiceModule = require(Services:WaitForChild("PlayerDataService"))
local ProfileSessionServiceModule = require(Services:WaitForChild("PlayerProfileSessionService"))
local MonetizationServiceModule = require(Services:WaitForChild("MonetizationService"))
local MonetizationCatalog = require(Services:WaitForChild("MonetizationCatalog"))
local RewardDeliveryRuntimeModule = require(Services:WaitForChild("RewardDeliveryRuntime"))
local RewardDeliveryRuntimeConfig = require(Services:WaitForChild("RewardDeliveryRuntimeConfig"))
local MatchResultsStoreConfig = require(Services:WaitForChild("MatchResultsStoreConfig"))
local RewardInboxStoreConfig = require(Services:WaitForChild("RewardInboxStoreConfig"))
local ReturnFailureConfig = require(Services:WaitForChild("ReturnFailureConfig"))
local RewardRetryConfig = require(Services:WaitForChild("RewardRetryConfig"))

local validConfig, configReason = Config.Validate(Config)
if not validConfig then
	error("RUINED_SEASON MatchPlace configuration blocks startup: " .. tostring(configReason))
end
if game.PlaceId ~= Config.MatchPlaceId then
	error("MatchPlaceBootstrap is running in the wrong PlaceId")
end
if game.PrivateServerId == "" or game.PrivateServerOwnerId ~= 0 then
	error("MatchPlace requires a reserved server")
end

local runtimeLock = ServerScriptService:FindFirstChild("RUINED_SEASON_MATCH_RUNTIME_LOCK")
if runtimeLock ~= nil then
	error("RUINED_SEASON MatchPlace runtime is already initialized")
end
runtimeLock = Instance.new("Folder")
runtimeLock.Name = "RUINED_SEASON_MATCH_RUNTIME_LOCK"
runtimeLock.Parent = ServerScriptService

local backend = nil
local matchRecordRepository = nil
local playerDataService = nil
local arrivalService = nil
local profileSessionService = nil
local monetizationService = nil
local rewardDeliveryRuntime = nil

local function cleanup()
	if rewardDeliveryRuntime then pcall(function() rewardDeliveryRuntime:Destroy() end) end
	if monetizationService then pcall(function() monetizationService:Destroy() end) end
	if profileSessionService then pcall(function() profileSessionService:Destroy() end) end
	if arrivalService then pcall(function() arrivalService:Destroy() end) end
	if playerDataService then pcall(function() playerDataService:Destroy() end) end
	if backend then pcall(function() backend:Destroy() end) end
	if matchRecordRepository then pcall(function() matchRecordRepository:Destroy() end) end
	if runtimeLock.Parent ~= nil then runtimeLock:Destroy() end
end

local ok, startupError = pcall(function()
	matchRecordRepository = MatchRecordRepositoryModule.new({
		DataStoreService = DataStoreService,
	})
	backend = MatchBackendModule.new({
		TeleportService = TeleportService,
		Players = Players,
		HttpService = HttpService,
		MatchRecordRepository = matchRecordRepository,
		Config = Config,
		Clock = os.time,
	})
	playerDataService = PlayerDataServiceModule.new({
		Players = Players,
		DataStoreService = DataStoreService,
		HttpService = HttpService,
		Clock = os.time,
	})
	arrivalService = MatchArrivalServiceModule.new({
		Players = Players,
		Backend = backend,
		PrivateServerId = game.PrivateServerId,
		PlaceId = game.PlaceId,
		ExpectedPlaceId = Config.MatchPlaceId,
		ExpectedSourcePlaceId = Config.LobbyPlaceId,
		ExpectedGameId = game.GameId,
		RetryAttempts = 5,
		RetryBaseDelaySeconds = 1,
	})
	profileSessionService = ProfileSessionServiceModule.new({
		Players = Players,
		PlayerDataService = playerDataService,
		Mode = "Match",
		MatchArrivalService = arrivalService,
	})
	local profilesStarted, profileStartReason = profileSessionService:Start()
	if not profilesStarted then error("Player profile sessions failed: " .. tostring(profileStartReason)) end

	if RewardDeliveryRuntimeConfig.Enabled == true then
		rewardDeliveryRuntime = RewardDeliveryRuntimeModule.new({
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
		local rewardStarted, rewardStartReason = rewardDeliveryRuntime:Start()
		if not rewardStarted then error("Reward delivery runtime failed: " .. tostring(rewardStartReason)) end
	end

	monetizationService = MonetizationServiceModule.new({
		MarketplaceService = MarketplaceService,
		HttpService = HttpService,
		CatalogVersion = MonetizationCatalog.CatalogVersion,
		Players = Players,
		PlayerDataService = playerDataService,
		ProfileSessionService = profileSessionService,
		ProductCatalog = MonetizationCatalog.DeveloperProducts,
		GamePassCatalog = MonetizationCatalog.GamePasses,
	})
	local monetizationStarted, monetizationStartReason = monetizationService:Start()
	if not monetizationStarted then error("Monetization service failed: " .. tostring(monetizationStartReason)) end

	local started, startReason = arrivalService:Start()
	if not started then error("Match arrival service failed: " .. tostring(startReason)) end
end)

if not ok then
	cleanup()
	error(startupError)
end

game:BindToClose(cleanup)
