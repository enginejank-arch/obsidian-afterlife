# RUINED SEASON — Emote Revision and Animation Design Brief: 25 Concepts

**Document ID:** RS-SHOP-EMOTE-DESIGN-001  
**Date:** 2026-12-27  
**Status:** Owner KEEP for final-shop curation; animation production and approval pending  
**Authority:** Ruined Season Art Direction Bible v1.0 (OD-061), canonical player rig and existing animation controller (to be verified in source repository)  
**Companion:** [[Production/Ruined Season Shop Catalog Expansion/Codex Production Prompts - 25 Emotes]]

## 1. Design intent

Emotes add restrained social expression to the Junction lobby. They are not combat actions, communication tools, gameplay pings or player-control abilities. All candidates are lobby/social-only. The animation system must be subordinate to locomotion, interaction, match transition and gameplay state.

## 2. Shared visual and technical standards

- Premium stylized Roblox, block-proportioned avatars, deliberate posing and economical acting.
- Preserve actual canonical rig proportions and joint hierarchy; inspect source before authoring.
- Root transform is locked. No world-space movement, root rotation, camera motion or physical anchoring.
- No spawned props, audio, particles, lights, UI overlays or gameplay animation events.
- Use existing animation priority, replication, ownership and cancellation contracts. Do not create a parallel framework.
- Every emote has explicit start, action, settle and exit/cancel behavior. Loops are short and interruptible.
- No clip, floor penetration, joint snap, extreme extension, accessory collision or misleading pose similarity to gameplay states.
- Reduced-motion fallback uses existing accessibility architecture; do not invent settings.
- Actual duration, frame rate, rig support and numeric joint limits must be derived from project conventions and tested, not guessed.
- If the canonical rig/export pipeline is unavailable, report a blocker rather than fabricate Roblox asset IDs.

## 3. Candidate design matrix

| ID | Concept | Acting / animation | Type | Critical constraint |
|---|---|---|---|---|
| RS-EMOTE-001 | Quiet Acknowledgement | Nod; brief low hand lift | One-shot | Front and three-quarter read; no pointing. |
| RS-EMOTE-002 | Two-Finger Salute | Compact salute near temple | One-shot | Neutral social gesture; no rank implication. |
| RS-EMOTE-003 | The Long Exhale | Subtle shoulder rise and settle | One-shot | Fatigue conveyed by timing only. |
| RS-EMOTE-004 | Check the Map | Mime unfold and scan | One-shot | Empty hands; no map prop or UI. |
| RS-EMOTE-005 | Stay Close | Small inward beckon | One-shot | Must not read as an authoritative ping. |
| RS-EMOTE-006 | Noted | Write on palm mime | One-shot | No pen, paper, text or inventory action. |
| RS-EMOTE-007 | Nervous Glance | Brief side glance and return | One-shot | Head/eyes only; feet planted. |
| RS-EMOTE-008 | Hands Up | Open palms rise and lower | One-shot | Distinct from hit/stun/surrender states. |
| RS-EMOTE-009 | Cold Hands | Rub hands together | Short loop or one-shot | No breath fog or warmth effect. |
| RS-EMOTE-010 | Shoulder Roll | Single compact shoulder roll | One-shot | No torso over-rotation. |
| RS-EMOTE-011 | Sit and Rest | Compact seated transition and hold | Pose/loop | Lobby-only; no physical seat or collision change. |
| RS-EMOTE-012 | Knees Up | Compact seated rest pose | Pose/loop | Within rig limits; no floor penetration. |
| RS-EMOTE-013 | Crossed Arms | Fold arms and hold | Pose/loop | Not a defensive gameplay stance. |
| RS-EMOTE-014 | Pocket Check | Pat jacket pockets | One-shot | No item retrieval or equipment state. |
| RS-EMOTE-015 | Dust Off | Brush sleeves | One-shot | No dust particles or status-cleansing implication. |
| RS-EMOTE-016 | Small Wave | Restrained side-to-side wave | Short loop or one-shot | Small amplitude; preserve nearby visibility. |
| RS-EMOTE-017 | Back Again | Tired half-wave and head tilt | One-shot | Slower/lower than Small Wave. |
| RS-EMOTE-018 | Thank You | Hand briefly to chest | One-shot | No forced bow or interaction. |
| RS-EMOTE-019 | After You | Open-palm courteous side gesture | One-shot | No directional navigation meaning. |
| RS-EMOTE-020 | Fairground Bow | Understated short bow | One-shot | No theatrical flourish or long lock. |
| RS-EMOTE-021 | Foundry Wipe | Forearm wipes brow | One-shot | No soot, heat or particle effect. |
| RS-EMOTE-022 | Rain Shake | Brief sleeve shake | One-shot | No droplets or weather coupling. |
| RS-EMOTE-023 | Listening | Cup hand near ear | One-shot/brief hold | No audio/perception change. |
| RS-EMOTE-024 | Resolve | Small fist close at chest | One-shot | No buff or combat activation. |
| RS-EMOTE-025 | Lights Out | Head dip and still pause | One-shot/brief hold | No screen fade or sleep state. |

## 4. Required per-emote package

- Editable animation source with named tracks/keyframes.
- Verified Roblox animation export where the pipeline is available.
- Four-angle pose previews and silhouette preview.
- Timing sheet with anticipation, action, settle, hold/loop and cancellation.
- Root-motion and joint-limit audit.
- Supported-rig/accessory compatibility report.
- Lobby-only runtime manifest and interruption rules.
- Studio validation scene/test procedure using the actual player controller.
- Replication, late join, respawn, cancel and movement-interrupt evidence.
- Provenance, authoring tool/version, source/export lineage and checksums.
- QA report with pass/fail/blocked status and owner review gate.

## 5. Runtime and UX contract

The server validates emote eligibility and allowed lobby context through existing project services. Clients cannot choose arbitrary animation IDs or grant ownership. Emotes are interrupted by any incompatible state, including context exit, movement where required, respawn, character replacement, match transition, interaction, higher-priority animation or moderation action. Do not delay queue navigation or lobby controls.

No paid emote is authorized by this brief. Do not add prices, Product IDs, grant definitions, acquisition routes or MonetizationCatalog entries. Commerce remains disabled.

## 6. Acceptance gates

1. Canonical rig/controller and supported avatar configurations verified.
2. Source and exported asset present and reproducible.
3. Root transform and gameplay state unchanged.
4. Start, completion, cancel and interruption behavior passes.
5. Multiplayer replication and late join pass.
6. No clipping, joint snapping or accessory collision.
7. Mobile/readability/reduced-motion checks pass where supported.
8. No gameplay signal, advantage or misleading pose.
9. Provenance and manifest complete.
10. Owner visual approval, production acceptance and sale approval remain separate gates.
