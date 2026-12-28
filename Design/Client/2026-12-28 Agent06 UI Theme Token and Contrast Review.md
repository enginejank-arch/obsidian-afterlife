# Agent 06 — UI Theme Token and Contrast Review

**Date:** 2026-12-28  
**Status:** Static token review; no token approval or code changes  
**Reviewed source:** Agent 04 branch `codex/agent4-client-experience-completion-2026-12-28`, `prototypes/client/ui/Theme.lua`  
**Visual authority:** Ruin Season Art Direction Bible v1.0 (OD-061) and Ruined Season UI Design System and Screen Concepts

## 1. Purpose

Cross-check Agent 04's implementation-candidate UI palette against the approved Ruin Season UI direction. This is a static RGB contrast calculation, not a rendered Roblox screenshot audit, accessibility certification, or approval to change UI tokens.

## 2. Current implementation-candidate tokens

| Theme token | RGB | Hex |
|---|---:|---|
| Canvas | 11, 17, 25 | `#0B1119` |
| Surface | 20, 29, 39 | `#141D27` |
| SurfaceRaised | 29, 40, 50 | `#1D2832` |
| SurfaceInset | 14, 22, 30 | `#0E161E` |
| Edge | 65, 80, 91 | `#41505B` |
| Text | 235, 239, 237 | `#EBEFED` |
| TextMuted | 166, 179, 181 | `#A6B3B5` |
| Teal | 117, 174, 166 | `#75AEA6` |
| Amber | 218, 157, 91 | `#DA9D5B` |
| Danger | 190, 103, 98 | `#BE6762` |
| Moonlight | 205, 214, 210 | `#CDD6D2` |
| Focus | 225, 190, 132 | `#E1BE84` |

These are copied from the inspected Agent 04 source, not newly approved final tokens.

## 3. Calculated contrast observations

Relative-luminance contrast ratios were calculated from the opaque RGB values using the WCAG contrast formula. Values below are rounded to two decimal places.

| Foreground | Background | Ratio | Static observation |
|---|---|---:|---|
| Text | Canvas | 16.33:1 | Strong |
| Text | Surface | 14.66:1 | Strong |
| TextMuted | Canvas | 8.78:1 | Strong |
| TextMuted | Surface | 7.89:1 | Strong |
| Teal | Canvas | 7.54:1 | Strong |
| Teal | Surface | 6.77:1 | Strong |
| Amber | Canvas | 8.08:1 | Strong |
| Amber | Surface | 7.25:1 | Strong |
| Danger | Canvas | 4.79:1 | Passes 4.5:1 static normal-text threshold |
| Danger | Surface | 4.30:1 | Below 4.5:1 static normal-text threshold |
| Danger | SurfaceRaised | 3.79:1 | Below 4.5:1 normal text; above 3:1 non-text threshold |
| Edge | Surface | 2.04:1 | Too weak to serve as the sole essential control boundary |
| Focus | Surface | 9.64:1 | Strong |

## 4. Review findings

### Positive
- The overall navy/charcoal foundation aligns with the approved visual direction.
- Text and muted text have strong static contrast against the primary dark surfaces.
- Teal and amber provide clear attention accents without requiring a bright arcade palette.
- Focus color is highly distinguishable from the primary surface.
- The Theme separates canvas, raised surface and inset surface rather than relying on one flat panel color.

### Risks and recommendations
1. **Danger text:** do not use `Danger` as the only color for normal-size text on `Surface`; the static ratio is 4.30:1. Pair it with a neutral readable label/icon or request a reviewed brighter text token.
2. **Edge:** `Edge` at 2.04:1 against `Surface` should remain decorative. Essential control boundaries need a stronger state/focus treatment or another visible shape cue.
3. **State semantics:** danger, pending, unavailable and completed must include text/icon/shape; do not rely on palette alone.
4. **Opacity:** contrast must be recalculated for actual transparency, overlays, gradients, image backgrounds and disabled states.
5. **Text scaling:** validate long strings, dynamic text scale, localization expansion and mobile viewport constraints in rendered screens.
6. **Focus:** confirm keyboard, gamepad and touch focus/selection states, not merely the presence of a focus color.
7. **Threat warnings:** keep the highest attention contrast reserved for authoritative critical warnings; do not let decorative amber or red compete with attack/hazard telegraphs.

## 5. Scope limitations

This review does not:
- modify `Theme.lua` or component code;
- assign final design tokens;
- validate rendered screenshots or actual Roblox UI compositing;
- establish WCAG conformance for the complete interface;
- certify color-vision accessibility;
- verify screen-reader, caption or controller behavior;
- approve the UI implementation for release.

The ratios are a useful early static check only. Actual acceptance requires rendered states across device sizes, transparency settings, focus modes, localization and reduced-effects settings.

## 6. Handoff

Agent 04 owns the client UI source and behavior. Agent 06 recommends preserving the current palette structure while correcting any red-text/edge-boundary uses revealed by screen-level review. No code changes are required solely from this document; the implementation owner should review the observations before promoting tokens.
