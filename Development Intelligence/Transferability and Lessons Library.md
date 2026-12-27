# Transferability and Lessons Library

**Purpose:** capture reusable knowledge without leaking one game's requirements into another.  
**First case-study source:** [[Games/Project 001 - Ruined Season/README - Project 001]].

## Transferability classes
| Class | Meaning | Reuse rule |
|---|---|---|
| Directly reusable | General mechanism with evidence of portability and no hidden project assumptions | May be adopted after compatibility and security review |
| Adaptable pattern | Underlying principle transfers, but APIs, constraints or implementation must change | Reuse the principle, redesign the implementation |
| Project-specific case study | Useful evidence of a success, failure, trade-off or design context | Study; do not copy as a default |
| Not transferable without redesign | Depends on a specific game's mechanics, audience, platform configuration, data model or architecture | Do not reuse as-is |

## Lesson record template
### [LESSON-ID] — [Short title]
- **Status:** Observed / validated / disputed / superseded
- **Origin project:**
- **Origin artifact:** vault path, code path, commit/version
- **Date discovered:**
- **Context and conditions:**
- **Observation:**
- **Evidence:** direct source, test, measurement, user research or documented incident
- **Interpretation:** distinguish fact from inference
- **What worked / failed:**
- **Why it matters:**
- **Transferability:** one of the four classes above
- **Constraints and non-goals:**
- **Receiving-project validation required:**
- **Related accepted/denied decisions:**
- **Revisit trigger:**

## Initial review lenses
1. Game design: player motivation, clarity, agency, pacing, fairness, replayability.
2. Multiplayer: trust boundaries, concurrency, matchmaking, lifecycle, disconnect/rejoin.
3. Persistence/economy: ownership, atomicity, idempotency, recovery, exploit resistance.
4. Client experience: input, latency, accessibility, feedback, device constraints.
5. Content: map authoring, manifests, validation, audio/visual budgets, iteration.
6. Production: source control, build reproducibility, review gates, asset provenance.
7. Operations: analytics, incident response, rollout, moderation, privacy and release.
8. Research: evidence quality, sample bias, time sensitivity, hypotheses and measurement.

## Guardrail
A pattern is not reusable merely because its name sounds generic. Every promotion must state what assumptions it depends on, what it excludes, and what a receiving project must verify independently.

## Initial Ruined Season lessons extracted from static evidence

These are initial learning records, not portfolio standards. Their provenance is Project 001's imported source snapshot and the official platform references in [[Development Intelligence/Deep Research - Ruined Season Project Audit]].

### DI-LESSON-0001 — Treat client requests as untrusted input
- **Status:** Observed; platform guidance supports the principle.
- **Origin project:** Ruined Season, Project 001.
- **Origin artifact:** Source Code/src/server/Services/WaitingRoomServer.lua.
- **Observation:** The waiting-room adapter uses an allowlisted action schema, rejects unknown request keys, checks profile readiness, applies per-action rate limits and delegates state ownership to server services.
- **Evidence:** Static source review; [Roblox client-server boundary guidance](https://create.roblox.com/docs/scripting/security/client-server-boundary); [security tactics](https://create.roblox.com/docs/scripting/security/security-tactics).
- **Transferability:** Directly reusable as a security principle.
- **Constraints:** Each receiving game must validate its own action permissions, value ranges, object ownership, proximity, rate and state transitions.

### DI-LESSON-0002 — Guard delayed work with a generation or immutable operation identity
- **Status:** Observed pattern plus identified gap.
- **Origin project:** Ruined Season, Project 001.
- **Origin artifacts:** Source Code/src/server/Services/MatchService.lua; Source Code/src/server/Services/MapVoteService.lua; Source Code/src/server/Services/WaitingRoomServer.lua.
- **Observation:** MatchService phase timers capture a generation and verify the phase before applying delayed work. Map-vote finalization is scheduled by LobbyId without a VoteId/generation, so an older delayed callback can target a newer vote for the same lobby.
- **Evidence:** Static source review of imported snapshot.
- **Transferability:** Adaptable pattern.
- **Lesson:** Every delayed callback should carry a stable operation ID/generation and verify it still owns the target state before mutating it.

### DI-LESSON-0003 — Validate dependency graphs before execution
- **Status:** Observed.
- **Origin project:** Ruined Season, Project 001.
- **Origin artifact:** Source Code/src/server/Services/ObjectiveService.lua.
- **Observation:** Objective initialization validates dependency existence and detects cycles before creating match objective state.
- **Evidence:** Static source review of imported snapshot.
- **Transferability:** Adaptable pattern.
- **Constraints:** The receiving project must define its own graph semantics, cycle policy, error propagation and runtime update model.

### DI-LESSON-0004 — A lease needs acquisition identity, not only process identity
- **Status:** Observed risk; corrective design remains proposed, not implemented.
- **Origin project:** Ruined Season, Project 001.
- **Origin artifact:** Source Code/src/server/Services/PlayerDataService.lua.
- **Observation:** Current profile session locks identify the owning JobId and expiry, but not a unique acquisition token/fence. Release and owned-session updates compare JobId. A process identity alone cannot distinguish stale and newer acquisitions within the same process.
- **Evidence:** Static source review; see [[Architecture/2026-12-26 P0-K Canonical Profile Lease Mutation Reward and Shutdown Lifecycle]].
- **Transferability:** Adaptable pattern.
- **Lesson:** Design leases with per-acquisition fencing and serialized per-entity mutations. Do not copy the current JobId-only lock as a portfolio default.

### DI-LESSON-0005 — Durable reward delivery must survive disconnects
- **Status:** Observed gap; proposed remedy not yet implemented.
- **Origin project:** Ruined Season, Project 001.
- **Origin artifacts:** Source Code/src/server/Services/RewardService.lua; Source Code/src/server/Services/PlayerDataService.lua.
- **Observation:** RewardService requires an injected RewardPolicy and calls GrantRewardTransaction. The current grant path requires a loaded owned profile session, so offline/disconnected delivery needs durable result/grant ownership and recovery semantics.
- **Evidence:** Static source review; [[Architecture/2026-12-26 P0-K Canonical Profile Lease Mutation Reward and Shutdown Lifecycle]] and the project reward lifecycle reconciliations.
- **Transferability:** Adaptable pattern.
- **Lesson:** Separate immutable result creation from per-player grant delivery; make each grant durable, idempotent and recoverable independently of an active player session.

### DI-LESSON-0006 — Separate persistent state from ephemeral coordination
- **Status:** Platform-backed principle.
- **Origin project:** Ruined Season research and Roblox platform guidance.
- **Evidence:** [Roblox DataStoreService guidance](https://create.roblox.com/docs/cloud-services/data-stores); [MemoryStoreService guidance](https://create.roblox.com/docs/cloud-services/memory-stores).
- **Transferability:** Directly reusable as a platform design principle, but platform APIs and constraints must be revalidated for each project.
- **Lesson:** Durable cross-session player state and short-lived high-throughput cross-server coordination are different storage problems.

### DI-LESSON-0007 — A committed bootstrap is not proof of a composed runtime
- **Status:** Observed.
- **Origin project:** Ruined Season, Project 001.
- **Origin artifacts:** Source Code/src/match/MatchPlaceBootstrap.server.lua; Source Code/src/server/Services/MatchRuntimeService.lua; Source Code/src/server/Services/MatchService.lua.
- **Observation:** MatchRuntimeService and MatchService exist, but MatchPlaceBootstrap does not construct or start them or their required gameplay dependency graph.
- **Evidence:** Static source review; [[Development Intelligence/Deep Research - Ruined Season Project Audit]].
- **Transferability:** Project-specific case study with an adaptable engineering lesson.
- **Lesson:** Track the full composition root and dependency graph; do not infer runtime integration from module presence.


### DI-LESSON-0008 — Public popularity proxies are not retention
- **Status:** Research-method lesson.
- **Origin project:** Ruined Season research corpus.
- **Origin artifact:** Research/2026-12-26 Player Retention Evidence Atlas and AFTERLIFE Measurement Plan.
- **Observation:** Visits, peak CCU, favorites, likes, video views and session length do not substitute for cohort return behavior.
- **Evidence:** Existing vault retention atlas; [Roblox retention analytics](https://create.roblox.com/docs/production/analytics/retention).
- **Transferability:** Directly reusable research principle.
- **Lesson:** Define cohorts, denominators, maturity windows and event semantics before evaluating retention or claiming a causal uplift.

### DI-LESSON-0009 — Creative rankings are triage, not player preference
- **Status:** Research-method lesson.
- **Origin project:** Ruined Season research corpus.
- **Origin artifact:** Visual/audio idea banks and ranked audits linked from [[Research/00 - Deep Research Navigation]].
- **Observation:** The corpus contains broad prompt banks and heuristic-ranked creative concepts, but the scores are editorial prioritization, not user-tested preference or measured retention impact.
- **Evidence:** [[Research/2026-12-26 Maximum Research Swarm Synthesis]].
- **Transferability:** Directly reusable research principle.
- **Lesson:** Treat generated ideas as candidates. Validate with target players, device constraints, accessibility review and explicit production criteria before promotion.

### DI-LESSON-0010 — Preserve project boundaries while reusing methods
- **Status:** Owner-directed portfolio rule.
- **Origin project:** Development Intelligence portfolio migration.
- **Origin artifact:** [[Development Intelligence/Official Project Rename and Development Intelligence Policy]] and [[Development Intelligence/README - Development Intelligence]].
- **Observation:** A multi-game portfolio can reuse methods, patterns and evidence without inheriting one game's mechanics, architecture, art direction or requirements.
- **Evidence:** Owner-approved [[Development Intelligence/Portfolio Decision Ledger]] entries and the master rules.
- **Transferability:** Directly reusable portfolio governance principle.
- **Lesson:** Transfer the validated principle, not the source project's entire implementation or assumptions. The receiving game must make an explicit adoption/adaptation/decline decision.
