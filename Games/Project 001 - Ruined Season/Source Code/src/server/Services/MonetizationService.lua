--!strict
-- RUINED_SEASON | MonetizationService
-- Single ProcessReceipt owner and server-side gamepass ownership checks.

local MonetizationService = {}
MonetizationService.__index = MonetizationService

local function isInteger(value: any): boolean
	return typeof(value) == "number"
		and value == value
		and value ~= math.huge
		and value ~= -math.huge
		and value > 0
		and value % 1 == 0
end

local function validateGrant(grant: any): boolean
	if typeof(grant) ~= "table" then return false end
	local currency = grant.Currency or 0
	local experience = grant.Experience or 0
	if typeof(currency) ~= "number" or currency ~= currency or currency < 0 or currency == math.huge then
		return false
	end
	if typeof(experience) ~= "number" or experience ~= experience or experience < 0 or experience == math.huge then
		return false
	end
	if grant.CosmeticId ~= nil
		and (typeof(grant.CosmeticId) ~= "string" or grant.CosmeticId == "" or #grant.CosmeticId > 64) then
		return false
	end
	return true
end

function MonetizationService.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.MarketplaceService ~= nil, "MarketplaceServiceRequired")
	assert(dependencies.Players ~= nil, "PlayersRequired")
	assert(dependencies.PlayerDataService ~= nil, "PlayerDataServiceRequired")
	assert(dependencies.ProfileSessionService ~= nil, "ProfileSessionServiceRequired")
	assert(typeof(dependencies.ProductCatalog) == "table", "ProductCatalogRequired")
	assert(typeof(dependencies.GamePassCatalog) == "table", "GamePassCatalogRequired")

	local self = setmetatable({}, MonetizationService)
	self._marketplace = dependencies.MarketplaceService
	self._players = dependencies.Players
	self._playerData = dependencies.PlayerDataService
	self._profileSessions = dependencies.ProfileSessionService
	self._profileWaitSeconds = dependencies.ProfileWaitSeconds or 150
	assert(typeof(self._profileWaitSeconds) == "number"
		and self._profileWaitSeconds == self._profileWaitSeconds
		and self._profileWaitSeconds > 0
		and self._profileWaitSeconds < math.huge, "InvalidProfileWaitSeconds")
	self._products = dependencies.ProductCatalog
	self._gamePasses = dependencies.GamePassCatalog
	self._logger = dependencies.Logger
	self._started = false
	self._destroyed = false

	for productId, grant in pairs(self._products) do
		assert(isInteger(productId) and validateGrant(grant), "InvalidProductCatalog")
	end
	for passId, benefit in pairs(self._gamePasses) do
		assert(isInteger(passId) and typeof(benefit) == "table", "InvalidGamePassCatalog")
	end
	return self
end

function MonetizationService:_log(eventName: string, details: any?)
	if typeof(self._logger) == "function" then
		task.defer(function()
			pcall(self._logger, eventName, details)
		end)
	end
end

function MonetizationService:ProcessReceipt(receiptInfo: any)
	if self._destroyed or not self._started then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	if typeof(receiptInfo) ~= "table"
		or not isInteger(receiptInfo.PlayerId)
		or not isInteger(receiptInfo.ProductId)
		or typeof(receiptInfo.PurchaseId) ~= "string"
		or receiptInfo.PurchaseId == "" then
		self:_log("InvalidReceipt")
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	local grant = self._products[receiptInfo.ProductId]
	if grant == nil then
		self:_log("UnknownDeveloperProduct", { ProductId = receiptInfo.ProductId })
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local player = self._players:GetPlayerByUserId(receiptInfo.PlayerId)
	if player == nil then
		-- Roblox retries unacknowledged receipts when the player is available.
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local deadline = os.clock() + self._profileWaitSeconds
	while not self._profileSessions:IsLoaded(player) do
		if self._destroyed or player.Parent ~= self._players or os.clock() >= deadline then
			self:_log("ReceiptWaitingForProfile", { PlayerId = receiptInfo.PlayerId })
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
		task.wait(1)
	end

	local ok, granted, reason = pcall(function()
		return self._playerData:GrantPurchase(
			receiptInfo.PlayerId,
			receiptInfo.PurchaseId,
			receiptInfo.ProductId,
			grant
		)
	end)
	if not ok or granted ~= true then
		self:_log("DeveloperProductGrantPending", {
			ProductId = receiptInfo.ProductId,
			Reason = reason,
		})
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

function MonetizationService:HasGamePass(player: any, passId: number)
	if self._destroyed then return nil, "ServiceUnavailable" end
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= self._players then
		return nil, "InvalidPlayer"
	end
	if not isInteger(passId) or self._gamePasses[passId] == nil then
		return nil, "UnknownGamePass"
	end
	local ok, owns = pcall(function()
		return self._marketplace:UserOwnsGamePassAsync(player.UserId, passId)
	end)
	if not ok then return nil, "OwnershipUnavailable" end
	return owns == true, nil
end

function MonetizationService:GetGamePassBenefit(passId: number)
	local benefit = self._gamePasses[passId]
	if benefit == nil then return nil, "UnknownGamePass" end
	return table.clone(benefit), nil
end

function MonetizationService:Start()
	if self._destroyed then return false, "ServiceUnavailable" end
	if self._started then return false, "AlreadyStarted" end
	if self._marketplace.ProcessReceipt ~= nil then
		return false, "ReceiptProcessorConflict"
	end
	self._receiptCallback = function(receiptInfo)
		return self:ProcessReceipt(receiptInfo)
	end
	self._marketplace.ProcessReceipt = self._receiptCallback
	self._started = true
	return true, nil
end

function MonetizationService:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	self._started = false
	if self._receiptCallback ~= nil
		and self._marketplace.ProcessReceipt == self._receiptCallback then
		self._marketplace.ProcessReceipt = nil
	end
	self._receiptCallback = nil
	return true
end

return MonetizationService
