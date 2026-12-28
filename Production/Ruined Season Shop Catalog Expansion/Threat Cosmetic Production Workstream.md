# RUINED SEASON — Threat Cosmetic Production Workstream

**Document ID:** RS-SHOP-THRT-WORKSTREAM-001  
**Date:** 2026-12-27  
**Branch:** `production/ruined-season-shop-catalog-expansion`  
**Status:** Planning and design handoffs complete; asset execution pending  
**Scope:** 25 owner-KEEP Threat cosmetic concepts

## 1. Workstream objective

Move the 25 retained Threat cosmetic concepts through a controlled, evidence-based production path without conflating concept retention, asset creation, production acceptance or sale approval.

The workstream is continuous in the sense of an ordered queue with explicit handoff gates. It does not run in the background; each execution batch must be started in an active Codex/Roblox asset workspace and verified before being marked complete.

## 2. Current verified state

| Work item | Status |
|---|---|
| Owner selection for RS-THRT-001–025 | Complete — KEEP 25/25 |
| Threat revision design brief | Complete — committed |
| Codex master workflow and 25 candidate prompts | Complete — committed |
| Worksheet links to handoff documents | Complete — committed |
| Repository/toolchain reconnaissance in Codex | Pending |
| Character proof build — Warden | Pending |
| Environmental proof build — Tempest | Pending |
| Pipeline and device-profile review | Pending |
| Remaining 23 candidate builds | Pending |
| Consolidated five-map readability audit | Pending |
| Owner visual acceptance | Pending |
| Production acceptance | Not approved |
| Sale/commerce | Disabled; not approved |

## 3. Execution sequence

### Phase 0 — Workspace reconnaissance
- [ ] Open the actual Ruined Season development repository/workspace in Codex.
- [ ] Read repository instructions and identify the active branch and clean/dirty working-tree state.
- [ ] Discover the real Roblox rig, model, material, VFX, export, preview and validation pipelines.
- [ ] Identify authoritative state contracts for Tempest and Wildfire; identify canonical rig/animation contracts for Warden, Bellman and Breaker.
- [ ] Record actual supported device tiers and measured budgets. Do not invent missing values.
- [ ] Produce a source-of-truth report before asset modification.

**Exit gate:** Toolchain, canonical sources, rig/state dependencies and safe output locations are known. Missing critical dependencies are listed as blockers.

### Phase 1 — Representative proof builds
- [ ] Build one Warden character cosmetic proof: RS-THRT-001 Rainworn Pursuer.
- [ ] Build one Tempest environmental proof: RS-THRT-016 Slatewater Front.
- [ ] Capture editable source, previews, manifests and QA evidence.
- [ ] Confirm character pipeline quality and environmental state-parity method.
- [ ] Review performance and readability on actual supported device tiers.

**Exit gate:** Both proof builds demonstrate the correct pipeline, parity controls and evidence quality. If either fails, repair the pipeline before scaling.

### Phase 2 — Character cosmetic batch
- [ ] Warden: RS-THRT-002 through RS-THRT-005.
- [ ] Bellman: RS-THRT-006 through RS-THRT-010.
- [ ] Breaker: RS-THRT-011 through RS-THRT-015.
- [ ] Run rig, attachment, grayscale silhouette, animation deformation and map-lighting QA after each Threat batch.

**Exit gate:** All 15 character variants have editable source, verified previews, manifests and passing/blocked QA records. No gameplay contract changes.

### Phase 3 — Environmental presentation batch
- [ ] Tempest: RS-THRT-017 through RS-THRT-020.
- [ ] Wildfire: RS-THRT-021 through RS-THRT-025.
- [ ] Compare forecast/warning/active/recovery states.
- [ ] Validate exact hazard bounds, direction, water/fuel state, routes, objectives and extraction visibility.
- [ ] Verify mobile, low-graphics and reduced-effects parity.

**Exit gate:** All 10 environmental variants remain presentation-only and match authoritative server state and hazard geometry.

### Phase 4 — Consolidated audit and owner review
- [ ] Validate all 25 against all five map lighting/weather contexts as applicable.
- [ ] Compare base and cosmetic versions in grayscale and at gameplay camera distance.
- [ ] Run cosmetic-only regression checks; confirm no gameplay scripts/contracts changed.
- [ ] Audit provenance, licensing, source files, generated files and manifests.
- [ ] Assemble an owner review index with preview links and explicit pass/fail/blocked findings.
- [ ] Record owner visual approval or revision requests per candidate.

**Exit gate:** Complete evidence package and explicit owner decision per asset.

### Phase 5 — Separate release approval
- [ ] Production acceptance recorded independently from concept KEEP.
- [ ] Sale approval recorded independently from production acceptance.
- [ ] Only after separate approval may any pricing, real Roblox Product ID, grant definition or acquisition route be considered.
- [ ] Keep `CommerceEnabled=false` and MonetizationCatalog empty until all required approvals and real platform setup are complete.

## 4. Batch order and IDs

| Batch | IDs | Type | Initial state |
|---|---|---|---|
| A | RS-THRT-001 | Warden character proof | Pending |
| B | RS-THRT-016 | Tempest environmental proof | Pending |
| C | RS-THRT-002–005 | Warden character cosmetics | Pending |
| D | RS-THRT-006–010 | Bellman character cosmetics | Pending |
| E | RS-THRT-011–015 | Breaker character cosmetics | Pending |
| F | RS-THRT-017–020 | Tempest environmental presentations | Pending |
| G | RS-THRT-021–025 | Wildfire environmental presentations | Pending |
| H | All 25 | Consolidated QA and owner review | Pending |

## 5. Reporting rules

At the end of each actual execution batch, update this tracker with:
- exact candidate IDs touched;
- files created/modified and commit or revision reference;
- tools and versions actually used;
- validation commands and actual results;
- previews/evidence locations;
- unresolved defects and blockers;
- next batch and its prerequisites.

Use only these statuses: **Pending**, **In Progress**, **Blocked**, **Pass — Awaiting Owner Review**, **Owner Approved**, **Production Accepted**, **Sale Approved**.

Do not mark a batch complete because its prompt was written, a tool was invoked, or a render was requested. Completion requires verified outputs and evidence.

## 6. Hard boundaries

- No new maps or Threats.
- Tempest and Wildfire remain environmental systems, never humanoid characters.
- No changes to gameplay mechanics, authoritative hazard state, counterplay, routes or objective semantics.
- No invented asset IDs, budgets, prices, Product IDs, grants or licensing claims.
- No monetization activation.
- No claim of background execution. Continue from the next pending phase when the actual development workspace and required tools are available.

**Current next action:** Run Phase 0 reconnaissance in Codex against the actual Ruined Season development repository. Do not start bulk asset generation until the pipeline and source-of-truth contracts are verified.
