# Ruined Season — Original Audio Cue Production Briefs Batch 026

**Date:** 27 December 2026  
**Batch:** 026  
**Status:** Vault-authored sound-design briefs; proposed, pending owner/audio-direction approval.  
**Selection basis:** Audio A01–A08, A17, A18 and A20 from [[Research/2026-12-26 Ruined Season Visual and Audio Top-Candidate Curation]]; Wave 0 cross-modal fairness requirements in [[Architecture/2026-12-26 P2 Visual Animation Model Audio and VFX Production Reconciliation]].  
**Execution boundary:** Written sound-design prompts and cue cards only. No audio waveform, recording, sample, synthesis project, sound file, Roblox asset ID, import, source implementation, runtime integration, test or publication was created.

## 1. Purpose and selection

This batch converts the highest-priority original audio directions into sound-designer-ready briefs. Audio is supplementary to visual and text communication: no critical event may become unknowable when muted, in mono, at low volume or through a phone speaker.

Priority:

1. Warden wind-up / threat anticipation identity.
2. Threat release and recovery identity.
3. Forgotten Valley disaster-phase motif, only for phases already defined by an approved contract.
4. Critical objective state cue family.
5. Hollow Forest acoustic identity and non-critical ambience bed.
6. Shelter acoustic decompression.
7. Shared mono-safe mix and caption handoff requirements.

Existing gameplay events, cue hierarchy, ability timing and state ownership remain authoritative. No new warning window, threat proximity rule, hazard, objective, phase, gameplay advantage or hidden-information channel is introduced.

## 2. Global audio direction

- Original sound design only; no imitation of existing games, films, music, artists or recognizable copyrighted cues.
- Grounded, tactile and restrained. Avoid constant cinematic intensity.
- Critical cues must be distinguishable at comfortable volume without sudden peaks.
- Keep transient energy controlled; no harsh high-frequency fatigue or excessive sub-bass.
- Mono fold-down must preserve the semantic identity of every critical cue.
- Captions and visual equivalents carry the same essential meaning.
- Ambience yields to critical cues without abrupt pumping or masking voice.
- No stereo-only or headphone-only gameplay information.
- Do not encode exact hidden threat coordinates or derive false precision from client-side private state.
- No sound completion, elapsed timer or client playback callback may imply a gameplay result.
- Rights, source provenance, recording session and license must be recorded for every eventual source asset.

## 3. Local proposal register

| Local proposal key | Sound-design deliverable | Priority | Current lifecycle |
|---|---|---:|---|
| AUD-GEN-026-A | Warden anticipation signature | P0 | Written brief |
| AUD-GEN-026-B | Threat release and recovery identity | P0 | Written brief |
| AUD-GEN-026-C | Forgotten Valley phase motif | P0 if phase is authoritative | Written brief |
| AUD-GEN-026-D | Objective state cue family | P0 | Written brief |
| AUD-GEN-026-E | Hollow Forest acoustic identity | P1 | Written brief |
| AUD-GEN-026-F | Shelter acoustic decompression | P1 | Written brief |
| AUD-GEN-026-G | Mono-safe critical cue mix and caption matrix | P0 | Written handoff |

These keys are local to this written batch and are not registered AUD-CUE IDs, file names, SoundIds or Roblox asset IDs.

---

## 4. AUD-GEN-026-A — Warden anticipation signature

**Purpose:** provide a restrained original audio identity for an already-authorized Warden wind-up state.

### Sound-designer prompt

> Compose an original, short, non-musical threat-anticipation sound for a grounded cooperative survival-horror game. The sound should feel physical and deliberate, using a restrained combination of low-mid texture, dry material friction and a controlled transient. It should create recognition rather than panic. Avoid a cinematic sting, jump-scare impact, voice, recognizable monster growl, reversed-cymbal cliché or high-pitched shriek.
>
> Create a small family of loudness-matched variations with the same semantic identity. The onset must be clean and the tail controlled. Do not imply exact distance, direction, target identity or attack timing beyond the already-authorized event state. The sound is a supplementary reinforcement of the visual wind-up, not a replacement for it.

### Production card

- **Semantic intent:** approved threat anticipation / wind-up.
- **Authority:** existing server-owned ability phase and event mapping.
- **Visual equivalent:** approved Warden anticipation pose and corresponding cue shape.
- **Caption intent:** concise description of the approved threat state; exact text key TBD.
- **Spatialization:** only the data source already authorized by the audio contract; no hidden-position inference.
- **Mix:** critical cue priority; ambience ducking must be bounded and deterministic.
- **Variants:** controlled, loudness-matched pool; no gameplay difference.
- **Fallback:** visual and caption equivalents remain complete when audio is unavailable.

**Acceptance:** recognizable at comfortable volume, clear in mono, no false warning during rejected/stale events, no unapproved proximity precision.

---

## 5. AUD-GEN-026-B — Threat release and recovery identity

**Purpose:** distinguish the existing active/release and recovery phases without implying a hit or successful outcome.

### Sound-designer prompt

> Design two related but unmistakably distinct original sound treatments for an existing threat action: one restrained release/active-phase accent and one recovery/settle accent. The release should be compact and controlled, not a large cinematic impact. The recovery should feel like the action has settled, not like a second attack or a confirmed hit. Use a shared timbral family so the two sounds belong together while their envelopes and rhythmic shapes remain distinct.
>
> Do not add a whoosh that implies unapproved range, a hit sound that implies damage, a target-specific sound or a success sting. The event system owns whether the action was accepted, active, interrupted or rejected. Provide no-success fallback behavior: if the event is cancelled or stale, no release/impact accent is played.

### Production card

- **Semantic intent:** existing release/active and recovery phases only.
- **Authority:** authoritative event/phase revision.
- **Visual equivalent:** existing active and recovery presentation.
- **Caption:** only where the critical-cue inventory requires it.
- **Concurrency:** must not mask higher-priority warnings or voice.
- **Cancellation:** stale, rejected or interrupted event suppresses any false success accent.

**Acceptance:** release and recovery cannot be confused; neither sound independently claims damage, objective progress or successful completion.

---

## 6. AUD-GEN-026-C — Forgotten Valley disaster-phase motif

**Purpose:** provide a recognizable original motif for approved disaster phases in Forgotten Valley.

### Sound-designer prompt

> Create a restrained original environmental sound motif for a storm-damaged rural town. Use broad atmospheric texture, distant structural resonance and controlled wind/rain material, with a small recurring musical or tonal identity only if it remains subtle and non-intrusive. Prepare related presentation studies for the existing approaching, active and receding phase vocabulary only if those states are present in the approved phase contract.
>
> Do not invent a countdown, warning duration, impact location, flood level, damage event or phase transition. Do not use a sudden thunderclap as a gameplay warning or a loud transient as a substitute for an explicit cue. Keep the sound calm enough for extended play, with a lower-density fallback and a mono-safe mix.

### Production card

- **Semantic intent:** atmospheric reinforcement of an existing authoritative phase.
- **Authority:** approved disaster/phase event; otherwise ambient only.
- **Visual equivalent:** restrained weather presentation and explicit UI/caption cue if the phase is gameplay-critical.
- **Mix:** ambient priority unless an approved critical cue is explicitly mapped.
- **Accessibility:** reduced-audio and mute states preserve all gameplay information.

**Acceptance:** motif does not independently announce or advance a phase; no fatigue, false warning or masked threat cue.

---

## 7. AUD-GEN-026-D — Objective state cue family

**Purpose:** create a consistent sound family for existing objective transitions.

### Sound-designer prompt

> Design a small family of original, practical, material-informed interface sounds for existing objective states: start/activation, progress feedback where already specified, interruption and confirmed completion. Use a consistent timbral identity, short controlled envelopes and distinct rhythmic or textural signatures. The sounds should feel like tactile equipment and field interfaces rather than arcade rewards.
>
> Avoid reward jingles, celebratory fanfares, countdown ticks, progress sounds that imply unverified completion, or a sound for a state that does not exist. Do not make the completion cue play until the authoritative completion result is received. Provide a muted/low-volume fallback and ensure the sounds remain distinct on a phone speaker and in mono.

### Production card

- **Semantic intent:** existing objective state only.
- **Authority:** objective service state and revision.
- **Visual/text equivalent:** matching objective icon and caption/label.
- **Priority:** below threat-critical warnings; above non-critical ambience only where the approved hierarchy says so.
- **Concurrency:** prevent repetitive overlap and loudness accumulation.
- **Fallback:** icon/text state remains authoritative when sound is disabled.

**Acceptance:** no sound implies completion before confirmation; state identities remain distinct in mono and at comfortable volume.

---

## 8. AUD-GEN-026-E — Hollow Forest acoustic identity

**Purpose:** create a map-specific ambient identity without masking footsteps, threat cues or player communication.

### Sound-designer prompt

> Build an original, layered acoustic ambience bed for a dense forest surrounding a research outpost. Use sparse canopy movement, distant organic ambience, restrained environmental resonance and deliberate quiet gaps. Add a separate, low-density facility-interior layer with practical electrical/mechanical room tone only where the approved map context supports it.
>
> Keep all ambience non-informational: no hidden-player cues, no false footsteps, no creature call that implies a new threat, no objective signal and no directional hint that exceeds approved player-facing information. Create loop-safe stems with clean edit points, a reduced-density version and a phone-speaker/mono reference. Leave headroom for critical threat and objective cues.

### Acceptance

- No ambience layer resembles a player, pickup, objective or threat telegraph.
- Footsteps and critical cues remain intelligible.
- Loop points are clean and do not produce obvious repetition.
- Reduced-density and mono versions preserve the same non-gameplay atmosphere.

---

## 9. AUD-GEN-026-F — Shelter acoustic decompression

**Purpose:** provide a calmer acoustic contrast for already-defined shelter interiors.

### Sound-designer prompt

> Create an original, low-density interior ambience treatment for an existing shelter context. The sound should feel enclosed and calmer than the exterior without implying invulnerability, safety status, objective completion or a new gameplay benefit. Use soft room tone, restrained exterior filtering and a small number of non-repeating material details. Avoid a musical reward cue, heartbeat, lullaby, voice, or any sound that could be mistaken for a gameplay warning.
>
> Provide a neutral baseline and a reduced-audio version. Exterior sounds may be filtered as an artistic treatment only; do not create a new occlusion, threat-detection or safety mechanic. Keep exits, player communication and any critical warning audible according to the existing audio priority contract.

### Acceptance

- Shelter ambience communicates atmosphere, not a gameplay protection rule.
- Critical warnings and communication remain audible.
- No loop fatigue or abrupt exterior/interior transition.
- Muting the layer removes atmosphere only, not gameplay information.

---

## 10. AUD-GEN-026-G — Mono-safe critical cue mix and caption matrix

**Purpose:** make the audio deliverables auditable as a coherent cross-modal system.

### Handoff matrix

| Cue family | Authoritative source | Visual equivalent | Caption equivalent | Mono test | Muted fallback |
|---|---|---|---|---|---|
| Warden anticipation | Existing threat phase | Wind-up pose / approved cue | TBD from event inventory | Required | Full visual/text meaning |
| Threat release/recovery | Existing threat phase | Active/recovery treatment | If classified critical | Required | Full visual/text meaning |
| Disaster phase | Existing approved phase | Weather/state treatment | If phase is critical | Required | Full visual/text meaning |
| Objective state | Objective state/revision | Objective icon/state | Existing objective label | Required | Full visual/text meaning |
| Forest ambience | None; atmosphere only | None required | None | Required | Atmosphere may be absent |
| Shelter ambience | Existing shelter context; atmosphere only | Existing shelter art | None | Required | Atmosphere may be absent |

### Mix and QA requirements

- Compare stereo and mono fold-down.
- Review at low, comfortable and maximum approved listening levels.
- Check phone speaker translation.
- Verify loudness-matched variation pools.
- Verify no immediate repeat where repetition control is specified.
- Verify ambience ducking does not pump or mask voice.
- Verify critical cue priority under simultaneous events.
- Verify mute, reduced-volume and reduced-audio modes.
- Confirm captions and visual equivalents remain available independently.
- Confirm cancellation/stale-event suppression.
- Record exact source file, session, author, date, license and rights evidence when a real recording exists.

---

## 11. Production handoff gates

- [ ] Confirm canonical AUD-CUE keys and authoritative event mapping.
- [ ] Confirm exact critical cue priority hierarchy and concurrency policy.
- [ ] Confirm the approved threat phase and objective state inventories.
- [ ] Confirm supported audio-object/runtime architecture before any integration.
- [ ] Define loudness, duration, envelope and variation budgets with audio direction.
- [ ] Review mono, phone-speaker, muted, reduced-volume and caption behavior.
- [ ] Record original recording/synthesis provenance and rights.
- [ ] Obtain explicit owner/audio-direction approval.
- [ ] Keep sound-design brief, recorded source, licensed deliverable, uploaded asset and runtime integration as separate lifecycle states.

## 12. Lifecycle and truth statement

**Current result:** seven written audio production briefs and one cross-modal handoff matrix saved in this vault note.

**Not created:** audio recordings, synthesized waveforms, sample libraries, project sessions, SoundIds, uploaded assets or runtime-integrated cues.

**Approval:** pending.  
**Rights/provenance:** future source recordings require explicit provenance and rights records.  
**Production readiness:** not claimed. This is a written handoff package, not an audio deliverable.

## 13. Canonical references

- [[Products/Generated Asset Packs/2026-12-26 Ruined Season Cross-Modal Critical Cue Asset Kit Batch 018]]
- [[Products/Generated Asset Packs/2026-12-26 Ruined Season Surface-Aware Footstep and Environmental Foley Audio Batch 024]]
- [[Research/2026-12-26 Ruined Season Visual and Audio Top-Candidate Curation]]
- [[Architecture/2026-12-26 P2 Visual Animation Model Audio and VFX Production Reconciliation]]
- [[Audio/README - Audio Design]]
- [[Products/README - Products]]
