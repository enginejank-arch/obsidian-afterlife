# 2026-12-27 — Ruined Season Progression, Soft Currency and Quest Systems Research Delta

**Status:** Research synthesis and project-specific design translation; numerical values remain proposed tuning  
**Scope:** Current Roblox Creator Hub guidance, existing Afterlife source, retained vault research, competitor design signals, and progression/economy implementation risks  
**Authority:** [[Research/00 - Research Authority and Evidence Map]], [[Research/Sources and Research Method]], [[Development Intelligence/Deep Research - Ruined Season Project Audit Continuation 2026-12-27]]

## 1. Executive conclusions

1. A single earned soft currency is sufficient for this design. Salvage provides a non-premium earn path alongside Robux purchases of the same cosmetic copy.
2. The Salvage route and the Developer Product route are separate transactions. Developer Products are repeatable Robux purchases; players do not purchase a Developer Product with Salvage.
3. Roblox recommends planning virtual-currency sources and sinks, estimating their impact, and tracking who buys items, how currency is earned, whether earned or purchased resources pay for purchases, and how items are used.
4. Daily quests are short-term, modest-reward objectives; long-term achievements and progression milestones serve a different purpose. The proposed role-neutral daily board is consistent with that division.
5. Ruined Season's current canonical match model has one human Threat Controller in a 2–12 player roster. A fixed 10-Threat-match weekly requirement is not fair for every player unless role assignment/role selection data supports it. Use a persistent optional specialist contract.
6. CareerLevel must remain monotonic for the lobby/profile flex. Prestige is a separate optional cycle reset, not a deletion of career history.
7. The inspected source branch already has profile leases and a serialized mutation queue, but the shop remains Pass/Boolean-ownership oriented. There is no completed Salvage economy, prestige engine, daily/weekly quest system or approved reward formula in that branch.
8. Reward and quest systems must consume immutable server-finalized match results and apply currency/XP/progress/claims idempotently. Client timers, remote events and displayed UI are never reward authority.
9. Numbers in the architecture are planning assumptions, not measured retention or economy outcomes. Launch needs analytics and controlled balancing.

## 2. Roblox platform evidence

### Quests and progression

Roblox Creator Hub's [Introduction to Quest Design](https://create.roblox.com/docs/production/game-design/introduction-to-quest-design) describes the core structure as objective, quantity and reward; distinguishes achievements from short daily quests; and recommends a mixture of short, medium and long-term goals. Its daily-quest guidance says dailies should be simple enough to complete in a single play session, with small rewards appropriate to their frequency.

Project translation:
- Daily board: three objectives that are achievable during ordinary play and are role/map-neutral.
- Weekly board: higher quantities, flexible selection and a meaningful completion bonus.
- Specialist mastery: a long-term role contract that does not gate weekly rewards.
- Prestige and CareerLevel: long-horizon achievements and identity, not mandatory grind gates.

### Virtual economy

Roblox Creator Hub's [Balance Virtual Economies](https://create.roblox.com/docs/production/game-design/balance-virtual-economies) emphasizes data-driven resource planning, expected-impact estimation and resource sinks. It specifically advises tracking who buys what, what earns currency, how much is earned versus purchased, and whether earned or purchased resources are spent on an item. It also warns that an unestimated event influx can create a surplus that devalues the currency.

Project translation:
- Salvage sources are explicit and capped where required.
- Cosmetic purchase is the initial primary sink.
- No Robux-purchased Salvage packs are introduced in this design.
- Record earned-Salvage purchases separately from Robux-funded copy grants.
- Tune source rates from actual wallet distribution, sink conversion, item acquisition and retention rather than assumptions.

### Economy and custom analytics

Roblox [Economy Events](https://create.roblox.com/docs/production/analytics/economy-events) exposes source/sink and wallet views. Its documented transaction types include Gameplay, TimedReward, Shop and IAP. Economy events are server-only and published-game only; they cannot be sent from Studio. [Custom Events](https://create.roblox.com/docs/production/analytics/custom-events) are also server-side and published-game only.

Project translation:
- Log all Salvage sources and sinks from the server after durable mutations.
- Use Gameplay for match/quest/level sources, Shop for cosmetic sinks, and IAP only for the real Robux purchase path where appropriate.
- Attach low-cardinality custom fields such as SourceId, QuestId, CosmeticCategory, AcquisitionRoute, PrestigeBand and Role.
- Use a mocked analytics interface in Studio; verify real events in a published private test.

### Persistence, transactions and security

Roblox [Data Stores](https://create.roblox.com/docs/cloud-services/data-stores) are cross-session/cross-place persistent storage. Roblox documents that UpdateAsync callbacks cannot yield, and UpdateAsync is preferable where concurrent writers may touch the same key. The [client-server security guidance](https://create.roblox.com/docs/scripting/security/client-server-boundary) requires server-side validation for client-triggered state-changing requests. [Developer Products](https://create.roblox.com/docs/production/monetization/developer-products) are designed for repeatable purchases and require ProcessReceipt; the MarketplaceService reference says the receipt handler should be registered once in a server Script for all products.

Project translation:
- PlayerDataService is the sole writer for profile state.
- A Salvage shop purchase must atomically debit and add the item copy.
- A Developer Product receipt must durably grant one copy per unique PurchaseId.
- A match result must not grant XP, currency or quest progress twice.
- No DataStore callback may yield, invoke remotes, send analytics or perform side effects.
- No client may submit its own balance, price, reward, XP, level, role, quest progress or receipt claim.

## 3. Existing project research cross-reference

| Existing record | Relevant finding | Use in this design |
|---|---|---|
| [[Research/2026-12-26 Player Retention Evidence Atlas and Ruined Season Measurement Plan]] | D1/D7/D30 must use first-play cohorts; role and group return matter for asymmetric multiplayer | Measure return behavior by cohort, role, device and party state; do not claim retention uplift from quest completion |
| [[Research/Retention Data Dictionary and Instrumentation Blueprint]] | Full discovery-to-first-action-to-return funnel and player cohort definitions | Add progression, quest and shop funnel events without confusing them with retention |
| [[Research/Player Retention Intelligence - Metrics and Playbook]] | Do not optimize raw session time through forced waits or AFK rewards | Keep playtime grants small and capped; no forced lobby dwell or login streak |
| [[Research/Top 50 Roblox Experiences - Comparative Database]] | High-visibility experiences use collections, social identity, long progression, trading and replayable loops; public signals are not private retention data | Build identity and earned collection goals; do not copy a competitor's exact economy or assume its conversion rates |
| [[Research/2026-12-26 Maximum Research Swarm Synthesis]] | Match lifecycle reliability, co-play, first-session clarity and measurement quality are P0; creative ranks are not measured preference | Integrate progression at finalized match results; keep UX clear and test outcomes |
| [[Architecture/2026-12-26 P1 Monetization Analytics Privacy and Operations Reconciliation]] | Product mapping, receipts, durable grants, support and event integrity require distinct ownership | Keep EconomyService and PlayerDataService boundaries explicit |
| [[Architecture/Roblox Platform Services and Production Architecture]] | DataStore, MemoryStore, MessagingService, MarketplaceService and server memory have different lifetimes | Store persistent wallet/level/quest progress in PlayerDataService; keep active match timers in server memory |
| [[Research/2026-12-27 AI Coding Reliability and Roblox Studio MCP Execution Protocol]] | AI agents need bounded changes, tool-context validation, explicit acceptance checks and independent verification | Codex handoff uses dependency order, contract tests and a separate hostile review |

Competitor database interpretation is deliberately high-level. The corpus records collection, trading, mastery and social identity as recurring design patterns, but public product visibility cannot reveal competitors' private D1/D7/D30 retention, conversion or wallet supply. No competitor currency rate is copied into Ruined Season.

## 4. Source audit — actual Afterlife branch

Inspected repository: enginejank-arch/Afterlife  
Inspected branch: feature/ruined-season-junction-shop-area-sync

Findings from the inspected files:
- src/server/Services/PlayerDataService.lua: schema v2; current fields include Currency, Experience, Level, OwnedCosmetics, EquippedCosmetics, RewardTransactions, Receipts and SessionLock; per-user serialized mutations and fenced profile leases are present.
- src/server/Services/MonetizationService.lua: one ProcessReceipt owner and versioned grant validation; Developer Product grants still use a CosmeticId/ownership shape that must migrate to copy quantities.
- src/server/Services/ShopService.lua: snapshot, equip and purchase path is built around Pass mapping and OwnedCosmetics[CosmeticId] == true; the Salvage route does not exist.
- src/server/Services/MonetizationCatalog.lua: CommerceEnabled = false; DeveloperProducts and GamePasses are empty.
- src/server/Services/CosmeticCatalog.lua: 18 internal planning entries remain Draft.
- src/client/ShopController.client.lua: a substantial shop shell exists, but its purchase path and owned-state rendering are not the new dual-route copy economy.
- src/server/Services/RewardService.lua: match reward orchestration exists, but the approved RewardPolicy is still a dependency and the full MatchPlace runtime integration remains incomplete according to the repository README.
- No implemented PrestigeService, QuestService, Salvage economy, role-neutral quest board or continuous CareerLevel flex system is established by the inspected branch.

**Branch warning:** the source repository's default main branch is older than the inspected shop feature branch. Codex must check the active PR and current Studio/Rojo state before editing; never assume the default branch is authoritative.

## 5. Proposed design hypotheses, not observed facts

- A 100× default-Robux-to-Salvage price anchor creates a clear dual-route comparison and predictable per-SKU values.
- Quest completion should account for most dependable weekly Salvage. Playtime and level-ups remain slow capped supplements.
- A regular player who completes dailies on most active days and three weekly objectives should reach the first Level 100 in roughly 7–8 weeks under the planning XP assumption; frequent players may do so in roughly 5–6 weeks. These are scenario estimates, not predictions.
- A 10-Threat assignment long contract is a better fit than a mandatory weekly quest while role assignment distribution is not measured.
- Prestige rewards should be account-bound profile/lobby presentation, not death-loss cosmetic copies, to keep milestone achievement durable.

All hypotheses require telemetry and controlled adjustments before they become measured product conclusions.

## 6. Research-to-implementation gates

1. Validate the active source branch, Rojo mappings, Studio places and profile schema before schema changes.
2. Approve one profile migration from schema v2 to the new version; preserve every legacy balance, receipt, reward ledger and copy record.
3. Finalize immutable match participant summaries and reward definition version before adding quest progress.
4. Implement and test atomic Salvage purchase, idempotent Developer Product receipt grant, match reward, quest reward, level-up and prestige mutations.
5. Verify the UI from the server's committed profile snapshot; test all device input modes.
6. Publish to a private test place to verify economy/custom analytics, since Roblox does not emit these events from Studio.
7. Tune from a mature sample: D1/D7/D30, match completion, quest acceptance/completion, Salvage sources/sinks, average wallets, acquisition route, purchase frequency, role distribution, prestige adoption and item loss/trade rates.

## 7. External source register

- Roblox Creator Hub — [Introduction to Quest Design](https://create.roblox.com/docs/production/game-design/introduction-to-quest-design)
- Roblox Creator Hub — [Balance Virtual Economies](https://create.roblox.com/docs/production/game-design/balance-virtual-economies)
- Roblox Creator Hub — [Economy Events](https://create.roblox.com/docs/production/analytics/economy-events)
- Roblox Creator Hub — [Custom Events](https://create.roblox.com/docs/production/analytics/custom-events)
- Roblox Creator Hub — [Data Stores](https://create.roblox.com/docs/cloud-services/data-stores)
- Roblox Creator Hub — [Securing the Client-Server Boundary](https://create.roblox.com/docs/scripting/security/client-server-boundary)
- Roblox Creator Hub — [Developer Products](https://create.roblox.com/docs/production/monetization/developer-products)
- Roblox Creator Hub — [Leaderboards](https://create.roblox.com/docs/players/leaderboards)
