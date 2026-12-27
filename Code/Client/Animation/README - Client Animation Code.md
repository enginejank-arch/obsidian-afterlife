# Ruined Season Client Animation Code Index

**Status:** Reserved subsystem for presentation-side animation controllers and adapters. No integrated client animation runtime is present in the imported source snapshot.

## Design sources
- [[Research/AFTERLIFE Animation Idea Library and Production Blueprint]]
- [[Research/2026-12-26 AFTERLIFE Animation Asset Registry and Naming Standard]]
- [[Research/2026-12-26 AFTERLIFE Animation Timing Rhythm and Transition Design Guide]]
- [[Research/2026-12-26 AFTERLIFE Animation Failure-State and Interruption Atlas]]
- [[Research/2026-12-26 AFTERLIFE Animation Performance LOD and Crowd Readability Plan]]
- [[Research/2026-12-26 AFTERLIFE Signature Animation Moments and Reusable Clip Catalog]]
- [[Products/Generated Asset Packs/Animation Prototypes/2026-12-26 Animation Prototype Pack 001 - Gameplay Readability]]

## Rules
Animation adapters consume confirmed state and stable semantic events; they do not decide gameplay outcomes. Define interruption, recovery, priority, replication ownership, LOD and accessibility behavior in the spec before implementation. Keep authored animation assets and runtime controller code in separate registries.
