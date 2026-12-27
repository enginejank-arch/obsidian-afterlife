# Deep Research — Portfolio Intelligence Memory and Ruined Season Product Audit

**Review date:** 2026-12-27  
**Scope:** Pure Obsidian Vault Intelligence Memory; portfolio operating model; Project 001 — Ruined Season; product, design, market, research, technical, production and validation boundaries.  
**Status:** Research synthesis and recommendations. No owner decisions, runtime implementation, tests, playtests, publishing or monetization approvals are created by this document.  
**Authority:** The Obsidian vault remains the single source of truth. This note is a synthesis, not a replacement for subject authorities.

## 1. Executive assessment

The portfolio has a strong foundational governance model and a large body of research. Its next constraint is not idea generation. It is **knowledge quality, traceability, decision throughput and evidence closure**. The same is true of Ruined Season: five-map design breadth, generated asset libraries and architecture handoffs are substantial, but the integrated runtime and validated player experience lag behind the design surface.

The best next move is to convert existing knowledge into a smaller number of high-utility canonical artifacts:
1. one authority per subject;
2. evidence-linked research conclusions;
3. explicit decision questions;
4. testable design hypotheses;
5. a narrow sequence of end-to-end implementation slices;
6. reusable lessons that carry their constraints and proof grade.

Do not increase the number of idea inventories unless they produce a concrete design, experiment, decision or reusable lesson.

## 2. Portfolio intelligence memory: findings

### 2.1 Strengths already present
- The owner-directed charter clearly separates portfolio intelligence, project-specific requirements and centrally governed shared systems.
- The vault is explicitly the single source of truth; GitHub is the synchronization/version-control channel.
- The portfolio has a decision ledger, knowledge map, reusable implementation patterns, transferability library, opportunity bank and lifecycle register.
- The system already distinguishes owner approval, proposals, committed source, static review and runtime verification.
- Ruined Season is a valuable first case study, but its modules and requirements are not automatically portfolio standards.

### 2.2 Structural weaknesses to address
- **Research proliferation:** multiple dated deltas, broad syntheses, ranking audits, idea banks and legacy source archives make discovery expensive. This is useful history but poor if a reader cannot identify the current decision-grade source in under a minute.
- **Repeated executive summaries:** many handoffs repeat the same gap lists. Keep those snapshots as dated evidence; centralize the live blocker list in a single project dashboard/traceability matrix.
- **Authority ambiguity across roots:** Project 001's project-local indexes exist, but its crosswalk confirms that root-level subject folders still contain canonical authorities. This is a deliberate staged boundary, not a finished physical migration.
- **Status drift:** static audits are dated snapshots. A later source change can invalidate them without changing the prose. Every status claim needs a source ref and review date.
- **Idea volume without validation:** 1,000-item generated audio and visual inventories are ideation pools, not 1,000 independent research findings or production-ready assets.
- **Shared-system overreach risk:** generic names do not prove portability. Promote a pattern only after documenting assumptions, threat model, interfaces, operational cost and a receiving-project test.
- **Memory noise:** transient coding errors, repeated tool logs and assistant execution chatter should not be promoted unless they expose a durable failure mode, invariant, security issue or decision rationale.

### 2.3 Recommended memory architecture

Use five linked knowledge layers:

1. **Canonical knowledge:** approved policy, current specifications, contracts, architecture, project decisions and adopted shared systems.
2. **Evidence:** dated sources, measurements, tests, code snapshots, interviews, competitor observations and asset provenance.
3. **Synthesis:** conclusions that cite evidence, show uncertainty and name affected authorities.
4. **Experiments:** hypotheses, protocol, cohort/sample, build, instrumentation, outcome and limitations.
5. **History:** superseded decisions, legacy paths, imported source, rejected concepts and migration records.

A note can belong to more than one layer through links, but it must have one owning subject and one lifecycle status.

### 2.4 Knowledge utility score (triage aid, not automatic deletion)

Score each note qualitatively on:
- authority value;
- evidence/provenance value;
- unique information not represented elsewhere;
- active dependency/backlink value;
- reuse potential;
- freshness requirement;
- maintenance burden.

Recommended dispositions:
- **Keep canonical:** authoritative and current.
- **Keep evidence:** unique provenance, source or historical observation.
- **Keep compatibility:** external/backlink/identifier dependency.
- **Consolidate:** repeated material can be summarized without losing unique facts.
- **Supersede:** newer authority exists; old reasoning remains accessible.
- **Retire:** no unique evidence, no active links/dependencies, no decision relevance, no compatibility need; record reason.
- **Unresolved:** cannot safely determine disposition.

Never auto-delete by filename, age, low word count, duplicate title or apparent redundancy.

## 3. Ruined Season: product and market synthesis

### 3.1 Product premise
Ruined Season's strongest differentiator hypothesis is the pairing of two distinct player-controlled threat fantasies:
- **Monster survival:** a physical predator creates pursuit, tracking, deception or committed-attack pressure.
- **Disaster survival:** a human controller directs environmental pressure through bounded systems; the environment, not a humanoid hunter, is the antagonist.

This is stronger than five themed maps using one identical objective loop. It is also more expensive: each pillar requires distinct controller interfaces, counterplay grammar, map validation and role onboarding.

### 3.2 Competitive landscape
The Roblox asymmetrical horror category already contains recognizable 1-vs-all structures. Public competitor descriptions show familiar combinations of one killer, survivor teams, objectives, escape/survival conditions and scarce counterplay. Therefore:
- "asymmetrical horror" alone is not differentiation;
- crafting/resources/objectives alone are not differentiation;
- threat identity, player agency, clarity, social storytelling and the two-pillar contrast are the hypotheses worth testing;
- public CCU, visits, likes, update dates and creator views are discovery/attention proxies, not cohort retention or satisfaction.

Competitor research is directional desk research. Public descriptions do not establish market share, player sentiment, retention causality or the superiority of any mechanic.

### 3.3 Research-supported design principles
- **Asymmetry is multidimensional.** Evaluate differences in abilities, challenge, interface, information, investment, goals/responsibility, interdependence and timing—not just role health/damage.
- **Maps need authored readability plus bounded variation.** Fixed topology supports mastery; controlled variation in routes, objectives, resources or threat opportunities can preserve adaptation without making navigation arbitrary.
- **Information must be fair across channels.** Critical threat/action states need consistent visual, audio and UI signals. Accessibility alternatives must preserve equivalent actionable information.
- **First-session comprehension is a product feature.** Players should identify their role, immediate objective, threat signal and available counterplay before being asked to optimize.
- **Telemetry should preserve causality.** Event sequences and player decisions are more useful than aggregate counts alone. Record event identity, authoritative state transition, context, outcome and build version.
- **Retention claims require cohorts.** D1/D7/D30, first-play bounce and play days are distinct measures. Public popularity signals cannot substitute for owner-only cohort analytics.
- **Replayability should come from decisions, not confusion.** Variation should alter meaningful choices while keeping rules legible.

### 3.4 Five-map content architecture
| Map | Threat grammar | Survivor decision focus | Principal risk to validate |
|---|---|---|---|
| Hollow Forest / Warden | Sensory tracking, traps, committed pursuit | Route discipline, stealth, facility restoration | Tracking feels omniscient or mandatory stealth is opaque |
| Rookery Fairgrounds / Bellman | Sound deception and predictive misdirection | Verify signals, choose trustworthy routes | False cues feel arbitrary or inaccessible |
| Ashglass Foundry / Breaker | Heavy committed attacks and industrial lanes | Timing, cover, spatial discipline | Heavy attacks create unavoidable kill zones |
| Forgotten Valley / Tempest | Storm, flood, power and infrastructure pressure | Forecast, repair, shelter, reroute | Hazard control becomes invisible or unavoidable |
| Cinderline Ridge / Wildfire | Wind, fuel, fire perimeter and smoke | Firebreak, water, route management | Smoke obscures required information or seals all exits |

The two disaster maps should not simply be storm and fire visual variants; their verbs, resource chains and controller decisions must remain distinct. The three monster maps likewise need distinct threat grammars, not only different attack animations.

### 3.5 Mandatory 1v1 design implications
OD-064 establishes one Survivor plus one human controller as the minimum supported match start on every map. This has major implications:
- every mandatory task must be sequentially completable by one Survivor;
- no simultaneous plate holding, multiple-key-carrier requirement or mandatory multi-person revive;
- every required resource needs a deterministic recovery path;
- hazards must not permanently seal every route;
- role UI must teach two different controller modes;
- controller action budget must create pressure without overwhelming a single Survivor;
- the game must remain interesting without assuming teammates or social coordination.

This is a design constraint, not approval of match duration, max players, win conditions or numerical tuning.

## 4. Technical readiness: critical gaps from the current static matrix

The existing implementation traceability matrix and dated source audits identify the following blockers:
1. Lobby policy still enforces legacy 8–12-player behavior and does not satisfy the 1+1 minimum.
2. Map vote, MapLoader, MatchService and ObjectiveService recognize only Forgotten Valley and Hollow Forest.
3. MatchPlace bootstrap does not compose/start the full runtime service graph.
4. Profile leases are JobId-scoped rather than uniquely fenced per acquisition; per-user write/cache publication ordering is not serialized.
5. Match transfer persistence ownership and ambiguous-write recovery require a single authoritative contract.
6. Objective progress lacks a complete trusted world-interaction adapter validating object identity, role, phase, range and other interaction constraints.
7. Individual escape and immutable result/reward/return delivery are not complete end-to-end.
8. Inventory, resource, crafting, shelter, combat, survivor-state and threat-ability runtime systems are missing or prototype-only.
9. Production client/shared runtime folders are absent; UI/audio modules are prototypes.
10. Five map design manifests are not consumed by a runtime compiler/loader; map versions and controller mode are not fully represented in runtime context.
11. Monetization catalog is intentionally empty and receipt behavior is not release-verified.
12. No Studio/runtime/playtest evidence establishes a functional V1.

The right sequence is not "finish all five maps". First prove one complete vertical slice through lobby → 1+1 admission → one map → trusted interaction → match outcome → durable result/reward → return. Then add a second pillar slice to prove the environmental controller architecture is genuinely distinct. Only then scale content.

## 5. Recommended production sequence

### Gate A — Contract and authority closure
- Resolve the minimum 1+1 policy across lobby, transfer, arrival, role and runtime.
- Resolve controller-mode ownership and map context.
- Resolve objective interaction trust boundary, individual escape and match result semantics.
- Resolve persistence lease fencing, ordering and recovery.
- Freeze only the minimum contracts required for the first vertical slice.

### Gate B — One monster vertical slice
- Hollow Forest, Warden and one Survivor.
- One required objective chain, one optional branch, one deterministic resource route, one shelter/recovery choice, one final escape.
- Fully wired server authority, production client feedback, reconnect/disconnect behavior and durable outcome.
- No need to finish every animation, cosmetic or generated asset first.

### Gate C — One disaster vertical slice
- Forgotten Valley or Cinderline Ridge with a command-only human controller.
- Forecast → hazard opportunity → Survivor response → persistent world-state consequence.
- Validate that the disaster controller is not implemented as a conventional monster avatar.
- Compare comprehension, fairness and decision density against the monster slice.

### Gate D — Add map variants by proof
- Rookery tests deception/information asymmetry.
- Ashglass tests committed heavy-attack/counterplay grammar.
- Cinderline tests wildfire/fuel/wind/smoke simulation.
- Each map must pass geometry, solo objective, spawn safety, deterministic recovery, controller fairness and accessibility gates.

### Gate E — Product and live operations
- First-session funnel, D1/D7/D30 cohorts, friend/party return, mode selection and map-level failure reasons.
- Moderation, safety, privacy, support and incident processes.
- Monetization only after explicit scope, fairness review, receipt ownership and delivery tests.
- Update cadence follows production capacity and player evidence, not a copied competitor schedule.

## 6. Research gaps and next studies
- Moderated first-session tests with players unfamiliar with the game.
- 1v1 balance and controller agency in both pillars.
- Bellman deception comprehension and accessibility parity.
- Wildfire and flood hazard readability under low graphics/mobile constraints.
- Map topology traversal, soft-lock and route availability tests.
- Player understanding of individual escape versus team outcome.
- Friend-group and solo queue experience; population assumptions remain unresolved.
- Platform-specific performance and UI/input research.
- Current official Roblox documentation recheck before implementation of networking, persistence, analytics, safety or monetization.
- Competitor refresh with dated source capture and clear sampling method.

## 7. Evidence and external references

The following sources inform principles, not Ruined Season-specific outcomes:
- Harris et al., *A Best-Fit Framework and Systematic Review of Asymmetric Gameplay in Multiplayer Virtual Reality Games* (Frontiers, 2021): https://www.frontiersin.org/journals/virtual-reality/articles/10.3389/frvir.2021.694660/full
- *Asymmetric VR Game Subgenres: Implications for Analysis and Design* (Multimodal Technologies and Interaction, 2024): https://www.mdpi.com/2414-4088/8/2/12
- *Crafting an Asymmetric Multiplayer Horror Experience in Dead by Daylight* (Game Developer): https://www.gamedeveloper.com/design/crafting-an-asymmetric-multiplayer-horror-experience-in-i-dead-by-daylight-i-
- Ritger, *Hallow Realm: Asymmetric Multiplayer Horror Game & Level Design* (production case study; map adaptation and iterative blockout): https://bertoritger.com/portfolio/hallowrealm-warehouse-scale-multiplayer-vr-horror/
- *Using Provenance and Replay for Qualitative Analysis of Gameplay Sessions* (Entertainment Computing, 2025): https://www.sciencedirect.com/science/article/pii/S1875952124001460
- Codick et al., *One Game, Multiple Platforms: Enhancing Usability and Accessibility in Dead by Daylight* (2024): https://journals.sagepub.com/doi/10.1177/10711813241275906
- *Reimagining Infrastructure for Video Game Accessibility: Access Profiles* (Frontiers, 2026): https://www.frontiersin.org/journals/computer-science/articles/10.3389/fcomp.2026.1823366/full
- Roblox Creator Hub retention/discovery, networking, security and data-store guidance: recheck official live documentation at implementation time; the vault's dated source cards remain the provenance record.

## 8. Confidence and limitations

- High confidence: the repository's current design/architecture/source gap statements where corroborated by current vault documents and static source audits.
- Moderate confidence: general asymmetric-design, map iteration, accessibility and telemetry principles supported by cited literature/case studies.
- Low confidence: market differentiation, likely retention impact, optimal session duration, player-count preference and monetization potential; these require Ruined Season-specific player evidence.
- Not established: functional runtime, operational reliability, player satisfaction, retention, revenue, market fit or release readiness.

## 9. Owner decisions required before promotion
- Art-direction authority and scope.
- Maximum match population and role ratio beyond the 1+1 floor.
- Match win/loss, elimination, downed/revive and individual escape semantics.
- Exact match phases/timing and controller action economy.
- Map-specific objective graphs, item recipes, buildables and balance values.
- Client/device support and accessibility defaults.
- Monetization scope, product catalog and economy policy.
- Authorization to execute Studio tests, playtests and release activities.

## 10. Canonical follow-through
- [[Development Intelligence/Portfolio Knowledge Map]]
- [[Development Intelligence/Portfolio Dashboard]]
- [[Development Intelligence/Transferability and Lessons Library]]
- [[Development Intelligence/Future Game Design and Production Blueprint]]
- [[Games/Project 001 - Ruined Season/Project 001 Subject Authority Crosswalk]]
- [[Games/Project 001 - Ruined Season/Implementation Traceability and Release Readiness Matrix]]
- [[Games/Project 001 - Ruined Season/Design/Maps/README - V1 Map Portfolio]]
- [[Architecture/Ruined Season Five-Map V1 Runtime Integration Requirements and Implementation Backlog]]
