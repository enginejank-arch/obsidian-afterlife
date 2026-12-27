# Ruined Season — 3D Character Model Generation Batch 004

**Date:** 2026-12-26  
**Status:** Design-only model specifications; not sculpted, rigged, animated, imported, tested, approved for implementation, or published.  
**Destination:** Obsidian vault → Products/Generated Asset Packs  
**Selection basis:** historical AFTERLIFE Art Direction Bible v1.0 (reference only; current Ruined Season approval is not established); V-02 Threat Silhouette and Role-Readability Kit; V-10 Silhouette-First Survivor Identity; visual top-candidate curation.  
**Execution boundary:** Documentation only. No Roblox Studio execution, source implementation, tests, playtests, or deployment.

## Selection rationale

This batch advances the two character-model directions with the strongest direct connection to Ruined Season's core promise: a memorable player-controlled threat and readable survivor identities. These are character-model briefs, not finished 3D assets. They preserve the approved cinematic stylized survival-horror identity and avoid inventing new gameplay abilities, hitboxes, role rules, or approved character lore.

## Model register

| ID | Model family | Priority | Intended use | Deliverable |
|---|---|---:|---|---|
| CHR-HF-001 | Hollow Forest Warden — primary threat model | P0 | Player-controlled threat in Hollow Forest | Original creature model and silhouette brief |
| CHR-SV-001 | Survivor identity model family | P0 | Survivor player characters across both maps | Shared character foundation and visual-identity variant brief |

---

## CHR-HF-001 — Hollow Forest Warden

**Type:** Playable threat character model  
**Priority:** P0  
**Source direction:** historical AFTERLIFE Art Direction Bible v1.0 (reference only; current Ruined Season approval is not established), memorable-character and creature-design pillars; V-02 threat silhouette and role-readability kit.

### Design goal

Create an original creature whose outline is recognizable before facial or surface detail is visible. The Warden should feel physically present in the Hollow Forest, unsettling through proportion, posture, negative space, and controlled movement rather than gore or excessive ornament.

### Proposed visual language

- Establish one unmistakable outer silhouette with a strong head/shoulder/torso read.
- Use deliberate asymmetry and negative-space breaks so the creature remains identifiable in grayscale.
- Keep the face treatment restrained and original; avoid relying on glowing eyes as the sole recognition feature.
- Use a limited material family consistent with dark bark, weathered organic surfaces, damp textures, and restrained moonlit highlights.
- Keep accessories and surface detail subordinate to the primary silhouette.
- Avoid visual elements that resemble objective markers, pickups, hazards, or survivor equipment.

### Model construction brief

- One primary body model with a clean, readable silhouette.
- Separate head, torso, limb, and optional surface-detail groups where useful for rigging and LOD.
- Clear joint volumes that support readable locomotion and ability animation without changing gameplay reach.
- A simplified distance model that preserves the same recognizable outline.
- A low-detail/mobile fallback with reduced surface complexity and material count.
- Neutral pose, front/side/back review poses, and a scale-reference presentation sheet.

### Animation-readability requirements

The model must support distinct, readable poses for idle, locomotion, anticipation, active action, recovery, and defeat/round-end presentation when those states are defined by the approved ability and match contracts. This brief does not define ability timing or authorize new moves.

- Anticipation must be distinguishable from active motion.
- Recovery must have a readable visual state.
- Decorative motion must not conceal or imitate authoritative telegraphs.
- Animation must not imply extra range, invulnerability, speed, or collision size.
- Reduced-effects settings must preserve equivalent gameplay information.

### Fairness and accessibility gates

- No through-wall, through-foliage, or distance-based information advantage from the model.
- No cosmetic variant may change apparent reach, hitbox, movement speed, collision, or telegraph timing.
- Threat and survivor remain distinguishable in grayscale and at mobile scale.
- Important state information must not depend on color or audio alone.
- Do not use excessive flashing, rapid high-contrast pulses, or gore.

### Acceptance checklist

- [ ] Recognizable from silhouette alone at thumbnail, phone, normal gameplay, and spectator distances.
- [ ] Correct role identification in grayscale and low-brightness review.
- [ ] Idle, anticipation, active, and recovery poses are visually distinct when mapped to approved states.
- [ ] No misleading objective, hazard, or interaction cues.
- [ ] No visual concealment of the creature's own telegraphs or nearby players.
- [ ] Mobile/lower-end geometry and material budgets documented before production.
- [ ] Originality and asset provenance recorded.
- [ ] Owner review completed before any implementation.

---

## CHR-SV-001 — Survivor Identity Model Family

**Type:** Player-character model foundation and visual variant family  
**Priority:** P0  
**Source direction:** historical AFTERLIFE Art Direction Bible v1.0 (reference only; current Ruined Season approval is not established), memorable-character pillar; V-10 silhouette-first survivor identity; V-22 cosmetic material language.

### Design goal

Give survivors a recognizable human identity without making them visually interchangeable or introducing gameplay advantages. Build a coherent family of original characters using readable clothing silhouettes, restrained accessories, and a consistent material language.

### Shared character foundation

- Use a consistent character scale and rig compatibility across the family.
- Keep the head, torso, arms, legs, hands, and feet readable at normal gameplay distance.
- Ensure clothing layers do not obscure animation, interaction poses, or hit-confirm feedback.
- Keep the base silhouette readable without accessories.
- Use weathered cloth, practical outerwear, muted utility materials, and restrained personal details.
- Avoid excessive dangling geometry, tiny high-frequency detail, and materials that create visual noise in dark scenes.

### Proposed identity variation

Create a small first-pass set of distinct silhouette directions for owner review. These are visual explorations, not named or approved characters:

1. **Field-ready:** compact practical outerwear and a clear shoulder/torso profile.
2. **Weather-worn:** layered rain protection with a distinct hood or collar outline.
3. **Light-travel:** simpler, less bulky clothing profile with restrained carried details.
4. **Utility-focused:** practical workwear shapes with a distinct waist and sleeve profile.

Do not assign gameplay classes, stats, speed, health, stealth, inventory capacity, or abilities to these visual directions.

### Model and clothing construction brief

- Shared compatible body foundation.
- Interchangeable clothing groups with clean attachment boundaries.
- Headwear and small accessories as optional, removable pieces.
- Consistent material response across clothing variants.
- Simplified LOD and mobile fallback for each silhouette.
- Neutral standing, walking, running, interaction, and downed/rescue pose checks, aligned only to existing animation/state contracts.

### Identity and fairness rules

- Character appearance must not imply a different role, team, threat state, health state, or gameplay capability.
- No clothing, color, accessory, or material may hide a player more effectively than another approved appearance.
- Keep critical body regions and movement readable against both map palettes.
- Avoid bright accent placement that could be mistaken for an objective, exit, hazard, or teammate marker.
- Cosmetic variants must preserve identical rig behavior, collision, hitboxes, and gameplay information.

### Acceptance checklist

- [ ] Each proposed silhouette is distinguishable without color.
- [ ] Survivor recognition remains consistent in Forgotten Valley and Hollow Forest.
- [ ] Clothing does not obscure hands, interaction poses, or state readability.
- [ ] No appearance creates a concealment or recognition advantage.
- [ ] All variants share compatible scale, rig, and animation assumptions.
- [ ] Mobile/lower-end geometry, material, and accessory budgets documented.
- [ ] Accessibility and contrast review completed.
- [ ] Owner review completed before any implementation.

---

## Shared technical-art gates

1. Confirm exact rig, scale, animation, collision, and asset ownership contracts before production.
2. Preserve gameplay authority: a visual model never defines ability outcomes, hitboxes, interaction validity, or player state.
3. Use original designs and document asset provenance; do not imitate copyrighted characters or proprietary artwork.
4. Keep geometry, materials, textures, accessory count, and animation complexity within mobile-first budgets.
5. Provide distance/streaming variants that preserve recognition and do not remove critical information.
6. Review both maps, all relevant lighting states, grayscale, low brightness, and reduced-effects settings.
7. Keep cosmetic variation separate from gameplay function.
8. Record review status honestly. A written brief is not a completed model or an approval.

## Status ledger

| Model ID | Brief written | 3D mesh created | Rigged | Imported to Roblox | Tested | Owner approval |
|---|---:|---:|---:|---:|---:|---:|
| CHR-HF-001 Warden | Yes | No | No | No | No | Pending |
| CHR-SV-001 Survivor family | Yes | No | No | No | No | Pending |

## Next model candidates

These remain in the research queue and are not included in this batch:

- Forgotten Valley flood-control landmark model family, coordinated with ENV-FV-001.
- Hollow Forest research-outpost model family, coordinated with ENV-HF-001.
- Shelter module and repair-state model family, subject to ShelterService and catalog alignment.
- Objective prop model family, subject to ObjectiveService and map-manifest alignment.

## Related vault sources

- [[03 - Architecture/Untitled 1]] — historical AFTERLIFE Art Direction Bible v1.0 (reference only; current Ruined Season approval is not established).
- [[Products/Ruined Season Visual and Audio Product Specifications]] — V-02 and V-03 role/threat readability requirements.
- [[Research/2026-12-26 Ruined Season Visual and Audio Top-Candidate Curation]] — V-04, V-10, V-22 and shared visual constraints.
- [[Products/Generated Asset Packs/2026-12-26 Ruined Season Asset Generation Batch 003]] — existing environment, VFX, UI, and audio briefs.
- [[Architecture/Design Reconciliation and Owner Decisions]] — owner-only decisions and design boundaries.
