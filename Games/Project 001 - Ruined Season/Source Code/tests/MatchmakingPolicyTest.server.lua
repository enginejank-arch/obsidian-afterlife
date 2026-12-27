--!strict
-- Ruined Season MatchmakingPolicy executable self-test.
-- Run only through test.project.json; this script is not in production Rojo mappings.

local ServerScriptService = game:GetService("ServerScriptService")
local MatchmakingPolicy = require(ServerScriptService:WaitForChild("RuinedSeasonServices"):WaitForChild("MatchmakingPolicy"))

local Config = {
	MinimumPlayers = 2,
	PreferredPlayers = 12,
	MaximumPlayers = 12,
	MatchmakingFillSeconds = 30,
}

local passed = 0

local function expectEqual(actual: any, expected: any, label: string)
	if actual ~= expected then
		error(string.format("%s: expected %s, got %s", label, tostring(expected), tostring(actual)))
	end
end

local function makeTicket(ticketId: string, partyId: string, enqueuedAt: number, userIds: {number})
	local members = {}
	for index, userId in ipairs(userIds) do
		table.insert(members, { UserId = userId, JoinedAt = enqueuedAt + index })
	end
	return {
		TicketId = ticketId,
		PartyId = partyId,
		PartyRevision = 1,
		EnqueuedAt = enqueuedAt,
		Members = members,
	}
end

local function run(name: string, callback: () -> ())
	local ok, reason = pcall(callback)
	if not ok then error("FAIL " .. name .. ": " .. tostring(reason)) end
	passed += 1
	print("PASS " .. name)
end

run("full 12-player roster launches immediately", function()
	local tickets = {}
	for index = 1, 12 do
		table.insert(tickets, makeTicket("T" .. index, "P" .. index, index, { 1000 + index }))
	end
	local ok, result, reason = MatchmakingPolicy.BuildRoster(tickets, 1, 2, Config)
	expectEqual(ok, true, "valid result")
	expectEqual(reason, nil, "reason")
	expectEqual(result.Launch, true, "launch")
	expectEqual(result.LaunchMode, "Full", "launch mode")
	expectEqual(result.RosterSize, 12, "roster size")
end)

run("underfilled roster waits until the 30-second window expires", function()
	local tickets = {
		makeTicket("T1", "P1", 100, { 101 }),
		makeTicket("T2", "P2", 101, { 102 }),
	}
	local earlyOk, early = MatchmakingPolicy.BuildRoster(tickets, 100, 129, Config)
	expectEqual(earlyOk, true, "early valid")
	expectEqual(early.Launch, false, "early launch")
	expectEqual(early.LaunchMode, "Waiting", "early mode")

	local lateOk, late = MatchmakingPolicy.BuildRoster(tickets, 100, 130, Config)
	expectEqual(lateOk, true, "late valid")
	expectEqual(late.Launch, true, "late launch")
	expectEqual(late.LaunchMode, "Underfilled", "late mode")
	expectEqual(late.RosterSize, 2, "late roster size")
end)

run("party is deferred intact when it cannot fit", function()
	local tickets = {}
	for index = 1, 11 do
		table.insert(tickets, makeTicket("S" .. index, "Solo" .. index, index, { 2000 + index }))
	end
	table.insert(tickets, makeTicket("PAIR", "PartyPair", 12, { 3001, 3002 }))
	local ok, result = MatchmakingPolicy.BuildRoster(tickets, 1, 31, Config)
	expectEqual(ok, true, "valid")
	expectEqual(result.RosterSize, 11, "roster size")
	expectEqual(result.Launch, true, "underfilled launch")
	expectEqual(table.find(result.DeferredTicketIds, "PAIR") ~= nil, true, "whole party deferred")
end)

run("party is included only as a complete unit", function()
	local tickets = {
		makeTicket("PARTY", "Party", 1, { 4001, 4002, 4003 }),
		makeTicket("SOLO", "Solo", 2, { 4004 }),
	}
	local ok, result = MatchmakingPolicy.BuildRoster(tickets, 1, 31, Config)
	expectEqual(ok, true, "valid")
	expectEqual(result.RosterSize, 4, "roster size")
	expectEqual(table.find(result.DeferredTicketIds, "PARTY"), nil, "party selected")
end)

run("oversized party is never split to fill a match", function()
	local members = {}
	for userId = 5001, 5013 do table.insert(members, userId) end
	local tickets = {
		makeTicket("BIG", "BigParty", 1, members),
		makeTicket("A", "SoloA", 2, { 6001 }),
		makeTicket("B", "SoloB", 3, { 6002 }),
	}
	local ok, result = MatchmakingPolicy.BuildRoster(tickets, 1, 31, Config)
	expectEqual(ok, true, "valid")
	expectEqual(result.RosterSize, 2, "roster size")
	expectEqual(table.find(result.DeferredTicketIds, "BIG") ~= nil, true, "big party deferred")
end)

print(string.format("MatchmakingPolicy self-test: %d/5 passed", passed))
