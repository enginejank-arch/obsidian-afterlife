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
