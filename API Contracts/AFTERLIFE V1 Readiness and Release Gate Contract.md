# AFTERLIFE V1 Readiness and Release Gate Contract

Version: 1.0
Status: Consolidated proposed release contract — implementation not authorized
Related: [[V1 Readiness Dependency Graph, Critical Path, and Release Gate Register]]

## 1. Status vocabulary

Designed, SourceAuthored, Integrated, PlatformConfigured, ContentComplete, OperationallyObserved, Monetized, HumanPlaytestAuthorized are distinct states. No state implies the next.

## 2. Required dependency gates

- Data integrity: profile lease token/generation, schema migration/quarantine, immutable transaction fingerprints, cache revision monotonicity, bounded ledger storage.
- Transfer integrity: attempt claims, absorbing terminal states, callback correlation, durable restart discovery, lifecycle fencing.
- Match runtime: approved RewardPolicy/DisconnectPolicy, complete dependency composition, participant state, objective authority, durable settlement.
- Content: versioned maps/manifests, trusted adapters, survivor/Threat loops, resources/crafting/shelters/environment.
- Client: shared protocol, lobby and match UI, results, return flow, accessibility.
- Monetization: approved catalog, published IDs, fingerprinted fulfillment, entitlements, support/refund.
- Operations: durable recovery queues, telemetry, alerts, operator audit, release/rollback runbooks.
- Platform: verified universe and place IDs, production configuration.

## 3. Release manifest

Every release records:
- Game source commit.
- Vault design revision.
- Rojo project mappings.
- Lobby/Match PlaceIds and universe identity.
- Profile schema and migration compatibility.
- Transfer record schema.
- Map manifest versions/fingerprints.
- RewardPolicy and DisconnectPolicy revisions.
- Monetization catalog revision.
- Config fingerprint.
- Recovery/operations readiness revision.
- Rollback target and release owner.

## 4. Human playtesting gate

Human playtesting is not authorized until all required V1 features are complete, the runtime is operationally configured and observed, monetization is live with verified products/fulfillment, and the owner explicitly authorizes playtesting.

## 5. Current status

The current project does not satisfy the release gates. This contract is a design record, not a release approval.
