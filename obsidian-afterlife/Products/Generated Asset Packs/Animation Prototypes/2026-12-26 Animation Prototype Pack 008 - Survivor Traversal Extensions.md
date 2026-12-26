# AFTERLIFE — Animation Prototype Pack 008: Survivor Traversal Extensions

**Created:** 26 December 2026  
**Status:** Three original animated SVG motion studies saved to the vault. Design-only; not rigged, imported, tested, approved, or runtime-verified.  
**Destination:** Obsidian vault → Products/Generated Asset Packs/Animation Prototypes

## Included source

1. **AF_V_ANIM_Survivor_ShortClimb_Transition.svg** — reach, brace, rise and settle over a short ledge.
2. **AF_V_ANIM_Survivor_SqueezeThrough_Transition.svg** — lower profile, shoulder turn, pass through and restore posture.
3. **AF_V_ANIM_Survivor_ControlledDrop_Landing.svg** — descend, absorb impact and return to ready stance.

The SVGs are animated, editable vector motion studies. They are not Roblox character rigs, production animation clips, traversal code, or imported game assets.

## Gameplay and production boundaries

- Traversal permission and route validity must be confirmed by the authoritative movement/traversal system.
- Character displacement, collision, fall distance, landing damage, stamina cost and movement speed remain gameplay-owned.
- No animation marker, clip duration, root motion or visual pose grants traversal permission or bypasses collision.
- Keep root motion disabled for these concepts. Any future proposal requires an explicit movement-authority review.
- Blend or cancel immediately when traversal is rejected, interrupted, blocked, or superseded by a higher-priority state.
- Do not force camera movement or hide nearby threats during a traversal transition.
- Preserve directional control readability and provide reduced-motion alternatives.
- Ensure the same movement state remains legible in grayscale, at mobile camera distance, and with secondary effects disabled.

## Acceptance checklist

- [ ] Animation starts only after validated traversal state.
- [ ] Collision and movement remain correct if animation playback fails.
- [ ] Rejection and interruption return cleanly to ordinary locomotion.
- [ ] Landing presentation does not imply a damage value or safe landing outcome.
- [ ] No root-motion displacement or collision bypass.
- [ ] Mobile-scale and grayscale silhouette checks pass.
- [ ] Reduced-motion/static fallback is defined.
- [ ] No forced camera lock or loss of threat awareness.

## Next candidate batch

Prioritize an animation priority/blend map and a per-state interruption matrix using only owner-approved state contracts. Avoid inventing traversal states or gameplay timing to fill gaps.

## Evidence and status

This pack extends the earlier jump/vault/drop traversal study with distinct short-climb, squeeze-through and landing transition concepts. Related references: [[../../../Research/AFTERLIFE Animation Idea Library and Production Blueprint]] and [[../../../Research/AFTERLIFE Wave 1 Animation Specification Matrix]]. Editorial priority is not measured player evidence. No Roblox Studio actions, code edits, tests, playtests, publishing, deployment, or runtime validation were performed.
