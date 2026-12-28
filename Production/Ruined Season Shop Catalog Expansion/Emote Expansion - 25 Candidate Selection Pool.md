# RUINED SEASON — Emote Expansion: 25 Candidate Selection Pool

**Document ID:** RS-SHOP-EMOTE-POOL-001  
**Date:** 2026-12-27  
**Status:** Owner selection worksheet — draft concepts; all decisions UNDECIDED  
**Branch:** `production/ruined-season-shop-catalog-expansion`  
**Scope:** 25 cosmetic emote candidates for lobby/social use  
**Commerce:** Disabled; no approved assets, SKUs, Product IDs, prices or grants.

## 1. Selection rules

Choose **KEEP**, **REVISE** or **REMOVE** for each candidate. **KEEP** retains a concept for detailed design; it does not approve animation production, production acceptance or sale. All 25 begin UNDECIDED.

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
| RS-EMOTE-001 | Quiet Acknowledgement | Small nod and brief hand lift | UNDECIDED |
| RS-EMOTE-002 | Two-Finger Salute | Restrained two-finger salute | UNDECIDED |
| RS-EMOTE-003 | The Long Exhale | Shoulders settle; controlled exhale pose | UNDECIDED |
| RS-EMOTE-004 | Check the Map | Brief folded-map mime; no actual map or UI | UNDECIDED |
| RS-EMOTE-005 | Stay Close | Small inward hand gesture | UNDECIDED |
| RS-EMOTE-006 | Noted | Short writing-on-palm mime | UNDECIDED |
| RS-EMOTE-007 | Nervous Glance | Quick side glance, then neutral | UNDECIDED |
| RS-EMOTE-008 | Hands Up | Brief open-palms gesture | UNDECIDED |
| RS-EMOTE-009 | Cold Hands | Rub hands together, restrained | UNDECIDED |
| RS-EMOTE-010 | Shoulder Roll | One compact shoulder roll | UNDECIDED |
| RS-EMOTE-011 | Sit and Rest | Controlled sit pose on a non-interactive invisible pose anchor | UNDECIDED |
| RS-EMOTE-012 | Knees Up | Compact seated rest pose | UNDECIDED |
| RS-EMOTE-013 | Crossed Arms | Brief guarded stance, no intimidation hitbox | UNDECIDED |
| RS-EMOTE-014 | Pocket Check | Pat jacket pockets, no item retrieval | UNDECIDED |
| RS-EMOTE-015 | Dust Off | Brush dust from sleeves | UNDECIDED |
| RS-EMOTE-016 | Small Wave | Restrained one-hand wave | UNDECIDED |
| RS-EMOTE-017 | Back Again | Short tired half-wave | UNDECIDED |
| RS-EMOTE-018 | Thank You | Hand-to-chest acknowledgement | UNDECIDED |
| RS-EMOTE-019 | After You | Small open-hand courteous gesture | UNDECIDED |
| RS-EMOTE-020 | Fairground Bow | Brief, understated formal bow | UNDECIDED |
| RS-EMOTE-021 | Foundry Wipe | Wipe brow with forearm; no tool | UNDECIDED |
| RS-EMOTE-022 | Rain Shake | Brief shake of sleeves, no droplets/effects | UNDECIDED |
| RS-EMOTE-023 | Listening | Hand near ear, no audio/range effect | UNDECIDED |
| RS-EMOTE-024 | Resolve | Small fist close at chest, then relax | UNDECIDED |
| RS-EMOTE-025 | Lights Out | A restrained end-of-day head dip; no lights or screen fade | UNDECIDED |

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
