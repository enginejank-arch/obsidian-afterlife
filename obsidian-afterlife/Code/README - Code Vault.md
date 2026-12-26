# Code Vault — Source Boundary and Prototype Index

**The vault is not the authoritative home for executable game source.** Project 001 code is maintained in [enginejank-arch/Afterlife](https://github.com/enginejank-arch/Afterlife).

## Canonical code locations
- [Project 001 runtime source](https://github.com/enginejank-arch/Afterlife/tree/main/src) — code mapped into the Roblox project.
- [Project 001 prototype library](https://github.com/enginejank-arch/Afterlife/tree/main/prototypes) — preserved experiments and draft modules, excluded from runtime unless explicitly integrated.
- [Prototype catalog](https://github.com/enginejank-arch/Afterlife/blob/main/prototypes/catalog.json) — source paths, hashes and lifecycle state.

## Vault boundary
The former Lua/Luau copies in this folder duplicated the source repository's prototype library. They have been removed to avoid two competing copies. The source repository is the single code location; this vault retains design, requirements, contracts, review evidence and navigation.

## Promotion rule
Prototype → review → approved integration plan → source change → tests → runtime verification → release approval. Never infer integration from a prototype's presence.
