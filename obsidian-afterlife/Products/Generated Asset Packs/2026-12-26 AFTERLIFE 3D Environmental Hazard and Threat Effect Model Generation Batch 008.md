# AFTERLIFE — 3D Environmental Hazard and Threat-Effect Model Generation Batch 008

**Date:** 26 December 2026  
**Status:** Design-only model and presentation specifications; not sculpted, animated, imported, tested, approved or published.  
**Destination:** Obsidian vault → Products / Generated Asset Packs  
**Selection basis:** Approved Art Direction Bible; Map Manifest and Objective Graph Design; ThreatService catalog proposals; DisasterController/Warden ability candidates; visual top-candidate curation; model batches 003–007.  
**Execution boundary:** Vault documentation only. No Roblox Studio execution, source implementation, tests, playtests, asset uploads or deployment.

## 1. Selection rationale

The earlier model batches cover the Warden/survivor foundations, map landmarks, shelters/objective props, and resource/crafting/equipment families. The next high-value gap is the **physical language of hazards and threat effects**: survivors need to read where environmental danger is forming, what kind of event is active, and which objects are merely dressing. The threat player needs effects that communicate ability identity without changing the authoritative gameplay envelope.

This batch elaborates existing candidate systems only. It adds no new abilities, objectives, damage rules, hazard dimensions, durations, safe zones, or extraction fiction. All candidate effect geometry must be driven by approved server-owned state in a future implementation.

## 2. Shared construction and fairness contract

- Separate visual geometry, collision, hazard volumes and authoritative state. A model or particle system never decides whether a player is hit, slowed, trapped, protected or eligible to interact.
- Every active hazard requires a stable gameplay boundary supplied by the approved map/effect system. Decorative water, dust, roots, debris and light cannot substitute for that boundary.
- The visible warning must match the actual affected region and authoritative lifecycle: warning/telegraph, active, resolved/receding, recovery.
- No effect may hide players, the Warden's attack pose, interaction prompts, objective state, exits or safe counterplay.
- Provide low-effects and mobile variants that preserve equivalent gameplay information. No critical meaning depends on color, particles, stereo or high brightness.
- Use restrained local effects, bounded emitters and short-lived debris. Avoid full-screen blur, camera shake, flashing and unbounded physics.
- Keep cosmetic presentation separate from competitive information. Do not sell or vary hazard clarity, attack tells, counterplay or player visibility.
- No final scale, dimensions, ranges, timing, damage, collision, resource cost, cooldown or asset ID is invented here.

## 3. Asset register

| ID | Model/effect family | Map/system | Priority | Deliverable |
|---|---|---|---:|---|
| HAZ-FV-001 | Flood boundary and high-ground marker kit | Forgotten Valley / Flash Flood | P0 | Static marker and water-surface presentation family |
| HAZ-FV-002 | Blackout infrastructure state kit | Forgotten Valley / Grid Blackout | P0 | Power-state prop and lighting-state family |
| HAZ-FV-003 | Structural shock and debris punctuation kit | Forgotten Valley / Structural Shock | P1 | Reusable static damage/debris shells and brief local effect |
| HAZ-FV-004 | Pressure-front atmosphere anchor kit | Forgotten Valley / Pressure Front | P1 | Distant cloud/wind/loose-prop presentation family |
| THR-HF-001 | Root Snare placement and discovery model | Hollow Forest / Warden | P0 | Original trap silhouette and state presentation |
| THR-HF-002 | Warden sensory ability cue geometry | Hollow Forest / Scent Trace and Echo Howl | P1 | Directional, non-positional sensory cue family |
| THR-HF-003 | Shadow Step transition punctuation | Hollow Forest / Warden | P1 | Pre/post transition local effect family |
| SHARED-HAZ-001 | Hazard phase state glyph and marker kit | Both maps | P0 | Shape-coded state/edge family coordinated with HUD |

---

## 4. HAZ-FV-001 — Flood Boundary and High-Ground Marker Kit

**Purpose:** Visually distinguish rising/active water danger from historical flood dressing while preserving clear route counterplay.

### Components
- Reusable high-ground route marker post with a broad, simple silhouette.
- Non-emissive reflective plate option for poor-light scenes.
- Water-surface edge treatment that can be aligned to an approved hazard boundary.
- Flow-direction surface streaks kept inside the active hazard region.
- Sandbag/barrier dressing variants that remain visually distinct from collectible resource bundles.
- Recede/settle surface state that removes active motion without erasing historical floodline decals.

### State presentation
- **Warning:** restrained directional surface disturbance and clearly paired marker state.
- **Active:** bounded surface motion within the authoritative region; visible edge remains consistent with the server-defined boundary.
- **Receding:** surface motion eases and active marker resolves.
- **Historical residue:** static waterline/debris storytelling with no active hazard animation or warning glyph.

### Constraints
- The live boundary must not be inferred from a waterline stain, puddle, foam edge or decorative debris.
- High-ground markers point only to map-approved routes and cannot invent a safe route.
- Flow direction cannot falsely imply current or player movement.
- Reduced-effects mode retains a clear boundary/state marker and equivalent text/icon cue.

### Acceptance gates
- Warning, active and historical states distinguishable in grayscale.
- Hazard edge and safe route remain visible on a small display and low graphics.
- No water effect covers survivor/Warden silhouettes or interaction prompts.
- Visual boundary matches the eventual approved server hazard region exactly.

---

## 5. HAZ-FV-002 — Blackout Infrastructure State Kit

**Purpose:** Give power loss and restoration a consistent physical read without making every dark prop appear interactable.

### Components
- Static utility cabinet family with closed, damaged and service-panel variants.
- Nonfunctional transformer silhouette and cable conduit modules.
- Emergency fixture family with off/on/backup-light presentation.
- Small circuit status plate with shape + text support.
- Cable junction and wall-mount power box dressing.
- Optional distant grid-light cluster for broad regional mood only.

### State presentation
- **Normal:** steady practical light and quiet infrastructure.
- **Warning:** brief, restrained fixture instability only if it is an approved warning event.
- **Blackout active:** affected fixtures switch to the approved dark/backup state; no rapid flicker.
- **Recovery:** stable restoration transition after authoritative power state changes.

### Constraints
- Do not animate all map lights in a way that reveals hidden exact survivor positions or an unapproved hazard boundary.
- No repeated strobing, rapid flashes or bright electrical arcs.
- A decorative light turning on/off does not prove an objective has completed.
- Emergency backup fixtures must not imply invulnerability or a safe-zone boundary.

### Acceptance gates
- Power state readable by icon/shape and text as well as lighting.
- No color-only distinction; no rapid flashing.
- The same state is understandable when effects are reduced.
- Lighting transitions do not conceal actors or objective markers.

---

## 6. HAZ-FV-003 — Structural Shock and Debris Punctuation Kit

**Purpose:** Give the candidate `FV_STRUCTURAL_SHOCK` a localized, readable environmental identity.

### Components
- Static pre-damaged wall, beam and facade modules.
- Non-colliding decorative crack/debris overlays separated from approved collision geometry.
- Compact dust puff and a few bounded fragments for the event's local punctuation.
- Reusable fallen-plaster, timber and masonry debris clusters.
- A clear danger-area marker only if the final ability contract requires one.

### Lifecycle presentation
- **Warning:** subtle authored stress response on eligible props; no random physics collapse.
- **Active:** one brief localized event response, aligned to the actual affected region.
- **Resolved:** dust settles and the environment returns to a stable state.
- **Aftermath:** persistent static damage dressing only where the approved map state supports it.

### Constraints
- Do not make decorative debris block, damage, push or trap players.
- No physics-heavy chain reaction or unpredictable collision.
- Never hide the actual route, objective prompt, player silhouette or next threat tell.
- Do not depict a permanent map collapse unless a versioned map-state design explicitly approves it.

### Acceptance gates
- Event is localized and short-lived.
- Collision and traversal remain unchanged unless separately authorized.
- No visual suggests a hit or damage event that the server did not commit.
- Low-effects mode preserves the event's essential state through stable shape/text indicators.

---

## 7. HAZ-FV-004 — Pressure-Front Atmosphere Anchor Kit

**Purpose:** Give `FV_PRESSURE_FRONT` a recognizable distant signature without using atmosphere to conceal the playable space.

### Components
- Distant cloud-bank silhouette layers with broad, low-frequency shapes.
- Horizon dust/rain veil that remains behind the playable midground.
- Sparse loose-prop response set (hanging sign, cable, lightweight cloth) for authored event response.
- Directional wind material treatment for foliage and rain streaks.
- A non-color-only warning motif coordinated with the hazard state glyph family.

### Constraints
- Keep the horizon anchor distant and avoid full-screen overlays.
- Wind response is cosmetic unless a separate gameplay contract defines force.
- Do not reduce visibility, traction or movement through visual effect alone.
- Avoid constant screen-edge movement, high particle density and rapid motion.

### Acceptance gates
- Approaching/active/receding phases are distinguishable without hue.
- Foreground actors and routes remain readable.
- Low-graphics mode keeps the phase cue without dense clouds or particles.
- Atmosphere intensity never exceeds the approved gameplay visibility envelope.

---

## 8. THR-HF-001 — Root Snare Placement and Discovery Model

**Purpose:** Give the existing candidate `HF_ROOT_SNARE` a distinct, discoverable visual language and clear survivor counterplay.

### Model family
- Compact ground-hugging root cluster with an identifiable central anchor.
- Small surrounding leaf/soil disturbance that remains within the actual trap footprint.
- A distinct armed/disarmed presentation using shape and posture, not color alone.
- A safe-distance discovery detail visible from normal traversal camera height.
- Simplified low-graphics version with the same footprint and state silhouette.

### State presentation
- **Unplaced:** no world model.
- **Placed/arming:** restrained construction pose, only if the approved ability lifecycle includes this state.
- **Armed:** clear root tension/shape read within the true trap footprint.
- **Triggered:** one brief, localized release motion; no autonomous chase behavior.
- **Disarmed/expired:** relaxed root silhouette and resolved state marker.

### Fairness constraints
- The model footprint must match the authoritative trap region; no decorative tendril extends the apparent range.
- Trap placement exclusions for spawn, extraction and protected objective volumes remain server-owned.
- Discovery and disarm cues cannot require color vision, headphones, paid items or voice chat.
- No root geometry may hide the Warden's silhouette or imitate ordinary traversable roots.

### Acceptance gates
- Armed vs ordinary foliage is distinguishable at intended discovery distance.
- Trap boundary and counterplay are legible on mobile/low graphics.
- Model does not change hitbox, trigger range, slow/stun duration or damage.
- Cosmetic variants preserve identical visibility and discovery information.

---

## 9. THR-HF-002 — Warden Sensory Ability Cue Geometry

**Purpose:** Give `HF_SCENT_TRACE` and `HF_ECHO_HOWL` an original, fair, broad-sector presentation that never becomes a hidden-player locator.

### Components
- Short-lived ground-level directional ripple motif for scent-trace activation.
- A broad, low-detail environmental response (nearby leaves/grass shift) rather than a target-specific beacon.
- A separate outward pulse motif for Echo Howl, with a clear source point and bounded visual life.
- Shape-coded broad-sector indicator only if the approved survivor UI contract calls for one.
- Reduced-effects static icon/text equivalent.

### Constraints
- Never place a cue on a survivor's exact body, nameplate, silhouette or precise world position.
- No through-wall marker, persistent trail, exact distance readout or target lock.
- Cue semantics must match the server's approved information granularity; if the ability returns only a broad sector, the visual cannot imply exact direction or distance.
- No strobing rings, repeated screen pulses or forced camera movement.

### Acceptance gates
- Players cannot reasonably interpret the cue as a precise live location marker.
- Broad-sector information remains consistent across camera/device settings.
- Low-effects and muted-audio play retain equivalent information.
- No false cue appears after rejected, expired or duplicate ability requests.

---

## 10. THR-HF-003 — Shadow Step Transition Punctuation

**Purpose:** Give candidate `HF_SHADOW_STEP` a recognizable but bounded transition signature.

### Components
- Brief local distortion/leaf displacement at the origin.
- Matching arrival-side environmental punctuation.
- A distinct recovery settle that returns the Warden silhouette to normal readability.
- Low-effects fallback using a restrained shape/value shift rather than screen distortion.

### Constraints
- The effect cannot make the Warden invisible beyond the approved ability state.
- No attack may deal damage during the concealment window; existing threat contract requires concealment to end before attack damage and keeps attack wind-up readable.
- Do not imply teleport range, direction or timing beyond the approved ability parameters.
- No full-screen warp, camera shake or persistent afterimage.

### Acceptance gates
- Origin/arrival presentation does not expose hidden survivors or misrepresent the Warden's actual position.
- Warden remains identifiable at the end of the transition.
- Attack wind-up and recovery remain unobscured.
- Low-effects mode preserves event recognition without changing gameplay information.

---

## 11. SHARED-HAZ-001 — Hazard Phase State Glyph and Marker Kit

**Purpose:** Reuse one state grammar across both maps and connect world effects to HUD/caption/accessibility equivalents.

### Shape/state family
- **Forecast:** open directional bracket / horizon marker.
- **Warning:** expanding but non-flashing outline with explicit hazard label.
- **Active:** solid bounded symbol paired with the actual hazard edge/area marker.
- **Resolved:** closed, settled symbol with no active animation.
- **Unavailable/blocked:** static crossed/contained symbol only where the authoritative state supports that reason.

The exact icon artwork and localization labels remain a separate UI asset task. These are shape principles, not final glyph vectors.

### Cross-system contract
- Each cue references a stable event/cue ID and authoritative state revision.
- World effect, HUD label, caption and optional audio cue share the same event lifecycle.
- A rejected or stale event must not display an active effect.
- Visual and audio systems may not independently invent their own lifecycle.
- Essential state remains available when audio is muted and effects are reduced.

### Acceptance gates
- All states distinguishable in grayscale and at small screen sizes.
- Shape and label remain clear with localized text expansion.
- No false active hazard when the authoritative state is warning, resolved or rejected.
- One shared cue definition is used across world, HUD and caption.

---

## 12. Dependencies and deferred decisions

**Required before production**
- Approved versioned map manifests and hazard regions.
- Final ThreatService ability definitions, lifecycle events and information granularity.
- Authoritative MapHazardService/effect adapter design and ownership.
- Combat/effect routing and collision policy.
- HUD/caption cue IDs and accessibility equivalents.
- Mobile/low-end geometry, particle and lighting budgets.
- Rig/model scale, material, LOD and streaming conventions.

**Explicitly unresolved**
- Exact hazard footprint, warning duration, active duration, damage, force, cooldown, cost and range.
- Whether each visual state requires a physical model, decal, particle, light or HUD-only representation.
- Final Warden rig proportions and trap geometry.
- Final Roblox asset hierarchy, coordinates, IDs and collision groups.
- Which candidate abilities and hazards ship in V1.

## 13. Status ledger

| Family | Written brief | Production model/effect | Imported | Tested | Owner approval |
|---|---:|---:|---:|---:|---:|
| HAZ-FV-001 Flood boundary | Yes | No | No | No | Pending |
| HAZ-FV-002 Blackout kit | Yes | No | No | No | Pending |
| HAZ-FV-003 Structural shock | Yes | No | No | No | Pending |
| HAZ-FV-004 Pressure front | Yes | No | No | No | Pending |
| THR-HF-001 Root Snare | Yes | No | No | No | Pending |
| THR-HF-002 Sensory cue geometry | Yes | No | No | No | Pending |
| THR-HF-003 Shadow Step | Yes | No | No | No | Pending |
| SHARED-HAZ-001 State glyph principles | Yes | No | No | No | Pending |

**Written specifications: 8. Finished production assets: 0.**

## Related vault sources
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE Asset Generation Batch 003]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE Asset Generation Batch 004]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE 3D Shelter and Objective Prop Model Generation Batch 006]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE 3D Resource Crafting and Survivor Equipment Model Generation Batch 007]]
- [[Research/2026-12-26 AFTERLIFE Visual and Audio Top-Candidate Curation]]
- [[API Contracts/ThreatService - API Contract]]
- [[Architecture/Map Manifest and Objective Graph Design]]
- [[03 - Architecture/Untitled 1]]
