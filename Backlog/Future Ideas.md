# AFTERLIFE — Future Ideas Vault

This is a parking lot, not a promise to ship every item. Keep ideas here so implementation focus does not erase potentially valuable later work. Promote an item into an approved specification only after checking scope, dependencies, player fairness, technical cost, and monetization integrity.

## Player experience and replayability

- **Rotating world modifiers:** Optional match modifiers that change routes, resource scarcity, weather, visibility, or objective order without invalidating the core win condition.
- **Environmental storytelling chains:** Collectible evidence that reveals the history of the Forgotten Valley and the research facility in the Hollow Forest.
- **Dynamic rescue scenarios:** Rescue targets or extraction routes that vary between rounds while remaining server-authored and readable.
- **Post-match personal recap:** Show objective contribution, teamwork actions, survival decisions, and threat performance without encouraging griefing or selfish play.
- **Spectator experience:** Safe, low-information spectator camera and post-elimination viewing rules that do not reveal survivor positions to the threat.
- **Party continuity:** Allow friends to remain grouped between matches without bypassing matchmaking capacity or fair threat rotation.

## Long-term progression

- **Account-wide codex:** Lore, discovered evidence, creature observations, map records, and achievement history.
- **Non-power progression tracks:** Unlock titles, banners, emotes, lobby cosmetics, animations, and profile presentation without selling match power.
- **Role mastery records:** Separate survivor and threat progression that rewards varied play and cooperative behavior.
- **Seasonal narrative chapters:** Time-bounded story arcs with permanent access to essential lore after the season ends.
- **Player commendations:** Structured post-match recognition with abuse-resistant limits and no direct currency value.

## Monetization candidates — later review

- **Cosmetic-only premium catalog:** Character outfits, survivor gear skins, Warden visual variants, emotes, banners, and lobby presentation.
- **Supporter bundles:** Clearly described cosmetic bundles with no gameplay advantage.
- **Seasonal cosmetic pass:** Transparent reward track with earnable and premium cosmetic paths; avoid FOMO around core gameplay content.
- **Private server customization:** Cosmetic lobby themes, map rotation preferences, and private-match presentation controls where platform rules allow.
- **Creator cosmetics:** Carefully moderated collaborations with clear revenue-sharing and IP permissions.

Monetization guardrails: no paid combat advantage, no pay-to-win threat abilities, no paid access to essential survival tools, no manipulative random-reward mechanics, and no deceptive purchase UI. Roblox platform policies and current commerce requirements must be reviewed from GitHub-hosted official source material before implementation.

## Accessibility and usability

- **Threat readability options:** Independent settings for threat visual effects, audio cues, screen shake, and high-contrast warnings.
- **Color-independent signals:** Do not communicate critical danger solely through color.
- **Mobile-first interaction presets:** Contextual interaction radius, scalable touch targets, and configurable HUD placement.
- **Subtitles and directional audio captions:** Player-controlled accessibility options for important environmental and threat cues.
- **Motion comfort:** Camera shake, field-of-view effects, and flashing intensity controls.

## Operations and integrity

- **Server health telemetry:** Privacy-conscious operational counters for match start failures, transfer reconciliation age, server shutdown recovery, and economy anomalies.
- **Abuse-resistant report flow:** Match-scoped reports with rate limits, evidence minimization, and clear moderation escalation.
- **Economy ledger:** Append-only transaction history for earned and purchased currency, idempotent grants, and reconciliation.
- **Live-ops configuration:** Versioned server-side event configuration with rollback-safe activation.
- **Content version compatibility:** Explicit schema versions for player data, match payloads, and reserved-server transfer records.
- **Incident playbooks:** Document response steps for stuck transfers, data-store degradation, exploit waves, and failed releases.

## Map and threat expansions

- **Forgotten Valley secondary disasters:** Landslides, infrastructure failures, extreme cold, or cascading power failures after the initial storm/flood experience is stable.
- **Hollow Forest Warden variants:** Distinct visual identities and carefully differentiated play styles, not simple stat upgrades.
- **Environmental ecosystem simulation:** Wildlife, sound propagation, weather, and reactive foliage that provide information to both sides without creating hidden unfair advantages.
- **Map event director:** Server-owned pacing system that selects from authored events based on match state and player activity.

## Deferred — needs core design approval

- AI-controlled threat fallback when no human threat player is available.
- Exact Blackout effects, duration, counterplay, and map-specific variations.
- Hollow Forest capture, incapacitation, rescue, and elimination rules.
- Threat disconnect replacement versus match termination.
- Exact player readiness policy.
- Match duration and phase schedule.
- Personal housing economy and persistence boundaries.

## Promotion rule

An idea moves from this vault into implementation only when its player-facing purpose, exploit surface, server ownership, data impact, monetization impact, accessibility impact, and dependencies are written down. Keep the idea here if it is not ready.


## New ideas surfaced during foundation implementation

- **Transfer recovery console:** A server-authorized operator view for pending/partial transfer records, including exact roster, arrival, failure, and retry status. Never expose StartToken or ReservedServerId to clients.
- **Partial-arrival rescue:** Retry only confirmed non-arrived players into the same reserved server; never replay a full roster after a partial arrival.
- **Profile session handoff:** A controlled lease handoff protocol between LobbyPlace and MatchPlace that reduces profile-lock wait during teleport.
- **Profile migration registry:** Versioned, one-way migration modules with rollback notes and an operator-visible migration status.
- **Purchase reconciliation dashboard:** Surface unknown ProductIds, NotProcessedYet age, PurchaseId grant status, and catalog mismatches without exposing receipt secrets.
- **Entitlement reconciliation:** Periodically compare server-side gamepass ownership with applied cosmetic/perk entitlements.
- **Progression seasons:** Optional seasonal cosmetic/achievement tracks that never reset essential account ownership or survival capability.
- **Objective interaction adapters:** Reusable server-side distance, line-of-sight, tool, cooldown, and action-token validation before ObjectiveService receives progress.
- **Map content validator:** An editor/CI utility that validates every map template's spawn markers, objective graph, resource markers, shelter zones, and required threat-specific objects before publishing.
- **Map performance budgets:** Per-map budgets for parts, scripts, streaming regions, physics assemblies, and replicated effects.
- **Threat disconnect recovery:** A documented grace/rejoin window and a no-duplicate role assignment rule before selecting AI fallback or ending the match.
- **Reward anti-farming model:** Match participation, contribution, AFK, disconnect, and repeat-party signals that protect the economy without rewarding selfish play.
- **Cosmetic entitlement portability:** A single server-owned entitlement catalog shared by lobby, match, and future social places.
- **Transaction ledger compaction:** A safe way to bound profile size while preserving receipt/reward idempotency and auditability.

These are deferred concepts, not approved V1 requirements. The current code establishes interfaces for several of them but does not imply the features are shipped.


## Roblox discovery and TikTok growth ideas — later review

- **AFTERLIFE clip library:** A consent-aware catalog of short vertical clips grouped by map, role, threat moment, teamwork, and update theme. Only use footage from real approved builds.
- **Match-moment capture:** A future opt-in, privacy-reviewed way to flag a standout match moment for manual creator editing; never auto-capture private chat or expose player identifiers.
- **Creator collaboration kit:** Approved logo, key art, map descriptions, role descriptions, capture guidelines, and accurate feature list for creators.
- **Community creator program:** Transparent creator attribution and optional affiliate rewards, subject to platform rules, fraud controls, and budget approval.
- **Map/role short-form series:** Repeatable TikTok concepts such as "one player controls the storm", "Warden vs survivors", and "last evacuation route" once those systems are genuinely playable.
- **Creator feedback pipeline:** Collect public feedback themes from creator/community posts and route them into a product backlog without treating likes/views as proof of retention.
- **Share-link attribution:** Distinct official Roblox share links for TikTok organic, TikTok paid, creator posts, and community channels; compare visits to first match and return cohorts.
- **Update launch pack:** Each real game update ships with accurate Roblox thumbnails, short clips, patch notes, creator brief, and a clear in-game reason to return.
- **Post-match share card:** Optional privacy-safe, non-sensitive match recap graphic suitable for manual sharing, with no player name or private statistics unless explicitly permitted.
- **Manual publishing first:** Keep TikTok publishing human-reviewed in V1. Consider official Content Posting API automation only after current developer eligibility, app review, scopes, creator authorization, and moderation requirements are verified.

## Roblox product metrics to design around

- First-session play-through and bounce.
- Day 1, Days 2–7, and Days 8–28 play days and playtime.
- Intentional co-play and private-group rematches.
- Qualified play sessions.
- Spend days and Robux spent, while preserving non-pay-to-win fairness.
- Match start success, complete roster arrival, match completion, reward settlement, and receipt grant reliability.

These are design and research ideas, not promises about platform ranking or guaranteed growth.

## Additional future ideas — discovery, safety, operations, and lifecycle

- **Lifecycle cancellation token:** A shared generation token for MatchRuntimeService startup, delayed retries, and shutdown so a stale worker cannot start a match after teardown.
- **Disconnect decision state machine:** Separate disconnect observation from policy decision pending/committed; make policy retries idempotent and visible.
- **Lease-aware mutation guard:** Evaluate profile lease expiry at each DataStore transform invocation; capture no stale wall-clock value outside a yielding UpdateAsync operation.
- **Durable cleanup journal:** Track objective/map local cleanup separately from durable role-history finalization, with retryable pending stages and operator visibility.
- **Receipt exception console:** Show product ID, receipt deferral reason, player profile readiness, and retry age without exposing purchase secrets or private data.
- **Creator asset provenance log:** Track source, creator permission, map/version, and claim accuracy for every thumbnail, icon, and social clip.
- **Channel-specific share links:** Separate TikTok organic, creator collaborations, Roblox group/community, and other external sources; compare visits to first match and returns.
- **Integrated-chat-safe tactical UI:** Use fixed Quick Words/pings and contextual HUD cues rather than custom radio/chat parsing.
- **No-chat-content telemetry:** Measure channel use and action outcomes without storing player message text.
- **Content quality release checklist:** Confirm custom thumbnail, accurate title/description, original icon, and real gameplay screenshots before public discovery.
- **Creator consent registry:** Track permission for player likeness, voice, usernames, creator clips, and cross-platform reuse; default to no identifiable reuse without permission.

These are deferred design concepts. They do not authorize implementation or testing.
- **Durable transfer launch lease:** Persist claim owner/generation/expiry and distinguish claim, teleport entry/return, and arrival evidence so process restart recovery is safe without replaying a full roster.
- **Settlement-pending match state:** Freeze gameplay outcome once, close gameplay, and continue reward reconciliation durably outside the match timer lifecycle.
- **Transfer incident timeline:** Operator-readable, secret-free timeline for claim, launch, teleport failure, player arrival, partial retry, and completion.
- **Reward recovery queue:** Durable queue keyed by MatchId with immutable outcome and idempotent per-player grant receipts.

Deferred design concepts only; no implementation or testing authorized.

## Lobby and matchmaking follow-up ideas

- **Closed-lobby retention policy:** Owner-approved TTL or bounded in-memory archive; never prune active/Locked/Transferring records or durable transfer evidence.
- **Lobby lifecycle cleanup event:** One idempotent Closed event consumed by MapVoteService, notification adapters, and diagnostic retention.
- **Map-vote state disposal:** Release vote state when its lobby closes; optionally retain only a bounded summary if diagnostics require it.
- **Coordinator cancellation generation:** Prevent already-running start/transfer workers from beginning new side effects after coordinator teardown.
- **Transfer recovery operator queue:** Durable, auditable RecoveryRequired cases for full-launch ambiguity and per-player retry exhaustion.
- **API contract drift ledger:** Track each contract's source signatures, source-authored status, static review, integration, and operational verification separately.
- **No-vote fallback decision:** Explicitly choose re-vote, host selection, or approved deterministic default; do not silently pick a map.

All items are deferred design concepts; no implementation or testing authorized.


## Configuration and decision follow-ups

- **Readiness policy decision:** Decide whether every member must be ready, whether the host can force-start after a countdown, or whether another explicit quorum applies.
- **Per-map phase schedule:** Separate Forgotten Valley and Hollow Forest timing curves; document early objective completion and server interruption behavior.
- **No-vote UX:** Provide an approved re-vote or host-selection path rather than silently inventing a default.
- **Rate-limit feedback:** Design consistent retry-after messaging and disabled-state UI for each WaitingRoom action.
- **Invite lifecycle UX:** Show expiry, revoke/replace behavior, and clear feedback for already-in-lobby invitees.
- **Recovery escalation ownership:** Define who/what owns unresolved reward and transfer records after automatic retry budgets end.
- **Configuration provenance:** Each config field should carry status (Approved, Provisional, Platform-required), owner, and source decision link.

Deferred concepts only; no implementation or testing authorized.


## Role assignment and fairness follow-ups

- **Durable finalized role-selection marker:** Retain a terminal MatchId selection record or document a stronger match-lifecycle invariant before removing the per-match idempotency key.
- **Pending role-selection reconciler:** Resume Pending/Retryable selection claims from the authoritative match record after process restart.
- **Role-history recovery journal:** Track match-key reservation, per-user history commit, and terminal finalization separately.
- **Fairness policy explainer:** Document the exact priority ordering (never selected, oldest threat assignment, longest lobby wait) and expose only privacy-safe player-facing feedback.
- **Role candidate eligibility contract:** Align role selection with DisconnectPolicy, rejoin grace, and AI threat fallback decisions.

Deferred design only; no implementation or testing authorized.

## Runtime integrity and monetization operations — deferred design queue

- **Match runtime lifecycle generation:** Every yielding startup worker captures a generation; teardown invalidates it, and every state-changing continuation checks it after yield boundaries. Define compensation when initialization partially succeeds before cancellation.
- **Immutable reward settlement identity:** Persist outcome, policy version, participant, and canonical grant fingerprint with each reward transaction. A repeated transaction key with a different fingerprint must become a conflict, not a successful duplicate.
- **Per-player settlement ledger:** Durable Pending/Granted/Conflict/OperatorReview state for each participant, with restart-safe retry scheduling and auditable terminal disposition.
- **Receipt operations console:** Queue age, ProductId mapping, profile-lock waits, retry reason, durable grant state, and operator disposition for receipts remaining NotProcessedYet. Never expose receipt secrets.
- **Cross-place entitlement contract:** One server-owned catalog and consistent entitlement evaluation across LobbyPlace and MatchPlace, including cache freshness and failure behavior.
- **Bootstrap dependency manifest:** Machine-readable source of required services, policies, assets, configuration, and startup order; report missing dependencies before any approved integration work.
- **Map content manifest:** Versioned map contract for spawn points, objective graph, role-specific assets, extraction conditions, resource markers, and required adapters.
- **Objective adapter coverage ledger:** Track each objective action's server-side distance, line-of-sight, role, tool, cooldown, token, and state validation requirements.
- **Transfer recovery discovery:** Durable enumeration/lease ownership for unresolved transfer records after source-server restart, with explicit ambiguous-teleport treatment and operator queue.

These are design/backlog items only. They do not authorize new gameplay implementation or catalog activation.

## Admission, persistence lifecycle, and objective graph — deferred design queue

- **Generation-owned admission workers:** Give every MatchArrivalService worker a lifecycle token; invalidate on Destroy and suppress all post-teardown attributes/events. Carry the token through delayed retry callbacks.
- **Reconnect-safe profile loading:** Track each profile load by UserId generation plus Player instance identity. Older workers must never clear a newer worker's loading slot or publish a stale ProfileLoaded event.
- **Async teardown registry:** Shared design pattern for spawned workers across admission, profile loading, match startup, and transfer coordination; track cancellation, yield boundaries, and side-effect suppression.
- **Roster-feasible objective definitions:** Reject map objective definitions whose RequiredPlayers exceeds the admitted roster size; preserve authored values and identify the exact invalid objective.
- **Objective dependency failure policy:** Decide between descendant failure, alternate dependency branches, or explicit recovery objectives when a prerequisite fails.
- **Final escape manifest:** Per-map declared final-escape objective count, dependencies, role ownership, and outcome mapping; validate the authored graph against the approved win condition.
- **Map preflight manifest:** One server-side preflight report combining marker structure, objective schema/graph, roster feasibility, required map assets, and map content version.

These are design ideas only. They do not authorize new gameplay behavior or implementation.


## Match outcome recovery and contract hygiene — deferred design queue

- **Disconnect consequence state machine:** Per-user Observed/Resolving/Applied/FailedRetryable state; ensure a retry never decrements survivor count twice and policy failures remain recoverable.
- **Durable cleanup ledger:** Track objective cleanup, role assignment cleanup, role-history finalization, map destruction, and other teardown steps independently; surface unresolved durable work to recovery operations.
- **Role selection reconciler:** Discover and reconcile stale Pending/Committed match-selection records after process restart, with explicit lease/ownership and operator disposition rules.
- **Canonical contract registry:** Identify one current contract per module; label historical drafts superseded and link them to the current source-reconciled contract. Preserve archive history rather than deleting it.
- **No-testing archive annotation:** Historical test checklists remain preserved as historical text but are never treated as an active workflow or authorization.

These are design backlog items only; no behavior or implementation is authorized.


## Profile ownership and durable ledger design — deferred queue

- **Unique profile lease token:** Persist a unique token/generation with JobId; require exact token match for heartbeat renewal, release, and all owned mutations. Fence old Player instances and in-flight yielding workers after reconnect.
- **Reward transaction fingerprint:** Store canonical immutable grant identity (currency, experience, sorted stats, cosmetic IDs, policy/version) with each transaction ID; reject changed-payload replay.
- **Purchase receipt fingerprint:** Bind PurchaseId to ProductId, catalog version, and canonical immutable grant definition; route mismatches to durable operator review.
- **Profile schema validator:** Validate every nested map's key/value types, cardinality, and encoded size; quarantine malformed data rather than shallow-copying unknown values.
- **Idempotency ledger lifecycle:** Define retention horizon, archival, partitioning, and checkpoint recovery without silently deleting replay protection.
- **Profile recovery tooling:** Design backup/restore, migration audit, corruption quarantine, and support-side transaction lookup before increasing schema version.

Design backlog only; no implementation or tests authorized.


## MatchPlace composition and content manifest backlog

- **MatchPlace composition root:** explicit dependency graph and reverse-order lifecycle ownership for role history, roles, map loading, objectives, rewards, match lifecycle, and runtime coordinator.
- **Map content manifests:** versioned manifests for Forgotten Valley and Hollow Forest covering spawn folders, objective graph, contributor feasibility, final escape cardinality, resource nodes, shelter zones, and threat spawn.
- **Content readiness gate:** refuse match start until map assets, objective adapters, map-specific threat kit, and all required shared gameplay dependencies are present and version-compatible.
- **Gameplay service inventory:** design boundaries for inventory, resources, crafting, construction, shelter integrity, health/damage, incapacitation/rescue, day/night, Blackout, player homes, and UI/accessibility.
- **Two-place integration ledger:** track source-authored, statically reviewed, integrated, platform-configured, operationally observed, and unverified statuses separately.

Design backlog only; no source implementation or tests authorized.


## Transfer recovery and lobby commitment — deferred design queue

- **Retry claim fencing:** durable per-player retry owner token/generation; side effects and result writes must verify current ownership; define safe lease expiry for yielding TeleportAsync.
- **Launch intent reconciler:** explicit claim/dispatch/acknowledgement/arrival phases for LaunchRequested, with no blind relaunch after ambiguous side effects.
- **Durable transfer recovery index:** enumerate unresolved transfer records after server restart and expose Pending/RetryLimitReached states to operator workflows.
- **Teleport failure event correlation:** one active transfer generation per player/destination; generation-conditional mapping and diagnostics for uncorrelated callbacks.
- **Transfer commitment policy:** owner-approved voluntary leave, disconnect, roster withdrawal, cancellation, rejoin, and support/refund rules after MarkTransferring.
- **Lobby-to-backend roster reconciliation:** define an explicit protocol for post-commit roster changes without allowing LobbyService to mutate backend durable state implicitly.

Design backlog only; no code changes or tests authorized.


## Match initialization and shutdown recovery — deferred design queue

- **Service lifecycle generations:** MatchService and MatchRuntimeService capture generation tokens for async workers; invalidate before Destroy and recheck after every yield and before publishing state.
- **Generation-scoped compensation:** stale MatchService initialization cleans only map/objective/role resources acquired by its own generation.
- **Profile load worker identity:** replace `_loading[userId]` boolean ownership with a per-Player worker token/generation; only its owner may clear state or publish completion.
- **Shutdown coordinator:** shared deadline across both place bootstraps; stop new work, invalidate workers, stop heartbeat renewals, then attempt durable lease release.
- **Cleanup result reporting:** Destroy contracts return structured per-service success/failure/timeout results; expose unresolved profile leases without claiming successful release.
- **Lease expiry recovery:** define safe next-server reclaim after failed or timed-out shutdown release; do not make lease cleanup depend on process-local state.

Design queue only. No source edits, tests, or runtime changes.


## Transfer retry lease hardening — deferred design

- **Transform-local lease clock:** Derive lease comparison and expiry from a fresh clock read inside each UpdateAsync transform invocation, not from a timestamp captured before a yielding/retried transform.
- **Per-user retry fencing:** Persist claim token and generation; require exact ownership for every post-TeleportAsync result mutation.
- **Arrival-dominant reconciliation:** A verified reserved-server arrival must not be undone by a stale TeleportInitFailed callback or retry worker.
- **Claimed-player disappearance handling:** Define the durable state and operator diagnostics when a player disconnects after claim but before TeleportAsync begins.

These are design requirements only; no source implementation or testing is authorized by this review.


## Profile-session and role-history recovery hardening — deferred design

- **Player-bound profile worker token:** Bind every load worker to a unique generation and exact Player instance; stale workers cannot clear, publish, kick, or mutate a successor's state.
- **Durable profile lease fencing:** Persist lease token/generation; compare exact ownership inside renew, release, and owned mutations. A stale release must never clear a successor lease.
- **Role-selection claim fencing:** Give each MatchId Pending claim an attempt token/generation; every Retryable/Committed transition must compare the exact claim owner.
- **Role-history saga reconciler:** Persist/query unresolved claim, user-history commit, and finalization phases. Add operator-visible conflict/quarantine states rather than relying only on a later AssignRoles retry.
- **Selection tombstones:** Preserve duplicate-selection protection after local match cleanup through compact, verifiable durable records and an explicit retention policy.

These remain design proposals pending authorization and platform-specific review; no source implementation is implied.


## New ideas — objective capacity and reward integrity

- **Objective graph budget profile:** Define per-map limits for objective nodes, total dependency edges, per-node fan-in, and dependency depth; reject out-of-budget authored graphs before match initialization.
- **Immutable match reward manifest:** Persist the terminal outcome, roster/role snapshot, policy/catalog revision, and exact per-user grants before the first reward write; retries must replay the same manifest.
- **Reward grant fingerprint:** Store a canonical grant fingerprint with each transaction ID and treat payload mismatch as a conflict requiring operator reconciliation, not duplicate success.
- **Reward policy migration ledger:** Correct policy mistakes through explicit compensating entries with audit metadata rather than silently recalculating already-pending match rewards.

Deferred design ideas only; no implementation or testing authorized.


## New ideas — map capacity and settlement operations

- **Versioned map content manifest:** Define required marker names, classes, cardinalities, content version, supported features, and validation results per map.
- **Roster-capable spawn layout:** Require enough distinct survivor spawn positions for the approved maximum roster or an explicitly approved deterministic allocation scheme with overlap prevention.
- **Resource/shelter content schema:** Validate actual marker contents and per-map minimums instead of treating empty folders as complete content.
- **Per-user reward settlement view:** Expose Pending/Applied/Conflict states, immutable manifest fingerprint, policy revision, and secret-free failure reason for each participant.
- **Survivor reconnect grace policy:** Decide whether a disconnected survivor is immediately eliminated or can rejoin during a bounded grace period; define objective quorum and outcome interactions before implementation.

Deferred design ideas only; no implementation or testing authorized.


## New ideas — transfer state integrity and recovery operations

- **Monotonic per-user transfer state:** Represent transfer progression with explicit states and legal transitions; verified arrival is authoritative and cannot be overwritten by a late failure callback.
- **Attempt-correlated failure events:** Correlate TeleportInitFailed observations to immutable transfer attempt IDs and ignore stale events after arrival or superseding attempts.
- **Lease-fenced retry executor:** Each per-user retry lease carries a unique token/generation; workers prove ownership immediately before side effects and after every yield.
- **Durable recovery queue:** Persist watcher exhaustion, ambiguous launch, and retry-limit cases with safe operator disposition and audit history; recover queue items after server replacement.
- **Admission lifecycle generation:** Invalidate all in-flight admission workers on service destruction and require exact Player identity before publishing admission outcomes.

Deferred design ideas only; no implementation or testing authorized.


## New ideas — research evidence governance

- **Claim provenance ledger:** Track each material research claim with source URL, date, metric definition, population, geography, caveat, and retrieval/read/cross-check/application status.
- **Benchmark cohort register:** Keep illustrative platform examples separate from actual category-matched experience benchmarks and internal targets.
- **Deferred playtest package:** Preserve the Research/09 methodology as a future playtest plan, but do not execute it until the V1 gate and explicit user authorization.
- **Evidence-backed release gates:** Require each V1 gate to link to a concrete artifact or observation; do not infer operational readiness from source-authored code or static review.

Deferred design ideas only; no implementation or testing authorized.


## New ideas — purchase integrity and profile data safety

- **One canonical grant schema:** Version DeveloperProduct grant definitions and use the same strict validator for catalog startup and durable fulfillment. Unknown fields fail closed; unsupported fields cannot be silently ignored.
- **Receipt grant fingerprint:** Persist PurchaseId, ProductId, catalog revision, canonical grant fingerprint, and fulfillment state together. Duplicate success requires exact identity; a changed grant becomes a durable conflict requiring operator disposition.
- **Profile ledger integrity envelope:** Validate every key/value and nested record before use, with per-map and whole-profile size budgets. Distinguish corrupt profile data from transient DataStore failures.
- **Idempotency-preserving repair:** Quarantine malformed ledger entries and require audited recovery; never truncate or discard purchase/reward transaction evidence to fit a size limit.
- **Receipt diagnostic correlation:** Distinguish callback exceptions from ordinary persistence rejections and record bounded, sanitized correlation details.
- **Exact lease and worker fencing:** Durable lease token/generation plus exact Player instance mapping for profile renew/release/mutation; worker tokens for profile loading.

Deferred design ideas only; no implementation or testing authorized.


## New ideas — research-to-product design mapping

- **Two-threat learning grammar:** Distinct Warden and Disaster Controller fantasies with shared match language: role, pressure, preparation, objectives, escape, and result.
- **Transparent survivor contribution vocabulary:** Explain teamwork, rescue/assist, and objective contribution without opaque farming incentives; reward amounts remain blocked on RewardPolicy.
- **Privacy-safe match recap:** A result artifact with outcome, role, objectives, and next action; define data minimization, consent, and retention before share/export design.
- **Mobile-first interaction specification:** Touch targets, camera clarity, scalable text, readable HUD, accessible audio alternatives, and low-bandwidth settings for both maps.
- **Acquisition quality gate:** Defer creator/TikTok promotion until operational readiness and retention evidence; measure acquired cohort quality rather than raw views.
- **Evidence validation queue:** Reconcile platform metric definitions, D7 wording, 2026 discovery instrumentation changes, audience mix, and current monetization eligibility before adopting targets.

All are future design hypotheses, not approved features. No implementation or testing authorized.


## New ideas — platform-signal research governance

- **28-day retention lens:** Keep D1, D2–7, and D8–28 behavior distinct when eventually designing retention instrumentation; do not optimize only click-through or raw playtime.
- **Intentional co-play quality:** Future social features should measure successful friend joins and meaningful co-play rather than simply adding invites or party prompts.
- **Moments-ready but privacy-safe:** Design visually legible match events and consent-safe recap data; do not assume automatic video capture or publishing is approved.
- **Competitor watchlist discipline:** Record dated snapshots and inspect loops, social systems, onboarding, and ethical monetization; never clone a competitor or present a qualitative watchlist as a revenue ranking.
- **Evidence status for platform claims:** FACT labels in the game's research document still require a source URL, retrieval date, scope, and cross-check before being used as an Afterlife target.

All are deferred design hypotheses. No tests or implementation authorized.


## New ideas — release gate evidence and ownership

- **Gate evidence ledger:** Each V1 requirement must link to its source, integration owner, platform configuration, and operational evidence; status cannot be inferred from commits or code presence.
- **Dependency-first completion:** Resolve policies, authored content, server adapters, and composition dependencies before calling MatchPlace gameplay integrated.
- **No additive completion percentage:** Track dependent release gates individually instead of inventing an overall percentage that hides critical blockers.
- **Closed playtest gate:** Keep the human-playtest gate explicitly closed until full functional, operational, monetized V1 and owner authorization.

Deferred design/process ideas only; no implementation or testing authorized.


## New ideas — creator enablement and content safety

- **Three-platform content architecture:** Roblox is the interactive product, YouTube is searchable long-form/live fandom, and TikTok is fast discovery/search/remix. Adapt one truthful moment natively per platform.
- **Role/map creator brief:** Prepare accurate role explanations and map identity sheets only after content and UI are integrated; clearly label planned vs shipped features.
- **Creator challenge contract:** Future challenge sessions require versioned rules, host permissions, reward isolation, private-server controls, and no matchmaking/economy bypass.
- **Spectator privacy boundary:** Any future spectator/replay design must prevent disclosure of hidden role information, survivor positions, join tokens, or reserved-server identifiers.
- **Consent-first highlights:** No automatic capture/public sharing of player identifiers, chat, or voice; future submissions require opt-in, moderation, rights clearance, and deletion policy.
- **Qualified creator attribution:** Evaluate qualified first sessions, retained cohorts, and meaningful co-play—not raw views or unqualified clicks.
- **Truthful promotion gate:** Marketing assets must match the current published build; no concept abilities, maps, events, or paid features may be advertised as live.

All are proposed and unapproved. No creator campaign, feature, monetization SKU, testing, or implementation is authorized.


## New ideas — gated measurement and experiment governance

- **Qualified first-session activation:** distinguish lobby/teleport arrival from server-authoritative core-loop action and valid match completion.
- **Metric dictionary before dashboards:** define D1, D2–7, D8–28, play days, co-play, creator-qualified visit, purchase conversion, and safety denominators before collecting data.
- **Experiment preregistration:** future experiments require a falsifiable hypothesis, eligible cohort, randomization, observation window, sample-size rationale, guardrails, stop conditions, and archived result.
- **Platform metric separation:** never merge Roblox visits, YouTube views, TikTok views, concurrent users, and retained players into one conversion rate without a documented attribution model.
- **Monetization trust dashboard:** measure payer and non-payer retention, refunds, complaints, and fairness alongside conversion/revenue.
- **Source citation correction queue:** Research/16's YouTube CEO reference uses a generic blog landing page; resolve exact dated source before public reuse.

All are future design requirements. Research/16's 12 experiments remain blocked and unauthorized. No tests, telemetry rollout, or implementation authorized.


## New ideas — serial story and retained audience

- **One real match, multiple episodes:** role premise, pressure decision, outcome, learning guide, and community takeaway—each adapted natively for platform.
- **Parallel threat identity series:** Warden and Disaster Controller can have parallel editorial structures after real kits and canonical presentation exist; never invent abilities or lore.
- **Versioned content metadata:** tie every creator asset to game build, map/ruleset revision, role/mechanic shown, live/planned status, consent, rights, and destination.
- **Shorts-to-depth ladder:** use short-form discovery to introduce a truthful premise, then searchable guides/long-form to support mastery and repeat viewing.
- **Content-to-cohort attribution:** separate viewers, clicks, visits, qualified first sessions, match completion, D1/D2–7/D8–28, and meaningful co-play.
- **Editorial canon/safety rules:** distinguish canon from theory; avoid private identifiers, hidden role information, fake scarcity, and unsupported feature claims.

All are proposed editorial/product designs. No campaign, feature, test, or implementation is authorized.


## New ideas — evidence quality and forecast controls

- **Metric provenance tags:** Every number should carry source class, publication/retrieval date, denominator, geography, period, definition, and caveat.
- **Platform-native measurement:** Never merge Roblox retention cohorts, YouTube video/channel analytics, and TikTok post/account analytics into a single synthetic retention score.
- **Forecast confidence discipline:** Use platform-wide trends only as hypotheses; require separate Afterlife addressable-audience and cohort evidence before forecasting success or revenue.
- **Conflict ledger:** Preserve conflicting source values and periods rather than selecting the most favorable number; reconcile only when definitions align.
- **Third-party methodology review:** Treat Activate/Tubular, Stream Hatchet, and compiled TikTok MAU figures as estimates until coverage, taxonomy, and methodology are documented.

All are research governance designs. No experiments or implementation authorized.


## New ideas — MatchPlace and ownership fencing (2026-12-26)

- **Settlement worker generation:** bind every MatchService reward settlement to exact match reference, MatchId, and service generation; stale post-yield continuations must not publish state after Destroy.
- **Durable settlement shutdown contract:** decide bounded shutdown wait versus pending durable settlement/reconciler; preserve immutable outcome and policy fingerprints with per-player status.
- **Tokenized profile sessions:** persist LeaseToken + LeaseGeneration and require exact match in UpdateAsync mutations, renewal, and release; JobId alone is insufficient for same-server reconnects.
- **Stale PlayerRemoving guard:** an old Player object's release must not clear a newer Player session for the same UserId.
- **MatchPlace composition readiness:** explicit readiness only after MatchRuntimeService, all gameplay dependencies, approved policies, profile listeners, and arrival listeners are composed in correct order.
- **Failure-aware teardown:** track per-subsystem cleanup state and expose failed cleanup/settlement work to durable operator recovery.

All are design requirements only. No source implementation, tests, or playtesting authorized.


## New ideas — competitive differentiation and concept triage

- **Do not chase the chart:** use competitor patterns as design pressure, not as instructions to clone current leaders or add every trending loop.
- **Asymmetric agency as signature:** keep a player-controlled threat with distinct role objectives as the central differentiator from co-op-only survival games.
- **Survivor interdependence:** make shared objective/resource/shelter decisions meaningful before adding collection, tycoon, or social-sandbox layers.
- **Map identity:** each map should change routes, pressure, risk, and objective trade-offs—not only art.
- **Match-story readability:** opening, escalation, decisive objective, result, and return should be understandable to players and creators.
- **V1 scope filter:** defer creator-controlled events, UGC, trading, subscriptions, player shops, rewarded video, procedural content, and public spectator/replay systems until separate safety, moderation, fraud, privacy, and operations design exists.
- **Concept-fit shortlist:** co-op night-shift survival, asymmetric hide-and-build, disaster-response roles, haunted camping, shared blackout, and rescue/rebuild are adjacent inspiration only; no new feature is approved.
- **Monetization trust filter:** consider direct cosmetics and emotes only after operational V1; exclude pay-to-win, manipulative scarcity, distress prompts, and paid accessibility.

All proposals remain unapproved and design-only.


## Wave 23 — Map content and interaction architecture ideas (deferred)

- [ ] Define a versioned map manifest and immutable content fingerprint per map.
- [ ] Define eleven-survivor spawn capacity and deterministic allocation/fallback rules for both maps.
- [ ] Create map-specific objective graph authoring sheets with explicit required/optional branches, failure propagation, reachability, and one final escape outcome by default.
- [ ] Review proposed objective graph ceilings (64 nodes, 128 edges, fan-in 8, depth 16) before approval; they are not measured or approved limits.
- [ ] Define stable resource-node and shelter-zone schemas, capacity, interaction, and lifecycle policies.
- [ ] Design a server-owned adapter registry with narrow capabilities; remote handlers must never call ObjectiveService progress methods directly.
- [ ] Define match/content-generation-bound idempotency for resource reservations and objective interactions.
- [ ] Specify content migration and rollback compatibility across manifest/schema versions.
- [ ] Author map-specific hazard/monster interaction contracts without inventing balance values.

See Research/40 and API Contracts/MapLoader - API Contract v1. These are deferred design ideas, not implementation authorization.


## Wave 24 — Role-history recovery ideas (deferred)

- [ ] Add unique claim token and monotonic claim generation to every role-selection saga transition.
- [ ] Design a durable Pending-claim discovery index linked to authoritative match records.
- [ ] Replace immediate match-selection deletion with Finalized/Expired tombstones and owner-approved retention/compaction.
- [ ] Add schema versioning, strict record validation, quarantine, and idempotent migration for fairness history.
- [ ] Fence every yielding RoleHistoryStore operation against service-generation invalidation and stale match ownership.
- [ ] Define repair policy for malformed role-history records without silently resetting fairness.
- [ ] Decide the durable recovery owner, terminal retention horizon, fairness priority semantics, and AI threat fallback.

See Research/41 and API Contracts/RoleHistoryStore - API Contract v1. Design only; no source implementation or testing authorized.


## Wave 25 — Transfer recovery and monotonicity ideas (deferred)

- [ ] Introduce per-user retry ClaimToken, ClaimGeneration, and AttemptId with compare-and-swap ownership.
- [ ] Separate dispatch-attempt observations from whole-transfer terminal state.
- [ ] Enforce Completed and Arrived as monotonic terminal evidence in every durable transform.
- [ ] Treat ambiguous TeleportAsync outcomes as reconciliation/manual-review states, not automatic relaunch permission.
- [ ] Persist a restart-discoverable transfer recovery index and operator disposition trail.
- [ ] Fence MatchBackend/MatchCoordinator/MatchArrivalService workers after every yield and before publishing or dispatching.
- [ ] Make late failure callbacks idempotent diagnostics when verified arrival already exists.

See Research/42 and MatchBackend Transfer Recovery API Contract v1. Deferred design only.


## Wave 26 — Shared gameplay domain ideas (deferred)

- [ ] Define the PlayerCondition state machine for injury, incapacitation, rescue, elimination, and disconnect/rejoin.
- [ ] Author a versioned match item catalog and capacity model with no persistent power advantage.
- [ ] Define resource-node transactions with atomic node debit and inventory grant.
- [ ] Define recipe schema, input reservation, craft completion, interruption, and refund/reconciliation semantics.
- [ ] Specify shelter construction, integrity, repair, protection, and bounded structure budgets.
- [ ] Design a server-owned Environment clock and map-specific phase/hazard schedule.
- [ ] Define distinct Disaster Controller and Warden controller contracts with server-side authority.
- [ ] Connect successful domain transactions to objective progress through idempotent reconciliation events.
- [ ] Keep all temporary match state separate from persistent profiles and frozen reward settlement.

See Research/43 and Shared Gameplay Domain API Contract v1. No implementation or testing authorized.


## Wave 53 — Roblox engineering and presentation ideas (deferred)

- [ ] Create a remote catalog with schema, authority, rate policy, idempotency, revision, privacy, and error projection per action.
- [ ] Define typed shared command/result/snapshot contracts without placing secrets or authority in replicated code.
- [ ] Design a client snapshot store that deduplicates EventId, ignores stale revisions, and resyncs on gaps.
- [ ] Define physics ownership per assembly class and server-side movement/hit plausibility.
- [ ] Create an asset registry for map, rig, animation, audio, and UI assets with owner/permission/revision.
- [ ] Define character animation state/priority/blending matrix and marker vocabulary.
- [ ] Keep animation markers strictly presentational; server commits damage/resources/objectives/rescue/escape.
- [ ] Decide camera mode, obstruction, motion sensitivity, role reveal, and spectator framing.
- [ ] Design spatial/2D audio layers, critical cue priority, captions, and separate volume categories.
- [ ] Create responsive UI tokens/components with safe-area, thumb-zone, focus, and localization rules.
- [ ] Define semantic input actions and role/phase contexts independent of binding API.
- [ ] Map every journey stage to screen/HUD, safe snapshot, failure state, and accessible alternative.
- [ ] Define mechanic cards with affordance, authority, cost, telegraph, counterplay, failure, and recovery.
- [ ] Keep Survivor and Threat loops distinct while sharing command lifecycle and presentation conventions.

See Research/71–75, the descriptive-path Luau engineering reference, and the Character Animation and UI HUD/Input contracts. Design only; no implementation or testing authorized.


## Cross-repository Roblox Creator research ideas — deferred

- [ ] Deduplicate and tag the 1,030 visual and 1,020 audio prompt banks by map, role, interaction, accessibility, and production cost.
- [ ] Convert only owner-selected prompts into a cohesive visual/audio style guide; do not treat raw counts as approved assets.
- [ ] Reconcile Research/35 client screen inventory with Research/71 remote/HUD coverage and the UI/input API contract.
- [ ] Reconcile Research/36 animation state matrix with the Character Animation and Presentation Contract.
- [ ] Reconcile Research/37 mechanic design cards with Research/57–63 and the V1 owner decision docket.
- [ ] Resolve the code-audit gaps in Research/38 before any implementation sequence is approved.
- [ ] Maintain the cross-repository source registry in Research/76 with exact Git SHAs and evidence labels.


## Wave 54 — Lobby snapshot and map-vote ideas (deferred)

- [ ] Define a separate VoteRevision or aggregate revision; do not overload Lobby Revision.
- [ ] Define a typed stable response shape for vote finalization, including NoVotes.
- [ ] Decide whether vote lifecycle events are pushed or queried; do not invent a polling interval.
- [ ] Define a timestamp contract that distinguishes UTC display timestamps from monotonic deadlines.
- [ ] Add source-to-client field drift coverage for lobby/member/vote snapshots.
- [ ] Define safe reconnect/resync behavior when RemoteEvent notifications were missed.
- [ ] Approve query/mutation rate budgets and retention only after owner review.

See Research/73 and API Contracts/AFTERLIFE Lobby Snapshot and Map Vote Projection Contract. Design only.


## Wave 55 — Trend, design-bank, and retention ideas (deferred)

- [ ] Deduplicate the vault's 1,000/1,000 visual/audio banks against the game repo's 1,030/1,020 banks before treating them as a unified catalog.
- [ ] Tag every prompt by map, role, screen/world/audio context, accessibility, production effort, performance risk, and source rationale.
- [ ] Select a small coherent visual style system for Forgotten Valley and Hollow Forest rather than mixing unrelated prompt styles.
- [ ] Select audio motifs for Survivor, Warden, Disaster Controller, objectives, and UI; retain visual alternatives for critical cues.
- [ ] Keep D1/D7/D30 cohort definitions separate from 28-day platform discovery signals and public competitor proxies.
- [ ] Design first-play-to-return event taxonomy and segmentation proposals; do not instrument or run experiments without explicit authorization.
- [ ] Use ethical retention: meaningful progression, social regrouping, readable rematch choice; no forced waits, AFK rewards, distress prompts, or manipulative near-miss.
- [ ] Complete remaining Top 50 shop/update/creator evidence gaps only as research; do not infer private retention, conversion, or LTV.

See vault Research/74–79 and game Research/39–47. Design only; no tests or experiments authorized.
