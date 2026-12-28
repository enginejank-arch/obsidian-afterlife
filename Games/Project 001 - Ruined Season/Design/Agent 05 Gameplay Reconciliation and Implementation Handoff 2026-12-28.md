# Ruin Season — Agent 05 Gameplay Reconciliation and Implementation Handoff

**Document ID:** RS-GAMEPLAY-RECON-002  
**Date:** 28 December 2026  
**Owner:** Agent 05 — Gameplay Design & Systems  
**Status:** Proposed gameplay handoff; not a canon amendment, numeric approval, test authorization, or release certification  
**Branch:** `agent05/gameplay-reconciliation-implementation-handoff-2026-12-28`

## 1. Purpose and authority

This document reconciles the current five-map gameplay design with the latest discoverable vault and game-repository evidence. It prepares gameplay requirements for implementation owners without taking over Agent 02's canon authority, Agent 04's technical architecture, Agent 03's map-content ownership, or Agent 08's QA/release authority.

Authority order:
1. Latest explicit Project Owner instruction.
2. Owner-approved decision register and controlled decision evidence.
3. Current Project 001 specifications and subject documents.
4. Canonical game repository main branch.
5. Open PR branches as implementation evidence only, never as merged/current-main truth.
6. Research and agent proposals.

The current title is **Ruin Season** (OD-072 evidence in open vault PR #141). Historical folder paths and the repository name `Afterlife` remain compatibility identifiers. The canonical vault main still contains OD-001–OD-069; OD-070/071 evidence is in open PRs #107/#132 and OD-072 is recorded in open PR #141. Do not treat these open changes as merged canon.

## 2. Evidence snapshot and confidence

### Vault main

- Current Project 001 landing page and specification index establish the five-map V1 scope and point to map dossiers, architecture, research, and implementation traceability.
- The five map specifications exist. Their map/threat pairings are accepted V1 scope, while detailed content remains proposed or untested.
- All five map manifests are explicitly DesignOnly / RuntimeReady=false; required objective numeric tuning and resource/shelter values remain incomplete.
- The five-map greybox and 1v1 validation plan is proposed and explicitly not executed.
- The implementation traceability matrix is static evidence, not a test report or release certification.
- The exact root file `00_CODEX_ENTRYPOINT.md` is not present in the current vault main tracked tree. No alternate entrypoint was confirmed in that tree. This is an authority/process blocker: do not infer Codex execution rules from agent PR descriptions.

### Game repository main

- The current main source tree contains the lobby/transfer/profile foundation and partial MatchPlace services.
- Main does not contain the ThreatService, ThreatAbilityRuntime, CombatService, SurvivorStateService or MapHazardService modules referenced by newer open PR stacks.
- Main has six test files, including a five-map Threat orchestration test whose imports are not present in main. That test is not executable proof on main.
- Main's MatchService and MapLoader have legacy two-map constraints.
- No production `src/client` or `src/shared` tree exists on main.

### Open PR branches — useful but not merged evidence

- Game PR #40: five-map Threat ability catalog and orchestration; 21 definitions, all DesignOnly and without approved numeric/asset profiles.
- Game PR #66: later Threat runtime, effect adapters, pause/recovery and match-completion work, stacked on prior PRs. Its branch contains modules absent from main.
- Game PR #69: MatchPlace runtime-factory integration and imports of the Agent 02 runtime stack; its description reports unresolved MatchPlace composition dependencies and does not establish a working runtime.
- Game PR #79: map-content integration, manifest/catalog parity, greybox authoring and interaction resolution. Its generated content remains PrototypeOnly; resource quantities and shelter/hazard production readiness remain blocked.
- Game PR #78: QA reports actual Luau compile failure and Lune non-passes in its earlier independent run; fake-engine limitations and actual assertion/contract failures are separately classified. Roblox Studio and live-service checks remain unverified.
- Vault PR #141: Agent 02's OD-001–OD-072 reconstruction and title correction. It reports an OD-070 role eligibility conflict in Agent 02 source and unresolved V1 runtime/QA blockers.

Do not cherry-pick, merge, overwrite or claim any of these branches from this gameplay handoff.

## 3. Current gameplay contract

### Match and role invariants

- Standard match: 2–12 total participants.
- Exactly one human Threat Controller and 1–11 Survivors.
- 1 Survivor + 1 Threat Controller is a mandatory supported match.
- One Survivor must be able to complete every required objective sequentially.
- Optional objectives never gate extraction readiness.
- Individual escape is separate from shared extraction readiness.
- No AI Threat replacement in V1 by default.
- Monster and Disaster Controller modes remain distinct: embodied hunter versus command-only environmental controller.
- Do not infer exact match duration, ability budgets, damage, movement speeds, resource yields or recipe values from placeholders.

### Pillar integrity

**Monster Survival:** physical presence, readable pursuit, sensory information, committed attack windows, route/cover choices and punishable recovery.

**Disaster Survival:** forecast, bounded environmental selection, route pressure, infrastructure response, shelter/high-ground choice and hazard recovery.

Shared services may support both pillars; the player verbs and pressure models must remain distinct.

## 4. Five-map gameplay loop reconciliation

| Map | Controller | Survivor critical path | Unique decision pressure |
|---|---|---|---|
| Hollow Forest | Warden | Discover facility access → restore systems → prepare extraction → activate extraction → individual escape | Manage noise/traces, choose concealed routes, avoid or disarm traps, exploit hunter recovery |
| Forgotten Valley | Tempest | Restore power → restore communications; independently clear evacuation route → stage evacuation → individual escape | Read weather/flood forecasts, choose high ground, protect service access and select viable routes |
| Rookery Fairgrounds | Bellman | Find maintenance access → restore fair power → release perimeter gate → activate rescue signal → individual escape | Verify sensory cues, resist decoys, learn ride-state rules and avoid predictable routes |
| Ashglass Foundry | Breaker | Locate control access → stabilize furnace → clear route → release gate → individual escape | Read attack lanes, use cover, manage industrial hazards and punish committed recovery |
| Cinderline Ridge | Wildfire | Restore water → establish firebreak and clear route sequentially → signal evacuation → individual escape | Read wind/fire perimeter, preserve suppression access, route through low-fuel corridors and avoid smoke disorientation |

All five loops must retain deterministic fallback paths for mandatory inputs. No required route may be closed permanently by legal controller actions. Exact objective progress, costs, durations, dimensions and map coordinates remain TBD pending their own approval and greybox evidence.

## 5. Threat ability review — 21 catalog definitions

The current design catalog has 5 Warden, 4 Tempest, 4 Bellman, 4 Breaker and 4 Wildfire abilities. These are stable identity proposals, not tuned or production-ready abilities.

| Map / Controller | Ability | Intended player decision | Required counterplay boundary |
|---|---|---|---|
| Hollow Forest / Warden | Scent Trace | Read broad recent-trail sector | Coarse and temporary; never exact tracking or wallhack |
| Hollow Forest / Warden | Predator's Pounce | Commit to directional gap-close | Clear wind-up/lane; sidestep/cover; punishable miss recovery |
| Hollow Forest / Warden | Root Snare | Shape one eligible route with a trap | Discoverable; spot/disarm/route around; protected volumes excluded |
| Hollow Forest / Warden | Echo Howl | Infer noisy activity sector | Coarse noise information only; silence/decoy/reposition response |
| Hollow Forest / Warden | Shadow Step | Bounded reposition/concealment | Entry/exit cue; no attack while concealed; telegraphed recovery |
| Forgotten Valley / Tempest | Pressure Front | Shift bounded storm pressure | Forecast band, direction and response interval; alternate route |
| Forgotten Valley / Tempest | Flash Flood | Temporarily pressure one low route | Waterline/flow warning; high ground/barrier/alternate path |
| Forgotten Valley / Tempest | Grid Blackout | Interrupt bounded electrical zone | Essential UI remains readable; backup light/secondary recovery |
| Forgotten Valley / Tempest | Structural Shock | Threaten one local structure/zone | Marked danger area; evacuation/alternate route; reversible state |
| Rookery Fairgrounds / Bellman | Tolling Bell | Place directional audio lure | Lure must be distinguishable from trusted objective feedback |
| Rookery Fairgrounds / Bellman | Mirror Lure | Create bounded non-damaging decoy | Consistent tell; no fake system/UI state or unavoidable damage |
| Rookery Fairgrounds / Bellman | Ride Reversal | Change one registered ride/route mechanic | State change communicated; manual recovery or alternate route |
| Rookery Fairgrounds / Bellman | Showtime | Create localized stage/spotlight pressure | Affected area is legible; no exact global tracking |
| Ashglass Foundry / Breaker | Grounding Blow | Commit to localized heavy impact | Marked impact; sidestep/cover; no repeated stun chain |
| Ashglass Foundry / Breaker | Ripper Charge | Commit to straight-line rush | Visible lane; limited steering; lateral escape/cover/recovery |
| Ashglass Foundry / Breaker | Forge Lock | Temporarily disrupt one machine/route | Manual release/alternate path; never all mandatory paths |
| Ashglass Foundry / Breaker | Tempered Hide | Trade mobility for bounded defense | Visible state and expiry; disengage/route around; no hidden invulnerability |
| Cinderline Ridge / Wildfire | Wind Shift | Change direction of bounded fire/smoke | Forecast and visible wind direction; at least one viable route |
| Cinderline Ridge / Wildfire | Spot Fire | Start localized eligible ignition | Ember/patch/countdown tell; suppression or leave; protected volumes excluded |
| Cinderline Ridge / Wildfire | Smoke Surge | Apply bounded visibility pressure | Persistent landmark, objective UI and hazard boundary remain readable |
| Cinderline Ridge / Wildfire | Falling Timber | Threaten one eligible tree/limb zone | Audible/visual fall direction; exit zone; cannot block unique route |

### Shared ability acceptance grammar

Every ability must define and verify:
1. Preconditions: exact map, controller archetype, role, match phase, phase revision, map version and allowed target class.
2. Intent: client submits only an allowlisted request and optional aim hint; server resolves target and all numeric values.
3. Telegraph: an actionable warning with direction/affected region, not merely an audio sting.
4. Response: at least one feasible Survivor action, with geometry and timing that can be measured.
5. Effect: bounded scope, server ownership, stable identity and idempotent commit.
6. Recovery: expiry, counter-effect or manual recovery; no permanent map mutation unless separately approved.
7. Cleanup: pause, resume, disconnect, cancellation and match teardown behavior.
8. Accessibility: audio-muted and reduced-effects equivalents preserve meaning.
9. Abuse controls: no arbitrary client coordinates, hidden exact tracking, route deletion, protected-volume targeting or unbounded chaining.

### Differentiation tests

- Warden information comes from physical traces and noise; Bellman information pressure comes from deliberately deceptive cues. A Bellman decoy must never impersonate authoritative objective/UI state.
- Breaker pressure is based on committed heavy attacks and spatial cover, not Warden stealth or Bellman deception.
- Tempest controls storm/flood/power/structural pressure; Wildfire controls wind/fire/smoke/fuel. Neither may be reduced to a monster attack kit with area effects.

## 6. Survivor experience and fairness

The Survivor needs an informed action at all times: orient, travel, gather, repair, craft where approved, build/repair shelter where approved, evade, counter, recover or extract. Long periods with no viable action are a pacing defect.

Required UX rules:
- A clear first action and landmark on every spawn.
- Objective board shows only information the Survivor is entitled to see.
- Objective completion and extraction readiness are explicit, distinct states.
- Resource loss has a deterministic mandatory fallback.
- Shelter is tactical cover, not invulnerability or a mandatory paid key.
- Critical warnings have visual/caption equivalents.
- Pings are preset, contextual and role/phase/visibility filtered.
- The Survivor must be able to identify why a threat affected them and what response was available.
- Controller information must not expose exact hidden Survivor locations unless an explicitly approved ability and counterplay contract says so; current catalog's broad-sector rule is the baseline.

## 7. Disaster Controller experience

The Disaster Controller must have a strategic decision loop, not merely a cooldown wheel:

1. Observe coarse map/region state and available legal pressure opportunities.
2. Select a region or eligible mechanic.
3. Read the forecast/commitment preview.
4. Commit one bounded effect.
5. Observe Survivor response and environmental state.
6. Choose whether to pressure another region, preserve resources or allow recovery.

Controller information must be coarse and policy-filtered. It must not reveal exact Survivor locations by default. The controller cannot directly complete objectives, rewrite objective progress, damage arbitrary Instances, or permanently remove all routes/shelters.

## 8. Critical canon and specification conflicts for Agent 02

### C-01 — Downed/revive policy and UX

The current main decision register says OD-024 keeps downed/revive optional/unapproved pending full policy, and OD-042 says its screen remains hidden/disabled until OD-024 is approved. The open Agent 02 PR #141 reconstruction says OD-042 clarifies V1 downed/revive is included, with lifecycle design still required. These statements conflict. Do not implement or expose a downed/revive experience until Agent 02 provides the exact owner evidence and reconciles OD-024/OD-042 in the canonical register.

### C-02 — OD-070 party role eligibility

OD-070 evidence in open PR #141 allows any member of an admitted party to be selected as the single Threat Controller during initial formation, with remaining party members as Survivors. PR #69's imported ResultValidator still enforces the older OD-067 all-party-members-as-Survivors rule. Agent 02 must reconcile the source branch and vault decision evidence; gameplay must not decide this matchmaking policy.

### C-03 — Current title

OD-072 is recorded in open vault PR #141 as current title Ruin Season. Keep historical paths/repository identifiers unchanged until the owner-approved migration plan is issued. New user-facing copy should use Ruin Season where the current title is required.

### C-04 — Codex entrypoint

The exact `00_CODEX_ENTRYPOINT.md` was not found in the current vault main tracked tree. Stop any action that depends on missing Codex-specific conflict-stop or write rules until Agent 02/owner identifies the canonical entrypoint or explicitly confirms its absence and supplies the replacement instructions.

## 9. Gameplay specification gaps

P0:
- Full ability state/telegraph/effect/recovery contracts for all 21 abilities.
- Complete objective marker-to-node mapping and deterministic resource fallback per required node.
- Exact SurvivorState/downed/revive/escape lifecycle after canon conflict resolution.
- Monster movement/attack/collision/cover contracts.
- Disaster controller command cadence, strategic resource model and information policy.
- Map-versioned hazard region eligibility and protected-volume matrix.
- One complete 1v1 vertical-slice scenario per map.

P1:
- Ability and objective UI states, captions, pings and low-effects equivalents.
- Match pacing targets and idle-time instrumentation.
- Solo and larger-roster scaling hypotheses.
- Resource/crafting/shelter gameplay loops after approved catalog values.
- Post-match contribution/reward interpretation without pay-to-win pressure.

P2:
- Mastery, cosmetic progression and long-term map learning.
- New-player onboarding and threat training surfaces.
- Spectator/observer and social rematch experience, if in approved scope.

## 10. Balance and measurement plan

Do not set final numeric values from intuition alone. For each ability, record the following in a versioned tuning profile after a greybox baseline exists:

- Cooldown and any charge/recovery lifecycle.
- Resource cost and regeneration.
- Telegraph lead time.
- Active effect duration and expiry.
- Target/range/region limits.
- Damage or status magnitude, if applicable.
- Movement/recovery trade-off.
- Concurrency/stacking limits.
- Survivor counterplay window.
- Accessibility presentation parameters.

For each map, collect:
- Spawn-to-first-understood-action time.
- Critical-path completion time and per-node dwell.
- Mandatory item acquisition path count.
- Number of viable routes before/after each legal hazard.
- Telegraph comprehension and response rate.
- Successful counterplay rate.
- Survivor and Controller idle time.
- Extraction readiness and individual escape completion.
- Mobile/streaming interaction failures.
- Audio-muted/reduced-effects comprehension.

Numeric target bands require owner approval after greybox baselines. A value remaining TBD is a production blocker, not an invitation to default to an arbitrary number.

## 11. Handoff ownership

| Owner | Handoff |
|---|---|
| Agent 01 | Coordinate critical dependency order; preserve branch isolation; escalate the P0 canon conflicts |
| Agent 02 | Resolve OD-024/OD-042 and OD-070 evidence; identify canonical Codex entrypoint; record any approved gameplay decisions |
| Agent 03 | Own map manifests, authored marker/template identity and greybox content; provide exact marker/region coverage for all ability and objective contracts |
| Agent 04 | Own runtime architecture, service composition, state contracts, networking and technical integration; consume Agent 05 gameplay intent |
| Agent 06 | Validate silhouette, attack/forecast readability, visual telegraphs and accessible visual equivalents |
| Agent 07 | Validate audio cue grammar, directional intelligibility and caption mapping |
| Agent 08 | Own authorized test execution, evidence classification, independent QA and release gates |

## 12. Acceptance criteria for this handoff

- All five maps retain distinct pillar-specific loops.
- Every one of the 21 ability definitions has a unique purpose, warning, counterplay and hard limit.
- Every required objective path is solo-completable with deterministic recovery from one missing resource node.
- No legal hazard sequence can permanently remove all required routes, objective interactions or extraction access.
- No mechanic exposes exact hidden Survivor location by default.
- Individual escape remains separate from extraction readiness.
- All numeric tuning remains explicitly unapproved until owner review and greybox evidence.
- OD-024/OD-042 and OD-070 conflicts are resolved by Agent 02 before dependent implementation.
- No implementation or verification claim is made from an open PR or an authored test alone.

## 13. Verification record

**Performed:** static GitHub/vault inspection, source/PR branch comparison, map dossier review, threat catalog review, decision-register comparison.

**Not performed:** Roblox Studio execution, Luau parser/type analysis, CI execution, live-service integration, physical map traversal, human playtesting, deployment or release validation.

**Status:** gameplay handoff prepared; implementation remains dependent on technical branch reconciliation, canonical decision resolution and separate authorized validation.

## 14. Preservation

Preserve the following in Game Development Intelligence:
- Five-map two-pillar separation as a reusable asymmetric-design pattern.
- Solo-first objective graph and deterministic fallback rules.
- Threat telegraph/counterplay/recovery grammar.
- Disaster-controller forecast/commit/recovery loop.
- Coarse information and sensory deception constraints.
- Failed/blocked implementation and verification history, including the distinction between authored tests and executed results.

Classification: adaptable design pattern, project-specific case study, project-bound implementation and unverified/experimental, as appropriate. Keep original map and ability context attached to each lesson.
