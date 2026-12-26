# Roblox Animation, Character Movement, Camera, and Audio Production Reference

Date: 2026-12-26 | Status: Production/design reference only

## Authority principles

Server owns participant state, role, phase, movement constraints, hit validation, objective outcomes, and ability results. Client owns local camera, animation presentation, cosmetic VFX, and local audio. Animation is a representation of state, not proof of gameplay success. Markers may time footsteps/contact VFX/camera/UI cues; they cannot authorize damage, resource debit, objective progress, rescue, escape, or purchase.

Respawn, rejoin, role change, rig replacement, or teardown invalidates old tracks, marker connections, IK targets, and delayed callbacks.

## Authoring pipeline

1. Select rig family and document joints, bones, root behavior, attachments, and scale.
2. Use Roblox Animation Editor on target rig; Creator Docs describes a default 30 FPS timeline.
3. Author readable anticipation, action/contact, and recovery poses; make loops seamless and optimize keyframes.
4. Define state/priority matrix before creating a large clip library.
5. Publish through authorized creator/group owner and record real asset ID and permission evidence.
6. Store rig compatibility, priority, loop policy, markers, owner, revision, fallback, and status in an asset registry.

## Runtime and blending

Use Animator:LoadAnimation(). Humanoid characters use their Animator; non-Humanoid rigs use AnimationController with child Animator. Animator must be in Workspace before loading. Avoid deprecated convenience LoadAnimation methods on Humanoid/AnimationController. Reuse tracks and prevent accidental duplicate restarts.

Priority determines which pose wins when tracks affect the same joints; equal-priority tracks blend by weight. Define fade, weight, interruption, and fallback rules in a transition table. Clean marker connections/tracks when the model/controller is replaced.

## AFTERLIFE clip taxonomy

Survivor candidates: idle, walk/run/sprint if approved, crouch, injured/downed movement if approved, get-up, gather, carry, repair, craft, rescue/help, objective interaction, escape, damage reaction, victory/defeat.

Warden candidates: idle, turn, stalk, chase, attack windup/active/recovery, miss recovery, hit/stagger, ability cast, capture only if approved.

Disaster Controller candidates: controller state, warning/telegraph, hazard activation, escalation, impact, dissipation. This may be primarily environment/world presentation rather than a humanoid rig.

World candidates: doors/gates, levers, resource depletion, shelter construction/repair/damage, escape mechanisms, weather/hazard transitions. These may be model animation, tween, particles, or procedural effects; server state determines actual world outcome.

## IK and movement

Use IK selectively for hand placement, foot contact, look direction, and close-interaction polish. Targets must be server-authored/registered. IK does not validate interactions. Limit controls and avoid fighting evaluated/throttled animation poses.

Movement modes derive from participant state, role, phase, and approved map policy. Separate physics movement from locomotion animation. No movement speed, jump, stamina, attack range, or cooldown values are selected.

## Camera

Camera is local to each client and cannot authorize hits/interactions. Owner decisions include first/third person, role-specific framing, collision/obstruction, sprint FOV, camera shake, spectating, and role reveal. Reduced-motion settings govern shake/FOV/flash. Framing must not hide telegraphs or leak hidden information.

## Audio

Roblox modular audio docs describe producers, consumers, modifiers, and wires: AudioPlayer, AudioEmitter, AudioListener, AudioDeviceOutput, effects, and Wires. Current Creator Docs discourages legacy Sound/SoundGroup/SoundEffect in favor of modular audio objects; re-check API status before production selection.

Layers: ambience/weather; Threat approach/telegraph/active/recovery; Survivor footsteps/breathing/injury/gather/craft/repair/rescue; objective states; UI; match transitions. Critical cues remain distinct from music/ambience and have visual/text alternatives. Use spatial audio when location matters and 2D audio for UI/global cues. Captions and separate volume categories are recommended. Voice/microphone is a separate safety/privacy decision.

## Performance and asset governance

For many ambient NPCs, evaluate client-side cosmetic animation and distance culling while AI remains server-authoritative. Avoid repeated rig hierarchy mutation. Budget active tracks, IK, particles, audio voices, and camera effects.

Asset registry fields: stable key/revision, real asset ID after publish, rig compatibility, creator/group permission, intended use, playback owner, fallback, and lifecycle state. No fabricated IDs.

## Deferred ideas

Shared Survivor locomotion library; Warden silhouette/anticipation language; silent-readable Disaster Controller telegraphs; contextual IK; critical cue captions; role-safe camera reveal; shared state matrix for animation/sound/UI.

## Sources

Roblox/creator-docs main: Animation Editor blob 3c6d616ecef9be55fdaf6575c4d46e8516cc7594; Use animations blob 59bc1a39eb6e2b4913008452e8330ba36db7ef99; Animation events blob c8b057854c4052607f4d3ff2fe3abd07486ba06c; Animator API blob 2636616ab7e232768313eea99a627f4157be8d27; AnimationTrack API blob 664fc0b1ad3931a4d36791ed46f290605c729290; Camera API blob 3124575a666fd3001ca03f8323ac3e6068f127fe; Audio objects blob 0da24669f863ef023afa0567910a42c25859b13d; Performance blob 1e54626d30247e143a5f3e4ce428de6e1fd3b07c.

Related: game Research/33; vault Research/54, 57, 58, 60.

## Status

Design only. No rigs, clips, audio assets, camera scripts, or IDs were created. No tests, Studio, runtime simulation, publishing, deployment, or playtesting occurred.


## Cross-repository companion

Project-specific production details are also in game repository Research/36 (AFTERLIFE Animation Audio and Visual Effects Production Bible) and the Roblox Production Engineering Deep Reference. This vault page is the platform-reference supplement; it does not replace the project asset registry or owner approval.
