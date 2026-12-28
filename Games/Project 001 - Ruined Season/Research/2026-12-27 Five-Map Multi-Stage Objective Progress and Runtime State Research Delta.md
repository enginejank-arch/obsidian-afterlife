# Five-Map Multi-Stage Objective Progress and Runtime State Research Delta

**Date:** 27 December 2026  
**Project:** 001 — Ruined Season  
**Scope:** Required objective stage sequences, RequiredProgress semantics, ObjectiveService progress mutation, prompt-bound progress, and multi-stage target authorization  
**Status:** Static source/design reconciliation; no code changes, tests, Studio session or 1v1 playtest performed  
**Game repo:** `enginejank-arch/Afterlife` · PR #25/#35 draft source lineages  
**Vault branch:** `production/ruined-season-map-gameplay-expansion`

## 1. Executive findings

The current design now defines many objectives as several discrete server interactions at one or more physical points. The source ObjectiveService, however, models each ObjectiveId as:
- one numeric `RequiredProgress`;
- one numeric `CurrentProgress`;
- one `RequiredPlayers` contributor threshold;
- an array of dependencies;
- a set of per-user ProcessedInteractionIds.

Its `UpdateProgress` API accepts a caller-supplied positive `amount` and adds it to CurrentProgress (capped at RequiredProgress). It does not understand StageId, StageOrder, a current expected stage, a physical point sequence or a prerequisite relation between interactions inside the same objective.

The current prompt-bound `ObjectiveInteractionAdapter`:
- reads ObjectiveId and ProgressAmount from each marker;
- binds ProximityPrompt.Triggered;
- applies a per-user/per-objective cooldown;
- generates a fresh GUID for each trigger;
- calls UpdateProgress directly with the marker's amount.

This can express generic progress contributions, but not ordered multi-stage objective semantics. If a four-stage generator objective is compiled with RequiredProgress=1, the first prompt would complete it. If RequiredProgress=4, any four allowed prompts could add progress unless a separate server owner validates the expected stage. There is no stage state in ObjectiveService or the inspected prompt adapter.

The current Luau MapManifestCatalog helper sets RequiredProgress=1 as a greybox placeholder and the compiler blocks production while NumericTuningApproved=false. This is acceptable only as a non-production placeholder. It must never be treated as final tuning or proof that the detailed interaction sequence is implemented.

**Design/runtime blocker:** the five-map multi-stage registry needs an authoritative StageState/InteractionStage owner, or a versioned ObjectiveService extension, that commits ordered stage completions and advances the ObjectiveId only when its required stages are satisfied. A raw RequiredProgress counter cannot enforce order.

## 2. Exact source evidence

### ObjectiveService

Repository: `enginejank-arch/Afterlife`  
Branch: `codex/rs-matchplace-manifest-compiler-integration`  
File: `src/server/Services/ObjectiveService.lua`  
Blob SHA: `57073a284a4096d1ab1ef8a12649620e03801ebb`

Observed `UpdateProgress(player, objectiveId, amount, interactionId, matchId)` behavior:
- validates player, objective ID, interaction ID and that amount is a finite positive number;
- validates MatchId and roster membership;
- rejects FinalEscape and non-Available/non-InProgress objectives;
- validates role by ObjectiveType;
- deduplicates the supplied interactionId per UserId/objective;
- applies per-player/per-objective interaction count caps;
- adds the user to Contributors;
- changes Available → InProgress;
- adds the supplied amount to CurrentProgress, capped at RequiredProgress;
- completes the ObjectiveId once CurrentProgress >= RequiredProgress and contributor count >= RequiredPlayers.

It does not:
- verify a StageId or StageOrder;
- verify that a particular interaction is the currently expected stage;
- know an InteractionPointId or TargetStableId;
- know whether a previous stage was committed;
- validate tool/consumed input semantics;
- atomically commit a multi-stage item transaction with the objective stage;
- distinguish repeatable progress contribution from one-time stage completion.

### ObjectiveInteractionAdapter

Repository: `enginejank-arch/Afterlife`  
Branch: `codex/rs-matchplace-gameplay-transaction-port`  
File: `src/server/Services/ObjectiveInteractionAdapter.lua`  
Blob SHA: `76403bda3230095917898774fe95d6148379a895`

Observed behavior:
- each marker defines ObjectiveId, ProgressAmount and InteractionCooldownSeconds;
- adapter binds ProximityPrompt.Triggered for non-FinalEscape targets;
- the callback validates match, phase, Survivor role, living character, range and line of sight;
- cooldown key is UserId + ObjectiveId, so all prompts under one objective share a cooldown;
- on trigger it generates a new HttpService GUID and directly calls ObjectiveService.UpdateProgress with that marker's ProgressAmount;
- no stable per-stage operation or stage-order check is passed.

### MapManifestCatalog / compiler

Branch: `codex/rs-matchplace-manifest-compiler-integration`

- MapManifestCatalog blob SHA: `1aeadc51c8e4835172742bb4f892d1775c455471`.
- MapManifestCompiler blob SHA: `a800942d928b5d2eefe6496093cd48a417788b8b`.

Helper `node()` sets RequiredProgress=1 and RequiredPlayers=1. Compiler validates positive RequiredProgress and exactly RequiredPlayers=1, but no stage list or stage order is compiled in the inspected source. NumericTuningApproved=false / RuntimeReady=false currently block production.

The game-repository YAML still uses TBD for objective requiredProgress/requiredPlayers in PR #21; the vault says the one-Survivor rule is fixed at 1. A versioned parity migration is needed.

## 3. Objectives that require ordered multi-stage work

This list summarizes the current vault stage registry, not a final approved RequiredProgress numeric tuning. The stage sequence is the authoritative design intent to be preserved by the runtime.

| Map / ObjectiveId | Discrete stages currently specified | Runtime requirement |
|---|---|---|
| Hollow Forest / HF_DISCOVER_ACCESS | Ranger board → survey marker → reveal service hatch | Sequential clue/access progression or one explicit composite server predicate |
| Hollow Forest / HF_RESTORE_FACILITY | Diagnose → install facility component → connect electrical component → reset/verify generator | Four ordered commits; final power state only after reset |
| Hollow Forest / HF_PREPARE_EXTRACTION | Route relay cable → raise antenna → calibrate relay | Three ordered commits across interior/exterior points |
| Hollow Forest / HF_ACTIVATE_EXTRACTION | Send rescue transmission | One server commit after relay ready |
| Forgotten Valley / FV_RESTORE_POWER | Diagnose → install electrical → install fuel → start/verify | Four ordered commits |
| Forgotten Valley / FV_RESTORE_COMMS | Diagnose radio → install relay → connect backup → test | Four ordered commits |
| Forgotten Valley / FV_CLEAR_EVAC_ROUTE | Inspect obstruction → clear route | Two ordered commits |
| Forgotten Valley / FV_STAGE_EVACUATION | Stage supplies → activate beacon/dispatch | Two ordered commits, possibly split across two points/regions |
| Rookery / RF_FIND_MAINTENANCE_ACCESS | Read staff board → reveal service hatch/tunnel | Two ordered access-discovery interactions or one composite clue predicate |
| Rookery / RF_RESTORE_FAIR_POWER | Diagnose → install electrical → repair bypass → start/verify | Four ordered commits |
| Rookery / RF_RELEASE_PERIMETER_GATE | Inspect lock → operate winch → confirm manual/open limit | Three ordered commits |
| Rookery / RF_ACTIVATE_RESCUE_SIGNAL | Connect circuit → test signal/beacon | Two ordered commits |
| Ashglass / AF_LOCATE_CONTROL_STATION | Read shift board → identify control panel | Two ordered discovery steps |
| Ashglass / AF_STABILIZE_FURNACE | Diagnose → isolate feed → install component → restore cooling → confirm stable gauge | Five ordered commits |
| Ashglass / AF_CLEAR_SHIPPING_ROUTE | Inspect jam → release hoist → clear obstruction | Three ordered commits |
| Ashglass / AF_RELEASE_SHIPPING_GATE | verify power → disengage latch → open/verify gate | Three ordered commits |
| Cinderline / CR_RESTORE_WATER_PUMP | Diagnose → install electrical → repair intake → prime/test flow | Four ordered commits |
| Cinderline / CR_ESTABLISH_FIREBREAK | Clear segment A → clear segment B → wet/verify connected line | Three ordered commits; fixed segments, not freeform buildable |
| Cinderline / CR_CLEAR_RIDGE_ROUTE | Inspect obstruction → clear road | Two ordered commits |
| Cinderline / CR_SIGNAL_EVACUATION | Check route/firebreak and signal evacuation | One or more server-authored predicates followed by signal commit |

Optional objectives can also be multi-stage but must remain outside the extraction dependency graph. This table should be maintained from the point/stage registry; do not separately hard-code another stage list.

## 4. Why RequiredProgress is not a stage sequence

There are two distinct concepts:

**Progress quantity** answers how much progress is required for an objective to complete.

**Stage sequence** answers which actions are valid, in which order, against which target/point, with what required state and input transaction.

A counter alone cannot prove order. For example, if a generator has four prompts and RequiredProgress=4, the same prompt could be activated four times after cooldown unless the operation identity/interaction policy explicitly forbids repeat completion. Four separate prompts could also be activated in the wrong order.

Therefore:
- keep RequiredProgress as an aggregate progress field only if the product needs it;
- model required ordered stages explicitly with stable StageIds/StageOrder/PrerequisiteStageIds;
- server stores StageState keyed by MatchId + MapVersion + ObjectiveId;
- stage commit is atomic and idempotent;
- the server chooses the ExpectedStageId; client does not submit it;
- when all required stages are committed, ObjectiveService completes the owning ObjectiveId through a server-only completion path;
- Optional stage branches cannot block required completion unless explicitly represented as required stage prerequisites.

## 5. Recommended runtime design

### 5.1 ObjectiveStageService or versioned ObjectiveService extension

One service owns:
- the immutable compiled StageDefinitions;
- current stage state per objective/match;
- expected stage eligibility;
- operation/interaction idempotency;
- tool/input reservation and consumption contract;
- stage commit and objective completion transition.

Suggested state:
- `MatchId`, `MapId`, `MapVersion`, `ObjectiveGraphVersion`;
- `ObjectiveId`, `StageId`, `StageOrder`, `StageState`;
- `PrerequisiteStageIds`;
- `AllowedTargetStableIds`;
- `RequiredToolItemIds`, `ConsumedInputItemIds`;
- `ExpectedProgress` or a server-authored completion predicate;
- `OperationId`, `CommittedByUserId`, timestamps and revision.

Do not hard-code a new service if an existing approved ObjectiveService contract should own it. First reconcile the API owner decision; either way, only one canonical owner may advance stages and objective state.

### 5.2 Transaction order

1. Trusted adapter resolves TargetStableId/InteractionId to server-owned definition.
2. InteractionPolicy verifies MatchContext, role, phase, target range/LOS, rate, cooldown, stage state and prerequisites.
3. Transaction owner validates required tools and consumed inputs.
4. It reserves/consumes inputs atomically (or uses a reusable tool requirement without consumption).
5. It commits the StageId with server OperationId exactly once.
6. It calculates the updated objective stage/progress snapshot.
7. It completes ObjectiveId only when required stages/predicate are satisfied.
8. It emits an authoritative revisioned stage/objective snapshot.
9. Client prompt/UI updates to show the next valid stage. Client visibility does not authorize it.

If a transaction fails, no stage advancement and no duplicate item consumption. If a retry arrives with the same RequestId/payload, return the original operation outcome. A changed payload conflicts.

### 5.3 Stage concurrency

Default required stages are sequential. Two Survivors cannot commit the same stage twice. If a map later needs parallel work, define explicit independent stage branches and a join predicate; do not use simultaneous holds or implicit concurrency.

For 1v1, one Survivor can complete each branch sequentially. For 1v11, multiple Survivors may contribute to different stages, but the server serializes commits according to the authored stage state. This does not require one survivor to personally perform every stage unless a separate design decision says so.

### 5.4 Final extraction

The final objective is extraction readiness only. The last readiness stage enables the marker; EscapeCoordinator validates per-user escape. ObjectiveStageService does not mark a user escaped and does not substitute for EscapeCoordinator.

## 6. Compiler/schema requirements

Add a typed `ObjectiveStages` / `StageDefinitions` projection to the versioned MapManifestCompiler contract:
- StageId unique per MapVersion;
- owning ObjectiveId valid;
- StageOrder unique/contiguous where a strict sequence is intended;
- PrerequisiteStageIds exist and contain no cycle;
- every stage links to one or more InteractionIds/TargetStableIds;
- TargetStableId is unique, point and region refs valid;
- required tool/consumed input types valid;
- optional/required stage classification explicit;
- objective terminal state depends on the stage sequence/predicate, not a client progress delta;
- exact parity between vault point/stage registry, YAML, Luau projection and actual map targets.

The compiler must reject:
- missing stage;
- duplicate StageId/order;
- wrong ObjectiveId ownership;
- stage cycle;
- TargetStableId missing/duplicate/unmapped;
- stage points at wrong RegionId;
- required objective whose required stage is optional;
- a required stage that cannot be reached by one Survivor;
- missing deterministic fallback for a required item/tool;
- final extraction readiness depending on a personal escape action.

## 7. Acceptance tests required

- Each map's required staged objectives can be completed by one Survivor, in exact order.
- Requesting a later stage early rejects with no objective/item mutation.
- Repeating an already committed stage rejects/replays original result without adding progress.
- Different Survivors cannot concurrently double-commit the same stage.
- A stage's reusable tool requirement does not consume the tool; consumed inputs commit once.
- Failure between reserve and commit rolls back or resumes according to the contract.
- Stage state persists if Survivor leaves/re-enters, streams the region out/in, or reconnects under the approved policy.
- ObjectiveState remains InProgress until the required stage set/predicate is complete.
- The old ObjectiveInteractionAdapter cannot advance multi-stage objectives when the canonical stage service is active.
- The full set of 21 ability effects does not mutate objective stage state except by an explicitly approved interaction.
- All five maps pass 1v1 and 1v11 scenario suites.
- Tests verify OptionalObjectives do not gate the required graph.

## 8. Related authorities

- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Objective Interaction Point and Stage Registry]]
- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Objective Runtime Projection and Solo Completion Parity Research Delta]]
- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Objective Interaction Adapter Integration and Stage Enforcement Research Delta]]
- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Objective Point and Interaction Region Parity Audit]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Codex Five-Map Gameplay Systems and Implementation Prompt Pack]]
- [[API Contracts/ObjectiveService - API Contract]]
- [[API Contracts/TrustedObjectiveInteractionAdapter - API Contract]]

**Limitations:** This is a source/design audit. No stage service, policy callback, manifest compiler extension, Luau tests, Studio map or gameplay interaction was implemented or executed.
