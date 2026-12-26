# AFTERLIFE — Threat Ability Catalog and Counterplay Handoff

**Date:** 2026-12-26  
**Mode:** Design-only ThreatService expansion.

Updated `API Contracts/ThreatService - API Contract.md` with stable candidate ability IDs, telegraph/counterplay requirements and map-specific fairness rules.

## Candidate kits

**Forgotten Valley / DisasterController**
- `FV_PRESSURE_FRONT`
- `FV_FLASH_FLOOD`
- `FV_GRID_BLACKOUT`
- `FV_STRUCTURAL_SHOCK`

**Hollow Forest / Warden**
- `HF_SCENT_TRACE`
- `HF_POUNCE`
- `HF_ROOT_SNARE`
- `HF_ECHO_HOWL`
- `HF_SHADOW_STEP`

Each ability has a bounded effect, clear tell, survivor counterplay, recovery state and accessibility-equivalent cues. No exact hidden survivor tracking, permanent objective lock, unavoidable global wipe or paid competitive advantage is allowed in this proposal.

Source companion: [Research/58 — Threat Ability Catalog and Counterplay Design](https://github.com/enginejank-arch/Afterlife/blob/main/Research/58%20-%20AFTERLIFE%20Threat%20Ability%20Catalog%20and%20Counterplay%20Design.md).

## Next dependency work

Reconcile effect ownership and character-state APIs, then define survivor support/rescue, combat/downed/revive/escape contracts, numeric ability balance, client controls and accessibility. Ability names and mechanics remain proposals pending content approval.

No source implementation, tests, Studio/runtime execution, publishing, deployment or human playtesting occurred.
