# AFTERLIFE — Animation Prototype Pack 004: Traversal and Warden Locomotion

**Created:** 26 December 2026  
**Status:** Editable animated SVG concept studies saved to the vault. Not rigged, imported, tested, approved, or runtime-verified.

## Included

1. **AF_V_ANIM_SurvivorTraversal_Transitions.svg** — jump, low vault and short-drop landing.
2. **AF_V_ANIM_Warden_LocomotionIdentity.svg** — idle, patrol, search and pursuit cadence studies.

## Design and implementation boundaries

- Traversal animations must be driven by approved traversal state and server-authoritative movement. Animation markers do not grant permission, move the character, bypass collision, or determine fall damage.
- Keep root motion disabled for these concepts. Any future root-motion proposal requires an explicit movement-authority contract.
- Warden locomotion is presentation only. Detection, target selection, chase speed, attack windows, stun, recovery and navigation remain gameplay-owned.
- Search and pursuit must remain distinguishable by silhouette and cadence at mobile scale and in grayscale.
- Provide reduced-motion alternatives; avoid camera shake, intense flashes and rapid high-contrast pulses.
- Blend out immediately when authoritative state changes or the character is interrupted.

## Suggested next production priorities

1. Threat recovery and vulnerability transitions.
2. Warden sweep/area-threat telegraph and recovery.
3. Role reveal and match-start staging.
4. Disaster aftermath and Hollow Forest ambient entity behavior.

## Status

No Roblox Studio actions, runtime execution, testing, playtesting, publishing or deployment were performed. This pack contains concept source only.
