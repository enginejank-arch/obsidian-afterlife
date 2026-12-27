--!strict
-- RUINED_SEASON | ThreatCharacterService
-- Spawns an authored embodied monster rig for the one Threat Controller.
-- Disaster Controllers never receive a physical threat character.
-- Rigs must be approved, server-owned Models under ServerStorage.

local MapCatalog = require(script.Parent.MapCatalog)
local ThreatRigFactory = require(script.Parent.ThreatRigFactory)

local ThreatCharacterService = {}
ThreatCharacterService.__index = ThreatCharacterService

local function controllerOwnsMatch(roleService: any, player: Player, matchId: string): boolean
	local assignments = roleService:GetAssignments(matchId)
	local assignment = assignments and assignments[player.UserId]
	return assignment ~= nil and assignment.Role == "Threat"
end

local function validRig(model: Instance): boolean
	if not model:IsA("Model") then return false end
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local root = model:FindFirstChild("HumanoidRootPart")
	return humanoid ~= nil and root ~= nil and root:IsA("BasePart")
end

function ThreatCharacterService.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.Players ~= nil and dependencies.ServerStorage ~= nil, "WorldDependenciesRequired")
	assert(dependencies.Workspace ~= nil and dependencies.RoleService ~= nil, "RoleDependenciesRequired")
	assert(dependencies.MapLoader ~= nil, "MapLoaderRequired")
	assert(typeof(dependencies.IsLiveMatch) == "function", "LiveMatchValidatorRequired")
	local self = setmetatable({}, ThreatCharacterService)
	self._players = dependencies.Players
	self._serverStorage = dependencies.ServerStorage
	self._workspace = dependencies.Workspace
	self._roles = dependencies.RoleService
	self._mapLoader = dependencies.MapLoader
	self._isLiveMatch = dependencies.IsLiveMatch
	self._rigFolderName = dependencies.RigFolderName or "RuinedSeasonThreats"
	self._characters = {}
	self._destroyed = false
	return self
end

function ThreatCharacterService:SpawnForMatch(matchId: string, controller: Player)
	if self._destroyed then return false, nil, "ServiceUnavailable" end
	if typeof(matchId) ~= "string" or #matchId < 1 or #matchId > 64
		or string.match(matchId, "^[%w%-]+$") == nil then return false, nil, "InvalidMatchId" end
	if typeof(controller) ~= "Instance" or not controller:IsA("Player")
		or controller.Parent ~= self._players
		or not controllerOwnsMatch(self._roles, controller, matchId) then
		return false, nil, "ControllerNotAuthorized"
	end
	if self._characters[matchId] ~= nil then return false, nil, "ThreatAlreadySpawned" end
	local context, contextReason = self._mapLoader:GetMapContext(matchId)
	if context == nil then return false, nil, contextReason end
	local definition = MapCatalog.Get(context.MapId)
	if definition == nil or definition.ControllerMode ~= "EmbodiedHunter"
		or context.ControllerMode ~= "EmbodiedHunter" then
		return false, nil, "PhysicalThreatNotRequired"
	end
	if self._isLiveMatch(matchId, context.MapVersion) ~= true then return false, nil, "MatchNotLive" end
	if context.ThreatSpawn == nil or not context.ThreatSpawn:IsA("BasePart") then
		return false, nil, "ThreatSpawnMarkerMissing"
	end

	local rigFolder = self._serverStorage:FindFirstChild(self._rigFolderName)
	if rigFolder == nil then
		local built, buildReason = ThreatRigFactory.EnsureTemplates(self._serverStorage, self._rigFolderName)
		if not built then return false, nil, buildReason or "ThreatRigFolderMissing" end
		rigFolder = self._serverStorage:FindFirstChild(self._rigFolderName)
	end
	if rigFolder == nil or not rigFolder:IsA("Folder") then return false, nil, "ThreatRigFolderMissing" end
	local template = rigFolder:FindFirstChild(context.ThreatRole)
	if template == nil or not validRig(template) then return false, nil, "ThreatRigTemplateMissing" end

	local character = template:Clone()
	if not validRig(character) then character:Destroy() return false, nil, "InvalidThreatRig" end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	if humanoid == nil or root == nil or not root:IsA("BasePart") then
		character:Destroy()
		return false, nil, "InvalidThreatRig"
	end
	character.Name = "RUINED_SEASON_THREAT_" .. context.ThreatRole .. "_" .. tostring(controller.UserId)
	character:SetAttribute("MatchId", matchId)
	character:SetAttribute("MapId", context.MapId)
	character:SetAttribute("MapVersion", context.MapVersion)
	character:SetAttribute("ThreatRole", context.ThreatRole)
	character:SetAttribute("ControllerUserId", controller.UserId)
	character:SetAttribute("ServerAuthoritativeThreat", true)
	humanoid.DisplayName = context.ThreatRole
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	character.PrimaryPart = root
	for _, descendant in ipairs(character:GetDescendants()) do
		if descendant:IsA("BasePart") then
			descendant.Anchored = false
			descendant:SetAttribute("ThreatRigPart", true)
		end
	end
	character:PivotTo(context.ThreatSpawn.CFrame * CFrame.new(0, 4, 0))
	character.Parent = self._workspace
	for _, descendant in ipairs(character:GetDescendants()) do
		if descendant:IsA("BasePart") and not descendant.Anchored then
			pcall(function() descendant:SetNetworkOwner(nil) end)
		end
	end
	controller.Character = character
	self._characters[matchId] = { Model = character, ControllerUserId = controller.UserId, MapVersion = context.MapVersion }
	return true, character, nil
end

function ThreatCharacterService:GetCharacter(matchId: string)
	local entry = self._characters[matchId]
	if entry == nil then return nil, "ThreatNotSpawned" end
	if entry.Model.Parent == nil then return nil, "ThreatCharacterRemoved" end
	return entry.Model, nil
end

function ThreatCharacterService:DespawnForMatch(matchId: string)
	local entry = self._characters[matchId]
	self._characters[matchId] = nil
	if entry == nil then return true, nil end
	local controller = self._players:GetPlayerByUserId(entry.ControllerUserId)
	if controller ~= nil and controller.Character == entry.Model then
		controller.Character = nil
	end
	if entry.Model.Parent ~= nil then entry.Model:Destroy() end
	return true, nil
end

function ThreatCharacterService:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	local matchIds = {}
	for matchId in pairs(self._characters) do table.insert(matchIds, matchId) end
	for _, matchId in ipairs(matchIds) do self:DespawnForMatch(matchId) end
	return true
end

return ThreatCharacterService
