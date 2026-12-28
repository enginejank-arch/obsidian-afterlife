# Ruined Season — V1 goals

**Authority:** Owner-approved decisions, current canonical vault specifications and latest explicit owner instructions. This file summarizes goals; it does not replace those authorities.

## Product outcome

Ship a complete, production-ready V1 of Ruined Season with five individually playable map/threat experiences, a reliable social lobby and matchmaking flow, a complete approved launch shop catalog, durable progression/results and a verified end-to-end player journey.

## Approved invariants

- Social lobby capacity: 1–24.
- Standard match: 2–12 total players; exactly one human Threat Controller and 1–11 Survivors.
- Valid minimum: one Survivor plus one human Threat Controller.
- Matchmaking target: 12, approximately 30-second fill window; start immediately when full, otherwise start the available valid roster at expiry.
- Party identity does not itself disqualify a member from Threat selection. Group admission and continuity must not be conflated with role eligibility.
- Five V1 pairings: Hollow Forest/Warden; Forgotten Valley/Tempest; Rookery Fairgrounds/Bellman; Ashglass Foundry/Breaker; Cinderline Ridge/Wildfire.
- Exact MapId survives lobby selection, queue, reservation, transfer, MatchPlace admission, MapLoader and MatchContext.
- Every required objective is solo-completable; optional content never gates extraction; individual extraction is distinct from readiness.
- Complete V1 launch catalog is mandatory. Every launch entry needs approved identity, asset/provenance, compatibility, configuration, acquisition path, exact grant and tested durable ownership/equip behavior.
- Full player journey: The Junction → party → map selection → queue → reserved match → exact map loading → gameplay → objectives/counterplay → extraction → results/rewards → return → shop → purchase → durable ownership → equip/use.

## Quality and operational goals

- Server authority and durable idempotency for all state-changing operations.
- Safe handling of retries, disconnects, stale revisions, concurrent requests, uncertain writes, process shutdown and recovery.
- Versioned, validated map/catalog contracts and explicit readiness gates.
- Accessible, readable, performant experiences across approved input modes.
- Evidence-backed CI, Studio, multiplayer, security and release acceptance.

## Explicit non-goals / prohibitions

- Do not silently approve proposals, OD-069 or unapproved balance/commercial values.
- Do not invent product IDs, prices, assets, grants, policies or tuning.
- Do not expose placeholders as launch content.
- Do not treat social lobby occupancy as a match roster.
- Do not treat a greybox or a source-level pass as a playable production map.
- Do not enable live commerce or publish/deploy without approvals and separate authorization.
- Future post-launch catalog expansion is optional; the complete designated V1 catalog is not.

## Authority links

- [Owner decision register](Architecture/2026-12-26%20Ruined%20Season%20Consolidated%20Owner%20Decision%20Brief%20and%20Approval%20Register.md)
- [V1 map portfolio](Games/Project%20001%20-%20Ruined%20Season/Design/Maps/README%20-%20V1%20Map%20Portfolio.md)
- [Launch integration issue #105](https://github.com/enginejank-arch/obsidian-afterlife/issues/105)
- [Release acceptance gates](RELEASE_ACCEPTANCE.md)
