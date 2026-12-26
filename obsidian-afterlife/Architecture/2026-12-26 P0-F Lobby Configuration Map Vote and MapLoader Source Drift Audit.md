# 2026-12-26 AFTERLIFE P0-F Lobby Configuration, Map Vote and Map Loader Source Drift Audit

**Status:** Static source-to-contract reconciliation; design only  
**Repositories:** `enginejank-arch/Afterlife` (read-only source) and `enginejank-arch/obsidian-afterlife` (design updates)  
**Execution:** No tests, Studio execution, playtests, implementation or deployment.

## 1. Scope and evidence

Reviewed current `main` source for:
- `src/server/Services/MultiplayerConfig.lua`
- `src/server/Services/LobbyPolicy.lua`
- `src/server/Services/MapVoteService.lua`
- `src/server/Services/MapLoader.lua`
- `src/server/Services/MatchService.lua` constructor and initialization boundary
- `src/server/Services/MonetizationService.lua` constructor and receipt path
- `src/server/Services/MonetizationCatalog.lua`
- Source `README.md`
- Vault contracts for MultiplayerConfig, LobbyPolicy, MapVoteService and MapLoader.

The source README itself states that the project is not a complete or production-ready V1. The audit below records current code behavior, not approval of its provisional values.

## 2. MultiplayerConfig and LobbyPolicy

### Observed source behavior

- Player limits are fixed at 8 minimum, 10 preferred, 12 maximum and exactly one threat.
- `LobbyPolicy` separately repeats the same limits and capacity bounds.
- `MultiplayerConfig.ReadinessPolicy` is `AllReady`, marked Provisional; validation requires it.
- Invitation TTL, match phase durations, reward recovery, transfer recovery and token-bucket rate limits are all present as provisional numeric values.
- Place IDs remain zero sentinels. Validation must reject invalid production destinations; the README explicitly says both published place IDs must replace these sentinels.
- `LobbyPolicy.CanStart` requires `AllReady`, checks minimum roster size, ready state and player presence.

### Contract drift / design implications

1. The contract language calls for centralized player limits, but the source duplicates limits in MultiplayerConfig and LobbyPolicy. A future implementation plan should identify one canonical constants owner or define an explicit invariant check between them.
2. `AllReady` is an enforced runtime gate but remains explicitly provisional. Do not silently relabel it approved.
3. Every recovery duration, retry count, rate limit and match phase duration remains provisional until owner review and later telemetry; do not promote these values into a balance or production guarantee.
4. The current LobbyPolicy API is synchronous pure validation. It must not become a second lobby-state owner or acquire persistence/transfer responsibilities.
5. PlaceId replacement is a production configuration dependency, not a design value that can be fabricated in the Vault.

## 3. MapVoteService exact source behavior

### Implemented in source

- Constructor requires Players and LobbyService; Clock and Random have defaults.
- Vote state is an in-memory table keyed only by LobbyId.
- `StartVote` validates integer duration from 5 through 120 seconds, requires an Open lobby, clears existing map selection, and stores StartedAt/EndsAt/Votes/Finalized.
- `CastVote` verifies the Player instance, supported map ID, active window, open lobby and current membership. A player's latest vote overwrites their prior vote.
- `FinalizeVote` filters votes against current membership, counts the two supported maps, randomly selects among tied leaders, and commits via LobbyService:SetMapSelection.
- A zero-vote result sets Finalized=true and SelectedMapId=nil, then returns `NoVotes`.
- `CancelVote` removes the current state for the LobbyId.
- There is no persisted vote state.

### Contract gaps requiring explicit design

- The Vault contract specifies server-generated VoteId, VoteRevision, LobbyRevisionAtStart, voting context, eligible-roster revision, eligible user snapshot, cancellation/no-vote state and tie-break policy version. Those fields are not present in the current source snapshot.
- The current key is LobbyId only. A delayed finalize callback or stale request cannot identify a specific vote generation. Add a generation/token requirement to the target contract; stale finalization must be rejected after cancellation or replacement.
- The source does not snapshot an eligible roster at vote start. It validates current membership at cast and filters current membership at finalize. Decide whether eligibility is intentionally live or pinned to a roster revision; do not assume the proposed snapshot is implemented.
- The no-votes branch closes the vote with no selected map. The lobby then has no map selection; the caller needs an explicit policy (retry, default map, or abort). No default is authorized by this audit.
- `StartVote` calls ClearMapSelection before replacing vote state. Failure/timeout ordering and generation identity need to be specified together.
- `GetVoteSnapshot` exposes counts and timing but not a stable VoteId/revision or explicit NoVotes/Cancelled status.
- Tie-breaking uses the injected Random provider; no versioned tie policy or reproducible audit record is currently stored.

## 4. MapLoader source/contract drift

### Implemented in source

- Constructor requires ServerStorage and Workspace; the source does not require Config.
- Supported IDs are `ForgottenValley` and `HollowForest`.
- `LoadMap(mapId, matchId)` checks safe MatchId syntax, duplicate load, map root/template existence, at least one BasePart under SurvivorSpawns, a BasePart ThreatSpawn and the existence/type of ObjectiveDefinitions, ResourceSpawns and ShelterZones folders.
- It clones the map model into Workspace and removes the server-only marker folders from the clone.
- The returned context includes references to the source template's server-only folders, not copies of those folders.
- `LoadMap` has no MapVersion argument and does not return a pinned manifest/version.

### Contract gaps requiring explicit design

1. The Vault contract requires Config and describes registry/version/manifest reporting; the source constructor does not accept Config.
2. The contract's map naming section includes `TheForgottenValley`, while source uses `ForgottenValley`. The canonical identifier must be normalized across manifests, LobbyService, MapVoteService, MapLoader, analytics and transfer records before implementation.
3. Folder existence is not content validation. Objective definitions, resource nodes and shelter zones are not validated against the complete catalog schemas in this module.
4. MapVersion is not pinned. A match can only identify a MapId, so later catalog/asset changes cannot be reliably tied to the exact match content revision.
5. The returned server-only folder references point to the template, while the visible map is a clone. Treat template definitions as immutable inputs; any runtime mutation would risk cross-match/template contamination. Prefer a compiled immutable manifest or isolated server context.
6. MapLoader does not currently own a manifest compiler, asset version or content hash. Keep those responsibilities explicit in the target architecture and do not claim source support exists.

## 5. MatchService and monetization cross-checks

- MatchService constructor requires RoleService, MapLoader, ObjectiveService, RewardService and an injected DisconnectPolicy function. The source README confirms DisconnectPolicy is absent from the tracked implementation package and gameplay integration remains incomplete.
- MapLoader currently cannot supply a MapVersion-pinned context, so MatchService and ObjectiveService cannot enforce the full version contract without an additional content boundary.
- MonetizationService requires ProductCatalog and GamePassCatalog tables and is the single ProcessReceipt owner. MonetizationCatalog currently returns empty frozen DeveloperProducts and GamePasses tables.
- Receipt processing returns NotProcessedYet when the player is absent, profile is not loaded, the product ID is unknown, or the durable grant does not confirm. GrantPurchase is delegated to PlayerDataService using PurchaseId idempotency.
- No product ID, price, grant, pass or entitlement should be fabricated to make the catalog appear complete.

## 6. Ordered design actions

1. **P0-F1 — Normalize map identity.** Decide one canonical map ID per experience and update the map manifest, lobby, vote, loader, match, transfer and analytics contracts together. Owner approval required if this changes an approved identifier.
2. **P0-F2 — Vote generation contract.** Specify VoteId/generation, stale timer rejection, cancellation semantics, current-vs-pinned eligibility, no-vote outcome and tie-break audit record.
3. **P0-F3 — Map manifest/version pinning.** Define compiler output, immutable MapVersion, schema validation for all five server-owned content families and match-result provenance.
4. **P0-F4 — Configuration authority.** Reconcile duplicated constants and mark every provisional value with owner decision ID; retain zero PlaceId sentinels until actual published IDs are supplied.
5. **P0-F5 — Runtime readiness dependencies.** Keep MatchService's required RewardPolicy/DisconnectPolicy and MapLoader content dependencies visible in the V1 gate register.
6. **P1 — Monetization catalog governance.** Preserve empty catalog until real Creator Hub IDs, approved cosmetic grants, receipt recovery policy and entitlement behavior are owner-approved.

## 7. New ideas for later

- Include `MapVersion`, manifest schema version and content hash in immutable Result and analytics event envelopes.
- Make every vote timer carry its VoteId and generation; finalize only if both still match the active state.
- Store a deterministic, versioned tie-break outcome in the lobby audit trail.
- Treat MapLoader's template definitions as read-only and compile them into a per-match immutable context before any gameplay system starts.
- Add a no-vote UX state that offers a fresh vote or explicit host decision only if the owner approves that policy.
- Build a production configuration checklist that requires published LobbyPlaceId/MatchPlaceId and rejects zero/equal values before release.

## 8. Status

- [x] Read current source and compare against existing Vault contracts.
- [x] Record concrete MapVoteService generation/no-vote gaps.
- [x] Record MapLoader constructor, map ID and MapVersion gaps.
- [x] Record provisional configuration and catalog constraints.
- [ ] Owner approval of canonical map IDs, no-vote policy, vote eligibility model and tie-break policy.
- [ ] Update the canonical contracts and ordered V1 gate register after approval.
- [ ] Continue remaining service-by-service static source/API drift audit.

**No source files were changed. No tests or runtime execution were performed.**
