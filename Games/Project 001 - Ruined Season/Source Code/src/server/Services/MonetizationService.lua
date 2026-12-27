--!strict
-- AFTERLIFE | MonetizationService
-- Single ProcessReceipt owner and server-side gamepass ownership checks.

local MonetizationService = {}
MonetizationService.__index = MonetizationService

local PurchaseFingerprint = require(script.Parent:WaitForChild("PurchaseFingerprint"))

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
	for key in pairs(grant) do
		if key ~= "Currency" and key ~= "Experience" and key ~= "CosmeticId" then
			return false
		end
	end
	local currency = if grant.Currency == nil then 0 else grant.Currency
	local experience = if grant.Experience == nil then 0 else grant.Experience
	if typeof(currency) ~= "number" or currency ~= currency or currency < 0
		or currency == math.huge or currency == -math.huge then
		return false
	end
	if typeof(experience) ~= "number" or experience ~= experience or experience < 0
		or experience == math.huge or experience == -math.huge then
		return false
	end
	if grant.CosmeticId ~= nil
		and (typeof(grant.CosmeticId) ~= "string" or grant.CosmeticId == "" or #grant.CosmeticId > 64) then
		return false
	end
	return true
end

local PRODUCT_STATUSES = table.freeze({
	Draft = true,
	Approved = true,
	Active = true,
	Retired = true,
	RecoveryOnly = true,
})

local RECEIPT_STATUSES = table.freeze({
	Active = true,
	Retired = true,
	RecoveryOnly = true,
})

function MonetizationService.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.MarketplaceService ~= nil, "MarketplaceServiceRequired")
	assert(dependencies.HttpService ~= nil, "HttpServiceRequired")
	assert(dependencies.Players ~= nil, "PlayersRequired")
	assert(dependencies.PlayerDataService ~= nil, "PlayerDataServiceRequired")
	assert(dependencies.ProfileSessionService ~= nil, "ProfileSessionServiceRequired")
	assert(typeof(dependencies.ProductCatalog) == "table", "ProductCatalogRequired")
	assert(typeof(dependencies.GamePassCatalog) == "table", "GamePassCatalogRequired")

	local self = setmetatable({}, MonetizationService)
	self._marketplace = dependencies.MarketplaceService
	self._httpService = dependencies.HttpService
	self._catalogVersion = dependencies.CatalogVersion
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
	assert(isInteger(self._catalogVersion), "InvalidCatalogVersion")
	self._logger = dependencies.Logger
	self._started = false
	self._destroyed = false

	local seenProductKeys = {}
	for productId, definition in pairs(self._products) do
		assert(isInteger(productId)
			and typeof(definition) == "table"
			and typeof(definition.ProductKey) == "string"
			and definition.ProductKey ~= ""
			and #definition.ProductKey <= 64
			and isInteger(definition.CatalogVersion)
			and definition.CatalogVersion <= self._catalogVersion
			and isInteger(definition.GrantDefinitionVersion)
			and PRODUCT_STATUSES[definition.Status] == true
			and validateGrant(definition.Grant), "InvalidProductCatalog")
		assert(seenProductKeys[definition.ProductKey] == nil, "DuplicateProductKey")
		seenProductKeys[definition.ProductKey] = productId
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
		or receiptInfo.PurchaseId == "" or #receiptInfo.PurchaseId > 128 then
		self:_log("InvalidReceipt")
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	local definition = self._products[receiptInfo.ProductId]
	if typeof(definition) ~= "table" or RECEIPT_STATUSES[definition.Status] ~= true then
		self:_log("UnknownDeveloperProduct", { ProductId = receiptInfo.ProductId })
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local grant = definition.Grant
	local payloadFingerprint = PurchaseFingerprint.Compute(
		self._httpService,
		receiptInfo.ProductId,
		definition.ProductKey,
		definition.CatalogVersion,
		definition.GrantDefinitionVersion,
		grant
	)
	if payloadFingerprint == nil then
		self:_log("InvalidDeveloperProductDefinition", { ProductId = receiptInfo.ProductId })
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local receiptMetadata = {
		ProductKey = definition.ProductKey,
		CatalogVersion = definition.CatalogVersion,
		GrantDefinitionVersion = definition.GrantDefinitionVersion,
		PayloadFingerprint = payloadFingerprint,
	}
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
			grant,
			receiptMetadata
		)
	end)
	if not ok or granted ~= true then
		local eventName = reason == "PurchaseIdConflict" and "ReceiptConflict" or "DeveloperProductGrantPending"
		self:_log(eventName, {
			ProductId = receiptInfo.ProductId,
			Reason = reason,
		})
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

function MonetizationService:GetGamePassOwnership(player: any, passId: number)
	if self._destroyed then return nil, "ServiceUnavailable" end
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= self._players then
		return nil, "InvalidPlayer"
	end
	if not isInteger(passId) or self._gamePasses[passId] == nil then
		return nil, "UnknownGamePass"
	end
	-- UserOwnsGamePassAsync also returns true during a free trial. This method
	-- separates permanent ownership from temporary access so trials can never
	-- become durable cosmetic entitlements.
	local ok, ownership = pcall(function()
		return self._marketplace:GetPassOwnershipAsync(player, passId)
	end)
	if not ok or typeof(ownership) ~= "table" then
		return nil, "OwnershipUnavailable"
	end
	return {
		Owned = ownership.Owned == true,
		Active = ownership.Active == true,
	}, nil
end

function MonetizationService:HasGamePass(player: any, passId: number)
	local ownership, reason = self:GetGamePassOwnership(player, passId)
	if ownership == nil then return nil, reason end
	-- Backward-compatible method now means permanent ownership only.
	return ownership.Owned == true, nil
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
