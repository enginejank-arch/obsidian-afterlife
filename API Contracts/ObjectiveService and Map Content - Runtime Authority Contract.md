# ObjectiveService and Map Content — Runtime Authority Contract

Version: 1.0
Status: Proposed source-reconciled design — implementation not authorized
Modules: `ObjectiveService.lua`, `MapLoader.lua`
Related: [[Objective Graph Runtime Authority and Map Content Manifest Review]], [[MapLoader - API Contract v1]], [[Shared Gameplay Domain API Contract v1]], [[MatchService - API Contract..]]

---

## 1. Ownership boundaries

- MatchService owns match phase, participant state, and terminal outcome.
- ObjectiveService owns the per-match objective graph, objective revisions, progress, contributors, and command idempotency.
- MapLoader owns map template validation, clone lifecycle, and cleanup outcomes.
- Map manifests own immutable map content identity and cross-reference declarations.
- Trusted map adapters validate physical interactions server-side.
- Clients receive sanitized snapshots and submit intent only; clients never commit objective state.

## 2. Immutable map manifest

Each map release must identify:
- ManifestSchemaVersion
- MapId
- ContentVersion
- CompatibilityRevision
- MaxPlayers
- Spawn manifest and fingerprint
- Objective graph and fingerprint
- Dependency failure policies
- Unique final escape objective ID
- Resource/shelter declarations
- Trusted interaction bindings
- Asset fingerprint

The match snapshot captures the exact manifest identity used at initialization. Live matches never hot-swap definitions.

## 3. Objective command envelope

Proposed command fields:
- MatchId
- ObjectiveId
- CommandId
- ExpectedObjectiveRevision
- CommandKind
- AuthorityId
- PhasePolicyRevision
- CanonicalPayload
- PayloadFingerprint

The command is accepted only when the server authority is registered for the command kind, the exact match is active, the phase policy permits it, the roster/role rules pass, and the expected revision is current.

## 4. Objective state transitions

- Locked → Available only when all required dependencies are Completed or an explicit branch policy resolves the dependency.
- Available → InProgress on first valid contribution.
- InProgress → Completed only when progress and contributor requirements are satisfied by authorized commands.
- Locked/Available/InProgress → Failed only through an authorized failure command.
- Failed dependency behavior must be declared: CascadeFail, AlternateBranch, OptionalDependency, or RecoveryObjective.
- Completed and Failed are terminal for the same objective revision.
- ObjectiveRevision increments on every committed state/progress mutation.
- CommandId + payload fingerprint make replay behavior deterministic.

## 5. Phase authorization

Every objective command is checked against a server-owned MatchService phase/action policy. ObjectiveService must not infer phase from client UI or trust a client-supplied phase. Preparation, Active, Escalation, FinalObjective, Results, Returning, and Closed each have explicit allowed objective command classes.

The actual phase matrix remains an owner-approved gameplay decision.

## 6. MapLoader lifecycle

Proposed map states: Validating, Cloning, Loaded, DestroyPending, Destroyed, CleanupFailed.

- Validate manifest and all references before clone publication.
- Capture MatchId and service generation.
- Publish _loaded ownership only after full clone acquisition succeeds.
- Keep ownership reference until destruction is confirmed or explicitly handed to recovery.
- Repeated DestroyMap is idempotent.
- Destroy returns structured per-map outcomes.
- GetLoadedMap rejects access once Stopping begins.

## 7. Content release gate

A map is not V1-ready until:
- Both map packages exist in source-controlled content.
- Each package passes manifest validation.
- Spawn capacity supports the approved maximum roster.
- Objective graph is acyclic and has an approved path to final escape.
- Dependency failure policies are complete.
- Resource/shelter references resolve.
- Trusted interaction adapters are authored.
- Map version/fingerprint is captured by the match.
- Asset and visual review is approved.

## 8. Status

Design only. Current source has a basic in-memory objective graph and map clone loader. Production map templates, complete manifests, trusted adapters, phase authority, dependency failure policy, and structured cleanup reporting remain outstanding. No tests or runtime verification were performed.
