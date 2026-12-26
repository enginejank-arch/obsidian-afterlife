# Roblox Luau Engineering, Runtime, Networking, Physics, and Performance Reference

Date: 2026-12-26 | Status: Technical reference/design only

## Current AFTERLIFE baseline

Game main at the reviewed checkpoint is 123e35db1f0d48e800cedfc74372ddc35a58328b. Its 59-file tree includes README, two Rojo mappings, two server bootstraps, 19 server services, and Research/00–34. No src/client or src/shared tree, client UI, HUD, input controller, or client presentation source is tracked. Both Rojo mappings are server-only. Game Research/33 already provides a broad Creator Hub field guide; this page deepens it.

## Luau engineering

- Use strict typing for service modules and explicit exported types for dependencies, snapshots, durable records, command envelopes, and result unions.
- Keep mutable state behind one owning service; expose narrow methods and safe snapshots.
- Separate pure policy/scoring/validation from Roblox Instance side effects.
- Use dependency injection and explicit lifecycle ownership; avoid circular dependencies and hidden cross-service mutation.
- Validate persisted records and remote payloads at runtime; static types do not make hostile input safe.
- Bound strings, arrays, nesting, collections, ledgers, and work queues.
- Treat every yield as an identity/lifecycle boundary. Recheck service generation, exact Player, match identity, and durable operation token.
- Distinguish committed, duplicate, rejected, retryable, conflict/manual-review, and unavailable/shutting-down outcomes.
- Keep detailed diagnostics server-side and sanitize client-facing reasons.

## Remote semantics

RemoteEvent is the default asynchronous request/notification primitive. RemoteFunction yields and needs explicit timeout/lifecycle behavior. UnreliableRemoteEvent is only for disposable high-frequency updates where loss/reordering is harmless.

Every remote requires strict schema, payload bounds, caller identity derived from Player, membership/role/phase/participant validation, target/range/line-of-sight checks, cooldown/resource checks, cost-based rate policy, idempotency, revision handling, and safe errors. A remote is transport, not authorization.

## Physics and movement authority

Roblox network ownership distributes physics between server and clients. Client-owned assemblies can be responsive but are not trusted proof of position/collision. Never accept client-reported hit, damage, target, velocity, or position as the sole authority. Validate plausible movement, range, line of sight, and target state on the server. Choose server ownership only for specific critical assemblies where latency trade-offs are acceptable. Separate animation pose from collision/movement state. Bound projectiles, hazards, shelter parts, and physical effects.

## Streaming and world references

Instance streaming can load/unload Workspace descendants. Client code must tolerate missing streamed objects and delayed arrival. Use stable content IDs and server-owned registries instead of assuming an Instance reference is always present. Keep ReplicatedStorage lean, lazy-load nonessential assets, and avoid persistent streaming models without a clear need.

## Performance discipline

- Avoid expensive work on every frame event unless essential.
- Prefer event-driven updates and bounded cadence.
- Avoid deep clone/serialization of large tables on hot paths.
- Send minimal state deltas rather than full inventory/profile blobs.
- Use local client tweens/VFX where no authority needs replication.
- Reuse mesh/texture asset IDs; budget lights, shadows, particles, audio voices, and unique materials.
- Use streaming and LOD for large maps.
- Consider client-side cosmetic NPC animation and distance culling while keeping AI decisions server-owned.
- Use AnimationController + Animator for simple non-Humanoid animated models when Humanoid behavior is unnecessary.
- Profile server scripts, client render, physics, replication, memory, and load time separately; no measured performance result is claimed.

## Rojo/source layout proposal

- src/server: authoritative services and persistence.
- src/client: local UI, input, camera, animation, audio, cosmetic presentation.
- src/shared: public schemas/types/constants only; never secrets or server-only authority.
- content registry: map, rig, animation, audio, UI asset metadata and revisions.

Every Rojo mapping must declare its DataModel target. Do not move server-only modules into ReplicatedStorage for convenience. Source layout changes require authorization.

## Deferred engineering ideas

Remote catalog; typed command/result/snapshot envelopes; streaming-safe target resolver; physics ownership matrix; asset registry with creator/group permission; service generation/token conventions; per-device performance budgets; local presentation scheduler.

## Sources

Roblox/creator-docs main: Luau index blob f106a64297211155e15d736306c7432291117ccb; Remote events blob cf4e465033408fa66fe069d43f75130166f10f1e; security tactics blob 114f0bd8430f9a13b178007ad70af15dada035f6; network ownership blob 8c65a2eca6dc44d6a641fc5f80272261a6cac7b5; instance streaming blob f2b98376647fdfeb413ec08022e22e985e9f4040; performance blob 1e54626d30247e143a5f3e4ce428de6e1fd3b07c.

Related: game Research/33–34; vault Research/54, 60, 68–72.

## Status

Design/reference only. No source modules, client mapping, remotes, or assets were changed. No tests, Studio, runtime simulations, publishing, deployment, or playtesting occurred.
