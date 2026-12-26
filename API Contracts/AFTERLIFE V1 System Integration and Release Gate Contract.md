# AFTERLIFE V1 System Integration and Release Gate Contract

Version: 1.0
Status: Proposed authoritative integration/release contract — implementation not authorized
Wave: 48
Scope: two-place integration, cross-domain dependency ownership, readiness evidence, release acceptance
Related:
- [[AFTERLIFE V1 Readiness and Release Gate Contract]]
- [[AFTERLIFE Lobby-to-Match Journey and Runtime Integration Contract]]
- [[AFTERLIFE Map Objective, Escape, and Outcome Policy Contract]]
- [[AFTERLIFE Security and Remote Authorization Contract]]
- [[AFTERLIFE Production Operations, Recovery, and Support Contract]]
- [[AFTERLIFE Progression, Achievement, and Retention Event Contract]]
- [[Survivor Inventory, Resource, Crafting, and Shelter API Contract]]
- [[Map-Specific ThreatController Contract]]

## 1. Authority and constraints

This is the consolidated proposed V1 integration contract. It does not supersede domain contracts; it orders and binds them. Any conflict is escalated to the owner and recorded in the decision docket.

Standing constraints:
- No testing or test workflow.
- No implementation or game source edits under the current authorization.
- Design/code artifacts may be authored and updated in the Obsidian vault.
- No human playtesting until the complete V1 is fully functional, operational, monetized, and explicitly authorized.

## 2. Capability maturity states

Every capability is tracked as:
Designed → SourcePresent → Integrated → Configured → OperationallyObserved → Recoverable → ReleaseAccepted.

A capability can be at different maturity levels in different places. Evidence must identify source path/revision, owning bootstrap, configuration/content revision, operational evidence (if any), recovery path, and acceptance owner. Never infer a state from a file's existence or a GitHub commit.

## 3. Two-place ownership

### LobbyPlace owns
- Lobby creation, membership, host/invite/map vote policy.
- Start readiness and frozen roster commitment.
- Durable transfer record creation and launch attempt ownership.
- Lobby-to-match journey status.
- Pre-match profile session and receipt processor ownership as configured by the canonical universe architecture.
- Return destination and lobby re-entry policy (final policy remains owner-approved).

### MatchPlace owns
- Durable transfer admission and exact roster validation.
- Profile readiness for admitted participants.
- Map content load and validation.
- Role history/role assignment and participant lifecycle.
- Match phase state machine and map-owned objectives.
- Threat and Survivor gameplay.
- Escape and terminal outcome authority.
- Immutable match settlement manifest and per-player grant/progression facts.
- Result/presentation state and return journey initiation.

### Shared domain contracts
- Player profile and lease authority.
- Catalog/policy revision identity.
- Correlation/operation identity.
- Security and rate-limit envelope.
- Shutdown/recovery and audit semantics.

Exactly one authoritative owner exists for every mutation. Cross-place consumers use durable records or validated projections; no process-local state is treated as cross-place authority.

## 4. MatchPlace dependency graph contract

The runtime composition root must declare, for every dependency:
- Module/source revision.
- Constructor inputs and injected service interfaces.
- Required configuration/catalog/manifest revisions.
- Start/ready barrier.
- Player and match lifecycle ownership.
- Failure compensation and retry policy.
- Destroy order and result reporting.
- Correlation and evidence emission.

Required dependency sequence:
1. Runtime environment and configuration validator.
2. MatchBackend and MatchArrivalService.
3. PlayerDataService and PlayerProfileSessionService.
4. Exact admitted roster snapshot and participant registry.
5. MapLoader and immutable MapContentManifest validation.
6. RoleHistoryStore and RoleService.
7. ParticipantState/DisconnectPolicy.
8. ObjectiveService and trusted world interaction adapters.
9. EscapeSession and map-owned OutcomePolicy.
10. Map-specific ThreatController and Survivor gameplay domains.
11. RewardPolicy and MatchSettlementCoordinator.
12. MatchService and MatchRuntimeService composition/orchestration.
13. ProgressionEvent/Reward settlement bridge.
14. Client presentation remotes/read models and return journey.

This ordering is a dependency contract, not a claim that current constructors match it. The exact dependency graph must be reconciled with the actual service APIs before implementation is authorized.

## 5. Readiness barriers

A match may not transition to playable until:
- Admission is validated against the durable transfer record.
- Roster identity and cardinality are frozen.
- Every required profile is loaded and session-owned.
- Map manifest revision is approved and every required asset resolves.
- Role history is initialized and assignment committed.
- Participant state and disconnect policy are available.
- Objective graph is validated for reachability and failure paths.
- Escape/outcome policy is valid for the map.
- Threat and Survivor controllers are initialized.
- Required world adapters and client presentation protocol are ready.
- Match runtime lifecycle generation remains current.

A failed mandatory dependency must prevent Playable readiness and produce a bounded, correlated failure disposition. No partial state should be presented as a live match.

## 6. Runtime lifecycle and cleanup contract

Every yielding startup/worker operation is bound to an owner generation and cancellation/lifecycle token. After every yield, it revalidates that:
- Owner is not destroyed.
- Generation is unchanged.
- MatchId and roster identity still match.
- The underlying durable claim/lease remains owned.
- The player instance/session identity is still current where relevant.

Cleanup:
- Stop accepting new actions and work.
- Invalidate owner generations.
- Stop gameplay controllers and interaction adapters.
- Freeze/settle or persist pending outcome state.
- Release map resources.
- Finalize role history and participant records.
- Release profile sessions/leases.
- Detach callbacks/remotes.
- Destroy dependencies in reverse dependency order.
- Aggregate each cleanup result into ShutdownReport/MatchTeardownReport.

Cleanup is idempotent, but a failed phase is not silently marked complete. Durable finalization may be retried or escalated only through its domain recovery policy.

## 7. Cross-domain authoritative facts

- Match outcome comes from MatchService + map-owned OutcomePolicy.
- Escape success is per-player verified EscapeSession evidence; global objective completion is insufficient.
- Role is from committed RoleHistory/RoleService.
- Progression events derive from immutable MatchSettlementManifest.
- Currency/XP/cosmetic grants derive from immutable RewardPolicy and grant fingerprints.
- Purchases derive only from Roblox receipt processing and immutable catalog definitions.
- Analytics is non-authoritative.
- Client UI is a projection and cannot submit outcomes, progress totals, role, inventory balance, or rewards.

## 8. Durable settlement

A terminal match produces one immutable settlement manifest containing:
- MatchId, map/content revision, phase/outcome policy revisions.
- Final outcome and reason.
- Eligible participants and committed role history.
- Per-player participant/disconnect/rejoin disposition.
- Verified objectives, rescues, escapes and contribution facts.
- Reward policy revision and exact per-user grant payload fingerprint.
- Progression event IDs.
- Settlement revision and durable status per participant.

Every participant grant is idempotent by immutable settlement identity and full payload fingerprint. Retries replay the exact grant; they do not recalculate against a newer policy. Partial settlement is visible and recoverable independently per player.

## 9. Configuration/content gate

Before a place can be operational:
- Correct published universe and PlaceIds.
- No zero sentinel IDs in production configuration.
- Correct place-to-bootstrap mapping.
- Immutable map content manifests and required assets.
- Approved phase, roster, disconnect, reward, monetization and return policies.
- Verified product/pass IDs and catalog revision.
- Correct permissions, DataStore names/scopes and environment separation.
- Operational telemetry, recovery ownership, support process and rollback procedure.

No IDs, asset references, prices, thresholds, or platform configuration may be invented to satisfy a gate.

## 10. Operational constraints

- BindToClose is a bounded shutdown hook; Roblox documents a 30-second wait for callbacks and parallel invocation of multiple bound callbacks. Use one coordinated shutdown owner and shared deadline.
- UpdateAsync callbacks may be retried and cannot yield; transformations must be deterministic and side-effect-free.
- DataStore request budgets are finite; UpdateAsync consumes read and write budget. Recovery and Open Cloud operations must be rate-limited to avoid competing with live traffic.
- A failed write response can have an unknown final state; read/reconcile before retrying non-idempotent effects.
- Per-key persistent mutations require ordered operation ownership and idempotent transaction identities.

## 11. V1 acceptance gates

A V1 release is not accepted until each gate has owner-reviewed evidence:

| Gate | Required evidence |
|---|---|
| Product policy | Canonical roster, phase, disconnect, outcome, reward, monetization, and return decisions |
| Durable foundation | Profile lease, transfer, role history, idempotency, and restart recovery contracts closed |
| Match runtime | Full MatchPlace dependency graph integrated with explicit lifecycle and barriers |
| Maps/gameplay | Both maps have complete assets, manifests, objectives, threat and survivor loops, escape/outcome policies |
| Client journey | Lobby-to-match-to-results-to-return presentation and failure states complete |
| Economy | Settlement, progression, cosmetics, catalog, receipt and entitlement paths coherent |
| Monetization | Real verified products/passes, approved benefits/prices/disclosures, support and recovery |
| Operations | Logs/correlation, alerts, incident/support, recovery tooling, shutdown and rollback ownership |
| Configuration | Published place IDs, correct universe and production configuration |
| Operational acceptance | Owner-reviewed operational evidence and recoverability record |

Human playtesting is not part of the acceptance evidence for earlier gates and remains deferred until the above are complete, operational, monetized, and explicitly authorized.

## 12. Change control

Any contract change must:
- Identify affected domains and downstream dependencies.
- Preserve stable event/transaction identity.
- Declare migration and rollback implications.
- Update the canonical decision register and dashboard.
- Avoid silently changing approved owner decisions.
- Retain prior revisions for audit.

## 13. Unresolved decisions

All Wave 48 decision items remain open until explicitly approved. The authoritative list is in [[AFTERLIFE V1 Integration Dependency Reconciliation and Critical Path Review]] and the owner decision docket to follow in Wave 50.

## 14. Non-actions

No source implementation, bootstrap wiring, map content, UI, monetization configuration, operational tool, test, Studio session, simulation, deployment, or playtest was performed. This is a design-only contract.
