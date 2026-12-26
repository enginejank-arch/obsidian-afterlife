# No-Testing Build Constraint

Status: APPROVED — latest owner direction.

## Direction
Do not perform testing during the development phase. Do not schedule automated tests, unit tests, integration tests, test-place sessions, QA play sessions, or human playtesting before the complete intended V1 exists.

Human players become playtesters only after the intended V1 is fully implemented and the owner considers it ready for the operational/playtesting milestone.

## Conflict with older vault documents
Existing API contracts contain sections titled Testing Requirements, Required Testing, and implementation checklists that include tests. Those are legacy specification content and are superseded as development-workflow instructions by this document. Preserve historical contract text until it can be revised deliberately; do not execute its test instructions.

## Status vocabulary
- Specified: behavior is defined in approved documentation.
- Implemented: source/configuration has been authored.
- Static-reviewed: source has been inspected without execution.
- Platform-configured: required Roblox Creator Dashboard settings have been applied.
- Published: a release has been published to Roblox.
- Operationally observed: actual live operation has been observed.
- Unverified: runtime behavior has not been observed.

Do not label unexecuted source as operationally proven.

## Build discipline instead of tests
During development use requirements-to-module traceability, contract consistency review, static source inspection, dependency/ownership review, API documentation review, security-boundary review, configuration/schema review, official Roblox documentation research, and explicit known-unknowns.

These are non-runtime design and source reviews. Do not execute test scripts or simulate gameplay under this direction.

## Human playtesting gate
Human playtesting is deferred until both maps and required systems are implemented; lobby/match lifecycle and role selection exist; persistence, inventory, crafting, construction, objectives, rewards, and homes exist; monetization and entitlement handling are implemented/configured; UI, mobile/PC controls, moderation, analytics, and release operations are prepared; and the owner authorizes the milestone.

## Operational honesty
A GitHub repository cannot prove Roblox services are configured, an experience is published, purchases are live, or servers are operating correctly. Those claims require platform-side configuration and operational evidence after the permitted milestone.