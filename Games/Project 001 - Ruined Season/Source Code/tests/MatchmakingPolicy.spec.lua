--!strict
-- TestEZ specification for MatchmakingPolicy. Tests are authored but require
-- the project's Roblox/TestEZ test runner to execute.

return function()
	local MatchmakingPolicy = require(game:GetService("ServerScriptService"):WaitForChild("RuinedSeasonServices"):WaitForChild("MatchmakingPolicy"))

	local Config = {
		MinimumPlayers = 2,
		PreferredPlayers = 12,
		MaximumPlayers = 12,
		MatchmakingFillSeconds = 30,
	}

	local function ticket(ticketId, partyId, enqueuedAt, userIds)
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

	describe("MatchmakingPolicy", function()
		it("launches a full twelve-player roster immediately", function()
			local tickets = {}
			for index = 1, 12 do
				table.insert(tickets, ticket("T" .. index, "P" .. index, index, { 1000 + index }))
			end
			local ok, result, reason = MatchmakingPolicy.BuildRoster(tickets, 1, 2, Config)
			expect(ok).to.equal(true)
			expect(reason).to.equal(nil)
			expect(result.Launch).to.equal(true)
			expect(result.LaunchMode).to.equal("Full")
			expect(result.RosterSize).to.equal(12)
		end)

		it("waits through the fill window and then permits a valid two-player cohort", function()
			local tickets = {
				ticket("T1", "P1", 100, { 101 }),
				ticket("T2", "P2", 101, { 102 }),
			}
			local earlyOk, early = MatchmakingPolicy.BuildRoster(tickets, 100, 129, Config)
			expect(earlyOk).to.equal(true)
			expect(early.Launch).to.equal(false)
			expect(early.LaunchMode).to.equal("Waiting")

			local lateOk, late = MatchmakingPolicy.BuildRoster(tickets, 100, 130, Config)
			expect(lateOk).to.equal(true)
			expect(late.Launch).to.equal(true)
			expect(late.LaunchMode).to.equal("Underfilled")
			expect(late.RosterSize).to.equal(2)
		end)

		it("never splits a party to fill the final roster slot", function()
			local tickets = {}
			for index = 1, 11 do
				table.insert(tickets, ticket("S" .. index, "Solo" .. index, index, { 2000 + index }))
			end
			table.insert(tickets, ticket("PAIR", "PartyPair", 12, { 3001, 3002 }))
			local ok, result = MatchmakingPolicy.BuildRoster(tickets, 1, 31, Config)
			expect(ok).to.equal(true)
			expect(result.RosterSize).to.equal(11)
			expect(result.Launch).to.equal(true)
			expect(table.find(result.DeferredTicketIds, "PAIR") ~= nil).to.equal(true)
		end)

		it("includes a party only as a complete unit when the full party fits", function()
			local tickets = {
				ticket("PARTY", "Party", 1, { 4001, 4002, 4003 }),
				ticket("SOLO", "Solo", 2, { 4004 }),
			}
			local ok, result = MatchmakingPolicy.BuildRoster(tickets, 1, 31, Config)
			expect(ok).to.equal(true)
			expect(result.RosterSize).to.equal(4)
			expect(table.find(result.DeferredTicketIds, "PARTY") == nil).to.equal(true)
		end)
	end)
end
