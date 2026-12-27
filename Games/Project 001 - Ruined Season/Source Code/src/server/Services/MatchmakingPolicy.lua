--!strict
-- RUINED_SEASON | MatchmakingPolicy
-- Pure server-side roster packing rules. This module does not own queue state,
-- party membership, role fairness, reservations, or transfers.

local MatchmakingPolicy = {}

local function isInteger(value: any): boolean
	return typeof(value) == "number"
		and value == value
		and value ~= math.huge
		and value ~= -math.huge
		and value % 1 == 0
end

local function isFiniteNumber(value: any): boolean
	return typeof(value) == "number"
		and value == value
		and value ~= math.huge
		and value ~= -math.huge
end

local function copyAndValidateTicket(ticket: any)
	if typeof(ticket) ~= "table"
		or typeof(ticket.TicketId) ~= "string" or ticket.TicketId == "" or #ticket.TicketId > 96
		or typeof(ticket.PartyId) ~= "string" or ticket.PartyId == "" or #ticket.PartyId > 96
		or not isInteger(ticket.PartyRevision) or ticket.PartyRevision < 1
		or not isFiniteNumber(ticket.EnqueuedAt) or ticket.EnqueuedAt <= 0
		or typeof(ticket.Members) ~= "table" then
		return nil, "InvalidQueueTicket"
	end

	local members = {}
	local seen = {}
	for _, member in ipairs(ticket.Members) do
		if typeof(member) ~= "table"
			or not isInteger(member.UserId) or member.UserId <= 0
			or not isInteger(member.JoinedAt) or member.JoinedAt <= 0
			or seen[member.UserId] then
			return nil, "InvalidQueueParty"
		end
		seen[member.UserId] = true
		table.insert(members, {
			UserId = member.UserId,
			JoinedAt = member.JoinedAt,
		})
	end
	if #members < 1 or #members > 24 then return nil, "InvalidQueuePartySize" end

	return {
		TicketId = ticket.TicketId,
		PartyId = ticket.PartyId,
		PartyRevision = ticket.PartyRevision,
		EnqueuedAt = ticket.EnqueuedAt,
		Members = members,
	}, nil
end

-- Deterministic first-fit packing preserves FIFO priority while allowing a
-- complete later party to fill space left by an earlier party that cannot fit.
-- A party is always selected in full or not selected at all.
function MatchmakingPolicy.BuildRoster(tickets: {any}, queueStartedAt: number, now: number, config: any)
	if typeof(tickets) ~= "table" or not isFiniteNumber(queueStartedAt)
		or not isFiniteNumber(now) or now < queueStartedAt
		or typeof(config) ~= "table"
		or config.MinimumPlayers ~= 2
		or config.MaximumPlayers ~= 12
		or config.PreferredPlayers ~= 12
		or config.MatchmakingFillSeconds ~= 30 then
		return false, nil, "InvalidMatchmakingInput"
	end

	local normalized = {}
	local seenTicketIds = {}
	for _, ticket in ipairs(tickets) do
		local copy, reason = copyAndValidateTicket(ticket)
		if copy == nil then return false, nil, reason end
		if seenTicketIds[copy.TicketId] then return false, nil, "DuplicateQueueTicket" end
		seenTicketIds[copy.TicketId] = true
		table.insert(normalized, copy)
	end

	table.sort(normalized, function(a, b)
		if a.EnqueuedAt == b.EnqueuedAt then return a.TicketId < b.TicketId end
		return a.EnqueuedAt < b.EnqueuedAt
	end)

	local selectedTickets = {}
	local roster = {}
	local seenUsers = {}
	for _, ticket in ipairs(normalized) do
		local partySize = #ticket.Members
		if #roster + partySize <= config.MaximumPlayers then
			local partyIsUnique = true
			for _, member in ipairs(ticket.Members) do
				if seenUsers[member.UserId] then
					partyIsUnique = false
					break
				end
			end
			if partyIsUnique then
				table.insert(selectedTickets, {
					TicketId = ticket.TicketId,
					PartyId = ticket.PartyId,
					PartyRevision = ticket.PartyRevision,
				})
				for _, member in ipairs(ticket.Members) do
					seenUsers[member.UserId] = true
					table.insert(roster, {
						UserId = member.UserId,
						JoinedAt = member.JoinedAt,
						PartyId = ticket.PartyId,
						TicketId = ticket.TicketId,
					})
				end
			end
		end
		if #roster == config.MaximumPlayers then break end
	end

	for index, entry in ipairs(roster) do entry.JoinOrder = index end

	local elapsed = now - queueStartedAt
	local windowExpired = elapsed >= config.MatchmakingFillSeconds
	local full = #roster == config.MaximumPlayers
	local launch = full or (windowExpired and #roster >= config.MinimumPlayers)
	local result = {
		SelectedTickets = selectedTickets,
		Roster = roster,
		RosterUserIds = {},
		RosterSize = #roster,
		QueueElapsedSeconds = elapsed,
		WindowExpired = windowExpired,
		Launch = launch,
		LaunchMode = if full then "Full" elseif launch then "Underfilled" else "Waiting",
		DeferredTicketIds = {},
	}
	local selected = {}
	for _, ticket in ipairs(selectedTickets) do selected[ticket.TicketId] = true end
	for _, ticket in ipairs(normalized) do
		if not selected[ticket.TicketId] then
			table.insert(result.DeferredTicketIds, ticket.TicketId)
		end
	end
	for _, entry in ipairs(roster) do table.insert(result.RosterUserIds, entry.UserId) end

	if launch then
		return true, result, nil
	end
	if windowExpired and #roster < config.MinimumPlayers then
		result.LaunchMode = "InsufficientPlayers"
		return true, result, "InsufficientPlayers"
	end
	return true, result, nil
end

return table.freeze(MatchmakingPolicy)
