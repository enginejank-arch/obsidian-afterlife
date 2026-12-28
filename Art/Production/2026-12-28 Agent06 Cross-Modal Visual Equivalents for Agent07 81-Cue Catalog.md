# Agent 06 — Cross-Modal Visual Equivalents for Agent 07's 81-Cue Catalog

**Date:** 2026-12-28  
**Status:** Visual-equivalent proposals / design handoff only  
**Audio source:** Afterlife branch agent07/ruin-season-audio-runtime-foundation-2026-12-28  
**Files reviewed:** src/shared/Audio/AudioCueCatalog.lua, src/shared/Audio/AudioAbilityCueMap.lua  
**Related:** [[Products/Generated Asset Packs/2026-12-26 Ruined Season Cross-Modal Critical Cue Asset Kit Batch 018]], [[Art/Production/2026-12-28 Agent06 Material and Damage-State Prototype Crosswalk]]

## 1. Source evidence

Agent 07's current draft contains (source PR: [Afterlife PR #86](https://github.com/enginejank-arch/Afterlife/pull/86)):

- AudioCueCatalog.lua blob SHA: 06246993a91b05264246ef857d527c3d2a0aee82.
- AudioAbilityCueMap.lua blob SHA: 64c41cfc77a0141e07fff951cf4081ad5ffa0106.


- **81 semantic cue definitions** in AudioCueCatalog.lua.
- **21 AbilityId entries** in AudioAbilityCueMap.lua.
- **30 phase-to-cue mapping entries**, referencing 29 unique cue IDs (some shared recovery cues are reused).
- Every cue remains AssetId=nil, AssetStatus="Concept", PrototypeOnly=true.
- AudioCueCatalog assigns a VisualEquivalent caption string to Critical, Threat and UI buses by default. This is a semantic text fallback, not a finished visual asset or a registered visual cue ID.
- AudioAbilityCueMap is ProposedOnly and explicitly does not create gameplay events, authorize abilities or define timing.

This crosswalk maps visual representation to the existing semantic cue IDs. It does not modify Agent 07's branch, authorize triggers, define recipients or create gameplay mechanics.

## 2. Non-negotiable visual/audio contract

1. The same authoritative event and phase revision drives audio, visuals, HUD and captions. Audio playback completion never drives gameplay or visual state.
2. A visual equivalent must preserve the same meaning when audio is muted, low-volume, mono or unavailable.
3. Shape, motion, value and text carry meaning independently of hue, stereo, glow or particles.
4. No cue may reveal exact hidden-player positions, exact threat coordinates or unapproved strategic information.
5. No effect may invent a hazard footprint, direction, warning duration, countdown, impact result, safe route or counterplay.
6. A cue can be shown only to recipients authorized by the event contract. The recipient for several ability cues remains to be confirmed by Agents 05/07.
7. Ambience cues are not threat warnings. Environmental movement must not accidentally resemble an active telegraph.
8. Reduced-effects mode retains a stable shape/value/text equivalent; it does not delete critical meaning.
9. Use existing HUD and caption placements. Do not add a competing banner or world marker without Agent 04's review.
10. The visual cue is a presentation of an already-authorized state; it cannot cause, advance or confirm that state.

## 3. Map ambience equivalents — 20 cues

These are non-critical atmospheric treatments. They must not be mistaken for warnings, ability tells or gameplay-state transitions.

| Map | Audio cue IDs | Visual equivalent proposal |
|---|---|---|
| Hollow Forest | Map.HollowForest.Ambience.CanopyWind; Map.HollowForest.Ambience.ResearchHum; Map.HollowForest.Ambience.BranchDisturbance; Map.HollowForest.Ambience.FacilityPower | Low-amplitude canopy and understory motion; stable facility indicator/fixture hum; occasional branch movement without directional threat disclosure; steady utility status with no implied blackout. |
| Rookery Fairgrounds | Map.RookeryFairgrounds.Ambience.RideCreak; Map.RookeryFairgrounds.Ambience.Canvas; Map.RookeryFairgrounds.Ambience.MidwayWind; Map.RookeryFairgrounds.Ambience.DistantMetalResonance | Slow ride-frame sway, restrained canvas flutter, loose midway fabric movement and distant metal vibration. No ride activation, moving hazard or Bellman location cue. |
| Ashglass Foundry | Map.AshglassFoundry.Ambience.FurnacePressure; Map.AshglassFoundry.Ambience.MetalStrain; Map.AshglassFoundry.Ambience.SteamPressure; Map.AshglassFoundry.Ambience.CastingImpact | Subtle heat shimmer, restrained beam/pipe vibration, localized steam release and distant industrial vibration. No damage, heat radius, collapse or Breaker telegraph is implied. |
| Forgotten Valley | Map.ForgottenValley.Ambience.Rain; Map.ForgottenValley.Ambience.Floodwater; Map.ForgottenValley.Ambience.UtilityAlarm; Map.ForgottenValley.Ambience.ShelterInterior | Rain streaks and puddle ripples; water-surface movement/waterline staining; utility indicator without exact source disclosure; muffled exterior weather inside shelter. Shelter ambience must not claim safety. |
| Cinderline Ridge | Map.CinderlineRidge.Ambience.Fireline; Map.CinderlineRidge.Ambience.RidgeWind; Map.CinderlineRidge.Ambience.DryVegetation; Map.CinderlineRidge.Ambience.ContainmentTools | Distant restrained ember/smoke, ridge vegetation sway, dry brush movement and subtle hose/tool movement. No live fireline boundary or successful containment is implied. |

## 4. Embodied hunter equivalents — 28 cues

### Warden — Hollow Forest

| Cue ID | Visual equivalent proposal | Boundary |
|---|---|---|
| Threat.Warden.Presence | Non-directional Warden-nearby status using an existing HUD/caption slot and a restrained trail/eye motif. | No world-space bearing, exact distance or hidden position. |
| Threat.Warden.Attack.Windup | Loaded narrow silhouette, lowered center and long leading forearm; match the approved wind-up pose. | Agent 05 owns actual window and attack phase. |
| Threat.Warden.Attack.Impact | Brief contact-localized value accent and victim/prop reaction only after confirmed impact. | Never play before server-confirmed impact. |
| Threat.Warden.Recovery | Clear shoulder/arm release and return-to-balance pose. | Recovery does not imply safety until the state ends. |
| Threat.Warden.Ability.ScentTrace | Authorized Warden-side trail-evidence status or subtle trail-sector motif. | Audience and sector semantics must be confirmed; never mark a Survivor's exact location. |
| Threat.Warden.Ability.Pounce.Windup | Visible body load, facing axis and leading-limb separation; use a launch-lane shape only if gameplay supplies the approved lane. | No invented floor radius, countdown or direction. |
| Threat.Warden.Ability.RootSnare.Warning | Disturbed ground contour and a non-color warning mark, only where the authoritative warning state exists. | Do not outline a trigger volume or reveal hidden trap coordinates unless explicitly authorized. |
| Threat.Warden.Ability.EchoHowl | Listening/attention pose plus a short-lived sector cue and restrained forest resonance, without exposing exact location. | Do not use the effect to triangulate the Warden. |
| Threat.Warden.Ability.ShadowStep.Entry | Controlled concealment transition with stable edge/value fallback. | Do not erase the Warden's silhouette earlier or longer than the gameplay state permits. |
| Threat.Warden.Ability.ShadowStep.Exit | Distinct reappearance/onset contour only if the ability is confirmed and its authoritative exit telegraph is defined. | ShadowStep is present in Agent 07's ability map but absent from the current Warden Art Bible ability table; treat it as an unconfirmed extension. No concealment/reappearance visual should be implemented until Agent 05 and the owner confirm scope, audience and visibility semantics. No guessed emergence point or timing. |

### Bellman — Rookery Fairgrounds

| Cue ID | Visual equivalent proposal | Boundary |
|---|---|---|
| Threat.Bellman.Presence | Non-directional Bellman-nearby status with a restrained tolling/curtain motif. | No precise location or lure source. |
| Threat.Bellman.Attack.Windup | Upright-to-forward loaded pose; isolate the signature upper-body/prop silhouette. | Match only the approved rush wind-up. |
| Threat.Bellman.Attack.Impact | Brief confirmed contact accent and reaction. | No pre-confirmation hit flash. |
| Threat.Bellman.Recovery | Clear post-action settle pose and prop return. | Do not imply a guaranteed escape window. |
| Threat.Bellman.Ability.TollingBell | Distinct signature tolling-prop activation plus the existing marked pressure-sector indicator; keep decorative bells visually separate. | Do not create a new sector, direction or range. |
| Threat.Bellman.Ability.MirrorLure | Stable mirrored double-contour/suspicious-source motif with the existing "verify" semantic label and a second-channel verification affordance. | Do not identify the real source or expose hidden player position. |
| Threat.Bellman.Ability.RideReversal | Existing route-state indicator changes shape/value when the authoritative route segment changes; preserve the alternate mandatory route. | Do not animate a ride or close/open a route without the map state. |
| Threat.Bellman.Ability.Showtime.Windup | Bellman committed-rush silhouette: forward load, visible hands, prop profile and gameplay-provided lane cue. | No extra telegraph time or footprint. |

### Breaker — Ashglass Foundry

| Cue ID | Visual equivalent proposal | Boundary |
|---|---|---|
| Threat.Breaker.Presence | Non-directional Breaker-nearby status with a restrained heavy-metal motif. | No exact position. |
| Threat.Breaker.Attack.Windup | Broad upper-body load, visible head and leading forearms. | Match approved attack phase only. |
| Threat.Breaker.Attack.Impact | Brief confirmed heavy-impact value pulse and environmental reaction. | No damage or radius inferred from the effect. |
| Threat.Breaker.Recovery | Weight returns to planted stance; arms/shoulders visibly settle. | Do not imply vulnerability duration beyond gameplay state. |
| Threat.Breaker.Ability.GroundingBlow.Windup | Heavy lift/braced stance and leading-hand emphasis; pair with the gameplay-owned bounded impact marker. | No ground decal radius or impact timing invented. |
| Threat.Breaker.Ability.GroundingBlow.Impact | Confirmed ground-contact accent and approved local reaction. | Only after authoritative impact confirmation. |
| Threat.Breaker.Ability.RipperCharge.Windup | Low forward charge posture, shoulder-leading contour and gameplay-provided lane cue. | No path arrow or target marker unless approved. |
| Threat.Breaker.Ability.RipperCharge.Impact | Confirmed collision/contact accent. | No hit claim before the event. |
| Threat.Breaker.Ability.ForgeLock.Warning | Mechanical interaction/lock sequence and existing route-status presentation, including the authorized alternate route or emergency-release state. | Do not draw a new blocked area or alternate route. |
| Threat.Breaker.Ability.TemperedHide.Activated | More closed, braced defensive posture and a clearly readable slower-state label/pose shift. | No glow-only signal, armor plate or implied damage reduction unless the approved ability presentation explicitly requires it. |

## 5. Environmental Controller equivalents — 19 cues

### Tempest — Forgotten Valley

| Cue ID | Visual equivalent proposal | Boundary |
|---|---|---|
| Disaster.Tempest.PressureFront.Forecast | Layered storm-front silhouette plus existing forecast label/sector. | Sector footprint comes from the approved event, not this effect. |
| Disaster.Tempest.FlashFlood.Forecast | Rising waterline and explicit forecast label; use the existing high-ground route presentation only if authorized. | Do not invent flood height, safe ground or route access. |
| Disaster.Tempest.GridBlackout.Warning | Power-state glyph and explicit warning label; lighting may reinforce but never carry meaning alone. | No false blackout or interaction state. |
| Disaster.Tempest.StructuralShock.Warning | Restrained structural-stress contour and warning label. | No debris, collapse or damage unless confirmed. |
| Disaster.Tempest.Forecast.Warning | Shared forecast state marker and label. | Must not duplicate a specific forecast banner. |
| Disaster.Tempest.Wind.Escalation | Environmental wind-vector motion and state label. | Direction/strength only if authoritative and already player-visible. |
| Disaster.Tempest.Flood.Activation | Confirmed water-state transition, waterline and route-state update. | No visual-only flood activation. |
| Disaster.Tempest.Lightning.Warning | Electrical warning shape/value and caption; no full-screen flash. | No unapproved strike location or timing. |

### Wildfire — Cinderline Ridge

| Cue ID | Visual equivalent proposal | Boundary |
|---|---|---|
| Disaster.Wildfire.WindShift.Forecast | Wind-vector/streamer change and forecast label. | Direction only when the authoritative event exposes it. |
| Disaster.Wildfire.SpotFire.Warning | Localized ember/smoke marker and warning label. | No guessed radius or damage volume. |
| Disaster.Wildfire.SmokeSurge.Warning | Smoke-density layer with a stable warning icon/label. | Preserve visibility and reduced-effects readability; no invented route block. |
| Disaster.Wildfire.FallingTimber.Warning | Visible lean/branch-stress cue and warning label. | Do not draw an exact fall path unless the gameplay contract provides it. |
| Disaster.Wildfire.Forecast.Warning | Shared wildfire forecast marker and label. | No duplicate or conflicting forecast UI. |
| Disaster.Wildfire.Ignition | Confirmed localized ignition visual with a clear onset. | No ignition effect before authoritative state. |
| Disaster.Wildfire.WindShift | Updated wind-vector presentation after the confirmed change. | Do not imply direction before confirmation. |
| Disaster.Wildfire.SmokeWall | Smoke movement/visibility presentation. | Do not hide critical actors, routes or telegraphs. |
| Disaster.Wildfire.Firebreak.Contained | Firebreak/containment state indicator only after confirmed containment. | No success visual from audio playback or local timer. |

### Shared disaster/system cues

| Cue ID | Visual equivalent proposal | Boundary |
|---|---|---|
| Disaster.Hazard.Expired | Remove the active hazard presentation and show the existing expired/cleared state. | Expiry must come from the authoritative state revision. |
| Disaster.Infrastructure.Restored | Existing infrastructure status changes to restored with a clear shape/icon/text state. | Do not infer restoration from lights or sound alone. |

## 6. Shared gameplay and match cues — 14 cues

These cues should use existing UI state, icon and screen specifications rather than inventing additional world-space effects.

| Cue family / IDs | Visual equivalent |
|---|---|
| Gameplay.Objective.Activated; Gameplay.Objective.Progress; Gameplay.Objective.Completed; Gameplay.Objective.Failed | Existing objective state icon/label/progress treatment. Completion/failure must be distinct and server-confirmed. |
| Gameplay.Resource.Collected; Gameplay.Resource.Depleted | Existing resource inventory/status treatment; no extra pickup beacon or persistent world marker. |
| Gameplay.Interaction.Started; Gameplay.Interaction.Interrupted | Existing contextual interaction state and interruption treatment. Do not create a second competing banner. |
| Gameplay.Extraction.Available; Gameplay.Extraction.Progress; Gameplay.Extraction.Escaped | Existing extraction availability/progress/result state; escape is shown only after confirmed extraction. |
| Match.Phase.Escalation | Existing match-phase/urgency state, using the approved HUD hierarchy. |
| Match.Results.Victory; Match.Results.Defeat | Existing results screen and role/match outcome presentation. |


## 7. Agent 04 UI integration constraints

Agent 06 inspected Agent 04's draft client presentation components and theme:
- Components.lua blob SHA: 7dbdb8016736471b2a85fe76fa80578e482c2915.
- Theme.lua blob SHA: 7b88e4bb2f40e14b2ffd2b08200a4a93b7b804a2.
- Existing primitives include Panel, Label, SectionTitle, ActionButton and Status. No dedicated semantic cue/telegraph icon component or registered visual cue-ID map was found in this component module.
- Components.Status currently uses a narrow color marker plus text. That is not enough by itself for critical state communication; add an approved shape/icon or explicit symbol with text so meaning survives grayscale and color-vision differences.
- Static opaque-token review recorded Danger (#BE6762) on Surface (#141D27) at 4.30:1 and Edge (#41505B) on Surface at 2.04:1. Avoid Danger as the only normal-size text color on Surface and do not use Edge as the sole essential control boundary. See [[Design/Client/2026-12-28 Agent06 UI Theme Token and Contrast Review]].
- Use existing HUD placements and safe areas. Do not create a second banner, floating marker or new icon registry from this crosswalk; Agent 04 must approve any new component or placement.


The existing UI design document names conceptual components that are appropriate handoff targets: SemanticStatus, ObjectiveCard, InteractionPrompt, ThreatStateCue, TelegraphLayer, ProgressMeter and InputGlyph. These are design concepts, not actual exported components in Components.lua. Use them as design references only; Agent 04 owns any implementation and registration. Objective cues map to ObjectiveCard/ProgressMeter, interaction cues to InteractionPrompt, threat cues to ThreatStateCue/TelegraphLayer, and result cues to the Results screen concept. Extraction readiness remains distinct from individual escape.

## 8. Handoff and unresolved contracts

- **Agent 07:** confirm this crosswalk against the 81-cue catalog, cue recipients, VisualEquivalent semantics and event revision handling. The visual treatment descriptions are proposals, not registered visual cue IDs.
- **Agent 05:** confirm the actual ability/phase semantics, telegraph phases, impact-confirmation conditions, hazard footprints and any safe-route guidance. Agent 06 must not infer these.
- **Agent 04:** confirm existing HUD placements, icon registry, caption behavior, mobile safe areas and reduced-effects presentation. No new banner or screen is authorized by this document.
- **Agent 03:** review world-space visual footprints, map occlusion, landmark overlap, streaming and performance.
- **Agent 08:** validate evidence and acceptance claims; no Studio execution or playtest has occurred.

Open questions:
1. Which exact recipients receive each Threat/Disaster cue, especially Warden-only scent/trail cues and environmental Controller forecasts?
2. Which visual equivalents are world-space, HUD-only or caption-only under the approved UI contract?
3. Which cue IDs are critical enough to require captions, and are any existing captions too long for mobile?
4. Which event revision/state payload is authoritative for onset, active and recovery removal?
5. Which map sectors/route footprints are already authorized for display?

## 9. Verification boundary

The 81-cue and 21-ability/30-phase counts were checked directly against Agent 07's draft branch source. This is a design handoff, not runtime integration. No sound asset, visual cue asset, VFX binary, animation, Roblox upload, Studio execution or playtest was created. All mappings remain ProposedOnly until Agents 04/05/07 review and the owner approves them.
