# Transferability and Lessons Library

**Purpose:** capture reusable knowledge without leaking one game's requirements into another.  
**First case-study source:** [[Games/Project 001 - Ruined Season/README - Project 001]].

## Transferability classes
| Class | Meaning | Reuse rule |
|---|---|---|
| Directly reusable | General mechanism with evidence of portability and no hidden project assumptions | May be adopted after compatibility and security review |
| Adaptable pattern | Underlying principle transfers, but APIs, constraints or implementation must change | Reuse the principle, redesign the implementation |
| Project-specific case study | Useful evidence of a success, failure, trade-off or design context | Study; do not copy as a default |
| Not transferable without redesign | Depends on a specific game's mechanics, audience, platform configuration, data model or architecture | Do not reuse as-is |

## Lesson record template
### [LESSON-ID] — [Short title]
- **Status:** Observed / validated / disputed / superseded
- **Origin project:**
- **Origin artifact:** vault path, code path, commit/version
- **Date discovered:**
- **Context and conditions:**
- **Observation:**
- **Evidence:** direct source, test, measurement, user research or documented incident
- **Interpretation:** distinguish fact from inference
- **What worked / failed:**
- **Why it matters:**
- **Transferability:** one of the four classes above
- **Constraints and non-goals:**
- **Receiving-project validation required:**
- **Related accepted/denied decisions:**
- **Revisit trigger:**

## Initial review lenses
1. Game design: player motivation, clarity, agency, pacing, fairness, replayability.
2. Multiplayer: trust boundaries, concurrency, matchmaking, lifecycle, disconnect/rejoin.
3. Persistence/economy: ownership, atomicity, idempotency, recovery, exploit resistance.
4. Client experience: input, latency, accessibility, feedback, device constraints.
5. Content: map authoring, manifests, validation, audio/visual budgets, iteration.
6. Production: source control, build reproducibility, review gates, asset provenance.
7. Operations: analytics, incident response, rollout, moderation, privacy and release.
8. Research: evidence quality, sample bias, time sensitivity, hypotheses and measurement.

## Guardrail
A pattern is not reusable merely because its name sounds generic. Every promotion must state what assumptions it depends on, what it excludes, and what a receiving project must verify independently.
