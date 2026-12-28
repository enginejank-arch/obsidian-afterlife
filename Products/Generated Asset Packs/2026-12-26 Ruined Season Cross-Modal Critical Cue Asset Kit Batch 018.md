# Ruined Season — Cross-Modal Critical Cue Asset Kit

**Date:** 26 December 2026  
**Batch:** 018  
**Status:** Vault-only written asset specifications; proposed, pending owner approval.  
**Selection basis:** Existing critical-cue hierarchy, threat telegraph fairness requirements, accessibility handoff, visual/audio product specifications and the P2 production reconciliation.  
**Execution boundary:** Documentation only. No image, texture, audio, animation, VFX binary, Roblox asset, source code, import, test, Studio execution, publishing or deployment was created.

## 1. Batch intent

Create one reusable visual language and review packet for critical gameplay cues across the two Ruined Season maps. The objective is not to invent warnings or mechanics. It is to ensure that an already-authorized event communicates the same meaning through the available visual, HUD and caption channels, with optional supporting audio.

This batch fills the handoff gap between individual threat/effect briefs and the future cross-modal cue linter. It defines authored asset families and a mapping contract, not a new gameplay system.

### Non-negotiable boundaries

- Existing server-owned event/state contracts define whether an event occurred and which phase is active.
- Asset presentation never causes damage, changes hitboxes, advances objectives, grants interaction access or determines success.
- No new threat ability, hazard, objective state, warning window, direction, range or timing is introduced.
- Do not expose hidden player positions, exact threat coordinates or information unavailable through the approved player-facing contract.
- Visual and text/caption equivalents preserve critical meaning when audio is muted; reduced-effects and low-graphics settings preserve the same gameplay information.
- Color, stereo, glow, flashing, camera shake and particles are never the sole carriers of critical meaning.
- Exact cue IDs, event IDs, dimensions, timing, mix values, localization keys and asset IDs remain TBD unless present in an authoritative registry.

## 2. Asset register

| Proposal ID | Asset family | Priority | Written deliverable |
|---|---|---:|---|
| CUE-VIS-018-A | Critical cue shape grammar atlas | P0 | Shape, contour and value-language sheet |
| CUE-HUD-018-B | HUD/caption semantic pairing kit | P0 | Compact icon, label and caption pairing rules |
| CUE-VFX-018-C | Cue onset/active/recovery punctuation set | P0 | Phase-consistent visual treatment briefs |
| CUE-AUD-018-D | Critical audio identity and mix handoff cards | P1 | Semantic audio cue production cards |
| CUE-ACC-018-E | Cross-modal parity review plates | P0 | Muted, mono, grayscale and reduced-effects comparisons |
| CUE-QA-018-F | Cue dependency and validation matrix | P0 | Traceability and future lint rules |

**Identifier note:** These are descriptive proposal IDs local to this batch, not registered production IDs or Roblox asset IDs. Check canonical registries for duplicates before promotion.

---

## 3. CUE-VIS-018-A — Critical Cue Shape Grammar Atlas

**Purpose:** Give related critical events a coherent visual family while keeping distinct event meanings unmistakable without hue.

### Deliverables

- A shape grammar sheet for threat anticipation, active danger, recovery, objective state confirmation, environmental hazard warning and escape/result confirmation, but only where those states already exist in approved contracts.
- A contour/value matrix showing how each family differs in silhouette, outline weight, fill treatment and spatial footprint.
- A neutral icon/shape set with light, dark and grayscale variants.
- Small-screen and low-brightness examples using representative map backgrounds.
- A collision/occlusion review showing that cues do not cover actors, route boundaries, objective affordances or interaction prompts.

### Rules

- Reuse a family motif for related states; never reuse an identical mark for states with different player implications.
- Shape and label must carry meaning independently of color.
- Do not use a decorative motif to imply danger, safety, completion or availability.
- Do not reveal exact hidden positions or unapproved strategic information.
- The visual footprint must correspond to the approved event scope; do not draw an invented area or direction.

### Acceptance

- Each cue can be distinguished in grayscale at phone scale.
- Related states look related, while actionable states remain unambiguous.
- No cue is mistaken for a world interaction marker or objective marker.
- No variant implies an unapproved state or gameplay advantage.

**Dependencies:** Approved critical-event inventory, HUD symbol registry, map UI contract and threat/objective/hazard state contracts.

---

## 4. CUE-HUD-018-B — HUD and Caption Semantic Pairing Kit

**Purpose:** Ensure a player who cannot rely on audio, color or small environmental details still receives the same essential event meaning.

### Deliverables

For every event already classified as critical, prepare a paired record containing:

1. Existing semantic event key (or TBD if no canonical key exists).
2. Short player-facing label.
3. Shape/icon reference from CUE-VIS-018-A.
4. Caption text key and concise caption intent.
5. Optional HUD placement class, only where the screen specification already authorizes one.
6. Entry and removal condition tied to the same authoritative state revision.
7. Localization and text-scaling notes.
8. Missing-asset and stale-event fallback.

### Rules

- Captions describe the event, not speculative intent or hidden information.
- Never invent a countdown, distance, direction, target identity or safe-route recommendation.
- Do not duplicate an existing HUD alert with a second competing banner.
- Labels must remain understandable with color removed and text enlarged.
- A stale or rejected event cannot leave a persistent warning on screen.
- The client must not infer success from an animation, sound completion or elapsed local timer.

### Acceptance

- Every critical event has a visual and text/caption equivalent.
- Caption and icon semantics match the same event and phase.
- Text scaling and mobile safe areas do not hide the active play space.
- Audio-muted review retains the full essential meaning.

**Dependencies:** Client HUD screen specifications, caption/localization contract, authoritative snapshot/event revision model and approved critical-event inventory.

---

## 5. CUE-VFX-018-C — Cue Onset, Active and Recovery Punctuation Set

**Purpose:** Standardize restrained effects that reinforce existing state transitions without changing their timing or semantics.

### Deliverable treatments

- **Onset:** a brief, localized introduction of the approved cue shape.
- **Active:** a stable, readable state treatment that preserves the actual approved footprint.
- **Recovery:** a clear, non-ambiguous reduction/removal that communicates the end of the active phase.
- **Confirmed result:** a restrained confirmation accent only after the authoritative result is received.
- **Cancelled/rejected:** no success or impact accent; use a neutral removal/fallback if the UI contract requires it.

### Rules

- No full-screen flash, strobe, forced camera shake, rapid pulse or persistent opaque overlay.
- Do not use particles to communicate exact timing or location unless that information is already explicitly approved.
- Effects never open or close a gameplay window.
- Never show a successful impact, objective completion or escape before authoritative confirmation.
- Reduced-effects mode substitutes stable shape/value information rather than deleting the cue.
- Effects remain subordinate to actors, routes and interaction affordances.

### Acceptance

- Onset, active and recovery are visually distinct.
- No stale effect survives a newer authoritative revision.
- Reduced-effects treatment communicates the same phase.
- No effect suggests an outcome that the server did not confirm.

**Dependencies:** Approved event/phase mapping, effect adapter contract, accessibility settings and VFX performance tiers.

---

## 6. CUE-AUD-018-D — Critical Audio Identity and Mix Handoff Cards

**Purpose:** Give critical audio cues a consistent semantic identity and safe handoff to the audio production registry.

### Card fields

- Canonical semantic cue key (or TBD).
- Authoritative event and phase source.
- Intended player-facing meaning.
- Priority class from the approved audio hierarchy (or TBD).
- Duration/envelope and concurrency policy (TBD until approved).
- Spatialization/privacy classification.
- Mix bus and ducking dependency.
- Caption and visual-equivalent references.
- Mute, mono and low-volume behavior.
- Original/licensed provenance and rights record.
- Missing-asset fallback.

### Rules

- Do not infer exact hidden threat distance or position from client-side private state.
- Do not add an audio-only warning or gameplay instruction.
- Ambience and cosmetic audio remain subordinate to critical cues.
- Avoid sudden peaks, repetitive fatigue, false positives and overlapping transients.
- Mono fold-down and phone-speaker checks are mandatory review dimensions.
- Do not invent sound IDs, upload status, recording provenance or rights clearance.

### Acceptance

- Critical audio has a matching visual and caption meaning.
- The cue remains distinguishable in mono and at comfortable volume.
- Muting audio does not remove essential information.
- No cue promises spatial precision that the supported playback path cannot reliably deliver.

**Dependencies:** Canonical audio cue registry, AudioController review, privacy-safe spatialization contract, mix hierarchy and rights/provenance review.

---

## 7. CUE-ACC-018-E — Cross-Modal Parity Review Plates

**Purpose:** Make accessibility and fairness review repeatable instead of relying on a single idealized presentation.

### Required paired review conditions

For each critical cue, prepare equivalent captures or static plates for:

- Full visual + audio presentation.
- Audio muted.
- Mono audio.
- Grayscale and reduced contrast.
- Low brightness.
- Low graphics.
- Reduced effects / reduced motion.
- Compact mobile framing and enlarged text.

### Review record

Each plate must state the source event/phase, build or mock version, camera context, settings, expected meaning, observed meaning, missing information and unresolved defect. A static mock is not runtime validation; label its evidence type accurately.

### Acceptance

- Event identity and phase remain understandable in every required condition.
- The counterplay-relevant information is not reduced by accessibility settings.
- No critical cue relies only on hue, stereo, brightness, motion or sound.
- No review plate claims runtime or device verification unless it was actually performed in an authorized environment.

**Dependencies:** Accessibility handoff, supported settings, target device tiers, approved cue inventory and HUD/caption specifications.

---

## 8. CUE-QA-018-F — Cue Dependency and Validation Matrix

**Purpose:** Provide a future traceability source for manual review and a possible static cue-linter, without implementing that linter.

### Required matrix columns

| Field | Meaning |
|---|---|
| Event key | Existing authoritative event identifier |
| State/phase | Existing contract state, not an invented local state |
| Owning service | Server-side authority |
| Map/mode applicability | Forgotten Valley, Hollow Forest, shared or TBD |
| Visual asset reference | Canonical visual registry key |
| HUD reference | Existing screen/component key |
| Caption key | Localization/caption registry key |
| Audio cue reference | Canonical semantic audio key |
| Reduced-effects fallback | Equivalent presentation reference |
| Privacy classification | Player-visible information boundary |
| Revision | Source contract / asset revision |
| Evidence status | Specification, mock review, integrated, runtime verified |
| Open blocker | Missing source, owner decision or review evidence |

### Future lint checks (proposal only)

- Critical event has no visual equivalent.
- Critical event has no caption/text equivalent.
- Audio cue exists without a mute-safe alternative.
- Reduced-effects variant removes the only phase indicator.
- Visual, caption and audio references point to inconsistent semantic events.
- Cue is attached to a non-authoritative local timer or animation marker.
- Client presentation references hidden-state fields.
- Stale revision can leave an active cue visible.
- A cosmetic or ambience asset uses a reserved critical-cue motif.

### Acceptance

- Every populated row links to an existing source contract or clearly marks the dependency as unresolved.
- No placeholder is silently promoted to a real ID.
- The matrix can distinguish absent data from a verified negative result.
- No linter or runtime implementation is claimed by this document.

**Dependencies:** Event contracts, registries, HUD screen inventory, caption/localization records, audio registry and approved privacy classifications.

---

## 9. Shared production gates

1. Reconcile semantic meaning with authoritative event and state contracts before authoring.
2. Use existing registry IDs; perform duplicate checks before any proposal is promoted.
3. Preserve event identity and phase across visual, HUD, caption and audio channels.
4. Preserve privacy boundaries; never expose hidden coordinates or unapproved strategic detail.
5. Review grayscale, muted, mono, low-brightness, reduced-effects and mobile conditions.
6. Distinguish static mock review from editor review, integrated review and runtime verification.
7. Use original or rights-cleared media and record provenance.
8. Do not claim an asset exists, is approved, imported, tested, monetized or live without evidence.

## 10. Delivery truth and promotion gate

| Measure | Result |
|---|---:|
| Written asset-family specifications | 6 |
| Binary visual assets created | 0 |
| Audio files created | 0 |
| HUD/caption implementation created | 0 |
| VFX files created | 0 |
| Roblox assets imported | 0 |
| Linter or runtime code created | 0 |
| Runtime / Studio tests performed | 0 |
| Owner-approved production items | 0 |

**Next gate:** reconcile the proposal IDs and semantic fields against the canonical visual, HUD, audio and animation registries; obtain owner approval before binary authoring or implementation.

## Related vault sources

- [[Architecture/2026-12-26 P2 Visual Animation Model Audio and VFX Production Reconciliation]]
- [[Architecture/2026-12-26 P1 Client Shared HUD and Accessibility Design Reconciliation]]
- [[Architecture/Ruined Season Client Experience Architecture and Accessibility Handoff]]
- [[Architecture/2026-12-26 P1 Map Threat Combat Survivor and Escape Design Reconciliation]]
- [[Products/Ruined Season Visual and Audio Product Specifications]]
- [[Games/Project 001 - Ruined Season/Production/Animation/Animation Asset Registry and Naming Standard]]
- [[Products/Generated Asset Packs/2026-12-26 Ruined Season Core Threat Readability and Warden Silhouette Asset Pack Batch 017]]
- [[Development Intelligence/Portfolio Dashboard]]


## Event delivery and presentation identity follow-on — 27 December 2026

See [[../../API Contracts/Match Event and Presentation Delivery - API Contract]] and [[../../Research/2026-12-27 Ruined Season Gameplay-to-Presentation Event Contract Deep Research]].

Keep the asset-kit semantic event key/CueId distinct from EventId occurrence identity and concrete AssetId. The publisher sends a sanitized projection for each authorized audience, bound to the relevant match/map/phase/domain revisions. The client confirms the local state revision before rendering transient cue assets. Unknown, stale, expired or unauthorized projections must fall back or be discarded without changing gameplay state. This addendum supplies event transport semantics; it does not approve new cue names or asset IDs.
