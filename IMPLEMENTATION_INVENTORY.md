# Ruined Season — implementation and PR inventory

**Canonical repository:** `enginejank-arch/obsidian-afterlife`
**Canonical baseline inspected:** `main` @ `4708b13408afeca81df7b5400bbcb4c058093a0c`; current main head `378a8efbd5e32c89534a02089c48b630fc64d221` is a revert-only commit with the same tree
**Integrated release gate:** [issue #105](https://github.com/enginejank-arch/obsidian-afterlife/issues/105)
**Derived executable repository:** `enginejank-arch/Afterlife`; subordinate to the canonical vault.
**Evidence rule:** all PRs below were open at the inspected snapshot; draft status and mergeability are recorded individually where known. GitHub mergeability is not proof of semantic correctness or successful tests.

## Active launch issue register

### Canonical Obsidian

| Issue | Responsibility | Current evidence / dependency | Status |
|---|---|---|---|
| [#94](https://github.com/enginejank-arch/obsidian-afterlife/issues/94) | OD-065/066 group-integrity matchmaking umbrella | Draft PR #93 supplies allocator/composite V2 foundations; PR #102 supplies party groups and queue primitives | Open; integration required |
| [#95](https://github.com/enginejank-arch/obsidian-afterlife/issues/95) | Durable cross-server queue, atomic reservations and dispatch outbox | PR #119 implements Q_GLOBAL FormingMatch create/append/reservation primitives; PR #121 implements PartyService group-scoped M_ transfer; PR #118 defines the v2 worker contract | Open; worker orchestration, MessagingService polling, recovery and Studio verification remain |
| [#96](https://github.com/enginejank-arch/obsidian-afterlife/issues/96) | MatchPlace runtime composition and admission | Canonical bootstrap does not compose MatchRuntimeService/MatchService/RoleService/MapLoader/ObjectiveService; derived ports are not canonical | Open; critical launch blocker |
| [#105](https://github.com/enginejank-arch/obsidian-afterlife/issues/105) | Integrated V1 launch gate and complete player journey | Five maps, lobby routing, gameplay, results/returns and complete shop; derived stack reports 28/40 structural modules, 12 missing | Open; release gate |
| [#110](https://github.com/enginejank-arch/obsidian-afterlife/issues/110) | Provision verified Codex/Roblox test environment | Codex checkout, pinned toolchain, Studio, staging place IDs, multi-client/multiserver and service access | Open; external environment blocker |
| [#113](https://github.com/enginejank-arch/obsidian-afterlife/issues/113) | Reconcile MultiplayerConfig field names across #90/#102 | Contract PR #114; source alignment PRs #115/#116; candidate schemas align but stacks remain separate | Open; integration/verification pending |

### Derived Afterlife

| Issue | Responsibility | Related implementation | Authority |
|---|---|---|---|
| [#3](https://github.com/enginejank-arch/Afterlife/issues/3) | Five-map lobby, party integrity and matchmaking | PRs #10, #14–#16, #20–#22; canonical dependencies #94/#95 | Derived export only |
| [#4](https://github.com/enginejank-arch/Afterlife/issues/4) | Shop, catalog and durable purchase ownership | PRs #5/#7/#10/#23; store agent owns internals; canonical gate #105/#104 | Derived export only |
| [#11](https://github.com/enginejank-arch/Afterlife/issues/11) | Production lobby client/navigation | PRs #12/#13/#20/#22; canonical lobby/MapId contracts #111 | Derived export only |

Issue #79 is a vault corpus/organization audit, not a V1 gameplay launch issue; preserve its work separately without folding it into the release gate.

## Canonical Obsidian implementation PRs

| PR | Branch | Head SHA | Base ref @ SHA | Changed files | GitHub state | Workstream / dependency | Next action |
|---|---|---|---:|---|---|---|
| [#90](https://github.com/enginejank-arch/obsidian-afterlife/pull/90) | `owner/od-065-lobby-match-population-2026-12-27` | `573112908826f5f5eb7a8a27bbf2f1aa5d99588c` | `main` @ `af733d688487c192bb5cc398520d95bec2df9e63` | 13 | Dirty/conflicting | Lobby capacity and match population | Reconcile patch against current main; do not merge as-is |
| [#91](https://github.com/enginejank-arch/obsidian-afterlife/pull/91) | `feat/od-067-party-matchmaking-continuity-2026-12-27` | `f3d399cdc72159e2b61c0acd9a66b78fd9c0c8b5` | `owner/od-065-lobby-match-population-2026-12-27` @ `573112908826f5f5eb7a8a27bbf2f1aa5d99588c` | 18 | Clean, stacked | Party/continuity contract; depends on #90 | Preserve stack; reconcile OD-070 before implementation |
| [#92](https://github.com/enginejank-arch/obsidian-afterlife/pull/92) | `feat/od-069-unified-lobby-matchmaking-2026-12-27` | `3f361ed4b4a3b43fb8511d399379551eae468bf3` | `feat/od-067-party-matchmaking-continuity-2026-12-27` @ `f3d399cdc72159e2b61c0acd9a66b78fd9c0c8b5` | 18 | Clean, stacked; proposal unapproved | OD-069 unified population-first proposal | Do not merge or implement OD-069 without approval |
| [#93](https://github.com/enginejank-arch/obsidian-afterlife/pull/93) | `feat/ruined-season-group-integrity-matchmaking` | `fade6fd16d0b1def6ad9e35e5575722f51a1a1ca` | `main` @ `af733d688487c192bb5cc398520d95bec2df9e63` | 31 | Dirty/conflicting | MatchmakingAllocator, CompositeMatchTransfer V2, MatchCoordinator, MatchRecordRepository V2, MatchArrivalService; whole-lobby queue adapter; overlaps #102 | Preserve V2/allocator source; adapt to PartyService groups and Q_GLOBAL; do not merge wholesale |
| [#99](https://github.com/enginejank-arch/obsidian-afterlife/pull/99) | `feature/ruined-season-five-map-runtime-foundation-rebased` | `6c7dc6de9aaaf84be6e463f310f701a4d431148c` | `main` @ `b4d77e6108904add0b414058196cacb7f40bceb6` | 19 | Dirty/conflicting | Five-map catalog, manifests, compiler, MapLoader | Compare with #102 and current map contracts; preserve provenance |
| [#101](https://github.com/enginejank-arch/obsidian-afterlife/pull/101) | `feature/five-map-gameplay-runtime-wave-01` | `e262c0a91728fb70111cc01df0d7b2672aa7f4d8` | `feature/ruined-season-five-map-runtime-foundation-rebased` @ `6c7dc6de9aaaf84be6e463f310f701a4d431148c` | 11 | Clean, stacked | Greybox templates, threat rigs/controllers, hazards/interactions/escape | Review after #99 reconciliation; prototype-only until Studio acceptance |
| [#102](https://github.com/enginejank-arch/obsidian-afterlife/pull/102) | `codex/rs-od065-canonical-source-sync-v3` | `ab4cd3fa9b621a6d60a4c86bbfa2a12ba9971133` | `main` @ `899e85c5f43f64d26cc081be4f7243d2ef23fe6a` | 36 | Dirty/conflicting | PartyService, Q_GLOBAL queue repository, MatchmakingPolicy, five-map identity and store source sync; no MatchmakingQueueService worker or composite V2 integration | Reconcile with #93 allocator/transfer V2 and #99 maps; preserve store ownership; do not merge wholesale |
| [#103](https://github.com/enginejank-arch/obsidian-afterlife/pull/103) | `feat/ruined-season-gameplay-transactions-foundation` | `2fdfe1c645910024a07e850f8fec329f7d275f2e` | `main` @ `4708b13408afeca81df7b5400bbcb4c058093a0c` | 6 | Clean | Inventory/resource/crafting/shelter/trusted interaction foundation | Review service contracts and tests; compose only through MatchPlace owner |
| [#104](https://github.com/enginejank-arch/obsidian-afterlife/pull/104) | `codex/rs-full-launch-catalog-gate` | `09b900bd8aa7c7f3593b2ed4c64d82761a77288f` | `main` @ `eb33f5373e7b9e23028d047360cb366ffe0a5bdd` | 1 | Clean; stale base | Complete V1 launch catalog release gate | Rebase only if needed; preserve designated store-agent ownership |
| [#106](https://github.com/enginejank-arch/obsidian-afterlife/pull/106) | `codex/ruined-season-project-harness` | `self-updating; see live PR #106 head` | `main` @ `4708b13408afeca81df7b5400bbcb4c058093a0c` | 21 | Clean; CI passed | Codex harness, project docs, eight skills, structural validation | Review/merge independently when ready |
| [#107](https://github.com/enginejank-arch/obsidian-afterlife/pull/107) | `docs/ruined-season-party-threat-eligibility` | `ac5218eba130ebb28716e499c685a9725c507a12` | `main` @ `4708b13408afeca81df7b5400bbcb4c058093a0c` | 1 | Clean; documentation-only, no runtime checks | OD-070 owner clarification | Review/merge decision record before dependent role/party changes |
| [#108](https://github.com/enginejank-arch/obsidian-afterlife/pull/108) | `docs/od070-party-role-contract-reconciliation` | `216a4c8b86784ef9c3817ec2b71ed7fa26c98c3c` | `feat/od-067-party-matchmaking-continuity-2026-12-27` @ `f3d399cdc72159e2b61c0acd9a66b78fd9c0c8b5` | 4 | Clean, stacked; draft | PartyService, party matchmaking and continuity contracts | Preserve #91 stack; clarifies initial role selection vs active Survivor-only backfill |
| [#109](https://github.com/enginejank-arch/obsidian-afterlife/pull/109) | `codex/rs-od070-party-role-runtime` | `b418f0c1d66d40f2721562cd2d68bbd47cad7de9` | `codex/rs-od065-canonical-source-sync-v3` @ `ab4cd3fa9b621a6d60a4c86bbfa2a12ba9971133` | 10 | Clean, stacked; draft | PartyService, MatchmakingPolicy, MatchService, RoleService, tests and policy contract | Preserve #102 stack; #115 completes remaining queue/backend gates; Studio run pending |
| [#111](https://github.com/enginejank-arch/obsidian-afterlife/pull/111) | `docs/od060-v1-lobby-map-bootstrap-contracts` | `607eb681f7f952cf61250b8e2971bb83d5138197` | `docs/ruined-season-party-threat-eligibility` @ `ac5218eba130ebb28716e499c685a9725c507a12` | 4 | Clean, stacked; draft | LobbyService, MatchPlaceBootstrap, MapLoader and MapVoteService contracts | Preserve #107 stack; review exact MapId propagation and underfilled start boundary |
| [#112](https://github.com/enginejank-arch/obsidian-afterlife/pull/112) | `docs/od070-five-map-portfolio-approval-reconciliation` | `53fe75e4491cde028d16d54173f99c9cbe395f0c` | `feature/ruined-season-five-map-runtime-foundation-rebased` @ `6c7dc6de9aaaf84be6e463f310f701a4d431148c` | 2 | Clean, stacked; draft | Five-map portfolio and matchmaking architecture | Preserve #99 stack; names/pairings approved, detailed content and RuntimeReady remain gated |
| [#114](https://github.com/enginejank-arch/obsidian-afterlife/pull/114) | `docs/od060-matchmaking-fill-config-reconciliation` | `b005811ea9dcbfb4271506e2b8d355c8ec7f5d96` | `owner/od-065-lobby-match-population-2026-12-27` @ `573112908826f5f5eb7a8a27bbf2f1aa5d99588c` | 2 | Clean, stacked; draft | MultiplayerConfig and LobbyPolicy API contracts | Records OD-060 12/30 fill values; source alignment PRs #115/#116 pending integration |
| [#115](https://github.com/enginejank-arch/obsidian-afterlife/pull/115) | `codex/rs-config-schema-and-party-admission` | `b45d010f7d8ce37c64e91074596b834072c80dcc` | `codex/rs-od070-party-role-runtime` @ `b418f0c1d66d40f2721562cd2d68bbd47cad7de9` | 16 | Clean, stacked; draft | Config schema, queue repository, MatchBackend, service consumers and tests | Align #102 with #90 schema; closes Party role filters; Studio run pending |
| [#116](https://github.com/enginejank-arch/obsidian-afterlife/pull/116) | `codex/rs-od060-fill-config` | `e88cbe5b706a7323fc9a436cfd2561809a35c512` | `owner/od-065-lobby-match-population-2026-12-27` @ `573112908826f5f5eb7a8a27bbf2f1aa5d99588c` | 1 | Clean, stacked; draft | MultiplayerConfig source | Adds preferred 12 and 30-second fill validation; integrate with #115 |
| [#118](https://github.com/enginejank-arch/obsidian-afterlife/pull/118) | `codex/rs-party-group-queue-contract-v2` | `eabe613e53b754c0541b09af1c8c31e7faebbe8b` | `codex/rs-config-schema-and-party-admission` @ `b45d010f7d8ce37c64e91074596b834072c80dcc` | 3 | Clean, stacked; draft | PartyService queue worker v2, durable FormingMatch index/append, group-scoped composite transfer contracts | PRs #119/#121 implement repository and transfer adapter; implement queue worker against v2 contract |
| [#119](https://github.com/enginejank-arch/obsidian-afterlife/pull/119) | `codex/rs-forming-match-index-append` | `7ac32f74500c2c81756ace8b4c5f4b924f7cc244` | `codex/rs-party-group-queue-contract-v2` @ `eabe613e53b754c0541b09af1c8c31e7faebbe8b` | 5 | Clean, stacked; draft | Q_GLOBAL FormingMatch create/append/reservation, revision fencing and five tests | Use repository primitives in queue worker; execute Luau/TestService/Studio verification |
| [#121](https://github.com/enginejank-arch/obsidian-afterlife/pull/121) | `codex/rs-party-group-composite-transfer` | `4f78a30c0c0ff6660d288d61bb0c1fd51cb67855` | `codex/rs-forming-match-index-append` @ `7ac32f74500c2c81756ace8b4c5f4b924f7cc244` | 12 | Clean, stacked; draft | M_ repository, PartyService group-scoped composite transfer, V1/V2 arrival, reserved-server API note and tests | Integrate with queue worker; execute Luau/TestService/Studio/teleport/multiserver verification |
| [#123](https://github.com/enginejank-arch/obsidian-afterlife/pull/123) | `codex/rs-queue-cancellation-and-allocator` | `cb525c01beb18240864dfe675058daaf517acc09` | `codex/rs-party-group-composite-transfer` @ `4f78a30c0c0ff6660d288d61bb0c1fd51cb67855` | 6 | Clean, stacked; draft | FormingMatch removal/cancellation, cohort-age recomputation, ready-reservation reads and allocator module | Implement worker, per-MapId orchestration, source lock/dispatch and recovery |

### Canonical branch observations

- #90 and #93 are dirty against their recorded bases. #91 and #92 are stacked on #90/#91 respectively; #92 contains OD-069 and remains unapproved.
- #99 and #102 are dirty and both touch the shared five-map/matchmaking source surface. Do not resolve by selecting one entire branch wholesale.
- #101 is a child of #99 and must be reconciled with its parent before integration.
- #103 is based on the inspected current main SHA and is clean; this is the strongest isolated gameplay transaction tranche.
- #104 is clean but its base SHA predates current main.
- #106's expanded structural workflow completed successfully. #107 is the owner decision record; #108 reconciles the party contract stack; #109 implements the source behavior on top of #102. Keep both child PRs stacked on their declared parents.

## Older open derived slices requiring reconciliation

| PR | Branch | Head SHA | Base ref @ SHA | Files | State | Disposition |
|---|---|---|---:|---|---|
| [#1](https://github.com/enginejank-arch/Afterlife/pull/1) | `feature/client-lobby-ui-v1` | `32e9f2d904914b605ec8b25518028ff4ed213b08` | `main` @ `abf5cd851a520ad7d12180227c202cf743e7fb2a` | 2 | Open; mergeability unknown | First client lobby slice; overlaps #13's `AfterlifeClient.client.lua`; historical/prototype pending unique-behavior comparison |
| [#6](https://github.com/enginejank-arch/Afterlife/pull/6) | `feature/ruined-season-five-map-runtime-foundation` | `818efd2540407264c1ca4db4ba198bafa9c0cd9a` | `main` @ `c3ead1ce57277879550c4d96e1f05c16aef8cee3` | 4 | Open; mergeability unknown | Early five-map registry; overlaps #14 on MapCatalog/MapLoader/RoleService and #13 on MapVoteService; do not merge independently |

## Derived executable repository PRs

These branches contain implementation work, not a higher-authority specification. Their patches must be reconciled back into the canonical vault source.

| PR | Branch | Head SHA | Base ref @ SHA | Files | State | Workstream |
|---|---|---|---:|---|---|
| [#5](https://github.com/enginejank-arch/Afterlife/pull/5) | `feature/ruined-season-junction-shop-v1` | `248c749d10308ceb12f387fd2665cc25f643546c` | `main` @ `e7d35f78ad0325d01692e7b378e129e588bd6e5c` | 13 | Clean; stale base | Store foundation; designated store agent |
| [#7](https://github.com/enginejank-arch/Afterlife/pull/7) | `feature/ruined-season-junction-shop-area-sync` | `bcfa87a236f6a97bf798f9ee6ca4305e53c44c42` | `feature/ruined-season-junction-shop-v1` @ `248c749d10308ceb12f387fd2665cc25f643546c` | 11 | Clean | Junction storefront/previews; store agent |
| [#10](https://github.com/enginejank-arch/Afterlife/pull/10) | `codex/rs-od065-queue-shop-integration-v3` | `6f631d3f7e237c0cd708a228ef3ba51d862580fc` | `feature/ruined-season-junction-shop-area-sync` @ `c35e1711de9833cc0eebd30e234fafe6574f111f` | 29 | Clean; base behind current #7 head | Durable queue + shop-compatible integration |
| [#12](https://github.com/enginejank-arch/Afterlife/pull/12) | `codex/rs-production-lobby-client-architecture` | `98dabada08082a9711a8ec5dd0cd79d43cfea171` | `codex/rs-od065-queue-shop-integration-v3` @ `439c7fb2f019e30a091d5f4602d55e4c1e8663e6` | 1 | Open; mergeability unknown; base behind current #10 head | Lobby client architecture |
| [#13](https://github.com/enginejank-arch/Afterlife/pull/13) | `codex/rs-production-lobby-client-runtime` | `057eb2c2a4215c1be37937fd6904505b06f19c71` | `codex/rs-production-lobby-client-architecture` @ `98dabada08082a9711a8ec5dd0cd79d43cfea171` | 18 | Clean | Lobby client/navigation/shop bridge |
| [#14](https://github.com/enginejank-arch/Afterlife/pull/14) | `implementation/five-map-runtime-registration` | `a0fc30dbce309a6777d81dc5a095f4b3af7dfa17` | `main` @ `12aa5186e3aef48711b1b958e531ff4893076037` | 23 | Clean; stale base | Five-map runtime registration/effects |
| [#15](https://github.com/enginejank-arch/Afterlife/pull/15) | `codex/rs-party-queue-admission` | `32033b0b318d4dc09e9501929f74ed13479e33fa` | `codex/rs-od065-queue-shop-integration-v3` @ `6f631d3f7e237c0cd708a228ef3ba51d862580fc` | 7 | Clean | Party-scoped queue admission |
| [#16](https://github.com/enginejank-arch/Afterlife/pull/16) | `implementation/five-map-greybox-authoring` | `01930339c25ceb065c74e8f9c4bc3eceb51b83c3` | `codex/rs-od065-queue-shop-integration-v3` @ `6f631d3f7e237c0cd708a228ef3ba51d862580fc` | 8 | Clean | Five-map greybox authoring/validation |
| [#17](https://github.com/enginejank-arch/Afterlife/pull/17) | `codex/rs-matchplace-runtime-composition` | `43bd6df364fbd3cd6c415cf5f6babaa3ac1a53a8` | `codex/rs-party-queue-admission` @ `32033b0b318d4dc09e9501929f74ed13479e33fa` | 8 | Clean | MatchPlace readiness gate |
| [#18](https://github.com/enginejank-arch/Afterlife/pull/18) | `codex/rs-durable-results-repository` | `8e5ce5b989b6c37592c9b5bd12c25dc7c8fd2e9c` | `codex/rs-matchplace-runtime-composition` @ `43bd6df364fbd3cd6c415cf5f6babaa3ac1a53a8` | 4 | Clean | Durable results repository |
| [#19](https://github.com/enginejank-arch/Afterlife/pull/19) | `codex/rs-results-reward-integration` | `f9544c6df6ce63194550c3d533870239d0f76d62` | `codex/rs-durable-results-repository` @ `8e5ce5b989b6c37592c9b5bd12c25dc7c8fd2e9c` | 17 | Clean | Results/rewards/returns |
| [#20](https://github.com/enginejank-arch/Afterlife/pull/20) | `codex/rs-five-map-catalog-contract` | `5abac87601416927139f7739e6c0a98cdcb856a2` | `codex/rs-production-lobby-client-runtime` @ `057eb2c2a4215c1be37937fd6904505b06f19c71` | 2 | Clean | Lobby/map identity contract |
| [#21](https://github.com/enginejank-arch/Afterlife/pull/21) | `codex/rs-three-map-manifest-authoring` | `92efc7b42a6d92a02b9b9416400ab1e131758505` | `implementation/five-map-greybox-authoring` @ `01930339c25ceb065c74e8f9c4bc3eceb51b83c3` | 16 | Clean | Five manifests and greybox validation |
| [#22](https://github.com/enginejank-arch/Afterlife/pull/22) | `codex/rs-lobby-map-vote-sync` | `253b9719026bee7b5de61ee2189a972367e09826` | `codex/rs-five-map-catalog-contract` @ `5abac87601416927139f7739e6c0a98cdcb856a2` | 3 | Clean | Authoritative map-vote snapshot sync |
| [#23](https://github.com/enginejank-arch/Afterlife/pull/23) | `codex/rs-shop-area-placement-safety` | `f671303617d9559cb437c2dfac41ed71fe1c0cab` | `codex/rs-lobby-map-vote-sync` @ `253b9719026bee7b5de61ee2189a972367e09826` | 4 | Clean | Safe Junction storefront placement |
| [#24](https://github.com/enginejank-arch/Afterlife/pull/24) | `codex/rs-matchplace-five-map-loader-contract` | `48f7180a33a57348f7a525a8f268a910d59a6008` | `codex/rs-matchplace-runtime-composition` @ `43bd6df364fbd3cd6c415cf5f6babaa3ac1a53a8` | 5 | Clean | MatchPlace five-map loader/spawn contract |
| [#25](https://github.com/enginejank-arch/Afterlife/pull/25) | `codex/rs-matchplace-gameplay-transaction-port` | `fb686ececf30b1514bf2a4aef5e22c64c6050a46` | `codex/rs-matchplace-five-map-loader-contract` @ `48f7180a33a57348f7a525a8f268a910d59a6008` | 6 | Clean | Ported inventory/resource/crafting/shelter services |
| [#26](https://github.com/enginejank-arch/Afterlife/pull/26) | `codex/rs-matchplace-results-return-port` | `504b9989f2fdfae0d75d906f788f72eafaa2e1d4` | `codex/rs-matchplace-gameplay-transaction-port` @ `fb686ececf30b1514bf2a4aef5e22c64c6050a46` | 20 | Clean | Results/rewards/return/requeue integration |
| [#27](https://github.com/enginejank-arch/Afterlife/pull/27) | `codex/rs-matchplace-shutdown-coordinator` | `8a223947f2fdfae0d75d906f788f72eafaa2e1d4` | `codex/rs-matchplace-results-return-port` @ `504b9989f2fdfae0d75d906f788f72eafaa2e1d4` | 4 | Clean | Single-owner shutdown coordinator |
| [#28](https://github.com/enginejank-arch/Afterlife/pull/28) | `codex/rs-centralized-shutdown-wiring` | `26b47ed71fc8e5fc718c9a75b31292468aa00d2d` | `codex/rs-matchplace-shutdown-coordinator` @ `8a223947f2fdfae0d75d906f788f72eafaa2e1d4` | 5 | Clean | Wires shutdown coordinator into both bootstraps |
| [#29](https://github.com/enginejank-arch/Afterlife/pull/29) | `codex/rs-profile-shutdown-failure-propagation` | `c9cc5a23631dacf6e961026bf64d2715260e19b4` | `codex/rs-centralized-shutdown-wiring` @ `26b47ed71fc8e5fc718c9a75b31292468aa00d2d` | 9 | Clean | Preserves unresolved profile mutation queues/lease-release failures; one profile lease release owner |
| [#30](https://github.com/enginejank-arch/Afterlife/pull/30) | `codex/rs-result-builder-validator` | `3bddafcd8563a1a035c170ed0497cd07a6568b48` | `codex/rs-profile-shutdown-failure-propagation` @ `c9cc5a23631dacf6e961026bf64d2715260e19b4` | 6 | Clean | Adds immutable ResultBuilder/ResultValidator; corrects readiness dependency to PartyContinuityPolicy |
| [#31](https://github.com/enginejank-arch/Afterlife/pull/31) | `codex/rs-return-destination-policy` | `874b35b86c0ddb2922689d86fcd0ad2b9dcf469b` | `codex/rs-result-builder-validator` @ `3bddafcd8563a1a035c170ed0497cd07a6568b48` | 4 | Clean | Adds deterministic allowlisted ReturnDestinationPolicy using configured LobbyPlaceId |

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


### Additional hard integration gaps

- **FormingMatch repository:** PR #119 implements Q_GLOBAL create/append/reservation; PR #123 adds whole-group removal/cancellation, cohort-age recomputation, all-lock readiness reads and the MatchmakingAllocator source module. Tests are authored and registered.
- **Party-group transfer:** PR #121 implements the M_<MatchId> composite transfer adapter using exact PartyService group-lock snapshots. It permits multiple groups from one social lobby and does not mark or complete the lobby. Preserve PR #93 as provenance, not as a wholesale merge.
- **Remaining queue gap:** MatchmakingQueueService worker, per-MapId allocation/policy orchestration, MessagingService wake-up plus durable polling, per-source lock request/ack, composite preparation/commit, dispatch outbox processing, LaunchUnknown/restart recovery and WaitingRoomBootstrap wiring remain missing.
- **Verification gap:** PR #119/#121/#123 author tests and structural checks but have not run Luau parsing/type checking, TestService, DataStore concurrency, TeleportAsync or Studio/multiserver tests.

## Known evidence gaps

- PR test files and static checks are not equivalent to executed Luau/Studio tests.
- The issue #105 update records all five maps still non-runtime-ready and MatchPlace composition incomplete.
- No evidence in this repository snapshot establishes production map playability, live multiplayer, real commerce, publishing or release readiness.
