# Performance and Device Coverage

Status: Research agenda and architecture constraints; no runtime profiling performed.

## Project-specific performance risks
- 8–12 players in one match.
- Two distinct maps with different threat simulation.
- Warden custom movement, sensing, attacks, and traps.
- Disaster hazards, weather, water/flood state, and infrastructure interactions.
- Persistent inventory and home placement.
- Mobile and PC controls are required by the existing design.

## Engineering constraints
- Avoid per-frame server work over every player and every world object when event-driven or spatially partitioned approaches are possible.
- Use bounded active hazard counts and trap counts.
- Keep map interaction registries explicit; do not repeatedly scan entire Workspace for every ability.
- Use spatial queries with bounded regions and frequency.
- Separate visual-only effects from authoritative simulation.
- Keep replicated state minimal; clients can render local cosmetic detail from compact authoritative state.
- Avoid sending full inventory or full lobby state for every small change; use revisioned snapshots or narrow updates.
- Ensure mobile interfaces expose equivalent essential actions without requiring precision-only inputs.
- Plan for streaming and assets loading on lower-memory devices; large maps and dense foliage can create memory pressure.

## Map-specific concerns
### Forgotten Valley
- Flooding should use bounded simulation zones rather than per-frame per-part fluid logic.
- Storm effects should be cosmetic where possible; authoritative hazard state should be compact.
- Infrastructure state should be data-driven and event-updated.
- Avoid global physics changes that destabilize all player characters.

### Hollow Forest
- Dense foliage, fog, lighting, and audio can create client performance costs.
- Warden sensing should query bounded spatial data and have a fixed update cadence.
- Trap and clue systems should use registries, not broad descendant scans.
- Custom movement must support touch, keyboard, and controller input consistently.

## Measurement plan after the no-testing gate
This page does not authorize testing during development. At the later human playtest/release milestone, capture server frame time, client frame time, memory, network send/receive, replication cost, asset load time, and match completion rates across supported device classes. The owner has explicitly deferred playtesting until complete V1.

## Sources
- https://github.com/Roblox/creator-docs/tree/main/content/en-us/performance-optimization
- https://github.com/Roblox/creator-docs/blob/main/content/en-us/workspace/streaming/instance-streaming.md
- https://github.com/Roblox/creator-docs/blob/main/content/en-us/performance-optimization/design.md