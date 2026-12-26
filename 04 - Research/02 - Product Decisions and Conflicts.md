# Product Decisions, Conflicts, and Open Requirements

Status: Working decision register. Preserve approved design unless a later owner decision changes it.

## Current baseline

| Area | Baseline | Status |
|---|---|---|
| Genre | Asymmetric multiplayer survival horror | Approved |
| Platform | Roblox | Approved |
| Maps | Forgotten Valley and Hollow Forest | Approved |
| Match size | 8–12 players | Current approved baseline |
| Preferred size | 10 players | Current approved baseline |
| Threat count | Exactly 1 | Current approved baseline |
| Survivors | 7–11 | Derived from roster |
| Role selection | Server-authoritative fair random rotation | Approved direction |
| Personal homes | Persistent player-owned homes | Required |
| Temporary shelters | Built during matches | Required |
| Resource/inventory/crafting | Core systems | Required |
| Day/night | Repeating cycle | Required |
| Blackout | Detailed but marked proposed | Proposed |
| Monetization | Required for V1 | Catalog open |

## Conflict register

### CON-001 — Match size
Early GDD says 5–9 players. Dashboard and later asymmetric specification say 8–12, preferred 10. Current baseline is 8–12, preferred 10. Do not silently reintroduce 5–9.

### CON-002 — Threat count
Project overview says “one or more” disaster players. Dashboard and later specs define one threat. Current baseline is exactly one.

### CON-003 — AI threat fallback
Initial GDD asks for an AI threat when a human threat controller is unavailable. Later detailed contracts do not define it. Open: include AI fallback in V1 or defer it. This affects enemy AI scope, fairness, fill rules, and role selection.

### CON-004 — Blackout approval
Blackout has gameplay details but remains marked proposed. Open: promote to V1 or defer to post-launch content.

### CON-005 — Hollow Forest defeat rules
GDD says threat wins if all survivors are eliminated or captured before escape. Exact capture lifecycle, rescue, downed state, spectator, reconnect, and tie rules remain open.

### CON-006 — Match duration and phase timings
Preparation is proposed at 60–90 seconds. Active, escalation, final objective, and total match durations are not locked.

### CON-007 — Resource model
Wood, metal/scrap, cloth, electronics, food, medical supplies, and map-specific materials are listed. Exact recipes, stack sizes, weights, spawn rates, capacity, and resource sinks are not approved.

### CON-008 — Persistent personal homes
Homes must persist and support decoration/upgrades. Instance model, plot allocation, offline persistence, placement schema, build limits, social permissions, and monetization boundaries remain open.

### CON-009 — Monetization catalog
Home decorations are optional purchases; monetization integration is required. Product catalog, price points, regional pricing, subscriptions, cosmetics, and consumables remain open. No match-winning purchases.

### CON-010 — No-testing rule
Legacy contracts include testing checklists. Latest owner direction prohibits testing during development; humans playtest only after complete V1. Do not author or run tests during the build. Do not label unverified code operational.

## Decisions required before dependent implementation
1. Is AI threat fallback required in V1?
2. Is Blackout a V1 feature or post-launch event?
3. What is the target match length for each map?
4. What happens when survivors are downed/captured?
5. How are personal homes instanced and visited?
6. Can players trade items/resources, or are inventories personal?
7. Which monetization categories, if any, may affect match gameplay?

Mark unresolved features OPEN; do not invent irreversible behavior.