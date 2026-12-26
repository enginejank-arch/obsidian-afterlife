# Audio Design Research and AFTERLIFE Priority Index
**Date:** 26 December 2026  
**Scope:** Roblox audio trends, creator culture, horror sound, sonic identity and AFTERLIFE implementation priorities.  
**Status:** research proposals, not approved requirements.

## What the evidence supports

The cross-platform evidence points to several useful audio principles:
- Gaming culture is highly participatory: edits, remixes, challenges, fan stories and creator reactions are distribution formats. Audio can make a moment recognizable, but copyrighted trending tracks are not a durable product identity.
- YouTube's horror reporting highlights found-footage, analog horror, lore and creator reactions. These formats depend on texture, signal degradation, voice fragments, silence and carefully controlled sound perspective.
- Cozy gaming's success is a reminder that constant intensity creates fatigue. Contrast and quiet are design tools.
- Roblox's own platform metrics demonstrate scale, but do not establish that a specific sound increases retention.

Source base: TikTok 2023 Gaming Trend Report; YouTube 2022 Culture & Trends horror survey; YouTube analog horror 2024; YouTube horror gaming 2025. See [[2026-12-26 Cross-Platform Trend Deep Research - 2019 to 2026]].

## AFTERLIFE audio design rules

1. **Information before decoration.** Threat direction, distance, attack state, objective state and hazard warning must be intelligible.
2. **Sound is not the only channel.** Every essential cue needs a visual or haptic counterpart where supported.
3. **Distinct map signatures.** Forgotten Valley and Hollow Forest need different acoustic identities.
4. **Controlled dynamic range.** A loud mix is not automatically scary; protect dialogue, critical cues and mobile speakers.
5. **Silence is authored.** Reduce ambience selectively to create anticipation; never use silence as an accidental audio failure.
6. **Spatial cues must be fair.** Do not imply a precise direction if the sound system cannot deliver it consistently across devices.
7. **Variation prevents fatigue.** Use controlled random pools, cooldowns and layered variations rather than repeating one sample.
8. **Respect player agency.** Avoid relentless alarms, forced loud stingers and audio that punishes players using speakers.
9. **Creator-friendly, not trend-dependent.** Build original sonic signatures and clean reaction moments; do not rely on a temporary licensed song.
10. **Performance and licensing are gates.** Compress, prioritize, budget concurrent emitters and maintain asset rights records.

## Scorecard for the existing 1,000 audio prompts

The existing [[1,000 Audio Design Ideas for Roblox Experiences]] library remains intact. It is a structured prompt bank, not 1,000 independently validated retention mechanics or a statistically ranked chart.

Score each prompt 1–5:
- **I:** information clarity (20%)
- **E:** emotional fit / AFTERLIFE identity (20%)
- **S:** sonic distinctiveness (15%)
- **M:** mobile-speaker translation (15%)
- **F:** fatigue resistance (10%)
- **A:** accessibility / visual counterpart (10%)
- **P:** performance, implementation and licensing feasibility (10%)

Weighted score = 0.20I + 0.20E + 0.15S + 0.15M + 0.10F + 0.10A + 0.10P.

Evidence labels:
- **Verified:** the underlying audience/platform pattern is directly reported.
- **Observed:** a public game/creator example demonstrates the technique.
- **Inferred:** sound-design translation from the pattern.
- **Hypothesis:** requires in-game listening tests.

A high score is a prototype priority, not proof of retention lift.

## Priority tiers for all 1,000 audio ideas

| Tier | Rule | Action |
|---|---|---|
| P0 | Critical threat, objective, hazard or interaction information | Prototype and test before decorative audio |
| P1 | Map identity, escalation, spatial depth or match pacing | Build with map blockout |
| P2 | Social identity, rewards, optional lore or creator moments | Add after critical cue system |
| P3 | High fatigue, poor mobile translation, licensing risk or weak game fit | Keep in archive or reject |

## AFTERLIFE audio priority concepts

### P0 — threat, objective and accessibility
1. Warden proximity cue with calibrated distance bands, not a false exact-position ping.
2. Warden attack wind-up with a unique, learnable pre-impact signature.
3. Attack release and recovery cues distinguishable from ambient movement.
4. Survivor detection state has an audio cue and visual counterpart.
5. Objective start, progress, interruption and completion each have distinct short cues.
6. Resource pickup uses a quiet material-specific confirmation.
7. Critical hazard warning has a non-audio icon and readable countdown.
8. Escape activation has a clear confirmation heard by the relevant team.
9. Role assignment cue is brief, distinct and not startling.
10. Lobby readiness state uses subtle confirmation rather than repeated alert spam.
11. Match start cue communicates phase transition without masking voice/chat.
12. Match end cue distinguishes escape, defeat and threat victory.
13. Revive/rescue completion has a positive but restrained signature.
14. Low-health or danger cue has rate limiting to avoid alarm fatigue.
15. Audio mix ducks ambience under critical cues and important voice lines.

### P1 — Forgotten Valley acoustic identity
16. Distant storm bed with slow spectral movement before the disaster arrives.
17. Rain intensity follows shelter and exposure state.
18. Wind direction is subtly spatialized and consistent with visible weather.
19. Power-grid failure has a short electrical sequence tied to real system state.
20. Floodwater has distinct shallow, deep and fast-current layers.
21. Debris impacts vary by material and mass class.
22. Shelter interiors reduce exterior weather with believable low-pass filtering.
23. Radio dispatch uses a narrow-band voice identity with captions.
24. Emergency siren uses a unique pattern and controlled maximum loudness.
25. Damaged generator has a rhythmic instability cue before failure.
26. Rescue beacon has a distant, periodic signal that does not overpower threat audio.
27. Footsteps vary by wet ground, gravel, wood and interior flooring.
28. Wind through broken structures creates map-specific spatial texture.
29. Evacuation activation uses a rising mechanical cue with a clear final confirmation.
30. Weather transition includes a brief low-frequency shift, not a constant sub-bass rumble.

### P1 — Hollow Forest acoustic identity
31. Forest ambience has layered insects, distant birds and controlled gaps.
32. A subtle ambience dropout signals a meaningful threat-state change, not random silence.
33. Leaf, mud, wood and metal footsteps differ clearly.
34. Branch disturbance gives indirect threat information without exact location.
35. Distant Warden vocalization has a recognizable motif family.
36. Research facility hum varies by power state.
37. Radio static carries optional lore fragments with captions.
38. Flashlight or equipment switches have short, non-repetitive mechanical sounds.
39. Fog/visibility state does not create an audio cue unless it maps to a real gameplay change.
40. Safe-room acoustics provide a perceptible emotional decompression.
41. Escape route activation changes the forest sound bed in a restrained, readable way.
42. Warden movement uses surface-aware layers with a consistent identity.
43. Distant false-positive ambience is used sparingly and never mimics a critical warning.
44. Interior/exterior transitions use subtle reverb and filtering.
45. Final chase layers add urgency without masking footsteps or attack tells.

### P2 — progression, social and creator moments
46. Rare discovery has a short original motif that does not sound like a generic loot box.
47. Match contribution recap uses a quiet confirmation, not a casino-like sound burst.
48. Survivor group emotes use short spatialized cues and cooldowns.
49. Warden cosmetic audio stays within a loudness ceiling and cannot mask gameplay.
50. Map-specific musical motif appears in lobby, environmental fragments and result screen.
51. Escape success has a shared group payoff with room for player reactions.
52. Near-escape failure uses a distinct, restrained sting rather than punitive noise.
53. Post-match recap uses short cue families for rescue, objective, discovery and escape.
54. Creator replay marker can annotate an event without inserting forced narration.
55. Update/event start uses an original short sonic mnemonic.
56. Radio lore fragments reward curiosity without blocking objectives.
57. Safe preparation phase uses a warm, low-density sound palette.
58. Match escalation adds layers gradually instead of simply increasing volume.
59. Seasonal audio palette can be swapped without changing core cue meanings.
60. A short signature for each map makes creator clips recognizable even without a title card.

## Audio QA checklist

- Can players identify the critical cue on phone speakers?
- Does it remain intelligible in mono?
- Is the cue distinguishable from ambient audio and voice chat?
- Does the cue have a visual or text counterpart?
- Is loudness normalized and peaks controlled?
- Does it become fatiguing after ten repeated matches?
- Is there a cooldown or rate limit for repeated events?
- Does spatial direction remain reliable across supported devices?
- Does every sound correspond to a real gameplay state?
- Are assets original, commissioned or properly licensed?
- Are there caption or visual alternatives for players who cannot hear?
- Does the mix preserve silence and dynamic contrast?

## Existing library audit

The 1,000 numbered prompts in [[1,000 Audio Design Ideas for Roblox Experiences]] are retained. Their purpose/treatment combinations make them useful ideation seeds, but not 1,000 independently validated audience preferences. Use the scorecard and P0–P3 tiers to convert them into a practical implementation backlog.

## Sources
- TikTok What's Next: Gaming Trend Report (2023): https://newsroom.tiktok.com/whats-next-gaming-2023?lang=en
- YouTube Culture & Trends Report 2022: https://www.gstatic.com/marketing-cms/assets/files/youtube-main/437b2e0a0dec/YouTube_Culture_Trends_Report_Desktop_Version_06.30.2022.pdf
- YouTube analog horror 2024: https://blog.youtube/culture-and-trends/analog-horror-yoodle/
- YouTube horror gaming creators 2025: https://blog.youtube/culture-and-trends/horror-gaming/
- Roblox sound documentation: https://create.roblox.com/docs/sound
- Roblox audio assets: https://create.roblox.com/docs/audio
- Roblox performance optimization: https://create.roblox.com/docs/performance-optimization
