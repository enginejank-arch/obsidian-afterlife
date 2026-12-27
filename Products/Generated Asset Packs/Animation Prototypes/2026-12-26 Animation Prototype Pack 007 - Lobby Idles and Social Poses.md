# Ruined Season — Animation Prototype Pack 007: Lobby Idles and Social Poses

**Created:** 26 December 2026  
**Status:** Three original animated SVG concept studies saved to the vault. Design-only; not rigged, imported, tested, approved, or runtime-verified.  
**Destination:** Obsidian vault → Products/Generated Asset Packs/Animation Prototypes  
**Scope:** Non-combat character presentation for The Forgotten Valley and The Hollow Forest. Vault-only source.

## Production choice

This pack advances three low-risk candidates from the existing animation series: restrained cosmetic idle variation, a short social emote, and a group lobby tableau. These concepts add character presence without expanding gameplay mechanics or competing with threat readability.

## Included source

1. **AF_V_ANIM_Survivor_LobbyBreathing_Idle.svg** — low-amplitude breathing and settling loop for a neutral survivor lobby pose.
2. **AF_V_ANIM_Survivor_LobbyEmote_Wave.svg** — brief friendly wave with an explicit return to neutral.
3. **AF_V_ANIM_Lobby_GroupReady_Pose.svg** — three-character non-combat group tableau with staggered settling motion.

Open the SVG source in a browser or vector editor to inspect and edit the studies. The SVGs are illustrative motion boards, not Roblox character clips or production-ready rig animations.

## Proposed registry identities

| Proposed semantic key | Study | Status |
|---|---|---|
| AL_SURVIVOR_LOBBY_IDLE_BREATHING_R01 | Restrained breathing idle | proposed |
| AL_SURVIVOR_LOBBY_EMOTE_WAVE_R01 | Short wave emote | proposed |
| AL_SHARED_LOBBY_GROUP_TABLEAU_READY_R01 | Group lobby pose | proposed |

Keys follow the vault naming proposal. They are not approved runtime identifiers or asset IDs.

## Guardrails

- Lobby-only presentation. These clips must never play during live gameplay or affect movement, stamina, threat, targeting, hitboxes, interaction, rewards, queueing, or match state.
- The emote must be cancellable immediately by screen/phase change or a higher-priority state. Do not trap input behind a flourish.
- Group staging is a cosmetic tableau only. It does not imply a ready check, party bonus, team assignment, matchmaking result, or gameplay buff.
- Use approved character rigs and avatar scale only after their authoritative definitions are supplied. Do not guess skeletons or retargeting assumptions.
- Keep root motion disabled. No forced camera motion, camera lock, intense flashing, or audio-dependent meaning.
- Reduced-motion fallback: static neutral pose or minimal breathing. Audio-off and grayscale presentation must remain fully understandable.
- Preserve role silhouette and ensure the poses do not obscure names, role labels, countdowns, result text, or controls.
- Do not infer approval from the existence of a prototype. All three entries remain **proposed**.

## Review checklist for a future authorized authoring pass

- [ ] Confirm lobby-only screen/phase entry and exit conditions.
- [ ] Confirm approved rig versions and supported avatar scales.
- [ ] Review neutral start/end poses and cancellation behavior.
- [ ] Check close, mid, far, crowded, mobile, and grayscale framing.
- [ ] Check reduced-motion and low-effects fallbacks.
- [ ] Confirm no overlap with role labels, queue controls, countdowns, or results.
- [ ] Record provenance, reviewer, revision, and evidence before any approval status change.

## Related vault sources

- [[Research/2026-12-26 Ruined Season Animation Production Wave 2]]
- [[Games/Project 001 - Ruined Season/Production/Animation/Animation Asset Registry and Naming Standard]]
- [[Research/2026-12-26 Pure Obsidian Vault Intelligence Memory Animation Timing Rhythm and Transition Design Guide]]
- [[Products/Generated Asset Packs/Animation Prototypes/2026-12-26 Animation Prototype Pack 005 - Combat and Match Presentation]]
- [[Products/Generated Asset Packs/Animation Prototypes/2026-12-26 Animation Prototype Pack 006 - Aftermath and Ambient World]]

## Evidence and scope

Three editable animated SVG source files and this pack index are intended for the private Obsidian vault repository. No Roblox Studio actions, game-source changes, rigs, animation IDs, uploads, runtime tests, human playtests, publishing, or deployment were performed.
