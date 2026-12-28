# RUINED SEASON — Emote Expansion: 25 Candidate Selection Pool

**Document ID:** RS-SHOP-EMOTE-POOL-001  
**Date:** 2026-12-27  
**Status:** Owner-selected KEEP for final-shop curation — production and sale approvals remain pending  
**Branch:** `production/ruined-season-shop-catalog-expansion`  
**Scope:** 25 cosmetic emote candidates for lobby/social use  
**Commerce:** Disabled; no approved assets, SKUs, Product IDs, prices or grants.

## 1. Selection rules

The owner selected **KEEP** for all 25 candidates. KEEP retains each concept for final-shop curation and detailed design; it does not approve animation/art production, production acceptance or sale.

Emotes are expressive cosmetics, not gameplay actions. Unless a later design gate explicitly approves a safe context, emotes are lobby/social-only. They must never:
- Move the character from its authoritative position or alter movement, hitboxes, collision, posture-based visibility, detection, stamina, damage or objective interaction.
- Block, delay, cancel or disguise gameplay actions, attack tells, threat silhouettes, warning cues, UI or accessibility signals.
- Create sound, particles, lights, props or screen effects that imitate gameplay cues.
- Grant information, communication range, team coordination advantage or a gameplay interrupt.
- Force another player or character to participate.

Animation requirements: use the canonical Roblox avatar rig; preserve block-proportioned silhouette; keep root translation fixed; provide clean start/loop/exit states; avoid extreme limb extension, floor penetration, clipping and accessory collision. Every emote needs idle interruption rules, reduced-motion consideration, low-graphics parity, mobile readability and multiplayer replication tests. No emote should be required to communicate or complete an objective.

## 2. Candidate decisions

| ID | Candidate | Primary expression | Decision |
|---|---|---|---|
| RS-EMOTE-001 | Quiet Acknowledgement | Small nod and brief hand lift | KEEP |
| RS-EMOTE-002 | Two-Finger Salute | Restrained two-finger salute | KEEP |
| RS-EMOTE-003 | The Long Exhale | Shoulders settle; controlled exhale pose | KEEP |
| RS-EMOTE-004 | Check the Map | Brief folded-map mime; no actual map or UI | KEEP |
| RS-EMOTE-005 | Stay Close | Small inward hand gesture | KEEP |
| RS-EMOTE-006 | Noted | Short writing-on-palm mime | KEEP |
| RS-EMOTE-007 | Nervous Glance | Quick side glance, then neutral | KEEP |
| RS-EMOTE-008 | Hands Up | Brief open-palms gesture | KEEP |
| RS-EMOTE-009 | Cold Hands | Rub hands together, restrained | KEEP |
| RS-EMOTE-010 | Shoulder Roll | One compact shoulder roll | KEEP |
| RS-EMOTE-011 | Sit and Rest | Controlled sit pose on a non-interactive invisible pose anchor | KEEP |
| RS-EMOTE-012 | Knees Up | Compact seated rest pose | KEEP |
| RS-EMOTE-013 | Crossed Arms | Brief guarded stance, no intimidation hitbox | KEEP |
| RS-EMOTE-014 | Pocket Check | Pat jacket pockets, no item retrieval | KEEP |
| RS-EMOTE-015 | Dust Off | Brush dust from sleeves | KEEP |
| RS-EMOTE-016 | Small Wave | Restrained one-hand wave | KEEP |
| RS-EMOTE-017 | Back Again | Short tired half-wave | KEEP |
| RS-EMOTE-018 | Thank You | Hand-to-chest acknowledgement | KEEP |
| RS-EMOTE-019 | After You | Small open-hand courteous gesture | KEEP |
| RS-EMOTE-020 | Fairground Bow | Brief, understated formal bow | KEEP |
| RS-EMOTE-021 | Foundry Wipe | Wipe brow with forearm; no tool | KEEP |
| RS-EMOTE-022 | Rain Shake | Brief shake of sleeves, no droplets/effects | KEEP |
| RS-EMOTE-023 | Listening | Hand near ear, no audio/range effect | KEEP |
| RS-EMOTE-024 | Resolve | Small fist close at chest, then relax | KEEP |
| RS-EMOTE-025 | Lights Out | A restrained end-of-day head dip; no lights or screen fade | KEEP |

## 3. Detailed concept guardrails

- **Universal social set (001–010):** readable at Roblox camera distance, understated and non-verbal where possible. Avoid military command gestures or signals that could be confused with an authoritative team ping.
- **Rest and idle set (011–015):** purely cosmetic lobby poses. No usable cover, hitbox changes, invulnerability, camera concealment or persistent gameplay crouch.
- **Social set (016–020):** no forced interaction, proximity requirement or reward. Bow and wave timing must not create an exploitable animation lock.
- **Atmosphere set (021–025):** reference the game's world through acting only; no map-specific hazard cues, smoke, rain, fire, electrical effects, audio stingers or props.

## 4. Required production evidence

For every candidate advanced beyond selection:
1. Approved storyboard and timing sheet (anticipation, action, settle, loop/exit).
2. Rig-compatible animation source and exported Roblox animation asset, with provenance.
3. Root-motion audit proving no position or gameplay-state change.
4. Front/side/three-quarter preview on the canonical avatar.
5. Tests for R6/R15 only where the project officially supports both; otherwise document the canonical rig.
6. Idle interruption, emote cancellation, respawn and network replication tests.
7. Mobile, low-graphics, reduced-motion and crowded-lobby readability review.
8. Clip/penetration checks for body parts and every supported accessory combination.
9. Explicit confirmation that no gameplay information or advantage is conveyed.

## 5. Approval boundary

Selection is not production acceptance. Production acceptance is not sale approval. Do not assign prices, Product IDs, acquisition routes, grant definitions or MonetizationCatalog entries. Commerce remains disabled and the live MonetizationCatalog remains empty until separate owner approval and verified platform setup.


## 6. Owner decision record

**Owner decision (2026-12-27): KEEP all 25 candidates (RS-EMOTE-001–025).** All concepts are retained for final-shop curation and detailed design. This is not final animation approval, production acceptance, sale approval, pricing approval or authorization to enable commerce.


## Production handoffs

- [[Production/Ruined Season Shop Catalog Expansion/Emote Revision and Animation Design Brief - 25 Concepts]] — per-candidate animation design, rig, runtime, accessibility and QA requirements.
- [[Production/Ruined Season Shop Catalog Expansion/Codex Production Prompts - 25 Emotes]] — master Codex pipeline prompt plus 25 candidate-specific build prompts for editable animation sources, Roblox exports, previews, manifests and validation.
