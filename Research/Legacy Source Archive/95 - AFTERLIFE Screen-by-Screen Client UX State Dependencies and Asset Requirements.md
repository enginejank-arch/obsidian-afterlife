# 95 - AFTERLIFE Screen-by-Screen Client UX, State Dependencies and Asset Requirements

**Date:** 2026-12-26  
**Phase:** Client design only.  
**Baseline:** Research/92 and source Design/Client drafts.  
**No client source, assets, tests, Studio/runtime execution or playtesting.**

## 1. UX architecture rule

Every screen renders server-authoritative snapshots. Client state is limited to navigation, local input, accessibility preferences, local animation and cached safe snapshots. A pending mutation stays pending until the same OperationId is resolved. No screen may display success based only on a button press, animation marker, client prediction or TeleportAsync invocation.

Shared visual grammar:
- neutral = informational/loading;
- objective = cooperative progress;
- warning = threat/phase urgency;
- critical = immediate danger or invalid action;
- success = server-confirmed completion;
- pending = durable outcome unresolved.
Do not rely on color alone; pair each semantic color with icon, shape, text and optional sound/caption.

## 2. Screen specifications

### 2.1 Lobby
Purpose: party formation, ready state, map vote and transparent match rules.
Server state: lobby snapshot, party roster, ready state, map catalog/version, queue state, readiness policy.
Actions: invite/join/leave party, ready/unready, vote map, view rules, accessibility/settings.
States: PartyLoading, ReadyCheck, Queueing, TransferPending, TransferFailed, RecoveryPending.
Failure UX: show safe reason and retry same transfer state; never create duplicate party or match request.
Assets: role-neutral lobby environment, map preview cards, party/ready icons, clear rules panel.
Device: touch-friendly roster and vote controls; gamepad focus order.

### 2.2 Match loading/admission
Purpose: distinguish transfer arrival, profile load and gameplay readiness.
Server state: AdmissionPending/Admitted, ProfileLoading/ProfileReady, roster barrier, MapLoading, MatchRuntime phase.
Do not show "match started" before server Active commit.
Failure UX: profile load retry, roster abort notice, transfer recovery, return status.
Assets: loading illustration per map, phase/status icons, accessible progress text.

### 2.3 Role reveal
Purpose: private role assignment and role-specific instruction.
Server state: final RoleAssignment revision, MatchId and start phase.
Survivor sees survivor role and first cooperative action; threat sees archetype, ability controls and counterplay constraints.
No client role selection. Never reveal other players' hidden information.
Assets: survivor/threat insignia, concise controls, reduced-motion reveal alternative.

### 2.4 Active HUD
Persistent: phase, timer, role, participant state, current team objective, contextual prompt, threat warning.
Contextual: inventory quick slots/weight, objective details, pings, crafting/shelter status, threat resource/cooldowns.
Server state: MatchSnapshot, ObjectiveSnapshot, ParticipantSnapshot, InventorySnapshot, ThreatSnapshot, MapHazardSnapshot.
Failure UX: stale snapshot indicator and safe refresh; no stale objective completion animation.
Assets: iconography for objective types, role, state, hazard, resource, interaction, team ping.

### 2.5 Objective board
Purpose: show main graph, dependencies, optional goals and team contribution.
Server state: objective graph version, unlocked/active/completed/failed, extraction readiness.
Do not expose hidden server-side objective conditions or secret threat state.
Optional objectives visibly marked optional; no ambiguity whether they gate escape.
Assets: graph node states, dependency lines, progress bars with numeric/text equivalents.

### 2.6 Inventory
Purpose: show only current match inventory, quantity, weight/capacity and item use affordances.
Server state: InventoryRevision, item definitions, pending operations.
Actions: select quick slot, inspect item, use item only if approved.
No client-side item decrement or optimistic success. Pending consumption shows "resolving".
Assets: item icons, category glyphs, stack/weight labels, no rarity color-only coding.

### 2.7 Crafting
Purpose: discover recipe, station, ingredients, output and commit state.
Server state: recipe catalog version, station availability, inventory revision, craft operation state.
Flow: preview -> confirm -> server CommitCraft -> success/failure snapshot.
Do not consume ingredients on BeginCraft or on animation start.
Assets: recipe diagrams, ingredient icons, disabled-reason copy, progress/commit state.

### 2.8 Shelter placement
Purpose: preview a BuildableKit footprint and commit a legal placement.
Server state: map version, zone, collision/footprint legality, structure limits, inventory BuildableKit, placement reservation.
Flow: preview -> reserve -> server commit -> StructureId confirmed.
Invalid placement explains reason: blocked, out-of-zone, corridor protected, limit reached, item missing, stale map.
Assets: ghost preview with color + icon/text status, rotation hint, collision boundary, structure health.

### 2.9 Threat ability controls
Purpose: activate archetype abilities with clear cooldown/resource/telegraph state.
Server state: role, ability definition version, resource, cooldown, request/effect status.
Client aim is hint only; server resolves target.
Pending effect cannot be reissued with a new request ID.
Assets: ability icon, resource/cooldown, wind-up/active/recovery cue, counterplay telegraph.

### 2.10 Pings and team communication
Purpose: voice-independent cooperation.
Server state: role permissions, map region/visible context, rate limits.
Actions: contextual ping, direction/area hint, objective request, danger, resource, regroup.
No exact hidden survivor location is revealed to threat. Pings have lifetime/visibility policy.
Assets: distinct shape+icon+label; optional audio cue and caption.

### 2.11 Downed/revive
Purpose: if approved, show downed state, bleed-out/interrupt and revive eligibility.
Server state: CombatSnapshot and SurvivorStateSnapshot.
Revive success only after server CommitRevive.
If downed/revive is not approved, this screen is omitted; do not design a hidden revive feature.
Assets: revive progress, interrupter cue, teammate status and reduced-motion state.

### 2.12 Final objective and extraction
Purpose: distinguish team extraction readiness from individual escape.
Server state: ObjectiveSnapshot extraction-ready plus each player's own SurvivorState.
Actions: AttemptEscape on server-owned marker.
A teammate's escape never sets this player's escaped state.
Assets: extraction route marker, individual escape state, remaining roster state.

### 2.13 Results
Purpose: present immutable finalized ResultId, team outcome and individual outcome.
Server state: finalized result snapshot and ResultRevision.
Display role, individual outcome, contribution categories, map, duration, optional recap.
Do not show a mutable prediction as final.
Assets: result banner, role/outcome icons, recap timeline and accessible text summary.

### 2.14 Reward delivery
Purpose: distinguish PlanDurable/Pending/Applied/Conflict.
Server state: per-player GrantDeliveryLedger and profile revision.
PlanDurable means grant obligation exists, not that profile balance changed.
Pending must survive return and next join.
Assets: earned reward summary and saving/pending state; no duplicate success animation.

### 2.15 Return
Purpose: per-player return status and recovery.
Server state: ReturnId, attempt ID, status, destination type.
TeleportAsync accepted != arrival verified.
One player's return failure does not block another.
Assets: return progress, safe retry/recovery message.

### 2.16 Recovery overlay
Purpose: communicate DataStore/transfer/reconnect/return uncertainty without losing state.
Server state: sanitized reason code and same OperationId status.
Actions: retry status query or wait; no new semantic operation.
Assets: non-blocking overlay, accessibility announcement, recovery instructions.

### 2.17 Settings/accessibility
Purpose: local display/input/audio/accessibility settings.
Local settings are presentation preferences only, not gameplay authority.
Assets: text scale, contrast, captions, reduced motion/shake, low-effects, audio mixes, HUD scale, input remapping.

## 3. Client asset checklist

### Visual
- role emblems and private role cards;
- objective node/dependency/progress icons;
- item/material/buildable/recipe icon set;
- resource node icons;
- shelter placement ghost/blocked/allowed states;
- threat ability/cooldown/telegraph icons;
- hazard warnings and direction markers;
- ping wheel and contextual ping icons;
- participant states and escape outcomes;
- result/reward/return status icons;
- loading/empty/error/recovery illustrations;
- accessible focus/selection/disabled states.

### Audio
- UI focus/confirm/cancel;
- objective unlock/progress/complete;
- threat wind-up/active/recovery;
- hazard warnings;
- rescue/revive/escape confirmation;
- result and reward cues;
- captions/visual equivalents for every critical sound;
- independent volume groups and reduced peak mix.

### Animation/camera
- role reveal, screen transitions, interaction feedback, shelter preview, objective graph state and results.
- no animation marker owns gameplay success.
- reduced-motion alternatives for every non-essential camera shake/zoom/transition.

### Localization
- string keys for all labels, reasons, captions, item names, objectives, abilities and accessibility settings.
- avoid embedding essential gameplay information only in image text.
- allow text expansion and screen-reader labels.

## 4. Acceptance and content gates

- Each screen has an authoritative snapshot schema and revision.
- Each action has one server intent route and stable OperationId.
- All pending/failure/timeout states are designed before art production.
- Each screen is keyboard/mouse, gamepad and touch navigable.
- Safe areas, dynamic text and low-end device layouts are included.
- Critical warning cues are accessible without headphones or color recognition.
- No paid cosmetic obscures role, hitbox, warning or objective state.
- No success animation starts before server confirmation.
- No screen leaks profile/lease/hidden position/transfer credentials.

## 5. Status

- [x] 17 screen specifications drafted.
- [x] Server state dependencies and failure states mapped.
- [x] Visual/audio/animation/localization asset checklist drafted.
- [x] Accessibility and input parity requirements applied screen by screen.
- [ ] Owner approval of screen flow, camera and UI hierarchy.
- [ ] Asset production and localization.
- [ ] Client source tree and remote implementation separately authorized.
- [ ] Testing separately authorized.

No client code or assets were created.
