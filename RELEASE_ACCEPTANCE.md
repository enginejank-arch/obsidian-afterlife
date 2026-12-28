# Ruined Season — V1 release acceptance

No overall launch-ready claim is valid until every applicable gate below passes with linked evidence and owner approval. Static source checks are necessary but never substitute for Studio or multiplayer verification.

## Gate 0 — authority and release configuration

- [ ] Current owner decisions reconciled; no proposal silently promoted.
- [ ] All external IDs, PlaceIds, Creator Hub identifiers, prices, grants, commercial policies and asset rights approved and recorded.
- [ ] Secrets are stored only in approved secret systems; no secrets in source, logs or artifacts.
- [ ] Separate authorization exists for publishing, live commerce and deployment.

## Gate 1 — The Junction and parties

- [ ] Lobby supports 1–24 players; one-player lobby is valid.
- [ ] Parties form, invite, join/leave and recover correctly.
- [ ] Lobby occupancy is not treated as match roster.
- [ ] Five map cards show correct identity, threat/controller mode and authoritative availability.
- [ ] Shop opens from persistent navigation and physical storefront through one shop owner/panel.

## Gate 2 — matchmaking and transfer

- [ ] Exactly one human Threat Controller and 1–11 Survivors; valid minimum is 1+1.
- [ ] Matchmaking targets 12, starts immediately when full, otherwise uses approximately 30-second fill and starts any valid roster of at least two at expiry.
- [ ] Party/group identity never disqualifies a member from Threat selection; role assignment is authoritative and exactly once.
- [ ] Queue is durable; group reservations are atomic; no player/group can enter two matches.
- [ ] Dispatch is restart-safe; MessagingService is wake-up only.
- [ ] Exact MapId, MatchId, roster, attempt IDs and version bundle survive transfer.
- [ ] LaunchUnknown is never blindly replayed; partial failures correlate to exact player attempt.
- [ ] MatchPlace rejects wrong place, wrong reserved server, wrong source, unexpected MatchId and uncommitted roster.

## Gate 3 — five production maps

For each of HollowForest/Warden, ForgottenValley/Tempest, RookeryFairgrounds/Bellman, AshglassFoundry/Breaker and CinderlineRidge/Wildfire:

- [ ] Approved production geometry, models, rigs, animations, audio/VFX and asset provenance.
- [ ] Complete manifest with no required TBD; pinned map/objective/item/resource/recipe/shelter/ability/accessibility versions.
- [ ] Correct controller mode and distinct threat identity.
- [ ] Valid protected spawns, one controller start/anchor and 11 distinct Survivor spawn markers.
- [ ] Complete required objective DAG; all required objectives solo-completable.
- [ ] At least two viable acquisition paths or approved deterministic fallback for every required item.
- [ ] Optional objectives never gate extraction.
- [ ] Threat/hazard telegraph, counterplay, recovery, expiry and cleanup validated.
- [ ] Shelter/resource/objective interactions are authoritative and cannot block required routes.
- [ ] Extraction readiness and each player's individual escape are separately validated.
- [ ] Each map starts and completes in Studio with 1 Survivor + 1 human controller and scales to approved roster.
- [ ] Map-specific performance, streaming, accessibility and multiplayer playtest evidence approved.
- [ ] RuntimeReady is enabled only after every map-specific gate passes.

## Gate 4 — gameplay transactions and security

- [ ] Inventory, resources, crafting and shelter use atomic server-owned transactions.
- [ ] Validate authorization, range, line of sight, object identity, role, match state, rate, revisions and prerequisites.
- [ ] Replay, duplicate, concurrency, stale-revision and partial-persistence tests pass.
- [ ] Disconnect/reconnect and recovery preserve valid state without duplicate grants.
- [ ] Threat abilities and objective completion cannot be forged by clients.

## Gate 5 — results, rewards and returns

- [ ] Match outcome is validated from authoritative match state.
- [ ] One durable result/reward/return aggregate per MatchId.
- [ ] Result and reward plans are idempotent; disconnected-player obligations persist.
- [ ] Partial returns are tracked per player; no silent party merge.
- [ ] Retry, shutdown, DataStore failure and restart recovery tests pass.
- [ ] Players return to the intended lobby or explicitly approved fallback and can continue supported party flow.

## Gate 6 — complete launch shop

- [ ] Complete approved V1 catalog; no draft, placeholder or unapproved item exposed.
- [ ] Every entry has approved SKU identity, price, assets/provenance, compatibility, acquisition path and exact grant.
- [ ] Developer product/game pass identifiers match approved Creator Hub configuration.
- [ ] Purchase receipt validation and idempotent durable ownership work across retries/restarts.
- [ ] Ownership refresh, equip/unequip and use are correct and authorized.
- [ ] Earned and purchased paths follow approved policy; refund/support/recovery policy is documented.
- [ ] Full catalog tested; live commerce remains disabled until approval.

## Gate 7 — full player journey and operations

- [ ] The complete path works: lobby → party → map selection → queue → reserved match → exact map → gameplay → objectives/counterplay → extraction → results/rewards → return → shop → purchase → durable ownership → equip/use.
- [ ] All five maps independently pass; no map is hidden behind a placeholder.
- [ ] Clean-install/rejoin, disconnect, failure recovery and supported device/input tests pass.
- [ ] Server-authority, exploit, concurrency, latency, load and performance tests pass.
- [ ] Monitoring, support, incident response, rollback and release runbooks exist.
- [ ] Final owner sign-off and authorized Roblox Studio/multiplayer release evidence are recorded.

## Evidence rules

Every checked item must link to a test run, Studio session, approved configuration/asset record, review or owner sign-off. Record environment, commit, test version, exact command/scenario, exit/result and known limitations. A source file, passing static validator, draft PR or readiness boolean alone is not acceptance.
