# Five-Map Threat Ability Phase, Effect Routing and Counterplay Parity Research Delta

**Date:** 27 December 2026  
**Project:** 001 — Ruined Season  
**Scope:** 21 V1 Threat AbilityIds, ThreatAbilityCatalog, ThreatService, MonsterControllerService, DisasterControllerService, MapHazardService, CombatService, ShelterService and map-specific counterplay  
**Status:** Static source and design reconciliation; no code edit, test run, Studio execution or human playtest performed  
**Game repo:** `enginejank-arch/Afterlife` · branch `codex/rs-threat-service` (PR #40 draft lineage)  
**Vault branch:** `production/ruined-season-map-gameplay-expansion`

## 1. Executive findings

All 21 current V1 AbilityIds match between the game-repository ThreatAbilityCatalog and the vault's ability registry. That confirms **identifier parity only**. The source definitions remain DesignOnly and NumericTuningApproved=false, and no injected AbilityRuntime/effect runtime is proven complete.

The deeper source comparison reveals four implementation risks:

1. **Three overlapping orchestration paths exist.** The PR #40 branch contains a generic ThreatService plus separate MonsterControllerService and DisasterControllerService. The MatchService source exposes setters for the separate controller services, while the generic ThreatService uses a separate AbilityRuntime/phase orchestration contract. Codex must select one canonical ability lifecycle or document a non-overlapping adapter split. Do not allow separate services to independently own cooldowns, warnings, target validation or effect mutation for the same AbilityId.
2. **Phase allowlist needs explicit design reconciliation.** The generic catalog helper defaults `ActivationPhaseAllowlist` to `{"Active"}`, while MatchService's lifecycle includes Active, Escalation and FinalObjective. Some map blueprints require meaningful controller decisions during late objective and escape pressure. If the generic ThreatService becomes canonical, ability phase eligibility must be authored per ability and approved—not left globally Active by accident. If controller-specific services remain canonical, their phase policy must still be aligned with MatchService and the map design.
3. **EffectRoute names do not prove effect implementation.** Ability definitions route effects to ThreatIntel, Combat, Movement, MapHazard or Shelter owners. Several routes need explicit contracts: Structural Shock and Falling Timber route to Shelter, while their designs also imply environmental route/debris state; Mirror Lure/Showtime/Ride Reversal need map-state and privacy guarantees; movement/intel effects need Survivor information boundaries. The injected AbilityRuntime is still a missing integration dependency.
4. **Counterplay is partly represented as prose and tags, not complete action/target contracts.** A design says "silence stage power", "disarm trap", "use cover", "reach high ground" or "suppress fire", but the server must know the exact registered target/point/stage, route/shelter exclusions and state transition. No ability should rely on an optional or unimplemented prompt as its only response.

## 2. Current source architecture and overlap

### 2.1 Generic ThreatService

PR #40 adds `src/server/Services/ThreatService.lua` and a typed `ThreatAbilityCatalog.lua`. ThreatService's intended lifecycle is:
- validate actor role/archetype, match/map/phase and phase revision;
- resolve an AbilityId against the catalog;
- validate eligible target/region and action budget/cooldown;
- reserve an idempotent AbilityRequestId/EffectId;
- telegraph;
- commit through injected AbilityRuntime/effect owner;
- recover and clean up.

It also exposes phase propagation and readiness expectations. The generic ThreatService is the clearer long-term catalog-driven lifecycle, but its injected AbilityRuntime implementation and MatchService composition are still blockers.

### 2.2 MonsterControllerService and DisasterControllerService

The same PR #40 branch contains separate controller service modules:
- MonsterControllerService for Warden/Bellman/Breaker;
- DisasterControllerService for Tempest/Wildfire.

These modules have independent request/validation code and role-specific RemoteEvents. Their existence alongside the generic ThreatService creates a source-of-truth choice:
- either the specialized controller services are the actual ingress/orchestration adapters and call a shared ThreatService/effect runtime;
- or generic ThreatService is the single mutation owner and the specialized modules only present client input/transport;
- or each is explicitly separated by mode with shared catalog, version, phase, cooldown and effect ownership.

Do not run two complete orchestrators over the same request. This can create duplicate cooldown ledgers, duplicate warning/active effects, inconsistent phase checks and inconsistent cleanup.

### 2.3 MatchService wiring

The inspected MatchService has `SetMonsterControllerService` and `SetDisasterControllerService` extension points. The generic ThreatService branch has its own `ApplyMatchPhase` concept, but the current source graph must be checked to ensure the service actually receives every phase transition and is destroyed with the match.

Codex must trace:
1. who constructs each controller service;
2. which one MatchService owns;
3. which service is the only client remote request receiver;
4. how MatchId/MapId/MapVersion/ControllerMode is pinned;
5. how Preparation → Active → Escalation → FinalObjective → Results is propagated;
6. how a pending warning is canceled or resolved on phase transition;
7. who owns cooldown/action budget and effect cleanup;
8. how controller disconnect/role loss and rejoin affect pending effects.

A setter alone is not proof of initialization, phase propagation or lifecycle ownership.

## 3. Ability catalog phase policy

The ThreatAbilityCatalog currently supplies a default `ActivationPhaseAllowlist = {"Active"}` in its helper unless an entry explicitly overrides it. MatchService supports later phases including Escalation and FinalObjective. The map designs include late pressure windows:
- Warden pressures facility and extraction approaches;
- Bellman may pressure gate release and perimeter escape;
- Breaker pressures shipping clearance and final gate approach;
- Tempest continues bounded storm/flood/route decisions during evacuation staging and escape readiness;
- Wildfire continues bounded wind/fire/smoke pressure as the Survivor signals and reaches evacuation.

**Do not assume every ability should run in every phase.** The required content decision is per AbilityId:
- Preparation: normally no damaging/route-denial Threat actions; initial orientation and safe setup.
- Active: core ability availability subject to target/cooldown/effect state.
- Escalation: selected abilities may be available to pressure later objectives/route decisions.
- FinalObjective: selected abilities may remain available for the final approach/escape; effects must not indefinitely stall individual escapes.
- Results: no new active gameplay effects; cancel pending requests and clean up.

The compiler must validate every ability's phase allowlist against the supported MatchService phase enum. If a map/ability lacks an explicit authored policy, fail closed rather than inheriting `{"Active"}` silently. Owner approval and greybox timing tests are required before extending phase eligibility.

## 4. Ability identifier and effect-routing audit

The source has 21 canonical AbilityIds. The following is a routing/contract summary for Codex; exact target selector and effect payload must be re-fetched from the current catalog head during implementation.

| Map / AbilityId | Source effect owner/route | Design intent | Counterplay / unresolved contract |
|---|---|---|---|
| Hollow Forest — HF_SCENT_TRACE | ThreatIntel | Recent trace sector inference | Coarse, expiring evidence only; no exact coordinates or permanent outline |
| Hollow Forest — HF_POUNCE | Combat | Committed physical gap-close attack | Defined attack lane, wind-up, collision, dodge/cover and miss recovery |
| Hollow Forest — HF_ROOT_SNARE | MapHazard / GroundZone | Discoverable physical trap | Server-approved placement; excludes all spawn/opening/required point/extraction volumes; disarm/expiry state |
| Hollow Forest — HF_ECHO_HOWL | ThreatIntel | Coarse recent activity inference | Sector/direction only; visual/caption equivalent; no exact wallhack |
| Hollow Forest — HF_SHADOW_STEP | Movement | Short reposition/concealment | Entry/exit tell; no damage while concealed; no teleport/unbounded relocation |
| Forgotten Valley — FV_PRESSURE_FRONT | MapHazard / Region | Bounded storm pressure | Forecast/warning/active/recovery; cannot global-wipe or remove every route |
| Forgotten Valley — FV_FLASH_FLOOD | MapHazard / Region | Bounded low-channel flooding | High-ground and route invariant; water/collision/route state parity |
| Forgotten Valley — FV_GRID_BLACKOUT | MapHazard / UtilityRegion | Local grid interruption | Objective/HUD/captions stay visible; backup/alternate circuit |
| Forgotten Valley — FV_STRUCTURAL_SHOCK | Shelter | Local structural stress/collapse | Clarify ShelterService vs route/debris state; protected objectives/shelters/route never all removed |
| Rookery Fairgrounds — RF_TOLLING_BELL | ThreatIntel / Sector | Broad temporary pressure sector | Sector cue, no exact position; Survivor route/cover response |
| Rookery Fairgrounds — RF_MIRROR_LURE | MapHazard / GroundZone | Bounded visual/sound lure | Never impersonates real player identity or trusted HUD/objective; expiry and clear signature |
| Rookery Fairgrounds — RF_RIDE_REVERSAL | MapHazard / Mechanic | One attraction/route segment changes state | Server-authored collision transition; warning; one segment; never all required routes |
| Rookery Fairgrounds — RF_SHOWTIME | MapHazard / Region | Localized stage pressure/reveal activity sector | Catalog describes activity sectors, not exact positions; counterplay includes silence stage power, cover or leave area; validate exact point/action |
| Ashglass Foundry — AF_GROUNDING_BLOW | Combat | Bounded heavy impact | Wind-up, hitbox/radius, hard-cover rules and recovery |
| Ashglass Foundry — AF_RIPPER_CHARGE | Combat | Committed charge lane | Bounded turn rate, collision, cover and miss recovery; no corner snap |
| Ashglass Foundry — AF_FORGE_LOCK | MapHazard / Mechanic | One route segment mechanically locked | Visible warning/expiry/emergency release; graph+physical path remain viable |
| Ashglass Foundry — AF_TEMPERED_HIDE | Combat / Self | Defensive state with mobility tradeoff | Explicit start/end, cost, mobility trade, no hidden invulnerability |
| Cinderline Ridge — CR_WIND_SHIFT | MapHazard / Region | Bounded wind vector change | Flags/smoke/ember/HUD agree; doesn't send active fire across all routes |
| Cinderline Ridge — CR_SPOT_FIRE | MapHazard / FuelRegion | Warned local ignition | Fuel eligible, firebreak state, warning countdown, suppression/evac route; protect pump/spawn/objective/extraction |
| Cinderline Ridge — CR_SMOKE_SURGE | MapHazard / Region | Bounded moving smoke front | Opacity/direction/edge; nav landmarks and objective information remain readable |
| Cinderline Ridge — CR_FALLING_TIMBER | Shelter / GroundZone | Local falling tree/limb hazard | Clarify ShelterService ownership vs route obstruction; registered fall footprint, no two-route blockage |

### 4.1 EffectRoute is not enough to establish ownership

`EffectRoute="Shelter"` for FV_STRUCTURAL_SHOCK and CR_FALLING_TIMBER is ambiguous relative to the map design:
- ShelterService typically owns structure health/protection/placement/damage.
- MapHazardService owns region hazard state, route closures/warnings and environmental effect lifetime.
- A falling timber can damage or temporarily block a route; that is more than shelter damage.
- Structural Shock may create a shelter/structure damage effect and a route/debris state.

Codex must state whether the effect is:
1. structure damage owned by ShelterService;
2. environmental route state owned by MapHazardService;
3. two coordinated effect operations with one EffectId/cleanup policy and explicit cross-service ownership.

Do not let ThreatService directly mutate ShelterService internals or MapHazardService route state outside the public effect contract. Add idempotency and cleanup tests for both route and structure effects.

### 4.2 Spatial exclusions and target model

The common catalog `SpawnExclusionTags` include SurvivorSpawn, ThreatSpawn, ProtectedObjective and ExtractionGrace. These are useful defaults but do not prove that every ability excludes:
- first interaction/arrival protection;
- required objective point radius and station/target;
- deterministic mandatory resource caches and fallback sources;
- shelter footprints / high-ground refuges;
- the only remaining route or bridge;
- disaster map ControllerAnchor/private command region.

The AbilityRuntime must resolve exclusions against a pinned server map context and apply an ability-specific target policy. Tags alone are not proof that target queries enforce the exclusion.

### 4.3 Numeric tuning remains unapproved

All 21 definitions are DesignOnly / NumericTuningApproved=false in the PR #40 source. Cooldowns, costs, concurrency, warning/active durations, ranges, radius, magnitude, effect duration, telegraph/audio/VFX IDs and target eligibility remain unapproved. Do not convert placeholders into production values.

## 5. Counterplay contract crosswalk

Every ability must have a source-backed response that can be executed through an implemented/shared Survivor interaction or simple movement. The current map designs already name many responses, but the target/stage registry must link them to exact world actions.

| Ability | Required counterplay proof |
|---|---|
| Warden Scent Trace / Echo Howl | Coarse/temporary information; creek/stone/decoy route exists and is server mode-aware |
| Warden Pounce | Character can physically leave attack lane or get behind validated hard cover during warning |
| Warden Root Snare | Trap is visible/discoverable; disarm/reroute point exists; trap cannot target protected zones |
| Warden Shadow Step | Entry/exit cue; concealment transition ends before damage; valid attack response window |
| Tempest Pressure Front | Forecast boundary and safe area; Survivor can relocate before active effect |
| Tempest Flash Flood | High-ground route/shelter remains; drainage/barrier action available if authored; never require a blocked low route |
| Tempest Grid Blackout | Emergency light/backup power, essential UI unaffected; optional mitigation does not become mandatory item gate |
| Tempest Structural Shock | Marked fall/structure footprint; route alternative; clarify shelter/route state ownership |
| Bellman Tolling Bell | Sector/caption cue; route/cover response; no exact location reveal |
| Bellman Mirror Lure | Verification cue and non-impersonation; optional sound board/second channel has a real registered point |
| Bellman Ride Reversal | One segment only; mechanical warning; unaffected alternate route and safe transition for players occupying the segment |
| Bellman Showtime | Stage power silence interaction, cover or leave announced sector; exact interaction/target/stage must exist |
| Breaker Grounding Blow | Visible radius/impact zone and reliable hard-cover or movement counterplay |
| Breaker Ripper Charge | Lane commitment and turn bound; cover and corner break behave physically |
| Breaker Forge Lock | Alternate path/emergency release; one segment; visible expiry |
| Breaker Tempered Hide | Distinct defensive state, movement trade; Survivor can disengage; no ambiguous hitbox vulnerability cue |
| Wildfire Wind Shift | Wind indicator parity; firebreak/low-fuel route remains safe |
| Wildfire Spot Fire | Eligible fuel, warning countdown, water/suppression resource path and protected zone exclusion |
| Wildfire Smoke Surge | Readable smoke edge and alternate sightline; captions/landmarks; reduced-effects mode |
| Wildfire Falling Timber | Projected fall direction/landing footprint; escape route and no critical geometry destroyed |

**Counterplay content gap:** the vault point registry has `RF_INT_SOUND_BOARD`, but the objective point/stage registry lists the exact point as region approval required and has no final approved physical target. That interaction should be an optional utility/counterplay target with stable point/region and a clear limited effect. It must not be silently removed or made a mandatory objective.

## 6. Tests the source branches do not yet prove

- one canonical controller/ability request pipeline (no duplicate generic + specialized mutation owners);
- MatchService sends all phase changes to the active controller/Threat service, including Results cleanup;
- every AbilityId phase allowlist aligns with the MatchService phase enum and has an explicit late-phase policy;
- no ability activates in Preparation or Results;
- pending Warning is cancelled or safely recovered when phase changes;
- each EffectRoute dispatches to the correct public owner API and receives one server EffectId;
- all effect target selection runs against pinned MapId/MapVersion and validates protected volumes/route/shelter invariants;
- no direct ThreatService mutation of CombatService, ShelterService or ObjectiveService bypassing the public owner;
- counterplay interactions exist and work in 1v1;
- ability/route/cooldown concurrency under one controller vs 1–11 Survivors;
- each ability has telegraph, active effect, hit/route impact, recovery and cleanup proof;
- disconnect/phase transition/duplicate request cannot leave orphaned hazard state;
- reduced motion/captions/audio-muted tests preserve telegraph fairness;
- performance at peak hazard VFX on real low-end hardware.

## 7. Branch/source status and limits

- The 21 AbilityIds in game source and vault registry have matching identifiers (previous source reconciliation confirmed 21/21).
- PR #40 remains an open/draft Threat-service lineage.
- Definitions are DesignOnly / NumericTuningApproved=false.
- The injected AbilityRuntime is not proven implemented or wired into MatchPlace.
- Separate MonsterControllerService and DisasterControllerService modules coexist with generic ThreatService; source ownership/wiring must be reconciled.
- No Roblox Studio test, threat playtest, physical counterplay test or server-client match was executed in this research.

## 8. Related vault authorities

- [[Architecture/2026-12-27 Five-Map Code PR Stack and Source Reconciliation]]
- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Objective Interaction Adapter Integration and Stage Enforcement Research Delta]]
- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Roblox Streaming, Interaction Security, Physics and Accessibility Research Delta]]
- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Spawn Distribution, Topology and Encounter Fairness Research Delta]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Interaction and World-State Registry]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Disaster Controller Command Deck UI and Network Contract]]
- five Threat Art Bibles and five complete gameplay blueprints.

**Conclusion:** the catalog has the correct V1 ability IDs, but the runtime still needs one canonical ability owner, approved phase policy, effect-owner integration, exact counterplay targets and a verified AbilityRuntime before any Threat ability can be called implemented.
