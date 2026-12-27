# 58 - AFTERLIFE Threat Ability Catalog and Counterplay Design

**Date:** 2026-12-26  
**Mode:** ThreatService contract expansion and asymmetric horror design research.  
**Execution boundary:** No source implementation, tests, Studio/runtime execution, publishing, deployment or human playtesting.

## 1. Design objective

AFTERLIFE's two maps share service ownership and server-authority rules but require different threat fantasies:
- Forgotten Valley: a player directs bounded environmental pressure as DisasterController.
- Hollow Forest: a player controls a physical Warden with pursuit, sensory and trap abilities.

The threat must create meaningful pressure without removing survivor agency. Each powerful action needs an understandable tell, a counterplay window, a bounded effect, a recovery state and accessibility-equivalent information.

## 2. ThreatService contract expansion

The vault ThreatService contract now contains candidate stable ability IDs, telegraphs, counterplay and shared fairness constraints. This catalog is proposal content; it does not establish source modules, asset availability or numeric balance.

## 3. Candidate DisasterController kit

- `FV_PRESSURE_FRONT`: bounded storm-pressure region; forecast band and wind-direction cue; survivors relocate, use cover or choose another route.
- `FV_FLASH_FLOOD`: temporary hazard on an approved low route; visible waterline/flow tell; survivors reach high ground, deploy approved barriers or reroute.
- `FV_GRID_BLACKOUT`: bounded electrical interruption; transformer hum/light flicker warning; survivors use backup lighting or restore an alternate circuit.
- `FV_STRUCTURAL_SHOCK`: localized debris/collapse threat; creak/dust/danger-zone warning; survivors evacuate, reinforce or reroute.

No hazard may permanently block all required objectives or escape. No global unavoidable wipe, exact hidden survivor tracking or infinite pressure loop.

## 4. Candidate Warden kit

- `HF_SCENT_TRACE`: brief broad recent-trail sector, not exact player location; audible sensory cue; survivors break route predictability or use decoys.
- `HF_POUNCE`: committed gap-close with recovery; stance/audio/launch tell; survivors sidestep, use cover or bait recovery.
- `HF_ROOT_SNARE`: limited visible trap; ground disturbance; survivors spot, disarm or route around.
- `HF_ECHO_HOWL`: rough activity sector from recent noise; directional wind-up; survivors pause noisy actions, decoy or reposition.
- `HF_SHADOW_STEP`: brief reposition/concealment with no attack during concealment; distinct cue; survivors track direction and punish visible recovery.

No permanent exact-location wallhack. Concealment must end before an attack can deal damage. Traps cannot occupy protected spawn, extraction or objective interaction volumes.

## 5. Shared fairness and authority rules

- Every ability is versioned and server-validated against role, map, phase, resource budget, cooldown, target and effect state.
- A client request is intent, not activation proof.
- Each ability uses a stable request/effect ID. Duplicate requests return the original outcome.
- Telegraph start, active, end and recovery states are explicit.
- Accessibility equivalents preserve gameplay information when VFX/audio intensity is reduced.
- No paid ability, cooldown reduction, damage increase, objective advantage or survival resource advantage.
- Overlapping stuns/slows/control effects require a deterministic cap and diminishing/priority policy; no permanent action lock.
- Threat energy cannot snowball without bound from repeated mistakes or spawn camping.

## 6. Research synthesis

Roblox's current client-server security guidance emphasizes server-side permission, type/value validation and rate limiting for all client-triggered actions, including proximity prompts and detectors. This directly informs ability activation, traps, pickups and objective interactions.

Official source:
- https://create.roblox.com/docs/scripting/security/client-server-boundary
- https://create.roblox.com/docs/scripting/security/security-tactics

Roblox's 2026 Replay reports increased horror search interest and extensive friend co-play across the platform. This supports continued investment in readable cooperative survival and social communication, but does not prove demand for this exact mechanic set.

Source:
- https://about.roblox.com/newsroom/2026/12/the-2026-roblox-replay-what-players-searched-wore-and-watched-and-what-comes-next

Community research already recorded in Research/53 is anecdotal and self-selected. Reports of skill-gap frustration, weak teamwork, repetitive matches and shared-resource conflict suggest design hypotheses: visible contribution, voice-independent callouts, understandable counterplay, and transparent shared-resource rules. These are not representative player telemetry.

## 7. Future ideas

- Map-specific threat tutorial with safe, non-damaging ability preview.
- Threat ability timeline in post-match recap, showing telegraph/counterplay opportunities.
- Environmental warning language library shared across maps.
- Low-effects profile with non-color-only danger markers.
- Threat ability draft/loadout selection that changes strategy without increasing raw power.
- Survivor team signal system: need help, objective ready, route unsafe, resource found.
- Counterplay glossary and short creator education clips.
- Optional spectator replay markers for memorable threat moments without revealing hidden information during live play.

## 8. Remaining gates

1. Define effect ownership and character state APIs.
2. Reconcile ThreatService with MatchService phase revisions and MapLoader manifest versions.
3. Author actual ability definitions, assets and animation/audio/VFX references.
4. Set numeric range, cooldown, duration, resource, damage and concurrency values through balance design.
5. Define survivor support, rescue and status-effect contracts.
6. Define combat/health/downed/revive/escape policy.
7. Complete client controls, telegraph HUD and accessibility specifications.

## 9. Status truth

ThreatService remains a contract/design system, not a tracked runtime source module. No Lua source was changed. No tests, Studio/runtime execution, publishing, deployment or human playtesting occurred. AFTERLIFE is not a complete, operational or monetized V1.
