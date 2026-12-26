# Map-Specific Objective Graph, Escape, and Victory Architecture Review

Date: 2026-12-26
Wave: 45
Status: GitHub-only static source + original design-document reconciliation
Reviewed game source: `enginejank-arch/Afterlife:main`
Reviewed vault design sources:
- `01 - Project Overview/Untitled.md` — `0a85c046d3af1d42a49d295cc342215b6471a732`
- `02 - Game Design/Untitled.md` — `33f5b1776af8a1d182671807e88a943572b7f148`
- `02 - Game Design/Untitled 1.md` — `f6d1381d596ba924c69619eeb7c0a9eb7ddddfac`
- `03 - Architecture/Untitled.md` — `962dd707c6443fcec7c53774ae98d3efe8b56087`
- `API Contracts/ObjectiveService - API Contract..md` — `ad014fc0ff3536b866049d7956c487b27424c728`
- `API Contracts/MatchService - API Contract..md` — `94374cd4e4c689a0872c21bcfe0481c4c0ded38c`

Reviewed source:
- ObjectiveService.lua — `6cf58331294e03b98fd484dea1b0fa542c2a438e`
- MatchService.lua — `81c9bb8f67cd159eed530d6d357f818d2c0f76f6`
- MapLoader.lua — `2fa886737fa2f2d3658de8d5389171ae3b9bcc10`
- MatchPlaceBootstrap.server.lua — `8aee581b83a69bb0595d82bdfaa2f8f2ffb87f15`

## Executive summary

AFTERLIFE's original design gives the two maps distinct threat fantasies and survivor goals:
- **Forgotten Valley:** catastrophic storm/flooding, disaster controller, infrastructure repair, resource gathering, shelter/defenses, and evacuation.
- **Hollow Forest:** Warden creature, hunting/tracking, research-facility/forest exploration, resource gathering, protection, and escape.

The shared ObjectiveService can represent objective types, dependencies, progress, contributors, required player count, and a final escape marker. That is a useful base. It does not yet represent per-player escape outcomes, objective stage ownership by map manifest, server-trusted world interaction, or a complete objective-to-match victory proof. Map assets and objective definitions are not present in the repository; the README confirms that actual map assets are absent.

The most important correctness issue is that ObjectiveService exposes a single boolean `FinalEscapeComplete`, and MatchService treats that boolean as SurvivorVictory. A single objective completion is not sufficient evidence that the intended survivors actually escaped, unless the map's explicit win rule is "one global final interaction completes evacuation." The original design language is broader and requires successful evacuation/escape. The correct design needs explicit per-player escape eligibility and outcome semantics.

## Source and design reconciliation

### Forgotten Valley — source-backed design intent

The GDD describes an abandoned mountain town, catastrophic storm and flooding, damaged infrastructure, emergency systems, underground shelter, flood barriers, elevated platforms, emergency power, and evacuation. The threat is an environmental Disaster Controller with bounded hazard intensity. The survivors win by completing evacuation requirements and escaping; the threat wins by preventing evacuation until match end.

Proposed objective families (not final objective IDs or a frozen sequence):
1. Stabilize emergency power / restore essential infrastructure.
2. Mitigate flood exposure and secure viable shelter/evacuation routes.
3. Gather and deliver map-defined repair resources.
4. Activate or prepare emergency evacuation.
5. Validate individual survivor escape at the designated extraction zone.

The exact order, required items, number of repair sites, hazard phases, and extraction capacity remain map-design decisions. The Disaster Controller's actions must change pressure and opportunity, not silently invalidate an objective graph or make escape mathematically impossible.

### Hollow Forest — source-backed design intent

The GDD describes dense woodland, fog, abandoned research buildings/facility, hidden underground areas, clues, a player-controlled Warden, tracking and hunting abilities, environmental traps, resource collection, shelter, and escape. The Warden's threat identity is direct physical pursuit and environmental influence, unlike the remote environmental control of Forgotten Valley.

Proposed objective families (not final objective IDs or a frozen sequence):
1. Explore and discover the relevant research/escape information.
2. Recover or assemble map-defined equipment/resources.
3. Restore/prepare the designated escape mechanism.
4. Open or reach the forest escape route.
5. Validate individual survivor escape while the Warden can contest the route.

The exact story clue, facility interaction, route geometry, item set, and Warden counterplay are not specified enough to freeze. The Warden must receive readable opportunities to hunt and contest, while survivors retain multiple meaningful counterplay choices.

### Shared systems

Both maps may share:
- Objective graph engine and state vocabulary.
- Inventory/resource transaction layer.
- Server-validated interaction protocol.
- Match phase and time ownership.
- Per-player contribution ledger.
- Escape registration and result snapshot.
- Reward event emission.

Map-specific content must remain data-driven and validated. Shared engine code must not flatten both maps into the same sequence or threat interaction model.

## Findings

### MAPOBJ-001 — FinalEscapeComplete is too coarse to prove evacuation

Evidence: ObjectiveService marks `FinalEscapeComplete = true` when any objective marked `IsFinalEscape` completes. `GetOutcomeSnapshot` exposes only `SurvivorEscapeComplete`. MatchService immediately resolves SurvivorVictory when that boolean is true.

Impact: the current contract cannot distinguish one player escaped, a required subset escaped, all living survivors escaped, or the extraction mechanism merely became available. It cannot calculate per-player escaped rewards or support partial escape rules.

Design: model EscapeSession with state (Unavailable, Preparing, Open, Contested, Closed), required prerequisites, capacity/policy, and per-player escape records (Eligible, Entered, VerifiedEscaped, Denied, Disconnected). The map policy returns a verified result set and aggregate rule; MatchService owns the final match outcome. Exact aggregate rule is an owner decision.

### MAPOBJ-002 — Contributor count is not the same as required escape roster

Evidence: ObjectiveService tracks a Contributors set and enforces RequiredPlayers by contributor count. It does not encode whether contributors are alive, present, eligible at completion, or actually escaped.

Impact: a player can satisfy a cooperative objective then disconnect or be incapacitated; the objective can still complete. That may be acceptable for task completion but must not be mistaken for escape success.

Design: keep contribution evidence separate from objective prerequisites and escape participant state. RequiredPlayers must define its counting moment (unique contributors during the objective window, currently eligible players at commit, or simultaneous participants). Do not reuse contributor count as escaped-player count.

### MAPOBJ-003 — Map-specific objective manifests are absent

Evidence: MapLoader expects ObjectiveDefinitions under map templates; ObjectiveService reads definition folders and validates fields/dependencies. README says actual map assets are not present.

Impact: no source-backed objective chain, map-specific interactable registry, extraction location, or asset revision exists to load. The code shape alone is not playable content.

Design: create a versioned MapContentManifest per map containing objective definitions, dependency graph, interaction registry IDs, spawn groups, extraction policy, threat ability zones, resource/shelter registries, and content revision/fingerprint. Validate cross-references before match initialization. A missing required manifest blocks match start; do not silently substitute generic content.

### MAPOBJ-004 — Objective completion currently trusts the caller of UpdateProgress to supply amount

Evidence: UpdateProgress accepts `amount` and `interactionId`, after checking Player, roster, role, objective state, and basic numeric validity. The source comment explicitly places world interaction validation in trusted adapters, but no adapter is integrated.

Impact: if an adapter passes client-selected amount or a client-generated identifier directly, progress can be fabricated. The service method is safe only behind a trusted server-owned adapter that derives progress.

Design: adapter resolves a server-owned interactable ID and action definition, validates distance, line of sight, character state, phase, role, cooldown, resource reservation, and interaction cadence, then derives amount and server-issued operation identity. UpdateProgress should be considered internal-only until that adapter exists.

### MAPOBJ-005 — Failed dependencies can strand downstream objectives

Evidence: the dependency unlock logic only unlocks when all dependencies are Completed. A dependency in Failed state leaves dependents Locked; no transitive failure or alternate route policy is represented.

Impact: a single failed optional/required node can create a softlock with no clear recovery. Match timer may later resolve a Threat victory, but players receive no explanation or recovery branch.

Design: every objective graph must declare dependency failure behavior: Block, FailDependent, UnlockAlternate, ReplaceWithFallback, or IgnoreOptional. Required paths must be proven to have at least one valid completion route under every permitted threat action and event combination. The engine must publish a blocked-path reason and operator diagnostics.

### MAPOBJ-006 — Graph validation does not prove escape reachability or map completeness

Evidence: ObjectiveService validates IDs, dependency existence, cycles, numeric progress, and definition types. It does not validate exactly one intended final escape, a reachable path to that escape, all required interaction registry references, or manifest completeness.

Impact: syntactically valid objectives can form a non-playable match graph.

Design: manifest validation must prove: one explicit outcome policy; at least one valid survivor completion path; no unreachable required node; all interaction references resolve; all objective types are supported; all failure branches are defined; final escape has a verified spatial adapter; and map content revision is immutable for the match.

### MAPOBJ-007 — Phase and event policy are not bound to objective definitions

Evidence: MatchService phases include Preparation, Active, Escalation, and FinalObjective. ObjectiveService does not store an explicit phase availability policy per objective; FailObjective supports PhaseExpired but no full event schedule is wired.

Impact: objective availability can drift from the match phase, day/night cycle, Blackout, or threat pressure. The map GDD requires day/night and a shared Blackout event.

Design: each objective declares earliest/latest phase, event prerequisites, and interruption behavior. Day/night and Blackout are server-owned environment state machines. Blackout can disable selected electronic interactions, change visibility/power, and create alternative tasks; it must never remove the only valid escape path. Disaster/Warden actions must obey the same availability graph and fairness invariants.

### MAPOBJ-008 — Win-condition semantics conflict across legacy design drafts

Evidence: the project overview says Hollow Forest's final objectives and victory conditions require further specification. The GDD says survivors win by completing objectives and escaping; threat wins if all survivors are eliminated or captured before escape. MatchService has generic SurvivorVictory/ThreatVictory/Draw/InvalidMatch and currently resolves threat victory when active survivor count reaches zero or final objective timer expires. One earlier objective contract uses "complete evacuation" and "complete forest escape objective" without defining individual escape semantics.

Impact: content, balance, rewards, and support cannot consistently explain who won or why. A single map-agnostic boolean hides map-specific semantics.

Design: each map manifest owns a versioned OutcomePolicy with predicates for survivor success, threat success, timeout, draw, cancellation, and invalid match. The shared MatchService validates and commits the policy result but does not infer map victory from objective type names.

### MAPOBJ-009 — Conflicting player-count drafts affect objective RequiredPlayers and escape capacity

Evidence: early GDD proposes 5–9 total players (4–8 survivors + one threat), while the later asymmetric multiplayer spec and architecture propose 8–12 (7–11 survivors + one threat); source configuration/readme describe 8–12. These values must not be silently mixed.

Impact: RequiredPlayers, escape capacity, map interaction concurrency, threat balance, and reward participation vary materially by roster size.

Design: owner must designate the authoritative production roster target and supported bounds. Every map manifest's RequiredPlayers and escape capacity must be derived from that approved roster policy, not stale draft values.

## Proposed objective data model

Each objective definition should include:
- ObjectiveId, MapId, ManifestRevision.
- ObjectiveType, display text localization keys.
- Dependencies and dependency-failure policy.
- Allowed phases and event conditions.
- RequiredProgress and server-defined contribution units.
- RequiredPlayers semantics and contribution window.
- RequiredItems / resource reservation policy.
- InteractableRegistryIds and spatial policy.
- Role eligibility and threat contest policy.
- Timeout/failure behavior and fallback branch.
- Reward event category (not numeric reward amount).
- Completion evidence requirements.

Each runtime objective snapshot should include:
- ObjectiveId, state, current/required progress.
- Current eligible contributors (privacy-filtered per recipient).
- Revision and timestamps.
- Blocked reason / failure reason.
- Manifest revision.
- Server-generated completion evidence reference.

## Fairness invariants

1. Threat can contest objectives but cannot permanently destroy every survivor path without an explicit match-ending rule.
2. Survivors cannot complete objectives by client-selected amount, client position, or client-reported inventory.
3. Optional objectives cannot become hidden hard prerequisites for escape.
4. Every required dependency failure has a defined fallback or terminal outcome.
5. Escape success is per-player evidence plus a map policy, not merely a completed objective flag.
6. Blackout and day/night alter pressure and available tactics, not basic server authority.
7. All match outcomes are committed once and bound to match ID + outcome-policy revision.
8. Reward calculation consumes verified contribution/outcome facts, not raw client requests.

## Deferred owner decisions

- Canonical production roster bounds: early 5–9 draft versus later 8–12 architecture.
- Whether Forgotten Valley evacuation requires all survivors, a threshold, or at least one escapee.
- Whether Hollow Forest uses the same survivor aggregate rule or a distinct rule.
- Whether escaped players can leave while others continue the match.
- Escape capacity and extraction duration.
- Exact objective chain, item requirements, map geometry, and fallback branches for each map.
- Exact Blackout frequency/duration and day/night timing.
- Whether threat victory includes capture, elimination, timeout, or a combination.
- Whether AI Threat fallback remains in V1; it appears in the GDD but is not integrated.

## Explicit non-actions

No source changed. No map assets, objective definitions, manifests, interaction adapters, escape controller, outcome policy, or UI were implemented. No tests, Studio, simulation, publishing, deployment, or playtesting occurred. This is a design and static source review only.
