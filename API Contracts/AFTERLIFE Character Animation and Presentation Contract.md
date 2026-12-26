# AFTERLIFE Character Animation and Presentation Contract

Version: 1.0 | Status: Proposed design; implementation not authorized

## Authority

Server owns participant state, role, phase, movement constraints, hit validation, objective results, inventory, and ability outcomes. Client owns camera, animation presentation, cosmetic VFX, and local audio. Markers may synchronize effects but cannot authorize gameplay.

## Presentation identity

Each binding is scoped to MatchId, UserId or server-authored NPC identity, model generation, rig/content revision, and controller generation. Respawn, rejoin, role change, rig replacement, or teardown invalidates old tracks, marker connections, IK targets, and delayed callbacks.

## Runtime

Use Animator:LoadAnimation(). Humanoid characters use their Animator; non-Humanoid rigs use AnimationController with child Animator. Animator must be in Workspace before loading. Avoid deprecated convenience LoadAnimation methods. Reuse tracks and prevent unintended restarts.

## State/priority matrix

Define locomotion, idle, interaction/tool overlay, hit reaction, downed/recovery, role ability, victory/defeat, and optional social states. Each transition defines priority, fade, weight, interruption, markers, and fallback. Equal-priority tracks blend by weight.

## Marker contract

Allowed local markers: Footstep, Contact, ImpactVFX, CameraImpulse, UIHint. Markers never grant damage, consume resources, advance objectives, commit rescue/escape, or grant purchases/rewards. Server resolution is separate and correlated by command/result identity.

## Camera/audio lifecycle

Camera is local and cannot authorize hits/interactions. Reduced-motion governs shake/FOV/flash. Audio is presentation and has non-audio alternatives for critical cues. Effects stop on character replacement, role change, terminal state, and teardown.

## Cleanup and metadata

Controller owns tracks, marker connections, IK targets, camera effects, and audio handles it creates. Destroy invalidates its generation before cleanup. Each asset has stable key/revision, actual ID after publication, creator/group permission evidence, rig compatibility, use, fallback, and lifecycle status.

## Acceptance criteria

No marker commits gameplay; replacement invalidates old callbacks; role/phase changes cannot leave contradictory tracks; missing assets fail gracefully; effects stop on teardown; presentation reconciles to authoritative snapshots; accessibility settings affect motion/audio consistently.
