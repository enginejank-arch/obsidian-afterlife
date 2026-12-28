# RUINED SEASON — Shop Extension Concepts: Nine Proposed Items

**Document ID:** RS-SHOP-EXT-009  
**Status:** Creative proposals only — not owner-selected, not production-approved, not sale-approved.  
**Authority:** Ruined Season Art Direction Bible, existing 105-candidate selection pools, five-map/five-Threat roster and item implementation bible.

These nine concepts fill the owner's additional placeholder IDs. They do not alter the 105 previously selected concepts. Their IDs and proposed prices are recorded in the SKU crosswalk; exact live listing identity still requires Creator Hub verification.

## RS-SURV-031 — Signal-Bearer Jacket
**Role:** Survivor outfit; repeatable copy; match-reserved copy lost only on authoritative Survivor death.
**Visual design:** Compact storm-grey utility jacket with a muted teal diagonal chest panel, weathered cloth signal tab and dark straight-leg trousers. The signal tab is decorative fabric, not an active signal, beacon or team marker. Keep block-proportioned torso/arms and clear hand silhouette.
**Construction:** Jacket torso shell, shallow yoke/panel overlays, simple cuffs, texture-based stitching. No antenna, radio, battery, beacon, light, hanging cable or functional equipment.
**Materials/palette:** Washed storm-grey canvas, charcoal cotton, muted teal panel, dull oxidized fasteners.
**Roblox implementation:** Fit actual Survivor rig; use existing clothing/mesh pipeline; no custom body scale. Animation test idle/walk/run/crouch/jump/interact/hit. Preserve collision/hitboxes and all gameplay reads.
**Shop presentation:** Front three-quarter preview, back view, swatch, outfit name, one-copy/death-loss disclosure. Price recommendation 59 R$ for placeholder key 5.
**Acceptance:** Five-map grayscale and mobile read, rig fit, clipping, provenance, export manifest.

## RS-SURV-032 — Firebreak Crew Layer
**Role:** Survivor outfit; same death-loss and copy rules.
**Visual design:** Cinderline-inspired practical work jacket with a short charcoal outer shell, ash-grey reinforced lower panels and one restrained ember-orange stitch accent. No firefighter uniform, agency insignia, flame graphics or protective equipment.
**Construction:** Short jacket, shallow seam/panel overlays, integrated cuff and knee-panel texture. No helmet, hose, tank, axe, dangling straps or oversized boots.
**Materials/palette:** Matte charcoal canvas, ash-grey twill, restrained burnt-orange thread.
**Roblox implementation:** Actual Survivor rig and full animation deformation suite; no fire resistance, smoke concealment, hazard warning or visibility changes.
**Shop presentation:** Front/back preview and material close-up; explicit copy/death-loss disclosure. Price recommendation 59 R$ for key 6.
**Acceptance:** Five-map contrast including Cinderline Ridge; mobile and low-graphics; no hazard-cue confusion.

## RS-THRT-026 — Mosswater Reliquary (Warden)
**Role:** Character Threat presentation for Warden / The Hollow Forest. Repeatable match-reserved copy; death-loss only on authoritative Warden controller death.
**Visual design:** Deep wet-stone charcoal body treatment with restrained moss-grey seams and a few dull mineral/iron insets on existing surfaces. Keep Warden's patient, physical trace-reading identity; no roots, antlers, leaves, spectral effects or humanoid uniform.
**Construction:** Material/texture variant only; no geometry that changes narrow silhouette, head/neck profile, hand visibility or apparent reach. Preserve attack-leading hand and all base poses.
**Shop presentation:** Warden-specific preview, base-versus-variant material comparison, explicit death-loss disclosure. Price recommendation 89 R$ for key 7.
**Acceptance:** Five-map lighting, grayscale silhouette, attack tell equivalence, no glow/particles.

## RS-THRT-027 — The Closed Pavilion (Bellman)
**Role:** Character Threat presentation for Bellman / Rookery Fairgrounds.
**Visual design:** Faded charcoal formal finish with aged cream lining and a restrained tarnished-brass detail on the existing single tolling prop. Measured stillness, no clown/jester/ringmaster cues.
**Construction:** Texture/material pass on existing costume and prop. No extra bells, duplicate lure, ribbons, long coat tails or reflection tricks. Preserve prop count, shape, sound and activation semantics.
**Shop presentation:** Bellman-specific preview and prop close-up; death-loss disclosure. Price recommendation 99 R$ for key 8.
**Acceptance:** Mirror-pavilion readability, real-vs-false cue parity, no altered sound/timing/reach.

## RS-THRT-028 — Quenchline Iron (Breaker)
**Role:** Character Threat presentation for Breaker / Ashglass Foundry.
**Visual design:** Soot-dark iron with restrained heat-aged ceramic panel color and tiny non-emissive rust/amber accents. Grounded heavy physical hunter; never a robot or walking furnace.
**Construction:** Surface/material pass on existing geometry only. No extra armor thickness, spikes, pipes, chains, sparks, flames or emissive ability cues.
**Shop presentation:** Breaker front/side/three-quarter preview; base/variant state comparison; death-loss disclosure. Price recommendation 89 R$ for key 9.
**Acceptance:** Braced/attack/recovery pose readability, grayscale silhouette, unchanged collision and hitbox.

## RS-THRT-029 — Floodplain Static (Tempest)
**Role:** Environmental Threat presentation for Tempest / The Forgotten Valley; never a character skin.
**Visual design:** Layered slate cloud shelf, muted teal floodwater, cool wet-stone highlights and restrained localized utility practicals. Preserve high ground, shelter landmarks and evacuation route legibility.
**Construction:** Material/lighting/particle style preset applied to existing authoritative Tempest state layers. Do not add hazard geometry or new event types.
**Shop presentation:** Animated preview may show only a deterministic non-gameplay showcase; in-match presentation follows the same authoritative state. Clearly label environmental Threat presentation and death-loss rule.
**Price recommendation:** 79 R$ for key 11.
**Acceptance:** Forecast/warning/active/recovery parity; water depth/current/region/route unchanged; mobile/low-effects readability.

## RS-THRT-030 — Blackwind Afterglow (Wildfire)
**Role:** Environmental Threat presentation for Wildfire / Cinderline Ridge; never a character skin.
**Visual design:** Charcoal smoke shelf, muted ember horizon, dry earth and weathered timber with sparse bounded ember accents. Preserve wind direction, fuel regions, warned ignition, fire perimeter and firebreaks.
**Construction:** Material/lighting/VFX style preset over existing authoritative Wildfire state; no new fire spread logic, fuel, ignition or hazard bounds.
**Shop presentation:** Deterministic preview of authored presentation states; live match presentation follows existing state. Explicit environmental label and death-loss disclosure.
**Price recommendation:** 79 R$ for key 12.
**Acceptance:** Warning-to-ignition parity, directional smoke/wind coherence, firebreak visibility and mobile/low-effects checks.

## RS-EMOTE-026 — Hold the Line
**Role:** Lobby-only persistent emote copy; not lost on death.
**Animation:** One-shot restrained stance: feet planted, shoulders settle, one hand closes briefly near torso, then returns to neutral. No raised weapon, combat-ready guard, threat challenge, buff, signal or rally effect.
**Technical:** Root locked, no root movement/rotation, props/audio/VFX/events; explicit start/action/settle/cancel; interrupted by match transition, movement if existing emote controller requires, respawn and higher-priority animation.
**Price recommendation:** 69 R$ for key 13.
**Acceptance:** Canonical rig, no gameplay pose confusion, replication, late join, accessory clipping and reduced-motion.

## RS-EMOTE-027 — Radio Check
**Role:** Lobby-only persistent emote copy; not lost on death.
**Animation:** One-shot mime of touching an empty shoulder/upper-chest area as if checking a radio, then a small nod. No actual radio prop, audio transmission, UI, communication ping or perception benefit.
**Technical:** Root locked; no prop, sound, VFX or gameplay event; explicit cancellation and interruption; server validates ownership and lobby-only context.
**Price recommendation:** 59 R$ for key 14.
**Acceptance:** Canonical rig, no functional communication implication, mobile readability, replication and cancellation.

## Approval boundary

Owner selection, final design approval, production acceptance and sale approval remain separate. Do not include these nine in any enabled catalog or launch assortment until the owner explicitly selects them and all asset, grant, policy and Creator Hub gates pass.
