# Pure Obsidian Vault Intelligence Memory — Operating System and Research Standards

**Scope:** portfolio-wide knowledge, future game concepts, shared-system intelligence and cross-project learning.  
**Authority:** Owner-directed portfolio charter and naming policy.  
**Status:** Operating standard proposal; does not override existing owner-approved governance or project authorities.

## 1. Mission

Make the vault a reliable development memory that can answer:
- What is true now?
- Why do we believe it?
- What changed and when?
- Which project/system owns the decision?
- What is reusable, and under which constraints?
- What should be built, tested, deferred or retired next?
- What evidence would change the recommendation?

The memory system should optimize retrieval, traceability and decision quality—not maximize note count.

## 2. Knowledge domains

| Domain | Owns | Must not absorb |
|---|---|---|
| Portfolio Governance | Portfolio charter, naming, decision rules, lifecycle and cross-project standards | Game-specific mechanics |
| Game Portfolio | Project identity, status, links and project IDs | Detailed specifications |
| Shared Systems | Promoted versioned reusable systems and adopter records | Unvalidated candidates or project-specific forks |
| Research & Evidence | External sources, observations, datasets, sampling and confidence | Uncited conclusions presented as facts |
| Design Intelligence | Reusable player-experience principles, patterns and design methods | Requirements for one game |
| Engineering Intelligence | Security, architecture, implementation, testing and operations patterns | Copy-ready code without constraints/provenance |
| Production Intelligence | Art/audio/animation/UI pipelines, asset lifecycle, rights and production standards | Assumed asset existence or approvals |
| Future Opportunities | Raw concepts, market signals and evaluated opportunities | Approved roadmaps or project commitments |
| Lessons & Anti-patterns | Durable outcomes, failure modes, trade-offs and transferability | Transient error transcripts |

## 3. Knowledge object types

Use the narrowest object type that describes the artifact:
- **Authority:** owner-approved policy/specification/contract.
- **Decision:** one explicit question and its recorded outcome.
- **Research source:** external source or primary evidence.
- **Observation:** dated fact seen in a specific source/build/sample.
- **Synthesis:** interpretation that cites multiple observations.
- **Hypothesis:** falsifiable claim with predicted outcomes.
- **Experiment:** protocol, sample, build, instrumentation and results.
- **Pattern:** reusable approach with assumptions and receiving-project validation.
- **Anti-pattern:** recurring failure mode with evidence and mitigation.
- **Opportunity:** unselected future product concept.
- **Asset record:** source, license, version, approval, import and usage status.
- **Audit:** bounded inspection with method, coverage, limitations and exceptions.
- **Index:** navigation only; no competing specification.

## 4. Required provenance and status

Every substantive record should make these fields explicit, using existing frontmatter conventions and adding fields only after schema validation:

| Field | Purpose |
|---|---|
| ID | Stable unique identifier where the domain uses IDs |
| Type / scope | Knowledge object type and portfolio/project/shared-system scope |
| Owner / authority | Subject authority and decision authority |
| Status | Proposed, approved, observed, tested, superseded, historical, unresolved, etc. |
| Origin | Project, source file, source URL, build, commit, dataset or interview |
| Captured / reviewed | Date of observation and last review |
| Evidence grade | Idea, sourced rationale, static review, moderated test, controlled experiment, replicated production |
| Confidence | High / medium / low with reason |
| Transferability | Directly reusable, adaptable, case study, not transferable |
| Dependencies | Upstream decisions, contracts, systems and assets |
| Revisit trigger | Date, external change or new evidence that invalidates the record |

Do not mass-rewrite existing frontmatter before the vault-wide metadata inventory establishes current schemas and YAML validity. These fields are a target contract, not an excuse to break existing notes.

## 5. Evidence grading

| Grade | Evidence | Permitted claim |
|---|---|---|
| E0 | Idea, generated concept or untested opinion | Candidate only |
| E1 | Credible source-backed rationale or documented observation | Plausible principle |
| E2 | Static source review, structured expert critique or paper/greybox design inspection | Specification/readiness finding, not player validation |
| E3 | Recorded moderated usability test or playtest | Outcome for the stated sample/build |
| E4 | Controlled experiment with predeclared outcome and analysis | Causal estimate within limitations |
| E5 | Repeated, mature production/cohort evidence | Operational confidence within the observed population |

A research source's prestige does not upgrade the grade of a project-specific claim. A literature review may support a principle, but it cannot prove Ruined Season players prefer it.

## 6. Research source card standard

Each source record should capture:
- Full title, author/organization and publication date.
- URL/DOI and retrieval date.
- Primary/secondary/tertiary source type.
- Method, sample and geography/platform.
- Main result and relevant limitations.
- Which project or portfolio question it informs.
- Exact claims supported and claims not supported.
- Freshness/revisit trigger.
- Related synthesis, hypothesis, decision and experiment.

For time-sensitive platform policies, competitor status, prices, discovery mechanics and benchmarks, create dated deltas. Do not silently edit an old snapshot to appear current.

## 7. Research synthesis standard

A synthesis must:
1. state the question and scope;
2. identify source selection/sampling method;
3. separate observed facts, interpretation and recommendation;
4. compare conflicting evidence;
5. state confidence and limitations;
6. list hypotheses and tests;
7. identify which authority could change;
8. give a next-action recommendation;
9. link all source cards and project translations.

A list of search results or generated ideas is not deep research. Deep research requires source triangulation, counter-evidence, scope limits, implications and a validation path.

## 8. Decision pipeline

**Signal → Source capture → Observation → Synthesis → Hypothesis → Prototype → Test → Owner decision → Specification → Implementation → Runtime verification → Lesson**

Stages may be skipped only with an explicit rationale. A research conclusion does not approve a requirement. A prototype does not prove production readiness. A committed module does not prove runtime correctness.

## 9. Transferability protocol

Before promoting a Ruined Season lesson:
- remove project-specific names and values;
- retain the originating project/path/commit;
- identify platform dependencies and assumptions;
- state security and privacy implications;
- classify transferability;
- list receiving-project validation;
- record whether the pattern is observed, tested or production-validated.

A future project must explicitly adopt, adapt or decline the pattern. Shared Systems promotion requires a versioned contract, owner, compatibility policy, failure model and adopter record.

## 10. Redundancy and legacy policy

Retain a legacy or apparently redundant artifact only if it serves one or more explicit purposes:
- provenance or source history;
- unique evidence or reasoning;
- owner decision history;
- active backlinks, embeds, external references or identifiers;
- compatibility with persisted data, API, imports, asset IDs or old paths;
- legal, licensing, safety or audit record;
- useful counterexample or anti-pattern;
- reproducibility of a past result.

Consolidate duplicated current explanations into one authority and point secondary records to it. Retain distinct source observations even when a synthesis cites them. Replace retired instructions with a dated redirect/status note where references may remain. Delete only after dependency checks and a recorded disposition.

## 11. Memory retrieval and maintenance

- Every index answers "where is the authority?" not "what is the specification?"
- Every project dashboard links to the current decision register, traceability matrix and next critical work.
- Every research domain has one authority/evidence map and one current navigation index.
- Every shared system has one canonical versioned specification and adopter list.
- Every lesson links to its source and receiving-project validation.
- Each review closes stale status claims or marks them unverified.
- Add a review trigger to volatile platform and market knowledge.
- Keep concise summaries; store raw source evidence separately.
- Never promote assistant-generated execution logs or generic debugging chatter as durable memory.

## 12. Future game design intake

A concept cannot enter the active portfolio merely because it is compelling. Each opportunity should state:
- player fantasy and target audience;
- core verb and repeatable loop;
- distinctive decision pressure;
- multiplayer/social shape;
- first-session proof;
- replayability source;
- platform and technical fit;
- content and live-ops burden;
- accessibility and safety risks;
- monetization fairness;
- evidence gaps and cheap prototype;
- portfolio synergies and collision risk;
- go/no-go criteria.

The Opportunity Bank remains the intake authority. The Future Game Design and Production Blueprint is the reusable project-creation template. A new project ID requires owner selection.

## 13. Current high-value intelligence priorities

1. Complete full-corpus disposition and semantic authority reconciliation.
2. Normalize research source cards and evidence grades in bounded batches.
3. Build a compact current portfolio dashboard with explicit "last verified" refs.
4. Turn the best reusable Ruined Season engineering findings into constraint-bearing lessons.
5. Build a future-concept evaluation matrix; do not prematurely start Project 002.
6. Maintain a live platform-policy refresh queue for Roblox networking, data stores, analytics, safety and monetization.
7. Establish a small set of measurable design/production experiments rather than expanding idea banks.

## 14. Related authorities
- [[Development Intelligence/Portfolio Charter and Multi-Game Operating Model]]
- [[Development Intelligence/Portfolio Knowledge Map]]
- [[Development Intelligence/Portfolio Decision Ledger]]
- [[Development Intelligence/Transferability and Lessons Library]]
- [[Development Intelligence/Reusable Implementation Patterns Catalog]]
- [[Development Intelligence/Future Game Opportunity Bank]]
- [[Development Intelligence/Future Game Design and Production Blueprint]]
- [[Development Intelligence/Pure Obsidian Vault Intelligence Memory Canonicalization and Document Lifecycle Register]]
- [[Architecture/Pure Obsidian Vault Intelligence Memory and Ruined Season Master Organization Map]]
