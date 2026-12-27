# Portfolio Game Design and Validation Framework

**Scope:** Current and future games in the Development Intelligence portfolio  
**Status:** Proposed portfolio framework; project-specific approval remains separate  
**Purpose:** Reuse disciplined development methods without copying Ruined Season's mechanics, architecture or requirements into future games.

## 1. Core rule

Reuse the quality of the development process, not the first game's content. Ruined Season is a case study. Its 1v1 minimum, maps, controllers, Roblox architecture, art direction and economy are not portfolio defaults. Each receiving game makes an explicit adopt / adapt / decline decision.

## 2. Concept-to-release lifecycle

| Stage | Required output | Exit evidence |
|---|---|---|
| Opportunity | Idea card, player fantasy, unknowns | No premature Project ID or commitment |
| Research | Dated sources, competitor map, evidence/assumption split | High-impact unknowns identified |
| Concept | One-sentence promise, core loop, differentiator | Players can explain what they do and why it differs |
| Selection | Owner decision, Project ID, scope and non-goals | Explicit selection |
| Experience blueprint | Roles, loops, session arc, content grammar, validation plan | Coherent, bounded, testable design |
| Risk prototype | Smallest test of riskiest assumption | Supported / rejected / inconclusive result |
| Vertical slice | Integrated representative experience | One end-to-end session meets acceptance gates |
| Production | Versioned content and source integration | Each package passes tests and compatibility checks |
| Release readiness | Build, security, operations, rights and release evidence | All gates and owner sign-off |
| Live operations | Cohort reviews, incidents, update hypotheses | Safe operation, rollback and support paths |
| Archive / transfer | Final disposition and lessons | History preserved; learning classified |

A prototype is not a vertical slice; a vertical slice is not a release; a release is not proof of long-term product health.

## 3. Concept quality test

Before selection, define: player situation, fantasy, repeated verbs, nearest alternatives, platform fit, reason to return, first-session proof, smallest falsifying test, major risks and explicit non-goals. If a concept is only explainable through a list of features, content volume or monetization promises, it is not ready.

## 4. Research and evidence discipline

Classify claims as primary platform evidence, direct user evidence, project telemetry, independent industry research, competitor observation, community discussion or creative hypothesis. For every material claim record source, date, sample/denominator, scope, exclusions, fact vs interpretation, confidence and revisit trigger.

Visits, peak CCU, likes and video views are not cohort retention. Competitor anecdotes reveal test ideas, not population prevalence. Keep platform-level measures, third-party benchmarks and project telemetry separate.

For competitor work, capture player promise, core verbs, first-session structure, social design, progression, content cadence, monetization boundaries, creator moments, negative feedback themes, testable patterns and non-transferable assumptions.

## 5. Experience blueprint standard

Every selected game should have one canonical blueprint covering:
1. Premise, player promise, platform and intended audience.
2. Experience pillars and non-goals.
3. Roles, verbs and asymmetry.
4. Core loop, session arc, success/failure/recovery/return.
5. Content grammar and variation.
6. Progression, mastery, collection and social systems.
7. Accessibility, input, device and performance.
8. Trust, fairness, safety, privacy and moderation.
9. Monetization hypotheses (approval not implied).
10. Analytics and validation.
11. Production/asset needs.
12. Risks and owner decisions.
13. Ordered roadmap with testable exits.

The blueprint synthesizes; detailed authorities own exact mechanics, values, schemas and API contracts.

## 6. Validation ladder

- **Paper design:** expose ambiguity in roles, objectives and counterplay; does not prove fun.
- **Greybox:** test navigation, route graph, objective order, minimum roster, cover, resource fallbacks, workload and accessibility.
- **Risk prototype:** isolate the one or two assumptions most likely to invalidate the concept.
- **Vertical slice:** prove composition root, input, UI, authority, session/persistence, assets and recovery as one representative experience.
- **Human evaluation:** when authorized, combine uncoached first-time observation with structured follow-up. Record context without unnecessary personal data. Coached completion is not discoverability proof.

## 7. Minimum viable configuration and fairness

Each game defines its minimum roster, supported devices, session lifecycle and critical completion path. Test the minimum first. Where solo work is claimed, prove sequential completion and fallback acquisition. Where cooperation is required, prove the minimum group can form and recover from disconnects. The minimum roster is always a game-specific owner decision.

## 8. Shared-system adoption

A game can adopt, configure, extend through an adapter or decline a shared system. Before adoption, identify use case, pin contract/version, inspect data/security ownership, dependencies, failure behavior, platform fit, accessibility, privacy, rights and performance; then validate in the receiving project. Promotion to portfolio standard requires provenance, evidence, owner approval and an independent validation path.

## 9. Technical and content ownership

Every game maintains a canonical source boundary, composition/dependency register, explicit mutable-state owners, versioned contracts, reproducible tests, build/asset manifests, durable transaction recovery and rollback/migration plans.

Every asset records stable ID, owner, specification/source, creator/provenance, rights, approval/revision, dependencies, target platform, performance/readability budget, accessibility equivalent, import/runtime mapping and verification. A brief is not an asset; a prototype is not runtime integration.

## 10. Release and live operations

Release evidence includes reproducible build, static checks, automated/integration tests, failure recovery, platform security/configuration, supported-device performance, moderation/support, privacy/retention/deletion, third-party rights, receipt/reward recovery where applicable, rollback authority and owner release approval.

For substantial updates, record hypothesis, cohort, baseline, change, outcome, side effects and next decision. Peak concurrency or revenue alone does not define success.

## 11. Future project blueprint template

A selected game receives: Project ID/home/index; experience blueprint; decision/risk register; design and architecture indexes; shared-system adoption register; canonical source folder and source manifest; content/production indexes; research source register; test/QA and telemetry plan; release readiness matrix; history and lessons handoff.

Ideas remain in the opportunity bank until owner selection. Do not assign Project IDs prematurely.

## 12. Current case study

[[Games/Project 001 - Ruined Season/Design/Ruined Season Experience Blueprint and V1 Design Roadmap]] applies this framework to Project 001. It is a proposal synthesis aligned with OD-063/OD-064, not implementation or release authorization.

Related:
- [[Development Intelligence/Portfolio Charter and Multi-Game Operating Model]]
- [[Development Intelligence/Portfolio Knowledge Map]]
- [[Development Intelligence/Transferability and Lessons Library]]
- [[Development Intelligence/Reusable Implementation Patterns Catalog]]
- [[Development Intelligence/Future Game Opportunity Bank]]
- [[Development Intelligence/Creative Production and Code Index]]
- [[Architecture/Pure Obsidian Vault Intelligence Memory Vault-Wide Review Workboard]]

## Change history
| Date | Change | Authority |
|---|---|---|
| 2026-12-27 | Proposed portfolio lifecycle, evidence, blueprint, validation and release method. | Development Intelligence proposal |
