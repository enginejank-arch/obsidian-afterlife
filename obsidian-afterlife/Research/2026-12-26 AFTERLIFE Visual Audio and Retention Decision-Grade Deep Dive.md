# AFTERLIFE — Visual, Audio and Retention Product Research: Decision-Grade Deep Dive

**Date:** 26 December 2026  
**Status:** Design/research only. No owner approval, implementation, Studio execution, playtest, experiment, publishing or deployment.  
**Scope:** Vault-only synthesis of the approved Art Direction Bible, 12-feature visual/audio portfolio, cosmetic proposal briefs, ranking-integrity re-audit, retention evidence atlas, current project dashboard and existing trend intelligence.  
**Purpose:** Convert accumulated ideation into a decision-grade product sequence, explicit readiness gaps, testable hypotheses and an honest player-retention data operating model.

---

## 1. Executive decisions

1. **Stop expanding raw idea volume for this workstream.** The vault already has large visual/audio inventories. New work should improve specificity, source traceability, quality gates and validation readiness.
2. **Treat the 12 core feature packages as experience systems, not automatically monetizable products.** V-02, V-03 and A-01 form one fairness-critical threat communication system. V-04 is the next player-comprehension layer. Map identity and audio identity follow.
3. **Do not promote the 11 cosmetic proposals into live catalog entries.** Keep the 7 visual + 4 audio Wave 2 briefs as proposal-only, merge overlapping refinements, and preserve unresolved owner decisions about whether cosmetic monetization is in scope.
4. **The highest-risk failure is cross-modal contradiction.** A visual warning, animation, sound, UI state and server-authoritative threat/action state must describe the same event. A beautiful but contradictory cue is worse than a plain, consistent cue.
5. **Retention remains unmeasured for AFTERLIFE.** Public Roblox metrics, genre benchmarks, visits, CCU, favorites and creator views are context, not first-party D1/D7/D28/D30. Keep all game-specific cells blank until valid exports exist.
6. **Sequence design work around the real project bottleneck.** The dashboard identifies multiplayer foundation, match lifecycle, objective/action authority, map manifests and result/reward contracts as upstream dependencies. Do not design polished feedback around unfinalized state semantics.

## 2. Authority and evidence hierarchy

Apply the following order when sources disagree:

1. Explicit owner decisions and approved project documents.
2. Current source-of-truth contracts and current repository state for technical semantics.
3. Approved Art Direction Bible for visual identity.
4. Product specifications and experiment plans for proposed experience scope.
5. This research synthesis for prioritization and quality control.
6. Idea banks, generated concepts, trend reports and heuristic ranks as inspiration only.

Evidence labels:

| Grade | Meaning | Permitted claim |
|---|---|---|
| E0 | Idea / generated concept | Candidate only |
| E1 | Rationale supported by approved design or public source | Plausible design principle |
| E2 | Structured expert review, paper prototype or static audit | Specification/design readiness only |
| E3 | Recorded moderated usability or playtest | Observed test outcome for its sample/build |
| E4 | Controlled experiment with predeclared outcome and analysis | Causal estimate within stated limitations |
| E5 | Replicated, mature production cohort evidence | Stronger operational confidence |

The present visual/audio portfolio is at most **E1–E2** based on documentation and desk review. No E3–E5 claim is warranted without actual test records. Numeric idea-bank ranks are not evidence grades.

## 3. Project 001 design proposal: shared player-information contract

**Scope clarification:** this is a Project 001 design proposal, not a portfolio-wide standard or adopted shared system. Shared Systems SH-006 remains a candidate. Any future cross-game promotion requires the formal versioned specification, compatibility/security review and adopter record in [[Shared Systems/README - Shared Systems Registry]].

Every critical event should be defined once at the design level and rendered consistently across channels.

### Event contract

For each gameplay-relevant event, specify:

- **Event identity:** stable semantic name and version.
- **Authority:** which server-owned state transition makes the event true.
- **Audience:** survivor, threat player, teammate, spectator or all players.
- **Meaning:** what the player should infer, and what they must not infer.
- **State sequence:** inactive → anticipation → active → impact/result → recovery/aftermath, where applicable.
- **Visual channel:** shape, motion, icon/text, contrast, duration, distance and occlusion behavior.
- **Audio channel:** onset, timbre, rhythm, spatial behavior, priority, attenuation, repetition and mix ducking.
- **Accessibility parity:** equivalent information without color, sound, stereo/spatial perception or high-motion effects.
- **Timing contract:** when each channel begins/ends relative to the authoritative event; do not invent frame values before gameplay contracts settle.
- **Failure behavior:** what happens if an asset fails, audio is muted, a player is in low graphics, or an event arrives late.
- **Telemetry:** exposure, comprehension proxy, action/error, outcome, device and build context.
- **Fairness boundary:** no cosmetic, paid or role-specific presentation may falsify, conceal or improve access to critical information.

This contract is the key integration artifact between V-02, V-03, V-04, A-01 and A-04. It should be reviewed before isolated asset polish.

### Attention hierarchy

At any high-pressure moment, reserve the strongest visual/audio emphasis for:
1. Immediate threat or imminent consequence.
2. The action that enables counterplay or survival.
3. Objective or teammate state that changes the decision.
4. Secondary progression and non-critical feedback.
5. Decoration and social expression.

Do not let simultaneous pulses, particles, screen shake, ambience, UI pings and music stingers compete for the same attention window. The intended hierarchy must survive phone-size rendering, low graphics, mono playback and muted audio.

## 4. Core feature product review: 8 visual + 4 audio

The following is a research disposition, not owner approval. “Ready for next design review” means the brief is sufficiently concrete to review against upstream contracts; it does not authorize implementation.

| ID | Player problem / intended outcome | Main dependency or risk | Required proof before approval | Disposition |
|---|---|---|---|---|
| V-01 Map Identity and Landmark Kit | Players orient, recognize each map and remember routes | Exact map manifests, route graph, streaming and landmark placement | Phone/low-graphics landmark recognition; route comprehension; no false navigation | Sequence after threat grammar; design review |
| V-02 Threat Silhouette and Role-Readability | Players identify role, actor and threat state | Approved role roster, animation states, hitbox/attack tells | Monochrome and small-screen identification; silhouette parity across cosmetics | First fairness-system review |
| V-03 Threat Telegraph Visual Grammar | Players understand warning, danger, impact and recovery | Threat ability/state contracts, counterplay and timing semantics | Warning/action/aftermath comprehension; no hidden wind-up; visual/audio agreement | First fairness-system review |
| V-04 Survivor Objective and Interaction HUD | New players know the next useful action | Objective graph, phase rules, interaction authority, mobile input contract | First-action comprehension; safe-area/touch tests; non-color-only states | First usability-system review |
| V-05 Match Phase and World-State Transitions | Players infer escalation and phase changes | Match lifecycle and phase contract; map state | Correct state recognition without text; visibility/performance guardrails | Hold until phase semantics stable |
| V-06 Impact and Damage Feedback | Players understand cause, effect, progress and rescue | Damage, resource, rescue and objective event semantics | Correct cause/result association; no threat concealment or excessive motion | Review after event contract |
| V-07 Lobby and Match-Start Social Space | Players understand queue, party, role and next step | Lobby policy, queue/matchmaking, role assignment, map vote | Queue comprehension; no extra wait/friction; accessible party status | Hold until queue contract stable |
| V-08 Result and Reward Presentation | Players understand outcome, contribution, reward and rematch | Immutable match result, reward grant and return-to-hub contracts | Durable grant confirmation; outcome accuracy; rematch clarity; no manipulative near-miss | Hold until result/reward contract stable |
| A-01 Threat Warning and Counterplay Sound Grammar | Players hear and interpret threat state without unfair ambiguity | Same threat event/state contract as V-02/V-03 | Direction/timing comprehension on phone speakers and mono; mute parity; fatigue | First fairness-system review |
| A-02 Valley / Forest Sonic Identity | Players distinguish map mood and build memory | Approved map identity and ambient zones | Blind map-identification check; no masking; loop/repetition audit | After core threat grammar |
| A-03 Movement and Material Sound Palette | Movement conveys surface/state without unfair tracking | Movement authority, stealth rules, role balance | Surface recognition; no unintended tracking advantage; mix fatigue | Hold until stealth/information policy stable |
| A-04 Objective, UI and Match-Result Feedback | Actions and results feel clear and responsive | Objective, UI and durable result semantics | One cue/one meaning; visual equivalent; no alert fatigue | Pair with V-04, then V-08 |

### Product sequence

**Wave 0 — semantic foundations (documentation only):**
- Reconcile threat states, attack tells, counterplay and timing with authoritative gameplay contracts.
- Reconcile objective states, valid interactions, match phases and result/reward semantics.
- Define the shared event contract and cue priority vocabulary.

**Wave 1 — fairness/readability system:**
- V-02 + V-03 + A-01, with V-04 as the immediate comprehension consumer.
- Do not approve visual/audio assets independently if they communicate different timing or state.

**Wave 2 — map identity:**
- V-01 + A-02.
- Preserve map-specific identity: Forgotten Valley emphasizes weather, scale, structural stress and environmental disaster; Hollow Forest emphasizes foliage, occlusion, stalking, escape routes and the physical Warden threat.
- Landmark identity must never imply a route or safe zone that is not actually valid.

**Wave 3 — interaction feedback:**
- V-04 + A-04.
- Prioritize next-action comprehension and objective progress over decorative HUD density.

**Wave 4 — responsive feel:**
- V-06 + A-03.
- Audit whether feedback reveals hidden information, masks threats or changes perceived hit timing.

**Wave 5 — phase/social/result presentation:**
- V-05, V-07, V-08 after phase, queue and immutable result contracts are stable.

## 5. Product-level acceptance test catalogue

These are proposed test designs, not results. Record build, device, sample, moderator/script, success threshold, exclusions and raw observation before any future test.

### Visual cognition
- One-second role/state recognition from a phone-sized screenshot.
- Grayscale recognition of role, danger and objective state.
- Landmark naming and route pointing after brief exposure.
- Objective-state classification: available, active, blocked, damaged, completed, dangerous.
- Vertical-crop comprehension for creator clips.
- HUD obstruction and touch-target audit across safe-area conditions.
- Motion sensitivity and reduced-motion behavior.
- Low-graphics and low-memory readability.

### Audio cognition
- Threat event classification using phone speakers, headphones and mono.
- Direction/proximity inference with a controlled environment and known limitations.
- Cue discrimination when ambience, UI and voice/chat are present.
- Repetition/fatigue review across a realistic session duration.
- Loudness peak and dynamic-range review.
- Mute test: critical gameplay remains fair and comprehensible.
- Caption/text/visual equivalent review for critical events.
- Loop seam, asset rights and variant consistency review.

### Cross-modal fairness
- Visual-only, audio-only and combined cue conditions.
- Compare perceived warning lead, event identity and counterplay meaning.
- Confirm no cosmetic variant changes silhouette, apparent reach, attack timing, concealment or role recognition.
- Confirm no optional audio pack resembles a threat, objective, proximity or warning cue.
- Verify late/missing channel behavior never produces contradictory information.

## 6. Retention hypotheses: testable, not promised

| Hypothesis | Product linkage | Leading indicators | Retention outcome | Guardrails |
|---|---|---|---|---|
| H1: clearer role/threat recognition reduces early confusion | V-02, V-03, A-01 | Misclassification, avoidable hit/death after unclear warning, first-match completion | Mature D1/D7 by role and device | Fairness, perceived unfairness, audio-mute parity |
| H2: clearer next-action prompts improve first-session progression | V-04, A-04 | Time to first meaningful action, objective interaction success, tutorial-step completion | D1/D7 for new-player cohorts | Prompt dismissal, HUD obstruction, accessibility |
| H3: distinct map identity improves orientation and recall | V-01, A-02 | Map identification, navigation errors, route choice confidence | Repeat map selection/return and mature cohort return | No false route cues; mobile performance |
| H4: clear impact/result feedback increases perceived responsiveness | V-06, A-04 | Correct cause/result attribution, action confirmation, result comprehension | Rematch intent and mature return | Motion discomfort, masking, false reward perception |
| H5: coherent phase transitions improve match comprehension | V-05, A-02 | Phase recognition and transition errors | Match completion and return by map/role | Visibility, performance, overstimulation |
| H6: voluntary lobby expression improves social connection | V-07 and cosmetic proposals | Party formation, voluntary group interaction, party return | Intentional co-play days and mature return | Queue time, social pressure, harassment/moderation |
| H7: clearer result and reward presentation improves closure | V-08, A-04 | Outcome/reward comprehension, rematch choice latency | Rematch and D1/D7 return | Durable grants, no manipulative near-miss |

Leading indicators are diagnostic, not proof of retention lift. A/B tests should isolate one major change where possible, use stable assignment, pre-register one primary outcome and guardrails, and wait for mature cohorts. Do not optimize average session length if the increase is caused by confusion, AFK time, forced waiting or unskippable presentation.

## 7. Retention vault: data model and intake rules

### Status at this review

No verified first-party AFTERLIFE analytics export was present in the reviewed retention evidence artifacts. Therefore:
- D1/D7/D28/D30: **Not measured / not supplied**.
- Eligible cohort sizes: **Not measured / not supplied**.
- First-play bounce, play-through and first meaningful action: **Not measured / not supplied**.
- Match completion, abandonment, rematch and party return: **Not measured / not supplied**.
- Crash/disconnect and performance by device: **Not measured / not supplied**.
- Monetization conversion and payer retention: **Not measured / not supplied**.

Never write zero where no observation exists. Never replace AFTERLIFE data with Roblox-wide values or third-party genre benchmarks.

### Required cohort grain

One row per cohort start date × acquisition source × platform/device tier × experience version × FTUE version × map/role/party segment, with explicit sample-size and maturity fields. Avoid over-fragmenting small cohorts; suppress or combine segments where privacy or statistical reliability requires it.

Required fields:
- cohort start date, timezone and maturity status;
- first-play eligibility and deduplication rule;
- eligible new-player count;
- acquisition source / discovery surface;
- platform, device tier and OS;
- experience build/version and FTUE version;
- map, role, party-size band and new/returning status;
- D1, D7, D28 and D30 returning users, rate and denominator;
- missingness, exclusions, instrumentation version and source-export reference.

### Event contract minimum

| Event | When emitted | Key properties | Why it matters |
|---|---|---|---|
| first_session_started | First eligible session begins | source, platform, build, cohort key | Cohort denominator |
| onboarding_step_viewed | Step is actually shown | step_id, FTUE_version | Exposure |
| onboarding_step_completed | Step completion condition met | step_id, completion_method | Funnel progression |
| first_meaningful_action | First defined core action succeeds | action_id, seconds_from_join | Early comprehension |
| match_joined | Player admitted to a match | match_id, map, role, party_size | Match funnel |
| objective_state_changed | Authoritative objective state changes | objective_id, old/new state, actor role | Comprehension/outcome |
| threat_cue_exposed | Critical cue was actually eligible/played/shown | cue_id, channel, version, state | Exposure, not assumed comprehension |
| match_completed | Canonical result is committed | result_id, outcome, duration | Completion |
| match_abandoned | Session leaves before canonical completion | stage, reason_class | Friction diagnosis |
| rematch_selected | Player deliberately selects rematch | result_id, next action | Intent |
| party_formed / party_returned | Party formation/return is confirmed | party_size_band, session relation | Co-play |
| client_performance_sample | Sampled at a defined interval | device_tier, frame_time_bucket, memory_bucket | Device guardrail |
| client_disconnect | Connection loss is observed | stage, sanitized reason class | Reliability |

Use pseudonymous identifiers, data minimization, bounded retention, access control and documented deletion handling. Do not store direct identifiers, chat contents, sensitive personal data or raw device fingerprints in the analytics vault. Event exposure is not the same as cue comprehension; add a separate validated measure in authorized research rather than pretending an event log captures cognition.

## 8. Cosmetic proposal disposition: keep separate from core systems

The Wave 2 proposal layer contains 7 visual and 4 audio briefs. They are optional expression/presentation candidates, not approved paid products.

| Brief family | Current recommendation | Hard boundary |
|---|---|---|
| Field Archivist outfit | Hold for silhouette/role recognition review | No camouflage, role confusion, hitbox or movement change |
| Profile postcard frames | Best low-risk visual candidate for future catalog review | No false rank/stat display; legible at small size |
| Group-photo emotes | Future lobby/result-only social candidate | No combat use, movement or camera advantage |
| Valley / Forest hub décor | Hold until hub and personal-housing scope is decided | Non-interactive, no collision/path obstruction or tactical hint |
| Warden Echoform materials | Strict hold | Exact threat silhouette, attack tells and visibility preserved |
| Warden lobby poses | Future lobby-only candidate | No combat animation timing or threat tell changes |
| Lobby map soundscapes | Best low-risk audio candidate for future catalog review | Lobby-only, mute/volume control, no gameplay cue resemblance |
| Result music themes | Hold until result-state semantics stable | Universal result cue remains clear; cosmetic layer never masks it |
| Social emote sounds | Lower priority | Cooldown, loudness cap, mute and no cue mimicry |

No price, Robux entitlement, catalog ID, sale status, product grant or release cadence is authorized. Overlapping briefs should be consolidated, not multiplied into separate purchases. No critical gameplay information, accessibility alternative or fairness feature may be monetized.

## 9. Risks and failure modes

| Risk | Severity | Early warning | Mitigation |
|---|---|---|---|
| Visual/audio timing contradiction | Critical | Players report warning after action or cue meaning differs by channel | Shared event contract; paired review; cross-modal test |
| Cosmetic silhouette leakage | Critical | Role/attack recognition changes by outfit/material | Fixed silhouette envelope; grayscale and distance review |
| Audio-only critical information | Critical | Muted/mono users lose counterplay | Universal visual equivalent and accessible state |
| Visual-only critical information | High | Players with low vision or small screens miss warning | Redundant audio/text/shape; contrast and scale review |
| Effects mask threat/objective | High | Increased missed cues under simultaneous VFX | Attention budget, effect cap, priority rules |
| Ambience masks critical audio | High | Cue recognition drops with mix density | Mix hierarchy, ducking, mono/mobile tests |
| Mobile performance regression | High | Frame time, memory, crash or loading worsens | Budget per asset family; low-end device review |
| State semantics not finalized | Critical | Design spec conflicts with service/phase contracts | Hold affected feature until contract reconciliation |
| Retention overclaim | High | Public views/visits presented as D1/D7 | Evidence grades, cohort source and maturity fields |
| Cosmetic scope creep | Medium | Proposal treated as approved paid catalog | Separate proposal lane and explicit owner gate |

## 10. Decision log and next work packages

### Research disposition
- Preserve all canonical visual/audio banks and historical ranks.
- Do not add another generic 1,000-item bank.
- Keep 12 core feature packages intact; refine shared semantics and acceptance tests.
- Keep cosmetic concepts separate from the core portfolio.
- Keep all first-party retention cells unmeasured until data is supplied.

### Next design-only work packages
1. **Threat event contract:** map each authoritative threat state to V-02, V-03 and A-01; list unresolved semantics rather than inventing timings.
2. **Objective/HUD contract:** map objective state and interaction outcomes to V-04 and A-04; identify missing server-authoritative state definitions.
3. **Map identity sheets:** create separate Forgotten Valley and Hollow Forest landmark, palette, value hierarchy and sonic-zone briefs from approved map direction only.
4. **Mobile/accessibility test protocol:** define device classes, grayscale/mono/mute/reduced-motion checks, safe-area and low-graphics review.
5. **Retention intake readiness:** validate event schema against actual analytics capabilities and source ownership before collecting data.
6. **Cosmetic consolidation:** merge overlapping Wave 2 and addendum concepts into a single proposal matrix without creating IDs or pricing.

### Explicit non-actions
No source code changes, asset generation, Studio execution, tests, playtests, experiments, analytics claims, monetization decisions, product IDs, pricing, publishing or deployment were performed or authorized by this research.

## 11. Source trail

- [[03 - Architecture/Untitled 1]] — approved AFTERLIFE Art Direction Bible.
- [[../Products/AFTERLIFE Visual and Audio Product Portfolio]] — 8 visual + 4 audio core feature packages.
- [[../Products/2026-12-26 AFTERLIFE Productization Wave 2 Visual Audio Concept Briefs]] — 7 visual + 4 audio proposal briefs.
- [[2026-12-26 Visual Audio Ranking Integrity and Product Promotion Re-Audit]] — heuristic-rank limitations, constraints-first gates and evidence grades.
- [[2026-12-26 Player Retention Evidence Atlas and AFTERLIFE Measurement Plan]] — official cohort definitions and measurement principles.
- [[2026-12-26 Player Retention Data Ledger and Cohort Experiment Blueprint]] — data ledger and cohort intake structure.
- [[2026-12-26 Deep Trend Intelligence Addendum]] — 2018–2026 platform/culture synthesis and AFTERLIFE design translations.
- [[../AFTERLIFE - Project Dashboard]] — current design-only authority and upstream project dependencies.

