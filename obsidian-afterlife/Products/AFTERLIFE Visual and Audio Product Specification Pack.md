# AFTERLIFE — Visual and Audio Product Specification Pack

**Date:** 2026-12-26  
**Status:** Historical detailed design pack; superseded as the current proposal authority by [[Products/AFTERLIFE Visual and Audio Product Specifications]]. Retained as a detailed supporting reference; no implementation, testing or release is authorized by this document.  
**Scope:** The 12 existing candidates in the Visual and Audio Product Portfolio.  
**Authority:** Existing approved AFTERLIFE design and architecture notes remain authoritative. This pack does not override them.

## How to use this pack

Each product has a bounded outcome, player problem, experience specification, production brief, dependencies, acceptance tests, analytics, accessibility/performance constraints, risks and release gate. Build only after the owner explicitly approves the relevant prototype. These are feature packages, not paid products. No monetization, paid entitlement, new progression grind or gameplay advantage is introduced.

### Shared definition of done

A candidate is not validated by being attractive in a screenshot. It must:
1. Preserve gameplay fairness and make the same critical information available to every player.
2. Work on supported mobile, desktop and console input/display conditions, including low graphics and mono/small speakers where relevant.
3. Pass keyboard, touch and controller navigation checks.
4. Pass a low-end device performance budget established from the actual target device matrix.
5. Have clear ownership, source asset/license records, versioning and rollback.
6. Have playtest evidence with sample, build, device, method, results and limitations.
7. Record neutral and negative findings as well as positive results.

## Visual product specifications

## V-01 — Map Identity and Landmark Kit
**Priority:** P0 | **Prototype outcome:** Players can recognize each map and orient themselves without stopping to read a map screen.

### Player problem and hypothesis
New players may confuse routes, lose bearings after a chase, or fail to understand where objectives sit in the world. A consistent landmark grammar should reduce navigation friction. Hypothesis: stronger landmark distinctiveness improves first-session route comprehension and reduces navigation-related abandonment. This is unproven until tested.

### Experience specification
- Forgotten Valley: establish a distinct visual identity using a restrained palette, a recognizable skyline, one central long-range landmark and several medium-range route landmarks.
- Hollow Forest: establish a contrasting identity using different skyline rhythm, tree/rock silhouettes, light distribution and path framing.
- Each map receives 3–5 primary landmarks, each visible from at least two meaningful approach directions where geometry permits.
- Landmarks communicate direction and place, never hidden objective state or unfair enemy information.
- Use shape, value, material and silhouette differences, not hue alone.
- Frame routes with architecture, terrain, foliage gaps and light contrast; avoid bright arrows or intrusive floating markers as the default solution.
- Establish near/mid/far landmark tiers. Near landmarks aid local decisions, mid landmarks connect routes, far landmarks aid orientation.
- Provide low-detail silhouette versions that remain recognizable at phone scale and low graphics.

### Production brief
Deliver a map identity sheet per map; landmark inventory with stable IDs; palette/value rules; route framing diagrams; day/phase variants if applicable; LOD and streaming notes; mobile screenshot sheet; navigation playtest map.

### Dependencies and constraints
Requires current map blockout, objective locations, spawn/escape routes and approved art direction. Do not move gameplay-critical geometry or spawn points as a visual-only change. Avoid excessive unique meshes, high-cost materials, dense foliage occlusion and unbounded particle effects.

### Acceptance tests
- In a short blind orientation test, new players can distinguish which map they are in.
- After a brief guided-free exposure, players can identify at least one major landmark and use it to indicate a route.
- Repeat test at phone resolution, low graphics and grayscale.
- No landmark hides a player, telegraph, objective interaction or escape route.
- Compare navigation errors, wrong turns, objective arrival time and first-session completion against a control.

### Analytics
map_loaded(map_id, map_version); landmark_seen(landmark_id, distance_band); route_choice(route_id); objective_arrived(objective_id, elapsed_seconds); navigation_error(error_type); first_meaningful_action. Avoid gaze tracking or unnecessary personal data.

### Rollback
Revert landmark treatment or density if route visibility, frame time, memory, navigation errors or objective completion worsen.

## V-02 — Threat Silhouette and Role-Readability Kit
**Priority:** P0 | **Prototype outcome:** Players identify threat versus survivor and understand threat state without relying on color.

### Player problem and hypothesis
Ambiguous silhouettes and state presentation create hesitation and unfair surprise. Hypothesis: consistent silhouette and state grammar improves role recognition and perceived fairness without revealing information beyond intended game rules.

### Experience specification
- Define neutral, moving, sprinting, attacking/telegraphing, recovering, injured/disabled and interact states as applicable to approved mechanics.
- Role distinction must remain legible in monochrome and common color-vision conditions.
- Preserve the actual attack wind-up, body orientation and hitbox-relevant motion; no cosmetic overlay may hide these.
- Use silhouette, posture, scale relationships and restrained value contrast before outlines/glows.
- Maintain separation from environmental clutter at expected camera distances.
- Do not use a permanent through-wall outline or expose hidden players unless that is already an approved mechanic.
- Keep survivor identity and threat state readable at phone scale without filling the screen with UI.

### Production brief
Role silhouette sheet; state pose matrix; camera-distance readability sheet; grayscale/color-vision review; rig/animation compatibility notes; mobile and low-graphics captures.

### Dependencies and constraints
Requires approved role definitions, character rigs, camera distances, animation state machine and combat telegraph definitions. Must not change hitboxes, attack timing, movement speed, detection range or balance.

### Acceptance tests
- Players correctly classify role and visible state in randomized screenshots and short clips, including grayscale.
- Recognition does not depend on audio.
- Attack anticipation remains visible and is not obscured by effects.
- No state communicates false invulnerability, range or hit confirmation.
- Compare recognition accuracy, response errors and perceived fairness by experience cohort.

### Analytics
role_state_presented(state, visual_version); role_comprehension_response(correct); combat_misread_report(category); hit/avoid/counter outcome for balancing analysis only.

### Rollback
Remove or simplify any treatment that obscures attack animation, creates false state cues or materially worsens role recognition.

## V-03 — Threat Telegraph Visual Grammar
**Priority:** P0 | **Prototype outcome:** Survivors understand warning, active danger and recovery, with a fair chance to react.

### Player problem and hypothesis
A warning that is visually inconsistent, late, hidden or confused with impact feedback feels arbitrary. Hypothesis: a stable visual grammar increases telegraph comprehension and counterplay success without making the threat predictable in a trivial way.

### Experience specification
Every major threat action uses a four-stage grammar:
1. Anticipation: readable pose/motion and optional local environmental cue.
2. Active action: concise directional/area cue aligned to actual danger.
3. Resolution: impact or miss feedback, never a false hit indicator.
4. Recovery: visible end of active danger and return to actionable state.

- Visual direction must match the server-authoritative action direction and real hit region.
- Telegraph duration and shape are defined by gameplay design, not adjusted as cosmetic animation.
- No cue may imply a larger or smaller hitbox than the real hitbox.
- Use shape/motion/value as well as color; keep effects out of critical screen center where possible.
- Audio and visual cues share a cue ID and timing contract.
- Audio-muted play remains fair through visual/text equivalent information.

### Production brief
Per-ability cue matrix; timing sheet; animation storyboard; VFX budget; camera and occlusion tests; audio pairing IDs; counterplay test cases.

### Dependencies and constraints
Requires approved ability definitions, hitbox/timing source of truth, server resolution events and combat state model. Do not implement client-side authority or change damage/range/timing within this product.

### Acceptance tests
- Controlled clips show that players can identify action family and danger direction above a pre-registered comprehension threshold.
- Cue start/end aligns with authoritative action phases within the approved timing tolerance.
- No false-positive or missing warning when a valid counterplay window exists.
- Test crowded scenes, low graphics, color-vision variants, muted audio and small displays.
- Track counter success and perceived fairness without treating raw win rate alone as proof.

### Analytics
telegraph_presented(ability_id, cue_version); telegraph_response(action_type, elapsed_ms); ability_resolved(hit/miss/counter); cue_comprehension(correct); visual_occlusion_report.

### Rollback
Immediately revert if cues disagree with real hit regions, hide attacks, or reduce accessibility/fairness.

## V-04 — Survivor Objective and Interaction HUD
**Priority:** P0 | **Prototype outcome:** A new player knows the next useful action and can interact comfortably on their input device.

### Player problem and hypothesis
Unclear objectives, small touch targets and competing prompts slow the first meaningful action. Hypothesis: a prioritized contextual HUD reduces time-to-first-action and objective confusion.

### Experience specification
- Establish one primary objective, optional secondary context and nearby interaction prompt hierarchy.
- Prompts appear only when actionable and disappear when no longer relevant.
- Show progress and completion state with text/icon/shape, not color alone.
- Distinguish unavailable, in-range, active, interrupted, completed and failed states.
- Respect mobile safe areas and thumb reach; avoid central combat view.
- Provide equivalent keyboard, controller and touch actions; show correct input glyphs.
- Avoid stacking more than one dominant prompt; collapse secondary context.
- Do not reveal hidden threat information or add objective shortcuts.

### Production brief
HUD hierarchy; responsive layout grid; touch-target map; interaction state table; localization-ready strings; input glyph matrix; usability test script.

### Dependencies and constraints
Requires current objective state API, interaction eligibility and input abstraction. HUD must not invent state locally or treat a client prompt as proof that an action succeeded. Display confirmed server result.

### Acceptance tests
- New players identify the next valid action in a first-session test.
- Median and p90 time-to-first-meaningful-action improve versus control without increasing wrong interactions.
- Touch targets meet the project's adopted platform guidance and do not overlap.
- Text remains legible at supported resolutions and localization expansion.
- No prompt blocks combat, objective view or essential navigation.

### Analytics
objective_prompt_shown(objective_id, prompt_version); interaction_attempted; interaction_confirmed; invalid_interaction; first_meaningful_action; time_to_objective.

### Rollback
Revert if invalid interaction, HUD obstruction, accessibility failures or first-session abandonment increase.

## V-05 — Match Phase and World-State Transitions
**Priority:** P1 | **Prototype outcome:** Players notice meaningful phase changes without losing visibility or performance.

### Player problem and hypothesis
Phase changes can feel arbitrary if only announced in text, but heavy lighting/weather effects can obscure gameplay. Hypothesis: restrained, consistent environmental transitions improve phase comprehension and atmosphere.

### Experience specification
- Define each approved match phase and its world-state changes in a phase matrix.
- Use gradual, bounded lighting/ambience shifts and a small number of stateful props.
- Preserve route, player, threat telegraph and objective visibility.
- Pair environmental changes with concise UI and optional sound cue; neither channel is sole source of critical rules.
- Transitions must be deterministic enough for competitive fairness and replicate consistently.
- Weather/particles are cosmetic and cannot alter movement, visibility rules or hit detection.

### Production brief
Phase matrix; lighting ranges; transition durations; stateful prop list; fallback low-graphics treatment; server/client replication contract; performance captures.

### Dependencies and constraints
Requires authoritative match phase events and approved map lighting baseline. No gameplay modifiers or random visibility penalties.

### Acceptance tests
- Players correctly identify phase transitions in muted and low-graphics conditions.
- No route or combat readability regression.
- Transition does not cause frame-time/memory budget breach or streaming spikes.
- No desynchronization between phase UI and world state.

### Analytics
match_phase_changed; phase_cue_seen; phase_comprehension; frame_time_band; memory_band; objective_completion_by_phase.

### Rollback
Disable the expensive environmental layer first; retain essential UI/text phase state.

## V-06 — Impact and Damage Feedback Language
**Priority:** P1 | **Prototype outcome:** Players understand what happened after a hit, rescue, resource use or objective action.

### Player problem and hypothesis
Weak or excessive feedback makes actions feel unresponsive or conceals nearby threats. Hypothesis: concise, cause-specific feedback improves action comprehension and perceived responsiveness.

### Experience specification
- Define distinct but related feedback for hit confirmed, damage received, blocked/countered, rescue, resource acquired, objective progress and reward confirmed.
- Separate attempted action from confirmed result.
- Keep camera shake optional and restrained; default should not impair comfort.
- Avoid persistent particles, full-screen flashes and stacked effects.
- Ensure feedback does not imply damage where none occurred.
- Pair high-priority gameplay feedback with audio and/or text/icon equivalents.

### Production brief
Feedback taxonomy; animation/VFX timings; priority stack; accessibility options; low-effects mode; asset budget and event mapping.

### Dependencies and constraints
Requires authoritative combat/objective/reward outcomes. Reward confirmation only after durable grant result. Must not alter hit validation or reward eligibility.

### Acceptance tests
- Players accurately identify action outcome in randomized tests.
- Feedback remains legible in crowded fights and at low graphics.
- Comfort/accessibility review passes; no photosensitive-risk patterns.
- VFX and audio do not exceed the agreed concurrent-effect budget.
- Confirmed reward is never shown before grant confirmation.

### Analytics
action_attempted; action_resolved; feedback_presented; outcome_comprehension; effects_setting; client_frame_time.

### Rollback
Reduce intensity/density or disable optional effects if comfort, performance or outcome comprehension regresses.

## V-07 — Lobby and Match-Start Social Space
**Priority:** P1 | **Prototype outcome:** Players understand queue state, role, party status and next step without adding avoidable wait.

### Player problem and hypothesis
A confusing lobby creates uncertainty and queue abandonment. A social space can support party formation and identity, but must not delay matchmaking. Hypothesis: clearer status and lightweight social affordances improve ready-to-match conversion and intentional co-play.

### Experience specification
- Show queue state, estimated status only if statistically defensible, party members and ready state.
- Give a concise map/role preview without requiring a tutorial detour.
- Provide a clear ready/cancel/leave path.
- Include one memorable social landmark/photo location outside queue-critical navigation.
- Party join/rejoin must have explicit state and failure feedback.
- Solo players must have equivalent access and must not be disadvantaged.
- Never trap players in lobby animations or forced social actions.

### Production brief
Lobby flow map; status-state diagram; party UI; map preview; landmark art brief; mobile layout; queue abandonment test plan.

### Dependencies and constraints
Requires approved queue/matchmaking and party state contracts. Do not change queue policy, party capacity, role assignment or server transfer behavior as part of this visual/social package.

### Acceptance tests
- Players can tell whether they are queued, assigned, transferring or returned.
- Ready-to-match conversion and queue abandonment measured against control.
- Party status accurate through failure/retry paths.
- No increase in median/p90 queue time or transfer errors.
- Solo usability parity review passes.

### Analytics
lobby_entered; queue_joined; queue_cancelled; match_assigned; party_created/joined; friend_joined; queue_wait; lobby_exit_reason.

### Rollback
Remove nonessential social elements if they distract, slow queue actions or increase abandonment.

## V-08 — Result and Reward Presentation
**Priority:** P1 | **Prototype outcome:** Players understand the match outcome, personal contribution and confirmed rewards.

### Player problem and hypothesis
Ambiguous outcomes and premature reward messages erode trust. Hypothesis: a clear result hierarchy and durable grant confirmation improve satisfaction and rematch intent.

### Experience specification
- Separate team result, individual outcome, contribution summary and earned reward.
- Show only contribution metrics with valid definitions and reliable event sources.
- Distinguish escaped, rescued, survived, defeated, disconnected and incomplete outcomes as approved by outcome policy.
- Reward panel reads durable grant status; pending/failed grants are explicit and recoverable.
- Provide next action: rematch, return to hub or party regroup.
- No near-miss manipulation, fake scarcity, streak shaming or false reward animation.
- Do not imply that cosmetic contribution changes the match result.

### Production brief
Result hierarchy; outcome state matrix; reward pending/success/failure states; contribution metric dictionary; rematch/return flow; accessibility and localization sheet.

### Dependencies and constraints
Requires immutable match result, reward plan, grant ledger and return state contracts. Do not grant rewards from the UI. The UI is a projection of authoritative records.

### Acceptance tests
- Result display agrees with immutable finalized outcome.
- Reward success appears only after durable confirmation.
- Failed/pending grant can be explained without losing the player’s earned entitlement.
- Players correctly understand why the match ended and what they personally earned.
- Rematch click/return path works and does not double-grant rewards.

### Analytics
match_result_presented; result_comprehension; reward_status_presented; reward_grant_resolved; rematch_started; return_to_hub; post_match_exit_reason.

### Rollback
Hide nonessential contribution detail if inaccurate; never hide authoritative grant failures or present unconfirmed rewards as delivered.

## Audio product specifications

## A-01 — Threat Warning and Counterplay Sound Grammar
**Priority:** P0 | **Prototype outcome:** Audio helps identify threat action/direction, while gameplay remains fair with sound muted.

### Player problem and hypothesis
Generic or masked cues create unfair surprise; over-specific cues can reveal more than intended. Hypothesis: a small consistent sound grammar improves action comprehension and counterplay.

### Experience specification
- Each approved threat action receives a cue family with anticipation, active, impact/miss and recovery phases.
- Assign semantic cue IDs shared with the visual telegraph system.
- Use original or properly licensed audio only.
- Spatialize direction where technically reliable; do not encode hidden player position beyond approved gameplay rules.
- Mix priority: critical gameplay cue > interaction confirmation > UI > ambience/music.
- Provide a visual/text equivalent for all critical gameplay information.
- Test stereo, mono, low-volume, phone speakers, headphones and crowded-server mixes.
- Provide volume categories and mute controls; do not require headphones.

### Production brief
Cue matrix; original sound briefs; timing envelopes; loudness/mix targets; distance/occlusion rules; mono compatibility sheet; rights ledger; visual pairing map.

### Dependencies and constraints
Requires approved ability timing and visual cue IDs. Do not modify ability startup, range, cooldown or server authority to fit a sound.

### Acceptance tests
- Blind listening tests measure action-family and direction recognition.
- Critical cues remain distinguishable in mono and on common phone speakers.
- Muted-audio play remains fair through visual equivalents.
- No cue masks voice/chat or other critical cues.
- Rights and source files documented.

### Analytics
audio_cue_played(cue_id, mix_version, device_class); cue_comprehension; audio_setting; counter_success; accessibility_feedback.

### Rollback
Lower ambience, simplify cue layering or restore prior cue if confusion, masking or fairness issues rise.

## A-02 — Forgotten Valley / Hollow Forest Sonic Identity
**Priority:** P0 | **Prototype outcome:** Each map has a distinct, restrained sonic identity that supports atmosphere without masking play.

### Player problem and hypothesis
Generic ambience weakens map identity; repetitive or loud loops create fatigue. Hypothesis: distinct motif and ambience families improve map recognition and atmosphere ratings.

### Experience specification
- Build a small original sonic palette for each map.
- Forgotten Valley and Hollow Forest must differ in texture, rhythm, spectral balance and localized environmental events, not merely loudness.
- Use a low-level ambient bed plus sparse localized 3D events.
- Avoid continuous high-frequency noise or sudden loud stingers.
- Transitions are crossfaded and phase-aware; loops must not produce obvious seams.
- Gameplay cues retain mix priority; ambience ducks or reduces when critical cues occur.
- Include an ambience-off setting without muting critical gameplay cues.

### Production brief
Map sound palette; loop/one-shot inventory; motif stems; zone map; mix automation; loop seam review; mono/phone playback sheet; rights ledger.

### Dependencies and constraints
Requires map zones and approved phase events. Keep asset count, simultaneous emitters and streaming footprint bounded.

### Acceptance tests
- Blind test participants distinguish maps above chance with ambience-only excerpts.
- Map identity remains distinct at low volume and on phone speakers.
- No masking of threat, objective or UI cues.
- No obvious loop seam or repetitive-event fatigue in extended play.
- Performance and memory budgets pass.

### Analytics
map_audio_profile; ambience_setting; map_identity_response; critical_cue_masking_report; audio_asset_load_failure.

### Rollback
Reduce emitter count, shorten layers or restore previous ambience if masking, fatigue or performance regresses.

## A-03 — Movement and Material Sound Palette
**Priority:** P1 | **Prototype outcome:** Movement sounds communicate surface and action texture without creating unfair tracking or noise fatigue.

### Player problem and hypothesis
Identical movement sounds reduce material identity; excessive footstep detail can overwhelm or reveal information unfairly. Hypothesis: restrained material variation improves immersion while maintaining stealth/fairness rules.

### Experience specification
- Create families for wood, stone, foliage, water and shelter materials only where surfaces exist in approved maps.
- Each family has walk/run/sprint variants as supported by actual movement states.
- Variation is bounded: randomized samples should remain recognizable and not change loudness or tactical meaning.
- Distance attenuation and occlusion must be consistent and documented.
- Footstep loudness/range must follow approved stealth and detection rules, not asset whim.
- Provide mix controls and avoid excessive transient density.
- Mono compatibility and phone speaker intelligibility required.

### Production brief
Material-to-surface map; movement state matrix; sample family; variation rules; attenuation curve; stealth parity test; asset rights list.

### Dependencies and constraints
Requires authoritative material/surface tags and movement state events. Do not change detection radius, movement speed or stealth balance.

### Acceptance tests
- Players can identify broad surface families in blind samples.
- Movement sound does not reveal players outside approved detection rules.
- No audio spam during large group movement.
- Works in mono and on phone speakers.
- No missing/default material fallback causes inconsistent tactical information.

### Analytics
footstep_family_played; surface_tag; movement_state; audio_device_class; unfair_audio_reveal_report.

### Rollback
Disable problematic surface family or revert attenuation if it creates unintended tracking advantage or fatigue.

## A-04 — Objective, UI, and Match-Result Feedback Pack
**Priority:** P1 | **Prototype outcome:** Short, consistent sounds confirm useful interactions and outcomes without alert fatigue.

### Player problem and hypothesis
Inconsistent interface sounds make actions feel unrelated; too many cues become noise. Hypothesis: a compact semantic sound set improves interaction confirmation and perceived responsiveness.

### Experience specification
- Define short sound IDs for interact start, progress milestone, objective complete/fail, rescue, resource pickup, menu open/close, ready, match result and reward confirmed.
- Every cue maps to exactly one meaning; avoid similar motifs for opposite outcomes.
- Attempted versus confirmed actions use different treatment where necessary.
- Critical outcome cues must have text/icon equivalents.
- Mix priority and rate limits prevent repeated spam.
- Do not play reward-success sound until durable grant confirmation.
- Avoid loudness jumps, sharp transient overload and long tails on frequent actions.

### Production brief
Semantic cue dictionary; cue priority/rate-limit table; short original audio briefs; UI state mapping; mix/loudness review; mono/mobile test; rights ledger.

### Dependencies and constraints
Requires authoritative objective, rescue, menu and reward states. No UI cue may claim a state that has not been confirmed.

### Acceptance tests
- Blind test players correctly map each cue to its meaning.
- No confusion between success/failure or attempted/confirmed.
- Repeated events do not cause cue spam.
- Cues remain intelligible in mono and at low volume.
- Reward cue only fires on durable grant confirmation.

### Analytics
ui_audio_cue_played(cue_id, version); cue_comprehension; interaction_confirmed; reward_grant_resolved; audio_setting.

### Rollback
Remove or simplify confusing cues; retain clear visual/text confirmation.

## Cross-product implementation sequence

### Gate 0 — Source-of-truth alignment
Before building, map each specification to the current approved design, architecture contracts, maps, animation states, match lifecycle and analytics event definitions. Resolve conflicts in the authoritative design notes first. Do not use this pack to bypass existing P0 correctness work.

### Gate 1 — Readability foundation
Prototype V-02, V-03, V-04, A-01 together as a coordinated information system. Validate fair threat recognition and first-action comprehension before adding decorative polish.

### Gate 2 — Map identity
Prototype V-01 and A-02 using one map slice first. Confirm streaming/performance and navigation before expanding to both maps.

### Gate 3 — Feedback and flow
Prototype V-06 and A-04; verify authoritative outcomes and reward grants. Then consider V-07 and V-08.

### Gate 4 — Atmosphere
Prototype V-05 and A-03 after readability and performance guardrails are stable.

## Required approval record

For each candidate, record: owner decision; approved scope; build/version; implementation owner; dependencies; target devices; performance budget; experiment ID; sample size; test dates; acceptance results; unresolved risks; rollback owner. Until this record exists, status remains **proposed specification**.

## Explicit non-goals
- No implementation, asset upload, live publishing or production deployment authorized by this document.
- No Robux pricing, paid catalog, Game Pass, Developer Product, entitlement or monetization change.
- No manipulative retention mechanics, artificial waiting, forced social behavior or grind inflation.
- No change to combat balance, hitboxes, movement, role assignment, matchmaking, rewards or authoritative game rules.


## Current Creator Hub requirements addendum — 26 December 2026

Source: [[Research/2026-12-26 AFTERLIFE Visual Audio Retention Deep Research Delta]]. These requirements refine existing product specs and do not create new product IDs or authorize implementation.

### V-04 — Survivor Objective and Interaction HUD
Add the following acceptance requirements:
- HUD content is contextual to role, match phase, current interaction and relevant team state; no permanent panel is allowed to grow without a documented player decision need.
- Prompts reflect the active input method and remain navigable with touch, gamepad and keyboard/mouse.
- Layout adapts to screen size/orientation, safe areas and content length; no clipped labels, obscured touch targets or focus traps.
- Critical action, risk and objective state are identifiable through shape/icon/text and value hierarchy, not color alone.
- Attention is scarce: do not animate multiple competing critical elements simultaneously.

### V-03 — Threat Telegraph Visual Grammar
Add the following acceptance requirements:
- Warning, active danger, impact and recovery states use one consistent semantic grammar across threat abilities.
- Only one highest-priority actionable warning dominates the visual attention layer at a time, unless the actual game state requires simultaneous threats.
- Decorative atmosphere and post-impact particles cannot obscure telegraph onset, actor pose, hitbox-relevant motion or escape decisions.

### V-01 / V-05 — Map Identity and Match Phase
Add the following acceptance requirements:
- Landmark identity has a low-detail/streaming-safe representation; secondary dressing may stream out without removing route comprehension.
- Fog, weather, lighting and phase transitions preserve visibility of objectives, exits, actors and telegraphs at supported graphics levels.
- Visual effects and asset reuse are budgeted for the actual low-end baseline device once the owner authorizes device validation.

### A-01 — Threat Warning and Counterplay Sound Grammar
Add the following acceptance requirements:
- Every critical cue has a unique semantic event, priority class, allowed repetition rate, loudness ceiling and visual/text equivalent.
- Critical warning cues receive temporary mix priority over non-critical ambience/music without causing abrupt or fatiguing mix collapse.
- Cue meaning remains understandable in mono and on phone speakers; audio-off players retain equivalent gameplay information.
- Every cue corresponds to an authoritative gameplay state and never implies false direction, range, invulnerability or hit confirmation.

### A-02 — Map Sonic Identity
Add the following acceptance requirements:
- Each map soundscape defines a low-density continuous 2D ambient bed plus sparse localized 3D spot ambiences, with documented spatial placement and attenuation.
- Shelter/exterior/chase/phase transitions modify the mix only when the underlying state changes and avoid abrupt cuts.
- Ambient loops cannot mask threat, objective, dialogue or interaction cues; repeated sounds have controlled variation and fatigue review.
- Audio implementation must be checked against current Roblox Audio Objects guidance; do not adopt SoundGroup patterns uncritically because current documentation discourages SoundGroup in favor of audio objects.

### A-04 — Objective, UI and Match-Result Feedback Pack
Add the following acceptance requirements:
- Provide independent mix controls for ambience, music, effects and voice where supported.
- Critical cue captions/text equivalents use the same semantic event ID as the audio cue.
- Loudness ceilings, rate limits and reduced-intensity behavior are specified for repeated alarms, low-health warnings and stingers.

### Shared validation and analytics note
Roblox's current guidance supports funnel-step instrumentation and first meaningful action timing as FTUE leading indicators. These are not retention outcomes. D1/D7/D30 remain downstream cohort measures and must be reported only for mature first-play cohorts. All validation criteria remain dormant until the owner lifts the current design-only restriction.
