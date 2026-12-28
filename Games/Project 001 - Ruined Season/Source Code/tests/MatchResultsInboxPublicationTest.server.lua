--!strict
-- Verify the grant discovery index is published before the authoritative result commit.
local Services = game:GetService("ServerScriptService"):WaitForChild("RuinedSeasonServices")
local MatchResultsService = require(Services:WaitForChild("MatchResultsService"))

local finalized = false
local publishedBeforeFinalize = false
local repository = {}
function repository:FinalizeResult(candidate: any, plan: any, _operationId: string, _revision: number)
	assert(publishedBeforeFinalize == true, "Reward inbox must be published before final result commit")
	finalized = true
	return "Finalized", { Result = candidate, RewardPlan = plan, RecordRevision = 1 }, nil
end
function repository:GetResult(_matchId: string)
	return if finalized then "Found" else "NotFound", nil, nil
end

local inbox = {}
function inbox:PublishPlan(matchId: string, plan: any)
	assert(matchId == "MATCH_PUBLISH_FIRST", "Wrong MatchId")
	assert(plan.RewardPlanId == "PLAN_PUBLISH_FIRST", "Wrong plan")
	publishedBeforeFinalize = not finalized
	return "Published", { Published = 1 }, nil
end

local service = MatchResultsService.new({
	Repository = repository,
	RewardInboxRepository = inbox,
	BuildCandidate = function(matchRecord: any, outcome: string, _snapshot: any)
		return {
			MatchId = matchRecord.MatchId,
			ResultId = "RESULT_PUBLISH_FIRST",
			Outcome = outcome,
			ResultFingerprint = "RESULT_FP",
		}
	end,
	ValidateCandidate = function() return true, nil end,
	RewardPolicy = {
		BuildRewardPlan = function()
			return { RewardPlanId = "PLAN_PUBLISH_FIRST", Grants = {} }, nil, "Calculated"
		end,
	},
	OperationIdFactory = function() return "FINALIZE_OP" end,
})
local status = service:FinalizeMatch({ MatchId = "MATCH_PUBLISH_FIRST" }, "SurvivorVictory", { Participants = {} })
assert(status == "Finalized", "Result must finalize")
assert(publishedBeforeFinalize == true and finalized == true, "Order was not respected")
service:Destroy()

local blockedRepository = {}
function blockedRepository:FinalizeResult()
	error("Result must not finalize while inbox publication is unavailable")
end
function blockedRepository:GetResult() return "NotFound", nil end
local blocked = MatchResultsService.new({
	Repository = blockedRepository,
	RewardInboxRepository = {
		PublishPlan = function() return "Pending", nil, "InboxUnavailable" end,
	},
	BuildCandidate = function(matchRecord: any)
		return { MatchId = matchRecord.MatchId, ResultFingerprint = "X" }
	end,
	ValidateCandidate = function() return true end,
	RewardPolicy = { BuildRewardPlan = function() return { RewardPlanId = "P", Grants = {} } end },
	OperationIdFactory = function() return "OP" end,
})
local blockedStatus, _, blockedReason = blocked:FinalizeMatch({ MatchId = "MATCH_BLOCKED" }, "SurvivorVictory", {})
assert(blockedStatus == "Pending" and blockedReason == "InboxUnavailable", "Unavailable inbox must block finalization")
blocked:Destroy()

print("MatchResultsInboxPublication self-test: passed")
