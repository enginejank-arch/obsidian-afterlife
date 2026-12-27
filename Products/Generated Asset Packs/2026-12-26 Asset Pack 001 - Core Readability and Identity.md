# Ruined Season — Generated Asset Pack 001: Core Readability & Identity

**Created:** 2026-12-26  
**Status:** Written asset specifications; awaiting owner review and in-engine production  
**Destination:** Obsidian vault → Products/Generated Asset Packs  
**Source basis:** Ruined Season visual/audio ranked audits and the eight-year trend synthesis.  
**Scope boundary:** This pack contains original production-ready briefs and implementation specifications. It does not claim that image files, meshes, audio recordings, Roblox instances, or Studio imports have been created.

## Selection logic

This first pack favors ideas that scored highly in the vault's editorial audits and support core gameplay comprehension:

- Visual audit P0: recognizable icon language, layered readable spaces, and memorable map/social/extraction moments.
- Audio audit P0: short mnemonic defeat cue, consistent interaction feedback, movement/surface cues, and deliberate silence.
- Cross-cutting constraints: mobile-first readability, low visual/audio clutter, accessibility redundancy, performance awareness, and no competitive advantage from cosmetics.

Scores in the source audits are prioritization heuristics, not measured player preference or proven retention effects.

# Asset Group A — Visual assets

## A01. Ruined Season Symbol: The Last Signal

**Type:** UI icon / game identity mark  
**Priority:** P0  
**Source inspiration:** Visual audit #0001, source #0038 — memorable monochrome icon with negative-space cutout.

**Design brief**  
Create a compact, instantly recognizable symbol combining a broken emergency beacon and a narrow signal aperture. The outer silhouette should remain legible in monochrome. A single interrupted vertical beam passes through a small central void, suggesting a signal struggling to survive.

**Construction**
- Primary silhouette: compact shield/lantern hybrid, not a literal badge.
- Negative space: one clean vertical slit and one small break in the lower contour.
- Geometry: broad outer mass, no hairline details.
- Variants: filled monochrome, outlined, small-size simplified, disabled/low-emphasis.
- Do not rely on red/green distinction; pair states with shape and label.

**Acceptance checks**
- Recognizable at 16, 24, 32 and 64 px.
- Works on light and dark backgrounds.
- Remains distinct in grayscale.
- No thin details that disappear on mobile.

## A02. Three-Layer Match Hub Landmark

**Type:** Environment composition kit  
**Priority:** P0  
**Source inspiration:** Visual audit P0 entries for spawn plaza, social hub and route; three-layer depth treatment.

**Design brief**  
Build a hub vista with three deliberately separated depth bands:
1. **Foreground:** low, dark framing props that do not obstruct player movement or UI.
2. **Playable middle ground:** bright, uncluttered gathering and interaction space.
3. **Background:** one memorable skyline landmark with a simple silhouette.

The landmark should orient players without requiring a persistent waypoint arrow. Keep the central play space visually quiet.

**Modular pieces**
- Two foreground framing prop clusters.
- One central plaza floor/material kit.
- One landmark silhouette kit.
- Three lighting states: neutral, match-ready, post-match.
- One mobile/low-quality fallback with reduced lights and particles.

**Acceptance checks**
- Main landmark identifiable from common spawn camera angles.
- Interaction points remain visually dominant over decoration.
- No foreground prop blocks routes or sightlines.
- Composition remains readable at low graphics settings.

## A03. Extraction Moment Tableau

**Type:** End-of-round environment/UI composition  
**Priority:** P0  
**Source inspiration:** Visual audit P0 extraction-zone entry and memorable social-moment composition.

**Design brief**  
Create a repeatable end-of-round visual stage that makes the outcome understandable in a short clip. Use a strong focal point, clean player silhouettes and a restrained environmental response. The scene must communicate outcome through text/icon/state as well as lighting.

**States**
- Extraction successful: stable beacon, upward light shape, concise success label.
- Extraction interrupted: broken beam, downward/fragmented shape, concise interruption label.
- Round concluded elsewhere: neutral transition frame.

**Acceptance checks**
- Outcome readable without color or sound.
- Player avatars do not overlap the outcome label.
- Effects do not obscure character silhouettes.
- Scene resolves quickly and does not delay the next playable step.

## A04. Map Landmark Silhouette Set

**Type:** Environment landmark family  
**Priority:** P1  
**Design brief**  
Create two distinct landmark silhouettes that reinforce the identity of the existing maps without changing map layout or gameplay rules.

**The Forgotten Valley**
- Primary silhouette: elevated water tower / emergency beacon structure.
- Secondary shapes: flood barrier line and raised platform cluster.
- Material language: weathered painted metal, wet concrete, aged timber.

**The Hollow Forest**
- Primary silhouette: unusually tall split-trunk tree or research mast visible above canopy.
- Secondary shapes: low research outpost roofline and clustered antenna forms.
- Material language: dark bark, oxidized metal, damp fabric, muted glass.

**Acceptance checks**
- Each primary silhouette is distinguishable at distance and in grayscale.
- Landmark lights are navigational accents, not false objective indicators.
- No new route, objective, hazard or gameplay advantage is implied by decoration alone.

# Asset Group B — Audio assets

## B01. Defeat Mnemonic

**Type:** Short original gameplay cue  
**Priority:** P0  
**Source inspiration:** Audio audit #0001, source #0020 — defeat cue with a short mnemonic motif.

**Design brief**  
Compose a compact, original two-to-four-note identity for defeat. It should feel conclusive without being excessively loud, harsh or prolonged. Avoid resemblance to recognizable commercial game themes or licensed music.

**Sound shape**
- Short descending or resolving contour.
- Soft low-mid body with a clear but non-piercing upper component.
- One concise tail; no long cinematic wash.
- No voice required.

**Mix and accessibility**
- Normalize perceived loudness against other critical cues.
- Duck noncritical ambience briefly, not other urgent gameplay information.
- Provide a visual/text defeat state; audio is never the sole signal.
- Test on phone speakers and mono playback.

**Acceptance checks**
- Distinct from objective-complete, damage and menu sounds.
- Still recognizable at reduced volume.
- Does not mask nearby threat or teammate cues.

## B02. Interaction Feedback Microfamily

**Type:** UI interaction sound set  
**Priority:** P0  
**Source inspiration:** Audio audit P0 menu open/close, press, hover, tab switch, equip and inspect entries.

**Required cues**
- ui_press: short tactile confirmation.
- ui_open: slightly rising paired transition.
- ui_close: related but clearly distinct falling/settling transition.
- ui_tab: very short dry tick.
- ui_equip: restrained mechanical seating sound.
- ui_inspect: soft attention cue, not a warning.

**Design system**
- Shared timbral family so the set feels coherent.
- Each action remains distinguishable by rhythm/envelope, not just pitch.
- No cue should be so bright or loud that repeated menu use becomes tiring.
- Hover audio must be optional and rate-limited; touch devices should not depend on hover.

**Acceptance checks**
- No clipping or harsh transient peaks.
- Repeated interactions remain comfortable over long sessions.
- Important confirmations also have visible state changes.

## B03. Movement and Surface Cue Kit

**Type:** Player movement audio  
**Priority:** P0  
**Source inspiration:** Audio audit P0 footstep, sprint, jump, landing, slide, climb, vault, swim and traversal cues.

**Initial surfaces**
- Wet concrete / stone.
- Timber.
- Mud / soft earth.
- Metal grating.

**Movement actions**
- Walk and sprint footsteps.
- Jump takeoff and landing.
- Slide.
- Climb / vault.
- Water entry and swim movement, if supported by the current map implementation.

**Design brief**  
Build a small, layered system rather than dozens of unrelated one-shots. Surface identity should come from material texture and transient character; movement state should come from rhythm and intensity.

**Implementation notes**
- Randomize among a small set of authored variations to reduce repetition.
- Keep sprint cues rhythmically clear without becoming a continuous loud loop.
- Respect occlusion and distance attenuation.
- Avoid giving one role privileged information unavailable to others.
- Critical threat information must use a separate, consistent cue family.

**Acceptance checks**
- Surface types remain distinguishable at ordinary gameplay distance.
- Mono phone playback remains intelligible.
- Movement sounds do not mask threat warnings or objective feedback.

## B04. Intentional Silence / Threat Contrast

**Type:** Adaptive ambience design rule and cue treatment  
**Priority:** P0  
**Source inspiration:** Audio audit P0 silence and mix-priority entries.

**Design brief**  
Use brief, controlled reductions in noncritical ambience to create contrast before or after a threat beat. Silence is a mix decision, not a missing asset.

**Rules**
- Never mute essential gameplay cues.
- Never make silence the only warning that danger is present.
- Use short transitions with smooth gain ramps to avoid clicks.
- Restore the ambient bed predictably after the event.
- Provide visual threat indicators and captions for critical events.

**Acceptance checks**
- No abrupt digital mute artifacts.
- Critical cues remain audible during every adaptive mix state.
- Players can understand the event with audio disabled.

# Asset Group C — Shared production standards

## Naming convention

Use stable, lowercase identifiers:
- Visual: RS_V_[category]_[asset]_[variant]
- Audio: RS_A_[category]_[asset]_[variant]

Examples:
- RS_V_UI_LastSignal_Mono
- RS_V_ENV_HubLandmark_MatchReady
- RS_A_UI_Press_01
- RS_A_PLAYER_Footstep_WetConcrete_01

## Required metadata for each eventual asset

- Asset ID
- Display name
- Map / role / UI context
- Source idea and priority
- Owner and review status
- Performance budget
- Accessibility fallback
- Dependencies
- Version and change notes
- Test evidence

## Validation checklist

- [ ] Fits current Ruined Season design and API contracts.
- [ ] Does not silently introduce new gameplay mechanics.
- [ ] Mobile readability and performance reviewed.
- [ ] Color-independent and audio-independent communication for critical states.
- [ ] Threat and objective cues remain higher priority than decoration.
- [ ] Tested at low graphics quality and on mono phone speakers.
- [ ] No copyrighted music, copied signature sounds or unlicensed source material.
- [ ] Owner approval recorded before production integration.

## Status ledger

| Asset ID | Brief written | Source file / recording created | In-engine test | Approval |
|---|---:|---:|---:|---:|
| A01 Last Signal icon | Yes | No | No | Pending |
| A02 Match Hub Landmark | Yes | No | No | Pending |
| A03 Extraction Tableau | Yes | No | No | Pending |
| A04 Map Landmark Set | Yes | No | No | Pending |
| B01 Defeat Mnemonic | Yes | No | No | Pending |
| B02 UI Microfamily | Yes | No | No | Pending |
| B03 Movement / Surface Kit | Yes | No | No | Pending |
| B04 Silence / Threat Contrast | Yes | No | No | Pending |

## Next asset batch candidates

1. Threat warning / impact / aftermath cue family.
2. Objective-state prop language and world-space progress.
3. Shelter damage and repair visual states.
4. Survivor / threat silhouette and role identity set.
5. Weather-reactive ambience for both maps.

**Production note:** Generate and validate one coherent family at a time. Do not mark an asset as shipped merely because its brief is complete.


## Project identity migration note — 2026-12-26

Project-facing title and proposed visual/audio identifier prefixes have been updated from AFTERLIFE/AF_ to Ruined Season/RS_. The RS_V_ and RS_A_ examples remain proposed naming patterns only; no stable production asset IDs, binary deliverables, owner approvals, imports or runtime integrations are created by this documentation update.
