--!strict
-- RUINED SEASON | MatchServiceRecordProvider
-- Adapts the live MatchService's retained admission record to the one-argument
-- MatchFinalizationContextProvider contract. No client data participates.

local Adapter = {}
Adapter.__index = Adapter

function Adapter.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.MatchService ~= nil
		and typeof(dependencies.MatchService.GetFinalizationMatchRecord) == "function",
		"MatchServiceFinalizationRecordRequired")
	local self = setmetatable({
		_matchService = dependencies.MatchService,
		_destroyed = false,
	}, Adapter)
	return self
end

function Adapter:GetMatchRecord(matchId: string)
	if self._destroyed then return nil, "ServiceUnavailable" end
	if typeof(matchId) ~= "string" or matchId == "" then return nil, "InvalidMatchId" end
	local record, reason = self._matchService:GetFinalizationMatchRecord()
	if typeof(record) ~= "table" or record.MatchId ~= matchId then
		return nil, reason or "FinalizationMatchIdentityMismatch"
	end
	return record, nil
end

function Adapter:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	self._matchService = nil
	return true
end

return Adapter
