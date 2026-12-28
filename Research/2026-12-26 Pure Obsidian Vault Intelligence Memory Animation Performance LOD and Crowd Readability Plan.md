# Pure Obsidian Vault Intelligence Memory Animation Performance, LOD, and Crowd Readability Plan

**Status:** Design proposal for review  
**Date:** 2026-12-26  
**Scope:** Animation presentation and content-budget guidance only  
**Authority:** This document does not approve new mechanics, rig changes, camera behavior, animation IDs, or runtime implementation.

## 1. Purpose

Ruined Season's animation language must remain readable when several characters, hazards, objectives, and environmental cues compete for attention. This plan defines a distance-aware presentation strategy that protects gameplay clarity and mobile performance without changing authoritative gameplay.

The central rule: **reduce presentation cost before reducing gameplay information.** A distant character may use simpler motion, but its role, posture, threat state, and meaningful action must remain understandable.

## 2. Non-negotiable boundaries

- Server-authoritative systems continue to own damage, hit validation, action windows, movement constraints, objective progress, rescue, extraction, and rewards.
- Animation is presentation only. It cannot grant reach, speed, invulnerability, stun, hitbox changes, or action priority.
- Gameplay locomotion and combat remain free of root motion unless a separate movement contract explicitly approves it.
- Do not invent asset IDs, rig names, ability keys, platform budgets, or approved mechanics.
- Do not add camera shake, forced camera movement, or camera locks as a substitute for animation readability.
- Reduced-motion, audio-off, grayscale, color-vision, and mobile readability must remain supported.
- If a visual detail is removed at distance, preserve the gameplay-relevant silhouette and state cue through another lightweight visual channel.

## 3. Presentation tiers

These are conceptual tiers, not numeric distance thresholds. Exact thresholds must be profiled and approved on target devices.

| Tier | Viewing context | Animation treatment | Must remain legible |
|---|---|---|---|
| Near | Character occupies a meaningful part of the view | Full approved pose detail, hand contact, secondary motion where safe | Action phase, facing, interruption, recovery |
| Mid | Character is visible but not the primary focus | Simplify secondary motion and small appendage detail | Role silhouette, locomotion, major telegraph |
| Far | Character is small or partially occluded | Favor stable key poses and broad motion arcs | Threat vs. non-threat, moving vs. stationary, major state |
| Off-focus | Character is outside useful view or not relevant to the current presentation | Reduce or suspend nonessential decorative updates according to engine capability | No gameplay state may depend on off-screen animation |

Do not treat these tiers as permission to hide a valid gameplay telegraph. If a Warden action can affect a player, its anticipation and active phases must remain communicated through approved, readable cues.

## 4. Content priority under load

When several animated elements compete, prioritize in this order:

1. Gameplay-relevant threat telegraphs and active action presentation.
2. Player character locomotion and condition readability.
3. Objective interaction state that communicates availability or progress.
4. Match-phase cues that clarify the current round state.
5. Ambient environmental loops and cosmetic secondary motion.

This is a presentation scheduling recommendation only. It must not delay, suppress, or reorder authoritative gameplay events.

## 5. Per-family LOD guidance

### Warden

- Preserve the broad silhouette and the distinct anticipation, active, resolution, and recovery phases.
- Simplify tiny secondary motion before simplifying the primary pose.
- Never shorten or visually shift the telegraph in a way that misrepresents the server-authoritative action window.
- Avoid decorative effects that obscure the Warden's facing, limb path, or affected region.

### Survivors

- Preserve recognizable locomotion categories and condition communication.
- Distant injury or exhaustion presentation may simplify detail, but must not imply a different movement capability from the authoritative state.
- Avoid high-frequency jitter or exaggerated secondary motion that makes remote motion appear unstable.
- Keep team and character readability independent of color alone.

### Objectives

- Keep availability, interaction-in-progress, interruption, and completion visually distinct.
- Use simple, stable progress presentation at distance.
- Never let a looping animation imply progress when the authoritative objective state has not advanced.
- Completion confirmation must be tied to the validated state, not to the end of a local animation.

### Environment

- Ambient loops are lowest priority.
- Prefer slow, bounded, deterministic loops over numerous independently animated decorative objects.
- Avoid environmental motion that resembles a hazard warning or player interaction cue.
- Decorative motion must not conceal hazard boundaries, exits, objectives, or character silhouettes.

## 6. Update and blending principles

- Avoid restarting a track when the received state is unchanged.
- Treat revisioned state updates as the source of truth; stale or duplicate updates must not cause pose regressions.
- Blend between compatible states; use a deliberate, readable transition when states are incompatible.
- On interruption, stop or transition the presentation promptly without waiting for a decorative sequence to finish.
- Use a stable fallback pose or locomotion state when an animation is unavailable.
- Avoid accumulating multiple copies of the same loop after respawn, re-entry, or repeated state updates.
- Do not assume every animation marker will fire. Gameplay state must remain correct if markers are skipped, duplicated, or unavailable.

## 7. Crowd readability review

Review representative scenes with one, several, and many visible characters. The exact counts should be selected during target-device profiling rather than assumed here.

For each scene, check:

- Can a player identify the Warden's major action phase?
- Can a player distinguish a survivor moving, stopping, or being interrupted?
- Are objective state cues still distinguishable from ambient motion?
- Do overlapping characters retain recognizable silhouettes?
- Do effects, particles, or secondary motion obscure important body poses?
- Does a distant animation falsely suggest a gameplay action has begun or completed?
- Does the scene remain understandable with sound disabled and color removed?

## 8. Profiling and acceptance evidence

Before numeric budgets are approved, capture baseline performance on the project's actual supported device classes. Record:

- Device class and test configuration.
- Number of visible animated characters and active environmental loops.
- Animation update and rendering cost where measurable.
- Frame-time behavior during a representative high-action scene.
- Memory impact of loaded animation content.
- Behavior during rapid state changes, interruptions, and character re-entry.
- Near, mid, far, and off-focus readability observations.

**Acceptance gates:**

- No animation changes authoritative gameplay outcomes.
- No critical telegraph is removed or materially misrepresented by LOD.
- No repeated state update causes duplicate tracks or visible pose regression.
- Missing assets and unavailable markers fail safely to a readable fallback.
- Mobile performance is measured on target devices, not inferred from desktop results.
- Reduced-motion and audio-off modes preserve essential state information.
- Ambient presentation yields before gameplay-critical animation under load.

Numeric thresholds remain **pending project-approved device targets and profiling evidence**. Do not fabricate frame-time, memory, character-count, or distance limits.

## 9. Review capture set

Create a consistent evidence set for each approved animation family:

1. Near-view neutral and active pose.
2. Mid-view anticipation and recovery.
3. Far-view silhouette and state recognition.
4. Multiple-character overlap.
5. High-action scene with environmental loops.
6. Interrupted action and rapid state reversal.
7. Reduced-motion presentation.
8. Audio-off and grayscale review.
9. Missing-animation fallback.

Captures are review artifacts only. They do not count as runtime validation unless produced by an approved test process and accompanied by its actual evidence.

## 10. Open decisions

The following require explicit project-owner or technical-owner approval:

- Supported device classes and minimum performance targets.
- Engine-supported animation distance and update controls.
- Rig-specific LOD compatibility.
- Whether any animation family needs dedicated distant key-pose variants.
- Approved numeric thresholds for distance, update frequency, memory, and frame time.
- The source of truth for the final animation asset manifest.

Until those decisions are made, this document remains a design and review guide.

## 11. Completion checklist

- [ ] Device targets and profiling method approved.
- [ ] Animation families mapped to presentation tiers.
- [ ] Gameplay-critical cues identified and protected.
- [ ] Fallback behavior reviewed for missing or interrupted tracks.
- [ ] Crowd readability captures reviewed.
- [ ] Reduced-motion, audio-off, and grayscale checks passed.
- [ ] Numeric budgets backed by target-device evidence.
- [ ] Technical owner approves any implementation-specific settings.

## Platform animation runtime correction — 27 December 2026

Add these implementation checks to the existing LOD/performance plan:

- Verify Animator creation and track start context: Animator must be server-created and replicated; non-player/NPC rigs require server-loaded and server-started tracks for replication. Player-character tracks started on the owning client have a different replication path.
- Do not call LoadAnimation on every state update. It always creates a new track. Cache by animation asset and rig generation, or use GetTrackByAnimationId to find an already loaded track.
- Load only after the Animator is parented in Workspace.
- Treat Animator evaluation throttling, track loading delays, LOD, missing markers and stream-out as presentation degradation only. The server's phase/action result remains authoritative.
- Under load, preserve the Warden telegraph's state/silhouette meaning; reduce secondary motion, distant loop complexity, ambient motion and nonessential particles first.
- Add profiling captures for NPC/server animation replication, multiple clients observing the same Threat actor, track count over repeated state snapshots, and recovery after respawn/stream-out.

Sources: [Animator](https://create.roblox.com/docs/reference/engine/classes/Animator), [Animation](https://create.roblox.com/docs/reference/engine/classes/Animation), and [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]] §17.
