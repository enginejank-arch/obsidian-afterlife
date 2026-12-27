--!strict
-- RUINED_SEASON | MapHazardService
-- Server-owned, bounded Disaster Controller state. It forecasts each event,
-- mutates only tagged hazard-region state, and never directly applies damage,
-- completes objectives, or decides match outcomes.

local MapCatalog = require(script.Parent.MapCatalog)
local ThreatAbilityCatalog = require(script.Parent.ThreatAbilityCatalog)

local MapHazardService = {}
MapHazardService.__index = MapHazardService

local MAX_ACTIVE_HAZARDS = 2

local HAZARD_DEFINITIONS = {
	FV_PRESSURE_FRONT = { duration = 24, cooldown = 36, pressure = 20, attribute = "StormPressure", value = 1 },
	FV_FLASH_FLOOD = { duration = 18, cooldown = 42, pressure = 28, attribute = "FloodLevel", value = 1 },
	FV_GRID_BLACKOUT = { duration = 20, cooldown = 45, pressure = 24, attribute = "GridPower", value = 0 },
	FV_STRUCTURAL_SHOCK = { duration = 8, cooldown = 55, pressure = 32, attribute = "StructuralStress", value = 1 },
	CR_WIND_SHIFT = { duration = 22, cooldown = 34, pressure = 18, attribute = "WindDirection", value = "Shifted" },
	CR_SPOT_FIRE = { duration = 26, cooldown = 48, pressure = 30, attribute = "FireIntensity", value = 1 },
	CR_SMOKE_SURGE = { duration = 16, cooldown = 38, pressure = 22, attribute = "SmokeDensity", value = 1 },
	CR_FALLING_TIMBER = { duration = 7, cooldown = 52, pressure = 30, attribute = "TimberFallState", value = "PendingFall" },
}

local function finiteNumber(value: any): boolean
	return typeof(value) == "number" and value == value and value > -math.huge and value < math.huge
end

local function safeMatchId(value: any): boolean
	return typeof(value) == "string" and #value >= 1 and #value <= 64 and string.match(value, "^[%w%-]+$") ~= nil
end

function MapHazardService.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.Players ~= nil and dependencies.RoleService ~= nil, "RoleDependenciesRequired")
	assert(dependencies.MapLoader ~= nil, "MapLoaderRequired")
	assert(typeof(dependencies.IsLiveMatch) == "function", "LiveMatchValidatorRequired")
	local self = setmetatable({}, MapHazardService)
	self._players = dependencies.Players
	self._roles = dependencies.RoleService
	self._mapLoader = dependencies.MapLoader
	self._isLiveMatch = dependencies.IsLiveMatch
	self._clock = dependencies.Clock or os.clock
	self._pressure = {}
	self._cooldowns = {}
	self._active = {}
	self._destroyed = false
	self.HazardChanged = Instance.new("BindableEvent")
	return self
end

local function controllerOwnsMatch(roleService: any, player: Player, matchId: string): boolean
	local assignments = roleService:GetAssignments(matchId)
	local assignment = assignments and assignments[player.UserId]
	return assignment ~= nil and assignment.Role == "Threat"
end

function MapHazardService:InitializeMatch(matchId: string, mapId: string, controllerUserId: number)
	if self._destroyed or not safeMatchId(matchId) then return false, "InvalidMatch" end
	local definition = MapCatalog.Get(mapId)
	if definition == nil or definition.ControllerMode ~= "EnvironmentController" then return false, "NotDisasterMap" end
	if not finiteNumber(controllerUserId) or controllerUserId <= 0 or controllerUserId % 1 ~= 0 then return false, "InvalidController" end
	local context, reason = self._mapLoader:GetMapContext(matchId)
	if context == nil then return false, reason end
	if context.MapId ~= mapId or context.ControllerMode ~= "EnvironmentController" then return false, "MapContextMismatch" end
	if self._isLiveMatch(matchId, context.MapVersion) ~= true then return false, "MatchNotLive" end
	local player = self._players:GetPlayerByUserId(controllerUserId)
	if player == nil or not controllerOwnsMatch(self._roles, player, matchId) then return false, "ControllerNotAuthorized" end
	self._pressure[matchId] = 100
	self._cooldowns[matchId] = {}
	self._active[matchId] = {}
	return true, nil
end

function MapHazardService:GetControllerSnapshot(matchId: string, player: Player)
	if self._destroyed or typeof(player) ~= "Instance" or not player:IsA("Player")
		or player.Parent ~= self._players or not controllerOwnsMatch(self._roles, player, matchId) then
		return nil, "ControllerNotAuthorized"
	end
	local pressure = self._pressure[matchId]
	if pressure == nil then return nil, "MatchNotInitialized" end
	local context, reason = self._mapLoader:GetMapContext(matchId)
	if context == nil then return nil, reason end
	if context.ControllerMode ~= "EnvironmentController" then return nil, "WrongControllerMode" end
	if self._isLiveMatch(matchId, context.MapVersion) ~= true then return nil, "MatchNotLive" end
	local regions = {}
	if context.HazardRegions then
		for _, region in ipairs(context.HazardRegions:GetChildren()) do
			if region:IsA("BasePart") and region:GetAttribute("HazardEligible") == true then
				table.insert(regions, { RegionId = region.Name, Label = region:GetAttribute("RegionLabel") or region.Name })
			end
		end
	end
	table.sort(regions, function(a, b) return a.RegionId < b.RegionId end)
	return { MapId = context.MapId, MapVersion = context.MapVersion, Pressure = pressure, ActiveHazards = table.clone(self._active[matchId] or {}), EligibleRegions = regions }, nil
end

function MapHazardService:Activate(player: Player, matchId: string, abilityId: string, regionId: string)
	if self._destroyed or not safeMatchId(matchId) then return false, nil, "InvalidMatch" end
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= self._players
		or not controllerOwnsMatch(self._roles, player, matchId) then return false, nil, "ControllerNotAuthorized" end
	local context, contextReason = self._mapLoader:GetMapContext(matchId)
	if context == nil then return false, nil, contextReason end
	if context.ControllerMode ~= "EnvironmentController" then return false, nil, "WrongControllerMode" end
	if self._isLiveMatch(matchId, context.MapVersion) ~= true then return false, nil, "MatchNotLive" end
	local ability = ThreatAbilityCatalog.Get(abilityId)
	local tuning = HAZARD_DEFINITIONS[abilityId]
	if ability == nil or tuning == nil or ability.ControllerMode ~= "EnvironmentController"
		or ability.ThreatRole ~= context.ThreatRole then return false, nil, "AbilityNotAllowed" end
	if typeof(regionId) ~= "string" or #regionId > 64 then return false, nil, "InvalidRegion" end
	local region = context.HazardRegions and context.HazardRegions:FindFirstChild(regionId)
	if region == nil or not region:IsA("BasePart") or region:GetAttribute("HazardEligible") ~= true then
		return false, nil, "RegionNotEligible"
	end
	local pressure = self._pressure[matchId]
	if pressure == nil then return false, nil, "MatchNotInitialized" end
	if pressure < tuning.pressure then return false, nil, "InsufficientPressure" end
	local cooldowns = self._cooldowns[matchId]
	local now = self._clock()
	if finiteNumber(cooldowns[abilityId]) and now < cooldowns[abilityId] then return false, nil, "AbilityOnCooldown" end
	local active = self._active[matchId]
	if active[regionId] ~= nil then return false, nil, "RegionAlreadyHazardous" end
	local activeCount = 0
	for _ in pairs(active) do activeCount += 1 end
	if activeCount >= MAX_ACTIVE_HAZARDS then return false, nil, "ActiveHazardLimit" end
	if context.ProtectedVolumes ~= nil then
		for _, protected in ipairs(context.ProtectedVolumes:GetChildren()) do
			if protected:IsA("BasePart") then
				local exclusionRadius = (region.Size.Magnitude + protected.Size.Magnitude) / 2
				if (region.Position - protected.Position).Magnitude < exclusionRadius then
					return false, nil, "ProtectedVolumeConflict"
				end
			end
		end
	end

	self._pressure[matchId] = pressure - tuning.pressure
	cooldowns[abilityId] = now + tuning.cooldown
	local state = { AbilityId = abilityId, RegionId = regionId, StartsAt = now, ExpiresAt = now + tuning.duration, WarningSeconds = 4 }
	active[regionId] = state
	region:SetAttribute("ActiveHazardId", abilityId)
	region:SetAttribute("HazardWarningUntil", now + state.WarningSeconds)
	region:SetAttribute(tuning.attribute, tuning.value)
	self.HazardChanged:Fire("Forecast", matchId, table.clone(state), ability.Warning, ability.Counterplay)
	task.delay(state.WarningSeconds, function()
		if self._destroyed or self._active[matchId] == nil or self._active[matchId][regionId] ~= state then return end
		state.Resolved = true
		self.HazardChanged:Fire("Active", matchId, table.clone(state), ability.Effect)
	end)
	task.delay(tuning.duration, function()
		if self._active[matchId] == nil or self._active[matchId][regionId] ~= state then return end
		self._active[matchId][regionId] = nil
		region:SetAttribute("ActiveHazardId", nil)
		region:SetAttribute("HazardWarningUntil", nil)
		region:SetAttribute(tuning.attribute, nil)
		self.HazardChanged:Fire("Expired", matchId, table.clone(state))
	end)
	return true, { Pressure = self._pressure[matchId], CooldownUntil = cooldowns[abilityId], Hazard = table.clone(state) }, nil
end

function MapHazardService:RegeneratePressure(matchId: string, amount: number)
	if not finiteNumber(amount) or amount <= 0 or amount > 10 then return false, "InvalidRegeneration" end
	local pressure = self._pressure[matchId]
	if pressure == nil then return false, "MatchNotInitialized" end
	self._pressure[matchId] = math.min(100, pressure + amount)
	return true, nil
end

function MapHazardService:ClearMatch(matchId: string)
	local active = self._active[matchId] or {}
	local context = self._mapLoader:GetMapContext(matchId)
	if context and context.HazardRegions then
		for regionId in pairs(active) do
			local region = context.HazardRegions:FindFirstChild(regionId)
			if region and region:IsA("BasePart") then
				region:SetAttribute("ActiveHazardId", nil)
				region:SetAttribute("HazardWarningUntil", nil)
				for _, key in ipairs({"StormPressure","FloodLevel","GridPower","StructuralStress","WindDirection","FireIntensity","SmokeDensity","TimberFallState"}) do region:SetAttribute(key, nil) end
			end
		end
	end
	self._pressure[matchId] = nil
	self._cooldowns[matchId] = nil
	self._active[matchId] = nil
	return true, nil
end

function MapHazardService:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	local ids = {}
	for matchId in pairs(self._pressure) do table.insert(ids, matchId) end
	for _, matchId in ipairs(ids) do self:ClearMatch(matchId) end
	self.HazardChanged:Destroy()
	return true
end

return MapHazardService
