# Agent 4 Client Experience Crosswalk

**Date:** 2026-12-28  
**Client owner:** Agent 4  
**Server owners:** Agent 1 (composition/publication), Agent 2 (Threat/outcomes), Agent 3 (maps/markers).

| Screen/state | Client behavior | Gate |
|---|---|---|
| Junction / parties / queue | Existing lobby architecture remains separate. | Agent 1 queue dispatch consumer and lobby client wiring. |
| Transfer / loading / arrival | Connecting/waiting only; never infer admission from local load. | Agent 1 durable transfer and MatchPlace composition. |
| Role reveal | Recipient-only OwnRole from Match snapshot, self-state fallback. | Agent 1 publisher starts before admission. |
| Preparation / Active / Escalation / FinalObjective | Server phase label; Survivor panels state/phase gated. | Agent 1/2 phase fan-out and provider composition. |
| Objectives | Filtered read-only Survivor task board. | Objective interaction transaction not approved. |
| Resources / crafting | No speculative resource or recipe UI. | Marker mapping, approved catalog and transaction projections. |
| Inventory | Read-only item stacks and carry weight. | Equip/unequip/use/drop disabled pending transaction contracts. |
| Shelter | Self-owned read-only board. | Agent 3 region/allowlist review; placement/repair disabled. |
| Combat / Downed | Self health/status; Downed only from server state. | Agent 2 revive and threat telegraph projections. |
| Threat | Agent 2 ThreatController on PR #69 branch. | Integrate through final composition; no duplicate mutations. |
| Extraction | No attempt/success claim. | Agent 2 self-only EscapeCoordinator contract. |
| Results / rewards | Waiting placeholders; no fabricated outcome/grant. | Agent 2 durable per-player projections. |
| Returning | Waiting for confirmed hub handoff. | Agent 1/2 return transfer status and arrival contract. |
| Recovery / errors | Fresh snapshot, stale fencing, per-domain waiting and validated responses. | MatchStatusRequest/reason-code/provider readiness contracts pending. |

## Accessibility and input

- Session text scaling plus Roblox PreferredTextSize.
- High contrast and Roblox PreferredTransparency.
- Reduced motion honors session and Roblox preference.
- Low effects currently suppresses role-reveal animation only.
- Captions are unavailable until a cue provider is approved.
- Music/SFX preferences apply to matching SoundGroups when present.
- PreferredInput dynamically distinguishes touch, keyboard/mouse, gamepad and MicroGamepad.
- Gamepad focus paths and selectable scrolling lists are implemented; device verification remains open.
- Viewport-height adaptation and scrollable HUD/settings/detail panels are implemented; portrait/landscape/device verification remains open.

## Data boundaries

The client consumes only server-projected domains. It never authoritatively decides roles, objectives, inventory, combat, Threat ability results, extraction, outcomes, rewards or transfer state. Missing domain providers remain unavailable/waiting. A Match snapshot is not a full-domain synchronization barrier.

See [[Research/2026-12-28 Agent 4 Client Experience Audit and Completion]] for source evidence, Roblox references, tests and owner dependencies.
