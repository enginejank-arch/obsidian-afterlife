# 102 - AFTERLIFE Forward Execution Direction, Source Truth and Cross-Discipline Implementation Plan

**Date:** 2026-12-27  
**Status:** Active project direction / implementation planning  
**Canonical source repository:** `enginejank-arch/Afterlife`  
**Canonical knowledge vault:** `enginejank-arch/obsidian-afterlife`  
**Related review:** Research/101 — Three-Simulation Readiness and Independent Playtester Acceptance Review  
**Purpose:** Consolidate what has been learned from the three-simulation assessment, current source inspection, prior project audits and Roblox platform documentation into one practical direction for the next implementation workstream.

---

## 1. Current owner direction and execution boundary

The latest owner direction is to move from documentation-only preparation toward implementation: generate missing code in the correct organized locations, research Roblox engineering practices deeply, cross-reference the project specifications, record discoveries and missing work in the vault, work backward from integration/acceptance while another workstream advances from foundations, and coordinate parallel work as far as the available tools permit.

This supersedes the earlier *default planning-only posture* for repository-authored implementation work. It does **not** authorize pretending that an unavailable external connection exists, inventing production configuration, or treating unverified code as shipped.

**Hard execution facts for this work session:**
- GitHub source and vault repositories are reachable.
- No Roblox Studio MCP tool/session was available in the session that produced Research/101 or this update.
- The six live Studio places have therefore not been inspected, modified or runtime-verified.
- Repository implementation can proceed in isolated source branches where contracts are sufficiently determined. Studio-specific changes, place configuration and runtime claims remain blocked until an actual Studio connection and place inventory are available.
- Never claim that a script was inserted into Studio, an asset was uploaded, a place was published, or a game was tested unless the corresponding tool/action and result prove it.
- Do not invent PlaceIds, ProductIds, PassIds, asset IDs, approved numeric balance values, or owner decisions.
- Existing explicit owner decisions remain binding. In particular, players do not choose Survivor vs Threat Controller; the server assigns roles using the approved fair-assignment policy.
- Preserve the agreed monetization principle: cosmetics can be earned with passive play/level progression and quests, while Robux remains an option; earned-currency cosmetic prices are intentionally much higher (approximately 100x the Robux-equivalent price target previously specified). Do not make earning trivial; daily and weekly quests are part of the intended economy. Exact catalog/prices/grants still require reconciliation with the canonical approval register.
- Do not reopen or silently modify approved decisions. Route genuinely unresolved policy questions to the owner approval register.

## 2. Three-simulation conclusion

The independent playtester simulation rejected the current project because there is no verified complete playable build. This is a readiness judgment based on source/design evidence, not a claim about actual player sentiment.

| Simulation | Finding | Required response |
|---|---|---|
| Codex A — systems architect | Runtime composition, topology and service ownership remain incomplete or unverified | Establish source truth and dependency graph before integrating modules |
| Codex B — implementation/QA engineer | Several core gameplay, client, map, persistence and production layers are missing or disconnected | Build one end-to-end vertical slice, then expand through repeatable contracts |
| Independent playtester | Looks/sounds/feel cannot pass when no complete build and no integrated content are verified | Treat audiovisual craft and complete player loop as first-class acceptance gates |

Research/101's readiness scores (Looks 1/10, Sounds 0/10, Feel 1/10) are **implementation-readiness indicators only**, not measured player ratings. Do not repeat them as user-study results.

## 3. Verified source observations and risks to re-check

The static source review established the following at the reviewed baseline:
- The game repository describes itself as an initial/partial server-side multiplayer foundation, not production V1.
- `default.project.json` maps a server-only source layout; no integrated client/shared tree was established in that review.
- `MatchPlaceBootstrap.server.lua` did not construct/start the full MatchRuntime/gameplay dependency graph in the reviewed baseline.
- `MatchRuntimeService.lua` exists but its presence is not proof that it is started or connected to the complete gameplay runtime.
- The reviewed `MatchService.lua` and `MapLoader.lua` recognize only Forgotten Valley and Hollow Forest, while the design catalog describes five maps.
- `MapLoader` expects server-owned map templates and named runtime folders/parts, but authored runtime map models were not verified.
- Production PlaceId values still contain zero sentinels; production startup is intentionally rejected until Creator Hub configuration is supplied.
- `ObjectiveInteractionAdapter.lua` and `InventoryService.lua` exist in the partial source foundation, but prior review marked their broader integration/runtime verification incomplete. Presence does not equal a working gameplay loop.
- Research/99 records unresolved profile lease fencing, ordered persistence, reward/return durability, gameplay services, client experience, map content, production setup, monetization, operations and playtest entry.
- Research/100 records that the HUD system, generated asset briefs, animation blueprint and AudioController are primarily design/prototype artifacts, not integrated or tested game assets.

**Revalidation rule:** These are baseline observations, not permanent assumptions. Before implementation on any branch, fetch the current source tree and inspect current branch/commit state. Some parallel work may have changed these files since the reviewed baseline.

## 4. Resolve the six-place topology before place-specific implementation

The phrase "six empty places connected in two of them" is not enough to establish architecture. Inspect the actual Creator Hub universe and Studio place list and create a Source Truth Packet containing:
- universe/experience identity and owner;
- all six place names, PlaceIds, published/unpublished status and start place;
- which places are connected in Studio and what "connected" means operationally;
- intended responsibility for each place (lobby, shared reserved match runtime, staging, test sandbox, etc.);
- current contents and whether each is truly empty;
- teleport permissions/configuration and private/reserved server behavior;
- which map environments are runtime models inside a shared match place versus separate places;
- authoritative source path and Rojo project mapping for each deployed place.

Do not assume one place per map. The existing design intent describes five map environments; the runtime currently supports only two map keys. Prefer a shared match runtime with server-loaded map models if that is the approved architecture, but do not finalize this until the actual six-place topology and owner intent are inspected.

Deliverable: `Research/Source Truth Packet - Six Place Topology.md` with a place matrix and a clear diagram. No fabricated PlaceIds; mark unavailable values as blocked.

## 5. Recommended build strategy: one complete vertical slice

Do not build six hollow shells or many disconnected services in parallel. First deliver one representative end-to-end match that can be entered, played, completed and returned from.

**Recommended representative slice:** Hollow Forest + Warden/Threat Controller + Survivor loop, because this exercises the central asymmetric survival fantasy and has existing map/threat design material. This is a recommendation, not a new owner-approved map ranking. If source reconciliation shows another approved slice is already more complete, choose the most complete representative slice and record the reason.

Required journey:
1. Player joins the lobby and receives a valid authoritative lobby snapshot.
2. Matchmaking forms a valid roster; players cannot choose their role.
3. Server assigns Survivor/Threat roles under the approved fairness/history policy.
4. Match admission verifies durable transfer record and profile readiness.
5. MatchPlace loads one validated map manifest and server-owned map model.
6. Survivors gather resources, manage inventory, complete objectives, craft/build/use shelter and coordinate.
7. Threat player uses readable, counterable, server-authoritative abilities.
8. Hazards and disaster pressure escalate according to approved match policy.
9. Players can individually reach a valid escape outcome; defeat/survival outcomes are resolved consistently.
10. Server creates immutable match results and durable reward obligations.
11. Rewards are granted idempotently; the player is returned to the correct lobby destination.
12. Rejoin, disconnect, partial teleport, server shutdown and retry cases do not duplicate rewards or corrupt profiles.

A slice is not complete if it uses mocked success for a core action, bypasses persistence, grants client authority, or omits results/return.

## 6. Forward and backward workstreams

Run two coordinated lanes against the same dependency map. Both must write evidence and code to organized repository paths, but neither may create competing canonical ownership.

### Lane F — forward foundation to gameplay
1. Source Truth Packet and clean baseline.
2. Place topology / project mappings / startup configuration.
3. Persistence and session ownership.
4. Matchmaking, transfer and arrival admission.
5. Role assignment and match runtime composition.
6. Map loading and validated map manifest.
7. Core gameplay transactions/services.
8. Client snapshot/intent architecture and screens.
9. Progression, quests, cosmetics and economy.
10. Operations and production hardening.

### Lane B — backward from player acceptance
1. Define the playable-match acceptance trace and evidence required at each step.
2. Specify results, reward plan, grant ledger and return obligations.
3. Specify extraction/defeat outcomes and match terminal states.
4. Specify threat counterplay, hazard telegraphs and objective pacing.
5. Specify map routes, objective dependency graph, resources, shelters and extraction.
6. Specify player-facing HUD, input, feedback, camera, animation, audio and accessibility.
7. Derive exact service APIs, snapshot fields, intent schemas and ownership from those player actions.
8. Feed missing prerequisites to Lane F as explicit dependencies, not duplicate implementations.

**Integration lead:** one owner/agent maintains the canonical dependency register, integration branch, file ownership map and merge order. Parallel agents may own disjoint modules/specs/assets; no two agents should independently edit the same canonical file without an explicit handoff.

### Parallelization / swarm discipline
- Parallelize research, contract review, map design, client screen specifications, asset briefs and independent service modules only where dependency boundaries are explicit.
- Keep one canonical integration branch per coherent implementation wave; use short-lived, narrowly scoped branches/PRs.
- Prior project audit noted a large overlapping draft-PR surface (36 draft PRs at that audit). Re-inventory before opening more PRs; consolidate duplicates and stale branches instead of multiplying them.
- Require every task to state: owner, files owned, upstream contract, output, acceptance evidence, blockers, and integration target.
- Do not let multiple agents independently redefine role policy, persistence ownership, match-record ownership, economy policy or map identity.
- Keep the vault and source repository synchronized by matching document paths and commit evidence. A successful GitHub sync verifies that sync action, not Studio state or audit certification.

## 7. Platform engineering rules confirmed by Roblox Creator Hub research

These are implementation constraints to cross-reference in code review. Official documentation can change; re-check the relevant API docs when integrating.

### Teleport and trust boundaries
- `TeleportService:TeleportAsync()` is server-only. Clients request an action through a validated remote; the server owns the teleport.
- Handle both synchronous/pcall failures and `TeleportService.TeleportInitFailed`, including attempt correlation and same-destination retry semantics where appropriate.
- Reserved-server identifiers must be generated/controlled server-side. Persist/reconcile the chosen destination so retries do not accidentally split a match across servers.
- Teleport data is client-visible and can be spoofed; treat it as routing/context hints, never as authority for currency, inventory, role, rewards, roster membership or match state. Verify sensitive state through server-side durable records.
- Studio teleport limitations mean reserved-server and production teleport behavior must be validated in a published test experience / Roblox client workflow, not inferred from a local Studio run alone.

Official references:
- https://create.roblox.com/docs/projects/teleport
- https://create.roblox.com/docs/reference/engine/classes/TeleportService
- https://create.roblox.com/docs/projects/teleport-private-servers

### DataStore correctness
- Serialize operations per profile/key; retries must preserve order so an older delayed write cannot overwrite a newer state.
- A failed write response does not prove that the backend did not commit. Model unknown outcomes and reconcile with durable operation IDs/fingerprints before retrying non-idempotent grants.
- Prefer `UpdateAsync` where writes depend on current value or can race across servers; its transform callback must not yield.
- Implement session ownership/fencing so stale servers cannot continue mutating a profile after a new server acquires it.
- Respect request budgets, throttling and retry limits; use bounded exponential backoff with jitter for transient errors, not unbounded retry loops.
- Persist critical reward obligations independently of the Player instance lifetime.

Official references:
- https://create.roblox.com/docs/cloud-services/data-stores
- https://create.roblox.com/docs/cloud-services/data-stores/best-practices
- https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits
- https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing

### Audio architecture
- Roblox currently discourages legacy `Sound`, `SoundGroup` and `SoundEffect` patterns in favor of the modular Audio API object graph for new robust audio work.
- The vault AudioController prototype must not be copied into production unchanged. Reconcile routing, mix ownership, threat privacy, finite-value validation, overlap-safe ducking, polyphony, cleanup and cue lifecycle first.
- Audio must be presentation only; server-confirmed state drives cues. Threat distance must not expose hidden exact positions.
- Every critical cue must have visual/text/caption equivalents and settings must support reduced audio.

Official references:
- https://create.roblox.com/docs/audio/objects
- https://create.roblox.com/docs/sound/groups

## 8. Security, authority and idempotency invariants

Every implementation task must preserve these invariants:
- Server is authoritative for roles, match phases, objective completion, resources, inventory ownership, crafting, shelter state, combat damage, Threat abilities, hazards, extraction eligibility, XP/currency, cosmetics ownership and purchases.
- Clients submit intents, not outcomes. Validate type, shape, bounds, ownership, distance, line of sight, phase, cooldown, rate and state transition on the server.
- Remote payloads are bounded, versioned and schema-validated; reject unknown/extra fields where the contract requires strictness.
- Every non-idempotent transaction has a durable unique operation identity/fingerprint and duplicate/retry behavior.
- Teleport payloads and client snapshots are not durable truth.
- Cosmetic products must not change hitboxes, silhouettes, speed, health, resources, crafting, concealment or tactical information.
- Monetization receipt grants must remain idempotent and recoverable; kill switches can stop new prompts but must not make previously purchased products impossible to resolve.
- No hidden threat location leak through audio, HUD, map, animation, remotes or client-side distance calculations.

## 9. Map completion standard

The five maps must be treated as authored gameplay spaces, not just visual backdrops. Each map needs:
- versioned runtime manifest and map identity;
- authored geometry, lighting, materials, soundscape and landmarks;
- spawn validation and safe spawn separation;
- objective dependency graph with required/optional branches;
- resource node registry, quantities and respawn policy;
- shelter footprints, integrity/state, protected corridors and repair/build rules;
- threat routes, line-of-sight and counterplay spaces;
- hazard/disaster zones, telegraphs, escalation and recovery windows;
- extraction marker, valid approach route and per-player escape rules;
- interaction registry bound to server-validated adapters;
- mobile navigation/readability and streaming/performance budget;
- map-specific encounter pacing and audio/visual identity;
- manifest validation and a source-to-Studio asset inventory.

Forgotten Valley and Hollow Forest YAML/design drafts are not runtime-ready until authored models, exact folders/parts, manifests and server loaders agree. Expand the map registry to all five only alongside verified content; do not add names that cannot load.

## 10. Client and feel standard

Client implementation is a complete product layer, not an optional polish pass:
- one explicit ClientBootstrap and shared contract layer;
- snapshot store and intent gateway with versioned schemas;
- screen router and the 17-screen inventory in Research/95;
- Survivor HUD and Threat Controller command HUD with contextual interaction feedback;
- lobby/matchmaking/map vote, match HUD, objective board, inventory, crafting, shelter, threat, extraction, results/rewards, progression/quests, cosmetics/store and settings flows;
- keyboard, touch and gamepad semantic parity;
- camera/movement tuning, hit/interaction feedback, animation interruption/recovery and reduced-motion support;
- text scaling, contrast, localization readiness, captions and visual equivalents;
- no optimistic UI that falsely confirms a server-authoritative action before confirmation.

Playtester feel depends on responsiveness, clarity, readable counterplay, fair pacing and reliable end-to-end loops—not simply visual polish.

## 11. Progression, quests and cosmetic economy

Carry forward the approved design direction:
- Players earn progression currency through passive play and leveling; daily and weekly quests are important earn sources.
- Cosmetic developer products should be purchasable with earned in-game currency as well as Robux.
- The earned-currency price target is roughly 100 times the Robux-equivalent price; tune earn rates and quest cadence so the economy is not trivial.
- Levels should provide understandable milestones and reward pacing.
- Cosmetics are noncompetitive and do not change gameplay capability or tactical readability.
- Keep product concepts, owner approval, actual Creator Hub identifiers, receipt processing and runtime grant implementation as separate states.
- Never infer that a product brief or ranked idea bank is an approved/shippable product. Existing ranking integrity review says large ideation banks are discovery inventories, not measured preference rankings.

Before implementation, reconcile exact approved values and item lists against the canonical worksheet/approval register. Where a value is not approved, mark it TBD and block the dependent production catalog rather than inventing it.

## 12. Visual/audio/animation production direction

Use the existing HUD design system, Asset Pack 001, animation blueprint, map beat sheets and product specification packs as inputs, not as proof of shipped assets.

Production sequence:
1. Lock one vertical-slice map's visual target and lighting reference.
2. Produce representative hero assets (lobby landmark, map landmarks, threat identity, objective interaction, extraction tableau, defeat/result mnemonic).
3. Integrate one representative survivor movement set and Warden/Threat attack language.
4. Produce the core audio cue family with caption/visual event mapping.
5. Validate silhouette, mobile readability, low-graphics behavior, mono audio, reduced motion/audio and performance.
6. Expand to all maps and cosmetics after the style and technical pipeline is stable.

Do not upload placeholder IDs or use unlicensed/copyright-infringing material. A written brief, generated concept image or prototype module is not an integrated Roblox asset.

## 13. Verification and playtester gates

Research/101 remains the current playtester NO-GO. The project should not claim a pass until evidence exists for a complete build.

Minimum internal acceptance evidence for the first vertical slice:
- source compiles/builds with the correct Rojo mappings;
- all startup dependencies resolve and shutdown is bounded;
- role assignment and complete match lifecycle work;
- map manifest validates and all referenced instances exist;
- server-authoritative resource/objective/crafting/shelter/combat/threat/hazard/extraction actions work;
- profile, match record, rewards and return survive retries/unknown outcomes;
- reconnect/disconnect/partial teleport/server shutdown do not duplicate or lose obligations;
- client flows work on keyboard, touch and gamepad;
- no critical exploit or hidden-information leak;
- performance is acceptable on target devices;
- visual/audio assets are integrated and accessibility equivalents exist;
- a complete match can be played from lobby to results and return without operator intervention.

Only after this evidence should the owner open human playtesting under the canonical playtest authorization process. Research/99's formal gate and owner approval remain the authority for that release decision. The current implementation-now direction does not itself waive the final playtest gate.

## 14. Immediate next actions

| Priority | Action | Deliverable / done condition |
|---|---|---|
| P0 | Reconcile current branches, PRs and latest source commits | Clean baseline and ownership/branch inventory; resolve overlapping draft PRs |
| P0 | Obtain read-only Roblox Studio MCP access and inspect all six places | Verified Source Truth Packet with actual place IDs, hierarchy and topology |
| P0 | Reconcile approved policies and numeric values | Approval register references for role, disconnect, victory, reward, map, economy and persistence policies |
| P0 | Select vertical-slice target and freeze its scope | One slice dependency graph and acceptance trace |
| P0 | Complete MatchPlace composition and startup ownership | Bootstrap starts the complete dependency graph in deterministic order |
| P0 | Complete persistence/transfer/results/reward/return durability | Durable end-to-end lifecycle contracts and source implementation |
| P1 | Complete the slice's server gameplay systems and map model | Playable authoritative survival loop in one map |
| P1 | Complete client/shared flow for the slice | End-to-end player-facing loop with accessibility and device parity |
| P1 | Integrate representative visual/audio/animation assets | Verified audiovisual baseline for independent review |
| P1 | Expand validated map pipeline to remaining four maps | All five maps load through one manifest contract |
| P2 | Complete progression, quests, cosmetics, receipts and support | Approved, recoverable non-pay-to-win economy |
| P2 | Production operations, analytics, privacy and compliance | Operational readiness sign-off |
| P2 | Run approved verification and open human playtest | Explicit owner authorization and evidence-backed acceptance |

## 15. Source/vault synchronization and change-control rules

- Keep this plan in the vault and a matching copy in the game source repository's `Research/` folder.
- When implementation changes a contract, update the canonical spec first or in the same change set, then update dependent source and tests/verification evidence.
- Every meaningful code change should reference its contract, owner decision, source commit and acceptance evidence.
- Use one active integration branch per implementation wave; avoid creating duplicate branches for the same work.
- Keep feature branches short-lived and open focused PRs. Do not merge overlapping or unreviewed changes merely to show activity.
- Successful GitHub synchronization proves the repository update succeeded; it does not prove Obsidian local cache state, Studio integration, runtime behavior or audit certification.
- Preserve source provenance: distinguish approved decision, design draft, generated asset, source implementation, integrated Studio asset, runtime verified and human-playtested states.

## 16. What is explicitly not claimed

As of this document:
- the six Roblox places have not been inspected in Studio;
- no Roblox Studio MCP connection was available in the session;
- no new game scripts were inserted into Studio;
- no runtime tests, human playtests, audio audition or performance measurements were conducted;
- no map models or audiovisual assets were verified as integrated;
- no production PlaceIds/ProductIds/PassIds were supplied;
- no playtester acceptance pass has been achieved.

This is a direction and implementation-control document, not a release certificate.

---

## 17. Official Roblox references reviewed

- Teleport between places: https://create.roblox.com/docs/projects/teleport
- TeleportService API: https://create.roblox.com/docs/reference/engine/classes/TeleportService
- Teleport to private servers: https://create.roblox.com/docs/projects/teleport-private-servers
- Data stores: https://create.roblox.com/docs/cloud-services/data-stores
- Data store best practices: https://create.roblox.com/docs/cloud-services/data-stores/best-practices
- Data store errors and limits: https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits
- Player data and purchasing: https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing
- Audio objects: https://create.roblox.com/docs/audio/objects
- Sound groups (legacy comparison): https://create.roblox.com/docs/sound/groups


## 18. Creator Dashboard inventory — owner-confirmed place registry

**Captured:** 2026-12-27, from the owner's live Creator Dashboard URLs.  
**Experience / Universe ID:** `10796067101`  
**Evidence level:** Place names and PlaceIds were supplied directly by the owner through the configuration URLs. Intended purposes are owner-stated where noted; the actual contents, start-place setting, publication state and Studio hierarchy remain uninspected.

| # | Place name | PlaceId | Current owner-stated purpose |
|---:|---|---:|---|
| 1 | RUINED SEASON | `129601452026814` | Main experience |
| 2 | The Forgotten Valley | `70709548992582` | Production map |
| 3 | Ashglass Foundry | `79242835386204` | Production map |
| 4 | Rookery Fairgrounds | `87346987472056` | Production map |
| 5 | The Hollow Forest | `120385527717327` | Production map |
| 6 | Cinderline Ridge | `132106697538411` | Production map |
| 7 | Unnamed place | `139728225757664` | Future map placeholder; do not include in current rotation |
| 8 | Unnamed place | `140712902552672` | Future map placeholder; do not include in current rotation |

**Correction to earlier topology assumptions:** The live Creator Dashboard inventory contains **eight places**, not six. The five named map places plus the main experience and two future-map placeholders make up the complete owner-reported registry. The earlier six-place Source Truth Packet deliverable must be renamed/reframed as an **eight-place** inventory. Do not infer that each map is a separately deployed gameplay runtime: verify whether map places are standalone destinations, development containers, or correspond to map assets loaded by a shared MatchPlace. Do not assume that the main experience is the configured start place until verified.

**Configuration URLs:**
- RUINED SEASON: https://create.roblox.com/dashboard/creations/experiences/10796067101/places/129601452026814/configure
- The Forgotten Valley: https://create.roblox.com/dashboard/creations/experiences/10796067101/places/70709548992582/configure
- Ashglass Foundry: https://create.roblox.com/dashboard/creations/experiences/10796067101/places/79242835386204/configure
- Rookery Fairgrounds: https://create.roblox.com/dashboard/creations/experiences/10796067101/places/87346987472056/configure
- The Hollow Forest: https://create.roblox.com/dashboard/creations/experiences/10796067101/places/120385527717327/configure
- Cinderline Ridge: https://create.roblox.com/dashboard/creations/experiences/10796067101/places/132106697538411/configure
- Future map placeholder 1: https://create.roblox.com/dashboard/creations/experiences/10796067101/places/139728225757664/configure
- Future map placeholder 2: https://create.roblox.com/dashboard/creations/experiences/10796067101/places/140712902552672/configure

**Next required verification:** For each place, inspect its Creator Dashboard status and open it in Studio. Record whether it is published, whether it is the start place, its actual hierarchy and scripts, and whether it contains a map model or runtime systems. Keep the two placeholders out of production routing and map rotation until explicitly commissioned.


## 19. Owner-directed GitHub-first implementation and manual Studio import

**Owner direction, 2026-12-27:** implement and organize the game in GitHub first. The owner will manually copy the completed source into Roblox Studio after repository implementation is ready. Rojo is not a required dependency for this workflow.

The owner opened RUINED SEASON (PlaceId 129601452026814) in Roblox Studio and reported that the visible service hierarchy was empty. Screenshots show the default Baseplate/SpawnLocation and standard service roots. This is evidence for the opened place only; it does not establish the contents of the other seven places. GitHub source remains separate from the Studio place until manually imported.

New import-control artifacts:
- StudioImport/README.md — manual import rules, exact current source-to-service mappings, blockers and release procedure.
- StudioImport/ImportManifest.json — machine-readable structural reference for the eight owner-confirmed places and the two current runtime mappings. Its status is explicitly not release authorization.

The current lobby mapping is ServerScriptService/Afterlife/WaitingRoomBootstrap.server.lua plus ServerScriptService/Afterlife/Services. The current MatchPlace mapping is ServerScriptService/MatchPlaceBootstrap.server.lua plus ServerScriptService/AfterlifeServices. These are separate runtime destinations and must not be combined into the same place. The actual lobby and MatchPlace IDs remain unresolved; the five named map places must not be assumed to be runtime destinations or map asset containers without owner confirmation.

**Implementation permission:** source implementation and repository changes are now authorized. This supersedes earlier documentation-only execution boundaries for GitHub source work. It does not authorize publishing, production configuration, policy invention, live Studio edits, or human playtesting. Use tests and static checks where feasible; report what was actually executed. Do not mark a gate complete based only on a commit.


## 20. Owner correction — Codex owns Studio deployment

**Owner clarification, 2026-12-27:** the owner will not manually copy code into Roblox Studio. Codex is responsible for both repository implementation and Studio deployment/configuration through a working Roblox Studio MCP/integration. The intended end state is a complete implementation deployed and verified in the appropriate Studio places, not merely a finished GitHub repository.

The StudioImport guide and manifest are corrected accordingly. The import guide is now a Codex deployment contract, not a manual owner procedure. Codex must verify its live Studio integration, target place IDs, existing hierarchy, deployment result and runtime tests. If the integration is unavailable, Codex must report the blocker and continue repository-side work; it must not claim Studio changes or transfer manual copying responsibility to the owner.

The owner remains the approval authority for unresolved production topology, policy/economy decisions, publishing and other explicitly owner-gated changes. Codex may implement approved design decisions and propose unresolved choices, but must not invent production identifiers or publish without authorization.


## 21. Updated implementation evidence — current PR stack reconciliation

**Rechecked:** 2026-12-27, against the active GitHub branch and open draft PR descriptions. PR descriptions are evidence of proposed source changes and author-reported static checks, not proof that tests ran or that changes are merged.

### Latest significant work discovered

- **PR #56 — OD-069 matchmaking continuation:** reports a durable global queue worker, whole-party admission, existing-Forming-match fill, Phase-A MatchRecordRepository porting, TeleportInitFailed attempt correlation, LaunchUnknown handling and per-player retry semantics. It explicitly says dispatch outbox consumption / composite MatchId transfer remains incomplete; production PlaceIds are zero sentinels; all five maps remain RuntimeReady=false; production queue client controls and full MatchPlace gameplay composition remain incomplete. Its 58 test cases are authored/registered but not executed.
- **PR #54 — objective interaction and inventory:** adds server-observed ProximityPrompt validation and match-local atomic inventory transactions. It explicitly says neither is constructed by MatchPlaceBootstrap; InventoryService requires an approved ItemCatalog and InventoryRules; ResourceService, CraftingService, ShelterService, MovementValidator, individual escape and client feedback remain missing; map markers/templates are absent; no Luau or Studio verification is claimed.
- **PR #53 — all-five map readiness gate:** requires every catalog map to be runtime-ready before MatchPlace admission. Correct fail-closed behavior, but no maps are made runtime-ready by the gate itself.
- **PR #50 — MatchPlace P0 composition contract:** defines composition/lifecycle ownership and test requirements; the contract is not the composition root.
- **PR #51/#52 — MatchRuntime admission/departure fixes:** address roster departure races and disconnect retry idempotency, but depend on the broader stack and have no Studio execution evidence.
- **PR #32 — party continuity:** contains a material policy conflict. Its description permits a party member to be the sole human Threat Controller. PR #56 says canonical OD-067 requires premade parties to be Survivor-only and OD-070 is absent from the canonical Obsidian owner-decision register. Do not merge or implement the conflicting OD-070 behavior until the owner-decision register resolves it. OD-069 no-player-role-choice remains binding.
- The active branch has a substantial stack of draft PRs. Do not create another parallel foundation branch or merge child PRs out of dependency order. Reconcile the stack and choose one integration lead.

### Immediate coding implications

1. The queue worker's durable dispatch outbox needs a safe consumer and composite MatchId transfer model only after the explicitly deferred Phase-A migration is reviewed and accepted. Do not invent a new durable key shape.
2. Complete MatchPlace composition against the P0 contract, with all constructor dependencies explicit, startup ordered, fail-closed readiness, and reverse-order unwind.
3. Port ObjectiveInteractionAdapter and InventoryService into composition only after ItemCatalog, InventoryRules and MovementValidator contracts are implemented and approved.
4. Build the missing gameplay service layer: Resource, Crafting, Shelter, Threat, Combat and SurvivorState. Keep all state mutations server-authoritative and transactionally consistent.
5. Complete individual escape, disconnect outcomes, immutable results, reward obligations, retry/reconciliation and return-to-lobby orchestration as one terminal lifecycle.
6. Replace provisional map identity-only entries with five authored, versioned, validated runtime manifests and matching server-owned templates. The five-map readiness gate must stay closed until all five pass.
7. Complete production lobby queue controls and match client UI; then implement match HUD, role-specific interfaces, feedback, accessibility and mobile/controller support.
8. Execute registered tests, add missing integration/fault-injection tests, run Luau analysis, then validate in Studio and a published staging universe. Static assertions are not runtime proof.

## 22. Roblox platform research delta — security, persistence, queues and audio

Official Creator Hub sources reviewed:
- Security tactics: https://create.roblox.com/docs/scripting/security/security-tactics
- Client-server boundary: https://create.roblox.com/docs/scripting/security/client-server-boundary
- Network ownership and movement validation: https://create.roblox.com/docs/scripting/security/network-ownership
- DataStore best practices: https://create.roblox.com/docs/cloud-services/data-stores/best-practices
- MemoryStore overview: https://create.roblox.com/docs/cloud-services/memory-stores
- MemoryStore best practices: https://create.roblox.com/docs/cloud-services/memory-stores/best-practices
- DataStore vs MemoryStore: https://create.roblox.com/docs/cloud-services/data-stores-vs-memory-stores
- MessagingService API: https://create.roblox.com/docs/reference/engine/classes/MessagingService
- Audio objects: https://create.roblox.com/docs/audio/objects
- Server authority model: https://create.roblox.com/docs/projects/server-authority

### New implementation constraints

- Treat every client-originated value as attacker-controlled. Validate type, structure, bounds, permission, phase, ownership, distance, timing and rate on the server.
- ProximityPrompt activation is an untrusted client-triggered event. Validate server-side enabled/intent state, character state, server-observed distance, line of sight where required, cooldown and rate. A prompt attached to an unanchored client-owned assembly can be moved to bypass naive distance checks; anchor or otherwise server-control interaction anchors and validate movement/ownership assumptions.
- Character physics/network ownership is a separate trust boundary. A distance check alone is insufficient when client-owned character position can be manipulated. Implement MovementValidator against server-observed movement history, plausible displacement/velocity and teleport exceptions, or explicitly evaluate Roblox server-authority movement for the project's combat requirements. Do not silently assume server authority is enabled.
- Use DataStore UpdateAsync for concurrency-sensitive durable state. Transform callbacks must be deterministic, bounded and non-yielding. Serialize operations per key, preserve retry order, use bounded exponential backoff with jitter, and reconcile ambiguous write outcomes by durable operation identity.
- Use MemoryStore for ephemeral high-throughput matchmaking coordination, leases and transient queue state—not player profiles, permanent match results or reward ledgers. Expiration is a safety mechanism, not a substitute for durable recovery.
- MessagingService delivery is best effort and limited; use it only as a wake-up/notification mechanism. The durable queue repository remains authoritative and workers must poll/reconcile after missed notifications.
- Roblox's modular Audio API is preferred for new work over legacy Sound/SoundGroup/SoundEffect patterns. Design the sound graph, routing, emitters/listeners, effects, privacy and cleanup explicitly. Keep gameplay authority out of audio and provide visual/text alternatives for critical cues.
- Evaluate the server-authority model for movement/combat, but do not enable it as a speculative quick fix: compatibility, prediction, physics ownership and latency behavior require a dedicated prototype and tests.

## 23. Maximum-parallel implementation directive for Codex

This is a task allocation plan, not a claim that parallel agents have already run. Codex is the implementation/deployment owner. It should use isolated worktrees/branches and one integration lead, with no concurrent edits to the same canonical files.

### Backward lane — acceptance-first (start immediately)

**B0 — terminal lifecycle and fault model**
- Own: result schema, terminal states, per-player escape outcome, disconnect policy integration, reward obligations, return ledger, retry/reconciliation and shutdown handoff.
- Output: acceptance trace, failure matrix, deterministic fault-injection tests and missing-module implementation.
- Dependencies: approved OD decisions and existing result/reward aggregate contracts.
- Gate: no duplicate grant, no lost return obligation, no false success on unknown write.

**B1 — map/gameplay acceptance**
- Own: five map manifests, objective/resource/shelter/extraction crosswalk, one-survivor traversal and threat counterplay acceptance.
- Output: per-map route graph, objective DAG, authored-marker registry, spawn/safety checks, manifest validator and runtime-ready evidence.
- Dependencies: canonical five-map identity and authored map briefs; numeric tuning remains owner-gated where not approved.
- Gate: all five maps satisfy the same required schema and pass structural + physical traversal review.

**B2 — client/player journey**
- Own: lobby queue recovery/status/cancel, match HUD, role reveal, objective/inventory/crafting feedback, results and requeue screens.
- Output: client contracts, snapshot/intent schemas, UI state machine, accessibility and input coverage.
- Dependencies: server contracts from F-lane and approved role/map policies.
- Gate: every server-authoritative transition has readable pending/success/failure feedback; no client-side authority.

**B3 — security/reliability review**
- Own: threat model for every remote, prompt, purchase, movement action, persistence mutation and cross-server operation.
- Output: abuse cases, rate-limit matrix, movement validation design, idempotency/replay tests, datastore/queue fault matrix.
- Dependencies: current source and B0/B1/F-lane contracts.
- Gate: no trust boundary depends on client enforcement or best-effort messaging for durable correctness.

### Forward lane — foundations to integrated runtime

**F0 — PR/branch reconciliation**
- Re-inventory open draft PRs and base/head relationships; identify canonical stack order and overlapping files. Resolve the OD-067/OD-070 conflict through the owner decision register. Do not merge out of order.
- Output: one dependency graph, integration branch, file ownership map and merge sequence.

**F1 — matchmaking completion**
- Finish dispatch consumption and composite MatchId transfer only after Phase-A record shape is reviewed and migration is approved. Preserve LaunchUnknown and per-player attempt semantics. Wire queue UI only to authoritative snapshots and server actions.
- Gate: multi-lobby/multi-server dispatch, partial teleport failure and restart recovery tests.

**F2 — MatchPlace composition**
- Implement the actual composition root from PR #50 contract. Construct every required provider/service exactly once, inject dependencies explicitly, enforce startup readiness and reverse-order teardown.
- Gate: structural dependency audit and deterministic composition tests; no mock success for production paths.

**F3 — gameplay services**
- Implement MovementValidator, ResourceService, CraftingService, ShelterService, ThreatService, CombatService and SurvivorStateService. Integrate ObjectiveInteractionAdapter and InventoryService after their required catalogs/rules exist.
- Gate: server authority, transaction idempotency, exploit tests and cross-service invariants.

**F4 — map runtime**
- Author/validate all five maps and connect versioned manifests to server-owned templates. Keep RuntimeReady false until physical assets and all runtime dependencies pass.
- Gate: all-five readiness test plus Studio traversal/performance checks.

**F5 — client, progression and commerce**
- Finish production lobby and match clients, progression/quests, cosmetic catalog, shop assets and entitlement/reward recovery. Preserve noncompetitive cosmetics and approved economy direction.
- Gate: mobile/controller/accessibility review, purchase sandbox and receipt recovery.

**F6 — staging, observability and release**
- Add operational dashboards/logging, DataStore budget and failure telemetry, matchmaking queue health, rollback/migration controls and release runbooks.
- Gate: published staging multiplayer test, fault injection, performance budgets, security review and explicit owner release approval.

### Swarm execution rules

- Parallelize B0–B3 and F0–F4 only after file ownership and dependency contracts are recorded. A lane may specify an API before its provider exists, but must not create competing implementations.
- One integration lead owns MatchPlaceBootstrap, canonical readiness gates, project mappings and merge order.
- Use separate branches/worktrees for B0, B1, B2, B3, F1, F3, F4 and F5; keep F0/F2 integration-lead owned.
- Every PR must state exact files owned, upstream base SHA, contract references, test commands actually executed, unexecuted checks and remaining blockers.
- Never describe authored tests as passing tests. Never describe static review as Luau analysis or Studio verification.
- No merge to main, production publishing, live commerce enablement or production data migration without explicit release authorization.
- Continue repository work if Studio MCP is unavailable, but report Studio deployment as blocked; do not hand deployment work to the owner.


## 24. B3 movement-trust source implementation and current gates — 2026-12-27

Draft PR [#57](https://github.com/enginejank-arch/Afterlife/pull/57) adds `MovementValidator.lua` on a child branch of PR #54 and changes ObjectiveInteractionAdapter to require movement trust before objective progress. It adds eight authored deterministic policy tests, not executed tests. The child branch is not merged and is not a live deployment.

The validator uses server-observed character root samples, an injected server-owned horizontal movement policy and a leaky-bucket burst reserve. It does not use client-replicated Humanoid.WalkSpeed as an authority; it does not invent movement values; vertical movement needs a separate state-aware model; observation gaps and unavailable policies fail closed; authorized exemptions and resets are server-only; no kick/ban is automatic. Roblox's current guidance and project-specific cross-reference are captured in Research/104.

Immediate blockers:
- MatchPlaceBootstrap does not construct/inject MovementValidator or ObjectiveInteractionAdapter.
- No approved policy supplies movement limits for Survivor/Threat states, sprint/crouch/downed/carried/slowed/knockback/ability travel/respawn/spectator.
- No automated test runner, Luau validation, Studio verification or staging multiplayer evidence exists for this slice.
- PR #54/#57 remain draft and must be reconciled into the single integration branch with correct stack order.

Next order: continue B3 trust propagation into each spatially sensitive gameplay mutation; in parallel implement ResourceService from Research/57 and /89 without guessing item yields or respawn settings; proceed to CraftingService; begin B2 client journey acceptance review; keep F2 MatchPlace composition and B0 result/reward/return integrity as release blockers. The current session has GitHub operations but no Codex launch or Roblox Studio MCP action, so no live deployment is claimed.


## 25. F3 ResourceService implementation and production manifest gap — 2026-12-27

Draft PR [#58](https://github.com/enginejank-arch/Afterlife/pull/58) adds the match-local atomic ResourceService on a child of PR #57 and PR #54. It requires a production-ready map/resource manifest, resolves live anchored/queryable node markers under the active map, validates MovementValidator trust and server-derived range/LOS/context, claims each generation before a stable InventoryService transaction, retains claims under uncertain outcomes, and emits ResourceCollected through a stable idempotency ID. Fifteen schema cases are authored, not executed.

The five-map authoring stack is not directly compatible with the runtime API:
- PR #21 manifest YAML resource nodes are `nodeId/itemId/regionId` with `yield` and `respawn` still TBD.
- PR #34 compiler output is `Resources[]: ResourceId/RegionId/ItemIds`; it does not emit concrete node-instance IDs, output quantities, phases or interaction ranges.
- Greybox resource markers remain PrototypeOnly/TBD.
- Compiler MapVersion is string-valued; the current InventoryService context is integer-valued.

No direct conversion or balance guess is permitted. A compiler/resource adapter must emit the versioned enriched production node manifest, with explicit owner-approved quantities and map identity. ResourceService fails closed unless manifest status/readiness/numeric tuning/purpose/version bundle are production-approved.

Next unblocked forward slice: CraftingService over InventoryService's atomic transaction, with BeginCraft as a non-mutating preview and CommitCraft as one stable-ID transaction. Timed reservations remain deferred until expiry, cancellation and recovery semantics are approved. Continue B3 trust propagation, F2 MatchPlace composition, B0 lifecycle and B2 client acceptance in parallel. See Research/105.


## 26. CraftingService implementation and competing integration stack — 2026-12-27

Draft PR [#60](https://github.com/enginejank-arch/Afterlife/pull/60) adds a read-only InventoryService transaction preview and V1 CraftingService. BeginCraft previews; CommitCraft revalidates and performs one stable-ID atomic input/output transaction; status reconciliation is same-ID, pre-commit cancellation consumes nothing, and committed craft events use the same idempotency key. Eighteen authored tests are not registered or executed. The branch fails closed until the recipe catalog, item rules, station definitions and policies are production-approved.

Source review corrections: GetCraftStatus on a Ready preview is read-only and cannot start a craft; duplicate ClientRequestId is rechecked after potential yields; Initialize handles the readiness tuple correctly.

PR #59 provides a parallel GameplayCatalog/MapResourceDefinitionCompiler and a second ResourceService/ObjectiveInteractionAdapter implementation on another MatchPlace composition stack. It is not directly compatible:
- recipe compiler emits a keyed dictionary and lacks the required role/station/operation-schema policy;
- MapVersion is string on that stack, integer in InventoryService/CraftingService branch;
- ResourceService initialization and node-marker/output contracts differ materially;
- GameplayCatalog remains OwnerReviewRequired/RuntimeReady=false.

Do not overlay same-name modules or merge the stacks in arbitrary order. The next integration task is a reviewed canonical service contract and version migration that combines map compiler IDs and ItemCatalog normalization with stable operation idempotency, explicit MovementValidator trust, and the MatchPlace composition root. See Research/105 and Research/106.

Next backward/fwd workorder: ShelterService server-owned CanPlace → ReservePlacement → CommitPlacement with stable PlacementRequestId, one BuildableKit consumption, idempotent structure creation and a linked compensation obligation only after definitive failure. Keep unresolved writes pending; never compensate a Pending/Unavailable operation. Continue B0/B2 acceptance and full MatchPlace composition.


## 27. ShelterService placement, repair, damage and B2/B0 next lane — 2026-12-27

Draft PR [#61](https://github.com/enginejank-arch/Afterlife/pull/61) adds server-owned ShelterService placement reservations, one-time BuildableKit consumption, idempotent structure creation, compensation on definitive create rejection, registered-source structure damage and RepairToken/health-revision repair operations. Pending/Unavailable writes retain their operation locks; same request/effect IDs replay. Twenty tests are authored only, not executed. The production BuildableManifest/world adapters, structure templates, repair range metadata, ItemCatalog/Rules and MatchPlace composition remain blocked. See Research/107.

Next backward lane is B2 client journey acceptance and B0 terminal lifecycle: reconcile client/server remote schemas, request IDs, immutable snapshots, pending polling, inventory revisions, role/phase gates, queue cancel/recovery, individual escape, disconnect, results/rewards/return and shutdown/rejoin. The client must display Pending/Unavailable distinctly and never predict authoritative inventory/structure commits.

PR #59 remains a separate integration branch with incompatible catalog output, duplicate service implementations and string MapVersion. The PR #54→#61 stack is not ready for shared bootstrap merge until a single canonical service/API/version contract is chosen.
