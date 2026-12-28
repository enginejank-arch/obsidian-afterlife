# The Bellman — Threat and Character Art Bible

**Map:** Rookery Fairgrounds  
**Pillar:** Monster survival — embodied, human-controlled hunter  
**Identity:** Sound deception, mirror misdirection and predictive hunting  
**Authority:** [[Art/Ruined Season Art Direction Bible]] v1.0; [[Art/Ruined Season Material Palette and Damage-State Mapping]]  
**Status:** Production visual brief. Detailed appearance and all untested mechanics remain proposals pending concept approval and greybox validation.

## 1. Design thesis
The Bellman is the fairground's deliberate misdirector: a physical hunter who manipulates attention through placed sound sources, controlled visual lures and route pressure. The central player question is **is that cue real, and what is the safest way to verify it?** The Bellman must be unsettling without turning every cue into arbitrary deception.

The figure should feel like an original presence tied to a shuttered midway—not a generic clown, ringmaster or recognizable carnival horror character. Its name can be expressed through a bell-shaped sound instrument or tolling prop, but the exact costume and face are open for concept exploration.

## 2. Silhouette and proportions
- Primary read: a narrow, upright figure with a distinctive upper-body/prop profile and a composed, deliberate stance.
- Secondary read: clear separation between head, torso, arms and legs; hands remain visible for interaction and attack animation.
- The signature prop may create an asymmetrical profile, but must not conceal the head, attack-leading arm or direction of travel.
- Avoid oversized jester collars, busy ruffles, striped patterns or long ribbons that blend into bunting and fairground dressing.
- Maintain a recognizable outline in front of carousel spokes, tent poles, ride frames and mirror panels.

## 3. Head, face and costume
Explore an uncanny, controlled face treatment: simplified mask, obscured face plane or restrained theatrical expression. The face must not depend on fine detail. Costume language may borrow broad historical fairground tailoring—worn formal coat, repaired fabric, weathered gloves—but must remain original and avoid stock clown shorthand. One signature shape should carry recognition; do not layer multiple competing motifs.

## 4. Signature prop and interaction language
A hand-held or body-mounted tolling instrument is a candidate visual anchor. It should be physically plausible, readable when raised, and visually distinct from decorative fairground bells. If the gameplay uses placed sound sources, each source needs a consistent, discoverable world model and a clear active/inactive state. Never let decorative props imitate an active lure.

## 5. Materials and palette
- Base family: faded charcoal, aged canvas, weathered dark metal and muted fairground paint.
- Accents: restrained antique brass/amber and desaturated remnants of midway color.
- Use matte fabric against controlled metal highlights to separate body parts.
- Avoid broad red/white clown striping, saturated costume blocks or reflective mirror-like body materials.
- Match Rookery Fairgrounds mapping: painted metal, timber, canvas, concrete, glass, polymer and paper signage.
- Mirror reflections must not create false player silhouettes or conceal a real Bellman.

## 6. Movement and animation
- Idle: unnaturally still but not frozen; minimal head/hand movement.
- Walk/patrol: measured pacing, deliberate stops and turns; readable foot placement.
- Bell activation: visible instrument/arm preparation before the sound cue.
- Lure placement: clear hand-to-prop interaction and a short placement confirmation.
- Misdirection: body movement and environmental cue must remain separate; never make the Bellman appear to teleport.
- Showtime/attack rush: visible stance and lane commitment, distinct from ordinary locomotion; miss ends in a readable recovery.
- Ride/route manipulation: use a deliberate controller gesture and a visible affected-route state, not a vague magic flourish.
Animation and attack timing remain owned by validated gameplay contracts, not this art brief.

## 7. Sound and deception grammar
Every false cue must be fair, bounded and learnable. Establish a consistent visual/audio signature for a lure that differs from a real Survivor without exposing exact player information. A Survivor should be able to verify using a second channel or route observation; no voice chat or stereo headphones may be required.

| Candidate behavior | Visual/audio language | Fairness boundary |
|---|---|---|
| Tolling bell network | Distinct toll, visible source activation and bounded sector cue | Sector expires; no exact location reveal |
| Mirror lure | Stable, subtle lure signature and bounded reflection behavior | Never fake objective UI, system messages or completion |
| Ride reversal | Mechanical clank, indicator sequence and marked affected segment | One segment; alternate mandatory route remains open |
| Showtime rush | Raised prop/stance, spotlight or lane marker, then committed motion | Sidestep/cover response; recovery after miss |

Do not use random pitch variation as the only real/false distinction. Captions and visual equivalents must carry essential information.

## 8. VFX and environment integration
Use small, authored effects: a bounded bell resonance visualization, brief reflection distortion or a controlled light sequence on the affected attraction. Do not fill the map with spectral fog or animated mirrors. Reflection effects must have a low-effects fallback and cannot change navigation truth. Avoid flashing lights, strobing bulbs and sudden full-screen distortion.

## 9. Roblox production requirements
- Modular character rig with clear head, hands and prop attachment.
- Separate geometry for body, costume layers and signature prop; no dangling geometry near hit volumes.
- Validate silhouette against midway, tent, mirror pavilion and carousel backgrounds.
- Use simple, deterministic mirror/lure rendering; do not require expensive real-time planar reflections.
- LOD must preserve the prop and head/arm silhouette.
- Audio assets must be original or licensed, spatialized where available but never essential only through stereo.
- Mobile and low-graphics modes must preserve real/lure distinction and route warnings.
Numeric budgets remain TBD pending actual device profiling.

## 10. Cosmetics and forbidden deviations
Cosmetics cannot change the signature outline, prop reach, movement, detection, attack lane, lure rules or audio tell. Do not sell a skin that resembles a Survivor, objective worker, fairground mannequin or active sound source. No fake UI, fake objective labels, arbitrary screen hallucinations, full-screen jumpscare flashes or cosmetic audio that masks core cues.

## 11. Concept-sheet deliverables
Front/side/rear/three-quarter views; face/mask studies; prop close-ups; grayscale silhouette comparisons against fairground structures; idle/walk/toll/placement/rush/recovery pose strip; real-vs-lure visual grammar sheet; mirror-pavilion test views; material swatches; audio cue inventory; mobile/low-effects comparison; rig/prop attachment diagram.

## 12. Acceptance checklist
- [ ] Bellman reads as a physical hunter, not an environmental hazard.
- [ ] Silhouette is distinct from fairground props and decorative figures.
- [ ] Sound sources and lures have consistent, learnable tells.
- [ ] No fake system/objective UI or unfair sensory deception.
- [ ] Rush has visible commitment and recovery.
- [ ] Mirrors never obscure routes or create false player identification.
- [ ] Audio has visual/caption equivalents.
- [ ] Cosmetics preserve identity, fairness and counterplay.

**Boundary:** This is a written production brief, not an approved final character design or proof of an existing model.


## Audio event implementation dependency

Use [[Production/Ruined Season Audio Production/Five-Map Audio Cue Ledgers and Runtime Source Reconciliation]] for Bellman sound/misdirection events. The current feature-branch MonsterEffectCatalog plays legacy Sound instances directly for FalseCall and ResonancePulse; these paths require a central AudioDirector registry/permission/caption/concurrency migration or documented adapter. The source effect IDs are not yet mapped to the RF_* design abilities. Preserve a verifiable real-versus-lure distinction; never counterfeit trusted objective or system feedback.


## Threat runtime profile and audio integration audit

Before implementation, follow [[Production/Ruined Season Audio Production/Threat Runtime Audio Integration and Ability Profile Audit]]. PR #40's Tolling Bell/Mirror Lure/Ride Reversal/Showtime definitions remain DesignOnly, with AudioProfileIds TBD and no delivered AbilityRuntime or client event bridge. Preserve fair lure disclosure and participant privacy; do not wire the older direct Sound playback prototypes as a parallel source of truth.
