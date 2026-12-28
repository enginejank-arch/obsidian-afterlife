--!strict
-- RUINED SEASON | ProgressionPolicy
-- Pure cumulative-XP progression curve. Currency/reward values are not defined here.

local Policy = {}
Policy.__index = Policy

local function validFinite(value: any): boolean
	return typeof(value) == "number" and value == value
		and value > 0 and value < math.huge
end

function Policy.new(config: any)
	assert(typeof(config) == "table", "ProgressionConfigRequired")
	assert(typeof(config.Version) == "string" and config.Version ~= "", "ProgressionVersionRequired")
	assert(validFinite(config.BaseExperiencePerLevel), "BaseExperiencePerLevelRequired")
	assert(validFinite(config.GrowthExponent), "GrowthExponentRequired")
	assert(typeof(config.MaximumLevel) == "number" and config.MaximumLevel >= 2
		and config.MaximumLevel % 1 == 0 and config.MaximumLevel <= 1000, "MaximumLevelInvalid")

	local self = setmetatable({
		Version = config.Version,
		_BaseXP = config.BaseExperiencePerLevel,
		_Growth = config.GrowthExponent,
		_MaxLevel = config.MaximumLevel,
		_destroyed = false,
	}, Policy)
	return self
end

function Policy:GetMaximumLevel(): number
	return self._MaxLevel
end

function Policy:GetExperienceForLevel(level: number): number
	if self._destroyed then return 0 end
	if typeof(level) ~= "number" or level ~= level then return 0 end
	local bounded = math.clamp(math.floor(level), 1, self._MaxLevel)
	local total = 0
	for currentLevel = 1, bounded - 1 do
		total += math.ceil(self._BaseXP * (currentLevel ^ self._Growth))
	end
	return total
end

function Policy:GetLevelForExperience(experience: number): number
	if self._destroyed or typeof(experience) ~= "number" or experience ~= experience
		or experience < 0 or experience == math.huge then
		return 1
	end
	local low, high = 1, self._MaxLevel
	while low < high do
		local middle = math.ceil((low + high + 1) / 2)
		if self:GetExperienceForLevel(middle) <= experience then
			low = middle
		else
			high = middle - 1
		end
	end
	return low
end

function Policy:GetProgress(experience: number)
	local level = self:GetLevelForExperience(experience)
	local currentFloor = self:GetExperienceForLevel(level)
	local nextFloor = self:GetExperienceForLevel(math.min(self._MaxLevel, level + 1))
	return {
		Version = self.Version,
		Level = level,
		Experience = math.max(0, experience - currentFloor),
		RequiredExperience = if level >= self._MaxLevel then 0 else nextFloor - currentFloor,
		TotalExperience = experience,
		MaximumLevel = self._MaxLevel,
		AtMaximum = level >= self._MaxLevel,
	}, nil
end

function Policy:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	return true
end

return Policy
