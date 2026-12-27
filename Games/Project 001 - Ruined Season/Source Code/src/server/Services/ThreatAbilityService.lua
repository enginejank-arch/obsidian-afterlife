--!strict
-- RUINED_SEASON | ThreatAbilityService
-- Server-side ability admission and telegraph lifecycle for embodied hunters.
-- Combat/damage remains delegated to an injected effect owner; no client
-- supplied target, damage, progress or outcome is accepted.

local MapCatalog = require(script.Parent.MapCatalog)
local ThreatAbilityCatalog = require(script.Parent.ThreatAbilityCatalog)

local ThreatAbilityService = {}
ThreatAbilityService.__index = ThreatAbilityService

local TUNING = {
	HF_SCENT_TRACE = { cooldown = 18, recovery = 3, cost = 12, range = 90, effect = "RecentTrailSector" },
	HF_POUNCE = { cooldown = 14, recovery = 2.5, cost = 24, range = 42, effect = "CommittedPounce" },
	HF_ROOT_SNARE = { cooldown = 22, recovery = 1, cost = 18, range = 55, effect = "PlaceRootSnare" },
	HF_ECHO_HOWL = { cooldown = 26, recovery = 2, cost = 20, range = 110, effect = "RecentNoiseSector" },
	HF_SHADOW_STEP = { cooldown = 30, recovery = 2, cost = 28, range = 35, effect = "BoundedReposition" },
	RF_TOLLING_BELL = { cooldown = 20, recovery = 2, cost = 16, range = 100, effect = "BellSectorPulse" },
	RF_MIRROR_LURE = { cooldown = 24, recovery = 1, cost = 18, range = 75, effect = "RegisteredFalseCue" },
	RF_RIDE_REVERSAL = { cooldown = 32, recovery = 2, cost = 22, range = 70, effect = "SingleRouteReversal" },
	RF_SHOWTIME = { cooldown = 15, recovery = 3, cost = 26, range = 38, effect = "CommittedRush" },
	AF_GROUNDING_BLOW = { cooldown = 18, recovery = 3, cost = 22, range = 24, effect = "BoundedGroundImpact" },
	AF_RIPPER_CHARGE = { cooldown = 17, recovery = 3.5, cost = 28, range = 60, effect = "CommittedCharge" },
	AF_FORGE_LOCK = { cooldown = 30, recovery = 1, cost = 20, range = 65, effect = "SingleRouteLock" },
	AF_TEMPERED_HIDE = { cooldown = 34, recovery = 2, cost = 24, range = 0, effect = "TemperedDefense" },
}

local function finite(value: any): boolean
	return typeof(value) == "number" and value == value and value > -math.huge and value < math.huge
end

function ThreatAbilityService.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.Players ~= nil and dependencies.RoleService ~= nil, "RoleDependenciesRequired")
	assert(dependencies.MapLoader ~= nil and dependencies.EffectOwner ~= nil, "EffectOwnerRequired")
	local self = setmetatable({}, ThreatAbilityService)
	self._players = dependencies.Players
	self._roles = dependencies.RoleService
	self._mapLoader = dependencies.MapLoader
	self._isLiveMatch = dependencies.IsLiveMatch
	self._effectOwner = dependencies.EffectOwner
	self._clock = dependencies.Clock or os.clock
	self._energy = {}
	self._cooldowns = {}
	self._active = {}
	self._destroyed = false
	self.AbilityChanged = Instance.new("BindableEvent")
	return self
end

local function controllerOwnsMatch(roleService: any, player: Player, matchId: string): boolean
	local assignments = roleService:GetAssignments(matchId)
	local assignment = assignments and assignments[player.UserId]
	return assignment ~= nil and assignment.Role == "Threat"
end

function ThreatAbilityService:InitializeMatch(matchId: string, mapId: string, controller: Player)
	if self._destroyed or typeof(controller) ~= "Instance" or not controller:IsA("Player")
		or controller.Parent ~= self._players or not controllerOwnsMatch(self._roles, controller, matchId) then return false, "ControllerNotAuthorized" end
	local definition = MapCatalog.Get(mapId)
	if definition == nil or definition.ControllerMode ~= "EmbodiedHunter" then return false, "NotEmbodiedHunterMap" end
	local context, reason = self._mapLoader:GetMapContext(matchId)
	if context == nil then return false, reason end
	if context.MapId ~= mapId or context.ControllerMode ~= "EmbodiedHunter" then return false, "MapContextMismatch" end
	self._energy[matchId] = 100
	self._cooldowns[matchId] = {}
	self._active[matchId] = {}
	return true, nil
end

function ThreatAbilityService:Activate(controller: Player, matchId: string, abilityId: string, targetId: string?)
	if self._destroyed or typeof(controller) ~= "Instance" or not controller:IsA("Player")
		or controller.Parent ~= self._players or not self._roles:IsThreat(controller) then return false, nil, "ControllerNotAuthorized" end
	local context, reason = self._mapLoader:GetMapContext(matchId)
	if context == nil then return false, nil, reason end
	if context.ControllerMode ~= "EmbodiedHunter" then return false, nil, "WrongControllerMode" end
	if self._isLiveMatch(matchId, context.MapVersion) ~= true then return false, nil, "MatchNotLive" end
	local ability = ThreatAbilityCatalog.Get(abilityId)
	local tuning = TUNING[abilityId]
	if ability == nil or tuning == nil or ability.ControllerMode ~= "EmbodiedHunter"
		or ability.ThreatRole ~= context.ThreatRole then return false, nil, "AbilityNotAllowed" end
	if targetId ~= nil and (typeof(targetId) ~= "string" or #targetId > 64) then return false, nil, "InvalidTargetId" end
	local character = controller.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if root == nil or not root:IsA("BasePart") then return false, nil, "ThreatCharacterUnavailable" end
	local now = self._clock()
	local cooldowns = self._cooldowns[matchId]
	local energy = self._energy[matchId]
	if cooldowns == nil or energy == nil then return false, nil, "MatchNotInitialized" end
	if finite(cooldowns[abilityId]) and now < cooldowns[abilityId] then return false, nil, "AbilityOnCooldown" end
	if energy < tuning.cost then return false, nil, "InsufficientEnergy" end

	local effectOk, accepted, effectReason = pcall(function()
		return self._effectOwner:BeginThreatEffect({
			MatchId = matchId, MapId = context.MapId, MapVersion = context.MapVersion,
			ControllerUserId = controller.UserId, ThreatRole = context.ThreatRole,
			AbilityId = abilityId, Effect = tuning.effect, TargetId = targetId,
			Origin = root.Position, MaxRange = tuning.range,
			WarningSeconds = 1.25, RecoverySeconds = tuning.recovery,
			Warning = ability.Warning, Counterplay = ability.Counterplay,
			HardLimit = ability.HardLimit,
		})
	end)
	if not effectOk or accepted ~= true then return false, nil, effectReason or "EffectRejected" end

	self._energy[matchId] = energy - tuning.cost
	cooldowns[abilityId] = now + tuning.cooldown
	local state = { AbilityId = abilityId, StartedAt = now, RecoveryUntil = now + tuning.recovery, ControllerUserId = controller.UserId }
	self._active[matchId][abilityId] = state
	self.AbilityChanged:Fire("Started", matchId, table.clone(state))
	task.delay(tuning.recovery, function()
		if self._active[matchId] == nil or self._active[matchId][abilityId] ~= state then return end
		self._active[matchId][abilityId] = nil
		self.AbilityChanged:Fire("Recovered", matchId, table.clone(state))
	end)
	return true, { Energy = self._energy[matchId], CooldownUntil = cooldowns[abilityId], Ability = table.clone(state) }, nil
end

function ThreatAbilityService:RegenerateEnergy(matchId: string, amount: number)
	if not finite(amount) or amount <= 0 or amount > 10 then return false, "InvalidRegeneration" end
	local energy = self._energy[matchId]
	if energy == nil then return false, "MatchNotInitialized" end
	self._energy[matchId] = math.min(100, energy + amount)
	return true, nil
end

function ThreatAbilityService:ClearMatch(matchId: string)
	self._energy[matchId] = nil
	self._cooldowns[matchId] = nil
	self._active[matchId] = nil
	return true, nil
end

function ThreatAbilityService:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	table.clear(self._energy)
	table.clear(self._cooldowns)
	table.clear(self._active)
	self.AbilityChanged:Destroy()
	return true
end

return ThreatAbilityService
