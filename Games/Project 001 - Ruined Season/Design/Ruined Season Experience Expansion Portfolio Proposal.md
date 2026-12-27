# Ruined Season — Experience Expansion and Replayability Portfolio Proposal

**Project:** 001 — Ruined Season  
**Status:** Creative design proposal; not owner-approved and not implementation-ready.  
**Authority:** Current owner decisions, project specification index, map portfolio and subject authority crosswalk take precedence.  
**Scope:** player experience, two-pillar identity, match rhythm, role clarity, map replayability, progression, social continuity and validation.

## 1. Design thesis

Ruined Season should feel like two related survival games sharing a world and production foundation—not one monster mode with alternate weather effects.

- **Monster survival:** read a hunter, interpret imperfect information, choose routes, manage exposure, exploit recovery windows.
- **Disaster survival:** read a changing environment, forecast pressure, allocate scarce preparation, restore infrastructure and preserve a viable evacuation route.

The shared identity is not a specific monster, hazard or objective. It is **survival through preparation under a human opponent who controls pressure**.

## 2. Experience pillars (proposed)

1. **Readable danger:** every consequential threat has a learnable tell and a counterplay window.
2. **Meaningful preparation:** players make useful decisions before pressure peaks; preparation never guarantees safety.
3. **Human opposition:** the controller wins through anticipation, timing and adaptation—not hidden omniscience or unavoidable denial.
4. **Solo-valid survival:** every required path is completable by one Survivor; additional players can add resilience and role specialization, not mandatory puzzle gates.
5. **Distinct modes:** each map has a signature decision grammar, not just unique art.
6. **Fair spectacle:** sound, animation, UI and VFX reinforce the same authoritative event; accessibility alternatives preserve actionable information.
7. **Stories worth retelling:** rounds produce recognizable reversals, rescues, close escapes and controller gambits without relying on random unfairness.

## 3. Player journey

### Before match
- The waiting room communicates the two threat fantasies through short, concrete examples.
- The map vote previews the map's first survival problem, controller type and one counterplay principle.
- Role selection/assignment explains the player's first useful action, not a wall of lore.
- Readiness and transfer state remain explicit; no hidden wait or ambiguous loading.

### Opening: orientation before pressure
- Give each player a safe, short read of role, local landmark, first objective and threat-information channel.
- Survivor sees a clear first action and at least one safe route choice.
- Controller sees a readable command/ability budget, current map state and a clear first pressure opportunity.
- Opening protection ends through an explicit, communicated transition; no surprise damage during orientation.

### Mid-match: pressure and adaptation
- The controller chooses where and when to spend pressure.
- The Survivor chooses whether to progress, recover, detour, conceal, repair or reposition.
- Optional objectives create trade-offs (time, risk, information, resources), not mandatory chores.
- The map changes the decision landscape but never silently destroys all valid routes.

### Endgame: convergence and consequence
- The final objective should create a legible commitment: signal, gate, extraction corridor or final traversal.
- The controller receives a meaningful final contest window, but not a guaranteed denial button.
- Individual escape and team outcome must be specified separately by owner decision; do not assume one flag represents both.
- Result screen explains outcome, contribution and next action without exposing hidden anti-cheat or private player data.

## 4. Distinct map identity and signature mechanics

These are proposal directions, not new approved mechanics.

| Map | Signature decision loop | Candidate signature content | Counterplay principle |
|---|---|---|---|
| Hollow Forest / Warden | Detect → interpret → reroute → exploit recovery | Traceable disturbances, discoverable snares, committed pounce windows, alternate facility access | Clues indicate possibility, not exact Warden location |
| Rookery / Bellman | Hear/see → verify → reposition → commit | Sound decoys, false-but-rule-consistent cues, mirror sightline traps, signal restoration | Every deceptive cue has a learnable verification rule and non-audio equivalent |
| Ashglass / Breaker | Bait → read wind-up → evade lane → punish recovery | Heavy attack lanes, industrial cover, heat-safe bypasses, machinery control | Attacks are dangerous but avoidable with readable timing and geometry |
| Forgotten Valley / Tempest | Forecast → prioritize repair → reroute → evacuate | Storm fronts, flood corridors, power restoration, high-ground shelters | Hazards telegraph direction and leave a deterministic alternate route |
| Cinderline Ridge / Wildfire | Read wind/fuel → establish firebreak → secure water → evacuate | Wind shifts, spot-fire pressure, smoke layers, low-fuel bypass | Smoke never removes all objective/navigation information; both exits cannot be sealed |

### Map-level replayability
Use controlled variation in:
- objective ordering among valid graph branches;
- resource/cache locations within authored safe bounds;
- controller opportunity windows;
- optional rescue/information events;
- weather/ambient state within validated presets;
- extraction approach selection where topology supports it.

Do not randomize mandatory resources without guaranteed fallback. Do not randomize spawn safety, telegraph timing or core rule semantics. Variation must be versioned and testable.

## 5. Role design: asymmetric but fair

### Survivor
- Has clear local objectives, readable risk, and at least one actionable response to each major threat class.
- Can complete required objectives sequentially at 1v1.
- Additional survivors create optional specialization (scouting, carrying, repair, rescue), never a hard dependency.
- Failure feedback explains what happened and which decision mattered.

### Monster controller
- Uses a readable physical threat grammar: approach, tell, commit, recovery, reposition.
- Strong actions require commitment or reveal enough information to permit response.
- Avoids constant wall information or permanent pursuit certainty.

### Disaster controller
- Uses a command/forecast interface with bounded pressure opportunities and map-state feedback.
- Chooses timing/region/trade-offs rather than directly targeting unavoidable damage.
- Receives clear feedback about survivor repairs, reroutes and countermeasures only to the extent the design explicitly permits.
- Must not be implemented as a monster avatar by default.

## 6. Replay and long-term progression

Proposed progression should reward mastery and identity without selling combat advantage:
- **Knowledge progression:** unlock codex entries, map annotations, threat behavior records and optional challenge modifiers after discovery.
- **Cosmetic identity:** outfits, survivor gear appearance, controller presentation and profile flair; no altered hitboxes, telegraph visibility or critical information.
- **Mastery tracks:** role/map challenges that reward cosmetic or narrative recognition, not stronger core stats.
- **Collection:** evidence fragments, environmental stories and optional rescue records that enrich the world without gating the main escape.
- **Social continuity:** friend-party rematch, post-match commendations with abuse-resistant limits, and clear role/map recap.
- **Seasonal content:** add a new authored decision or encounter variant only when the team can maintain it; do not rely on an infinite content treadmill.

Avoid daily chores, punitive streak loss, pay-to-win boosts, paid information advantage, randomized paid power, and progression that makes new players numerically obsolete.

## 7. Creator and community affordances

Candidate shareable moments:
- a last-second individual escape;
- a controller's readable but surprising route prediction;
- a Survivor rescue or shelter hold;
- a fireline/flood reroute that changes the whole match;
- a decoy reveal or committed attack dodge;
- a post-match map/role story card.

The game should create these moments through normal play. Do not add intrusive capture prompts or expose private chat/player data. Creator features are later product candidates, not V1 prerequisites.

## 8. First-session onboarding and accessibility

- Teach through the first safe action and a short contextual cue; avoid long forced tutorials.
- Give every critical sound cue a visual/textual equivalent.
- Never rely on color alone for hazard state, objective readiness or role identity.
- Provide captions for voice/radio and meaningful environmental cues.
- Offer reduced camera shake, flash intensity and motion where possible.
- Ensure threat tells remain readable on small screens and low graphics.
- Avoid mandatory precision jumps, tiny interaction targets or spatial-audio-only objectives.
- Explain deceptive mechanics before they are used to punish a new player.
- Keep controller UI usable on touch and gamepad, with clear selection focus and confirmation.

## 9. Telemetry and test hypotheses

| Hypothesis | Measure | Method | Guardrail |
|---|---|---|---|
| Two pillars feel meaningfully different | Unaided role/threat/objective recall; mode choice after exposure | Moderated first-session comparison | Do not interpret stated preference as retention |
| Bellman deception is fair | Cue identification, verification success, false-positive confusion | Controlled cue comprehension tests | Provide non-audio parity |
| Disaster control feels agentic | Controller decision quality, survivor attribution, perceived fairness | Paper/greybox 1v1 sessions | Avoid invasive emotion inference |
| Solo objectives are completable | Completion rate, soft-lock incidence, route availability | Graph validation + 1v1 greybox | No multi-person required nodes |
| Map variation improves replay | Repeat-session choice and decision diversity | Versioned controlled map variants | Keep core rules stable |
| Progression supports return | Cohort returns and challenge uptake | Instrumented release cohorts | No coercive streaks or power sales |

Telemetry events should identify build/map/manifest version, match/role, phase, objective node, authoritative event, action result, failure reason and privacy-safe cohort key. Prefer event provenance/replay for qualitative cause-and-effect analysis. Collect only data with a defined product purpose and retention policy.

## 10. Scope control and implementation order

1. Resolve 1+1 match policy and controller role context across contracts/runtime.
2. Complete one Hollow Forest/Warden vertical slice.
3. Complete one Disaster Controller slice in Forgotten Valley or Cinderline Ridge.
4. Validate trusted interactions, objective graph, deterministic recovery, individual escape and durable result.
5. Add Bellman and Breaker after the monster architecture proves extensible.
6. Add the second disaster map after hazard-controller contracts and world-state authority are stable.
7. Add progression/creator/social systems only after first-session comprehension and round completion work.
8. Defer monetization and live-ops promises until explicitly approved and operationally supportable.

## 11. Open owner decisions

No new answer is presumed:
- Maximum roster and role ratio beyond 1+1.
- Exact win/loss and elimination rules; individual escape semantics.
- Match duration, phase timing and controller action economy.
- Downed/revive/respawn policy.
- Art-direction authority and signature visual language.
- Progression, rewards, economy and monetization scope.
- Device/input support and accessibility defaults.
- Creator/community features and moderation policy.

## 12. Validation sources and constraints

Design principles are informed by:
- asymmetric-game design dimensions and interdependence research;
- published horror level-design discussion on procedural variation and learnable rules;
- a shipped asymmetric VR map case study emphasizing blockout, playtest and player-count adaptation;
- 2025 gameplay-provenance research on event sequences and replay-assisted qualitative analysis;
- 2024 cross-platform usability/accessibility study;
- 2026 accessibility-profile research.

These sources inform hypotheses; they do not prove Ruined Season outcomes. See [[Development Intelligence/Deep Research - Portfolio Intelligence Memory and Ruined Season Product Audit 2026-12-27]] for references and evidence grades.
