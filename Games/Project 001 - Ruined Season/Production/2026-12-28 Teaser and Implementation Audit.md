# Ruined Season — Production Sprint and Implementation Audit

**Date:** 28 December 2026  
**Status:** Research and production handoff; no Roblox runtime verification  
**Project:** Project 001 — Ruined Season  
**Creative authority:** Ruined Season Art Direction Bible v1.0, approved under OD-061 (27 December 2026)

## Executive summary

The 40-second concept teaser has been upgraded with a scratch synthesized narration pass, and a 30-second vertical social cut has been rendered. These are concept-marketing deliverables, not gameplay capture or evidence of a playable V1.

Static inspection of the GitHub source branch `implementation/five-map-greybox-authoring` confirms that the five-map registry exists but every map remains `RuntimeReady=false` and `ManifestStatus=DesignOnly`. The current loader and the map-template authoring contract are inconsistent on disaster controller placement and template-folder naming. This is a P0 integration issue.

No source-code change, Roblox Studio execution, multiplayer test, playtest, publishing, or deployment is claimed in this handoff.

## 1. Approved creative direction

Ruined Season is a premium cinematic stylized asymmetric survival-horror experience. Preserve the five-map/two-pillar distinction:

### Monster survival
- **The Hollow Forest — Warden:** damp forest depth, abandoned research-industrial footprint, trace-reading embodied hunter.
- **Rookery Fairgrounds — Bellman:** abandoned midway, attraction silhouettes, sound deception.
- **Ashglass Foundry — Breaker:** heat-worn industrial foundry, machinery, hard-cover and obstacle pressure.

### Disaster survival
- **The Forgotten Valley — Tempest:** flood-exposed settlement and municipal infrastructure; player-directed environmental threat.
- **Cinderline Ridge — Wildfire:** fire-affected ridge, firebreaks, evacuation corridors; environmental threat.

Do not present Tempest or Wildfire as conventional monster characters. Keep the approved palette: midnight blue, charcoal, storm grey, muted teal, weathered green, ash grey, pale moonlight, and restrained amber/ember/red. Atmosphere must not obscure actors, telegraphs, routes, objectives, hazards, or exits. Critical cues require visual/text equivalents; effects must remain readable with low graphics and reduced effects.

## 2. Teaser production completed locally

- 40-second narrated concept teaser: `ruined_season_teaser_40s_narrated.mp4`
- 30-second vertical social cut: `ruined_season_tiktok_30s_narrated.mp4`
- Voiceover script and subtitle files are included in the production package.
- Key art was generated for forest/storm and flood/ruined-settlement concepts.
- The narration is locally synthesized scratch VO, not a human performance.
- The visuals are generated concept artwork with animated movement, not Roblox gameplay capture, in-engine footage, or verified map geometry.

Before public campaign use: replace scratch VO if natural performance is required; validate all asset/commercial-use permissions; review platform safe zones on an actual device; do not use fabricated HUD, player counts, release dates, unapproved abilities, or claims that V1 is playable.

## 3. Static source audit

Inspected the source repository's `implementation/five-map-greybox-authoring` branch, including:
- `README.md`
- `Design/MapTemplateAuthoringContract.md`
- `src/server/Services/MapCatalog.lua`
- `src/server/Services/MapLoader.lua`
- `src/server/Services/MatchService.lua`
- `src/server/Services/ObjectiveService.lua`
- `src/server/Services/MonsterEffectCatalog.lua`
- `src/server/Services/DisasterEffectCatalog.lua`
- `src/server/Services/MapHazardService.lua`
- `src/match/MatchPlaceBootstrap.server.lua`
- `match.project.json`

### P0 — MapLoader/authoring-contract mismatch
1. The authoring contract specifies `ServerStorage.AfterlifeMaps`; MapLoader currently defaults to `RuinedSeasonMaps`.
2. The contract requires `ThreatSpawn` for embodied monsters and forbids it for environmental disaster maps.
3. The contract requires `ControllerAnchor` for environmental disaster maps and forbids it for embodied monsters.
4. MapLoader currently requires `ThreatSpawn` unconditionally and its player-spawn path assumes a physical Threat. It does not expose or apply the environmental controller anchor.
5. The authoring contract explicitly says a separate disaster-controller presentation/staging policy is still required. Do not invent that policy as a side effect of a loader patch.

**Recommended correction sequence:** reconcile the canonical template-folder name; validate map-specific controller mode; retain server-only controller references in map context; separate embodied Threat placement from environmental controller staging; define the owner-approved controller presentation policy; then update bootstrap integration and perform Studio validation before any map is marked runtime-ready.

### P0 — All map bundles remain unready
MapCatalog records all five maps as not runtime-ready with TBD version-bundle values. Do not flip readiness flags to bypass validation.

### P0 — Map content is not production-authored
The contract requires real geometry, survivor spawn points, map-specific threat/controller anchors, objective definitions/markers, extraction markers, resource nodes, shelter regions, hazard zones and ability definitions. Empty placeholder folders, guessed numeric tuning, dummy IDs, and invisible fallback geometry are expressly disallowed.

### P0 — Gameplay integration remains incomplete
The repository README states that the full MatchPlace runtime is not integrated and that the project is not a complete production-ready V1. Missing or unresolved areas include complete map assets/gameplay, controller abilities and presentation, combat/survivor state, inventory/resources/crafting/shelters, trusted objective interaction adapters, approved reward/disconnect policies, real PlaceIds, and progression rules.

### Verification boundary
A committed module is not a tested module. The source branch's static code does not establish Roblox Studio execution, multiplayer correctness, device performance, production readiness, monetization, or publication. Map readiness must remain false until the authoring contract's content, graph, counterplay, spawn, protected-volume, route, resource, shelter, extraction, streaming and Studio multiplayer gates are satisfied and owner-approved evidence exists.

## 4. Implementation order

1. Resolve the MapLoader/template-contract mismatch without guessing disaster-controller presentation.
2. Establish versioned manifest compilation and exact cross-reference validation for the five maps.
3. Author Hollow Forest and Forgotten Valley as the first vertical slice, preserving their distinct monster/disaster pillars.
4. Build and review the complete map geometry, objective graph, solo-completable progression, resource/shelter/hazard zones and extraction route.
5. Integrate trusted objective interactions and server-owned threat/effect commands; ensure each ability has warning, active, recovery/expiry, cost/cooldown and counterplay.
6. Define and approve disaster-controller staging/presentation, outcome policies, reward policy, disconnect policy, PlaceIds and remaining owner-only decisions.
7. Integrate client input/HUD/accessibility only against stable server contracts.
8. Perform static validation, then Roblox Studio 1v1 and supported-roster multiplayer tests, device/performance checks and owner review.
9. Mark a map runtime-ready only after every gate has evidence. Publish only after the full V1 readiness gate is satisfied.

## 5. Marketing research applied

TikTok for Business recommends vertical 9:16, mobile-first composition, key information inside platform UI safe zones, a hook in the first few seconds, concise story structure, sound/voiceover, captions and a clear close/CTA. A 30-second cut is a practical test length within TikTok's published short-form guidance. Treat these as creative starting points, not guaranteed performance results. Test distinct hooks and evaluate watch time, completion, replays, shares and follows once posted.

Roblox Creator Hub says imported audio must be owned or properly licensed; its Creator Store offers free-to-use audio assets for creators. Roblox's IP guidance prohibits unauthorized use of third-party IP. Confirm the actual license/usage terms of every external and generated asset before in-game or commercial release.

## 6. Source references

- TikTok for Business, Video Advertising Guide: https://ads.tiktok.com/business/en/guides/video-advertising-guide
- TikTok for Business, Creative Best Practices: https://ads.tiktok.com/resources/help/article/creative-best-practices
- Roblox Creator Hub, Audio Assets: https://create.roblox.com/docs/audio/assets
- Roblox Creator Hub, Intellectual Property Guidelines: https://create.roblox.com/docs/production/publishing/ip-guidelines
- Roblox Support, Testing in Studio: https://en.help.roblox.com/hc/en-us/articles/203313870-Testing-in-Studio

## 7. Explicit non-claims

This handoff does not claim that the game is playable, that the five maps are authored, that the disaster controller can be staged in a live match, that the teaser contains gameplay footage, that Studio tests passed, or that the experience is published/monetized. It records a local creative deliverable and a static source audit only.
