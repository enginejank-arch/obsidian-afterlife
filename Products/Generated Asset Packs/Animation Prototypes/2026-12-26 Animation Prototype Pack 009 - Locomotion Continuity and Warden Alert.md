# Ruined Season — Animation Prototype Pack 009: Locomotion Continuity and Warden Alert

**Created:** 26 December 2026  
**Status:** Three original animated SVG motion studies saved to the vault. Design-only; not rigged, imported, tested, approved, or runtime-verified.  
**Destination:** Obsidian vault → Products/Generated Asset Packs/Animation Prototypes

## Included source

1. **AF_V_ANIM_Survivor_SprintStart_Stop.svg** — lean-in, stride-loop and deceleration-to-neutral study.
2. **AF_V_ANIM_Warden_Listening_AlertStillness.svg** — restrained stillness, head orientation and alert-posture variation.
3. **AF_V_ANIM_Survivor_DirectionalTransition.svg** — torso/foot facing transition and settle.

These are editable animated SVG studies, not Roblox rig animations, imported clips, or runtime implementations.

## Why this batch

The animation registry identifies survivor sprint continuity and Warden listening/alert stillness as useful candidate families. The clip-family guide emphasizes start/loop/stop compatibility and clear interruption. This pack explores those presentation needs without adding gameplay states.

## Production boundaries

- Sprint acceleration, top speed, stamina, stopping distance and player control remain movement-owned. The SVG stride is illustrative and in-place.
- Direction-change presentation must follow validated movement direction. It cannot add turn speed, rotate the character root, or change control response.
- Warden listening/alert is cosmetic presentation only. It does not confirm detection, target acquisition, hearing range, threat state, or AI decisions.
- Do not let alert pose resemble an approved attack anticipation. Keep the Warden threat telegraph family visually distinct.
- Higher-priority movement, attack, interruption or state revision immediately supersedes the current presentation.
- No animation marker may apply gameplay effects or confirm an outcome.
- Provide reduced-motion/static alternatives and preserve readability in grayscale and mobile framing.

## Acceptance checklist

- [ ] Sprint start, sustain and stop blend without foot/pelvis snapping.
- [ ] Direction transition follows movement state without root-motion drift.
- [ ] Warden alert remains distinct from threat anticipation and attack commitment.
- [ ] Alert pose does not reveal or claim AI detection state.
- [ ] Interruption abandons the prior clip cleanly.
- [ ] Mobile, grayscale, low-effects and reduced-motion reviews are recorded.
- [ ] Rig and state contract references are confirmed before authoring approval.

## Source references

- [[Games/Project 001 - Ruined Season/Production/Animation/Animation Asset Registry and Naming Standard]]
- [[Research/2026-12-26 Pure Obsidian Vault Intelligence Memory Animation Clip-Family Variants and Blend Compatibility Guide]]
- [[../../../Research/Ruined Season Wave 1 Animation Specification Matrix]]
- [[../../../Research/Ruined Season Animation Idea Library and Production Blueprint]]

## Evidence and status

Priority is based on documented production-design guidance, not measured player retention. No Roblox Studio actions, source-code changes, rigging, tests, playtests, publishing, deployment, or runtime validation were performed. The registry still lacks confirmed project-specific rig definitions, approved state keys, timing conventions, and review owners; those remain explicit dependencies.
