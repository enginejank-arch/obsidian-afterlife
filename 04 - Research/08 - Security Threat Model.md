# AFTERLIFE — Security Threat Model

Status: Design review artifact; no runtime testing performed.

## Trust boundaries
- Roblox clients are untrusted. UI state, local values, client timestamps, claimed positions, claimed ownership, and client-computed rewards are not authoritative.
- Server services own gameplay state and all durable mutations.
- DataStores and MemoryStores are platform services with transient failures, throttling, and concurrency behavior; wrap operations in explicit policies.
- Teleport payloads provide context but do not independently authorize match access.
- Marketplace prompts are client-facing; receipt processing and entitlement grants are server-side.

## Assets and abuse cases

| Asset | Threat | Required control |
|---|---|---|
| Player inventory | Item duplication, forged pickup, negative quantities | Server ownership, item definition allowlist, range/context validation, atomic mutation |
| Match resources | Remote spam, impossible gathering rates | Server node state, cooldowns, distance, line-of-sight, rate limits |
| Crafting | Free outputs, double-spend, race conditions | Server recipes, serialized ingredient/output transaction |
| Construction | Free/overlapping/remote placement | Server cost check, bounds, placement rules, ownership, build limits |
| Warden abilities | Cooldown bypass, wallhack, invalid hit | Server energy/cooldown, bounded information, validated attack windows/range |
| Disaster abilities | Unlimited hazards, unfair targeting | Server ability budget, target allowlist, warning/counterplay, map bounds |
| Objectives | Client-forged progress/escape | Server objective state, valid interactions, roster and phase checks |
| Roles | Self-promotion or role spoofing | Server-only assignment and immutable finalized roster |
| Lobby | Host spoofing, private invite bypass, capacity overflow | Server-derived caller identity, service-owned membership and policy |
| Transfer | Duplicate match launch, credential leak | Stable idempotency identity, backend reconciliation, secret isolation |
| Player data | Lost/overwritten profile | Session ownership, versioned schema, safe save lifecycle |
| Purchases | Duplicate or missing grant | ProcessReceipt, PurchaseId deduplication, durable grant-before-acknowledge |
| Personal homes | Unauthorized edits/visits | Server ownership/access checks and durable placement validation |

## Remote contract requirements
For every remote operation, document:
- Exact remote name and direction.
- Payload schema and maximum size/depth.
- Server-derived identity.
- Required role, match phase, and ownership.
- Spatial/context validation.
- Rate limit and abuse response.
- Idempotency behavior for repeat requests.
- Client-safe response schema.
- Whether the operation can yield and how concurrent requests are serialized.

Reject unknown fields where a strict schema is appropriate. Bound all arrays, strings, and nested tables. Validate finite numeric values and integer requirements. Do not return internal error strings or secret state.

## Gameplay-specific controls
- Warden senses must reveal only bounded, time-limited information described by the ability.
- Attacks need server-validated hit windows and target eligibility; client hit reports are hints at most.
- Trap placement checks map bounds, protected areas, player overlap, maximum active count, cost, and lifetime.
- Disaster Controller cannot directly set survivor health, inventory, objective progress, or persistent data.
- Survivor construction cannot permanently seal all valid routes or create safe indefinite hiding.

## Data and secrets
- Never place API keys, reserved-server access codes, receipt secrets, or private operational tokens in ReplicatedStorage, client payloads, logs, public snapshots, or the vault.
- Separate public match snapshots from private server records.
- Do not use a player-supplied UserId as identity when the remote caller already identifies the player.

## References
- https://github.com/Roblox/creator-docs/blob/main/content/en-us/scripting/security/client-server-boundary.md
- https://github.com/Roblox/creator-docs/blob/main/content/en-us/scripting/security/security-tactics.md
- https://github.com/Roblox/creator-docs/blob/main/content/en-us/scripting/security/server-side-detection.md
- https://github.com/Roblox/creator-docs/blob/main/content/en-us/cloud-services/data-stores/player-data-purchasing.md