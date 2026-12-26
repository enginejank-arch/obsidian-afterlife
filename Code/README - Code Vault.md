# Code Vault

**Purpose:** Canonical location for executable code prototypes and authored tooling stored in the AFTERLIFE Obsidian vault.

> This folder is not the game source repository. Files here are design/prototype artifacts until separately reviewed and promoted.

## Subsystems

- [[Code/Audio/README - Audio Code]] — audio cue catalogs, soundscape manifests, directors, schedulers and controllers.
- [[Code/Client/README - Client Code]] — client presentation code, UI, HUD and animation adapters.
- `Code/Shared/` — genuinely shared pure types and helpers.
- `Code/Tools/` — offline authoring and content-pipeline utilities.
- `Code/Experiments/` — prototypes awaiting a stable subsystem home.

## Filing rules

1. Put code under the subsystem that owns its runtime responsibility, not the folder of the design document that describes it.
2. Keep design specs and rationale in Design/Architecture/Research; link them from code headers or README files.
3. Include status, intended execution side, dependencies, authority boundary, and promotion blockers in each prototype header.
4. Never infer source integration, test coverage, Studio execution, publication, or deployment from a vault file.
5. Keep actual game source in `enginejank-arch/Afterlife`; this repository remains the vault.
6. Preserve prototypes and rejected ideas. Supersede by version or addendum rather than silently deleting content.

See [[AFTERLIFE - Creative Production & Code Index]] for taxonomy, lifecycle, IDs and required metadata.
