--!strict
-- Ruined Season | Fail-closed validation for public cosmetic catalog entries.
-- Draft and Approved concepts are permitted to remain incomplete and are never sold.
-- Active listings require a complete, immutable platform entitlement and preview mapping.

local CatalogPublicationValidator = {}

local ALLOWED_STATUSES = table.freeze({
	Draft = true,
	Approved = true,
	Active = true,
	Retired = true,
	RecoveryOnly = true,
})

local VALID_EQUIP_SLOTS = table.freeze({
	SurvivorOutfit = true,
	ThreatAppearance = true,
	LobbyEmote = true,
	ProfileBanner = true,
})

local VALID_THREATS = table.freeze({
	Warden = true,
	Bellman = true,
	Breaker = true,
	Tempest = true,
	Wildfire = true,
})

local function isInteger(value: any): boolean
	return typeof(value) == "number"
		and value == value
		and value > 0
		and value < math.huge
		and value % 1 == 0
end

local function isText(value: any, maximum: number): boolean
	return typeof(value) == "string"
		and value ~= ""
		and #value <= maximum
		and string.match(value, "%S") ~= nil
end

local function fail(reason: string)
	return false, reason
end

function CatalogPublicationValidator.Validate(cosmeticCatalog: any, gamePassCatalog: any)
	if typeof(cosmeticCatalog) ~= "table"
		or typeof(cosmeticCatalog.Items) ~= "table"
		or typeof(cosmeticCatalog.Categories) ~= "table"
		or typeof(cosmeticCatalog.EquipSlots) ~= "table"
		or not isInteger(cosmeticCatalog.Version) then
		return fail("InvalidCosmeticCatalog")
	end
	if typeof(gamePassCatalog) ~= "table" then
		return fail("InvalidGamePassCatalog")
	end

	local categorySet = {}
	for _, category in ipairs(cosmeticCatalog.Categories) do
		if typeof(category) ~= "table"
			or not isText(category.Id, 32)
			or not isText(category.DisplayName, 64)
			or categorySet[category.Id] == true then
			return fail("InvalidCosmeticCategory")
		end
		categorySet[category.Id] = true
	end

	local seenPassIds = {}
	for cosmeticId, definition in pairs(cosmeticCatalog.Items) do
		if not isText(cosmeticId, 64) or typeof(definition) ~= "table" then
			return fail("InvalidCosmeticDefinition")
		end
		if ALLOWED_STATUSES[definition.Status] ~= true then
			return fail("InvalidCosmeticStatus:" .. cosmeticId)
		end

		-- Every equip-capable entry must resolve to a known slot and a compatible role.
		if definition.EquipSlot ~= nil then
			if VALID_EQUIP_SLOTS[definition.EquipSlot] ~= true
				or cosmeticCatalog.EquipSlots[definition.EquipSlot] ~= true
				or typeof(definition.Compatibility) ~= "table" then
				return fail("InvalidCosmeticEquipContract:" .. cosmeticId)
			end
			local compatibility = definition.Compatibility
			if definition.EquipSlot == "SurvivorOutfit" and compatibility.Survivor ~= true then
				return fail("InvalidSurvivorCompatibility:" .. cosmeticId)
			elseif definition.EquipSlot == "ThreatAppearance"
				and (compatibility.Threat ~= true or VALID_THREATS[definition.ThreatId] ~= true) then
				return fail("InvalidThreatCompatibility:" .. cosmeticId)
			elseif definition.EquipSlot == "LobbyEmote" and compatibility.Lobby ~= true then
				return fail("InvalidLobbyCompatibility:" .. cosmeticId)
			elseif definition.EquipSlot == "ProfileBanner" and compatibility.Profile ~= true then
				return fail("InvalidProfileCompatibility:" .. cosmeticId)
			end
		end

		local purchase = definition.Purchase
		if definition.Status == "Active" then
			if not isText(definition.DisplayName, 80)
				or not isText(definition.Description, 500)
				or not isText(definition.Category, 32)
				or categorySet[definition.Category] ~= true
				or definition.EquipSlot == nil then
				return fail("IncompleteActiveListing:" .. cosmeticId)
			end
			if typeof(definition.Preview) ~= "table"
				or not isInteger(definition.Preview.ImageAssetId)
				or not isText(definition.Preview.AltText, 160) then
				return fail("MissingActivePreview:" .. cosmeticId)
			end
			if typeof(purchase) ~= "table"
				or purchase.Type ~= "Pass"
				or not isInteger(purchase.PassId)
				or purchase.PriceSource ~= "MarketplaceService" then
				return fail("InvalidActivePurchaseMapping:" .. cosmeticId)
			end
			local benefit = gamePassCatalog[purchase.PassId]
			if typeof(benefit) ~= "table" or benefit.CosmeticId ~= cosmeticId then
				return fail("UnmappedActiveGamePass:" .. cosmeticId)
			end
			if seenPassIds[purchase.PassId] ~= nil then
				return fail("DuplicateActiveGamePass:" .. tostring(purchase.PassId))
			end
			seenPassIds[purchase.PassId] = cosmeticId
		elseif purchase ~= nil then
			-- A draft or merely approved concept cannot carry a live prompt mapping.
			if definition.Status == "Draft" or definition.Status == "Approved" then
				return fail("UnpublishedCosmeticHasPurchaseMapping:" .. cosmeticId)
			end
		end
	end

	-- Every configured pass benefit must point back to a known cosmetic definition.
	for passId, benefit in pairs(gamePassCatalog) do
		if not isInteger(passId)
			or typeof(benefit) ~= "table"
			or not isText(benefit.CosmeticId, 64) then
			return fail("InvalidGamePassBenefit")
		end
		local definition = cosmeticCatalog.Items[benefit.CosmeticId]
		if typeof(definition) ~= "table"
			or (definition.Status ~= "Active"
				and definition.Status ~= "Retired"
				and definition.Status ~= "RecoveryOnly") then
			return fail("OrphanGamePassBenefit")
		end
		local purchase = definition.Purchase
		if typeof(purchase) ~= "table"
			or purchase.Type ~= "Pass"
			or purchase.PassId ~= passId then
			return fail("GamePassBenefitMappingMismatch")
		end
	end

	return true, nil
end

return table.freeze(CatalogPublicationValidator)
