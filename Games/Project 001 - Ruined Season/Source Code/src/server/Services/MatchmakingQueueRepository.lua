--!strict
-- RUINED_SEASON | MatchmakingQueueRepository
-- Durable, single-shard queue authority. DataStore is authoritative; MessagingService
-- and MemoryStore may be used only as wake-up/acceleration layers by the worker.
-- All queue mutations, worker fencing, frozen reservations and dispatch outbox
-- transitions are serialized through one UpdateAsync key per QueueKey.

local MatchmakingPolicy = if script ~= nil then require(script.Parent.MatchmakingPolicy) else require("./MatchmakingPolicy")

local Repository = {}
Repository.__index = Repository

local MAX_TICKETS = 128
local MAX_RESERVATIONS = 32
local MAX_OUTBOX = 64
local MAX_PARTY_MEMBERS = 24

local function isInteger(value: any): boolean
	return typeof(value) == "number" and value == value and value ~= math.huge
		and value ~= -math.huge and value % 1 == 0
end

local function isFinite(value: any): boolean
	return typeof(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function validId(value: any, maximum: number): boolean
	return typeof(value) == "string" and #value > 0 and #value <= maximum
		and string.match(value, "^[%w_%-]+$") ~= nil
end

local function copyMembers(members: any)
	local result = {}
	local seen = {}
	if typeof(members) ~= "table" then return nil end
	for _, member in ipairs(members) do
		if typeof(member) ~= "table" or not isInteger(member.UserId) or member.UserId <= 0
			or not isInteger(member.JoinedAt) or member.JoinedAt <= 0 or seen[member.UserId] then
			return nil
		end
		seen[member.UserId] = true
		table.insert(result, { UserId = member.UserId, JoinedAt = member.JoinedAt })
	end
	if #result < 1 or #result > MAX_PARTY_MEMBERS then return nil end
	table.sort(result, function(a, b) if a.JoinedAt == b.JoinedAt then return a.UserId < b.UserId end return a.JoinedAt < b.JoinedAt end)
	return result
end

local function emptyState(now: number)
	return {
		SchemaVersion = 1,
		Revision = 0,
		CohortStartedAt = now,
		Tickets = {},
		Reservations = {},
		DispatchOutbox = {},
		WorkerLease = { OwnerId = "", Fence = 0, LeaseUntil = 0 },
		UpdatedAt = now,
	}
end

local function cloneState(state: any)
	local copy = table.clone(state)
	copy.Tickets = {}
	for _, ticket in ipairs(state.Tickets or {}) do
		local ticketCopy = table.clone(ticket)
		ticketCopy.Members = {}
		for _, member in ipairs(ticket.Members or {}) do table.insert(ticketCopy.Members, table.clone(member)) end
		table.insert(copy.Tickets, ticketCopy)
	end
	copy.Reservations = {}
	for id, reservation in pairs(state.Reservations or {}) do
		local reservationCopy = table.clone(reservation)
		reservationCopy.Roster = {}
		for _, member in ipairs(reservation.Roster or {}) do table.insert(reservationCopy.Roster, table.clone(member)) end
		reservationCopy.SelectedTicketIds = table.clone(reservation.SelectedTicketIds or {})
		reservationCopy.Arrivals = table.clone(reservation.Arrivals or {})
		reservationCopy.SelectedTickets = {}
		for _, ticket in ipairs(reservation.SelectedTickets or {}) do
			local ticketCopy = table.clone(ticket)
			ticketCopy.Members = {}
			for _, member in ipairs(ticket.Members or {}) do table.insert(ticketCopy.Members, table.clone(member)) end
			table.insert(reservationCopy.SelectedTickets, ticketCopy)
		end
		copy.Reservations[id] = reservationCopy
	end
	copy.DispatchOutbox = {}
	for _, item in ipairs(state.DispatchOutbox or {}) do table.insert(copy.DispatchOutbox, table.clone(item)) end
	copy.WorkerLease = table.clone(state.WorkerLease or {})
	return copy
end

local function queueKey(queueId: string): string
	return "Q_" .. queueId
end

function Repository.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.DataStoreService ~= nil, "DataStoreServiceRequired")
	assert(typeof(dependencies.Config) == "table", "ConfigRequired")
	local self = setmetatable({}, Repository)
	self._store = dependencies.DataStoreService:GetDataStore("RUINED_SEASON_GlobalMatchmaking_v1")
	self._clock = dependencies.Clock or os.time
	self._config = dependencies.Config
	self._destroyed = false
	assert(typeof(self._clock) == "function", "InvalidClock")
	return self
end

function Repository:_update(queueId: string, transform: (any) -> any)
	if self._destroyed then return nil, "RepositoryUnavailable" end
	if not validId(queueId, 48) then return nil, "InvalidQueueId" end
	local now = self._clock()
	local ok, result = pcall(function()
		return self._store:UpdateAsync(queueKey(queueId), function(previous)
			local state = if typeof(previous) == "table" then previous else emptyState(now)
			return transform(state, now)
		end)
	end)
	if not ok then return nil, "PersistencePending" end
	if typeof(result) ~= "table" then return nil, "MalformedQueueState" end
	return result, nil
end

function Repository:Read(queueId: string)
	if self._destroyed then return nil, "RepositoryUnavailable" end
	if not validId(queueId, 48) then return nil, "InvalidQueueId" end
	local ok, result = pcall(function() return self._store:GetAsync(queueKey(queueId)) end)
	if not ok then return nil, "PersistencePending" end
	if result == nil then return emptyState(self._clock()), nil end
	if typeof(result) ~= "table" or result.SchemaVersion ~= 1
		or typeof(result.Tickets) ~= "table" or typeof(result.Reservations) ~= "table"
		or typeof(result.DispatchOutbox) ~= "table" or typeof(result.WorkerLease) ~= "table" then
		return nil, "MalformedQueueState"
	end
	return result, nil
end

function Repository:EnqueueParty(queueId: string, ticket: any)
	if typeof(ticket) ~= "table" or not validId(ticket.TicketId, 96)
		or not validId(ticket.PartyId, 96) or not validId(ticket.SourceServerId, 96) or not isInteger(ticket.PartyRevision)
		or ticket.PartyRevision < 1 or (ticket.StartToken ~= nil and (typeof(ticket.StartToken) ~= "string" or #ticket.StartToken < 16 or #ticket.StartToken > 128)) then
		return false, nil, "InvalidQueueTicket"
	end
	local members = copyMembers(ticket.Members)
	if members == nil then return false, nil, "InvalidPartyRoster" end
	local now = self._clock()
	local proposed = {
		TicketId = ticket.TicketId,
		PartyId = ticket.PartyId,
		SourceServerId = ticket.SourceServerId,
		PartyRevision = ticket.PartyRevision,
		StartToken = ticket.StartToken,
		EnqueuedAt = now,
		Members = members,
		State = "Queued",
	}
	local allowed = false
	local alreadyReservedId = nil
	local result, reason = self:_update(queueId, function(previous, timestamp)
		allowed = false
		alreadyReservedId = nil
		local state = cloneState(previous)
		for _, existing in ipairs(state.Tickets) do
			if existing.TicketId == proposed.TicketId then
				local sameMembers = #existing.Members == #proposed.Members
				if sameMembers then
					for index, member in ipairs(existing.Members) do
						if member.UserId ~= proposed.Members[index].UserId or member.JoinedAt ~= proposed.Members[index].JoinedAt then
							sameMembers = false
							break
						end
					end
				end
				allowed = existing.PartyId == proposed.PartyId
					and existing.PartyRevision == proposed.PartyRevision
					and existing.SourceServerId == proposed.SourceServerId
					and existing.StartToken == proposed.StartToken
					and sameMembers
				return state
			end
		end
		for reservationId, reservation in pairs(state.Reservations) do
			for _, savedTicket in ipairs(reservation.SelectedTickets or {}) do
				if savedTicket.TicketId == proposed.TicketId then
					local sameMembers = #savedTicket.Members == #proposed.Members
					if sameMembers then
						for index, member in ipairs(savedTicket.Members) do
							if member.UserId ~= proposed.Members[index].UserId or member.JoinedAt ~= proposed.Members[index].JoinedAt then
								sameMembers = false
								break
							end
						end
					end
					allowed = reservation.State ~= "Released" and reservation.State ~= "Completed"
						and savedTicket.PartyId == proposed.PartyId
						and savedTicket.PartyRevision == proposed.PartyRevision
						and savedTicket.SourceServerId == proposed.SourceServerId
						and savedTicket.StartToken == proposed.StartToken
						and sameMembers
					if allowed then alreadyReservedId = reservationId end
					return state
				end
			end
		end
		local memberSet = {}
		for _, existing in ipairs(state.Tickets) do
			if existing.State == "Queued" then
				for _, member in ipairs(existing.Members) do memberSet[member.UserId] = true end
			end
		end
		for _, reservation in pairs(state.Reservations) do
			if reservation.State ~= "Released" and reservation.State ~= "Completed" then
				for _, member in ipairs(reservation.Roster) do memberSet[member.UserId] = true end
			end
		end
		for _, member in ipairs(members) do
			if memberSet[member.UserId] then return state end
		end
		if #state.Tickets >= MAX_TICKETS then return state end
		if #state.Tickets == 0 then state.CohortStartedAt = timestamp end
		table.insert(state.Tickets, proposed)
		state.Revision += 1
		state.UpdatedAt = timestamp
		allowed = true
		return state
	end)
	if result == nil then return false, nil, reason end
	if not allowed then
		for _, existing in ipairs(result.Tickets) do
			if existing.TicketId == proposed.TicketId then
				return false, nil, "TicketIdentityConflict"
			end
		end
		return false, nil, "PlayerAlreadyQueuedOrCapacityReached"
	end
	if alreadyReservedId ~= nil then
		return true, { TicketId = proposed.TicketId, State = "Reserved", ReservationId = alreadyReservedId }, nil
	end
	return true, proposed, nil
end

function Repository:CancelTicket(queueId: string, ticketId: string)
	if not validId(ticketId, 96) then return false, "InvalidTicketId" end
	local removed = false
	local result, reason = self:_update(queueId, function(previous, now)
		removed = false
		local state = cloneState(previous)
		for index, ticket in ipairs(state.Tickets) do
			if ticket.TicketId == ticketId and ticket.State == "Queued" then
				table.remove(state.Tickets, index)
				removed = true
				state.Revision += 1
				state.UpdatedAt = now
				break
			end
		end
		return state
	end)
	if result == nil then return false, reason end
	return removed, if removed then nil else "TicketNotQueued"
end

function Repository:AcquireWorkerLease(queueId: string, workerId: string, leaseSeconds: number)
	if not validId(workerId, 96) or not isInteger(leaseSeconds) or leaseSeconds < 10 then
		return false, nil, "InvalidWorkerLease"
	end
	local acquired = false
	local lease = nil
	local result, reason = self:_update(queueId, function(previous, now)
		acquired = false
		local state = cloneState(previous)
		local current = state.WorkerLease
		if current.OwnerId ~= workerId and current.LeaseUntil > now then return state end
		local fence = current.Fence or 0
		if current.OwnerId ~= workerId or current.LeaseUntil <= now then fence += 1 end
		lease = { OwnerId = workerId, Fence = fence, LeaseUntil = now + leaseSeconds }
		state.WorkerLease = lease
		state.Revision += 1
		state.UpdatedAt = now
		acquired = true
		return state
	end)
	if result == nil then return false, nil, reason end
	if not acquired then return false, result.WorkerLease, "LeaseHeld" end
	return true, lease, nil
end

function Repository:RenewWorkerLease(queueId: string, workerId: string, fence: number, leaseSeconds: number)
	local renewed = false
	local result, reason = self:_update(queueId, function(previous, now)
		renewed = false
		local state = cloneState(previous)
		local lease = state.WorkerLease
		if lease.OwnerId ~= workerId or lease.Fence ~= fence or lease.LeaseUntil <= now then return state end
		lease.LeaseUntil = now + leaseSeconds
		state.WorkerLease = lease
		state.Revision += 1
		state.UpdatedAt = now
		renewed = true
		return state
	end)
	if result == nil then return false, reason end
	return renewed, if renewed then nil else "FenceRejected"
end

function Repository:CommitReservation(queueId: string, workerId: string, fence: number, reservation: any)
	if typeof(reservation) ~= "table" or not validId(reservation.ReservationId, 96)
		or not validId(reservation.MatchId, 96) or not validId(reservation.MapId, 64)
		or typeof(reservation.SelectedTicketIds) ~= "table"
		or typeof(reservation.Roster) ~= "table"
		or typeof(reservation.RoleAssignments) ~= "table" then
		return false, nil, "InvalidReservation"
	end
	local committed = false
	local saved = nil
	local result, reason = self:_update(queueId, function(previous, now)
		committed = false
		saved = nil
		local state = cloneState(previous)
		local lease = state.WorkerLease
		if lease.OwnerId ~= workerId or lease.Fence ~= fence or lease.LeaseUntil <= now then return state end
		local existing = state.Reservations[reservation.ReservationId]
		if existing ~= nil then
			saved = existing
			committed = existing.MatchId == reservation.MatchId
			return state
		end
		if #state.Reservations >= MAX_RESERVATIONS or #state.DispatchOutbox + #reservation.SelectedTicketIds > MAX_OUTBOX then return state end
		local ticketLookup = {}
		for _, ticket in ipairs(state.Tickets) do ticketLookup[ticket.TicketId] = ticket end
		local selectedTickets = {}
		local selectedIdSet = {}
		for _, ticketId in ipairs(reservation.SelectedTicketIds) do
			if selectedIdSet[ticketId] then return state end
			selectedIdSet[ticketId] = true
			local ticket = ticketLookup[ticketId]
			if ticket == nil or ticket.State ~= "Queued" then return state end
			table.insert(selectedTickets, ticket)
		end
		local packedOk, packed, packedReason = MatchmakingPolicy.BuildRoster(
			state.Tickets,
			state.CohortStartedAt,
			now,
			self._config
		)
		if not packedOk or packed == nil or not packed.Launch then return state end
		local expected = {}
		for _, ticket in ipairs(packed.SelectedTickets) do expected[ticket.TicketId] = true end
		for _, ticketId in ipairs(reservation.SelectedTicketIds) do
			if not expected[ticketId] then return state end
		end
		if #reservation.SelectedTicketIds ~= #packed.SelectedTickets
			or #reservation.Roster ~= #packed.Roster then return state end
		local roleCount = { Threat = 0, Survivor = 0 }
		local assignmentCount = 0
		local roleByUser = reservation.RoleAssignments
		local suppliedAssignmentCount = 0
		for _ in pairs(roleByUser) do suppliedAssignmentCount += 1 end
		if suppliedAssignmentCount ~= #packed.Roster then return state end
		local frozenRoster = {}
		local rosterUsers = {}
		for index, member in ipairs(packed.Roster) do
			local assignment = roleByUser[tostring(member.UserId)] or roleByUser[member.UserId]
			assignmentCount += 1
			if typeof(assignment) ~= "table" or typeof(assignment.Role) ~= "string" then return state end
			if assignment.Role == "Threat" then
				if typeof(assignment.ThreatRole) ~= "string" or assignment.ThreatRole == "" then return state end
				roleCount.Threat += 1
			elseif assignment.Role == "Survivor" then roleCount.Survivor += 1
			else return state end
			table.insert(frozenRoster, {
				UserId = member.UserId,
				JoinOrder = index,
				JoinedAt = member.JoinedAt,
				PartyId = member.PartyId,
				TicketId = member.TicketId,
				Role = assignment.Role,
				ThreatRole = assignment.ThreatRole,
			})
			table.insert(rosterUsers, member.UserId)
		end
		if assignmentCount ~= #packed.Roster or roleCount.Threat ~= 1 or roleCount.Survivor < 1
			or #frozenRoster < self._config.MinimumPlayers
			or #frozenRoster > self._config.MaximumPlayers then return state end
		for index, member in ipairs(reservation.Roster) do
			local frozen = frozenRoster[index]
			if member.UserId ~= frozen.UserId or member.PartyId ~= frozen.PartyId
				or member.TicketId ~= frozen.TicketId or member.JoinedAt ~= frozen.JoinedAt
				or member.JoinOrder ~= frozen.JoinOrder then return state end
		end
		local record = {
			SchemaVersion = 1,
			ReservationId = reservation.ReservationId,
			MatchId = reservation.MatchId,
			QueueId = queueId,
			MapId = reservation.MapId,
			QueueFence = fence,
			State = "Reserved",
			Arrivals = {},
			CreatedAt = now,
			Revision = 1,
			SelectedTicketIds = table.clone(reservation.SelectedTicketIds),
			SelectedTickets = {},
			Roster = frozenRoster,
			RosterUserIds = rosterUsers,
		}
		for _, ticket in ipairs(selectedTickets) do
			local ticketCopy = table.clone(ticket)
			ticketCopy.Members = {}
			for _, member in ipairs(ticket.Members) do table.insert(ticketCopy.Members, table.clone(member)) end
			table.insert(record.SelectedTickets, ticketCopy)
		end
		state.Reservations[reservation.ReservationId] = record
		for _, ticket in ipairs(selectedTickets) do
			table.insert(state.DispatchOutbox, {
				OutboxId = "D_" .. reservation.ReservationId .. "_" .. ticket.TicketId,
				ReservationId = reservation.ReservationId,
				MatchId = reservation.MatchId,
				TicketId = ticket.TicketId,
				PartyId = ticket.PartyId,
				PartyRevision = ticket.PartyRevision,
				StartToken = ticket.StartToken,
				SourceServerId = ticket.SourceServerId,
				UserIds = (function()
					local ids = {}
					for _, member in ipairs(ticket.Members) do table.insert(ids, member.UserId) end
					return ids
				end)(),
				State = "Pending",
				Attempts = 0,
				CreatedAt = now,
			})
		end
		local selectedIds = {}
		for _, ticket in ipairs(selectedTickets) do selectedIds[ticket.TicketId] = true end
		local remainingTickets = {}
		for _, ticket in ipairs(state.Tickets) do
			if not selectedIds[ticket.TicketId] then table.insert(remainingTickets, ticket) end
		end
		state.Tickets = remainingTickets
		if #state.Tickets == 0 then state.CohortStartedAt = now end
		state.Revision += 1
		state.UpdatedAt = now
		saved = record
		committed = true
		return state
	end)
	if result == nil then return false, nil, reason end
	if not committed then return false, nil, "ReservationConflictOrInvalidRoster" end
	return true, saved, nil
end


function Repository:SetReservationDestination(queueId: string, workerId: string, fence: number, reservationId: string, destination: any)
	if typeof(destination) ~= "table" or not validId(destination.ReservedServerId, 96)
		or not isInteger(destination.PlaceId) or destination.PlaceId <= 0 then
		return false, nil, "InvalidReservationDestination"
	end
	local saved = nil
	local changed = false
	local result, reason = self:_update(queueId, function(previous, now)
		changed = false
		saved = nil
		local state = cloneState(previous)
		local lease = state.WorkerLease
		if lease.OwnerId ~= workerId or lease.Fence ~= fence or lease.LeaseUntil <= now then return state end
		local reservation = state.Reservations[reservationId]
		if reservation == nil then return state end
		if reservation.ReservedServerId ~= nil then
			if reservation.ReservedServerId == destination.ReservedServerId
				and reservation.PlaceId == destination.PlaceId then
				saved = reservation
				changed = true
			end
			return state
		end
		if reservation.State ~= "Reserved" then return state end
		reservation.ReservedServerId = destination.ReservedServerId
		reservation.PlaceId = destination.PlaceId
		reservation.DestinationSetAt = now
		reservation.State = "DispatchReady"
		reservation.Revision += 1
		state.Revision += 1
		state.UpdatedAt = now
		saved = reservation
		changed = true
		return state
	end)
	if result == nil then return false, nil, reason end
	if not changed then return false, nil, "ReservationDestinationConflict" end
	return true, saved, nil
end

function Repository:RecordArrival(queueId: string, reservationId: string, matchId: string, userId: number, privateServerId: string, ticketId: string, sourceServerId: string)
	if not validId(reservationId, 96) or not validId(matchId, 96) or not isInteger(userId) or userId <= 0
		or not validId(privateServerId, 96) or not validId(ticketId, 96) or not validId(sourceServerId, 96) then
		return false, nil, "InvalidArrival"
	end
	local accepted = false
	local response = nil
	local result, reason = self:_update(queueId, function(previous, now)
		accepted = false
		response = nil
		local state = cloneState(previous)
		local reservation = state.Reservations[reservationId]
		if reservation == nil or reservation.MatchId ~= matchId
			or reservation.ReservedServerId ~= privateServerId
			or (reservation.State ~= "DispatchReady" and reservation.State ~= "Dispatched" and reservation.State ~= "Arriving" and reservation.State ~= "Arrived") then
			return state
		end
		local rosterEntry = nil
		for _, entry in ipairs(reservation.Roster or {}) do
			if entry.UserId == userId then rosterEntry = entry break end
		end
		if rosterEntry == nil or rosterEntry.TicketId ~= ticketId then return state end
		local outbox = nil
		for _, item in ipairs(state.DispatchOutbox) do
			if item.ReservationId == reservationId and item.TicketId == ticketId then
				outbox = item
				break
			end
		end
		if outbox == nil or outbox.SourceServerId ~= sourceServerId then return state end
		local arrivalKey = tostring(userId)
		local existing = reservation.Arrivals[arrivalKey]
		if existing ~= nil and existing ~= true then return state end
		reservation.Arrivals[arrivalKey] = true
		if reservation.State ~= "Arrived" then reservation.State = "Arriving" end
		local partyComplete = true
		for _, partyUserId in ipairs(outbox.UserIds) do
			if reservation.Arrivals[tostring(partyUserId)] ~= true then partyComplete = false break end
		end
		if partyComplete and outbox.State ~= "Completed" then
			outbox.State = "Completed"
			outbox.TransferId = matchId
			outbox.CompletedAt = now
			outbox.ArrivalConfirmed = true
		end
		local rosterComplete = true
		for _, member in ipairs(reservation.Roster) do
			if reservation.Arrivals[tostring(member.UserId)] ~= true then rosterComplete = false break end
		end
		if rosterComplete then
			reservation.State = "Arrived"
			reservation.ArrivalsCompleteAt = reservation.ArrivalsCompleteAt or now
		end
		local allPartiesComplete = true
		for _, item in ipairs(state.DispatchOutbox) do
			if item.ReservationId == reservationId and item.State ~= "Completed" then allPartiesComplete = false break end
		end
		if allPartiesComplete and not rosterComplete then reservation.State = "Dispatched" end
		reservation.Revision += 1
		state.Revision += 1
		state.UpdatedAt = now
		accepted = true
		response = {
			Status = if rosterComplete then "Completed" elseif partyComplete then "PartyCompleted" else "Accepted",
			PartyCompleted = partyComplete,
			RosterComplete = rosterComplete,
			Reservation = reservation,
			RosterEntry = rosterEntry,
			Outbox = outbox,
		}
		return state
	end)
	if result == nil then return false, nil, reason end
	if not accepted then return false, nil, "ArrivalNotInFrozenRoster" end
	return true, response, nil
end

function Repository:GetReservation(queueId: string, reservationId: string)
	if not validId(reservationId, 96) then return nil, "InvalidReservationId" end
	local state, reason = self:Read(queueId)
	if state == nil then return nil, reason end
	local reservation = state.Reservations[reservationId]
	if reservation == nil then return nil, "ReservationNotFound" end
	return reservation, nil
end

function Repository:CompleteReservation(queueId: string, reservationId: string, matchId: string, resultCommitId: string)
	if not validId(reservationId, 96) or not validId(matchId, 96) or not validId(resultCommitId, 128) then
		return false, nil, "InvalidCompletionIdentity"
	end
	local completed = false
	local saved = nil
	local result, reason = self:_update(queueId, function(previous, now)
		completed = false
		saved = nil
		local state = cloneState(previous)
		local reservation = state.Reservations[reservationId]
		if reservation == nil or reservation.MatchId ~= matchId then return state end
		if reservation.State == "Completed" then
			saved = reservation
			completed = reservation.ResultCommitId == resultCommitId
			return state
		end
		if reservation.State ~= "Arrived" then return state end
		for _, member in ipairs(reservation.Roster or {}) do
			if reservation.Arrivals[tostring(member.UserId)] ~= true then return state end
		end
		reservation.State = "Completed"
		reservation.ResultCommitId = resultCommitId
		reservation.CompletedAt = now
		reservation.Revision += 1
		state.Revision += 1
		state.UpdatedAt = now
		saved = reservation
		completed = true
		return state
	end)
	if result == nil then return false, nil, reason end
	if not completed then
		local latest = result.Reservations[reservationId]
		if latest ~= nil and latest.State == "Completed" then return false, latest, "CompletionConflict" end
		return false, latest, "ReservationNotReady"
	end
	return true, saved, nil
end

function Repository:GetPendingDispatches(queueId: string)
	local state, reason = self:Read(queueId)
	if state == nil then return nil, reason end
	local pending = {}
	for _, item in ipairs(state.DispatchOutbox) do
		if item.State == "Pending" or item.State == "Dispatching" then table.insert(pending, table.clone(item)) end
	end
	return pending, nil
end

function Repository:ClaimDispatch(queueId: string, workerId: string, fence: number, outboxId: string, attemptId: string)
	if not validId(workerId, 96) or not validId(outboxId, 256) or not validId(attemptId, 96)
		or not isInteger(fence) or fence < 1 then return false, nil, "InvalidDispatchClaim" end
	local claimed = false
	local record = nil
	local result, reason = self:_update(queueId, function(previous, now)
		claimed = false
		record = nil
		local state = cloneState(previous)
		local lease = state.WorkerLease
		if lease.OwnerId ~= workerId or lease.Fence ~= fence or lease.LeaseUntil <= now then return state end
		for _, item in ipairs(state.DispatchOutbox) do
			if item.OutboxId == outboxId then
				local reservation = state.Reservations[item.ReservationId]
				if reservation ~= nil and (reservation.State == "DispatchReady" or reservation.State == "Dispatched" or reservation.State == "Arriving")
					and (item.State == "Pending" or (item.State == "Dispatching" and (item.LeaseUntil or 0) <= now)) then
					item.State = "Dispatching"
					item.AttemptId = attemptId
					item.Attempts += 1
					item.LeaseUntil = now + 90
					item.WorkerFence = fence
					claimed = true
					record = table.clone(item)
					state.Revision += 1
					state.UpdatedAt = now
				end
				break
			end
		end
		return state
	end)
	if result == nil then return false, nil, reason end
	if not claimed then return false, nil, "DispatchNotClaimable" end
	return true, record, nil
end

function Repository:RebindDispatchSource(queueId: string, workerId: string, fence: number, outboxId: string, expectedSourceServerId: string, newSourceServerId: string)
	if not validId(workerId, 96) or not validId(outboxId, 256)
		or not validId(expectedSourceServerId, 96) or not validId(newSourceServerId, 96) then
		return false, "InvalidDispatchRebind"
	end
	local rebound = false
	local result, reason = self:_update(queueId, function(previous, now)
		rebound = false
		local state = cloneState(previous)
		local lease = state.WorkerLease
		if lease.OwnerId ~= workerId or lease.Fence ~= fence or lease.LeaseUntil <= now then return state end
		for _, item in ipairs(state.DispatchOutbox) do
			if item.OutboxId == outboxId then
				if item.SourceServerId == newSourceServerId and item.RecoveryDispatch == true then
					rebound = true
					return state
				end
				if item.SourceServerId ~= expectedSourceServerId
					or (item.State ~= "Pending" and item.State ~= "Dispatching")
					or (item.State == "Dispatching" and (item.LeaseUntil or 0) > now) then
					return state
				end
				local reservation = state.Reservations[item.ReservationId]
				if reservation == nil or (reservation.State ~= "DispatchReady"
					and reservation.State ~= "Dispatched" and reservation.State ~= "Arriving") then
					return state
				end
				item.PreviousSourceServerId = expectedSourceServerId
				item.SourceServerId = newSourceServerId
				item.RecoveryDispatch = true
				item.State = "Pending"
				item.AttemptId = nil
				item.LeaseUntil = 0
				item.WorkerFence = nil
				for _, savedTicket in ipairs(reservation.SelectedTickets or {}) do
					if savedTicket.TicketId == item.TicketId then
						savedTicket.SourceServerId = newSourceServerId
					end
				end
				reservation.Revision += 1
				state.Revision += 1
				state.UpdatedAt = now
				rebound = true
				return state
			end
		end
		return state
	end)
	if result == nil then return false, reason end
	return rebound, if rebound then nil else "DispatchRebindNotAllowed"
end

function Repository:CompleteDispatch(queueId: string, workerId: string, fence: number, outboxId: string, attemptId: string, transferId: string)
	local completed = false
	local result, reason = self:_update(queueId, function(previous, now)
		completed = false
		local state = cloneState(previous)
		local lease = state.WorkerLease
		if lease.OwnerId ~= workerId or lease.Fence ~= fence or lease.LeaseUntil <= now then return state end
		local reservationId = nil
		for _, item in ipairs(state.DispatchOutbox) do
			if item.OutboxId == outboxId then
				if item.State == "Dispatching" and item.AttemptId == attemptId and item.WorkerFence == fence then
					item.State = "Completed"
					item.TransferId = transferId
					item.CompletedAt = now
					reservationId = item.ReservationId
					completed = true
				end
				break
			end
		end
		if completed and reservationId ~= nil then
			local allCompleted = true
			for _, item in ipairs(state.DispatchOutbox) do
				if item.ReservationId == reservationId and item.State ~= "Completed" then allCompleted = false break end
			end
			local reservationRecord = state.Reservations[reservationId]
			if allCompleted and reservationRecord ~= nil then
				reservationRecord.State = "Dispatched"
				reservationRecord.Revision += 1
			end
			state.Revision += 1
			state.UpdatedAt = now
		end
		return state
	end)
	if result == nil then return false, reason end
	return completed, if completed then nil else "DispatchFenceOrAttemptMismatch"
end

function Repository:AcknowledgeDispatch(queueId: string, sourceServerId: string, outboxId: string, attemptId: string, transferId: string)
	if not validId(sourceServerId, 96) or not validId(outboxId, 256)
		or not validId(attemptId, 96) or not validId(transferId, 96) then
		return false, "InvalidDispatchAcknowledgement"
	end
	local acknowledged = false
	local result, reason = self:_update(queueId, function(previous, now)
		acknowledged = false
		local state = cloneState(previous)
		for _, item in ipairs(state.DispatchOutbox) do
			if item.OutboxId == outboxId then
				if item.SourceServerId ~= sourceServerId then return state end
				if item.State == "Completed" then
					acknowledged = item.TransferId == transferId
					return state
				end
				if item.State == "Dispatching" and item.AttemptId == attemptId then
					item.State = "Completed"
					item.TransferId = transferId
					item.CompletedAt = now
					acknowledged = true
					local allCompleted = true
					for _, candidate in ipairs(state.DispatchOutbox) do
						if candidate.ReservationId == item.ReservationId and candidate.State ~= "Completed" then allCompleted = false break end
					end
					local reservation = state.Reservations[item.ReservationId]
					if allCompleted and reservation ~= nil then
						reservation.State = "Dispatched"
						reservation.Revision += 1
					end
					state.Revision += 1
					state.UpdatedAt = now
				end
				break
			end
		end
		return state
	end)
	if result == nil then return false, reason end
	return acknowledged, if acknowledged then nil else "DispatchAttemptOrSourceMismatch"
end

function Repository:ReleaseReservation(queueId: string, workerId: string, fence: number, reservationId: string, reasonCode: string)
	if not validId(workerId, 96) or not validId(reservationId, 96)
		or typeof(reasonCode) ~= "string" or #reasonCode < 1 or #reasonCode > 96 then
		return false, "InvalidReservationRelease"
	end
	local released = false
	local result, reason = self:_update(queueId, function(previous, now)
		released = false
		local state = cloneState(previous)
		local lease = state.WorkerLease
		if lease.OwnerId ~= workerId or lease.Fence ~= fence or lease.LeaseUntil <= now then return state end
		local reservation = state.Reservations[reservationId]
		if reservation == nil then return state end
		if reservation.State == "Released" then released = true return state end
		if reservation.State ~= "Reserved" then return state end
		for _, item in ipairs(state.DispatchOutbox) do
			if item.ReservationId == reservationId and item.State == "Completed" then return state end
		end
		reservation.State = "Released"
		reservation.ReleaseReason = reasonCode
		reservation.Revision += 1
		for _, savedTicket in ipairs(reservation.SelectedTickets or {}) do
			local restored = table.clone(savedTicket)
			restored.State = "Queued"
			table.insert(state.Tickets, restored)
		end
		if #state.Tickets > 0 then state.CohortStartedAt = math.min(state.CohortStartedAt or now, state.Tickets[1].EnqueuedAt) end
		for _, item in ipairs(state.DispatchOutbox) do
			if item.ReservationId == reservationId and item.State ~= "Completed" then item.State = "Cancelled" end
		end
		state.Revision += 1
		state.UpdatedAt = now
		released = true
		return state
	end)
	if result == nil then return false, reason end
	return released, if released then nil else "ReservationNotReleasable"
end

function Repository:Destroy()
	self._destroyed = true
end

return table.freeze(Repository)
