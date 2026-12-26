# AFTERLIFE — Cross-Platform Creator Enablement and Content Safety Design

Date: 2026-12-26  
Game source baseline: `enginejank-arch/Afterlife` `main` at `c90ddd4e9efc713c04119c12132262f6cb5faf3f`  
Research reviewed: `Research/13`, `Research/14`, `Research/15`, `Research/08`, `Research/09`, and `README.md`.  
Status: Design-only; proposed and unapproved. No source implementation or testing.

## Executive summary

The new research files expand the project's platform view from Roblox + TikTok to a three-platform model:

- Roblox is the interactive product, social session, and community layer.
- YouTube is the searchable learning, long-form fandom, live event, and durable archive layer.
- TikTok is the fast discovery, remix, search, and reaction layer.

These channels should not receive identical content. They should receive native adaptations of the same truthful game moment, each with a distinct user journey. Distribution is downstream of a coherent, safe, operational game; it cannot compensate for missing MatchPlace composition, map content, survivor/threat systems, UI, or release operations.

## Research boundary and confidence

Research/14 reports YouTube platform and creator trends from 2018–2026, including Shorts scale, multi-format consumption, gaming livestreams, digital franchises, creator monetization, and niche fandom. Research/15 contains 100 cross-platform product, social, retention, creator, and monetization hypotheses.

The repository's bibliography includes official YouTube source links and third-party Stream Hatchet estimates. This pass reviewed the repository text and source register but did not open every linked page. Consequently:
- Platform figures retain the definitions and caveats stated in the source documents.
- Third-party estimates remain third-party estimates.
- YPP eligibility and revenue shares are time-sensitive and are not operational requirements for Afterlife.
- Idea scores (R/S/M) are directional judgments, not measured probabilities.
- No platform reach or creator revenue number is used as an Afterlife forecast.

## AFTERLIFE content pillars

| Pillar | In-game source moment | YouTube adaptation | TikTok adaptation | Roblox product dependency |
|---|---|---|---|---|
| Asymmetric reveal | Warden / Disaster Controller reveal and role contrast | Searchable role guide, match story, creator challenge episode | Short reveal with clear role stakes | Role UI, fair role assignment, readable opening |
| Survivor teamwork | Rescue, coordinated objective, regrouping, escape | Full strategy breakdown and team challenge | One clear teamwork payoff | Objective adapters, shared progress, survivor systems |
| Threat mastery | Threat decision, counterplay, map pressure | Long-form mastery journey and matchup guide | One ability/counterplay moment | Approved threat kits, balance, spectator clarity |
| Map identity | Forgotten Valley / Hollow Forest route and hazard | Map guide, lore episode, route challenge | Distinct visual landmark plus hook | Complete map assets, safe traversal, authored objectives |
| Match story | Comeback, close escape, unexpected result | Edited narrative with beginning/middle/end | Self-contained outcome or twist | Stable match lifecycle, results, reliable capture |
| Community identity | Party stories, earned cosmetics, player milestones | Creator/player profile, interview, event recap | Authentic player reaction | Privacy-safe identity and consented participation |

## Native-format content contracts

### YouTube

**Shorts**
- One premise, one visible action, one payoff.
- The first seconds must explain the stakes without relying on prior lore.
- Add captions and readable role labels; do not imply a mechanic that is not in the live build.
- Link to a longer guide only when it answers the viewer's next likely question.

**Long-form**
- Search-first beginner guides should answer a stable player question.
- Challenge runs should disclose the rules and avoid misleading edits.
- Lore videos must distinguish canon from theory.
- Developer diaries must label planned, in-progress, and shipped work separately.

**Live**
- Defer until the game has moderation coverage, event controls, creator-safe settings, stable servers, and a clear incident escalation path.
- Avoid promising live events before operations can reliably support them.

### TikTok

- Prioritize searchable questions, authentic reactions, short role explanations, and one-mechanic clips.
- Adapt framing, captions, pacing, and sound natively rather than reposting a watermarked copy of another platform's video.
- Use only rights-cleared audio/assets and platform-compliant disclosure for sponsorships.
- Never ask players to reveal personal details or move sensitive support conversations into public comments.

### Roblox as the product destination

Every clip should make a truthful promise that the first session can fulfill. Do not promote a threat ability, map, objective, event, cosmetic, or UI that is only a concept. Acquisition creative must be synchronized with the actual published build and current release notes.

## Creator enablement prerequisites

The 100-idea backlog proposes private-server challenge kits, spectator cameras, replay moments, creator settings, and creator attribution. These are not currently established product capabilities.

Before any creator kit can be considered:
1. Complete and operate the V1 core loop and both maps.
2. Define stable, versioned challenge rules that cannot bypass matchmaking, rewards, or anti-cheat.
3. Establish private-server access and host permissions, if approved by the product owner.
4. Establish a spectator model that cannot reveal hidden survivor/threat information or create unfair advantage.
5. Define safe capture boundaries, player consent, opt-out behavior, and removal/report process.
6. Establish moderation, abuse response, impersonation and sponsorship disclosure rules.
7. Define a truthful creator brief with current feature availability and prohibited claims.
8. Only then consider attribution design; measure qualified retained players rather than raw views.

## Privacy, safety, and rights design

- Default to no automatic capture or public sharing of player identifiers, chat, voice, or profile data.
- Any future highlight submission must be opt-in, revocable where feasible, and subject to a clear retention/deletion policy.
- Avoid exposing private-server codes, join tokens, reserved-server identifiers, account IDs, or moderation evidence in creator tools.
- Do not display private or hidden role information in spectator/replay surfaces.
- Provide a reporting path for harassment, impersonation, copyright complaints, and unsafe creator behavior.
- Obtain appropriate rights for music, logos, likenesses, UGC, and creator-submitted material.
- Keep sponsored content and affiliate relationships clearly disclosed.
- No creator reward or affiliate scheme should pay solely for raw visits, spam, or unqualified clicks.

## Measurement design — future only

If the V1 gate is later met and measurement is authorized, use a funnel with distinct definitions:

1. **Exposure:** platform-reported impressions/views, retaining each platform's own definition.
2. **Qualified content engagement:** meaningful watch/interaction signal available from the platform; not assumed comparable cross-platform.
3. **Attributed visit:** visit tied to a campaign/creator token where policy permits.
4. **Qualified first session:** user reaches the actual core loop, not merely the lobby.
5. **Return cohorts:** D1, D2–7, D8–28 and play days, using current Creator Hub definitions.
6. **Social quality:** successful party join and meaningful co-play, not just invitation clicks.
7. **Trust guardrails:** reports, moderation actions, refund/support contacts, misleading-promise complaints, and creator safety incidents.

Do not combine YouTube views, TikTok views, Roblox visits, concurrent users, and retained players into one conversion rate without a documented attribution model. Cross-platform attribution may be incomplete; preserve an unattributed cohort rather than inventing precision.

## Design backlog mapped to existing source gaps

| Design item | Current blocker | Proposed artifact |
|---|---|---|
| Role reveal content | Role UI and MatchPlace composition incomplete | Role explanation and truthful feature-availability sheet |
| Teamwork challenge format | Survivor systems and objective adapters incomplete | Creator challenge rules template, deferred |
| Map route guide | Map assets and content manifests absent | Map content manifest and creator route brief |
| Spectator / replay | No integrated spectator or replay system | Threat-information privacy model and capture boundary spec |
| Private challenge sessions | No approved private-server challenge contract | Host permission, rule version, and reward isolation contract |
| Creator attribution | No operational analytics/retention baseline | Attribution dictionary and privacy review |
| Community highlights | No consent/moderation/retention operations | Submission, consent, moderation, and deletion workflow |

## Priority recommendation

**P0 — Product truth and readiness:** do not begin promotion until the real published experience delivers the advertised loop.

**P1 — Low-risk content design:** prepare role explanations, map identity sheets, accurate beginner-guide outlines, and a versioned creator brief as documentation only.

**P2 — Creator systems:** spectator tools, challenge sessions, replay, submissions, affiliate attribution, and live events remain separate product proposals requiring explicit scope, privacy, moderation, and operational decisions.

## Decision and status record

- No YouTube, TikTok, or Roblox campaign is approved.
- No creator partnership, paid promotion, affiliate program, replay, spectator feature, private-server challenge kit, or capture system is approved.
- No gameplay mechanic or monetization SKU is approved by this document.
- Research/09 and all experiment ideas remain deferred; this design does not authorize testing.
- Human playtesting remains gated behind fully functional, operational, monetized V1 and explicit owner authorization.
- No game source file was modified. No testing, Studio, runtime simulation, playtesting, publishing, or deployment occurred.

V1 remains incomplete, operationally unverified, and not monetized.
