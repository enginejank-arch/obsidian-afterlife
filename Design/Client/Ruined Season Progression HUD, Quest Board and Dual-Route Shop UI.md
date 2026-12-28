# Ruined Season — Progression HUD, Quest Board and Dual-Route Shop UI

**Document ID:** RS-UI-PROG-001  
**Date:** 2026-12-27  
**Status:** UX specification; implementation and visual QA pending  
**Related:** [[Design/Client/Ruined Season UI Design System and Screen Concepts]], [[Design/Progression/Ruined Season Daily and Weekly Quest Board Specification]], [[Architecture/Ruined Season Salvage Economy, Progression and Prestige Architecture]]

## 1. Visual direction

Use the existing Ruined Season interface system: restrained charcoal surfaces, cool grey dividers, muted teal for selected navigation, desaturated green for stable/earned states, and a limited amber warning accent. Use generous spacing, consistent component dimensions and high contrast. Do not add a second visual language for progression.

The UI should communicate three values without clutter:
- Where the player is in their career.
- What they can earn next.
- How to obtain a cosmetic through Salvage or Robux.

Primary content remains readable at mobile scale. Do not rely on colour alone for status.

## 2. Lobby progression strip

Persistent lobby area:
- Prestige crest / P-number.
- Current cycle level.
- Compact progress bar to the next level.
- CareerLevel as the lifetime flex value.
- Current Salvage balance.
- A single route to open the full Progression panel.

Example presentation:
- Primary: **P3 · LEVEL 42**
- Secondary: **CAREER LEVEL 342**
- Progress: 310 / 345 XP
- Wallet: **12,400 Salvage**

The example values are illustrative only. Never display a client-predicted number as committed; update after receiving a profile snapshot.

In the match HUD, show only a compact progression chip when it can fit without reducing threat/map readability. Detailed progress and quest panels are lobby-only. No level toast should appear over a threat wind-up, objective prompt or end-of-match decision.

## 3. Lobby nameplates and player profiles

Lobby player card/nameplate may display:
- Player display name.
- Prestige crest and PrestigeCount.
- CareerLevel shown directly on the lobby nameplate as the permanent lifetime flex number.
- CurrentLevel in the player's own progression panel; compact nameplate may show it secondarily only if it remains readable.

Profile panel shows:
- CareerLevel (prominent lifetime stat, matching the value shown on the lobby nameplate).
- PrestigeCount and current cycle level.
- XP progress and next milestone.
- Earned titles, profile frames, crests and banners.
- Match record summary only when sourced from verified profile stats.

Do not put a global leaderboard in the first release. Local lobby flex and profile presentation satisfy the player promise without adding a global OrderedDataStore dependency or ranking service. If a global leaderboard is proposed later, it is a separate product decision and uses a derived ordered-data projection, never the profile as a leaderboard cache.

## 4. Progression panel

Tabs:
1. **Career** — CareerLevel, CurrentLevel, PrestigeCount, XP bar, milestone timeline and unlocked rewards.
2. **Prestige** — current prestige, next prestige rewards and the optional Prestige action when CurrentLevel >=100.
3. **Titles & Frames** — earned account-bound presentation and equipped display choices.

Prestige flow:
- The button is available only in the lobby and only when the server snapshot says CurrentLevel >= 100.
- Confirmation copy clearly states: current cycle level/XP reset to Level 1/0; CareerLevel, LifetimeXP, Salvage, inventory, cosmetics and existing rewards remain.
- Confirm and Cancel are equal visual choices. No countdown, pressure copy or automatic prestige.
- On success, show the newly granted prestige crest/title and the updated snapshot.
- On a network/persistence timeout, show a pending state and retry the same RequestId. Never optimistically reset the player's level.

## 5. Quest Board

Persistent lobby navigation opens **Quests** with three subtabs:
- **Daily** — three simple objectives, completion state, progress and reward.
- **Weekly** — four broader challenges; any three complete the core weekly board.
- **Long Contracts** — persistent role mastery such as 10 completed Threat matches.

Each card shows:
- Short title and plain-language objective.
- Progress current/target.
- Reward amounts in Salvage and XP.
- Status: In Progress, Completed, Reward Credited.
- Local display of server UTC reset.
- No modal claim step because reward is automatically credited.

Quest completion feedback is a small toast after a safe result or when the player returns to the lobby. A quest card should never pulse continuously, shake or use a flashing urgency timer.

## 6. Dual-route cosmetic shop

Every active SKU detail page shows two clearly separate actions:
- **Buy with Salvage** — exact server-supplied Salvage price and current balance.
- **Buy with Robux** — current price returned by Roblox for the current player/platform.

Do not label Salvage as a Developer Product. The Robux button opens the Roblox Developer Product purchase prompt; the Salvage button submits an in-experience currency purchase intent.

The UI must show:
- Cosmetic name, category, image/preview and description.
- Available copy quantity (for example, **Available ×3**) rather than a Boolean Owned label.
- Equipped, Match Reserved, In Trade or Recovery Pending state.
- Salvage cost, current wallet and shortfall.
- Current player-specific Robux price where available.
- A clear transaction result: Purchase Pending, Purchase Confirmed, Insufficient Salvage, Catalog Unavailable, or Try Again.

Never predict purchase success from button taps or PromptProductPurchaseFinished. Confirm the Robux route from the receipt grant response and the Salvage route from the committed profile response.

## 7. Inventory and cosmetic lifecycle

Inventory groups identical available copies into one row with a quantity; a detail view shows each copy's state when needed:
- Available.
- Equipped (lobby-only persistent cosmetics).
- Reserved for current match.
- In Trade / Escrow.
- Consumed on authoritative death.
- Returned after escape/survival.
- Recovery Pending.

Do not display consumed copies as available. A death-loss toast names the consumed copy and explains that unreserved duplicates remain. Emotes and profile banners are persistent under OD-070. Prestige unlocks are bound account presentation, not cosmetic copies subject to death-loss.

## 8. Navigation and responsive behaviour

- Reuse existing lobby navigation and shop panel; do not add five overlapping top-level buttons.
- Group Shop, Locker, Quests, Progression and Exchange into a consistent panel/tab pattern.
- Preserve back navigation, selected tab, controller focus and mobile thumb reach.
- Anchor panels inside device safe areas and scale with UIScale/constraints rather than fixed pixel assumptions.
- Support large text, localization expansion, keyboard/mouse, gamepad and touch.
- Avoid long text columns, microcopy-only colour coding, tiny badges and nested modal stacks.
- Keep loading, empty, disabled, error, retry and stale-snapshot states explicitly designed.

## 9. Visual acceptance

- 16:9 desktop, 16:10 laptop and narrow mobile portrait reviewed.
- No clipped balances, prices, quest descriptions, reset times or prestige counts.
- Text contrast meets the existing UI bible; text scaling does not overlap actions.
- Controller focus order stays visible on every tab and modal.
- No panel steals focus when a notification arrives.
- No full-screen interruption during a live match.
- Profile flex remains readable with six-digit and larger CareerLevel values.
- Large numbers use compact display formatting in small labels but exact full value remains available on profile.
- Low graphics/reduced effects still show all status information through text and static icons.