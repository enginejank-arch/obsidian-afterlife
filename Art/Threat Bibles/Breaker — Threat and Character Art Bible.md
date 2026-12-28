# The Breaker — Threat and Character Art Bible

**Map:** Ashglass Foundry  
**Pillar:** Monster survival — embodied, human-controlled hunter  
**Identity:** Heavy attacks, committed movement and industrial spatial pressure  
**Authority:** [[Art/Ruined Season Art Direction Bible]] v1.0; [[Art/Ruined Season Material Palette and Damage-State Mapping]]  
**Status:** Production visual brief. Detailed appearance and untested ability behavior remain proposals pending concept approval and greybox validation.

## 1. Design thesis
The Breaker is a physically imposing hunter whose threat comes from commitment, impact and control of space. Its design language is **weight, anticipation, collision and recovery**. The Survivor should read the attack lane and make a deliberate spatial decision; the Breaker must never feel like an instant, unavoidable damage source.

The character belongs in a heat-worn foundry but is not a walking furnace, machine hazard or disaster avatar. Industrial material language supports the body; it does not replace readable anatomy.

## 2. Silhouette and proportions
- Primary read: broad, top-heavy mass with a stable lower-body base. The shoulders and arms create the dominant outline.
- Secondary read: a clear forward attack axis and distinguishable hands/forearms.
- Use asymmetric armor or industrial reinforcement only if it clarifies the body; avoid cluttered scrap piles.
- Legs and feet must communicate planted weight, turning limits and charge commitment.
- Keep the head visible above the shoulder mass; do not bury it inside a helmet/pauldron silhouette.
- Three essential poses: braced/neutral, attack-loaded, recovery/off-balance. These must remain distinct in grayscale.

## 3. Head, face and body treatment
Explore an original foundry-worn figure with a protected or mask-like face plane and a few strong structural forms. Do not make the entire body a glowing furnace or a robot with arbitrary exposed gears. A human-readable anatomy foundation improves animation comprehension; surface armor can suggest industrial reinforcement without hiding joint motion.

## 4. Materials and palette
- Base: soot charcoal, dark iron, heat-worn steel and concrete grey.
- Secondary: ash deposits, restrained oxidation and limited glass/ceramic-like inserts.
- Accent: bounded furnace amber/ember only at selected seams or hot surfaces; never a full-body emissive wash.
- Surface damage is visual only and cannot imply vulnerability, cooldown or health.
- Match Ashglass Foundry material mapping: metal, concrete, glass and stone; soot, ash, broad impact dents and controlled cracking.
- Preserve value separation between Breaker, machinery, furnace interiors and smoke.

## 5. Armor and prop language
Armor plates should reinforce impact direction and body mass. Any carried tool or industrial fragment is ornamental unless explicitly defined as a gameplay item; do not add a weapon that changes reach or attack classification. No chains, pipes or protrusions may create false collision or obscure hands. Attachments must not change hitbox or apparent attack range.

## 6. Movement and animation language
- Idle: planted stance, slow weight shift and controlled upper-body motion.
- Walk: heavy footfalls and deliberate center-of-mass transfer; no exaggerated camera shake.
- Turn: visible foot repositioning; avoid instant pivoting that contradicts mass.
- Grounding Blow: clear foot plant, arm/torso load, impact pose and recovery. The danger area must be marked by gameplay-owned cue geometry.
- Ripper Charge: shoulder set, forward axis and lane commitment; turning remains bounded and readable.
- Forge Lock: clear interaction with the registered route mechanism and visible lock sequence.
- Tempered Hide: explicit defensive state cue and reduced-mobility pose; never imply hidden invulnerability.
Misses and completed attacks must resolve into readable recovery, not cancel-free chaining.

## 7. Ability-to-visual grammar
| Candidate behavior | Required visual language | Counterplay must remain legible |
|---|---|---|
| Grounding Blow | Foot plant, raised-arm load, bounded impact marker, impact and recovery | Leave marked area or use valid hard cover |
| Ripper Charge | Shoulder set, facing axis, lane cue and committed rush | Step off lane, break sight or use machinery cover |
| Forge Lock | Mechanical interaction, warning indicator and affected segment | Alternate route or emergency release after expiry |
| Tempered Hide | Restrained heat/armor cue and slower defensive stance | Disengage or wait; no hidden invulnerability |

Do not add persistent ground cracks, glowing armor or smoke that implies attack readiness outside the actual authoritative state.

## 8. VFX and audio identity
Use low, forceful effects: localized dust/ash displacement, a short impact pulse and bounded heat shimmer. The impact zone must have a shape/edge readable without color. Avoid screen shake as the primary tell; provide reduced-motion presentation. Audio may use original metal resonance, heavy foot contact and a brief mechanical load, with caption/visual equivalents for critical information.

## 9. Roblox production requirements
- Rig for stable heavy locomotion and attack poses; preserve foot contact and avoid uncontrolled root displacement.
- Keep collision proxies simple and separate from decorative armor.
- Validate charge lane and impact radius with actual gameplay markers, not mesh extents.
- LOD must preserve broad shoulders, head, forearms and stance.
- Avoid excessive rigid accessories, particle emitters, dynamic lights and high-bone-count secondary motion.
- Test on mobile and low graphics against furnace glow, smoke and metal cover.
Exact polygon, bone, texture, particle and memory budgets remain TBD pending profiling.

## 10. Cosmetics and forbidden deviations
No skin may increase apparent mass/reach, hide the attack arm, alter movement readability, change impact timing or conceal recovery. Avoid oversized weapons, spiked extensions, full-body fire, bright emissive armor, industrial props that resemble objective machinery, and effects that obscure the marked attack lane. Surface wear never signals vulnerability unless bound to a real gameplay state.

## 11. Concept-sheet deliverables
Orthographic views; grayscale silhouette lineup; head/shoulder/hand/foot studies; braced/load/impact/recovery pose strip; charge lane sequence; Forge Lock interaction; material swatches; collision proxy and rig diagram; low-graphics comparison; scale reference against Survivor and foundry machinery.

## 12. Acceptance checklist
- [ ] Reads as a heavy physical hunter, not a machine hazard.
- [ ] Attack-leading limbs and forward axis remain visible.
- [ ] Wind-up, active area and recovery are distinct.
- [ ] Charge is committed and counterable.
- [ ] Furnace glow and smoke do not erase silhouette.
- [ ] Armor and cosmetics do not alter apparent reach or hitboxes.
- [ ] Reduced-motion and low-graphics tells remain clear.
- [ ] Asset provenance and lifecycle are recorded.

**Boundary:** This is a written production brief, not an approved final character design or proof of an existing model.


## Audio event implementation dependency

Use [[Production/Ruined Season Audio Production/Five-Map Audio Cue Ledgers and Runtime Source Reconciliation]] for Grounding Blow, Ripper Charge, Forge Lock and Tempered Hide cue states. Current feature-branch source exposes BreachCharge/ShatterGrip barrier effects instead; no one-to-one ability mapping is established. Audio must not imply hit, damage, route lock or invulnerability unless the corresponding server outcome exists. Retain clear anticipation, impact and recovery boundaries.


## Threat runtime profile and audio integration audit

Before implementation, follow [[Production/Ruined Season Audio Production/Threat Runtime Audio Integration and Ability Profile Audit]]. PR #40 defines Grounding Blow/Ripper Charge/Forge Lock/Tempered Hide, but the EffectDefinitionIds are placeholders, the AbilityRuntime is injected/not delivered in the PR, and AudioProfileIds are TBD. Impact cues require confirmed CombatService/effect-owner results; no animation marker alone can prove a hit.
