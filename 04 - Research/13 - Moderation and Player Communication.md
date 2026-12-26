# AFTERLIFE — Moderation and Player Communication Research

Research date: 2026-12-26
Evidence: official Roblox Creator Docs in Roblox/creator-docs, accessed through GitHub.
Status: Design requirements; no chat/voice runtime implementation exists.

## Text communication

Roblox's official TextChatService documentation describes a platform-managed text chat system with message filtering, moderation, and user permissions. The documented message flow routes messages through the server and applies filtering before delivery.

V1 recommendation:
- Prefer native TextChatService for player chat.
- Do not build a custom unfiltered RemoteEvent chat system.
- Keep system messages separate from user-generated text.
- If AFTERLIFE introduces player-written home signs, lobby titles, custom names, or other displayed text, filter on the server with TextService using the correct creator UserId and the correct broadcast/per-user result method.
- Filter stored text again when retrieving/displaying it, since old stored strings may need re-evaluation.
- If filtering fails, do not display the raw text as a fallback.
- Bound input length and request rate before filtering.
- Never treat text filtering as a substitute for moderation reports or abuse handling.

Official sources:
- https://github.com/Roblox/creator-docs/blob/main/content/en-us/chat/in-experience-text-chat.md
- https://github.com/Roblox/creator-docs/blob/main/content/en-us/ui/text-filtering.md

## Voice communication

The official voice chat documentation says availability is limited to eligible 13+ age-verified users in supported regions, with user opt-in. Voice is proximity-based by default and is a platform-controlled capability.

V1 recommendation:
- Do not require voice chat for core objectives or team coordination.
- All required gameplay callouts need visual/audio cues that work without voice.
- Do not create custom voice capture or transmission.
- Keep voice optional and rely on Roblox's eligibility and permission controls.
- Provide non-voice alternatives: ping wheel, quick-call system, objective markers, role-specific alerts, and contextual prompts.
- Do not expose voice eligibility or age status as a gameplay advantage.
- Revisit team-only/proximity settings only after the communication design and platform settings are approved.

Official source:
- https://github.com/Roblox/creator-docs/blob/main/content/en-us/chat/voice-chat.md

## User-generated content and home systems

Persistent personal homes may create player-authored names, signs, display text, or shared descriptions. These features turn home systems into a moderation surface.

Requirements before enabling player text:
- Filter all player-authored text before it is shown to any other user.
- Re-filter on retrieval where required.
- Keep creator UserId attached to the text record so filtering uses the original author.
- Define report, hide, reset, and moderation workflows.
- Avoid user-authored images/decal uploads in V1 unless the platform moderation/asset permissions path is explicitly defined.
- Limit social visit permissions and provide owner controls.
- Do not put unfiltered player text in analytics, logs, or public snapshots.

## Moderation and anti-abuse architecture

Roblox's server-side detection guidance emphasizes prevention first, server-side decisions, proportional and reversible consequences, and using multiple behavioral signals rather than banning based on one heuristic.

AFTERLIFE implications:
- Server owns action validation and detection.
- First neutralize exploit impact (reject invalid action, restore safe state, stop duplication) before escalating consequences.
- Use rate limits and authoritative state transitions as primary controls.
- Heuristics should compare actions with plausible physical/economy limits.
- Treat a single anomaly as a signal, not proof.
- Keep an audit trail for moderation actions and allow support review.
- Admin tools must be permissioned, logged, and unavailable to ordinary clients.
- Do not expose private report contents or enforcement rationale to the accused player beyond the approved user-facing response.

Official source:
- https://github.com/Roblox/creator-docs/blob/main/content/en-us/scripting/security/server-side-detection.md

## Communication design for AFTERLIFE

Because players are split into Survivors and a Threat, communication can itself be a mechanic. Keep the base system accessible and avoid making voice mandatory.

Possible layers:
1. Global lobby text chat using platform chat.
2. Match team channels only if platform permissions and moderation requirements are respected.
3. Nonverbal ping wheel with fixed, localized phrases.
4. Contextual objective and danger indicators.
5. Threat audio/visual cues that communicate danger without revealing private survivor data.
6. Optional proximity voice if the platform enables it for that player.

Do not make a custom hidden-text channel or unfiltered chat to implement asymmetry. Asymmetric information should be represented by game-state visibility and server-authorized UI, not bypassing platform moderation.

## Deferred ideas

- Team-specific text channels using TextChatService permissions.
- Contextual quick-call wheel.
- Player home guestbook only after text filtering and report workflow are implemented.
- Voice proximity tuning after the base non-voice experience is complete.
- Moderation dashboard and support review tooling.

## No-testing constraint

This page is research/design only. No chat or voice features were enabled, no settings were changed, and no runtime validation was performed.


## Platform-integrated chat roadmap update — 2026-12-26

Official Roblox Creator Docs now specify that any player-to-player back-and-forth communication within 60 seconds is chat and must use TextChatService. This includes team chat, radios, phones, direct messages, and custom messaging surfaces. Player-editable public text that is not chat must be filtered and rate-limited to at least one minute per player.

The platform-integrated chat guide states that platform-integrated chat will be required for all games starting May 2027. When enabled:
- Roblox renders messages through native chat UI.
- Message text is not available to game code.
- Custom chat UI must use native TextChannelWindow.
- Chat-triggered commands must use TextChatCommand.
- Preset gameplay phrases/chat wheels are moving to Quick Words by May 2027.

AFTERLIFE design consequences:
- Do not parse player chat to trigger objectives, commands, team abilities, or gameplay effects.
- Do not create custom radio, phone, team text, or DM systems outside TextChatService.
- Do not build moderation or analytics features that depend on reading chat content.
- Use nonverbal pings, fixed game-authored callouts, objective markers, threat warnings, and role-authorized game state for tactical coordination.
- Design any future chat customization to remain compatible with platform-integrated chat.
- Treat May 2027 as a V1 compatibility requirement, not a distant optional enhancement.

Official sources:
- https://github.com/Roblox/creator-docs/blob/main/content/en-us/chat/guidelines.md
- https://github.com/Roblox/creator-docs/blob/main/content/en-us/chat/platform-integrated-chat.md
- https://github.com/Roblox/creator-docs/blob/main/content/en-us/chat/quick-words.md
