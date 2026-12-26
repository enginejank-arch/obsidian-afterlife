# AFTERLIFE Client UI — Initial Source Pack

**Saved:** 2026-12-26  
**Status:** Authored UI source draft in the vault only. Not integrated into the game repository.  
**Canonical code location:** [[Code/Client/UI/README - UI Code]].

## Included code
- [[Code/Client/UI/Theme.lua]] — restrained cinematic survival-horror tokens.
- [[Code/Client/UI/Components.lua]] — reusable panel, label, action, semantic status and layout primitives.
- [[Code/Client/UI/Screens/LobbyScreen.lua]] — party/queue-first lobby composition with a secondary field briefing.
- [[Code/Client/UI/Screens/RoleRevealScreen.lua]] — confirmed local role, concise briefing and input-aware hint slot.
- [[Code/Client/UI/Screens/MatchHUD.lua]] — objective, contextual interaction, threat cue, team status and priority alert presentation.
- [[Code/Client/UI/Screens/ObjectiveBoard.lua]] — expanded objective list using only supplied objective facts.
- [[Code/Client/UI/Screens/InventoryScreen.lua]] — inventory list, capacity label and selection summary from supplied state.
- [[Code/Client/UI/ScreenRouter.lua]] — composition router for the five authored screens.

## Visual direction
Midnight blue/deep charcoal canvas, storm-grey layered surfaces, quiet teal information, restrained amber warning, muted red failure, moonlight completion, compact readable typography and purposeful motion only. Exact tokens in Theme.lua are initial implementation candidates, not a claim that every value has been art-approved.

## Data contract boundary
These screens accept normalized view models. They do not create remotes, fetch state, decide gameplay eligibility, derive threat timing, calculate objective progress, spend resources, confirm placement, or claim rewards. The future integration adapter must:
1. Validate snapshots against MatchId, MapVersion and PhaseRevision.
2. Reject stale or mismatched revisions.
3. Map only approved server fields into the view models.
4. Route user actions as bounded intents with stable OperationId values.
5. Keep pending, rejected, completed and unknown states distinct.
6. Use InputContext/InputAction/InputBinding and PreferredInput for semantic input labels.
7. Preserve the existing LobbyRequest/LobbyNotification contract until an approved migration exists.

The MatchHUD view model is intentionally narrow: phaseLabel, objective, interaction, threat, teamStatus, and alerts. The lobby model accepts partyStatus, rosterSummary, queueStatus, primaryActionLabel, mapName, mapDescription, and readinessText. Role reveal displays only the local player's confirmed assignment. Objective and inventory screens render supplied records without creating or inferring mechanics.

## Follow-on screens
Crafting, shelter placement, threat ability controls, pings, downed/revive, extraction, results, reward delivery, return/recovery and accessibility settings remain to be authored. Their source must wait for stable state and action contracts rather than inventing mechanics. Cross-device safe-area adaptation, focus navigation, text scaling, captions, reduced motion and independent audio controls remain explicit integration requirements.

## Explicit execution boundary
Files are stored in `enginejank-arch/obsidian-afterlife`, branch `main`, under `Code/Client/UI/`. They have not been run, tested, opened in Studio, connected to remotes, copied into the game repository, published or deployed.
