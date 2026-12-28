# Ruined Season — implementation and PR inventory

**Canonical repository:** `enginejank-arch/obsidian-afterlife`
**Canonical baseline inspected:** `main` @ `4708b13408afeca81df7b5400bbcb4c058093a0c`
**Integrated release gate:** [issue #105](https://github.com/enginejank-arch/obsidian-afterlife/issues/105)
**Derived executable repository:** `enginejank-arch/Afterlife`; subordinate to the canonical vault.
**Evidence rule:** all PRs below were open and draft at the inspected snapshot. Mergeability is a GitHub snapshot, not proof of semantic correctness or successful tests.

## Canonical Obsidian implementation PRs

| PR | Branch | Base | Changed files | GitHub state | Workstream / dependency | Next action |
|---|---|---|---:|---|---|---|
| [#90](https://github.com/enginejank-arch/obsidian-afterlife/pull/90) | `owner/od-065-lobby-match-population-2026-12-27` | main at `af733d6` | 13 | Dirty/conflicting | Lobby capacity and match population | Reconcile patch against current main; do not merge as-is |
| [#91](https://github.com/enginejank-arch/obsidian-afterlife/pull/91) | `feat/od-067-party-matchmaking-continuity-2026-12-27` | #90 head `5731129` | 18 | Clean, stacked | Party/continuity contract; depends on #90 | Preserve stack; reconcile OD-070 before implementation |
| [#92](https://github.com/enginejank-arch/obsidian-afterlife/pull/92) | `feat/od-069-unified-lobby-matchmaking-2026-12-27` | #91 head `f3d399c` | 18 | Clean, stacked; proposal unapproved | OD-069 unified population-first proposal | Do not merge or implement OD-069 without approval |
| [#93](https://github.com/enginejank-arch/obsidian-afterlife/pull/93) | `feat/ruined-season-group-integrity-matchmaking` | main at `af733d6` | 31 | Dirty/conflicting | Durable queue, group integrity and capacity | Reconcile against #90/#91 and current main; inspect every changed file |
| [#99](https://github.com/enginejank-arch/obsidian-afterlife/pull/99) | `feature/ruined-season-five-map-runtime-foundation-rebased` | main at `b4d77e6` | 19 | Dirty/conflicting | Five-map catalog, manifests, compiler, MapLoader | Compare with #102 and current map contracts; preserve provenance |
| [#101](https://github.com/enginejank-arch/obsidian-afterlife/pull/101) | `feature/five-map-gameplay-runtime-wave-01` | #99 head `6c7dc6d` | 11 | Clean, stacked | Greybox templates, threat rigs/controllers, hazards/interactions/escape | Review after #99 reconciliation; prototype-only until Studio acceptance |
| [#102](https://github.com/enginejank-arch/obsidian-afterlife/pull/102) | `codex/rs-od065-canonical-source-sync-v3` | main at `899e85c` | 36 | Dirty/conflicting | Matchmaking/shop source synchronization; overlaps #99 and other streams | Three-way reconcile against current main and preserve store ownership |
| [#103](https://github.com/enginejank-arch/obsidian-afterlife/pull/103) | `feat/ruined-season-gameplay-transactions-foundation` | current main `4708b13` | 6 | Clean | Inventory/resource/crafting/shelter/trusted interaction foundation | Review service contracts and tests; compose only through MatchPlace owner |
| [#104](https://github.com/enginejank-arch/obsidian-afterlife/pull/104) | `codex/rs-full-launch-catalog-gate` | main at `eb33f53` | 1 | Clean, stale base | Complete V1 launch catalog release gate | Rebase only if needed; preserve designated store-agent ownership |
| [#106](https://github.com/enginejank-arch/obsidian-afterlife/pull/106) | `codex/ruined-season-project-harness` | current main `4708b13` | 21 | Clean; CI passed | Codex harness, project docs, eight skills, structural validation | Review/merge independently when ready |
| [#107](https://github.com/enginejank-arch/obsidian-afterlife/pull/107) | `docs/ruined-season-party-threat-eligibility` | current main `4708b13` | 1 | Clean; documentation-only, no runtime checks | OD-070 owner clarification | Review/merge decision record before dependent role/party changes |
| [#108](https://github.com/enginejank-arch/obsidian-afterlife/pull/108) | `docs/od070-party-role-contract-reconciliation` | #91 head `f3d399c` | 4 | Open; mergeability pending | PartyService, party matchmaking and continuity contracts | Preserve #91 stack; clarifies initial role selection vs active Survivor-only backfill |
| [#109](https://github.com/enginejank-arch/obsidian-afterlife/pull/109) | `codex/rs-od070-party-role-runtime` | #102 head `ab4cd3f` | 10 | Clean; draft child | PartyService, MatchmakingPolicy, MatchService, RoleService, tests and policy contract | Preserve #102 stack; #115 completes remaining queue/backend gates; Studio run pending |
| [#111](https://github.com/enginejank-arch/obsidian-afterlife/pull/111) | `docs/od060-v1-lobby-map-bootstrap-contracts` | #107 head `ac5218e` | 4 | Clean; draft child | LobbyService, MatchPlaceBootstrap, MapLoader and MapVoteService contracts | Preserve #107 stack; review exact MapId propagation and underfilled start boundary |
| [#112](https://github.com/enginejank-arch/obsidian-afterlife/pull/112) | `docs/od070-five-map-portfolio-approval-reconciliation` | #99 head `6c7dc6d` | 2 | Clean; draft child | Five-map portfolio and matchmaking architecture | Preserve #99 stack; names/pairings approved, detailed content and RuntimeReady remain gated |
| [#114](https://github.com/enginejank-arch/obsidian-afterlife/pull/114) | `docs/od060-matchmaking-fill-config-reconciliation` | #90 head `5731129` | 2 | Draft child; mergeability pending | MultiplayerConfig and LobbyPolicy API contracts | Records OD-060 12/30 fill values; schema integration remains issue #113 |
| [#115](https://github.com/enginejank-arch/obsidian-afterlife/pull/115) | `codex/rs-config-schema-and-party-admission` | #109 head `b418f0c` | 16 | Draft child; mergeability pending | Config schema, queue repository, MatchBackend, service consumers and tests | Align #102 with #90 schema; closes Party role filters; Studio run pending |
| [#116](https://github.com/enginejank-arch/obsidian-afterlife/pull/116) | `codex/rs-od060-fill-config` | #90 head `5731129` | 1 | Draft child; mergeability pending | MultiplayerConfig source | Adds preferred 12 and 30-second fill validation; integrate with #115 |

### Canonical branch observations

- #90 and #93 are dirty against their recorded bases. #91 and #92 are stacked on #90/#91 respectively; #92 contains OD-069 and remains unapproved.
- #99 and #102 are dirty and both touch the shared five-map/matchmaking source surface. Do not resolve by selecting one entire branch wholesale.
- #101 is a child of #99 and must be reconciled with its parent before integration.
- #103 is based on the inspected current main SHA and is clean; this is the strongest isolated gameplay transaction tranche.
- #104 is clean but its base SHA predates current main.
- #106's expanded structural workflow completed successfully. #107 is the owner decision record; #108 reconciles the party contract stack; #109 implements the source behavior on top of #102. Keep both child PRs stacked on their declared parents.

## Older open derived slices requiring reconciliation

| PR | Branch | Base | Files | State | Disposition |
|---|---|---|---:|---|---|
| [#1](https://github.com/enginejank-arch/Afterlife/pull/1) | `feature/client-lobby-ui-v1` | main at `abf5cd8` | 2 | Open; mergeability unknown | First client lobby slice; overlaps #13's `AfterlifeClient.client.lua`; treat as historical/prototype and compare only if unique behavior is still needed |
| [#6](https://github.com/enginejank-arch/Afterlife/pull/6) | `feature/ruined-season-five-map-runtime-foundation` | main at `c3ead1c` | 4 | Open; mergeability unknown | Early five-map registry; overlaps #14 on MapCatalog/MapLoader/RoleService and #13 on MapVoteService; do not merge independently |

## Derived executable repository PRs

These branches contain implementation work, not a higher-authority specification. Their patches must be reconciled back into the canonical vault source.

| PR | Branch | Base relationship | Files | State | Workstream |
|---|---|---|---:|---|---|
| [#5](https://github.com/enginejank-arch/Afterlife/pull/5) | `feature/ruined-season-junction-shop-v1` | main, stale base | 13 | Clean | Store foundation; designated store agent |
| [#7](https://github.com/enginejank-arch/Afterlife/pull/7) | `feature/ruined-season-junction-shop-area-sync` | #5 | 11 | Clean | Junction storefront/previews; store agent |
| [#10](https://github.com/enginejank-arch/Afterlife/pull/10) | `codex/rs-od065-queue-shop-integration-v3` | #7 | 29 | Clean | Durable queue + shop-compatible integration |
| [#12](https://github.com/enginejank-arch/Afterlife/pull/12) | `codex/rs-production-lobby-client-architecture` | #10 | 1 | Unknown | Lobby client architecture |
| [#13](https://github.com/enginejank-arch/Afterlife/pull/13) | `codex/rs-production-lobby-client-runtime` | #12 | 18 | Clean | Lobby client/navigation/shop bridge |
| [#14](https://github.com/enginejank-arch/Afterlife/pull/14) | `implementation/five-map-runtime-registration` | main, stale base | 23 | Clean | Five-map runtime registration/effects |
| [#15](https://github.com/enginejank-arch/Afterlife/pull/15) | `codex/rs-party-queue-admission` | #10 | 7 | Clean | Party-scoped queue admission |
| [#16](https://github.com/enginejank-arch/Afterlife/pull/16) | `implementation/five-map-greybox-authoring` | #10 | 8 | Clean | Five-map greybox authoring/validation |
| [#17](https://github.com/enginejank-arch/Afterlife/pull/17) | `codex/rs-matchplace-runtime-composition` | #15 | 8 | Clean | MatchPlace readiness gate |
| [#18](https://github.com/enginejank-arch/Afterlife/pull/18) | `codex/rs-durable-results-repository` | #17 | 4 | Clean | Durable results repository |
| [#19](https://github.com/enginejank-arch/Afterlife/pull/19) | `codex/rs-results-reward-integration` | #18 | 17 | Clean | Results/rewards/returns |
| [#20](https://github.com/enginejank-arch/Afterlife/pull/20) | `codex/rs-five-map-catalog-contract` | #13 | 2 | Clean | Lobby/map identity contract |
| [#21](https://github.com/enginejank-arch/Afterlife/pull/21) | `codex/rs-three-map-manifest-authoring` | #16 | 16 | Clean | Five manifests and greybox validation |
| [#22](https://github.com/enginejank-arch/Afterlife/pull/22) | `codex/rs-lobby-map-vote-sync` | #20 | 3 | Clean | Authoritative map-vote snapshot sync |
| [#23](https://github.com/enginejank-arch/Afterlife/pull/23) | `codex/rs-shop-area-placement-safety` | #22 | 4 | Clean | Safe Junction storefront placement |
| [#24](https://github.com/enginejank-arch/Afterlife/pull/24) | `codex/rs-matchplace-five-map-loader-contract` | #17 | 5 | Clean | MatchPlace five-map loader/spawn contract |
| [#25](https://github.com/enginejank-arch/Afterlife/pull/25) | `codex/rs-matchplace-gameplay-transaction-port` | #24 | 6 | Clean | Ported inventory/resource/crafting/shelter services |
| [#26](https://github.com/enginejank-arch/Afterlife/pull/26) | `codex/rs-matchplace-results-return-port` | #25 | 20 | Clean | Results/rewards/return/requeue integration |
| [#27](https://github.com/enginejank-arch/Afterlife/pull/27) | `codex/rs-matchplace-shutdown-coordinator` | #26 | 4 | Clean | Single-owner shutdown coordinator |
| [#28](https://github.com/enginejank-arch/Afterlife/pull/28) | `codex/rs-centralized-shutdown-wiring` | #27 | 5 | Clean | Wires shutdown coordinator into both bootstraps |
| [#29](https://github.com/enginejank-arch/Afterlife/pull/29) | `codex/rs-profile-shutdown-failure-propagation` | #28 | 9 | Clean | Preserves unresolved profile mutation queues/lease-release failures; one profile lease release owner |
| [#30](https://github.com/enginejank-arch/Afterlife/pull/30) | `codex/rs-result-builder-validator` | #29 | 6 | Clean | Adds immutable ResultBuilder/ResultValidator; corrects readiness dependency to PartyContinuityPolicy |
| [#31](https://github.com/enginejank-arch/Afterlife/pull/31) | `codex/rs-return-destination-policy` | #30 | 4 | Clean | Adds deterministic allowlisted ReturnDestinationPolicy using configured LobbyPlaceId |

### Derived branch-stack map

```text
Store / queue:
#5 → #7 → #10 → #15 → #17 → #18 → #19
                    └→ #16 → #21
#10 → #12 → #13 → #20 → #22 → #23
#14 (separate map runtime branch)

MatchPlace:
#17 → #24 → #25 → #26 → #27 → #28 → #29 → #30 → #31
```

All listed derived PRs are open drafts at the inspected snapshot. #1 and #6 are older overlapping slices; #5–#31 form the active implementation chains. "Clean" means GitHub reported no merge conflict against the declared base; it does not mean the PR is safe to merge without respecting its parent stack.

## Cross-branch contract blocker

PR #90 and PR #102 use incompatible MultiplayerConfig field names for the same owner-approved lobby/match bounds. PR #115 aligns the #102 consumers to the #90 explicit field names; PR #116 adds the preferred-12/30-second fill fields to #90. Issue [#113](https://github.com/enginejank-arch/obsidian-afterlife/issues/113) remains open until both stacks are integrated and all consumers/tests pass. Do not merge the branches independently or add aliases without equality validation and a migration plan.

## Ownership and integration rules

- **Store/catalog/purchase:** designated store agent owns PRs #5/#7 and all SKU, pricing, product, purchase and entitlement internals. Other workstreams consume interfaces only.
- **Lobby/client:** WS-03/WS-07 integration; preserve #12/#13/#20/#22/#23 stack.
- **Maps:** WS-02 owns map content; shared catalog/loader needs one integration owner. Preserve #14 and #16/#21 as distinct source lines until semantic comparison is complete.
- **Matchmaking:** WS-03 owns queue/party/dispatch; reconcile canonical #90–#93 with derived #10/#15.
- **MatchPlace:** WS-01 owns composition and readiness; preserve #17/#24–#28 ancestry.
- **Transactions:** WS-05 owns service internals; reconcile canonical #103 with derived #25.
- **Results/returns:** WS-06 owns aggregate and return lifecycle; reconcile #18/#19/#26.
- **No merge order is authorized by this inventory.** First compare patches, contract versions, tests and ancestry; then propose an explicit integration order.

## Known evidence gaps

- PR test files and static checks are not equivalent to executed Luau/Studio tests.
- The issue #105 update records all five maps still non-runtime-ready and MatchPlace composition incomplete.
- No evidence in this repository snapshot establishes production map playability, live multiplayer, real commerce, publishing or release readiness.
