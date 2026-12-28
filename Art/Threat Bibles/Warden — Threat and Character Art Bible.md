# The Warden — Threat and Character Art Bible

**Map:** The Hollow Forest  
**Pillar:** Monster survival — embodied, human-controlled hunter  
**Identity:** Trace-reading physical hunter; sensory pursuit, tracking inference and traps  
**Authority:** [[Art/Ruined Season Art Direction Bible]] v1.0; [[Art/Ruined Season Material Palette and Damage-State Mapping]]  
**Status:** Production visual brief. Detailed anatomy and visual concepts are proposals pending owner concept approval; threat mechanics remain subject to greybox validation.

## 1. Design thesis
The Warden should feel like a patient forest predator that interprets evidence rather than a supernatural wallhack. Its visual language is **attention, listening, reading traces, then committing**. It is dangerous because it notices patterns and chooses a moment—not because it knows a Survivor's exact location at all times.

The character must read as a distinct, physical entity within damp woodland and abandoned research infrastructure. Avoid generic zombie, werewolf or antlered-spirit shorthand. A restrained forest-derived silhouette may be explored, but no branch, antler, mask or costume motif is final until concept review.

## 2. Silhouette and proportion
- Primary read: tall, narrow upper silhouette with a compact center of mass and long, deliberate reach. Keep the outline recognizable when reduced to a dark shape.
- Secondary read: a distinctive head/neck profile and clear shoulder-to-arm separation; avoid foliage-like appendages that merge with tree branches.
- Hands and forearms must remain readable because facing, reach and attack commitment are essential information.
- Lower body should support a grounded, physical gait and sharp directional changes without appearing weightless.
- Avoid constant crouch, crawling or extreme limb distortion that makes locomotion difficult to parse.
- Three silhouette states: still/listening, active trace-read, committed attack. The pose change—not an always-on glow—communicates state.

## 3. Head, face and signature details
Explore a concealed or partially obscured face with one strong focal feature, such as a narrow reflective eye line or a simple sensor-like facial plane. Do not use bright permanent eyes as a location beacon or imply exact tracking. Facial detail should remain minimal at gameplay distance. A worn field-survival layer, weathered organic texture or restrained research-site remnant may connect the figure to the forest, but avoid readable text, logos or borrowed folklore costume designs.

## 4. Material and palette direction
- Character family: damp charcoal, weathered bark-brown, muted moss/lichen notes and cool stone-grey highlights.
- Use rough, low-frequency surface breakup; avoid noisy leaf patterns that camouflage the whole body.
- Wetness and dirt are authored material accents, not a gameplay state.
- Keep hands, head, torso and legs separated by value in grayscale.
- Any reflective or emissive feature is tiny, bounded and never the only indicator of facing or attack state.
- Match the Hollow Forest material mapping: organic/foliage, wet stone, weathered metal and restrained facility materials.

## 5. Costume, props and attachment points
The Warden should not read as a Survivor wearing a costume. If straps, wraps, trophies or scavenged hardware are explored, keep them sparse and silhouette-safe. No dangling pieces may intersect the attack pose, conceal hands, or create false trap cues. Rig attachment points must be reserved for optional cosmetic components without changing the base silhouette or apparent reach.

## 6. Movement and animation language
- Idle/listen: minimal breathing and head/torso orientation changes; avoid random twitching.
- Patrol: deliberate weight transfer, quiet foot placement and controlled head scans.
- Trace-read: a clear, brief attention pose with a readable orientation change; it must not reveal an exact Survivor position.
- Pursuit: stronger forward lean and longer stride while preserving foot contact and directional clarity.
- Pounce/committed strike: visible loading pose, unmistakable launch direction and a distinct recovery pose after miss or completion.
- Trap placement: hand-to-ground interaction with a visible placement commitment; trap state must have its own discoverable world tell.
Animation timing, root motion and hit windows are not fixed by this art bible and must be reconciled with authoritative gameplay tuning.

## 7. Ability-to-visual grammar
| Candidate behavior | Required visual communication | Never communicate |
|---|---|---|
| Scent/trace sector | Brief attention pose and bounded directional/sector cue | Exact live location or persistent tracking |
| Pounce | Body load, facing, launch lane and recovery | Unavoidable instant hit |
| Root/route snare | Local ground disturbance with consistent discoverable shape | Invisible or indistinguishable floor hazard |
| Echo/listen inference | Listening pose and a readable, short-lived sector cue | Voice-chat dependence or exact position reveal |

Use the actual approved ability state as the source of truth. VFX must not invent cooldowns, range or vulnerability.

## 8. Audio and VFX identity
Audio palette: close, dry movement; restrained wet-ground contact; controlled breath/cloth/wood friction; one original identity motif for listening/commitment. Critical sound cues receive captions or visual equivalents. Avoid copyrighted musical motifs, animal samples with unclear rights or excessive low-frequency masking.

VFX should be sparse: subtle trace visualization, limited ground disturbance and a readable attack-lane cue. No persistent aura, full-body particle cloud or foliage camouflage. Keep particles and dynamic lights bounded.

## 9. Roblox production requirements
- Build a clean, modular rig with stable root, torso, head, hand and foot pivots.
- Validate idle, patrol, turn, trace-read, pounce, miss recovery and trap interaction at actual camera distance.
- Use simplified collision proxies; decorative mesh does not define hitboxes.
- Provide LODs that preserve head/arm/leg separation and attack silhouette.
- Avoid layered transparency, excessive bones, per-part dynamic lights and high-cost foliage attachments.
- Validate on mobile and low graphics in both forest and facility lighting.
Exact polygon, texture, bone, draw-call and memory budgets remain TBD until target-device profiling.

## 10. Cosmetics and forbidden deviations
Cosmetics may change material finish, minor nonfunctional trim or approved surface pattern only. They must not alter silhouette, apparent reach, visibility, detection, locomotion, attack timing, trap readability or team recognition. No camouflage skins, luminous tracking eyes, oversized antlers/branches, extra attack limbs, misleading duplicate silhouettes or effects that hide the attack wind-up.

## 11. Concept-sheet deliverables
Required: front/side/rear/three-quarter orthographic views; neutral scale reference; head close-up; hand/foot detail; grayscale silhouette sheet at near/mid/far distance; idle/listen/patrol/trace/pounce/recovery pose strip; trap interaction sequence; material swatches; low-graphics comparison; rig and collision diagram.

## 12. Acceptance checklist
- [ ] Reads as Warden without relying on color or sound.
- [ ] Separate from trunks, roots, research equipment and Survivor silhouettes.
- [ ] Facing, pounce commitment and recovery are obvious.
- [ ] Trace-reading never implies wallhack or exact persistent tracking.
- [ ] Hands and attack-leading limbs remain visible.
- [ ] Mobile/low-effects fallback preserves all tells.
- [ ] Cosmetic variants preserve gameplay readability.
- [ ] Provenance, asset IDs and lifecycle state recorded.

**Boundary:** This is a written production brief, not an approved final character design or proof of an existing model.


## Audio event implementation dependency

Use [[Production/Ruined Season Audio Production/Five-Map Audio Cue Ledgers and Runtime Source Reconciliation]] to bind Warden's cues to validated states. Current feature-branch source treats Scent Trace and Echo Howl as Intel-only private hint results; the map specification requests a directional audio/visual tell for Echo Howl, so the reveal/audience contract must be resolved before wiring. Root Snare contact needs a dedicated server outcome signal. Pounce, Root Snare and Shadow Step need explicit manifest AbilityId-to-effect mappings. Preserve coarse information, committed recovery and no-omniscience fairness.


## Threat runtime profile and audio integration audit

Before implementation, follow [[Production/Ruined Season Audio Production/Threat Runtime Audio Integration and Ability Profile Audit]]. PR #40 now contains the 21-ability design catalog and ThreatService orchestration, but the catalog's AudioProfileIds remain TBD and the AbilityRuntime is still an injected dependency. Scent Trace/Echo Howl audience policy, ability lifecycle EventId/RequestRevision, and telegraph-versus-confirmed-effect audio stages must be resolved there. This art brief does not imply those runtime events or audio assets exist.
