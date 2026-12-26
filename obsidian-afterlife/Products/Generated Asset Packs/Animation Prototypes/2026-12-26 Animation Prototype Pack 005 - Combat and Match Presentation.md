# AFTERLIFE — Animation Prototype Pack 005: Combat and Match Presentation

**Created:** 26 December 2026  
**Status:** Three editable animated SVG concept studies saved in the vault. These are not rigged Roblox clips, combat implementations, imported assets, or runtime-verified.

## Included studies

1. **AF_V_ANIM_ThreatRecovery_Vulnerability.svg** — stagger, recovery, guarded rise and ready posture.
2. **AF_V_ANIM_WardenSweep_AreaThreat_Telegraph.svg** — windup, sweep pose, follow-through and recovery.
3. **AF_V_ANIM_RoleReveal_MatchStart_Staging.svg** — readable Survivor/Warden role reveal and match-ready staging.

## Production contracts

- Stagger/recovery poses do not set damage, stun duration, invulnerability, vulnerability, or control restoration. Those states must be authoritative and interruption-safe.
- Sweep animation does not define hitboxes, active frames, damage, target selection, cooldowns, or attack cancellation. Combat data and server validation own those contracts.
- The telegraph must communicate the threat through silhouette, posture and a stable UI cue; do not rely on hue, flashing, particles or sound alone.
- Role reveal is presentation only. Role assignment, team composition, countdown, spawn permission and match start remain server-authoritative.
- Avoid blocking player control longer than the approved staging window. Provide skip/reduced-motion behavior and a clear text/icon fallback.
- Maintain mobile-scale and grayscale readability. No camera shake or intense flashing is required for the intended read.

## Next candidate batch

Disaster aftermath states, Hollow Forest ambient entity behavior, survivor resource gathering/carry interactions and cosmetic idle variation.

## Scope record

Vault source and documentation only. No Roblox Studio execution, testing, human playtesting, publishing, deployment, or claims of runtime validity.
