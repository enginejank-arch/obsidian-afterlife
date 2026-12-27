# Ruined Season — Five-Map Gameplay Runtime Wave 01

**Date:** 2026-12-27  
**Status:** Source increment committed on a branch stacked on the five-map foundation PR; draft, unverified, not runtime-ready.  
**Authority:** OD-063/OD-064, canonical Ruined Season map specifications, versioned manifests and the five-map runtime integration backlog.

## Scope preserved

V1 remains exactly five dedicated pairings:
- Hollow Forest / Warden — embodied hunter.
- Rookery Fairgrounds / Bellman — embodied hunter.
- Ashglass Foundry / Breaker — embodied hunter.
- Forgotten Valley / Tempest — environmental controller.
- Cinderline Ridge / Wildfire — environmental controller.

Every pairing retains the 1 Survivor + 1 human Threat Controller minimum. Disaster Controllers do not receive a monster spawn. AI takeover is not introduced. Post-V1 threats remain in the separate Extra Threat and Map Expansion register.

## Source changes in this wave

### MapGreyboxFactory.lua

Adds a server-authored greybox template generator for all five MapCatalog entries. Each generated template includes:
- Two named Survivor spawn candidates.
- Required protected volumes and extraction marker.
- ObjectiveDefinitions matching the draft manifest IDs/dependency edges and RequiredPlayers=1.
- Resource spawn placeholders and shelter-zone markers.
- Either an embodied hunter start marker or a controller anchor plus eligible HazardRegions.
- Map-specific greybox landmark silhouettes and environment motifs.

All generated models carry GreyboxRevision=1 and ProductionArtApproved=false. They are provisional blockout geometry, not approved art, final navigation, production collision, streaming partitions, asset imports or a map-completion claim.

### MapLoader.lua

GetTemplate provisions a missing RuinedSeasonMaps root and missing map template using MapGreyboxFactory. The existing fail-closed runtime manifest gate remains before LoadMap can activate a map. Greybox provisioning does not set ManifestComplete or RuntimeReady and does not bypass missing version pins.

### ThreatAbilityService.lua

Adds a server-side orchestration boundary for the 13 catalogued embodied-hunter abilities:
- exact controller ownership is resolved from RoleService assignments for the supplied MatchId;
- map, controller mode and ThreatRole are allowlisted;
- match must pass an injected IsLiveMatch validator for the pinned MapVersion;
- energy, per-ability cooldown and recovery are tracked per match;
- effect execution is delegated to an injected authoritative EffectOwner; client damage, progress, outcome or arbitrary Instance arguments are not accepted.

The effect owner, combat/condition/trail/noise/route adapters, threat character rigs, ability remotes and MatchPlace composition are not delivered by this wave. The service is not yet constructed by MatchPlaceBootstrap.

### ThreatRigFactory.lua and ThreatCharacterService.lua

Adds provisional R6 greybox rigs for Warden, Bellman and Breaker with role-specific silhouettes. ThreatCharacterService validates the exact MatchId assignment, embodied-hunter mode, live phase and pinned MapVersion, then assigns the server-owned rig to the selected controller's Player.Character. Disaster Controllers are rejected by this physical-character path. These are blockout rigs, not final art or animation-ready production assets; the service is not yet wired into MatchPlaceBootstrap.

### ObjectiveInteractionService.lua

Adds server-created ProximityPrompts to the stable ObjectiveMarkers in the active greybox. The server validates the exact Survivor assignment for the MatchId, live phase, pinned MapVersion, target marker, range, line of sight and per-player/objective cooldown, then generates the operation GUID and derives a fixed progress increment before calling ObjectiveService. Client-supplied target Instances, progress, completion flags and operation IDs are not accepted. Resource/item consumption and authored multi-step interaction UX remain outstanding.

### EscapeCoordinator.lua

Separates objective extraction readiness from an individual Survivor escape. It validates exact role assignment, live phase, map version, final objective completion, extraction range and line of sight, then delegates an idempotent per-UserId commit to an injected durable EscapeRepository. That durable repository is not yet implemented and the coordinator is not yet wired into MatchPlace.

### MapHazardService.lua

Adds the Tempest/Wildfire controller-state lifecycle:
- exact controller ownership and EnvironmentController mode;
- live-match and pinned-map-version validation;
- server-authored eligible-region allowlisting;
- per-match Pressure, ability cost, cooldown and bounded duration;
- forecast event before activation and expiry cleanup; maximum two concurrent hazards per match and conservative exclusion against spawn, first-objective and extraction protected volumes;
- explicit server hazard-state attributes for pressure front, flood, blackout, structural stress, wind shift, ignition, smoke and timber events.

This is the control/state foundation only. It does not yet simulate physical weather, water, fire, smoke, collapse, character damage, shelter damage or route/objective consequences. Those must be owned by dedicated world-effect services and validated against counterplay constraints.

## Readiness and integration status

| Gate | Status |
|---|---|
| Five stable map/threat identities | Source implemented in preceding PR #99; static only |
| Five generated greybox template definitions | Source implemented in this wave; not executed in Studio |
| MapLoader greybox provisioning | Source implemented; fail-closed manifest gate retained |
| Three provisional embodied monster rigs and exact-match spawn service | Source implemented; templates are greybox-only and service is not wired |
| 13 embodied threat ability admission lifecycles | Source foundation; effect owner absent and unwired |
| 8 disaster hazard controller lifecycles | Source foundation; physical hazard simulation absent and unwired |
| Full YAML/catalog compiler and all version pins | Outstanding |
| Trusted objective interaction adapter | Source implemented; server prompts/validation exist, but MatchPlace wiring and resource/item transaction integration remain outstanding |
| Individual per-UserId extraction/escape ledger | Coordinator source implemented; durable EscapeRepository and MatchPlace/result wiring remain outstanding |
| Resource/recipe/buildable/shelter runtime catalogs | Outstanding |
| MatchPlace composition and lifecycle | Outstanding; coordinate with OD-096 |
| Controller UI, remotes and Survivor telegraph HUD | Outstanding |
| Threat rigs, animations, audio, VFX and approved map assets | Outstanding |
| Automated Luau tests, Roblox Studio and 1v1 multiplayer verification | Not run |

## Required next wave

1. Reconcile the source increment with the open OD-095/OD-096 matchmaking and MatchPlace composition work. Do not bypass their contracts.
2. Implement a trusted objective/world interaction adapter. Client intent must resolve to server-authored IDs; server derives progress and operation IDs.
3. Implement per-player escape state and match result integration; extraction readiness is not proof that any individual escaped.
4. Implement effect-owner services: hunter combat/conditions/traces/noise/route interaction and disaster water/fire/smoke/weather/structure/lighting/route effects.
5. Wire MapLoader, RoleService, ObjectiveService, ThreatAbilityService and MapHazardService into the authoritative MatchPlace lifecycle with one controller and at least one Survivor.
6. Complete map-specific resources, recipes, shelters, route graph and population scaling from canonical catalogs.
7. Run Luau parse/type/static checks, automated tests, Studio server/client tests and a recorded 1v1 playtest for each pairing.
8. Promote no map to RuntimeReady until its full dependency/version/asset/solo-playability evidence is accepted.

## Verification statement

This wave was committed to a feature branch. Source inspection only. No Luau parser/type checker, automated test runner, Roblox Studio session, live server, multi-client test, publish or deployment was run. The five generated greyboxes and the two controller services must not be described as five playable maps or completed monsters/disasters.


### Additional embodied-threat follow-up

- ThreatRigFactory generates provisional R6 rigs only. Replace them with approved Warden, Bellman and Breaker production rigs, then author locomotion/attack/recovery animations, collision and hitbox profiles, audio/VFX and accessibility cues.
- ThreatCharacterService exists as a server module but requires the MatchPlace composition owner to construct it after map load, role assignment and live-phase transition, and to despawn it on match cleanup/disconnect.
- Assigning Player.Character is the initial embodied-control route; verify camera, input, network ownership, respawn suppression, Humanoid state, death and disconnect behavior in Roblox Studio before enabling it.


### Objective and extraction adapter validation gates

- Objective marker folder must contain exactly one stable marker for every required manifest objective; no client-selected Instance or objective ID is trusted.
- Each prompt trigger must be rejected for a non-Survivor, wrong MatchId, non-live phase, stale MapVersion, excessive range, blocked line of sight, locked/terminal objective or cooldown violation.
- ObjectiveService remains the authoritative graph/progress owner. This greybox adapter uses a fixed server-derived progress increment; resource consumption, recipe requirements, repair states and objective-specific completion conditions must be added through trusted server-side operations before production readiness.
- Final objective completion represents extraction readiness only. EscapeCoordinator commits an individual UserId through a durable repository and must remain idempotent under duplicate requests, reconnect and retry.
- No match result or reward is implied by a local player attribute; durable escape records must be reconciled into the authoritative match result transaction.
