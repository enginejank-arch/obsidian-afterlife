# Ruined Season — Studio Automation, Persistence and Adversarial QA Research

**Document ID:** RS-UI-RESEARCH-003  
**Research date:** 2026-12-27  
**Status:** Platform research and implementation requirements; no Studio execution or runtime verification claimed.

## Executive findings

The next reliability layer is a repeatable Studio test harness, not more screen mockups. Roblox now documents Studio-only facilities for multi-client simulation, device profile/orientation simulation and virtual hardware input. TestService can execute Luau tests during playtesting against the same scripts, physics and replication as players.

Critical findings:
1. TestService tests run in Studio playtests/Team Test, not in published live servers. Treat them as a development test layer, not production monitoring.
2. StudioTestService can run a server with up to eight simulated clients, add/remove clients and simulate disconnects. Use it for trade, invite, receipt-flow orchestration and reconnect race tests.
3. StudioDeviceSimulatorService plus VirtualInput can automate device profile, DPI, orientation and UI input tests. Still retain real-device QA for actual performance, touch ergonomics and platform-specific behavior.
4. DataStore writes can have unknown outcomes: a failed response does not prove the backend did not commit. Retries must be ordered per key, bounded, jittered and idempotent.
5. Roblox's documented session-locking pattern exists to prevent stale server sessions overwriting newer player data, a risk especially acute in trading games.
6. MemoryStore is ephemeral/high-throughput coordination, not the durable source of inventory or transfer truth.
7. Network ownership means a client can manipulate its owned unanchored assemblies and physics. ProximityPrompt, Touched and client-reported position cannot be trusted as proof of interaction.
8. Parallel Luau is a selective optimization. Actor boundaries and thread-safety constraints make it inappropriate to split tightly coupled transaction state machines merely to “swarm” them.

## 1. Studio automated testing capabilities

### TestService
`TestService` registers Luau suites/cases and runs them during a live Studio playtest. It tests against the same scripts, physics and replication as the playtest session. The API is disabled in Edit mode and published live servers.

Requirements:
- Create pure service-level tests for deterministic catalog validation, copy-stack transitions, reservation arithmetic, offer canonicalization, receipt fingerprint matching and state-machine transition legality.
- Create integration tests for server request validation, snapshot/event revisions, trade lifecycle and receipt processing.
- Keep test fixtures isolated from production DataStores and real product IDs.
- Fail the suite if a test silently skips a required environment precondition.
- Emit test names, pass/fail, diagnostic context and build commit into an evidence artifact.
- Do not claim TestService results are production live monitoring.

### StudioTestService
Roblox Studio testing modes document StudioTestService for programmatic multi-client simulation, with a server and up to eight simulated clients, dynamic client join/leave and disconnect injection.

Use a deterministic scenario runner with named actors:
- A = inviter / trade initiator.
- B = recipient.
- C = unrelated player / invite spammer / observer.
- Test server can inject latency, client leave/rejoin and request ordering where supported by the available Studio test API.

Required automated scenarios:
1. A invites B; B receives passive toast; no menu auto-opens.
2. B selects Later; invite remains pending in Exchange → Pending.
3. B opens Exchange manually and accepts; invitation state is server-confirmed.
4. A and B build an offer; one confirms; countdown must not begin.
5. Second player confirms same offer revision/fingerprint; server publishes deadline five seconds ahead.
6. Either player edits/cancels before deadline; countdown aborts and reservations reconcile.
7. Disconnect during countdown; no commit and no copy loss.
8. Disconnect after commit request but before acknowledgement; query TransferId and recover without duplicate/loss.
9. Policy check denied or errors for either participant; no trade/gift.
10. Duplicate request IDs, stale offer revisions and malformed payloads are rejected safely.
11. Three-player spam/parallel invite attempts do not create overlapping active trades or reservation reuse.
12. Rejoin/reconnect obtains authoritative pending invite/transfer state, not stale client memory.

### StudioDeviceSimulatorService and VirtualInput
Studio testing modes document:
- Device profile selection, resolution and DPI overrides, orientation and scale simulation.
- VirtualInput for mouse, keyboard and pointer events processed like hardware input.

Automate:
- Phone portrait and landscape, tablet, desktop and console-relevant layouts.
- Open/close each modal, navigate list, activate primary/secondary actions, dismiss toasts, open pending invite.
- Orientation changes while Shop, Inventory, Exchange, Trade and match HUD are open.
- Virtual keyboard overlap and safe-area tests where simulation supports them.
- Gamepad focus path, modal focus entry/exit, focus recovery after list refresh.
- PreferredInput switching while the same screen is open.

Important limit: simulated device profiles and virtual input do not replace physical device testing. Verify on real low-end mobile hardware, touch screens, console/gamepad and variable network conditions.

## 2. DataStore correctness and transaction recovery

Roblox DataStore best practices:
- Prefer UpdateAsync when writes depend on current state or multiple servers can write the same key.
- Wrap calls in pcall; retry transient failures with bounded exponential backoff and random jitter.
- Process retries in order for each key. An older retry after a newer success can overwrite newer data.
- A failed call can have an unknown outcome because the backend may have completed the write despite the missing successful response.
- Never assume timeout means rollback.

Ruined Season requirements:
- Maintain one serialized mutation queue per profile key; all receipt, equip, reservation, trade, death-loss and reward writes must use the same ordering authority.
- Keep lease token/fencing validation in every mutation transform; stale JobId/LeaseToken cannot commit.
- Mutation IDs are immutable and idempotent. Retrying same mutation ID + same payload fingerprint returns prior outcome; same ID + changed payload is a conflict.
- Keep profile revision monotonic and publish cache/snapshot only after the durable operation outcome is known.
- A timeout/unknown write outcome enters RecoveryPending; read back authoritative state and reconcile by operation ID before retrying or releasing reservations.
- Avoid unbounded retry loops, unbounded queues and synchronized retry storms.
- Record queue depth, retry count, lock contention, unknown outcomes, operation age and recovery duration.

### Trade transfer coordinator
Two independent profile writes are not atomic. A transfer must be represented by a durable coordinator/ledger:
- Create TransferId and immutable transfer payload/fingerprint.
- Reserve source copies on both profiles before countdown.
- Persist transfer intent and phase transitions with compare-and-swap/revision checks.
- Use idempotent per-side apply records and a coordinator recovery worker.
- Do not release reservations while a transfer outcome is uncertain.
- On recovery, determine which side applied from durable per-side markers; finish the missing side or safely compensate according to the formally defined state machine.
- Do not describe a distributed two-key DataStore operation as atomic unless the implementation proves it.
- User-visible Completed requires both source and destination profile revisions to reconcile with the transfer ledger.
- Support/admin diagnostics must be able to query TransferId without exposing private inventory to another player.

The exact coordinator algorithm, write ordering and compensation rules must be designed and reviewed against current PlayerDataService schema before implementation. Do not copy a generic saga pattern without reconciling the existing lease/queue implementation.

## 3. MemoryStore boundaries

MemoryStoreService provides high-throughput, low-latency shared ephemeral structures such as sorted maps, queues and hash maps. Entries expire and are not durable.

Allowed:
- Short-lived invitation routing/indexes.
- Server discovery and matchmaking queues.
- Temporary coordination hints, leases or work queues when backed by durable state and expiry/recovery rules.

Not allowed as sole source of truth:
- Owned cosmetic copies.
- Receipt tombstones or purchase grants.
- Transfer completion.
- Death-loss outcomes.
- Durable invite acceptance if the owner decision expects it to survive a server hop.
- Any record whose expiry could destroy player value or create duplicate value.

If MemoryStore is used for a trade coordination hint, the durable DataStore ledger remains authoritative and a reconciliation path must reconstruct state when the hint expires or disappears.

## 4. Network ownership and interaction security

Roblox documents that clients with network ownership of parts/assemblies can manipulate positions, velocities, rotations and physics. A client can also fabricate remote calls and trigger interaction events.

For every physical UI opener or gameplay interaction:
- Server resolves the tagged target instance from its own CollectionService query.
- Server derives player character/root from Players service, not a client-supplied part or position.
- Server checks alive/role/phase, distance from authoritative server-observed state, line-of-sight and target enabled state.
- Do not treat client ProximityPrompt activation, Touched, ClickDetector or local animation as proof.
- For movable/unanchored interaction targets, inspect network ownership and consider server ownership or anchored authoritative interaction proxies.
- Apply server rate limits and replay protection.
- Validate any movement-sensitive mechanic with latency-aware, mechanic-specific tolerances. Avoid simplistic universal distance/time bans that punish legitimate latency or map traversal.
- Cosmetic and UI-only client prediction must not change gameplay authority.

## 5. Parallel Luau and AI “swarm” boundaries

Parallel Luau uses Actors, desynchronization and message/shared-table communication. Roblox notes some APIs are not safe to call in parallel; common patterns combine serial setup/mutation with parallel computation.

For Ruined Season:
- Do not split one profile mutation queue, receipt processor, trade coordinator or match phase authority across multiple Actors.
- Keep state transitions and DataStore writes serialized by the owning service.
- Parallelize only measured, independent, CPU-heavy work such as isolated raycast batches or procedural analysis when APIs are thread-safe.
- Define Actor ownership, message schema, cancellation and result revision before introducing parallel code.
- Avoid using Actor count as a proxy for performance; profile first.
- Codex workstreams may be parallelized at the document/module boundary, but must not create competing owners for the same bootstrap, remotes, profile state or transaction coordinator.

## 6. New AI-assisted implementation failure modes

| Failure mode | Why it happens | Required guard |
|---|---|---|
| TestService used as live monitor | Confuses Studio-only test APIs with production telemetry | Label test environment; add separate runtime metrics |
| Multi-client tests omit real device | Simulated clients don't prove touch ergonomics or hardware performance | Add real-device QA evidence |
| Timeout treated as rollback | Assumes failed response means failed write | Operation ledger + read-after-unknown reconciliation |
| Retry reordering | Concurrent retries can overwrite newer profile state | Per-key FIFO mutation queue and revisions |
| MemoryStore treated as durable | Expiring entry mistaken for inventory authority | Durable DataStore ledger remains canonical |
| Prompt/physics event trusted | Client owns physics or can fabricate interaction | Server resolves target and validates context |
| Parallelization increases race surface | Actors split shared mutable authority | Serialize critical transitions; parallelize only measured pure work |
| Mock tests hide replication timing | Single-client tests miss stale snapshots and disconnects | Multi-client Studio tests and delayed/reordered events |
| Automated device test overclaims | Simulator does not equal real hardware | Physical device and network matrix |

## 7. Additional Codex gates

Add these to the existing R1–R10 gates:

**R11 — Automated test harness**
- TestService suites exist for catalog, copy inventory, reservation, offer fingerprint, receipt idempotency and state transitions.
- StudioTestService scenarios cover at least two clients and disconnect/rejoin.
- Test output is attached to commit/build evidence.

**R12 — Device automation**
- Device simulator covers phone portrait/landscape, tablet and desktop.
- VirtualInput covers keyboard/mouse/touch interactions and focus traversal.
- Real-device QA remains separately required.

**R13 — Unknown DataStore outcomes**
- Inject timeout/failure after backend commit where test harness permits.
- Prove same mutation ID reconciles without duplicate or loss.
- Prove retries are ordered per profile key.

**R14 — MemoryStore expiry**
- Expire/delete ephemeral trade/invite hint and prove durable state can reconstruct the correct view.
- Prove no inventory value depends solely on MemoryStore.

**R15 — Interaction adversarial tests**
- Fabricated remote, out-of-range prompt, forged target, repeated Touched, manipulated network-owned assembly and request spam do not grant actions.

**R16 — Parallel execution audit**
- No transaction authority is split across Actors.
- Every parallel API use is thread-safety checked and justified by profiling.

## 8. Official Roblox Creator Hub sources

Checked 2026-12-27:
- [Studio testing modes](https://create.roblox.com/docs/studio/testing-modes)
- [TestService](https://create.roblox.com/docs/reference/engine/classes/TestService)
- [MicroProfiler](https://create.roblox.com/docs/performance-optimization/microprofiler)
- [Data stores](https://create.roblox.com/docs/cloud-services/data-stores)
- [Implement player data and purchasing systems / session locking](https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing)
- [Data store best practices](https://create.roblox.com/docs/cloud-services/data-stores/best-practices)
- [Memory stores](https://create.roblox.com/docs/cloud-services/memory-stores)
- [Network ownership, movement validation and physics](https://create.roblox.com/docs/scripting/security/network-ownership)
- [Securing the client-server boundary](https://create.roblox.com/docs/scripting/security/client-server-boundary)
- [Security and cheat mitigation tactics](https://create.roblox.com/docs/scripting/security/security-tactics)
- [Parallel Luau](https://create.roblox.com/docs/scripting/multithreading)

## 9. Status

- [x] Official Creator Hub research cross-referenced.
- [x] TestService / StudioTestService / device simulator capabilities documented.
- [x] DataStore unknown-outcome and retry-order risks documented.
- [x] MemoryStore durability boundary documented.
- [x] Network ownership and interaction threat model documented.
- [x] Parallel Luau boundaries documented.
- [ ] Test harness implemented in game repo.
- [ ] Multi-client Studio tests executed.
- [ ] Device simulator and physical-device evidence captured.
- [ ] Transaction recovery and adversarial interaction tests passed.
- [ ] Owner production acceptance.

This is a research and Codex planning update. It does not claim source implementation, Studio MCP execution, runtime test success, or publishing.


## Client protocol and production observability follow-on — 27 December 2026

See [[Research/2026-12-27 Ruined Season Client Protocol Rendering Streaming and Observability Research]].

The Studio QA matrix now includes network simulation (50–150 ms each direction), stale collection-response races, yielding remote timeout/recovery, stable UI tree/focus preservation, Workspace stream-out/in, replication confidentiality and privacy-safe live-session Observability. These are additional to R11–R16; see R17–R21 in the follow-on report.


## Presentation-system test follow-on — 27 December 2026

See [[Research/2026-12-27 Ruined Season Camera Animation Audio Asset Loading and Localization Research]].

Add test cases for camera replacement/respawn restoration, reduced-motion camera behavior, Animator replication on player and NPC rigs, repeated track-load detection, marker cancellation on interruption, overlapping critical audio duck leases, voice-pool limits, missing/private audio assets, muted/mono caption parity, slow/failed preload, translator failure and Largest PreferredTextSize/long-string layout.


## Domain event, notification ordering and audience QA follow-on — 27 December 2026

See [[2026-12-27 Ruined Season Gameplay-to-Presentation Event Contract Deep Research]] and [[../API Contracts/Match Event and Presentation Delivery - API Contract]].

Add tests for commit-only event creation, EventId/fingerprint replay, changed-payload conflict, required consumer outbox retry, ObjectiveChanged/PhaseChanged schema gaps, event reducer ordering after a yielding downstream renderer, concurrent server producers, remote/property replication reordering, disconnect/reconnect without transient cue replay, no-handler queue pressure, UnreliableRemoteEvent loss/reorder/oversize, server audience matrix, MessagingService missed wake-up recovery and GetServerTimeNow deadline tampering. Verify the exact client recipient projection in two or more Studio clients.
