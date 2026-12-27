# 97 - AFTERLIFE Roblox Content Maturity, Horror Safety, Chat Compliance and Player Protection Design

**Date:** 2026-12-26  
**Phase:** Safety/compliance design only.  
**No implementation, moderation tooling, tests, Studio/runtime execution or publishing.**

## 1. Executive recommendation

Design AFTERLIFE as atmospheric cooperative horror without graphic realistic violence, gore or player-generated free-text systems. Use Roblox's native TextChatService for all player-to-player chat. Prefer fixed, server-authored pings and one-way status cues for gameplay communication. Avoid custom radios, DMs, team text or sign/bulletin systems that permit rapid back-and-forth text.

Complete Roblox's Content Maturity Questionnaire only after the actual assets, sound, violence, fear and communication features are final. Do not choose a rating from concept art or assumptions. The experience must disclose actual fear, violence, flashing lights, audio and communication features.

## 2. Current platform requirements

Roblox Creator Hub/Support currently state:
- TextChatService must be used for all player-to-player chat, including custom chat windows, team chat, radios, phones, DMs and any rapid conversation surface.
- TextChatService automatically applies filtering, age-based privacy/limits and abuse reporting.
- A custom feature that permits conversation outside TextChatService can cause temporary text limits or experience moderation.
- Player-editable text visible to others (signs, bulletin boards, names) must be filtered with TextService and rate-limited to at least one minute per player; such surfaces must not become a chat substitute or support replies.
- Preset phrases from a fixed list for gameplay coordination are not chat if they are not user-editable.
- Developer-authored one-way status announcements and menus are not player chat.
- Content Maturity labels include Minimal, Mild, Moderate, Content May Vary and age-restricted categories. Moderate can include moderate fear and moderate violence; Restricted content can include strong violence/heavy realistic blood and other 18+ themes.
- The Content Ratings Questionnaire asks about communication, block/report capabilities, chat moderation, violence, fear and other content descriptors. Platform-provided block/report features count as available functionality.
- Public-facing descriptions, thumbnails and promotional material for age-restricted experiences must remain appropriate for general audiences.

Official sources:
- https://create.roblox.com/docs/chat/guidelines
- https://create.roblox.com/docs/ui/text-filtering
- https://create.roblox.com/docs/safety
- https://create.roblox.com/docs/production/promotion/content-ratings
- https://en.help.roblox.com/hc/en-us/articles/8862768451604-Content-Maturity-Ratings
- https://en.help.roblox.com/hc/en-us/articles/15869919570708-Age-Restricted-Content-on-Roblox
- https://create.roblox.com/docs/chat/in-experience-text-chat

## 3. AFTERLIFE communication design

### V1 default
- Keep Roblox TextChatService enabled and unmodified beyond safe presentation customizations.
- No custom chat, radio text, DMs, bulletin board, editable signs or player-named structures.
- No custom voice feature; if platform voice is available, it remains optional and cannot carry critical gameplay information.
- Use fixed ping wheel phrases/icons: Danger, Regroup, Objective, Resource, Need Help, Shelter, Extraction, Quiet, Follow.
- Pings have server-enforced rate limits, lifetime, visibility and map-region validation.
- Use one-way server-authored status messages for phase/objective/ability warnings.
- Do not allow players to type custom ping text or arbitrary map labels.

### If editable text is ever added
- Treat it as a separate feature requiring owner/privacy review.
- Server uses TextService:FilterStringAsync on each submitted string.
- Do not display if filtering fails.
- Apply at least one-minute per-player submission interval.
- No replies, rapid edits or cross-server shouts.
- Apply a strict length limit and avoid persistent personal data.
- Store only filtered output and necessary attribution; define retention and deletion policy.
- Re-evaluate content maturity questionnaire and moderation controls.

## 4. Horror and sensory safety

- Use suspense, environmental storytelling, sound design, silhouettes and telegraphed threat behavior rather than graphic gore.
- Avoid realistic blood, mutilation, torture, sexualized violence or depictions of real-world atrocities.
- Keep jumpscares readable and settings-adjustable.
- No required strobing/flashing light telegraphs. Use steady visual patterns and captions.
- Provide warning copy for intense audio/flashing effects if final content warrants it.
- Critical threat cues have visual, text/caption and audio equivalents.
- Provide reduced camera shake/motion and low-effects mode.
- Do not require headphones, voice chat or color recognition.
- Avoid surprise full-screen flashes and extreme transient audio peaks.
- All cosmetics preserve role, hitbox and threat cue readability.

## 5. Player protection and moderation UX

- Preserve Roblox's native report/block/mute controls; do not replace or obstruct them.
- Add a simple help panel explaining how to report/block through platform UI.
- Fixed pings reduce pressure to use voice/text and lower abuse surfaces.
- Server-side anti-exploit validation applies to every intent; do not ask players to self-police exploiters.
- Reports should use platform tools where possible; custom support intake stores category/reason codes, not raw chat.
- Do not expose who reported a player.
- Moderation decisions remain with Roblox/authorized moderators; do not create public accusation boards.
- No retaliatory leaderboard, report count, public ban list or player shaming.

## 6. Content maturity questionnaire checklist

Before publication, content owner reviews:
- realistic vs stylized violence and blood;
- fear intensity, jumpscares, pursuit and threat imagery;
- audio intensity, flashing lights and camera effects;
- player communication surfaces: TextChatService, voice, emotes, pings, shared content;
- block/report and chat moderation capabilities;
- paid random items/loot boxes (recommended none in V1);
- advertising, external links and user-generated content;
- any age-restricted themes or assets.

The rating and descriptors must reflect actual shipped content and be updated after material content changes. No rating is selected in this design document.

## 7. Privacy and telemetry

- Never record raw chat, voice, player text or private messages in analytics.
- Do not log player-generated free text in custom reports.
- Record only coarse report category, surface and moderation outcome if approved.
- Do not persist user-to-user conversation metadata unless required by platform/approved safety operations.
- Analytics event schema must not include PlayerId, display name, exact position, voice/chat content or report free text.
- Retention/access for safety incidents is separate from analytics and must be owner-approved.

## 8. Owner decisions

- Final content maturity rating and questionnaire answers after asset lock.
- Whether voice chat is enabled by Roblox platform defaults.
- Whether V1 has any player-editable text (recommend none).
- Whether custom report intake exists or platform reporting only.
- Horror intensity, jumpscare/audio warning copy and accessibility defaults.
- Any age-appropriate marketing copy/thumbnail restrictions.
- Safety incident retention and access roles.

## 9. Acceptance criteria (not executed)

- All player-to-player chat uses TextChatService.
- No custom rapid back-and-forth text surface exists.
- Any future editable text is filtered and one-minute rate-limited, with no reply loop.
- Fixed pings remain voice-independent and server-validated.
- Platform block/report controls remain available.
- Content maturity questionnaire matches actual shipped content.
- No graphic/realistic gore or extreme violence is introduced without a separate content-policy review.
- Critical horror cues have accessible equivalents and no required strobe/headphones.
- No raw chat/voice/report text enters analytics.

## 10. Status

- [x] Current Roblox chat and text-filtering requirements researched.
- [x] Content Maturity labels/questionnaire requirements reviewed.
- [x] V1 no-free-text/preset-ping recommendation documented.
- [x] Horror sensory/accessibility guardrails consolidated.
- [x] Reporting, blocking, privacy and moderation UX defined.
- [ ] Owner/content rating review after assets exist.
- [ ] Safety and moderation policy approval.
- [ ] Implementation separately authorized.
- [ ] Testing/publishing separately authorized.

No code or assets were created.
