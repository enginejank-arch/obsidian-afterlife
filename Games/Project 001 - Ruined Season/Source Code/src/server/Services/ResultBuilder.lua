--!strict
-- RUINED SEASON | Immutable result candidate builder.
-- The terminal runtime supplies the approved result schema and policy facts; this
-- module validates/copies them and never invents outcomes, rewards or revisions.

local Builder = {}

local function isFinite(value: any): boolean
	return typeof(value) == "number" and value == value
		and value ~= math.huge and value ~= -math.huge
end

local function cloneSerializable(value: any, ancestors: {[table]: boolean}): any
	local valueType = typeof(value)
	if valueType == "nil" or valueType == "string" or valueType == "boolean" then return value end
	if valueType == "number" then
		if not isFinite(value) then error("NonFiniteResultNumber") end
		return value
	end
	if valueType ~= "table" then error("UnsupportedResultValue:" .. valueType) end
	if ancestors[value] then error("CyclicResultSnapshot") end
	ancestors[value] = true
	local output = {}
	for key, child in pairs(value) do
		local keyType = typeof(key)
		if keyType ~= "string" and not (keyType == "number" and isFinite(key) and key >= 1 and key % 1 == 0) then
			error("InvalidResultTableKey")
		end
		output[key] = cloneSerializable(child, ancestors)
	end
	ancestors[value] = nil
	return table.freeze(output)
end

function Builder.BuildCandidate(matchRecord: any, outcome: string, terminalSnapshot: any)
	if typeof(matchRecord) ~= "table" or typeof(matchRecord.MatchId) ~= "string" or matchRecord.MatchId == ""
		or typeof(outcome) ~= "string" or outcome == ""
		or typeof(terminalSnapshot) ~= "table" or typeof(terminalSnapshot.Result) ~= "table" then
		error("AuthoritativeTerminalResultRequired")
	end
	local candidate = cloneSerializable(terminalSnapshot.Result, {})
	if candidate.MatchId ~= matchRecord.MatchId then error("ResultMatchIdentityMismatch") end
	if candidate.Outcome ~= outcome then error("ResultOutcomeMismatch") end
	return candidate
end

return table.freeze(Builder)
