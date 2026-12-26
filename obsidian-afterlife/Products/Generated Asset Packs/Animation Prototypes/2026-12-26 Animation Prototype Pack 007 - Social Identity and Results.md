# AFTERLIFE — Animation Prototype Pack 007: Social Identity and Results

**Created:** 26 December 2026  
**Status:** Three original animated SVG concept studies saved to the vault. Design-only; not rigged, imported, tested, approved, or runtime-verified.  
**Destination:** Obsidian vault → Products/Generated Asset Packs/Animation Prototypes

## Included source

1. **AF_V_ANIM_SocialEmote_GroupAcknowledgement.svg** — short greeting, team acknowledgement and stable group-pose language.
2. **AF_V_ANIM_CosmeticIdle_BreathingVariations.svg** — restrained breathing, head orientation and weight-shift idle study.
3. **AF_V_ANIM_MatchResult_ReturnPresentation.svg** — concise result-card reveal and calm return affordance.

These are editable vector motion studies for timing, composition and motion-language review. They are not Roblox character rigs, production animation clips, UI implementations, or runtime-ready assets.

## Production guardrails

- Social gestures are optional and immediately cancellable by movement, threat, interaction, or other higher-priority state.
- Group poses must not force camera movement, lock participants, or imply a gameplay buff, team state, or match outcome.
- Cosmetic idle layers remain low amplitude and lower priority than locomotion, aim, injury, threat, interaction and escape.
- Match result presentation consumes the authoritative match result. One participant escaping does not imply the match is complete.
- Return-to-lobby is a player-facing affordance; animation does not trigger teleport, queue, or session transition.
- Provide reduced-motion alternatives and preserve text/icon meaning without animation, glow, color, or sound.
- Keep the sequence skippable and avoid delaying control restoration.

## Review checklist

- [ ] Gesture can be cancelled immediately without a gameplay penalty.
- [ ] Idle variation does not alter perceived movement speed, reach, aim, or hitbox.
- [ ] Result is shown only after authoritative match completion.
- [ ] Individual escape and match result remain distinct.
- [ ] Mobile-scale and grayscale readability remain intact.
- [ ] Reduced-motion/static fallback communicates the same information.
- [ ] UI/service contracts are reconciled before implementation.

## Next candidates

Prioritize a consolidated animation priority/blend map and state-to-presentation mapping only after owner decisions and API contracts are reconciled. Do not invent missing gameplay states, durations, or service fields.

## Evidence and status

Derived from [[../../../Research/AFTERLIFE Animation Idea Library and Production Blueprint]] and [[../../../Research/AFTERLIFE Wave 1 Animation Specification Matrix]]. Editorial ranking is a design hypothesis, not measured retention evidence. No Roblox Studio actions, source-code edits, tests, playtests, publishing, deployment, or runtime validation were performed.
