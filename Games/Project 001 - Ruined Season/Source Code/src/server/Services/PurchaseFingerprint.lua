--!strict
-- Canonical immutable developer-product grant fingerprint.
-- This is a deterministic payload identity, not a cryptographic signature.

local PurchaseFingerprint = {}

local function isFinite(value: any): boolean
	return typeof(value) == "number"
		and value == value
		and value ~= math.huge
		and value ~= -math.huge
end

function PurchaseFingerprint.Compute(
	httpService: any,
	productId: number,
	productKey: string,
	catalogVersion: number,
	grantDefinitionVersion: number,
	grant: any
): string?
	if httpService == nil
		or typeof(productId) ~= "number" or not isFinite(productId) or productId <= 0 or productId % 1 ~= 0
		or typeof(productKey) ~= "string" or productKey == "" or #productKey > 64
		or typeof(catalogVersion) ~= "number" or not isFinite(catalogVersion) or catalogVersion <= 0 or catalogVersion % 1 ~= 0
		or typeof(grantDefinitionVersion) ~= "number" or not isFinite(grantDefinitionVersion)
		or grantDefinitionVersion <= 0 or grantDefinitionVersion % 1 ~= 0
		or typeof(grant) ~= "table" then
		return nil
	end

	local currency = if grant.Currency == nil then 0 else grant.Currency
	local experience = if grant.Experience == nil then 0 else grant.Experience
	local cosmeticId = if grant.CosmeticId == nil then "" else grant.CosmeticId
	if not isFinite(currency) or currency < 0
		or not isFinite(experience) or experience < 0
		or typeof(cosmeticId) ~= "string" or #cosmeticId > 64 then
		return nil
	end

	local ok, encoded = pcall(function()
		return httpService:JSONEncode({
			"AFTERLIFE_PURCHASE_GRANT",
			1,
			productId,
			productKey,
			catalogVersion,
			grantDefinitionVersion,
			currency,
			experience,
			cosmeticId,
		})
	end)
	if not ok or typeof(encoded) ~= "string" then return nil end
	return encoded
end

return table.freeze(PurchaseFingerprint)
