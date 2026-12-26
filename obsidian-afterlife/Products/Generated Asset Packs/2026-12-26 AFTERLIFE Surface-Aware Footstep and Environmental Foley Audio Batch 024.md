# AFTERLIFE — Surface-Aware Footstep and Environmental Foley Audio Batch 024

**Date:** 26 December 2026  
**Batch:** 024  
**Status:** Vault-only written audio asset specifications; proposed, pending audio-owner approval.  
**Selection basis:** P1 surface-aware footsteps and material interaction sounds in [[Research/2026-12-26 Audio Design Research and AFTERLIFE Priority Index]], plus cross-modal, mobile-speaker, mono, fatigue and licensing rules in the same source.  
**Execution boundary:** Written audio briefs only. No sound recordings, generated audio, audio files, Roblox uploads, asset IDs, scripts, source changes, imports, tests, publishing or deployment.

## 1. Why this batch

The existing audio priority index identifies surface-aware footsteps as a high-value way to make Forgotten Valley and Hollow Forest feel physically distinct. This family also gives environmental materials a coherent sonic vocabulary without adding a new gameplay warning or hidden-information channel.

The goal is restrained, material-specific foley for movement and ordinary contact. These sounds must describe visible/authorized activity, not reveal hidden actors, exact distance, direction, role state, danger, objective progress or traversal eligibility.

This is a production brief, not an approved implementation plan. Exact surfaces, movement states, emitter rules, concurrency, loudness, duration and asset IDs remain TBD until the relevant audio and movement contracts are checked.

## 2. Shared sound identity

### Sonic character

- Close, tactile and grounded rather than cinematic or exaggerated.
- Short transients with controlled low-frequency energy for phone speakers.
- Natural variation in texture without large loudness or timing swings.
- Quiet contact details should remain subordinate to critical threat, objective and hazard cues.
- Material identity comes from texture and envelope, not a loudness increase.

### Common constraints

- Footstep audio may play only for movement states and surfaces already represented by approved game data.
- Do not infer surface type from arbitrary client guesses when an authoritative/approved surface classification is unavailable.
- No sound may create a false impression of a step, landing, collision, direction change or player presence.
- No exact distance, direction, number of nearby actors or hidden-player location may be inferred from this pack.
- Spatialization must be conservative and reliable on mono speakers; do not promise precision the platform cannot provide.
- Muting audio must not remove essential gameplay information.
- No sample may imitate a critical Warden telegraph, objective confirmation, hazard warning, rescue or escape cue.
- All sounds must be original, commissioned or appropriately licensed, with provenance recorded.

## 3. Proposed asset register

| Proposal ID | Family | Intended context | Priority |
|---|---|---|---|
| AUD-024-A | Wet pavement and shallow-water footsteps | Forgotten Valley streets and approved shallow wet surfaces | P1 |
| AUD-024-B | Mud, leaf litter and forest-floor footsteps | Hollow Forest | P1 |
| AUD-024-C | Gravel, stone and broken-ground footsteps | Both maps where surfaces are authored | P1 |
| AUD-024-D | Timber, metal and interior-floor footsteps | Approved buildings and facility spaces | P1 |
| AUD-024-E | Material contact and movement foley | Existing doors, fixtures and approved props | P2 |
| AUD-024-F | Landing and stop-contact foley | Existing locomotion/landing states only | P1 |
| AUD-024-G | Surface transition and variation pool | Seamless transitions and fatigue reduction | P1 |

These are descriptive proposal IDs, not canonical registry entries, production asset IDs or uploaded assets.

## 4. AUD-024-A — Wet pavement and shallow-water footsteps

**Map context:** Forgotten Valley. Use only on surfaces already classified by the approved map/material setup.

### Sound concepts
- Damp pavement step: compact, slightly softened contact with a restrained wet edge.
- Thin surface-water step: brief splash texture with little low-frequency weight.
- Wet concrete step: firm contact followed by a short, muted surface release.
- Water-edge transition: a small texture change between dry and wet ground, not a large splash cue.

### Direction
- Keep splash tails short and local.
- Avoid bright droplets that resemble a resource pickup or objective confirmation.
- Avoid deep, booming water sounds that imply hazardous depth.
- Do not create a special sound for flood depth, current strength or danger unless an approved gameplay contract explicitly requires it.

### Acceptance
- Wet and dry surfaces are distinguishable at comfortable volume without exaggerated splashes.
- No sound implies a hazard boundary or water depth.
- Samples remain intelligible on phone speakers and in mono.
- Repeated steps do not form a harsh or fatiguing loop.

## 5. AUD-024-B — Mud, leaf litter and forest-floor footsteps

**Map context:** Hollow Forest and other explicitly approved organic ground surfaces.

### Sound concepts
- Damp soil compression: soft, compact contact with a muted release.
- Leaf litter: restrained dry/wet leaf texture, avoiding brittle high-frequency crackle.
- Root/packed-earth contact: firmer underlying step with minimal surface debris.
- Mossy/soft ground: low-detail contact with reduced transient sharpness.

### Direction
- Avoid loud branch snaps or dramatic foliage bursts as default footstep content.
- Do not make a footstep sound indicate that a player is concealed, detected or moving slowly.
- Do not create a special Warden-only surface sound unless the approved role/movement contracts explicitly require it.
- Keep ambient insects, birds and wind separate from movement foley.

### Acceptance
- Organic surfaces have a coherent family identity without masking critical audio.
- High-frequency leaf detail remains controlled on phone speakers.
- The set does not imply stealth or detection mechanics.
- Reduced audio variation preserves the same semantic movement meaning.

## 6. AUD-024-C — Gravel, stone and broken-ground footsteps

**Map context:** Approved gravel paths, rock, concrete fragments and stable broken-ground dressing.

### Sound concepts
- Fine gravel compression: short granular contact with limited scatter.
- Large stone contact: firm, dry, compact step.
- Broken concrete: muted grit with a controlled secondary tick.
- Packed dirt/stone mix: balanced contact with minimal loose-particle detail.

### Direction
- Avoid sounds resembling falling rocks, weapon handling or impact telegraphs.
- Do not imply unstable ground, collapse, damage or a traversal penalty.
- Loose-gravel scatter remains subtle and must not suggest a specific number of nearby actors.
- Keep any secondary detail tightly synchronized with the actual approved contact event.

### Acceptance
- Surface identity remains distinct without relying on loudness.
- No sample resembles a critical combat or hazard cue.
- No long tails accumulate during repeated movement.
- Mono playback retains the core contact texture.

## 7. AUD-024-D — Timber, metal and interior-floor footsteps

**Map context:** Existing ranger station, research outpost, civic/commercial interiors and other approved structures.

### Sound concepts
- Timber floor: compact wooden contact with restrained resonance.
- Metal plate/grating: short, controlled metallic body without a ringing alarm-like tail.
- Concrete interior: firm, neutral contact.
- Worn tile/utility floor: dry, slightly reflective contact with limited high-frequency detail.
- Threshold transition: a clear but subtle material change across an existing doorway.

### Direction
- Avoid exaggerated creaks that imply structural failure.
- Avoid long metallic ringing that could be confused with an alarm or objective cue.
- No sound should imply a door opened, a switch activated or an objective changed unless that separate event occurred.
- Reverb is a broad environmental treatment, not a precise room-location signal.

### Acceptance
- Interior surfaces are recognizable without excessive reverberation.
- Threshold changes do not create false interaction feedback.
- Footsteps remain subordinate to speech and critical cues.
- Material variants do not imply different movement speed or collision.

## 8. AUD-024-E — Material contact and movement foley

**Purpose:** Supply restrained sounds for ordinary contact with already-existing environmental materials.

### Candidate contact families
- Cloth brushing a surface during approved movement.
- Light hand contact with existing timber or metal dressing.
- Small fixture rattle only when a corresponding visible contact/animation exists.
- Static debris settling only where an actual authored event is already represented.
- Soft equipment contact that does not imply inventory, pickup or resource state.

### Rules
- No new physics or interaction behavior is defined.
- No foley may play merely because a prop is nearby.
- Do not add sounds to decorative props if the result creates false interaction affordance.
- Do not use random contact sounds to suggest a hidden character.
- Any contact sound must map to an approved animation/event and must stop or be suppressed when that event is rejected or interrupted.

### Acceptance
- Each sound has a documented visible/event source.
- No sound implies a pickup, objective, door state or gameplay effect.
- Variation is subtle and rate-limited.
- Rights and source provenance are recorded.

## 9. AUD-024-F — Landing and stop-contact foley

**Purpose:** Add a consistent surface layer to already-approved locomotion stop and landing presentation.

### Candidate layers
- Soft landing contact on organic ground.
- Firm landing contact on concrete or stone.
- Timber-floor landing contact.
- Short movement-stop scuff where the authored locomotion state includes visible foot friction.

### Rules
- This family does not authorize new jump, drop, climb or traversal mechanics.
- Do not infer landing intensity, fall damage or injury from sound.
- Do not add a loud impact that masks a Warden telegraph or suggests a hit.
- The actual movement/landing event must be supplied by an approved source; animation timeline completion alone is not sufficient.
- Avoid sub-bass impacts that translate poorly to mobile speakers.

### Acceptance
- Contact is synchronized with visible approved movement.
- No sample implies damage, stun, collision or a movement outcome.
- The sound remains modest in the full mix and in mono.
- No duplicate contact plays from repeated or stale presentation events.

## 10. AUD-024-G — Surface transition and variation pool

**Purpose:** Make surface changes feel coherent and prevent repetitive sample fatigue.

### Variation design
- Small, loudness-matched sample pools per approved surface family.
- Texture variation without changing the perceived force, speed or gameplay meaning.
- Avoid immediate repetition where the existing audio architecture supports a safe variation pool.
- Use deterministic or bounded variation if required for reproducible review; exact selection method remains TBD.
- Transition smoothly when the approved surface classification changes.

### Missing-data fallback
- If surface classification is absent or invalid, use the existing neutral/default movement sound path.
- Do not guess a material from visual color or nearby props.
- If a sample is unavailable, omit the decorative material accent rather than substituting a misleading critical cue.
- Rejected or stale movement events must not leave a residual sound.

### Acceptance
- No obvious rapid repetition in a representative repeated-use review.
- Surface changes do not cause doubled footsteps or gaps.
- Default fallback remains clear and non-deceptive.
- Variation does not create a louder or more directional cue than the base family.

## 11. Mix, accessibility and performance handoff

Every eventual candidate must be reviewed against the current audio hierarchy and on representative supported devices.

| Review dimension | Required result |
|---|---|
| Mobile speaker | Core transient and material identity remain audible at comfortable volume |
| Mono | No essential texture disappears through phase cancellation |
| Voice/chat | Foley does not mask speech |
| Critical cues | Threat, objective and hazard cues retain priority |
| Repetition | No harsh transient accumulation or fatigue |
| Spatialization | No false precision or hidden-information leak |
| Muted audio | No essential gameplay information is lost |
| Accessibility | Visual state and captions remain authoritative for critical information |
| Performance | Emitter count, concurrency and sample memory are budgeted before authoring |
| Rights | Original/commissioned/licensed provenance is recorded |

No numerical loudness, duration, emitter count, sample rate, compression, concurrency or memory budget is assigned in this brief.

## 12. Dependencies and deferred decisions

- Approved surface/material classification source and naming.
- Existing locomotion state and contact-event contracts.
- AudioController routing, priority and concurrency rules.
- Spatialization behavior across supported Roblox devices.
- Caption/visual equivalents for any event that is classified as critical.
- Final map surface inventory and which materials are actually traversable.
- Sample format, duration, loudness and memory budgets.
- Recording/creation method, rights holder and provenance record.
- Canonical audio registry IDs and asset naming.
- Owner and audio-direction approval.

## 13. Lifecycle status

| Stage | Status |
|---|---|
| Candidate selection from vault priority index | Complete |
| Written audio asset specifications | Complete |
| Recordings/generated audio created | Not created |
| Canonical audio IDs assigned | None |
| Roblox audio upload | None |
| Runtime integration | None |
| Device/mono/fatigue validation | Not performed |
| Owner/audio-direction approval | Pending |

## Related vault sources

- [[Research/2026-12-26 Audio Design Research and AFTERLIFE Priority Index]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE Cross-Modal Critical Cue Asset Kit Batch 018]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE Weather Phase Visual Transition Asset Batch 022]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE Warm Shelter and Cold Exterior Lighting Asset Batch 023]]
- [[Research/2026-12-26 AFTERLIFE Animation Asset Registry and Naming Standard]]
- [[Architecture/Design Reconciliation and Owner Decisions]]
