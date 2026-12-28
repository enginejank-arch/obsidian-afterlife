--!strict
-- RUINED SEASON | StableFingerprint
-- Deterministic, non-cryptographic payload fingerprint for idempotency/conflict detection.
-- This is not a signature, secret, or authorization mechanism.

local Fingerprint = {}

local function isFinite(value: number): boolean
	return value == value and value ~= math.huge and value ~= -math.huge
end

local function encode(value: any, ancestors: {[table]: boolean}): string
	local kind = typeof(value)
	if kind == "nil" then return "N" end
	if kind == "boolean" then return if value then "B1" else "B0" end
	if kind == "number" then
		if not isFinite(value) then error("NonFiniteFingerprintNumber") end
		return "D" .. string.format("%.17g", value) .. ";"
	end
	if kind == "string" then return "S" .. tostring(#value) .. ":" .. value end
	if kind ~= "table" then error("UnsupportedFingerprintType:" .. kind) end
	if ancestors[value] then error("CyclicFingerprintValue") end
	ancestors[value] = true
	local keys = {}
	for key in pairs(value) do
		local keyType = typeof(key)
		if keyType ~= "string" and not (keyType == "number" and isFinite(key)) then
			error("InvalidFingerprintKey")
		end
		table.insert(keys, key)
	end
	table.sort(keys, function(a, b)
		local aType, bType = typeof(a), typeof(b)
		if aType ~= bType then return aType < bType end
		return tostring(a) < tostring(b)
	end)
	local parts = { "T", tostring(#keys), ":" }
	for _, key in ipairs(keys) do
		table.insert(parts, encode(key, ancestors))
		table.insert(parts, encode(value[key], ancestors))
	end
	ancestors[value] = nil
	return table.concat(parts) .. "E"
end

local function fnv32(input: string, seed: number): number
	local hash = seed
	for index = 1, #input do
		hash = bit32.bxor(hash, string.byte(input, index))
		-- FNV-1a prime 16777619 = 2^24 + 2^8 + 147; split to retain exact
		-- integer arithmetic in Luau's numeric representation.
		hash = bit32.band(
			bit32.lshift(hash, 24) + bit32.lshift(hash, 8) + hash * 147,
			0xFFFFFFFF
		)
	end
	return hash
end

function Fingerprint.Compute(value: any): string?
	local ok, canonical = pcall(encode, value, {})
	if not ok or typeof(canonical) ~= "string" then return nil end
	local a = fnv32(canonical, 2166136261)
	local b = fnv32(canonical, 2246822519)
	local c = fnv32(canonical, 3266489917)
	local d = fnv32(canonical, 668265263)
	return string.format("%08x%08x%08x%08x", a, b, c, d)
end

return table.freeze(Fingerprint)
