# Ruined Season — Five-Map Disaster Controller Command Deck UI and Network Contract

**Scope:** Tempest / The Forgotten Valley and Wildfire / Cinderline Ridge  
**Status:** Detailed player-facing controller design and source-contract reconciliation; UI/runtime implementation not verified  
**Authority:** OD-063/064, Five-Map Map Portfolio, map blueprints, Threat Ability Catalog, MapHazardService contract and the game repository's Disaster Controller proposal/service branch  
**Source evidence:** Afterlife PR #21 and PR #40; source files named in §11.

## 1. Product rule: the Disaster Controller is not an embodied Monster

Tempest and Wildfire are human-operated strategic environmental roles. The controller:
- does not receive a humanoid Threat character in the Survivor play space;
- does not use a Monster ThreatSpawn or melee attack input;
- operates from a command-only client context;
- sees a server-authorized map/region/ability presentation;
- issues bounded ability intent by stable AbilityId + RegionId + RequestId;
- never sends arbitrary world coordinates, radius, target CFrame, duration, damage, fuel amount or hazard state;
- cannot directly mutate map/objective/Survivor state from the client.

The server-owned `ControllerAnchor` is a strategic camera/presentation anchor, not a physical character spawn and not permission for unrestricted map-wide scouting. The controller camera is bounded to authored map bounds and may expose only information approved for the current controller role.

This preserves the intended distinction:
- embodied hunters manipulate perception and space through physical movement;
- Disaster Controllers direct bounded environmental pressure through the command interface.

## 2. Command Deck information architecture

Use one shared command UI with map-specific data and visual language.

### 2.1 Desktop layout

| Area | Content | Behavior |
|---|---|---|
| Header/status | Map name, controller archetype, phase, match status, connection/pending-command state | Persistent; no hidden Survivor position |
| Region board | Authored RegionIds, region label, known hazard/route state, current active warning/effect if disclosed | Select a region; selection does not activate an ability |
| Ability console | Only the map's allowed AbilityIds, availability, cooldown/pending state, permitted regions and authored warning/active profile | Selecting an ability opens a confirmation/summary state |
| Selected-action panel | Selected region, ability name, expected warning/active state, eligibility feedback, confirmation | Submit only after server-backed eligibility/snapshot |
| Event feed | Accepted, rejected, warning, active/applied, recovery/cleared, cooldown complete and match-phase updates | Bounded history; stable event IDs/revisions to avoid duplicates |
| Map canvas | Bounded top-down/strategic view using region overlays, route lines, named landmarks and ControllerAnchor orientation | Pan/zoom only inside server-authored bounds |

### 2.2 Touch and gamepad adaptation

- Touch uses a region-first selection flow with large region cards and a separate Confirm action.
- No ability activates from a single accidental map tap.
- Selected region and selected ability remain visibly distinct.
- Gamepad navigation follows a deterministic order: header/status → region board → ability console → selected-action panel → event feed.
- A command can be cancelled locally before submission. Once submitted, the client waits for the server result and must not optimistically mark the hazard active.
- Touch gestures, map pan/zoom and Survivor movement controls are not shared; the controller is in a separate client role context.

### 2.3 Clean information hierarchy

Prioritize:
1. current phase and current environmental state;
2. eligible region/route opportunities;
3. selected ability's warning/active/cooldown state;
4. the latest command result.

Do not permanently fill the screen with every hazard detail, every region statistic and a scrolling event log. Use progressive detail: selected region exposes more information; unselected regions retain only the high-value summary.

## 3. Role-specific map identity

### 3.1 Tempest — The Forgotten Valley

<text-placeholder></text-placeholder>
**Visual language:** radar/forecast, storm-front vector, waterway, grid and structural-pressure presentation. Avoid a permanent tornado icon or Monster-style target reticle.

**Region board fields**
- RegionId and authored display name.
- current server hazard state: Normal/Forecast/Warning/Active/Receding/Recovered where applicable;
- flood route state and flow direction;
- grid/service state where that region contains registered utility nodes;
- structural stress state where an eligible structure exists;
- legal ability opportunity badges based on the server ability catalog.

**Ability cards**
- `FV_PRESSURE_FRONT`
- `FV_FLASH_FLOOD`
- `FV_GRID_BLACKOUT`
- `FV_STRUCTURAL_SHOCK`

**Strategic question:** which part of the valley is most exposed right now, and which bounded system can apply meaningful pressure without removing every safe route?

### 3.2 Wildfire — Cinderline Ridge

**Visual language:** fire-perimeter map, fuel-region graph, wind arrow, smoke boundary and low-fuel corridors. Avoid a creature portrait, monster reticle or unconstrained real-time fire simulation.

**Region board fields**
- RegionId and authored display name.
- fuel eligibility/load state;
- fire-region state: Unburned/Forecast/IgnitionWarned/Burning/Smoldering/Suppressed/BurnedOut;
- wind direction and eligible spread edge information;
- firebreak active/connected state;
- water/suppression availability and protected-region status;
- legal ability opportunity badges from the server catalog.

**Ability cards**
- `CR_WIND_SHIFT`
- `CR_SPOT_FIRE`
- `CR_SMOKE_SURGE`
- `CR_FALLING_TIMBER`

**Strategic question:** where is fuel still eligible, what can the wind/smoke affect, and how can pressure challenge evacuation without burning every viable route?

## 4. Controller information/privacy contract

The controller may see:
- the map's public region/route graph;
- region-specific state summaries explicitly authorized for the Disaster Controller;
- its own ability availability/cooldown and accepted command ledger;
- warnings/effects it has initiated;
- the current match phase and objective summaries approved for the role.

The controller must not see:
- exact Survivor coordinates or private inventories;
- hidden Monster sensory evidence from a different archetype;
- private objective interaction details beyond the authorized high-level state;
- future scripted events or randomized controller-independent state not yet public;
- arbitrary server Instances, raw region model references or other players' hidden state.

The Survivor must not see:
- the controller's private ability cooldown ledger;
- uncommitted target selection or future command queue;
- controller-only command UI state.

The command deck camera must not reveal more than the role's approved information contract. A camera anchor is an initial orientation point, not a permission to scout behind opaque walls or outside the playable map.

## 5. Command request protocol

### 5.1 Client request payload

The client submits only:
- `AbilityId`;
- `RegionId`;
- `RequestId` (bounded unique idempotency key).

It does not submit:
- Position, CFrame, Instance, model path or arbitrary target;
- radius, warning duration, active duration, cooldown, resource cost, damage or magnitude;
- client-computed hazard state;
- objective progress or route-state mutation;
- UserId/Role/MatchId as authority claims.

The server derives Player, MatchId, MapId, role, controller archetype, phase, MapVersion, ability definition, allowed regions, cooldown and legal effect envelope from server state.

### 5.2 Source-branch behavior already present

The draft `DisasterControllerService.lua` in PR #40:
- creates reliable RemoteEvents named `RuinedSeasonDisasterAbilityRequest` and `RuinedSeasonDisasterAbilityResult`;
- expects only AbilityId, RegionId and RequestId in the request event;
- validates that the sender is the current Threat-role player and that ThreatRole matches the active map;
- validates match/map context, active phase, known ability, allowed region and region instance;
- has a special fuel/firebreak precondition for Wildfire Spot Fire;
- uses a request ledger keyed by MatchId/UserId/RequestId and rejects reuse with a changed AbilityId/RegionId payload;
- checks per-ability cooldown;
- applies a Warning hazard effect if WarningSeconds > 0, then rechecks match phase before applying Active;
- returns Accepted initially, followed by Applied or Rejected through the result RemoteEvent.

This is server-side source present in a draft branch, not proof of a constructed MatchPlace service, remote/client UI, runtime hazard application or Studio test.

### 5.3 Required state machine shown to the user

| State | UI label | User action |
|---|---|---|
| Available | Available | Select ability/region |
| Selected | Review command | Confirm or cancel |
| Submitted | Pending | Wait; do not resubmit with a new RequestId |
| Accepted | Accepted | Show warning/commit progress as supplied by server |
| Warning | Warning in selected region | Display countdown/state if authorized |
| Applied | Effect active | Display exact server result and cooldown |
| Rejected | Rejected with reason | Show safe reason; do not decrement state locally |
| Recovered/Cleared/Expired | Resolved | Update region board from authoritative state |
| Conflict | Request conflict | Preserve server result; do not silently reinterpret payload |

The currently inspected DisasterControllerService result protocol exposes Accepted/Applied/Rejected and a RequestId/EffectId/AbilityId/RegionId. It does not by itself provide a complete initial client snapshot, per-ability cooldown snapshot, region board model or reconnect/resynchronization API.

**Required follow-up:** add an authorized sanitized controller snapshot/request API or a reliable state stream carrying MapId, MapVersion, phase/revision, allowed abilities, region states, cooldown/pending command states and event revisions. It must be explicitly targeted to the assigned controller. It must not replicate raw server Instances or private Survivor information.

## 6. Region selection and ability eligibility

Each map's server-authored manifest/compiled context defines:
- which regions exist;
- which abilities are legal in which regions;
- which match phases permit them;
- cooldown/warning/active durations;
- effect definition and region-state preconditions.

The client renders this as a projection. It cannot decide eligibility on its own. A disabled ability may display a server-issued reason such as:
- wrong phase;
- region not eligible;
- region unavailable;
- ability cooling down;
- no fuel/eligible fuel consumed;
- firebreak active;
- incompatible hazard already active;
- pending request.

Do not fabricate these reasons if the server does not currently supply them. Add the snapshot/query contract first.

## 7. Hazard/region snapshot and event contract

The draft MapHazardService provides:
- server-owned `ApplyHazard`;
- `ClearHazard`;
- `GetRegionHazardSnapshot(matchId, mapVersion, regionId)`;
- `GetHazardStatus`;
- local server BindableEvent `HazardChanged` for Applied/Cleared events;
- EffectId, MapId, MapVersion, RegionId/TargetId, State, expiry and payload fingerprint checks.

The current MapHazardService's BindableEvent is server-local. It does not automatically provide a client stream. The Command Deck requires a sanitized server-to-client snapshot/update adapter with:
- schema/version;
- MatchId and MapId;
- MapVersion and relevant phase/region revisions;
- stable RegionId/EffectId/RequestId;
- warning/active/cleared/expired state;
- timestamps/expiry only where safe;
- a full resync path after client rejoin or message loss.

Use reliable remotes for accepted command results and critical region/hazard state. Cosmetic smoke/particles/weather interpolation may be transient, but the UI must reconstruct the current authoritative region state after resync.

## 8. Camera and map bounds

- Start at the server-authored ControllerAnchor orientation.
- Bounded pan/zoom over approved map extents only.
- No free-fly through opaque structures or beyond map boundary.
- Client camera movement is presentation only; it cannot choose a hazard target or reveal private information.
- Camera easing and shake respect ReducedMotionEnabled; reduced motion must preserve direction, affected region and warning timing through static cues.
- On phase change, match end, role loss, disconnect, respawn or return to hub: tear down the command context and restore the default camera/input state.
- If controller reconnect is permitted by policy, reissue a fresh sanitized snapshot for the same MatchId/MapVersion; never resume from arbitrary stale client camera state.

## 9. Accessibility and usability requirements

- Ability name + region label + action verb are explicit text, not icon/color only.
- State icons use distinct shapes/patterns plus labels: available, warning, active, cooldown, recovered.
- Hazard direction has a visual vector and caption/text equivalent.
- PreferredTextSize and PreferredTransparency are respected.
- ReducedMotionEnabled removes optional camera easing, shake and pulsing; it does not hide warning transitions.
- Text/caption equivalents are available for environmental sound cues.
- Touch target sizes and safe areas are validated on physical phones; pinch/zoom cannot conflict with command confirmation.
- Controller interface needs a clear "why unavailable" state where the server supplies an eligibility reason.

## 10. Abuse, correctness and fairness test suite

- Non-Threat player invokes the remote: rejected, no hazard mutation.
- Wrong map's ability: rejected.
- Unknown RegionId or ability not allowed in region: rejected.
- Wrong match phase or phase changed during warning: rejected/cancelled, warning cleaned.
- Same RequestId and same payload: returns/replays original result, no duplicate effect.
- Same RequestId and changed AbilityId/RegionId: conflict.
- Cooldown spam and malformed payload flood: bounded/rate-limited; add an explicit request-level rate limiter in addition to per-ability cooldown.
- Spot Fire targeting a firebreak-active, consumed or zero-fuel region: rejected.
- Duplicate hazard EffectId with same fingerprint: idempotent; changed payload: conflict.
- Client disconnect after Accepted/Warning: hazard lifecycle completes or cancels according to server state; no orphaned warning.
- Controller role/phase loss: command input disabled and service cleans or resolves pending requests.
- Client misses a visual packet and reconnects: full snapshot restores region, cooldown and pending state.
- Camera cannot leave authored bounds or reveal hidden Survivor state.
- One controller against one Survivor and one controller against eleven Survivors remain fair; command frequency/pressure is not scaled by hidden client-side behavior.

## 11. Implementation status and evidence

**Source inspected on game repo branch:** `codex/rs-threat-service`.

- `src/server/Services/DisasterControllerService.lua` SHA `3143a011ce6ff9b1eec694ce6f8a2d960fd69def`.
- `src/server/Services/MapHazardService.lua` SHA `191da8e68e68dc662f8a5c933f95da6c02eb8de5`.
- `Design/DisasterControllerStrategicCommandDeckProposal.md` is part of PR #21's authoring branch, not a live client UI implementation.
- `src/client` in the inspected authoring branch contains ShopController only; no Disaster Controller Command Deck client controller was found there.
- PR #40 is an open/draft Threat-service tranche; ability catalog is design-only and no full runtime or Studio execution is claimed.

## 12. Codex build sequence

1. Inspect current active MatchPlace branch and choose the intended PR stack.
2. Build a controller-only client context and bounded camera before styling the deck.
3. Define sanitized initial ControllerSnapshot and reliable revisioned updates for regions, hazards, cooldowns and pending requests.
4. Reconcile DisasterControllerService's accepted/applied/rejected protocol with the snapshot/update owner.
5. Implement role/phase/map/RegionId/AbilityId validation, request-level rate limiting and idempotency.
6. Wire MapHazardService effect transitions to region summaries and the client state stream.
7. Add map-specific Tempest and Wildfire region cards and action availability without changing the shared screen framework.
8. Test all invalid requests, state recovery, reconnect/role loss and full 1v1/1v11 fairness.
9. Only then build final iconography, radar/fuel maps, sound and motion polish.

**No values for ability cooldown, cost, warning/active duration, damage, hazard magnitude or controller action budget are invented here.** Those remain manifest/catalog tuning decisions and must be approved/tested before RuntimeReady.
