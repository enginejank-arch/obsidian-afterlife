# Ruined Season — Five-Map Social Lobby Design Document

**Project:** Project 001 — Ruined Season  
**Document ID:** RS-LOBBY-DESIGN-001  
**Version:** 1.0  
**Date:** 2026-12-27  
**Status:** Proposed experience and environment design baseline; owner review required for final theme/visual lock  
**Authority:** Obsidian vault is canonical. This document is subordinate to approved player-count decisions, OD-067 architecture and the Ruined Season Art Direction Bible v1.0.  
**Related:** [[Architecture/Ruined Season OD-067 Five-Map Social Lobby and Matchmaking Architecture]], [[Art/Ruined Season Art Direction Bible]], [[Art/Ruined Season Material Palette and Damage-State Mapping]], [[Games/Project 001 - Ruined Season/Design/Maps/README - V1 Map Portfolio]]

> **Scope boundary:** This is a design document for the player-facing social lobby: its fantasy, spatial composition, destination presentation, interaction model, audiovisual language and screen behavior. It does not implement the environment, UI, networking or matchmaking, and it does not certify any map as runtime-ready.

---

## 1. Experience vision

The Ruined Season lobby is a shared, persistent-feeling social staging place where survivors gather before choosing which catastrophe or hunter they are willing to face. It should feel like a functioning refuge assembled from emergency infrastructure after the world began to fail: practical, weathered, atmospheric and quietly uneasy.

**Working hub identity: THE JUNCTION.** This is a proposed internal design name, not a locked lore proper noun. The Junction is a repurposed regional emergency coordination and evacuation interchange. It connects five dispatch destinations through physical briefing bays, map displays and secured departure routes. It is not a sixth playable map, a magical portal dimension, or a tutorial level.

The experience should communicate three things within the first few seconds:
1. The player is in a social refuge, not yet in a match.
2. Five distinct survival experiences are available in the V1 portfolio.
3. Players can gather, form a party and enter matchmaking without being forced to explore the entire space.

**Emotional target:** brief relief, human presence and anticipation. The space is safer than the maps, but not pristine or completely comfortable. Distant weather, radio traffic, emergency lighting and traces of evacuation keep the wider world present.

## 2. Design principles

### 2.1 One lobby, five equally legible destinations
The hub has one coherent architectural identity. Its five destination bays are visually distinct and carry the correct map/threat pairing. No destination is hidden behind a progression gate or made to look more complete than its actual runtime status.

### 2.2 A refuge, not a theme park
Avoid a bright arcade, fantasy portal room, generic simulator plaza or shopping-mall layout. Destination presentations should feel like emergency dispatch infrastructure, not amusement-park attractions. The Rookery Fairgrounds destination can carry fairground imagery within its own preview, but the lobby itself should not become a carnival.

### 2.3 Social first, queue always accessible
Players should naturally see one another, recognize parties and gather near a common landmark. Queue, party, map browsing and accessibility functions must also be reachable through a persistent UI layer; walking to a console is optional, never a required input path.

### 2.4 Readability outranks spectacle
The lobby may be atmospheric, but names, map availability, party state, queue state and interaction prompts must remain clear. Fog, darkness, reflections, particles, animated screens and audio must not obscure essential UI or player navigation.

### 2.5 Lightweight by construction
The hub contains only its own environment and lightweight destination previews. It never streams or preloads the five complete match maps as lobby scenery.

## 3. Player promise and core loop

**Arrival → orient → gather → choose → queue → depart → return.**

- **Arrive:** spawn into a safe, readable central plaza with a clear view of the hub's main landmark and destination wing entrances.
- **Orient:** understand that this is the social lobby; identify party state and the five destinations.
- **Gather:** meet friends, invite players, form or join a party, use permitted social emotes and inspect destination information.
- **Choose:** browse the five-map portfolio, review controller/pillar identity and availability, and participate in the approved map-selection flow.
- **Queue:** enter public matchmaking or the supported private/group flow; see server-authored queue state and status.
- **Depart:** receive clear roster-lock and transfer feedback; only the frozen match roster leaves for the match.
- **Return:** return from match results to the social hub with party continuity where supported; rematch/requeue without rebuilding the group.

The lobby is valid for a solo player. No minimum social occupancy is required to explore or manage a party.

## 4. Spatial design

### 4.1 Overall composition

Use a compact, mostly single-level hub organized around a central **Operations Rotunda**. The rotunda is the orientation landmark and social meeting point. Five dispatch bays branch from it along a readable circulation loop.

Recommended plan:
- **Central Operations Rotunda:** spawn, gathering, social presence and high-level orientation.
- **Monster Dispatch Wing:** three distinct destination bays for Hollow Forest, Rookery Fairgrounds and Ashglass Foundry.
- **Disaster Response Wing:** two distinct destination bays for Forgotten Valley and Cinderline Ridge.
- **Party / Communications Desk:** party roster, invites, privacy and group readiness.
- **Matchmaking / Dispatch Desk:** queue entry, map selection/vote interface, queue timer, cancellation and transfer state.
- **Departure threshold:** a controlled visual transition used only after roster lock.
- **Return / Results board:** results summary, rematch/requeue and return-to-hub status.
- **Quiet edge / overlook:** optional low-interaction space where players can wait without standing in the main traffic path.

The five bays should be arranged as a legible sequence around the rotunda, not as a maze. The player should be able to see at least the major wing signage from spawn. Use strong overhead wayfinding and floor/lighting cues. Exact footprint, dimensions, walk times, vertical offsets and player spacing remain TBD until a greybox is measured in the target engine.

### 4.2 Flow and crowd management

The hub must remain comfortable with 1–24 players. Design for the full 24-member occupancy, not just a screenshot with a few avatars.

- Keep the spawn landing zone clear of consoles, props and party clusters.
- Do not place all high-value interactions on one small counter.
- Provide multiple approach sides or duplicated interaction points for high-traffic party and dispatch functions where appropriate.
- Keep destination bays outside the central spawn/meeting flow so previews do not become choke points.
- Use wide, visually obvious circulation paths and avoid decorative props that create false collision or block accessible routes.
- Keep player nameplates and avatar silhouettes readable against the environment.
- Use low-cost idle behaviors and limited crowd effects; no continuous physics-heavy lobby spectacle.
- Ensure no player can body-block an essential console or trap another player in a corner.

### 4.3 Spawn and camera

Spawn players facing the Operations Rotunda landmark and a readable high-level sign for the two wings. The first view should include other players and at least one obvious route to map selection. Do not spawn players facing a blank wall, a destination preview close-up or a queue countdown.

Camera framing should preserve the sense of a shared place without forcing a long cinematic camera pan. Any arrival animation must be skippable or brief, must not delay access to controls, and must not be replayed on every minor state update.

## 5. Architectural identity and environment art

### 5.1 Architectural story

The Junction is a repurposed emergency coordination facility: a regional transport/utility dispatch hall adapted into a shelter and operations center. Its construction is practical and layered:
- robust concrete and weathered structural steel;
- reinforced glass and wired glazing at selected observation points;
- service doors, shutters, maintenance rails and visible cable routes;
- modular briefing boards, radio equipment and evacuation signage;
- salvaged seating, crates and temporary repair details used sparingly;
- clear emergency egress and operational circulation.

The building should read as maintained enough to function, but visibly repurposed and worn. It is not a pristine military base, a high-tech sci-fi command center or a collapsed ruin that could not plausibly host 24 players.

### 5.2 Material and surface treatment

Follow the Ruined Season Art Direction Bible and project material mapping. Use value hierarchy before hue. Reusable material-family and damage-state definitions remain governed by the portfolio-wide shared standards; this document does not create new material IDs.

Proposed lobby assignment:
- **Primary:** weathered concrete, painted and bare metal, reinforced glass.
- **Secondary:** timber, fabric/canvas, rubber and restrained polymer.
- **Surface language:** broad handling wear, waterline staining in exposed areas, restrained oxidation, scuffed floor paths, localized repaired patches and faded operational markings.
- **State discipline:** damage, rust, soot, wetness or lighting alone never imply a gameplay state. Any functional state must have a separate authoritative UI/visual cue.

Avoid random per-part grunge, excessive decals, high-frequency surface noise and overuse of emissive strips.

### 5.3 Palette and lighting

Use a neutral, restrained refuge palette: cool grey/stone values, weathered metal and muted institutional paint, with bounded warm practical lights around gathering and dispatch functions. This is a design direction, not a numeric color approval.

- Rotunda: balanced neutral ambient values and readable faces/avatars.
- Dispatch desks: slightly warmer functional pools to guide interaction.
- Monster wing: cooler, more subdued environmental accents; destination-specific previews carry the map identity.
- Disaster wing: restrained warm emergency/utility accents; never imply that the disaster itself is active in the lobby.
- Departure threshold: clear state lighting when transfer is actually authorized; do not show a false countdown or fake imminent launch.
- Background exterior: distant weather and silhouettes may add depth but remain low contrast and non-interactive.

Lighting must preserve avatar separation and UI contrast in grayscale and at mobile scale. No strobing, rapid exposure changes, excessive bloom or flicker. Provide low-effects/low-graphics fallbacks and ensure critical information is not encoded by color alone.

### 5.4 Destination bay language

Each bay uses the same architectural grammar—briefing wall, map display, paired threat marker, availability indicator and interaction point—so players understand the interaction pattern. Each bay receives a different panoramic preview, environmental sound bed and small set of map-authored props.

**The Hollow Forest — Warden**
- Preview: damp forest depth and the abandoned research-industrial footprint.
- Bay dressing: restrained field-research signage, a forest/terrain map plate and weathered equipment cases.
- Avoid: a live Warden silhouette that could be mistaken for an actual player or active threat.

**Rookery Fairgrounds — Bellman**
- Preview: abandoned midway and attraction silhouettes.
- Bay dressing: faded fairground wayfinding fragments or ticketing material, used as evidence of the destination rather than turning the hub into a carnival.
- Avoid: animated bunting, hanging props or signage that resembles threat telegraphs or player silhouettes.

**Ashglass Foundry — Breaker**
- Preview: heavy industrial halls, furnace stacks and ash/glass surfaces.
- Bay dressing: foundry route schematic, heat-worn industrial samples and restrained warning signage.
- Avoid: broad furnace glow, smoke or animated sparks that reduce avatar/UI readability.

**The Forgotten Valley — Tempest**
- Preview: flood-exposed settlement, valley infrastructure and storm-worn routes.
- Bay dressing: evacuation map, utility board and restrained flood/municipal markers.
- Avoid: active flooding or water effects in the lobby that imply the player is already in the match.

**Cinderline Ridge — Wildfire**
- Preview: fire-affected ridgeline, ash terrain and evacuation/firebreak landmarks.
- Bay dressing: terrain/firebreak map, ranger/utility dispatch material and bounded ember-toned accents.
- Avoid: active flame or smoke effects in the lobby that could be mistaken for live hazard state.

Map preview imagery and props remain subject to per-asset provenance, rights, approval and performance gates. The lobby may show a destination whose match runtime is not yet ready, but its availability state must clearly say so.

## 6. Five-destination information architecture

Every destination is represented consistently in both the physical hub and persistent UI.

Required information:
- Display name.
- Pillar: **Monster Survival** or **Disaster Survival**.
- Paired player-controlled Threat identity.
- Short, approved survival premise.
- Availability: **Available**, **In queue** (where meaningful), **Temporarily unavailable**, or **Not yet playable**.
- Supported action: inspect, set preference/vote where allowed, or queue through the approved flow.

Canonical V1 set:

| Destination | Pillar | Player-controlled Threat |
|---|---|---|
| The Hollow Forest | Monster Survival | The Warden |
| Rookery Fairgrounds | Monster Survival | The Bellman |
| Ashglass Foundry | Monster Survival | The Breaker |
| The Forgotten Valley | Disaster Survival | The Tempest |
| Cinderline Ridge | Disaster Survival | The Wildfire |

Use two visually labeled groups, with three Monster destinations and two Disaster destinations. Keep all five equally discoverable. Do not assign arbitrary star ratings, difficulty levels, popularity ranks, completion percentages or fake player counts.

### 6.1 Availability presentation

- **Available:** map has passed the authoritative runtime-readiness gate and can be selected.
- **Not yet playable:** destination remains visible as part of the V1 portfolio but cannot enter matchmaking.
- **Temporarily unavailable:** map is normally supported but currently disabled by an authoritative service/config state.
- **In queue:** only display when it describes a real, current queue state and is unambiguous about whether it refers to this party or a public cohort.

The client never decides readiness. The catalog and runtime services provide the authoritative state. Selecting an unavailable destination produces a clear explanation and a safe return to browsing; it never silently swaps to another map.

## 7. Player-facing interaction design

### 7.1 Persistent navigation

A persistent lobby navigation layer must provide:
- **Home:** return focus to the social hub overview.
- **Maps:** browse all five destinations and inspect their details.
- **Party:** view members, leader, invites, privacy and party state.
- **Play / Queue:** enter the supported matchmaking flow.
- **Social:** supported emotes and communication settings.
- **Settings / Accessibility:** input, audio, captions, reduced effects and readability options.

Exact button labels may be refined in UI design, but core functions cannot be hidden behind world traversal.

### 7.2 World interactions

World consoles are diegetic entry points to the same functions:
- **Communications desk:** party/invite and privacy.
- **Dispatch board:** map browsing and selection/voting.
- **Queue status display:** current party queue state and server-authoritative timer.
- **Results board:** last result and available return/rematch actions.

Avoid duplicated, contradictory state between a world console and screen UI. Both surfaces read the same authoritative client snapshot.

### 7.3 Party UX

Party panel shows:
- current party members and connection/ready state;
- leader/host marker;
- invite/join affordances permitted by privacy;
- clear party leave and lobby leave distinctions;
- queue state shared by all party members;
- explicit warning if the whole party cannot fit a remaining match cohort.

Do not imply that the social lobby's 24-member capacity is the match capacity. Do not let a player unknowingly queue only themselves when they believe the entire party is joining. Party splitting is never silent.

### 7.4 Matchmaking UX

Before queue:
- identify whether the action queues the player or the full party;
- show the selected map preference/vote context as defined by the approved vote rules;
- show any unavailable destinations truthfully;
- explain that a match needs one Threat Controller and at least one Survivor.

While queueing:
- show **Searching for players** and a server-derived elapsed/remaining indicator for the approximately 30-second fill window;
- show the current queue cohort state without exposing hidden role fairness data or private backend details;
- allow cancellation only through the authoritative cancellation path;
- communicate that a valid full 12-player roster can launch early, while a valid underfilled roster may launch when the window expires.

At roster lock:
- clearly state that the match is being prepared;
- display the confirmed destination and party members included in the frozen roster, subject to privacy;
- disable conflicting party/map changes and explain why;
- show transfer progress only when the backend reports it.

On failure:
- explain the stable user-facing reason (for example, map unavailable, party does not fit, connection lost or no valid role composition);
- preserve party state where safe;
- provide a clear return/retry path;
- never display a fake successful transfer.

The UI does not assign roles. Players cannot select, request or express a preference for Survivor or Threat Controller. RoleService assigns exactly one human Threat Controller and all remaining participants as Survivors; the UI may display the committed server assignment as read-only information.

## 8. Social presence and ambient behavior

The lobby supports casual social presence without requiring a full social feature expansion.

V1 baseline:
- visible player avatars and safe name presentation;
- party grouping/leader indication;
- a restrained, approved emote set if emotes are in scope;
- basic proximity/social interaction only where platform safety and moderation controls support it;
- no required voice chat;
- no mandatory text chat for map selection, objective learning or queue participation.

Ambient NPCs are not required. If later added, they must not resemble selectable players, Threats or queue participants and must not consume excessive replication/performance budget. No lore-critical information may depend on an ambient character.

## 9. Audio direction

The lobby soundscape communicates refuge and distant danger without competing with UI or player communication.

- **Base ambience:** low mechanical ventilation, distant building creaks and subtle environmental room tone.
- **Social layer:** quiet, non-verbal crowd/space tone that does not simulate fake player speech.
- **Operations layer:** restrained radio static, dispatch confirmation tones and soft equipment sounds.
- **Destination preview layer:** short, spatially contained excerpts that suggest each map's atmosphere without implying a live hazard or threat in the hub.
- **Queue feedback:** distinct but restrained state changes for queue entered, roster locked, transfer started, transfer failed and returned to lobby.

No essential state is communicated through audio alone. Provide captions or text equivalents for important system cues. Avoid constant radio chatter, alarm loops, harsh high-frequency noise and loud overlapping preview beds. Audio levels and ducking behavior require mix testing on mobile speakers and headphones.

## 10. UI layout and screen states

The UI must prioritize map/party/queue clarity over decorative HUD density. Do not reuse the unrelated neon RPG HUD concept as the lobby visual style.

### 10.1 Default lobby screen
- central/upper area: current hub overview and five-map access;
- persistent compact party strip;
- primary Play/Queue action;
- clear Map and Party tabs;
- unobtrusive settings/accessibility entry.

### 10.2 Map browser
- two labeled sections: Monster Survival (three cards) and Disaster Survival (two cards);
- each card has image, title, controller identity, concise premise and availability;
- selected destination has a strong focus state that is not color-only;
- unavailable cards remain visible and explain why they cannot be queued;
- detail panel must not hide party or queue status.

### 10.3 Party panel
- member list, leader, invite and privacy actions;
- readiness/connection state;
- party capacity is not shown as match capacity;
- visible explanation when party size/role eligibility prevents the current queue action.

### 10.4 Queue panel
- selected preference/vote state according to approved rules;
- queue elapsed/remaining time from server snapshot;
- clear cancel action;
- no speculative player count, ETA or win probability;
- roster lock/transfer states are distinct from ordinary queueing.

### 10.5 Results / return panel
- authoritative result summary;
- return to social hub;
- rematch/requeue action when allowed;
- party continuity status;
- no result claim before match result is authoritative.

## 11. Accessibility and device adaptation

All essential flows must be complete using touch, gamepad and keyboard/mouse.

- Touch: large targets, persistent navigation, no precision-only world interactions, no requirement to tap small moving props.
- Gamepad: deterministic focus order, clear selected/focused state, no mouse-hover-only information.
- Keyboard/mouse: conventional focus/hover affordances without hiding touch/gamepad behavior.
- Visual: scalable text, adequate contrast, icons paired with labels, non-color-only status, reduced motion and reduced effects.
- Audio: captions/text equivalents for critical system feedback, separate music/ambience/UI levels.
- Cognitive: concise labels, stable menu locations, consistent card structure and explicit queue/party consequences.
- Camera/motion: avoid forced camera shake, rapid zoom, unnecessary camera cuts and long unskippable sequences.

The hub must remain navigable and readable in low-graphics mode. The five destination identities must still be recognizable without high-cost particles, post-processing or detailed textures.

## 12. Performance and technical-art constraints

- The hub loads only hub geometry, hub audio and lightweight destination preview assets.
- Do not clone, stream or preload complete match maps into the social lobby.
- Keep particle systems, dynamic lights, animated screens, transparent surfaces and moving props bounded.
- Prefer static geometry and baked/low-cost lighting where appropriate to the selected engine/platform.
- Use LOD and collision simplification for non-interactive background assets.
- Do not place unnecessary scripts on decorative props.
- UI must remain functional when world props are streamed out or not interactable.
- If Roblox StreamingEnabled is used, no essential state or action may depend on a client retaining a physical console instance. The server remains authoritative for lobby membership, capacity, party, map readiness, vote, queue and transfer state.
- Performance budgets, target device matrix, memory ceiling, frame-rate target and network budgets remain TBD pending platform-specific profiling.

## 13. Content and asset production list

### Environment
- [ ] Hub blockout / greybox plan with measured circulation and spawn sightlines.
- [ ] Operations Rotunda modular kit.
- [ ] Monster wing and Disaster wing architectural kits.
- [ ] Five standardized dispatch-bay shells.
- [ ] Five map-preview panels/art compositions.
- [ ] Party/communications desk and dispatch console.
- [ ] Results/return board.
- [ ] Signage, wayfinding and evacuation graphics.
- [ ] Seating and low-priority social dressing.
- [ ] Exterior/overlook background set, if included in greybox approval.

### UI/UX
- [ ] Lobby overview screen.
- [ ] Five-map browser and destination detail card.
- [ ] Party panel and invite flows.
- [ ] Public/private lobby state presentation.
- [ ] Queue panel and 30-second fill state.
- [ ] Roster-lock and transfer screens.
- [ ] Failure/retry/return states.
- [ ] Results/rematch/requeue panel.
- [ ] Touch, gamepad and keyboard focus specifications.
- [ ] Accessibility settings and text equivalents.

### Audio
- [ ] Hub base ambience.
- [ ] Operations/dispatch sound set.
- [ ] Five bounded destination preview beds.
- [ ] Queue, lock, transfer, failure and return UI cues.
- [ ] Captions/text equivalents and mix notes.

All assets require source/creator, rights/license, version, approval owner/date, intended use and performance review before production integration.

## 14. Greybox and playtest plan

Do not build the finished hub before proving its layout and flow.

### Greybox pass
Use simple geometry and placeholder UI to validate:
- spawn orientation and first-view comprehension;
- shortest path to all five destinations;
- circulation and choke points at a simulated 24-player occupancy;
- party and dispatch interaction congestion;
- visibility of wing labels and social gathering space;
- camera and navigation on touch/gamepad/keyboard;
- whether a player can complete all essential tasks without walking to a console.

### Experience tests
Run structured tests with:
- 1 player (solo orientation, browse, party/queue entry);
- small groups and mixed parties;
- a simulated full 24-member social lobby;
- players joining/leaving while the lobby is active;
- destination unavailable/not-yet-playable states;
- queue entry, cancellation, early full roster, valid underfilled expiry and invalid role composition;
- return from match and party-preserving requeue.

Observe task completion, misclicks, time-to-find-map, queue comprehension, party-splitting misunderstandings, congestion and accessibility failures. Do not treat one successful walkthrough as proof of production readiness.

### Revision gates
- **Gate A — Greybox approval:** circulation, spawn, destination visibility and 24-player comfort.
- **Gate B — UX approval:** all core flows work on target input modes with no ambiguous party/queue state.
- **Gate C — Art approval:** environment matches the Art Direction Bible and map identities without sacrificing legibility.
- **Gate D — Performance approval:** target devices meet measured budgets with fallbacks.
- **Gate E — Runtime integration:** lobby UI reflects authoritative service state and passes end-to-end transfer tests.

## 15. Risks and mitigations

| Risk | Mitigation |
|---|---|
| Five destinations make the hub visually noisy | Shared bay grammar, two clear wings, restrained preview imagery |
| Lobby feels like a menu rather than a place | Central social landmark, visible avatars, environmental story, optional physical consoles |
| Lobby becomes a theme park | Keep emergency dispatch/refuge architecture as the unifying fiction |
| 24 players crowd key interactions | Wide circulation, separated stations, persistent UI equivalents, simulated crowd tests |
| Map cards imply unfinished maps are playable | Server-driven availability and truthful not-yet-playable state |
| Effects reduce mobile readability/performance | Value-first art direction, reduced-effects fallback, bounded VFX |
| Physical props become authoritative by accident | UI and services remain authoritative; props are presentation surfaces |
| Party thinks only some members are queueing | Explicit full-party confirmation and atomic party roster behavior |
| Lobby loads too much map content | Lightweight preview assets only; match maps load in match servers |
| Theme conflicts with map identities | Neutral shared refuge architecture; map-specific identity stays in the five bays |

## 16. Decisions intentionally left open

This document proposes The Junction as the hub's working theme, but the following are not final until owner review or supporting design evidence:
- final hub proper name and lore placement;
- exact floor plan, footprint, height, room dimensions and exterior view;
- exact destination bay order and orientation;
- whether the hub is enclosed, partially open or has a controlled exterior overlook;
- final palette values, light temperatures and material numeric settings;
- final signage typography, iconography and map-preview art;
- emote set, chat/proximity interaction scope and any ambient NPCs;
- exact public/private lobby discovery and party invite UX;
- vote duration, eligible voters, tie-break, no-vote and rejoin-vote policy;
- final target hardware, performance budgets and streaming configuration.

No unresolved item may be silently treated as approved. The lobby must still support the approved 1–24 social capacity and 2–12 match roster independently.

## 17. Acceptance checklist

### Experience
- [ ] A first-time player understands they are in a social lobby, not a match.
- [ ] A solo player can browse, form a party and enter supported matchmaking.
- [ ] All five destinations are equally discoverable.
- [ ] The two survival pillars are clearly distinguished.
- [ ] Lobby theme reads as a refuge/dispatch facility, not a sixth map or arcade.

### Spatial
- [ ] Spawn sightline identifies the hub and both destination wings.
- [ ] All five bays are reachable without a maze-like route.
- [ ] 24-player simulated occupancy does not block essential interactions.
- [ ] Essential actions have persistent UI equivalents.
- [ ] No essential interaction can be body-blocked.

### Visual/audio
- [ ] Follows Ruined Season Art Direction Bible v1.0.
- [ ] Follows project material mapping and shared surface standards.
- [ ] Actor and UI readability survives grayscale/mobile-scale review.
- [ ] No fog, darkness, bloom, smoke, flicker or audio masks critical information.
- [ ] Destination previews are distinct without implying runtime readiness.
- [ ] Reduced-effects and caption/text alternatives work.

### UX/runtime
- [ ] Social lobby capacity is shown as 1–24 and never confused with match capacity 2–12.
- [ ] Party membership and queue consequences are explicit.
- [ ] Queue timing and status are server-authored.
- [ ] Early full-roster launch and valid underfilled expiry are communicated accurately.
- [ ] Roster lock and transfer are distinct states.
- [ ] Unavailable maps cannot be queued and are not silently substituted.
- [ ] Return/rematch/requeue preserves party where supported.
- [ ] UI remains usable if physical props are streamed out.

### Production proof
- [ ] Greybox and crowd tests recorded.
- [ ] UX tests across touch, gamepad and keyboard/mouse recorded.
- [ ] Art and audio review recorded.
- [ ] Target-device performance evidence recorded.
- [ ] End-to-end service/transfer tests recorded.
- [ ] Traceability matrix updated with evidence, not document existence alone.

---

## Final design statement

**The Junction is Ruined Season's shared refuge and dispatch point: one readable social space, two survival-pillar wings and five distinct map destinations. Players gather there, form parties, understand their options and enter a server-authoritative match flow. Its atmosphere creates anticipation; its layout and interface remove friction. The hub must feel authored and memorable without obscuring the game, and it must remain lightweight while the five actual match worlds stay separate.**

This document is a proposed player-facing design baseline. The working theme, spatial concept and presentation require owner review; no environment, UI, audio, service or runtime feature is claimed implemented or playtest-validated.


## Shop integration addendum — 27 December 2026

The Junction includes a permanent **Outfitter & Exchange** shop on the edge of the Operations Rotunda. It is a first-class lobby service, not a sixth map or separate game mode. Players can access it both through persistent Shop navigation and a physical storefront; walking to the counter is optional. The physical footprint must not block spawn, party/dispatch desks, destination sightlines or crowd circulation, and UI access must remain usable at 24 lobby members.

The shop presents deterministic cosmetic items for Survivors, all five Threat identities (Warden, Bellman, Breaker, Tempest and Wildfire), emotes/gestures and profile identity. It supports Featured, Survivors, Threats, Emotes & Gestures, Profiles, Bundles and Owned views when those categories contain approved catalog entries. Item detail shows preview, compatibility, ownership, exact bundle contents, acquisition route and current platform-derived price. No price is hard-coded in the client.

**V1 commercial recommendation:** direct deterministic cosmetics only. No paid random rewards, premium currency, paid consumable power, subscriptions, trading, or paid gameplay advantage. The profile Currency field does not authorize a spendable shop until its economy rules and RewardPolicy are approved. Essential gameplay, maps, roles, counterplay and social features remain free.

The shop is a catalog/purchase surface, not inventory authority. PlayerDataService remains the durable profile owner; server validation governs ownership and equip compatibility. Client purchase-complete signals never prove ownership. A purchase is displayed as successful only after durable grant or verified pass entitlement is visible.

**Companion documents:** [[Games/Project 001 - Ruined Season/Design/Lobby/Ruined Season Shop Experience Design]], [[Architecture/Ruined Season Shop and Monetization Architecture]], [[Games/Project 001 - Ruined Season/Design/Lobby/Ruined Season Shop Catalog Proposal]].

**Status:** shop experience and architecture documents created; catalog is a proposal only. No live product IDs, prices, final cosmetic assets, shop UI, purchase implementation or runtime verification are claimed.


The physical Outfitter & Exchange may open the platform-native Roblox Shop overlay in addition to the custom Junction shop panel. The custom panel remains the designed player-facing layer for previews, compatibility and owned/equipped cosmetics; platform purchase prompts/Shop remain native. This is a proposed integration option, not implemented behavior.


## Shop implementation status — 27 December 2026

The first software slice is implemented on https://github.com/enginejank-arch/Afterlife/tree/feature/ruined-season-junction-shop-v1 (draft PR https://github.com/enginejank-arch/Afterlife/pull/5): persistent Shop entry, client category/owned panel, server shop snapshot and equip/unequip boundary. The physical Outfitter & Exchange build and its in-world interaction remain blocked on lobby environment assets, which are absent from the current source repository. Commerce remains hard-disabled pending receipt/profile integrity and approved live products.


The Outfitter & Exchange interaction contract is now represented in source by a `JunctionShopCounter` CollectionService tag. The server binds a proximity prompt to a tagged BasePart/Model and opens the shop panel after server-side distance and line-of-sight validation. The physical counter/environment model still needs to be built and tagged in the Junction greybox.


## Shop navigation implementation note — 27 December 2026

The lobby screen prototype now includes a persistent header-level `SHOP` navigation action. `LobbyScreen.Mount` receives `actions.onShop` from its composition root and delegates to the existing ShopController panel; the screen does not own shop catalog or purchase behavior. The existing ShopController also retains its persistent entry and the physical Outfitter & Exchange counter opens the same panel. The prototype files remain excluded from active Rojo mappings, and no production composition root currently supplies the callback. Therefore the navigation affordance is source-implemented in the prototype but not end-to-end runtime-integrated or Studio-verified. See the source implementation status record in the Afterlife repository, `Design/LobbyShopNavigationImplementationStatus.md`.
