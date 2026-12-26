# Roblox Platform Research — Core Foundations

Checked: 2026-12-26  
Evidence base: GitHub, primarily Roblox/creator-docs. Recheck platform details before release.

## Data ownership and persistence
Roblox Creator Docs distinguish persistent DataStores from temporary MemoryStores. DataStores suit long-lived player progress, inventory, settings, and records shared across places. MemoryStores suit high-throughput, low-latency temporary cross-server state such as matchmaking queues and active coordination.

The player-data/purchasing guide explains why session locking matters: two servers must not concurrently treat stale copies of one player's profile as authoritative. The server that loads a profile should own its active session and release/commit ownership safely.

AFTERLIFE implications:
- Personal-home progression, durable unlocks, persistent inventory, and long-term role history belong in durable persistence.
- Active lobby membership, queue tickets, short-lived matchmaking, and transfer coordination are ephemeral.
- Do not use DataStore calls as high-frequency gameplay state.
- Define profile schema versions, migrations, defaults, ownership, conflict policy, save cadence, shutdown behavior, and recovery semantics.
- Integrate receipt history with profile ownership so purchases cannot be duplicated or acknowledged before their grant is durably represented.

Sources:
- https://github.com/Roblox/creator-docs/blob/main/content/en-us/cloud-services/data-stores/index.md
- https://github.com/Roblox/creator-docs/blob/main/content/en-us/cloud-services/data-stores/player-data-purchasing.md
- https://github.com/Roblox/creator-docs/blob/main/content/en-us/cloud-services/data-stores-vs-memory-stores.md

## Cross-server coordination
MemoryStore provides sorted maps, queues, and hash maps. The queue documentation describes shared queues for player information such as skill levels, with lobby servers processing queue entries and moving matched players to a gameplay place.

Implications:
- A lobby is not the same thing as a match. Lobby domain state and cross-server queue state need separate ownership.
- Queue tickets need stable IDs, player identity, enqueue time, mode/map constraints, and expiry.
- Consumers must tolerate stale tickets, duplicate processing, disconnects, and partial group formation.
- Private invitations are authorization records, not UI flags.
- MemoryStore is only needed if cross-server discovery/coordination is required; single-server player-created lobbies may not need it.

Sources:
- https://github.com/Roblox/creator-docs/blob/main/content/en-us/cloud-services/memory-stores/index.md
- https://github.com/Roblox/creator-docs/blob/main/content/en-us/cloud-services/memory-stores/queue.md

## Server authority and client boundary
Roblox security documentation says the server is the source of truth for simulation state, rules, progression, and critical decisions. Remote requests are untrusted. Validate types, structure, ranges, context, permissions, and state transitions. The docs call out NaN/infinite values, invalid UTF-8, unbounded tables/strings, and race conditions that can duplicate items or corrupt saved data.

Implications:
- Server owns role assignment, threat energy, cooldowns, damage, hit validation, resources, crafting, building, objectives, rewards, purchases, and match results.
- Clients send intent, not outcomes.
- Every interaction checks range, context, cooldown, state, and ownership as applicable.
- Monster responsiveness may use local presentation, but server adjudicates movement, attacks, hit targets, and cooldowns.
- Disaster abilities are server-authored world changes with costs, cooldowns, map constraints, and survivor counterplay.
- Inventory and crafting mutations must be serialized or guarded to prevent item duplication/loss.

Sources:
- https://github.com/Roblox/creator-docs/blob/main/content/en-us/scripting/security/client-server-boundary.md
- https://github.com/Roblox/creator-docs/blob/main/content/en-us/scripting/security/security-tactics.md

## Teleportation and reserved servers
Teleportation is a distributed workflow. Requests can fail; Creator Docs recommend protected calls and retries for selected transient failures. The project contracts correctly distinguish start authorization, prepared match, launch attempt, player arrival, and completion.

Implications:
- LobbyService owns lobby state and start authorization.
- MatchCoordinator owns orchestration and reconciliation.
- MatchBackend owns reservation, idempotent launch, and transfer records.
- WaitingRoomServer is the client-facing adapter.
- Destination validates expected match, roster, destination, and arrival association.
- Teleport initiation does not prove all roster members arrived.
- Never expose reserved-server credentials to clients.
- An uncertain outcome must not create a second unrelated match.

Sources:
- https://github.com/Roblox/creator-docs/blob/main/content/en-us/projects/teleport.md
- https://github.com/Roblox/creator-docs/blob/main/content/en-us/projects/teleport-private-servers.md
- https://github.com/Roblox/creator-docs/blob/main/content/en-us/reference/engine/classes/TeleportService.yaml

## Monetization and receipt integrity
Roblox documents passes, developer products, and subscriptions separately. Developer products must be granted through server-side ProcessReceipt. PromptProductPurchaseFinished is not proof of successful purchase. The player-data/purchasing guide ties receipt handling to durable profile data and recording PurchaseId before acknowledging a grant.

Implications:
- Permanent home entitlements/cosmetics may fit passes.
- Consumables require a clear grant and fair-use boundary.
- Subscriptions require sustainable recurring benefits.
- Paid randomized rewards need separate policy research and transparent odds; avoid them by default.
- Keep product IDs, receipt routing, entitlements, and analytics server-side.
- Monetization should prioritize cosmetics, personal-home customization, and non-match-advantage social expression.

Sources:
- https://github.com/Roblox/creator-docs/blob/main/content/en-us/production/monetization/developer-products.md
- https://github.com/Roblox/creator-docs/blob/main/content/en-us/cloud-services/data-stores/player-data-purchasing.md
- https://github.com/Roblox/creator-docs/blob/main/content/en-us/production/monetization/index.md

## Analytics and live operation
Roblox Creator Docs include economy, funnel, journey, and custom events. AFTERLIFE should record server-authored grants, spends, crafting consumption, construction, refunds/reversals, onboarding milestones, match outcomes, transfer failures, persistence errors, and receipt outcomes. Analytics is not an authoritative purchase ledger.

Source:
- https://github.com/Roblox/creator-docs/blob/main/content/en-us/production/analytics/event-types.md

## Discovery, analytics, and creator acquisition

The official Creator Docs Discovery page describes Recommended for You as retrieval followed by personalized ranking. Social and external sharing can help consideration during retrieval, but ranking measures behavior from users organically acquired through Recommended for You. Exact signal weights and formulas are not published.

The current documented signal families include play-through, first-play bounce, play days, playtime, intentional co-play, qualified sessions, spend days, and Robux spent. Build a truthful first-session experience and social rematch loop before scaling external acquisition.

Sources:
- https://github.com/Roblox/creator-docs/blob/main/content/en-us/discovery.md
- https://github.com/Roblox/creator-docs/blob/main/content/en-us/production/analytics/index.md
- See [[11 - Roblox Discovery and TikTok Growth Strategy]] for TikTok channel design and attribution.
