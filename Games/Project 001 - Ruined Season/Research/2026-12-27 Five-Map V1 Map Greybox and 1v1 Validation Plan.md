# Five-Map V1 Greybox and 1v1 Validation Plan

**Project:** Ruined Season · Project 001  
**Date:** 2026-12-27  
**Status:** Proposed validation plan; not executed  
**Requirement authority:** OD-063 and OD-064  
**Purpose:** Validate that all five maps express the two pillars distinctly and that each full match is viable with one Survivor and one human-controlled controller.

## 1. Validation principles

1. Validate the minimum 1v1 configuration first. A map that only works when Survivors split tasks is not V1-compliant.
2. Test Survivor and controller perspectives separately, then together.
3. Use greybox geometry before final models, VFX or expensive environment dressing.
4. Keep required objective clarity deterministic. Randomization may change resource placement within a safe envelope, but cannot remove all valid paths.
5. Separate usability, encounter fairness, balance, performance, accessibility and technical defects in observations.
6. Do not turn an untested target into an achieved result. Record build, manifest revision, map revision, configuration and test conditions.

## 2. Required scenario matrix

| Scenario | Setup | Pass condition |
|---|---|---|
| Minimum admission | One Survivor + one correct human controller | Match enters Preparation/Active without waiting for a second Survivor or controller |
| Solo critical path | One Survivor completes each required objective sequentially | Every required node can be completed without simultaneous actors |
| Resource depletion | Remove/deny one mandatory-looking cache | Deterministic alternate route exists; graph does not soft-lock |
| Optional omission | Ignore all optional objectives | Extraction readiness remains reachable |
| Ability counterplay | Controller uses each ability under valid conditions | Warning is perceivable and a feasible Survivor response exists |
| Route preservation | Apply every allowed hazard/route ability to candidate paths | At least one complete route to each required interaction and extraction remains |
| Spawn safety | Select each spawn candidate and exercise opening pressure | No immediate unavoidable hit, trap or controller attack |
| Disconnect safety | Disconnect Survivor or controller at each lifecycle phase | Match resolves under the approved disconnect policy; no indefinite hanging state |
| Individual escape | Complete readiness then escape | One user's Escaped state does not rewrite another user's state |
| Accessibility | Mute audio, reduce effects, use captions and alternate input | Critical warning meaning and objective instructions remain available |
| Streaming/mobile | Traverse all route regions on target device tiers | Required state and interaction remain valid when nearby geometry streams in/out |

## 3. Map-specific questions

### Hollow Forest / Warden
- Can a solo Survivor understand the first access clue without searching every part of the forest?
- Does Scent Trace provide useful but non-exact information?
- Can the Survivor identify and avoid/disarm Root Snare?
- Does Pounce reward a correct commitment and create a punishable recovery?
- Does Shadow Step preserve a readable exit cue?

### Forgotten Valley / Tempest
- Can a solo Survivor restore utility and clear the evacuation route sequentially?
- Do waterline and wind cues give actionable direction/timing?
- Can a flood remove one route without removing every route?
- Does blackout preserve objective and hazard readability?
- Are shelter/barrier choices useful but non-mandatory?

### Rookery Fairgrounds / Bellman
- Can a player distinguish a lure from trusted objective/UI feedback?
- Does misdirection create uncertainty without becoming arbitrary?
- Does Ride Reversal leave a route and communicate the changed state?
- Can one Survivor complete the maintenance/power/gate/signal path while being hunted?

### Ashglass Foundry / Breaker
- Are attack lanes, wind-ups and recovery windows legible on mobile and desktop?
- Does cover work consistently without making objective areas safe forever?
- Can one player complete both branches sequentially?
- Do ambient machinery hazards remain separate from and readable alongside Breaker abilities?

### Cinderline Ridge / Wildfire
- Can the player infer changing wind direction?
- Do spot-fire cues show where and when ignition is likely?
- Does smoke retain navigation and objective cues?
- Can firebreak and route branches be completed sequentially?
- Does at least one route and one water/suppression path remain viable?

## 4. Measurement plan

Capture, but do not pre-approve numeric thresholds for:
- time from spawn to first understood action;
- time between objective nodes and total critical-path time;
- route options at each required node;
- number of deterministic acquisition paths for each required item;
- ability telegraph comprehension and response latency;
- successful counterplay rate;
- route/shelter availability under worst legal ability sequence;
- extraction readiness and individual escape completion;
- idle time with no viable Survivor action;
- controller time with no meaningful strategic choice;
- performance frame time, memory, streaming stalls and interaction failures;
- comprehension with audio muted and reduced-effects mode.

Set target bands only after first greybox baselines and explicit owner review.

## 5. Event instrumentation proposal

For authorized production telemetry, consider low-cardinality server events:
- MatchStarted / MatchEnded: MapId, MapVersion, pillar, controller archetype, participant-count bucket.
- ObjectiveStarted / Completed / Failed: ObjectiveId, outcome reason, phase.
- AbilityTelegraphed / AbilityResolved / AbilityCountered: AbilityId, result category.
- HazardActivated / Mitigated / Expired: AbilityId, region ID.
- ResourceCollected / CraftCommitted / ShelterPlaced / ShelterRepaired.
- ExtractionReady / SurvivorEscaped / SurvivorEliminated / MatchForfeit.

Use server-authored values. Do not include raw chat, unnecessary personal data or unvalidated client payload. Roblox custom event data is server-originated; D1/D7/D30 cohorts are based on first-play date and D7/D30 require cohort maturation. Use analytics to investigate patterns, not to claim immediate causal proof.

## 6. Test execution gate

This document authorizes no tests. Before a test is run, separately authorize the scope and environment. Test execution should record:
- exact code commit and manifest/map version;
- server configuration and platform/device;
- participants and roles;
- seed/spawn selection where applicable;
- scenario and expected result;
- raw observations and defects;
- severity/frequency and reproduction steps;
- decision: pass, revise, retest or block.

## 7. Status checklist

- [x] Five map specifications contain a solo completion path and counterplay rules.
- [x] Design-only manifests mark RequiredPlayers=1 on all required objectives.
- [x] Test scenarios defined for all five maps.
- [ ] Greybox geometry authored.
- [ ] Numerical pass criteria established after baseline measurement.
- [ ] Human playtest authorization obtained.
- [ ] Studio/runtime tests performed and evidence recorded.
- [ ] Five maps independently pass the minimum match floor.


---

## Manifest-to-runtime schema gates — 27 December 2026

See [[Development Intelligence/Deep Research - Five-Map Manifest to Runtime Conformance Audit]] before accepting a generated greybox or authoring a production template.

Add these checks to the future authorized validation run:

- [ ] One canonical template folder name is used by MapLoader, the map manifests, authoring contract, generator instructions and test fixtures.
- [ ] Generated and production ObjectiveDefinitions use only ObjectiveService's accepted ObjectiveType values and include approved positive RequiredProgress, RequiredPlayers and exact dependency strings.
- [ ] Every ObjectivePoint has ObjectiveId, ObjectiveRegionId, approved ProgressAmount, approved InteractionCooldownSeconds and a server-authored ProximityPrompt.
- [ ] Each ExtractionPoint uses ExtractionMarkerId and InteractionCooldownSeconds exactly as EscapeCoordinator reads them; final extraction never uses a generic objective point.
- [ ] Objective itemRequirements and deterministic fallbackPaths are enforced by a server-owned inventory/objective transaction; prompt activation alone cannot advance a required node without required items.
- [ ] Every map AbilityId resolves to an explicit EffectDefinitionId or an explicit intel/controller action type, allowed phase/region set, cooldown, warning, active duration, recovery/expiry and effect cleanup.
- [ ] Warden map-prefixed intel IDs are mapped to the controller service's canonical intel action IDs; no ability silently falls through as an effect-backed action.
- [ ] Generator output and validator expectations are generated from the canonical manifest; no second hard-coded objective dependency table is used as proof of YAML conformance.
- [ ] Map version and every catalog/profile version are pinned; unresolved TBDs remain a hard RuntimeReady blocker.
- [ ] Source branch under test contains the actual full MatchPlace composition and starts the gameplay services before arrival admission.

These are schema/conformance acceptance criteria, not authorization to run a test. The current generated greyboxes remain Workspace-only prototypes with disabled prompts, PrototypeOnly=true and RuntimeReady=false. Metadata validation must be followed by physical Studio traversal, 1v1 match flow, interaction/item/ability testing, streaming/device checks and recorded evidence.


## Compiler and version integrity test gates

See [[Development Intelligence/Deep Research - Deterministic Five-Map Manifest Compiler and Build Gate Contract]].

Before Studio traversal, future source/build validation must demonstrate:
- [ ] Strict YAML parser rejects duplicate keys and malformed/unsupported values.
- [ ] JSON Schema and semantic checks cover all five manifests and SharedCatalog.
- [ ] Prototype compilation preserves TBDs without producing production-loadable definitions.
- [ ] Production compilation rejects every unresolved required TBD and never self-grants RuntimeReady.
- [ ] Generated Luau, Studio input and validator expectations come from one typed IR and reproduce byte-for-byte across clean runs.
- [ ] MapLoader rejects a template when any of the nine catalog/template version fields differs, even when MapVersion matches.
- [ ] Nested generated Luau records/arrays are deeply immutable.
- [ ] GreyboxLayoutProfiles are tagged provisional and carry the source manifest digest.

These compiler checks do not replace physical Studio traversal, 1v1 gameplay testing, streaming/device profiling or owner-approved runtime release evidence.
