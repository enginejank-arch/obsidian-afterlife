# Ruined Season — Audio Gameplay Event Contracts and Authority Matrix

**Version:** 1.0  
**Status:** Proposed implementation contract; runtime wiring and owner acceptance pending  
**Date:** 27 December 2026  
**Parent authority:** [[Ruined Season Complete Audio Design Bible and Event Catalog]]

## 1. Non-negotiable authority model

Audio is client-side presentation. Gameplay state is server-authoritative. The server decides whether an interaction, objective, hazard, trade, purchase, escape, damage event, item transfer or match transition actually happened. A client may request an action; the client request itself is not a success event.

The Match Client and Remote Protocol contract defines RequestId, server-generated OperationId, Status, safe snapshots and revisions. Audio adapters consume authoritative domain notifications/snapshots, not raw client intent remotes.

- Accepted means validated and handed to an owning service; it is not proof the mutation committed.
- Succeeded means the authoritative mutation committed.
- AlreadyApplied means the same operation was already committed; deduplicate and do not replay success unless reconciliation explicitly requires one missed presentation.
- Rejected and Conflict never play success sounds.
- Pending and Unavailable do not play success sounds. They may use a neutral pending/uncertain UI response.
- Repeated notification with the same EventId or OperationId is deduplicated.
- Ignore events for mismatched MatchId, MapVersion, PhaseRevision or DomainRevision.

Roblox's client-server boundary guidance requires validating client values, permissions, ranges, NaN/infinity and rate limits. RemoteEvents are one-way messages, not a trusted state store. Audio adapters must not relay arbitrary client payloads.

## 2. Canonical event envelope

The audio adapter consumes a normalized internal event generated from an authoritative server notification or safe replicated snapshot.

Required fields:
- SchemaVersion
- EventId — stable deduplication identity
- EventType — closed allowlist
- MatchId (null only for lobby/account scope)
- MapId and MapVersion (null only outside map scope)
- PhaseRevision and DomainRevision where applicable
- SourceStableId — authored source/objective/region ID, never arbitrary client Instance
- AudiencePolicy — LocalPlayer, AuthorizedParticipants, NearbyAuthorized, AllParticipants, LobbyOnly
- AudioKey — resolved only from static registry, never client-supplied asset ID
- OccurredAtServerTime — ordering/age rejection, not client authority

Priority, SpatialMode and ConcurrencyGroup are registry-owned, not payload overrides. Optional presentation data must be bounded (coarse intensity enum, approved variant index, quantized direction only when that information is already authorized).

Never include hidden player position, exact hidden target identity, private trade contents for nonparticipants, purchase credentials, receipt data, inventory serialization or arbitrary asset IDs.

## 3. Event class and cue policy matrix

| Domain event | Authoritative trigger | Audio behavior | Forbidden shortcut |
|---|---|---|---|
| Match phase changed | MatchService committed phase/revision | Transition cue or music-state update once per revision | Client countdown reaches zero |
| Map ready | MapLoader and required services acknowledge same context revision | Local arrival/region bed begins after valid spawn | Map clone exists or client loaded UI |
| Objective progress | ObjectiveService committed progress | Sparse milestone keyed by ObjectiveId + milestone + revision | Button press or client progress bar |
| Objective completed | ObjectiveService committed node completion | Distinct completion cue, deduped by EventId/OperationId | Client reports progress >= 1 |
| Objective rejected/conflict | Server definitive status | Neutral error/pending cue, no completion | Failed request plays success |
| Resource collected | ResourceService committed collection and InventoryService mutation | Pickup cue after authoritative grant | Client touched node |
| Craft completed | CraftingService committed output and InventoryService grant | Completion cue after both outcomes reconcile | Craft button pressed |
| Shelter placed/repaired | ShelterService committed placement/repair | Material confirmation after authoritative placement | Client ghost preview |
| Threat ability telegraph | ThreatService accepted ability state and emitted safe presentation state | Threat-specific tell and state-owned loop | Client guesses from animation/input |
| Threat ability impact | Server validates actual effect outcome | Impact cue for authorized recipients | Animation marker alone |
| Damage/down/revive | Server committed effect/status transition | Readable cue with visual equivalent | Client health bar animation |
| Extraction ready | ObjectiveService/MatchService committed readiness | Shared readiness cue and HUD update | Local objective UI appears full |
| Individual escape | EscapeCoordinator committed that player's escape | Escaping player's confirmation; others receive safe aggregate cue | Extraction trigger touched |
| Match result | MatchResultsService finalized immutable Result | Results music/one-shot after durable result exists | Local scoreboard predicts winner |
| Trade invite sent | TradeService accepted invite and created pending invite | Sender confirmation; recipient gets discreet notification, no forced menu | Client opens trade panel |
| Trade invite received | Server created invite for recipient | Optional notification based on recipient settings | Recipient must open menu |
| Trade both-ready | Server verifies both current ready states | Quiet ready feedback; no completion cue | One participant clicks ready |
| Trade countdown | Server locks exact offer revision after both ready | Shared 5-to-1 ticks from server schedule; cancel on invalidation | Client-local countdown owns completion |
| Trade completed | Server atomically commits both sides and durable transfer ledger | Completion cue only after commit | Countdown reaches zero |
| Trade cancelled | Offer changes, disconnect, death, restriction or readiness reset | Cancellation cue; stop countdown audio | Client closes panel |
| Gift sent | Server accepted operation and durable grant ledger exists | Sender acknowledgement | Purchase prompt opened |
| Gift delivered | Server confirms recipient grant ledger | Recipient delivery cue | Prompt success callback alone |
| Purchase prompt opened | Marketplace prompt initiated | Optional prompt affordance | Treat prompt as paid |
| Purchase receipt processed | Server receipt handler verifies and grant ledger commits | Purchase success after durable grant | Client prompt-finished callback |
| Item equipped | Inventory/loadout owner committed equip | Equip cue | Local preview selection |
| Match item lost on death | Match inventory owner committed drop/removal | Short loss/drop cue for authorized listeners | Death animation alone |
| Account entitlement revoked | Durable ownership ledger confirms explicit revocation | Separate irreversible cue after commit and disclosure | Assume match death revokes account ownership |

The table defines event intent, not the existence of every service. If an owner or event does not exist, mark the cue contract BLOCKED_BY_MISSING_OWNER; do not synthesize it in an unrelated script.

## 4. Trade and gifting behavior

The planned trade experience is invite-driven and recipient-optional:
- Recipient receives a discreet notification without opening the trade menu.
- Pending invitations remain visible when the menu is opened later.
- No countdown begins until both participants have accepted the invite, both are ready, and the server has locked the exact offer revision.
- Server owns the five-second countdown. UI renders remaining state but is not authoritative.
- Offer edit, inventory mutation, disconnect, death, role/phase restriction, invalid item or readiness change cancels/invalidate countdown and requires both parties to ready again.
- Transfer occurs atomically only after countdown completion and final validation. If persistence is uncertain, no success cue and no duplicate transfer.
- Sounds are private to participants except a minimal nearby social cue if explicitly approved. Never leak offered item names, values or ownership to bystanders.

Server validates sender/recipient, eligibility, request rate, trade lock, offer revision and inventory ownership.

## 5. Death and cosmetic ownership semantics

The game requests death-loss behavior for Survivor outfits and Threat cosmetics, while monetization planning discusses repeatable Developer Product purchases and gifting/trading. The data model must distinguish:
- AccountEntitlement: durable account ownership, if applicable.
- MatchItemInstance: temporary match-owned item/appearance instance that may be dropped, destroyed or lost on death under approved rules.
- EquippedPresentation: currently rendered selection, not proof of entitlement or match survival.
- TradeEscrow: server-owned temporary lock over eligible transferable instances; abort must restore exact ownership.
- GrantDeliveryLedger: durable purchase/gift grant record.

Do not assume death removes a permanent account entitlement merely because a temporary match instance is lost. Conversely, do not play a permanent-retention cue if the approved design makes the purchased unit consumable and transferable. Resolve this semantic question in inventory/economy contracts and owner approval. Audio must accurately reflect the durable result.

## 6. Threat and disaster event binding

### Embodied hunters
Warden, Bellman and Breaker use actual server-owned ThreatService ability contracts. For each ability author distinct cue keys for anticipation/wind-up, active/committed effect, impact only if server confirms impact, recovery/end and cancellation/interruption. Animation markers may synchronize local presentation but cannot establish damage, reveal or ability success. Cosmetic variants cannot alter cue timing or audibility.

### Environmental Threats
Tempest and Wildfire are environmental controllers, not humanoid characters. Audio event source is authoritative hazard/region state:
- Tempest: bounded pressure/wind direction, rainfall/forecast, water rise/current, power/grid state, structural stress, impact and recovery.
- Wildfire: warning, wind shift, ignition authorization, fireline progression, spot-fire state, smoke direction/density, suppression/firebreak result and recovery.

Each transition carries MapId/MapVersion, RegionId, HazardId and StateRevision. Use revision to cancel obsolete warnings/loops. Do not infer fire spread, flood depth, wind direction or structural collapse from local particles alone.

## 7. Objective and map binding

Objective cues are keyed by stable ObjectiveId, not display text or generic cue name. Milestones are tracked per objective instance and objective revision. Map manifests define MapId/MapVersion, ObjectiveGraphVersion, AudioProfileId, region definitions and accessibility cues. Audio sources resolve through AudioProfileId and authored RegionId/SourceStableId. No guessed coordinates or name-substring region detection.

Required objective audio must work in the approved 1v1 baseline: one Survivor can complete each required objective alone. Optional objectives cannot gate extraction.

## 8. UI, accessibility and settings

- All critical audio cues have visible/text equivalents.
- Captions use semantic event names, not raw asset names; they must not reveal hidden information to unauthorized recipients.
- Master and category settings are independent and idempotent. Effective gain derives from stored base gain and settings; never multiply current volume on each slider update.
- UI focus, hover, selection, activation, rejection and pending states are distinct but restrained. Avoid click sounds on every rerender.
- Reduced-effects and mute cannot remove danger warnings from the visual channel.
- Mono and low-volume tests preserve event distinguishability.
- Snapshot reconciliation must not retrigger sounds endlessly.

## 9. Implementation test matrix

1. Fake client objective success produces no success cue.
2. NaN/infinity, malformed tables, oversized strings and unknown AudioKey are rejected.
3. Duplicate EventId/OperationId is deduplicated.
4. Old PhaseRevision/DomainRevision/MapVersion events cannot restart loops.
5. Objective A milestone does not suppress Objective B.
6. Trade invite arrives without forced menu open.
7. One party ready does not start countdown.
8. Both ready + locked offer revision starts server countdown.
9. Offer change, death, disconnect, inventory mutation or readiness reset cancels countdown audio.
10. Countdown reaches zero but durable transfer fails/uncertain: no success cue or duplicate grant.
11. Purchase prompt closes without receipt: no purchase success cue.
12. Receipt grant pending: no false success; retry same durable operation.
13. Death removes a match item: play only match-item loss cue; account entitlement unchanged unless separate durable revocation event exists.
14. Correct cleanup after respawn, map unload, streaming source removal and disconnect.
15. Tempest/Wildfire state changes cancel obsolete loops by revision.
16. Warden/Bellman/Breaker cues do not reveal hidden target positions.
17. Muted/reduced-effects/mono/low-volume retain visual/text critical equivalents.
18. Server and client do not unintentionally play the same synchronized event twice.

## 10. Sources and cross-references

Internal:
- [[Ruined Season Complete Audio Design Bible and Event Catalog]]
- [[Codex Start Prompt - Audio Implementation via Studio MCP]]
- [[Legacy Audio Prototype Audit and Migration Checklist]]
- [[../API Contracts/Match Client and Remote Protocol - API Contract]]
- [[../Architecture/Map Manifest and Objective Graph Design]]
- [[../Architecture/Match Gameplay Integration and Readiness Contract]]
- [[../Games/Project 001 - Ruined Season/Design/Maps/README - V1 Map Portfolio]]
- [[../Design/Client/Ruined Season UI Design System and Screen Concepts]]

Roblox Creator Hub:
- [Securing the client-server boundary](https://create.roblox.com/docs/scripting/security/client-server-boundary)
- [Remote events and callbacks](https://create.roblox.com/docs/scripting/events/remote)
- [RemoteEvent API](https://create.roblox.com/docs/reference/engine/classes/RemoteEvent)

**Research boundary:** Proposed contract derived from vault architecture and current platform documentation. It does not prove TradeService, PurchaseService, ThreatService event adapters, Studio remotes or audio assets are implemented.


## Five-map source reconciliation cross-reference

See [[Production/Ruined Season Audio Production/Five-Map Audio Cue Ledgers and Runtime Source Reconciliation]] before implementing map-specific audio. It records the verified distinction between the game's two-map default-branch MapLoader and the separate five-map implementation branch, the MapCatalog RuntimeReady/version blockers, exact objective/hazard internal event contracts, and unresolved AbilityId-to-EffectDefinitionId mappings. Do not infer runtime readiness from registry entries or a feature-branch static source review.


## 11. Current Threat orchestration stack and objective-point data integrity

Before implementation, also read:
- [[Threat Runtime Audio Integration and Ability Profile Audit]]
- [[PR21 Five-Map Manifest Objective-Point Cross-Reference Defect Audit]]

The newer PR #40 ThreatAbilityCatalog/ThreatService draft replaces the earlier static AbilityId-to-EffectDefinitionId comparison as the intended Threat orchestration route, but it is not production-ready:
- all 21 AudioProfileIds remain TBD;
- EffectDefinitionId is an EFFECT_<AbilityId> placeholder;
- AbilityRuntime is injected and not implemented in the PR;
- ThreatService emits no transition event stream;
- its EffectCommitted state precedes the actual CommitEffect result and cannot trigger impact/success audio;
- no per-request RequestRevision/EventId currently exists;
- all abilities currently allow only Active phase;
- EffectRoute=Shelter is unresolved for Structural Shock and Falling Timber.

Threat success cues must wait for confirmed owner-runtime result, never the pre-commit state. The server event bridge must add EventId/RequestRevision and sanitize recipients. BindableEvent is internal-only and does not cross the client/server boundary. Use reliable RemoteEvent for discrete critical ability transitions after server authorization; do not use UnreliableRemoteEvent for warning/impact/cancel/completion semantics. Keep raw ThreatService snapshots private.

The PR #21 manifests contain wrong ObjectivePoint ObjectiveIds/regions for Rookery, Ashglass and Cinderline. Do not wire objective audio from those point records until the defect audit is resolved and the manifest compiler enforces exact point-to-interaction/objective/region parity.

## Roblox audio import, rights and permissions gate — 27 December 2026

Before any AudioKey can be mapped to a real asset:
- Confirm legal rights/provenance and current platform moderation status.
- Confirm the actual Audio asset ID, uploader/owner, audio classification, privacy mode and permission for the exact Afterlife target UniverseId. Audio is not governed by the Asset Privacy toggle for newly created Images/Decals/Meshes; audio access uses its own permission workflow.
- For imported custom audio, verify single track/stream, supported format (.mp3/.ogg/.wav/.flac), under 20 MB and seven minutes, sample rate at or below 48 kHz, and supported mono/stereo/surround channel layout. Studio transcodes audio; invalid files/headers can fail before an asset exists.
- A successful upload/transcode is not proof moderation, rights, runtime permission, mix correctness or two-place playback.
- If assets are privately owned by another collaborator, grant the intended group/game explicitly. Inserting the Sound/AudioPlayer in Studio does not prove the target experience itself has permission.
- Test asset load and playback on an isolated development universe first. A Restricted audio permission grant to a production game is permanent and cannot be revoked; require owner approval before production grant.
- Never use zero IDs or unverified placeholders. Keep symbolic AudioKey stable and map to a real ID only after the asset registry record passes permissions and runtime load gates.
- Missing/denied/removed audio falls back safely. Critical threat audio always has the visual/caption equivalent already defined in the cue contract.

Primary details and source links: [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]] §19.

## Reusable asset ledger

Use [[Production/Asset Rights, Permission and Runtime Load Ledger — Template]] as the row-level record for each actual Roblox asset and every dependent asset. It separates design IDs from RobloxAssetIds, source files from uploads, moderation from game permission, and development verification from production release. It is a template only; no real assets or permissions are asserted by it.

## AudioTextToSpeech boundary

The current Creator-tool AssetService Audio option creates Studio-only Audio from an AudioTextToSpeech object. It is not a general audio file importer and is not available in Open Cloud Luau tasks. Do not use it as the default path for authored SFX, creature Foley, hazard cues, ambience or music. Use supported audio import, source rights/provenance, moderation, experience permission and runtime playback validation. Any text-to-speech use requires a separate explicit product/audio owner decision.

Detailed source: [[Research/2026-12-27 Roblox Studio, Open Cloud Assets API, Rojo and Codex Delivery Research]] §12.
