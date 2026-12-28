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
- **Observation:** MatchService phase timers capture a generation and verify the phase before applying delayed work. Map-vote finalization is scheduled by LobbyId without a VoteId/generation, so an older callback can invoke FinalizeVote against the current vote state. The current EndsAt guard prevents it from finalizing a replacement vote early; after the replacement's deadline, the old callback can finalize that already-expired vote.
- **Evidence:** Static source review of imported snapshot.
- **Transferability:** Adaptable pattern.
- **Lesson:** Every delayed callback should carry a stable operation ID/generation and verify it still owns the target state before mutating it.
- **Regression verification:** start vote A for Lobby L, schedule A's finalizer, cancel/finalize A, start vote B for the same L, then execute A's delayed callback before B's `EndsAt`. Assert the current deadline guard returns `VoteStillOpen` and B is unchanged. Execute A's callback again after B's `EndsAt` but before B's own callback: current source can finalize B at that point because the deadline has passed. If strict generation isolation remains the contract, assert `StaleEvent` and no mutation instead; otherwise explicitly revise the contract to deadline-only semantics. Then execute B's own callback and assert one finalization. Include lobby closure, cancellation, callback retry and destroy races.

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
- **Observation:** Current profile session locks identify JobId and ExpiresAt, but not a unique acquisition token/fence. Release and owned-session updates compare JobId. `RenewSession` checks JobId but does not reject an expired ExpiresAt; `LoadProfile` and owned-session writes capture `now` before the UpdateAsync/retry path, so a delayed callback can evaluate lease validity against stale time. A process identity alone cannot distinguish stale and newer acquisitions within the same process.
- **Evidence:** Static source review; see [[Architecture/2026-12-26 P0-K Canonical Profile Lease Mutation Reward and Shutdown Lifecycle]].
- **Transferability:** Adaptable pattern.
- **Lesson:** Design leases with per-acquisition fencing and serialized per-entity mutations. Do not copy the current JobId-only lock as a portfolio default.
- **Regression verification:** acquire token A, let its lease expire, then call RenewSession while the persisted JobId still matches; it must reject the expired acquisition rather than resurrect it. Hold an UpdateAsync transform until after expiry and verify an owned write/release cannot pass using a stale captured timestamp. Reacquire under the same JobId with token B, then replay A's stale write, renewal and release; all A operations must fail without mutating B's lease/profile. Inject delayed/unknown writes and concurrent mutations; assert one per-user FIFO preserves durable and in-memory order.

### DI-LESSON-0005 — Durable reward delivery must survive disconnects
- **Status:** Observed gap; proposed remedy not yet implemented.
- **Origin project:** Ruined Season, Project 001.
- **Origin artifacts:** Source Code/src/server/Services/RewardService.lua; Source Code/src/server/Services/PlayerDataService.lua.
- **Observation:** RewardService requires an injected RewardPolicy and calls GrantRewardTransaction. The current grant path requires a loaded owned profile session, so offline/disconnected delivery needs durable result/grant ownership and recovery semantics.
- **Evidence:** Static source review; [[Architecture/2026-12-26 P0-K Canonical Profile Lease Mutation Reward and Shutdown Lifecycle]] and the project reward lifecycle reconciliations.
- **Transferability:** Adaptable pattern.
- **Lesson:** Separate immutable result creation from per-player grant delivery; make each grant durable, idempotent and recoverable independently of an active player session.
- **Regression verification:** finalize a match while a participant is offline, fail a delivery attempt after an unknown persistence outcome, reconnect and replay the dispatcher, and submit the same grant concurrently. Assert the immutable result/plan is unchanged and each participant's grant is applied exactly once with a durable acknowledgment.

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
- **Regression verification:** assert every required service is constructed and started in dependency order; subscribe roster/profile consumers before arrival admission begins; remove a locked-roster participant before profiles finish loading and assert an explicit bounded abort/return transition (not an indefinite wait or silent kick); inject constructor/start failures and verify one cleanup/shutdown owner.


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


### DI-LESSON-0011 — Treat teleport payload as a locator, not authority
- **Status:** Platform-backed principle; current source uses this pattern.
- **Origin project:** Ruined Season, Project 001.
- **Origin artifacts:** Source Code/src/server/Services/MatchBackend.lua; Source Code/src/server/Services/MatchArrivalService.lua.
- **Observation:** The transfer sends MatchId and LobbyId in TeleportData, but admission cross-checks source place/game, reserved-server identity, roster and durable backend state before accepting the player.
- **Evidence:** Static source review; [Roblox teleport guidance](https://create.roblox.com/docs/projects/teleport); [Player join data](https://create.roblox.com/docs/reference/engine/classes/Player).
- **Transferability:** Directly reusable security principle.
- **Lesson:** Teleport payloads are client-visible and can be manipulated. Carry only non-secret lookup hints and retrieve authoritative match/player state from a trusted server-side record.

### DI-LESSON-0012 — Make DataStore transforms retry-safe and non-yielding
- **Status:** Platform-backed principle; implementation review required.
- **Origin project:** Ruined Season, Project 001.
- **Origin artifacts:** Source Code/src/server/Services/PlayerDataService.lua; Source Code/src/server/Services/MatchBackend.lua.
- **Observation:** The code uses UpdateAsync for concurrent durable changes. Roblox documents that its transform callback cannot yield and can be invoked more than once; UpdateAsync consumes read and write request budget. Failed write calls can leave the final backend state uncertain.
- **Evidence:** [Roblox DataStores](https://create.roblox.com/docs/cloud-services/data-stores); [DataStore limits and error behavior](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits).
- **Transferability:** Directly reusable engineering principle.
- **Lesson:** Keep transform callbacks deterministic, bounded and side-effect-free; make operations idempotent; budget both read/write costs; reconcile ambiguous failures with a trusted read before retrying.

### DI-LESSON-0013 — Separate acquisition cohorts when measuring discovery
- **Status:** Current platform-research finding.
- **Origin project:** Ruined Season research corpus.
- **Origin artifact:** [[Development Intelligence/Deep Research - Ruined Season Project Audit]] and existing retention atlas.
- **Observation:** Roblox's current discovery documentation defines Recommended for You (RFY) signals from users who organically join via Home. PTR and first-play bounce describe that cohort's first session; D1, D2–7 and D8–28 describe subsequent behavior of the initially RFY-acquired cohort, even if users later return through another surface. Ads, search and other acquisition sources are not interchangeable with this cohort. The current docs split first-play bounce into under-60-second and 61–180-second bands.
- **Evidence:** [Roblox Discovery](https://create.roblox.com/docs/discovery); [Retention analytics](https://create.roblox.com/docs/production/analytics/retention).
- **Transferability:** Directly reusable measurement principle.
- **Lesson:** Segment outcomes by acquisition source and cohort maturity. Do not combine visits, CCU, social views or all-source retention into a single claim about discovery performance.

### DI-LESSON-0014 — Compare custom matchmaking against platform-native matchmaking explicitly
- **Status:** Research question / adaptable design method.
- **Origin project:** Ruined Season, Project 001.
- **Origin artifact:** Source Code/src/server/Services/LobbyService.lua; Source Code/src/server/Services/MapVoteService.lua; [[Development Intelligence/Deep Research - Ruined Season Project Audit]].
- **Observation:** Ruined Season has custom host-led lobbies, private invites, readiness, map votes and reserved-server transfer. Roblox also provides a native matchmaking service with eligible-server filtering and scoring.
- **Evidence:** [Roblox matchmaking](https://create.roblox.com/docs/matchmaking).
- **Transferability:** Adaptable pattern.
- **Lesson:** Use custom matchmaking only where player-party semantics, role fairness, host control or match rules justify it. Compare a native, custom and hybrid approach against the actual product requirements; do not assume one is universally superior.

### DI-LESSON-0015 — Receipt grants need a single owner and durable idempotency
- **Status:** Platform-backed principle; integration testing pending.
- **Origin project:** Ruined Season, Project 001.
- **Origin artifacts:** Source Code/src/server/Services/MonetizationService.lua; Source Code/src/server/Services/PlayerDataService.lua.
- **Observation:** The project uses one MonetizationService receipt path and records purchase identifiers in player data. Roblox warns that unresolved receipts can be retried and concurrent callbacks can occur on multiple servers.
- **Evidence:** [MarketplaceService receipt processing](https://create.roblox.com/docs/reference/engine/classes/MarketplaceService); [Developer products](https://create.roblox.com/docs/production/monetization/developer-products).
- **Transferability:** Directly reusable pattern.
- **Lesson:** Have one receipt owner per server execution context, make each grant idempotent by PurchaseId, persist the grant before acknowledgement and test duplicate/concurrent receipt delivery. A successful local callback is not enough to prove durable grant completion.


### DI-LESSON-0016 — Test category differentiation, not category membership
- **Status:** Research-method lesson.
- **Origin project:** Ruined Season, Project 001.
- **Origin artifact:** [[Research/2026-12-26 Ruined Season Asymmetric Horror Competitive Landscape]].
- **Observation:** Forsaken and Violence District publicly describe established 1-vs-all survivor-versus-killer loops; Roblox has also highlighted Monster in the Mansion as asymmetrical survival horror. Being an asymmetric horror game is not, by itself, a unique market proposition.
- **Evidence:** Official Roblox experience pages and newsroom material linked in the competitor study.
- **Transferability:** Directly reusable strategy/research principle.
- **Lesson:** Differentiate with an experience-specific promise that players can explain and experience, then validate comprehension and preference with target users. Do not claim novelty from genre membership.

### DI-LESSON-0017 — Observe uncoached first-time players
- **Status:** Platform creator-practice evidence; adoption recommended for project testing, not yet run.
- **Origin project:** Ruined Season research; Roblox creator spotlight on 99 Nights in the Forest.
- **Evidence:** [Roblox Creator Spotlight — 99 Nights in the Forest, 31 October 2025](https://devforum.roblox.com/t/creator-spotlight-the-story-behind-99-nights-in-the-forest/4036940).
- **Observation:** The developers recommend frequent feedback and watching players use the game without developer coaching to reveal genuine points of confusion.
- **Transferability:** Directly reusable research method.
- **Lesson:** Observe first-time players without hints; record the first wrong interpretation, stalled decision, failed interaction and self-correction. Separate this from developer-led feedback interviews.

### DI-LESSON-0018 — Balance for different optimization styles
- **Status:** Creator-reported production lesson; Ruined Season application not tested.
- **Origin project:** Roblox creator spotlight / Ruined Season research.
- **Evidence:** [Roblox Creator Spotlight — 99 Nights in the Forest](https://devforum.roblox.com/t/creator-spotlight-the-story-behind-99-nights-in-the-forest/4036940).
- **Observation:** The creators describe balancing players who take slower casual routes against highly optimized players as an ongoing challenge.
- **Transferability:** Adaptable pattern.
- **Lesson:** Test the same mechanic with new/casual, coordinated, and highly optimized players. Look for dominant strategies, exploit loops and pressure on casual users before fixing balance.

### DI-LESSON-0019 — Avoid treating competitor peak scale as a reusable forecast
- **Status:** Research-method lesson.
- **Origin project:** Portfolio-wide.
- **Origin artifact:** [[Research/2026-12-26 Ruined Season Asymmetric Horror Competitive Landscape]].
- **Observation:** Public competitor visit totals, peak concurrent users, update cadence and launch velocity come from different contexts and do not identify the causal contribution of a specific mechanic or team process.
- **Transferability:** Directly reusable principle.
- **Lesson:** Use competitor scale as evidence of category visibility, not a forecast. Separate the observed fact from the mechanism hypothesis and design an experiment for the receiving project.


### DI-LESSON-0020 — Segment asymmetric balance by role, party and skill
- **Status:** Observed research signal; not a measured prevalence finding.
- **Origin project:** Ruined Season competitive research.
- **Origin artifact:** [[Research/2026-12-26 Ruined Season Asymmetric Horror Competitive Landscape]].
- **Observation:** Public Forsaken discussions include opposing claims about survivor/killer advantage and team synergies. The disagreement illustrates how aggregate win rates can hide composition and coordination effects.
- **Evidence:** Self-selected Reddit threads linked in the competitor study; they are not representative samples.
- **Transferability:** Directly reusable analytics/testing principle.
- **Lesson:** Segment asymmetric game balance by role, player experience, party size, team composition, mode, map and latency. Do not tune from a single global win-rate number or anecdotes alone.

### DI-LESSON-0021 — Design the first role experience to reduce novice exposure
- **Status:** Observed qualitative research signal; not representative.
- **Origin project:** Ruined Season competitive research.
- **Origin artifact:** [[Research/2026-12-26 Ruined Season Asymmetric Horror Competitive Landscape]].
- **Observation:** A public new-player discussion about Forsaken describes the stress of losing a first killer match and receiving hostile responses. It highlights the combination of role complexity, skill asymmetry and social treatment.
- **Evidence:** Self-selected Reddit discussion, 21 June 2025; not a prevalence estimate.
- **Transferability:** Adaptable player-onboarding principle.
- **Lesson:** Test novice experiences separately for high-responsibility roles. Measure comprehension, time to first useful action, perceived blame, social safety and willingness to try the role again. Do not solve social toxicity solely through balance changes.

### DI-LESSON-0022 — Measure network fairness separately from server correctness
- **Status:** Observed community complaint pattern; engineering test proposal.
- **Origin project:** Ruined Season competitive research.
- **Origin artifact:** [[Research/2026-12-26 Ruined Season Asymmetric Horror Competitive Landscape]].
- **Observation:** Public competitor discussions mention ping, hitbox and perceived hit-registration disagreements. The reports do not prove a technical defect but identify a likely perception risk for realtime asymmetric games.
- **Evidence:** Self-selected Reddit discussion, 26 August 2025; not representative or diagnostic.
- **Transferability:** Directly reusable multiplayer test method.
- **Lesson:** Record server-authoritative outcomes, client prediction/correction, latency, interpolation and player-perceived fairness as separate signals. Test across real network conditions before adjusting timing or hitboxes.

### DI-LESSON-0023 — Test repetition through decision variety, not content count
- **Status:** Observed qualitative signal; hypothesis for receiving projects.
- **Origin project:** Ruined Season competitive research.
- **Origin artifact:** [[Research/2026-12-26 Ruined Season Asymmetric Horror Competitive Landscape]].
- **Observation:** A public competitor post complains of repetitive rounds, slow matches and low-interest role play. One anecdote cannot establish how common this is.
- **Evidence:** Self-selected Reddit discussion, 18 September 2026.
- **Transferability:** Adaptable design-validation principle.
- **Lesson:** Measure whether each round creates meaningful decisions, role-specific agency, changing team coordination and understandable escalation. More maps, cosmetics or raw content volume do not prove that the core loop is less repetitive.

### DI-LESSON-0024 — Use community anecdotes to design tests, not to estimate prevalence
- **Status:** Research-method lesson.
- **Origin project:** Development Intelligence.
- **Origin artifact:** [[Research/2026-12-26 Ruined Season Asymmetric Horror Competitive Landscape]].
- **Observation:** Community posts can expose failure modes that official listings and aggregate metrics do not describe, but their authors and topics are self-selected.
- **Evidence:** Reddit source sample recorded in the competitor research.
- **Transferability:** Directly reusable research principle.
- **Lesson:** Convert anecdotes into hypotheses and concrete test cases. Do not describe them as representative player sentiment or infer population percentages from votes/comments.


### DI-LESSON-0025 — Preserve decision-state semantics
- **Status:** Validated governance lesson from source-record review.
- **Origin project:** Ruined Season, Project 001, and Development Intelligence portfolio organization.
- **Origin artifacts:** [[Architecture/Design Reconciliation and Owner Decisions]], [[Architecture/2026-12-26 Ruined Season Consolidated Owner Decision Brief and Approval Register]], [[Development Intelligence/Portfolio Decision Ledger]].
- **Observation:** Project 001 has a current documented baseline, older superseded drafts, candidate systems marked not adopted, and, at the original review point, 59 pending owner decisions. OD-060 was subsequently added for match structure, followed by OD-061 art-direction authority and OD-062 shared material library scope; the current register at that review point was 62 Pending / 2 Approved; the final owner approval on 27 December superseded that snapshot with 0 Pending / 64 Approved / 0 Rejected. These are different states. The reviewed owner-decision brief has zero approved and zero rejected entries; it would be incorrect to reinterpret a superseded draft or a candidate marked not adopted as an owner-denied decision.
- **Evidence:** Static review of canonical decision authorities, OD-001 through OD-059 at the original review point, the later OD-060 amendment, and the Project 001 design reconciliation.
- **Transferability:** Directly reusable portfolio governance principle.
- **Lesson:** Record the exact state and authority for every decision. Accepted, denied, pending, deferred, superseded, withdrawn, not adopted and observed are not interchangeable. Preserve the rejected option and rationale where an actual owner denial exists; never manufacture a denial from silence or a later revision.


### DI-LESSON-0026 — Keep the discovery promise consistent with the first playable experience
- **Status:** Platform-backed product principle; Ruined Season validation pending.
- **Origin project:** Ruined Season, Project 001; transferable to future games as a method.
- **Origin artifact:** [[Research/2026-12-26 Ruined Season Market and Platform Research Delta]] and [[Research/2026-12-26 Ruined Season Asymmetric Horror Competitive Landscape]].
- **Observation:** Roblox's current discovery documentation lists play-through rate and first-play bounce among the highest-priority Home Recommended for You signals. It also directs creators to use accurate genre/category information and gameplay video so players know what they are choosing. First-play bounce is evaluated in under-60-second and 61–180-second session bands for the organic Home RFY cohort.
- **Evidence:** [Roblox Creator Hub — Discovery](https://create.roblox.com/docs/discovery); [Roblox Creator Hub — Discovery FAQ](https://create.roblox.com/docs/discovery-faq); [Roblox — 15 June 2026 discovery update](https://about.roblox.com/newsroom/2026/06/optimizing-discovery-great-games-reach-millions-players-roblox).
- **Interpretation:** this makes promise accuracy and first-session clarity measurable product concerns; it does not mean every experience should force longer sessions, manipulate metadata, or optimize one algorithm signal at the expense of player value.
- **Transferability:** Directly reusable product-validation principle.
- **Lesson:** Make the title, icon, thumbnail, description, gameplay video, selected mode and first playable minutes agree. Validate what players expect before entry against what they understand and do after entry. Track the platform's defined RFY cohort separately from other acquisition sources, and use in-experience events to diagnose the first useful action, role comprehension and early friction.
- **Receiving-project validation required:** repeat the expectation/comprehension test with the receiving game's audience, modes and device mix; do not inherit Ruined Season's two-mode content.
- **Revisit trigger:** Roblox changes discovery signal definitions, or real cohort/player testing reveals a mismatch between the external promise and the in-game experience.


### DI-LESSON-0027 — Keep embodied hunters distinct from environment controllers
- **Status:** Proposed design principle; not playtest-validated.
- **Origin project:** Ruined Season, Project 001.
- **Origin artifact:** [[Games/Project 001 - Ruined Season/Design/Maps/README - V1 Map Portfolio]] and [[Architecture/Ruined Season Five-Map V1 Runtime Integration Requirements and Implementation Backlog]].
- **Date discovered:** 2026-12-27.
- **Observation:** A product can share match lifecycle and Survivor systems while using two different threat-control fantasies: an embodied hunter who moves, senses and attacks, and an environment controller who issues bounded commands to world-hazard systems.
- **Interpretation:** A shared role label does not imply shared embodiment, movement, input, targeting or effect ownership. Model controller mode explicitly in the match/map context.
- **Transferability:** Adaptable pattern.
- **Constraints:** Each receiving game must independently choose its role fantasy, trust boundary and runtime authority model.
- **Receiving-project validation required:** Prototype both controller modes and test player comprehension, fairness, accessibility and runtime lifecycle before adopting the pattern.

### DI-LESSON-0028 — Make the minimum-population path a first-class graph invariant
- **Status:** Proposed design/validation pattern; Ruined Season test not yet run.
- **Origin project:** Ruined Season, Project 001.
- **Origin artifact:** Five-map V1 map specs, design-only manifests and 1v1 greybox test plan.
- **Date discovered:** 2026-12-27.
- **Observation:** Objective graphs that rely on simultaneous participants, distinct co-contributors, trade, split timers or multiple held interactions can fail even when their dependency graph is acyclic.
- **Interpretation:** Validate a map against its minimum supported population as an explicit graph property. Sequential execution, deterministic supply recovery and non-blocking optional nodes are separate checks from DAG validity.
- **Transferability:** Adaptable pattern.
- **Constraints:** Population floor and objective semantics are project-specific. Do not copy Ruined Season's 1v1 rule into another game without owner approval.
- **Receiving-project validation required:** Run dependency, resource-softlock, route-availability and disconnect tests with the smallest legal roster.


## New lessons from the 27 December 2026 Ruined Season static research pass

These are constraint-bearing design/engineering lessons from static evidence and literature. They are not validated production standards. Each receiving project must independently test applicability.

### DI-LESSON-0029 — A vertical slice must cross the whole player-visible lifecycle
- **Status:** Observed project risk / proposed production principle.
- **Origin project:** Ruined Season, Project 001.
- **Origin artifacts:** [[Development Intelligence/Deep Research - Portfolio Intelligence Memory and Ruined Season Product Audit 2026-12-27]], [[Games/Project 001 - Ruined Season/Implementation Traceability and Release Readiness Matrix]].
- **Observation:** Broad design, source modules and contracts can coexist while the player-visible lifecycle remains unintegrated. Ruined Season's documented gaps span lobby, 1+1 admission, map loading, trusted interaction, match outcome, durable reward and return.
- **Interpretation:** Feature-by-feature module completion is a weak proxy for product readiness. A thin end-to-end slice exposes ownership and integration failures earlier.
- **Transferability:** Adaptable pattern.
- **Receiving-project validation:** define a minimal player journey and prove each authority boundary, persistence transition, failure path and user-visible result in the target runtime.

### DI-LESSON-0030 — Solo-valid objective graphs expose hidden multiplayer dependencies
- **Status:** Observed design constraint; validation pending.
- **Origin project:** Ruined Season, Project 001.
- **Origin artifacts:** OD-064; [[Games/Project 001 - Ruined Season/Design/Maps/README - V1 Map Portfolio]]; five map specifications.
- **Observation:** Every V1 map must support one Survivor and one human controller. Required objectives therefore must be sequentially completable by one Survivor, with deterministic recovery for mandatory resources and no simultaneous multi-actor gate.
- **Transferability:** Adaptable pattern.
- **Receiving-project validation:** test minimum-population graph reachability, resource availability, soft-lock recovery, failure propagation and larger-group optionality. Do not assume solo validity is appropriate for every game.

### DI-LESSON-0031 — Critical information requires cross-modal semantic parity
- **Status:** Literature-supported design principle; project proposal.
- **Origin project:** Ruined Season, Project 001.
- **Origin artifact:** [[Games/Project 001 - Ruined Season/Design/Ruined Season Experience Expansion Portfolio Proposal]] and [[Research/2026-12-26 Ruined Season Visual Audio and Retention Decision-Grade Deep Dive]].
- **Observation:** A threat state represented differently by sound, animation, VFX and UI can create unfair or contradictory player information. Audio-only or color-only critical cues exclude players and can break comprehension.
- **Transferability:** Directly reusable principle; implementation adaptable.
- **Evidence:** Asymmetric design literature and cross-platform accessibility research linked from [[Development Intelligence/Deep Research - Portfolio Intelligence Memory and Ruined Season Product Audit 2026-12-27]].
- **Receiving-project validation:** define a semantic event once, map it to every channel, test muted/mono/low-graphics/small-screen conditions and compare player interpretation.

### DI-LESSON-0032 — Gameplay telemetry should preserve event context and causal sequence
- **Status:** Research-supported principle; project measurement design pending.
- **Origin project:** Ruined Season, Project 001.
- **Origin artifact:** [[Research/2026-12-26 Player Retention Evidence Atlas and Ruined Season Measurement Plan]] and the 2025 provenance/replay research cited in [[Development Intelligence/Deep Research - Portfolio Intelligence Memory and Ruined Season Product Audit 2026-12-27]].
- **Observation:** Aggregate counts show what happened frequently but often fail to explain the chain of player decisions and authoritative state changes preceding an outcome.
- **Transferability:** Adaptable pattern.
- **Receiving-project validation:** define privacy-safe event identity, actor role, build/content version, state transition, action result, failure reason and retention purpose; test whether the resulting records answer a concrete design question.

### DI-LESSON-0033 — Controlled variation preserves replayability without sacrificing learnability
- **Status:** Research/case-study-supported design principle; project proposal.
- **Origin project:** Ruined Season, Project 001.
- **Origin artifact:** [[Games/Project 001 - Ruined Season/Design/Ruined Season Experience Expansion Portfolio Proposal]]; map portfolio; asymmetric horror research.
- **Observation:** Map iteration and bounded procedural variation can create adaptation and replay while stable landmarks, consistent rules and validated routes preserve mastery.
- **Transferability:** Adaptable pattern.
- **Receiving-project validation:** vary only parameters with known safe bounds; keep core rules and threat tells stable; measure route diversity, comprehension and replay choice rather than assuming randomness improves retention.


## Project 001 owner-decision status correction — 27 December 2026

The current Project 001 owner register is **0 Pending / 64 Approved / 0 Rejected**. OD-060 approves a two-player minimum and scaling to larger populations, while leaving exact population and role distribution parameters open. OD-061 establishes [[Art/Ruined Season Art Direction Bible]] as the adapted game-specific visual authority. OD-062 separates reusable material standards from Ruined Season-specific mapping. These remain Project 001 decisions, not portfolio defaults; future games must adopt or adapt shared standards deliberately.


## RS-IMPL-2026-12-27-01 — Separate embodied threats from environment-controller roles

- **Origin project:** Ruined Season, Project 001.
- **Origin artifact:** `enginejank-arch/Afterlife`, draft PR [#14](https://github.com/enginejank-arch/Afterlife/pull/14), branch `implementation/five-map-runtime-registration`; MapCatalog, MapLoader, RoleService, MatchService, DisasterControllerService, MonsterControllerService and MatchPlace threat-controller client.
- **Captured:** 2026-12-27.
- **Status:** Source implementation present; unverified in Luau/Roblox runtime.
- **Transferability:** Adaptable pattern; project-bound implementation; unverified.

### Pattern

Do not represent every opposing player as an embodied character merely because the match schema has one controller role. Store controller mode explicitly in the map/threat registry. Validate the mode at map load and controller initialization:
- embodied hunters require a physical server-authored threat spawn;
- environment operators require a server-authored controller anchor and must not be teleported to a monster spawn.

Publish a sanitized ability catalog from the server's initialized match context. The client receives only ability IDs, allowed regions/phases and authored display timing, then submits intent (ability ID, selected region ID and opaque nonce). The server retains authority over role, phase, cooldown, target allowlist, idempotency and effect creation.

### What transfers

This separation is useful in asymmetric games where the opposing role may be a creature, vehicle operator, director, weather system, trap network or other non-embodied controller. It prevents map-loading assumptions from leaking into role identity and reduces the amount of trusted client input.

### Limitations and evidence

The Ruined Season implementation currently covers three embodied monster pairings and two environment-controller pairings. The controller anchor is retained in server map context; a final player-facing staging policy is still open. The client control panel is a first functional surface, not a validated final HUD. No Luau parser, Roblox Studio, multiplayer, touch/gamepad, publish or deployment test has been run. Do not treat the pattern as production-proven until those checks pass.


## RS-IMPL-2026-12-28-02 — Prototype map generation with fail-closed promotion

- **Origin project:** Ruined Season, Project 001.
- **Origin artifacts:** `enginejank-arch/Afterlife` draft PR [#16](https://github.com/enginejank-arch/Afterlife/pull/16), Studio-only five-map greybox generator, semantic validator, MapLoader readiness guard and regression test.
- **Captured:** 2026-12-28.
- **Status:** Source implementation present; Studio execution and runtime behavior unverified.
- **Transferability:** Reusable workflow pattern; game-specific implementation.

### Pattern

Generate early map blockouts from stable region/objective manifests, but isolate them from production runtime:
- Keep prototype output in a Studio-only Workspace folder rather than production ServerStorage.
- Tag every generated model `PrototypeOnly`, `RuntimeReady=false`, version fields TBD and numeric tuning unapproved.
- Make runtime MapLoader independently reject non-ready catalog entries and prototype-marked templates.
- Validate stable region/objective/ability IDs, exact dependency edges, acyclic objective graphs, route graph connectivity, region-to-landmark/hazard identity and opening review volumes.
- Preserve a human Studio gate for physical collision, path walkability, solo traversal, counterplay, accessibility and performance.

### Limitation

A connected metadata graph does not prove that 3D routes physically connect or that a map is fair/playable. Generated geometry remains provisional until inspected and traversed in Studio. Never turn on RuntimeReady solely because the generator/validator reports structural success.
