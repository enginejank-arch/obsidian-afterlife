# V1 Implementation Sequence

Status: Proposed execution plan. Constraint: no testing during development; human playtesting only after complete V1.

## A — Project foundation
Establish Rojo-compatible source tree and project manifest; define strict Luau conventions and shared domain types; define configuration schema and place IDs; establish module ownership, bootstrap, service lifecycle, and source-to-vault links.

## B — Player identity and durable data
Player profile schema/versioning; session ownership/locking; load/save/autosave/shutdown/recovery; persistent currency, unlocks, home data, cosmetics, and role history; receipt ledger integration.

## C — Multiplayer foundation
MultiplayerConfig and LobbyPolicy; LobbyService lifecycle and membership; invitations, readiness, privacy, host reassignment, revision handling; MatchBackend reservation/idempotent transfer; MatchCoordinator reconciliation; WaitingRoomServer remotes and safe snapshots; Bootstrap and destination arrival validation.

## D — Match core
MatchService phases, timers, roster, disconnect handling; RoleService fair threat rotation; outcome and reward settlement; return/cleanup lifecycle. RewardPolicy and DisconnectPolicy design contracts must be approved before MatchPlace runtime wiring.

## E — Survivor gameplay
Resource nodes and gathering; inventory/equipment; crafting recipes and atomic resource consumption; construction placement/ownership/durability/repair; health/downed/captured state; objectives and escape conditions. ObjectiveInteractionAdapter contract defines the server-side validation boundary; no client may submit authoritative progress.

## F — The Forgotten Valley
Storm/flooding simulation; Disaster Controller interface and ability budget; hazard warnings and counterplay; infrastructure repair, pumps/barriers/elevated routes; evacuation objective chain and ending.

## G — The Hollow Forest
Warden custom character and movement controller; hunting/sense abilities; attack adjudication and hit validation; trap placement/lifetime/detection/disarm/limits; research-facility/forest escape objectives; survivor stealth and information systems.

## H — Shared world systems
Day/night cycle; Blackout if promoted; map event director; sound, lighting, weather, atmosphere, accessibility; mobile and PC controls.

## I — Persistent personal homes
Home plot/instance allocation; ownership/access permissions; decoration inventory and placement persistence; upgrade rules and capacity limits; social visits and moderation; optional home monetization.

## J — Monetization and live operations
Pass catalog and entitlement resolver; developer-product receipt processor; subscription resolver if approved; store UI and price retrieval; analytics taxonomy; Roblox discovery and TikTok acquisition strategy; moderation/admin tools; incident response/support; release and rollback plan.

## K — Complete V1 integration
Trace every approved requirement to an implementation module; resolve open product decisions required for release; reconcile source and vault contracts; static-review source for consistency/security; prepare platform configuration and release documentation; preserve Unverified status where runtime evidence is unavailable under the no-testing constraint.

## Dependency rule
Do not begin map-specific gameplay against placeholder APIs that are still changing. Shared domain contracts and match lifecycle must be stable enough for dependent systems.

## No-testing rule
No test files, test frameworks, test places, test sessions, automated test runs, or human play sessions are included before the V1 gate.