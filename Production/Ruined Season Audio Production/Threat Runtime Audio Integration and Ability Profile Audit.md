# Ruined Season — Threat Runtime Audio Integration and Ability Profile Audit

**Version:** 1.0  
**Review date:** 27 December 2026  
**Status:** Static branch/source audit; implementation contract proposal; no production audio wiring  
**Scope:** PR #40 ThreatAbilityCatalog/ThreatService, PR #35 MapManifestCompiler integration, earlier PR #14 effect services, Roblox client/server transport and AudioPlayer lifecycle.

## 1. Executive conclusion

The newer five-map Threat work supersedes the earlier name-only comparison against the legacy MonsterEffectCatalog/DisasterEffectCatalog, but it does not yet close audio implementation.

The current draft Threat catalog defines all 21 stable map ability IDs and assigns each:
- a Threat archetype, map and controller mode;
- an effect route and targeting mode;
- a telegraph/counterplay description;
- a versioned EffectDefinitionId placeholder;
- cooldown, range, resource, telegraph, animation, audio, VFX, accessibility and concurrency profile references.

Every definition remains DesignOnly and NumericTuningApproved=false. Every AudioProfileId is a TBD placeholder. The EffectDefinitionId is generated as EFFECT_ + AbilityId; this is a stable naming convention, not proof that an EffectDefinition or executable AbilityRuntime exists.

ThreatService implements a promising server-authoritative request/telegraph/commit/recovery state machine. It does not currently publish a client presentation event stream, own an AudioDirector, or connect AudioProfileId to audio keys/assets. Its six AbilityRuntime methods are injected dependencies; the runtime must actually implement them and own effect-specific validation and execution.

**Production implication:** treat PR #40 as the current Threat orchestration design, not the old per-ability effect catalog as the definitive mapping. Keep the older catalog modules as legacy/prototype adapters until an explicit migration or deprecation plan is approved. Do not wire production audio to both paths.

## 2. Branch and pull-request provenance

Game repository: [enginejank-arch/Afterlife](https://github.com/enginejank-arch/Afterlife)

| Work | PR / branch | Status | Evidence |
|---|---|---|---|
| Five-map Threat catalog and orchestrator | [PR #40](https://github.com/enginejank-arch/Afterlife/pull/40), codex/rs-threat-service | Open, draft, not merged | Head commit 0574d9019cc7b221884a9c832127b9ee1dfd9abf |
| CombatService parent | [PR #37](https://github.com/enginejank-arch/Afterlife/pull/37), codex/rs-combat-service | Open, draft, not merged | PR #40 is 27 commits ahead of its base, 0 behind |
| Manifest compiler integration | [PR #35](https://github.com/enginejank-arch/Afterlife/pull/35), codex/rs-matchplace-manifest-compiler-integration | Open, draft, not merged | PR #40 is 46 commits ahead of this parent branch |
| Five-map manifest and greybox authoring | [PR #21](https://github.com/enginejank-arch/Afterlife/pull/21), codex/rs-three-map-manifest-authoring | Open, draft, not merged | This stack is divergent from PR #40's stack: 176 commits ahead / 76 behind in the inspected compare |
| Earlier controller/hazard prototype | [PR #14](https://github.com/enginejank-arch/Afterlife/pull/14), implementation/five-map-runtime-registration | Open, draft, not merged | Older implementation path; do not assume it is the active owner after PR #40 |

The PR #21 manifest/greybox stack and PR #40 Threat orchestration stack are not a single linear source head. Any merge or port must preserve both stacks deliberately and reconcile MapCatalog, MapManifestCatalog, controller modes, source module ownership and tests. Do not cherry-pick the older ability/effect catalog into the newer ThreatService path without a migration decision.

## 3. What ThreatService actually owns

The current ThreatService constructor requires:
- Players
- RoleService
- AbilityCatalog
- AbilityRuntime
- Now
- OperationIdFactory

The required AbilityRuntime API is:
1. ValidateAndReserve
2. StartTelegraph
3. CommitEffect
4. ReleaseReservation
5. GetEffectStatus
6. CancelTelegraph

ThreatService itself owns:
- match/map/archetype/controller-mode validation;
- exact roster validation (2–12 participants, one Threat, 1–11 Survivors);
- role authorization;
- phase allowlist and PhaseRevision fencing;
- client request payload fingerprint/idempotency;
- separate server-generated AbilityRequestId and EffectId;
- request state / telegraph / effect-commit / cleanup orchestration;
- uncertain commit reconciliation using the same EffectId;
- refusing match cleanup when the effect outcome or cleanup remains unresolved.

The AbilityRuntime must own the actual effect-specific execution, resource reservation, geometry/target checks, server-side impact validation, world state and effect cleanup. ThreatService is orchestration, not a substitute for CombatService, MapHazardService, MovementService, or the controller's concrete world effect.

## 4. ThreatService state machine and audio-safe transition rules

Observed request states include Requested, ResourceReserved, Telegraphing, EffectCommitted, Applied, RecoveryPending, Rejected and Cancelled. Internal stages include Validation, Telegraph, EffectCommit and Cleanup.

| ThreatService/runtime outcome | Meaning | Audio permission |
|---|---|---|
| Request received / Requested | Request recorded; validation may not have completed | No world cue; optional private neutral UI response only |
| ValidateAndReserve: Succeeded | Server accepted the request and reserved required resources | No impact/completion cue; this is not the telegraph yet |
| StartTelegraph: Succeeded | Server runtime confirmed the telegraph state and duration | Start approved warning/wind-up cue for approved recipients |
| Telegraphing | Warning interval is active | Sustain/stop only from state transition; client does not own the deadline |
| EffectCommitted | Commit procedure started; result may still be unknown | No success/impact cue yet |
| CommitEffect: Pending/Unavailable or exception | Outcome uncertain | No success cue; preserve same EffectId and reconcile |
| CommitEffect: Succeeded/AlreadyApplied | Owning runtime confirms applied effect | Play committed effect cue once, if that event represents actual applied gameplay effect |
| CommitEffect: Rejected/Conflict | Effect did not commit or payload conflicts | No impact cue; cancellation/failure cue only after final cleanup state |
| CancelTelegraph / ReleaseReservation success | Pre-commit ability was safely cancelled and resources released | Stop warning loop; cancellation/abort feedback if visible to recipient |
| Cleanup Pending | Telegraph/reservation restoration incomplete | Do not claim ability ended cleanly; keep adapter in recoverable state |
| RecoveryPending | Request/effect outcome is uncertain or cleanup is pending | No success cue; show neutral pending state where appropriate |
| Applied | Effect is committed | Dedupe by EffectId + transition ID; no replay on snapshot reconciliation |
| DestroyMatch refused | An effect commit or cleanup remains unresolved | Match cleanup audio must not imply all ability state is cleared |

Important implementation nuance: ThreatService sets State to EffectCommitted before calling CommitEffect. Therefore an audio bridge must not use that state alone to play an impact or success cue. It must wait for a confirmed runtime result, or for a separate domain event from the actual effect owner.

The copied ability request snapshot contains a match-wide Revision in the ThreatSnapshot but no per-request StateRevision/EventId. Revision increments are not guaranteed on every request-state transition (for example, reservation can occur without the same revision increment used at telegraph start/phase transition). A production bridge needs explicit per-request transition identity.

## 5. Recommended Threat event envelope

Add a server-only event adapter or event publisher over the authoritative transitions. It should create a safe client-facing notification only after the owning service has produced the outcome.

Required fields:
- SchemaVersion
- EventId (unique and stable for this exact transition)
- MatchId
- MapId
- MapVersion
- PhaseRevision
- AbilityRequestId
- EffectId
- AbilityId
- EventStage (TelegraphStarted, EffectApplied, EffectCleared, TelegraphCancelled, RecoveryCompleted)
- RequestRevision (monotonic per AbilityRequestId)
- OccurredAtServerTime
- AudiencePolicy
- AudioKey (resolved from the approved static audio profile; never client-supplied)

Optional fields:
- RegionId only when the receiving audience is already authorized to know the affected region;
- a bounded intensity enum;
- a duration/deadline only for state rendering, using server timestamps;
- a coarse directional cue only when that information is already authorized by the ability's counterplay policy.

Never include:
- arbitrary asset IDs;
- full ThreatService.GetThreatSnapshot payloads;
- private roster or target identity;
- exact hidden Survivor positions;
- raw AimHint or client coordinates;
- resource reservation data or internal exceptions;
- private Warden Intel hints to general Survivor recipients.

Use an internal BindableEvent only for same-side server service communication. BindableEvents do not cross the client/server boundary. The event bridge must sanitize and authorize recipients before using a reliable RemoteEvent for discrete gameplay-significant cues. Do not use UnreliableRemoteEvent for ability warning, impact, cancellation or completion semantics: it is unordered/unreliable and can drop packets. It may be considered for non-critical frequent presentation telemetry only.

## 6. Exact 21-ability audio profile and owning-effect route matrix

The AudioProfileIds below are not assigned assets or final AudioKeys. They are profile slots defined by the draft Threat catalog, currently all TBD.

| Map / Threat | AbilityId | EffectRoute / TargetingMode | Minimum cue stages | Gap to close |
|---|---|---|---|---|
| Hollow Forest / Warden | HF_SCENT_TRACE | ThreatIntel / Sector | Controller activation/result; optional Survivor-facing disclosure event only if approved | Private hint path and Survivor disclosure policy need explicit event recipients |
| Hollow Forest / Warden | HF_POUNCE | Combat / Directional | Wind-up, confirmed attack/effect, recovery/cancel | CombatService effect definition and committed outcome adapter |
| Hollow Forest / Warden | HF_ROOT_SNARE | MapHazard / GroundZone | Placement warning, armed, trigger outcome, expire/disarm | MapHazard runtime + explicit trap-trigger event |
| Hollow Forest / Warden | HF_ECHO_HOWL | ThreatIntel / Sector | Controller result; authorized broad Survivor tell if intended | Intel privacy boundary and fair audible/visual cue recipient policy |
| Hollow Forest / Warden | HF_SHADOW_STEP | Movement / Self | Start, conceal/reposition, exit/reveal, recovery | Movement owner and visibility state events must exist; no fake teleport or attack while concealed |
| Forgotten Valley / Tempest | FV_PRESSURE_FRONT | MapHazard / Region | Forecast, warning, active, recovery | MapHazard region state with actual effect boundary/direction |
| Forgotten Valley / Tempest | FV_FLASH_FLOOD | MapHazard / Region | Forecast/warning, rise, actual passability transition, drain/recovered | Active audio must match authoritative collision/passability, not visual water alone |
| Forgotten Valley / Tempest | FV_GRID_BLACKOUT | MapHazard / Region | Transformer warning, lights/power off, restore | Preserve HUD/navigation warning channel during blackout |
| Forgotten Valley / Tempest | FV_STRUCTURAL_SHOCK | Shelter / GroundZone | Creak/warning, confirmed active structural effect, recovered | EffectRoute=Shelter does not clearly identify structural hazard owner; resolve owner before wiring |
| Rookery Fairgrounds / Bellman | RF_TOLLING_BELL | ThreatIntel / Sector | Bell wind-up, bounded sector signal, expiry | Recipient authorization; do not expose exact target identity or positions |
| Rookery Fairgrounds / Bellman | RF_MIRROR_LURE | MapHazard / GroundZone | Placement/warning, lure active, expiry/destroyed | Decoy lifetime/source event and real-vs-lure verification contract |
| Rookery Fairgrounds / Bellman | RF_RIDE_REVERSAL | MapHazard / Mechanic | Mechanical warning, route/ride state changed, restored | Machine/route state owner and one-segment bound |
| Rookery Fairgrounds / Bellman | RF_SHOWTIME | MapHazard / Region | Stage warning, affected region active, recovery | Pressure-region implementation and privacy-safe activity cue |
| Ashglass Foundry / Breaker | AF_GROUNDING_BLOW | Combat / GroundZone | Body wind-up, marked zone, confirmed impact/effect, recovery | Combat owner + hit/impact confirmation; do not confuse miss and impact |
| Ashglass Foundry / Breaker | AF_RIPPER_CHARGE | Combat / Directional | Shoulder load, committed lane, collision/miss result, recovery | Combat/movement owner; server result not animation marker |
| Ashglass Foundry / Breaker | AF_FORGE_LOCK | MapHazard / Mechanic | Machine warning, lock confirmed, release/expiry | Route machine state and alternate path state |
| Ashglass Foundry / Breaker | AF_TEMPERED_HIDE | Combat / Self | Defensive state starts, expires, recovery | Combat status owner; never imply invulnerability without actual effect |
| Cinderline Ridge / Wildfire | CR_WIND_SHIFT | MapHazard / Region | Forecast, shift applied, settled | Wind vector / fireline update from authoritative region state |
| Cinderline Ridge / Wildfire | CR_SPOT_FIRE | MapHazard / GroundZone | Marked ignition warning, ignition confirmed, spread/contained | Separate ControllerIgnition from SpreadPropagation event causes |
| Cinderline Ridge / Wildfire | CR_SMOKE_SURGE | MapHazard / Region | Smoke warning/front, active visibility state, clear/recovered | Navigation and smoke state must agree; maintain visual equivalents |
| Cinderline Ridge / Wildfire | CR_FALLING_TIMBER | Shelter / GroundZone | Crack/warning, committed fall, confirmed impact, settled | EffectRoute=Shelter does not clearly identify falling-timber owner; resolve owner before wiring |

### EffectRoute owner decision required

Two definitions use EffectRoute=Shelter although their semantics are localized environmental hazards:
- FV_STRUCTURAL_SHOCK
- CR_FALLING_TIMBER

Do not quietly route them to ShelterService or MapHazardService. Decide and document whether the effect owner is MapHazardService, a dedicated StructuralHazard/WorldHazard runtime or a split orchestration route. Audio follows the actual effect owner outcome, not the string label alone.

## 7. Phase policy mismatch

The current ThreatAbilityCatalog constructor hardcodes ActivationPhaseAllowlist = { "Active" } for all 21 abilities. The older PR #14 MonsterControllerService/DisasterControllerService implementation used a broader phase allowlist including Preparation, Active, Escalation and FinalObjective.

The map specifications mostly describe abilities as match pressure, but they do not constitute a complete phase matrix. Resolve this before implementation:
- decide if abilities can be activated only during Active;
- decide if late-game abilities are permitted during Escalation/FinalObjective;
- define telegraph behavior when phase changes;
- ensure the phase revision change cancels pre-commit requests and audio;
- ensure no ability can continue after Results/cleanup.
Do not silently retain old broader allowlists or silently narrow an approved owner rule.

## 8. Profile-to-asset and runtime integration gaps

Before an ability is production-ready, its catalog row needs approved values for:
- CooldownProfileId
- RangeProfileId
- ResourceCostProfileId
- TelegraphProfileId
- AnimationProfileId
- AudioProfileId
- VfxProfileId
- AccessibilityProfileId
- ConcurrencyProfileId
- EffectDefinitionId and EffectDefinitionVersion

The current catalog deliberately fails IsProductionReady while any profile is TBD. A generic shared audio key is not enough for each ability: profile needs the exact AudioKey(s), stage relationships, spatial mode, recipient policy, priority, concurrency group, cooldown/variation rules, caption key, accessibility equivalent, base gain and tested output.

Roblox AudioPlayer facts relevant to implementation:
- Prefer AudioPlayer.Asset; AudioPlayer.AssetId is deprecated.
- AudioPlayer.IsReady is local/non-replicated and may become false under memory pressure.
- AudioPlayer.Ended does not fire for looping playback or if playback is stopped early; use IsPlaying changes and your own state/cleanup.
- AudioPlayer.Play/Stop replicate server-to-client; prefer client presentation from a sanitized server event when exact audience/privacy/variant/settings are required.
- AudioEmitter requires a valid spatial parent (Attachment, Camera or PVInstance); create per-actor/per-region emitters deliberately, not under arbitrary Folder containers.
- BindableEvents are same-side only. Use server internals to notify the bridge, then reliable RemoteEvent for discrete ability state transitions.

## 9. Required implementation tests

1. Threat ability request accepted but validation pending: no world telegraph/success cue.
2. StartTelegraph fails: no warning cue or clean-start indication.
3. StartTelegraph succeeds: exactly one authorized warning cue and visual/caption equivalent.
4. Same client RequestId + same payload returns prior request state; cue does not replay.
5. Same RequestId + changed payload returns Conflict; no cue.
6. EffectCommitted entered but CommitEffect pending/unknown: no impact cue.
7. CommitEffect returns Succeeded or AlreadyApplied: exactly one confirmed effect cue.
8. Duplicate EffectId/Applied outcome and reconnect snapshot do not replay one-shot audio.
9. PhaseRevision advances during a telegraph: warning stops only after server-confirmed cleanup; no impact cue.
10. PhaseRevision advances after effect commit begins: do not claim cancellation; reconcile effect outcome before final state.
11. Cleanup is Pending: audio loop remains reconcilable and does not play a final recovered cue prematurely.
12. Scent Trace/Echo Howl/Tolling Bell recipient tests prove no unauthorized exact player or target identity leaks.
13. Every effect route is implemented and has one owner; no ability relies on string convention alone.
14. Every ability AudioProfileId resolves to a versioned, approved profile; TBD is a hard readiness failure.
15. All 21 abilities retain visual/text equivalents for critical warning information under mute, mono, captions-only, low-effects and touch/gamepad.
16. Match destroy refuses to report clean completion while an ability effect/telegraph cleanup is unresolved.

## 10. Recommended implementation order

1. Reconcile PR #21 manifests with the PR #35 compiler / PR #40 Threat stack; do not merge divergent stacks by assumption.
2. Fix all objective-point ID/region defects identified in [[PR21 Five-Map Manifest Objective-Point Cross-Reference Defect Audit]].
3. Pin a single MapCatalog/MapManifestCatalog/MapManifestCompiler source contract and validate manifest ability IDs against ThreatAbilityCatalog during compilation.
4. Resolve EffectRoute owner for Structural Shock and Falling Timber, and finalize all six AbilityRuntime methods.
5. Add transition EventIds + per-request RequestRevision to ThreatService and require explicit owner outcome events from AbilityRuntime.
6. Add sanitized server event bridge with audience policy; keep ThreatService snapshots private.
7. Author all 21 audio profiles and their asset registry bindings.
8. Integrate one monster vertical slice (Warden Pounce or Root Snare) and one disaster vertical slice (Tempest Flash Flood or Wildfire Spot Fire) with Studio tests and listen checks.
9. Add remaining ability adapters map-by-map; do not wire speculative cues while owners/profile values remain absent.

## 11. Sources

Internal GitHub:
- [PR #40 — ThreatAbilityCatalog and ThreatService](https://github.com/enginejank-arch/Afterlife/pull/40)
- [ThreatAbilityCatalog.lua on PR #40 head](https://github.com/enginejank-arch/Afterlife/blob/codex/rs-threat-service/src/server/Services/ThreatAbilityCatalog.lua)
- [ThreatService.lua on PR #40 head](https://github.com/enginejank-arch/Afterlife/blob/codex/rs-threat-service/src/server/Services/ThreatService.lua)
- [MapManifestCompiler.lua on PR #40 head](https://github.com/enginejank-arch/Afterlife/blob/codex/rs-threat-service/src/server/Services/MapManifestCompiler.lua)
- [PR #35 — manifest compiler MapLoader integration](https://github.com/enginejank-arch/Afterlife/pull/35)
- [PR #21 — five-map manifests and Studio greybox authoring](https://github.com/enginejank-arch/Afterlife/pull/21)
- [[Five-Map Audio Cue Ledgers and Runtime Source Reconciliation]]
- [[Audio Gameplay Event Contracts and Authority Matrix]]

Roblox Creator Hub:
- [Securing the client-server boundary](https://create.roblox.com/docs/scripting/security/client-server-boundary)
- [Remote events and callbacks](https://create.roblox.com/docs/scripting/events/remote)
- [BindableEvent API](https://create.roblox.com/docs/reference/engine/classes/BindableEvent)
- [UnreliableRemoteEvent API](https://create.roblox.com/docs/reference/engine/classes/UnreliableRemoteEvent)
- [AudioPlayer API](https://create.roblox.com/docs/reference/engine/classes/AudioPlayer)
- [AudioEmitter API](https://create.roblox.com/docs/reference/engine/classes/AudioEmitter)

**Boundary:** This document is a static review of draft PR source and current platform documentation. It does not prove PR merge, runtime composition, AbilityRuntime implementation, map readiness, audio event transport, imported assets, actual audio IDs, Studio execution, tests run, playtests or release.


## 12. Manifest compiler input coverage — additional blocker

The PR #40 branch's MapManifestCatalog is a hand-authored code projection of design-only YAML content, not a parser/importer of the PR #21 YAML. Its projection currently carries regions, objective nodes, ability IDs, hazard zones, resources and shelters, but not the richer YAML Interactions and ObjectivePoints arrays.

The PR #40 MapManifestCompiler compiles objective nodes and their dependency graph but likewise does not output ObjectivePoints or InteractionDefinitions. Therefore it cannot validate the point/interaction ObjectiveId/RegionId crosswalk defects documented in [[PR21 Five-Map Manifest Objective-Point Cross-Reference Defect Audit]]. Fixing PR #21 YAML without porting those structured point records into the canonical compiler input/output would not make runtime conformance true.

Threat/audio implementation must wait for a single source-of-truth manifest pipeline that preserves objective points and interaction definitions and emits the exact validated crosswalk into the immutable compiled manifest / MatchContext. The objective event adapter then keys audio only from the committed ObjectiveId in that same version-pinned manifest.

Do not imply that PR #21's static YAML validation is enforced by PR #35/40 production compiler. The branches are divergent and the code-side manifest projection is not lossless with respect to the YAML's interaction graph.
