# AFTERLIFE — Serial Story Content Architecture and Retained Audience Design

Date: 2026-12-26  
Game source baseline: `enginejank-arch/Afterlife` `main` at `26d25ae9ab95df2afa58d5583ca7926c89ec6d0a`  
Research reviewed: Research/14, Research/16, Research/17, Research/34, and the current README.  
Status: Proposed editorial/product design; no canon, campaign, creator agreement, or feature approved.

## Executive summary

Research/17 adds an important distinction to the previous cross-platform model: short-form can help a new creator or game reach people, while durable creator audiences tend to combine formats. For Afterlife, the useful design is a truthful serial story system that turns a real match into several complementary pieces of content without pretending a proposed mechanic is already live.

This is a content architecture, not a request to add story missions, replay, capture, spectator mode, or automatic sharing to the game.

## 1. Content architecture: one real match, multiple truthful narratives

A single authorized, consented, rights-cleared match recording could later support a content sequence:

| Episode | Viewer question | Story function | Native format |
|---|---|---|---|
| 0 — Promise | What is Afterlife and what is the threat? | Set the premise and stakes accurately | Short vertical introduction |
| 1 — Role | What does this role need to do? | Explain Warden or Disaster Controller versus survivor goals | Short role explainer; searchable guide |
| 2 — Pressure | What changed the match? | Show a real objective, teamwork, or threat decision | Short moment and long-form breakdown |
| 3 — Resolution | Did the team escape or fail? | Deliver the promised payoff honestly | Short outcome; full match story |
| 4 — Learning | What would a player do differently? | Turn the match into a strategy or learning artifact | Searchable guide / creator analysis |
| 5 — Community | What did players take away? | Invite safe, voluntary discussion | Community post or opt-in interview |

Each episode must use the same actual match state and approved feature set. Editing may improve clarity but must not fabricate outcomes, conceal material context, or portray a planned feature as shipped.

## 2. Recurring series formats

### A. Two threats, two identities

- A Warden-focused series and a Disaster Controller-focused series may use parallel episode structures.
- Their distinct identities should come from approved game behavior, map context, and canonical art—not invented abilities or lore.
- Use a shared vocabulary for role objective, survivor pressure, counterplay, and match result so viewers can compare roles without confusing their mechanics.
- Do not imply role balance or ability availability until those systems are integrated and approved.

### B. Survivor decision stories

- Focus on a real team decision: regroup, choose a route, complete an objective, recover from a setback, or commit to escape.
- Explain what was known at the time and what became clear later.
- Avoid exposing private voice/chat, account identifiers, or hidden information that would compromise future matches.

### C. Map identity stories

- Forgotten Valley and Hollow Forest can each receive a visual identity guide after their real map assets and objective content exist.
- Do not publish route guides, hazard explanations, or map secrets based solely on placeholder names or unbuilt design notes.
- Map-specific content must be versioned against the current published map revision.

### D. Community stories

- Player spotlights and interviews require opt-in, age-appropriate safeguards, rights clearance, moderation, and removal process.
- Do not use social pressure, streak punishment, or spend-based status to manufacture participation.
- Never reveal private-server details, match tokens, or moderation records.

## 3. Platform adaptation matrix

| Source story | YouTube Shorts | YouTube long-form | YouTube Live | TikTok |
|---|---|---|---|---|
| Role introduction | One clear role premise | Full beginner guide | Q&A only after operations are ready | Searchable role explainer |
| Teamwork decision | One visible team action | Strategy breakdown | Moderated team challenge later | Short story with a clear payoff |
| Match reversal | Hook and real outcome | Full narrative arc | Community watchalong later | Reaction or serial cliffhanger |
| Map identity | Distinct landmark | Map orientation guide | Map event only when supported | Landmark plus one useful tip |
| Player story | Consented highlight | Interview/profile | Moderated community night | Short opt-in player moment |

Do not reuse the same edit unchanged across platforms where watermarks, format expectations, music rights, or context make it unsuitable.

## 4. Narrative and editorial rules

1. **Truth over hype:** every claim must match the current published build and map version.
2. **Canon separation:** label speculation, creator theory, and official story separately.
3. **No false cliffhangers:** an episode may invite a next installment but must not promise content that is not approved or scheduled.
4. **No manufactured scarcity:** avoid fake countdowns, false event windows, or urgency tied to purchases.
5. **No power-based monetization story:** cosmetics may express identity but must not be framed as stronger gameplay.
6. **Accessibility:** captions, readable role labels, clear contrast, and enough context for viewers unfamiliar with the game.
7. **Rights and consent:** music, footage, player likeness, submitted clips, and creator materials require clear rights.
8. **Safety:** no public disclosure of private identifiers, voice/chat, hidden role state, reserved-server data, or moderation information.

## 5. Content-to-game conversion contract

A content asset should have a clear, truthful next step:
- A role explainer points to the real experience and the relevant beginner context.
- A map guide points to the map only when that map is currently playable.
- A creator challenge points to a ruleset that actually exists and is enabled.
- A community story points to a safe community space with moderation coverage.
- A monetization video describes only available products, exact contents, and current purchase terms.

Do not use one generic “play now” CTA for content whose promised feature is unavailable. The content metadata should identify:
- Content ID and revision.
- Game build / place version.
- Map and ruleset revision.
- Role or mechanic shown.
- Whether the feature is live, limited, or planned.
- Creator rights/consent status.
- Platform-native destination.
- Campaign/attribution token only where policy and privacy review permit.

## 6. Audience quality and measurement

Shorts/TikTok reach and long-form/live depth should be evaluated separately. A useful future cohort path is:

`Content exposure → qualified content engagement → attributed experience visit → core-loop activation → first valid match completion → D1 / D2–7 / D8–28 return`

Keep these measures distinct:
- New/returning viewers and watch retention by video format.
- Attributed clicks/visits, with known attribution loss.
- Qualified first sessions, not just lobby arrivals.
- Match completion and disconnect reasons.
- D1, D2–7, D8–28 and play days using current platform definitions.
- Social co-play quality, not just invite volume.
- Reports, complaints, refunds, and misleading-promise signals.

A campaign that produces many clicks but poor first-session activation is not a success. A smaller cohort that understands the game and returns may be more valuable. Do not infer causal lift from before/after comparisons without an authorized design.

## 7. Readiness dependencies

| Dependency | Current state from source/design review | Editorial consequence |
|---|---|---|
| Complete MatchPlace gameplay | Not integrated | No gameplay series claiming a finished match loop |
| Real map assets and objective content | Not tracked / unverified | No route or hazard tutorial |
| Warden and Disaster Controller kits | Not complete | No ability showcase or mastery claim |
| Client UI and accessibility | Not present in tracked source inventory | No tutorial footage claiming final controls |
| Spectator/replay/capture | Not implemented | No automated highlights or spectator promises |
| Moderation and creator safety operations | Not established as complete | No public creator live events or open clip submissions |
| Monetization catalog and entitlement fulfillment | Catalog empty; receipt design gaps documented | No paid product campaign |
| Operational V1 | Not achieved | No scale promotion or creator playtest series |

## 8. Research reconciliation notes

- Research/16 lists 12 proposed experiments; Research/17 lists 15. These are separate idea sets, not conflicting counts of tests run.
- Research/17's “Top 15 tests to run before scaling” is a future proposal, not current authorization.
- The 2026 YouTube creator analysis supports a multi-format content hypothesis; it does not prove that a Roblox game must use every format.
- TikTok Next 2027 is a platform forecast, not a ranking formula or causal study.
- Roblox Replay and annual SEC figures use different periods/definitions; keep them separate.
- The current repository source list and linked platform sources have not all been independently opened in this GitHub-only pass.

## 9. Decision record

- All story formats and series are proposed editorial designs only.
- No canon, feature, content campaign, creator partnership, public live event, or capture workflow is approved.
- No experiment, test, Studio session, runtime simulation, or human playtest occurred.
- Human playtesting remains closed until fully functional, operational, monetized V1 and explicit authorization.
- No game source was changed; no publishing or deployment occurred.

V1 remains incomplete, operationally unverified, and not monetized.
