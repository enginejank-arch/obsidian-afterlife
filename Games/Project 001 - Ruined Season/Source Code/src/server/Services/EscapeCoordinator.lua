--!strict
-- RUINED SEASON | EscapeCoordinator
-- Validates each survivor's extraction independently. Team victory occurs only
-- after every admitted survivor has a committed escape record.

local EscapeCoordinator = {}
EscapeCoordinator.__index = EscapeCoordinator

local function finite(value: any): boolean
	return typeof(value) == "number" and value == value
		and value ~= math.huge and value ~= -math.huge
end

function EscapeCoordinator.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.Players ~= nil, "PlayersRequired")
	assert(dependencies.ObjectiveService ~= nil, "ObjectiveServiceRequired")
	assert(dependencies.RoleService ~= nil, "RoleServiceRequired")
	assert(dependencies.MatchService ~= nil, "MatchServiceRequired")
	assert(dependencies.HttpService ~= nil, "HttpServiceRequired")
	local self = setmetatable({}, EscapeCoordinator)
	self._players = dependencies.Players
	self._objectives = dependencies.ObjectiveService
	self._roles = dependencies.RoleService
	self._matches = dependencies.MatchService
	self._http = dependencies.HttpService
	self._clock = dependencies.MonotonicClock or os.clock
	self._matchContexts = {}
	self._destroyed = false
	self.EscapeChanged = Instance.new("BindableEvent")
	return self
end

function EscapeCoordinator:Initialize(matchContext: any, mapData: any)
	if self._destroyed then return false, nil, "ServiceUnavailable" end
	if typeof(matchContext) ~= "table" or typeof(matchContext.MatchId) ~= "string"
		or typeof(mapData) ~= "table" then
		return false, nil, "InvalidEscapeContext"
	end
	if self._matchContexts[matchContext.MatchId] ~= nil then return false, nil, "AlreadyInitialized" end
	local points = mapData.ExtractionPoints
	if typeof(points) ~= "Instance" or not points:IsA("Folder") then
		return false, nil, "ExtractionPointsMissing"
	end
	local markers = {}
	local connections = {}
	local cooldowns = {}
	for _, marker in ipairs(points:GetChildren()) do
		if not marker:IsA("BasePart") then return false, nil, "InvalidExtractionMarker" end
		local markerId = marker:GetAttribute("ExtractionMarkerId")
		local cooldownSeconds = marker:GetAttribute("InteractionCooldownSeconds")
		local prompt = marker:FindFirstChildWhichIsA("ProximityPrompt", true)
		if typeof(markerId) ~= "string" or markerId == "" or #markerId > 64
			or not finite(cooldownSeconds) or cooldownSeconds < 0 or prompt == nil
			or markers[markerId] ~= nil then
			return false, nil, "InvalidExtractionMarkerDefinition"
		end
		markers[markerId] = { Part = marker, Prompt = prompt, CooldownSeconds = cooldownSeconds }
		prompt.RequiresLineOfSight = true
		local connection = prompt.Triggered:Connect(function(player)
			self:AttemptEscape(player, matchContext.MatchId, markerId)
		end)
		table.insert(connections, connection)
	end
	if next(markers) == nil then return false, nil, "NoExtractionMarkers" end
	self._matchContexts[matchContext.MatchId] = {
		Markers = markers,
		Connections = connections,
		Cooldowns = cooldowns,
	}
	return true, { MatchId = matchContext.MatchId, MarkerCount = (function()
		local count = 0
		for _ in pairs(markers) do count += 1 end
		return count
	end)() }, nil
end

function EscapeCoordinator:AttemptEscape(player: any, matchId: string, markerId: string)
	if self._destroyed then return "Unavailable", nil, "ServiceUnavailable" end
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= self._players
		or typeof(matchId) ~= "string" or typeof(markerId) ~= "string" then
		return "Rejected", nil, "InvalidEscapeRequest"
	end
	local context = self._matchContexts[matchId]
	if context == nil then return "Rejected", nil, "EscapeNotInitialized" end
	if self._roles:GetPlayerMatchId(player) ~= matchId or not self._roles:IsSurvivor(player) then
		return "Rejected", nil, "SurvivorRoleRequired"
	end
	local match = self._matches:GetMatchSnapshot()
	if match == nil or match.MatchId ~= matchId
		or (match.Phase ~= "Active" and match.Phase ~= "Escalation" and match.Phase ~= "FinalObjective") then
		return "Rejected", nil, "InvalidMatchPhase"
	end
	local outcome = self._objectives:GetOutcomeSnapshot(matchId)
	if outcome == nil or outcome.ExtractionReady ~= true then return "Rejected", nil, "ExtractionNotReady" end
	local marker = context.Markers[markerId]
	if marker == nil or marker.Part.Parent == nil then return "Rejected", nil, "ExtractionMarkerUnavailable" end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if humanoid == nil or humanoid.Health <= 0 or root == nil or not root:IsA("BasePart") then
		return "Rejected", nil, "CharacterNotReady"
	end
	if (root.Position - marker.Part.Position).Magnitude > marker.Prompt.MaxActivationDistance then
		return "Rejected", nil, "OutsideExtractionRange"
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	local hit = workspace:Raycast(root.Position, marker.Part.Position - root.Position, params)
	if hit ~= nil and hit.Instance ~= marker.Part and not hit.Instance:IsDescendantOf(marker.Part) then
		return "Rejected", nil, "ExtractionLineOfSightBlocked"
	end

	local cooldownKey = tostring(player.UserId) .. ":" .. markerId
	local now = self._clock()
	if now < (context.Cooldowns[cooldownKey] or 0) then return "Rejected", nil, "ExtractionOnCooldown" end
	local operationId = self._http:GenerateGUID(false)
	local status, snapshot, reason = self._objectives:MarkEscaped(matchId, player.UserId, operationId)
	if status ~= "Succeeded" and status ~= "AlreadyApplied" then return status, snapshot, reason end
	context.Cooldowns[cooldownKey] = now + marker.CooldownSeconds
	player:SetAttribute("AfterlifeParticipantState", "Escaped")
	self.EscapeChanged:Fire(matchId, player.UserId, snapshot)
	return status, snapshot, nil
end

function EscapeCoordinator:DestroyMatch(matchId: string)
	local context = self._matchContexts[matchId]
	if context == nil then return true, nil end
	for _, connection in ipairs(context.Connections) do connection:Disconnect() end
	table.clear(context.Cooldowns)
	self._matchContexts[matchId] = nil
	return true, nil
end

function EscapeCoordinator:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	for matchId in pairs(self._matchContexts) do self:DestroyMatch(matchId) end
	self.EscapeChanged:Destroy()
	return true
end

return EscapeCoordinator
