# RUINED SEASON — Threat Cosmetic Revision Design Brief (25 Concepts)

**Document ID:** RS-SHOP-THRT-REV-001  
**Date:** 2026-12-27  
**Status:** Owner-selected KEEP concepts; detailed design proposals for review  
**Branch:** `production/ruined-season-shop-catalog-expansion`  
**Selection authority:** Owner KEEP decisions for RS-THRT-001–025  
**Governing art authority:** Ruined Season Art Direction Bible v1.0 (OD-061)  
**Project mapping:** Ruined Season Material Palette and Damage-State Mapping  
**Scope:** Five candidates for each canonical V1 Threat  
**Commerce:** Disabled. No final assets, prices, Product IDs, grants or live catalog entries are approved.

## 1. Purpose and decision semantics

The owner selected KEEP for all 25 candidates. KEEP means retain the concept for detailed design and final-shop curation. It does not constitute approval of a final visual, production asset, sale, price, platform Product ID, grant definition or acquisition route.

This brief converts the selected concepts into production-oriented visual directions. Each is a proposal to be reviewed against the established Threat identity. A designer may refine execution but must not change gameplay, silhouette semantics, telegraphs, counterplay or the five-map roster.

## 2. Non-negotiable project constraints

- The V1 roster remains exactly: Warden / The Hollow Forest; Bellman / Rookery Fairgrounds; Breaker / Ashglass Foundry; Tempest / The Forgotten Valley; Wildfire / Cinderline Ridge.
- Warden, Bellman and Breaker are embodied, human-controlled hunter characters. Tempest and Wildfire are player-controlled environmental Threat systems; never create humanoid skins, monsters, avatars or melee creatures for them.
- Cosmetic changes are visual-only. They cannot change hitboxes, collision, apparent reach, movement, turn limits, detection, visibility, stealth, attack timing, cooldown, warning windows, hazard boundaries, damage, route availability, objective interaction or counterplay.
- Do not change the semantic meaning, timing or discoverability of any critical cue. Critical audio cues need visual/caption equivalents; critical visual cues must survive reduced-effects and low-graphics settings.
- Never let a cosmetic effect resemble an active trap, lure, objective, pickup, hazard boundary, safe zone or ability tell.
- Keep authored Roblox proportions and geometry readable at actual gameplay camera distance. Preserve actor/route/objective separation in grayscale and on mobile.
- Use original or properly licensed assets only. Record provenance, source files, licenses and lifecycle metadata.
- No numeric mesh, texture, memory, draw-call, particle or bone budgets may be invented. Profile target devices and record measured budgets.
- No monetization implementation in this phase. Keep `CommerceEnabled=false` and MonetizationCatalog empty.

## 3. Shared visual and technical acceptance

For Warden, Bellman and Breaker, produce front, rear, side and three-quarter views; neutral and grayscale silhouettes; material swatches; close-ups; base-versus-cosmetic comparisons; actual rig previews; attachment and deformation checks; idle, locomotion, turn, ability anticipation, active and recovery pose comparisons; map-lighting previews; mobile/low-graphics previews; and an asset manifest.

For Tempest and Wildfire, produce base-versus-variant environmental comparisons across forecast/warning/active/recovery states; day/night or relevant map lighting; hazard edge and direction tests; objective/route/landmark visibility; mobile/reduced-effects previews; and a state-parity evidence sheet. All environmental layers must remain driven by the same authoritative gameplay state and geometry as the base presentation.

## 4. Candidate revision directions

### Warden — The Hollow Forest
Warden identity: patient, physical trace-reading hunter. Damp charcoal, weathered bark-brown, muted moss/lichen and cool stone-grey; tall narrow outline, compact center of mass, long deliberate reach, readable head/neck, hands and forearms. No zombie/werewolf/antlered-spirit shorthand, foliage camouflage, permanent glow or supernatural wallhack language.

#### RS-THRT-001 — Rainworn Pursuer
**Design intent:** A rain-darkened field-worn surface variant that intensifies the Hollow Forest's wet material language without making the Warden disappear into it.  
**Execution:** Damp charcoal outer surfaces; bark-brown seams; subtle water-darkened fabric and restrained cool wet-stone highlights. Keep wetness broad and low-frequency, not a noisy droplet pattern. Separate head, torso, hands and legs in grayscale.  
**Must preserve:** Base head/neck profile, arm length, attack-leading hand visibility, foot silhouette and all trace-read/pounce poses.  
**Reject:** Reflective eye beacon, dripping trail, rain particle aura, high-gloss camouflage or any effect that reveals/obscures position.

#### RS-THRT-002 — Bark and Iron
**Design intent:** A restrained material contrast between damp organic surfaces and weathered research-site hardware.  
**Execution:** Bark-brown fabric/surface panels with sparse dull oxidized-iron fasteners and small plate accents placed only on existing geometry. Use controlled roughness variation; no added branches.  
**Must preserve:** Existing narrow silhouette, joint articulation, hand separation and attack-lane read.  
**Reject:** Antlers, roots, protruding spikes, armor growth, extra mass, trap-like dangling objects or forest-pattern camouflage.

#### RS-THRT-003 — Research Perimeter Remnant
**Design intent:** A subtle remnant of abandoned forest research infrastructure, not a uniformed human role.  
**Execution:** Faded facility-grey panel, one or two worn utility fabric tabs, muted faded coating and generic non-readable markings. Keep details flush to the existing costume surface.  
**Must preserve:** Warden's non-human/otherworldly physical identity and distinctive head/shoulder read.  
**Reject:** Logos, legible text, ID badges, functional-looking equipment, straps crossing hands, trap silhouettes or a recognizable security/ranger uniform.

#### RS-THRT-004 — Winter Trace
**Design intent:** A cold-weather surface treatment that remains visible against snow, mist and pale forest lighting.  
**Execution:** Frost-dulled charcoal, desaturated bark, restrained pale-grey edge wear and localized cold staining. Maintain dark-value separation on head, hands and limbs.  
**Must preserve:** All base silhouette and attack tells in grayscale and at distance.  
**Reject:** Whiteout camouflage, snow particle trails, icy footprints, opaque frost buildup, altered visibility or implied freezing gameplay.

#### RS-THRT-005 — Hollow Watcher
**Design intent:** A minimal, unsettling dark treatment with a single controlled facial focal point.  
**Execution:** Deep charcoal and moss-grey surface accents; one small non-emissive facial detail integrated into the existing face plane. Keep the face readable without a bright light source.  
**Must preserve:** Base facial plane, facing, body proportions and listening/attack pose grammar.  
**Reject:** Permanent glow, supernatural aura, antlers, spectral transparency, multiple eye lights or any visual that implies exact tracking.

### Bellman — Rookery Fairgrounds
Bellman identity: deliberate physical misdirector using bounded sound and mirror lures. Faded charcoal, aged canvas, weathered dark metal, restrained antique brass and desaturated midway remnants. One signature tolling prop; composed stillness. No clown, jester or ringmaster caricature.

#### RS-THRT-006 — Tarnished Midway Host
**Design intent:** A worn formal-coat interpretation tied to a shuttered midway.  
**Execution:** Faded charcoal tailoring, aged canvas lining, muted fairground paint remnants and restrained antique-brass fasteners. Keep the coat close to the existing body silhouette.  
**Must preserve:** Upright narrow stance, clear head/arm separation and single tolling prop profile.  
**Reject:** Clown striping, ruffles, oversized collars, tails that trail into scenery or multiple competing carnival motifs.

#### RS-THRT-007 — Glasshouse Formal
**Design intent:** A dark tailored finish that remains distinct in the mirror pavilion.  
**Execution:** Matte charcoal fabric with controlled glass-grey panel accents and dull metal trim. Avoid mirror-like reflectivity; use roughness to prevent real-time reflection noise.  
**Must preserve:** Real Bellman visibility and clear separation from mirror surfaces and Survivor silhouettes.  
**Reject:** Mirror-body reflections, fake Survivor silhouettes, reflective camouflage, distorted body outline or false/ambiguous lure signals.

#### RS-THRT-008 — Last Performance
**Design intent:** A repaired costume-history variant with subdued theatrical wear, not a clown costume.  
**Execution:** Weathered formal fabric, muted burgundy remnants, aged cream stitch accents and visible repairs. Keep all trim short and fixed to the body.  
**Must preserve:** Measured movement, original face treatment and tolling prop read.  
**Reject:** Jester motifs, face-paint shorthand, broad red/white stripes, ribbons, dangling fabric or exaggerated stage costume proportions.

#### RS-THRT-009 — Brass Tollkeeper
**Design intent:** A material-focused treatment centered on the single signature tolling instrument.  
**Execution:** Dull antique-brass and dark-metal prop finish, subtle wear at contact points, paired with restrained charcoal costume materials. Prop should remain legible without glowing.  
**Must preserve:** The exact approved prop count, shape envelope, activation pose, sound timing and active/inactive state semantics.  
**Reject:** Extra bells, duplicate lure-like props, altered sound, emissive pulse, fake active-state prop or increased apparent reach.

#### RS-THRT-010 — Weathered Ticketmaster
**Design intent:** A practical midway-era tailoring variant with paper and ticketing references confined to fabric detail.  
**Execution:** Weathered charcoal, paper-beige lining, small generic ticket-stub stitch motif and aged fasteners. No loose paper elements.  
**Must preserve:** Clean hands, prop attachment and body outline against ticket booths and signage.  
**Reject:** Readable text, ticket props, fake credentials, lanyards that resemble UI markers or accessories that imitate active lure sources.

### Breaker — Ashglass Foundry
Breaker identity: heavy physical hunter whose threat comes from commitment, impact and spatial pressure. Soot charcoal, dark iron, heat-worn steel, concrete grey, ash and restrained oxidation; limited bounded amber. Human-readable anatomy; not a walking furnace or robot.

#### RS-THRT-011 — Ash-Caked Foundryman
**Design intent:** A matte soot/ash surface pass that reinforces foundry history without suggesting damage or stealth.  
**Execution:** Soot-charcoal and ash-grey deposits in broad low-frequency regions on existing shoulder, forearm and lower-torso surfaces. Keep material boundaries simple and controlled.  
**Must preserve:** Broad upper silhouette, visible hands, head above shoulder mass and braced/load/recovery pose distinction.  
**Reject:** Smoke clouds, full-body particles, damage-state implication, black-on-black camouflage or altered apparent body mass.

#### RS-THRT-012 — Oxide Platework
**Design intent:** A weathered industrial reinforcement finish, not additional armor.  
**Execution:** Dull iron, brown-red oxidation and concrete-grey fabric applied to existing plates and panels. Use shallow surface wear and restrained edge variation.  
**Must preserve:** Joint movement, forearm/hand visibility, attack axis and current collision proxy.  
**Reject:** Added plates, spikes, protrusions, thickness, chains, pipes or changes to apparent reach.

#### RS-THRT-013 — Furnace Shift Relic
**Design intent:** Heat-aged industrial material accents with no active furnace fantasy.  
**Execution:** Dark iron, heat-aged ceramic-like surface inserts and tiny bounded amber accents on existing seams only where they cannot be mistaken for an ability state.  
**Must preserve:** Clear separation from furnace interiors, smoke and active attack tells.  
**Reject:** Full-body glow, flame, sparks, hot weapon, furnace core, broad emissive surfaces or a glowing cooldown/vulnerability signal.

#### RS-THRT-014 — Concrete and Rebar
**Design intent:** Foundry/construction surface language expressed as shallow material treatment.  
**Execution:** Concrete-grey panels, restrained crack texture and small weathered reinforcement motifs painted or embossed on existing surfaces. Keep texture scale broad enough to read cleanly.  
**Must preserve:** Body articulation, readable anatomy and original collision/hitbox boundaries.  
**Reject:** Literal rebar spikes, attached debris, broken concrete chunks, protruding geometry or extra silhouette mass.

#### RS-THRT-015 — Tempered Iron
**Design intent:** A controlled dark-iron presentation with a cleaner, more deliberate industrial finish.  
**Execution:** Dark iron, subtle heat discoloration, restrained steel highlights and soot-dark fabric separation. Use no new geometry.  
**Must preserve:** Base defensive-state communication and braced/attack/recovery timing.  
**Reject:** Glowing armor, hidden invulnerability cue, altered defensive timing, reflective camouflage or damage-state confusion.

### Tempest — The Forgotten Valley (environmental presentation only)
Tempest identity: storm fronts, flooding, electrical interruption and structural pressure. Storm grey, muted teal, weathered green, wet stone and restrained shelter warmth. The environment is the Threat. Every variant remains a presentation layer over authoritative hazard state, region, timing, water depth/current, grid and structural state.

#### RS-THRT-016 — Slatewater Front
**Design intent:** A slate-toned storm-front and water presentation that reinforces broad valley pressure.  
**Execution:** Layered storm-slate clouds, muted teal water, cool wet-stone highlights and broad waterline staining. Keep shorelines, depth changes and current boundaries legible.  
**Must preserve:** Exact base hazard bounds, warning/active/recovery phases, passability, water depth and current vectors.  
**Reject:** Dark water that hides depth, false safe-looking surfaces, changed flow or decorative storm layers outside the authoritative region.

#### RS-THRT-017 — Grid-Failure Night
**Design intent:** A localized night presentation for utility interruption that preserves navigation truth.  
**Execution:** Storm-grey silhouettes, restrained emergency practicals and bounded light loss only in the already-authorized affected grid region. Keep objective, route and shelter markers readable.  
**Must preserve:** Grid interruption region/state and all essential navigation and objective affordances.  
**Reject:** Global blackout, strobing, flashing emergency lights, fake powered-off objective states or reliance on ambient light to communicate availability.

#### RS-THRT-018 — Valley Cloud Shelf
**Design intent:** A distinctive, layered cloud shelf with coherent directional rain.  
**Execution:** Broad shelf structure, layered cloud values and directional precipitation aligned to the existing wind vector. Retain valley ridgelines and civic landmarks as depth references.  
**Must preserve:** Wind direction, forecast region, hazard timing and all route visibility requirements.  
**Reject:** Permanent tornado, face/creature shapes, lightning monster, map-erasing cloud cover or wind direction that contradicts the gameplay vector.

#### RS-THRT-019 — Silt and Surge
**Design intent:** A sediment-rich flood presentation with clear flow and depth communication.  
**Execution:** River-grey and muted teal water, restrained suspended silt near surfaces and visible flow-edge grammar. Use transparency/opacity conservatively.  
**Must preserve:** Authoritative waterline, depth, collision, current and passable routes.  
**Reject:** Opaque flood sheets, misleading waterline, visual-only route closure, hidden hazards or silt that conceals objective props.

#### RS-THRT-020 — Cold Rain Warning
**Design intent:** A cold-front weather presentation with a legible forecast-to-impact progression.  
**Execution:** Pale storm-grey rain curtains, cool cloud layers and restrained surface sheen. Keep affected-region edges and safe routes visually separable.  
**Must preserve:** Base warning window, affected-region boundary, hazard progression and recovery state.  
**Reject:** Snowstorm substitution, implied freezing mechanics, excessive particle density or warning graphics that cover Survivors and objectives.

### Wildfire — Cinderline Ridge (environmental presentation only)
Wildfire identity: wind shifts, bounded fuel region, warned ignition, directional smoke, fireline pressure and authored firebreak/evacuation routes. Dry earth, ash, charred timber, restrained ember amber. The environment is the Threat; never create a humanoid fire creature.

#### RS-THRT-021 — Cinderwind Front
**Design intent:** A directional fire-weather front that makes wind and fuel pressure legible.  
**Execution:** Dry amber wind accents, coherent grass movement and sparse bounded ember drift. Use a consistent direction across foliage, smoke and particles.  
**Must preserve:** Wind vector, ignition warning patches, fireline perimeter and firebreak geometry.  
**Reject:** Ambient ember storm that imitates ignition, contradictory wind cues or any changed fuel eligibility.

#### RS-THRT-022 — Charline Aftermath
**Design intent:** A post-burn surface presentation for surfaces already marked as burned by authoritative state.  
**Execution:** Charcoal timber, ash-grey soil, muted oxidized metal and broad restrained soot transitions. Make the burned state distinct from active flame and from safe-route markings.  
**Must preserve:** Burned-region state, collision, fuel eligibility and route safety semantics.  
**Reject:** Charred ground that falsely indicates safety/danger, invisible hazard, changed fuel behavior or a visual-only safe zone.

#### RS-THRT-023 — Emberfall Evening
**Design intent:** A dusk presentation with restrained ember fall and distinct warning grammar.  
**Execution:** Dusk sky values, limited amber practical light and low-density ember fall confined to approved visual regions. Keep ordinary warm lights distinct from ignition warnings.  
**Must preserve:** Ignition warning timing, hazard region and flame onset semantics.  
**Reject:** Strobing, excessive bloom, firefly-like false indicators or surprise ignition without the base warning.

#### RS-THRT-024 — Smoke Shelf
**Design intent:** A layered directional smoke front that reinforces the ridge's large-scale weather without erasing navigation.  
**Execution:** Layered smoke density bands, coherent drift and persistent landmarks visible through or above the layer. Maintain explicit fireline boundary cues.  
**Must preserve:** Smoke boundary, wind vector, objective prompts, extraction markers, route visibility and fire perimeter.  
**Reject:** Map-wide opaque smoke, screen-covering overlays, hidden fireline edges or smoke that falsely conceals safe exits.

#### RS-THRT-025 — Dry Ridge Season
**Design intent:** A dry-season material palette that distinguishes environmental seasonality from live ignition state.  
**Execution:** Sun-dulled grass, ochre soil, weathered timber and restrained ash values. Preserve firebreak contrast and landmark value hierarchy.  
**Must preserve:** Server-authoritative fuel eligibility, ignition rules, fire spread and evacuation routes.  
**Reject:** Visual implication that every dry surface is flammable, ambiguous firebreaks or palette-only hazard communication.

## 5. Owner review and production gates

- [x] Owner selected KEEP for all 25 concepts for detailed design/final-shop curation.
- [ ] Owner approves individual revised visual sheets.
- [ ] Character cosmetics pass rig, silhouette, animation and attachment review.
- [ ] Environmental presentations pass authoritative-state parity and route/hazard readability review.
- [ ] All five map lighting contexts and supported device tiers are checked.
- [ ] Provenance, license, source files and lifecycle metadata are recorded.
- [ ] Final production acceptance is separately recorded.
- [ ] Sale approval, pricing, Product IDs, grants and acquisition routes are separately approved.

**Status:** 25 concepts retained; 25 design directions specified; 0 final assets accepted; 0 approved for sale.  
**Boundary:** This is a written design brief. It does not create meshes, textures, VFX, Roblox instances, runtime scripts or catalog entries.
