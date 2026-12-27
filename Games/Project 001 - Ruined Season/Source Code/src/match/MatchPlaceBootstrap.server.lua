--!strict
-- RUINED_SEASON | MatchPlaceBootstrap
-- Admits only players whose transfer is confirmed by the durable backend record.

local ServerScriptService = game:GetService("ServerScriptService")
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local DataStoreService = game:GetService("DataStoreService")
local MarketplaceService = game:GetService("MarketplaceService")
local MessagingService = game:GetService("MessagingService")

local Services = ServerScriptService:WaitForChild("RuinedSeasonServices")
local Config = require(Services:WaitForChild("MultiplayerConfig"))
local MatchRecordRepositoryModule = require(Services:WaitForChild("MatchRecordRepository"))
local MatchmakingQueueRepositoryModule = require(Services:WaitForChild("MatchmakingQueueRepository"))
local MatchBackendModule = require(Services:WaitForChild("MatchBackend"))
local MatchArrivalServiceModule = require(Services:WaitForChild("MatchArrivalService"))
local PlayerDataServiceModule = require(Services:WaitForChild("PlayerDataService"))
local ProfileSessionServiceModule = require(Services:WaitForChild("PlayerProfileSessionService"))
local MonetizationServiceModule = require(Services:WaitForChild("MonetizationService"))
local MonetizationCatalog = require(Services:WaitForChild("MonetizationCatalog"))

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
local matchmakingQueueRepository = nil
local playerDataService = nil
local arrivalService = nil
local profileSessionService = nil
local monetizationService = nil

local function cleanup()
	if monetizationService then pcall(function() monetizationService:Destroy() end) end
	if profileSessionService then pcall(function() profileSessionService:Destroy() end) end
	if arrivalService then pcall(function() arrivalService:Destroy() end) end
	if playerDataService then pcall(function() playerDataService:Destroy() end) end
	if backend then pcall(function() backend:Destroy() end) end
	if matchmakingQueueRepository then pcall(function() matchmakingQueueRepository:Destroy() end) end
	if matchRecordRepository then pcall(function() matchRecordRepository:Destroy() end) end
	if runtimeLock.Parent ~= nil then runtimeLock:Destroy() end
end

local ok, startupError = pcall(function()
	matchRecordRepository = MatchRecordRepositoryModule.new({
		DataStoreService = DataStoreService,
	})
	matchmakingQueueRepository = MatchmakingQueueRepositoryModule.new({
		DataStoreService = DataStoreService,
		Config = Config,
		Clock = os.time,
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
		Clock = os.time,
	})
	arrivalService = MatchArrivalServiceModule.new({
		Players = Players,
		Backend = backend,
		QueueRepository = matchmakingQueueRepository,
		MessagingService = MessagingService,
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

	monetizationService = MonetizationServiceModule.new({
		MarketplaceService = MarketplaceService,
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
