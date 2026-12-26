# AFTERLIFE Core Gameplay Mechanics, Game Feel, and Match Loop Design Reference

Date: 2026-12-26 | Status: Mechanics design synthesis only

## Purpose

Vault Research/57, 58, 62, and 63 already define Threat controllers, Survivor systems, objective/escape/victory, and progression. This page connects them into a readable Roblox match loop and provides a reusable mechanic design standard.

Roblox Creator Docs describes a core loop through minute-to-minute interaction, the most repeated actions, and a progression engine. Onboarding guidance recommends teaching essentials, reaching fun quickly, and giving players a reason to return.

## Survivor loop — proposed

Read danger/objectives → navigate recognizable routes → choose useful team action (investigate, gather, repair, craft, shelter, rescue, objective) → commit server-validated action → reassess Threat pressure/resources → coordinate next objective/escape → clear outcome and fair contribution recap.

Each action should reduce risk, open a route, improve readiness, or create a meaningful trade-off. Exact verbs/costs remain owner decisions.

## Threat loop — proposed

Read public and role-specific state → choose pressure target/region → telegraph intent → execute server-authorized ability/hazard → resolve only after server validation → enter recovery/cooldown and expose counterplay → adapt.

Disaster Controller and Warden share command lifecycle contracts but keep distinct mechanics and counterplay.

## Reusable mechanic design card

Every mechanic defines goal/role, verb, world affordance/registered target, semantic input/device alternatives, preconditions, cost/risk, authoritative owner, telegraph/feedback, counterplay/interruption, success/failure/cancel/duplicate/stale behavior, accessibility alternative, performance/replication, role information exposure, unresolved decisions.

If counterplay, failure behavior, or authority is unclear, the mechanic is not ready for implementation design.

## Shared interaction grammar

Discover → Approach → Understand → Commit → Resolve → Recover.

Discover opportunity; communicate range/obstruction; explain action/cost/role/duration; client sends intent; server validates and commits; animation/audio/UI/world feedback reports success, failure, interruption, or cooldown. Failed actions need safe actionable reasons. Success produces immediate truthful feedback.

## Telegraph and fairness

High-impact Threat actions need recognizable tell, device-appropriate response window, clear active region/target rule, server-owned resolution, readable success/miss, recovery interval/trade-off, and available counterplay. Avoid unavoidable damage, hidden hitboxes, ambiguous safe zones, and effects obscuring decisions. No timing/numeric balance is selected.

## Map and pacing

Each map needs identity, landmark hierarchy, safe/unsafe boundaries, meaningful routes, resource/shelter trade-offs, objective placement, Threat routes/counterplay, server-authored spawns/interactions, and escape capacity bound to content revision. Fog/darkness/weather/VFX cannot erase affordances.

Tension comes from changing decisions, not only louder audio or faster movement. Each phase clarifies known/unknown information, Threat influence, Survivor response, risk, and newly opened options. Phase names/timers/escalation thresholds remain owner decisions.

## Social, onboarding, progression

Co-op should reward communication through shared objectives, clear contribution, rescue/help rules, pings/callouts, party continuity, and positive recap. Do not require external voice chat.

Teach movement and one interaction, communicate role goal, show one core-loop action, then let players decide quickly. Keep advanced mechanics contextual. Persistent cosmetics/identity remain separate from match power. Achievements/challenges add variety without forced grind or pay pressure. Reward/XP/season values remain unapproved.

## Feedback

Align visual, audio, mechanical, and social feedback. Never show objective/reward completion before server commit. Critical cues cannot be audio-only or flash-only. Respect reduced motion/audio settings.

## Coverage map

Threat: Research/57. Survivor systems: Research/58. Objective/manifests: Research/40 and 51. Escape/victory: Research/62. Participant state: Research/53. Progression: Research/59 and 63. Client/UI: Research/54 and 71/74. Security: Research/60. Journey: Research/61 and 71. Technical engineering: the descriptive-path Luau reference; presentation: Research/73–74 and game Research/33.

## Deferred ideas

Map opening moments that teach the objective; role control quick-reference; consistent world iconography; distinct warning/active/recovery/success language; positive contribution recap; meaningful route choices; environmental storytelling; no-voice pings; pacing via objective choice/information pressure.

## Sources

Roblox Creator Docs: Core loops blob b2e973accd69a36d571090fac774476c1abd43d5; Design for Roblox blob c9a742a99e3798a3c8b30e8ea956deded73a45bc; Onboarding blob 72ac0a40b7dbb25717da36b0d3200ea35a7157c9; Quest design blob ec2aea78d6b47b609bc8b5b5b1eeff6d1a3359ee; UI/UX blob 35d45828d63590aca1b73c9a9677288aa269446b.

## Status

Design only. No mechanics, maps, abilities, balance values, UI, animation, progression, or economy features implemented. No tests, Studio, runtime simulation, publishing, deployment, or playtesting.


## Cross-repository companion

Game repository Research/37 (AFTERLIFE Gameplay Mechanics and System Contracts Specification) contains the project-specific mechanic design card, system contracts, map spec, and fairness/counterplay decisions. This page is a synthesis of loop/game-feel principles and does not replace those domain contracts or approve numeric balance.
