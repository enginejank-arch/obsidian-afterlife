# 68 - AFTERLIFE Provisional Reward, Disconnect and Survivor Victory Policy Recommendations

**Date:** 2026-12-26  
**Mode:** Policy design and source/contract reconciliation.  
**Execution boundary:** No Lua implementation, tests, playtests, Studio/runtime execution, publishing or deployment.

## 1. Purpose

P0 task 4 requires explicit RewardPolicy, DisconnectPolicy and SurvivorVictoryPolicy recommendations so the contracts can be completed without inventing numeric production values or silently claiming owner approval.

The recommendations below are provisional V1 defaults. They are versioned, require owner approval before operational use, and should fail closed if the runtime cannot identify the approved policy version.

## 2. RewardPolicy

### 2.1 Inputs

RewardPolicy must consume only an immutable MatchResults snapshot containing:
- MatchId, ResultId and ResultRevision;
- locked roster revision;
- participant UserId and assigned role;
- canonical participant outcome (Escaped, ActiveAtEnd, Eliminated, DisconnectedTerminal, ThreatForfeit, etc.);
- validated contribution ledger;
- objective/map/config version;
- RewardDefinitionVersion.

It must not query mutable MatchService state or trust client-submitted contribution totals.

### 2.2 Provisional reward model

Use three independent components:
1. **Participation floor:** modest deterministic grant for a participant who was admitted and meaningfully participated in the match. Exact minimum participation rule and values remain unapproved.
2. **Outcome component:** role-appropriate bonus for the immutable team result, without allowing a single participant to claim an outcome that contradicts their own terminal state.
3. **Validated contribution component:** bounded rewards for objective progress, resource delivery, crafting/building support, repairs, revives/rescues, valid counterplay and threat ability objectives.

Do not reward raw damage, downs, hit count, repeated interactions or time AFK as standalone farmable measures. Contribution scoring must be capped, deduplicated and versioned.

For the Threat role, reward validated pressure against objectives and meaningful ability use with readable counterplay, not simply survivor damage or match length. For survivors, reward cooperative objective completion, support and personal escape distinctly.

### 2.3 Eligibility and idempotency

- Every eligible participant in the immutable roster receives a deterministic GrantId.
- A disconnected participant remains eligible if their immutable result/contribution snapshot satisfies the same rule; their grant remains in the durable outbox until a valid profile session can apply it.
- Do not silently drop a participant because their Player instance has left.
- Grant payload includes RewardDefinitionVersion and canonical PayloadFingerprint.
- One immutable result revision maps to one stable grant identity per user and reward version.
- A changed policy must use a new RewardDefinitionVersion; it cannot reuse the old GrantId with a different payload.

No numeric currency, XP, level curve or contribution weights are approved by this document.

## 3. DisconnectPolicy

Disconnect is a participant state, not automatically damage or elimination.

### 3.1 Survivor disconnect

Provisional behavior:
- Record Disconnected with MatchId and last canonical participant state.
- Start a policy-controlled reconnect grace period.
- If the same participant rejoins through a verified recovery path before expiry, restore only the state permitted by the saved participant snapshot; never reset health, cooldowns, inventory or escape status.
- If grace expires, transition to DisconnectedTerminal. The participant is not counted as escaped.
- Do not let a pending disconnect count as eliminated until the grace decision is terminal.

A player who already Escaped or was Eliminated cannot rejoin as an active survivor.

### 3.2 Threat disconnect

Provisional behavior:
- Pause threat-controlled actions and prevent the disconnected threat from receiving a replacement role mid-match.
- Preserve the same MatchId and role assignment during a bounded reconnect grace period.
- If the threat does not recover before policy expiry, resolve a SurvivorVictory by forfeit and preserve participant-specific outcomes.
- Do not add an AI replacement in V1 until the older AI fallback requirement is reconciled with the current player-controlled threat architecture.

The exact pause behavior, reconnect path and grace duration remain owner-approved configuration, not hard-coded guesses.

### 3.3 Pre-start departure

Any locked-roster departure before ReadyToStart follows the Research/67 RosterLossPending path. Recommended default is abort-to-return; do not silently shrink the durable roster.

### 3.4 Infrastructure failure is not player disconnect

Server shutdown, DataStore outage, TeleportAsync uncertainty or server crash must create a recoverable pending state. They must not be translated into a survivor elimination or a threat forfeit without evidence.

## 4. SurvivorVictoryPolicy

Extraction readiness and individual escape are separate facts:
- ObjectiveService owns objective graph and extraction-system readiness.
- EscapeCoordinator validates the individual world interaction.
- SurvivorStateService owns each participant's terminal escape state.
- MatchService owns the final winner after reading one canonical participant snapshot.

### 4.1 Provisional V1 recommendation

Use **AtLeastOneEscaped** as the initial team victory rule:
- SurvivorVictory when one or more eligible survivors are recorded Escaped through the trusted extraction flow.
- The individual result still distinguishes Escaped from ActiveAtEnd, Downed, Eliminated and DisconnectedTerminal.
- Personal reward and recap use individual outcome, not only the team result.
- The extraction objective graph should require meaningful cooperative preparation before any individual can escape, preventing the rule from becoming a trivial solo rush.

ThreatVictory occurs when the extraction deadline is terminal and nobody escaped, or when all survivors are terminally unable to escape under the approved participant-state rules. A pending reconnect or unresolved result write must not be mistaken for a terminal outcome.

This recommendation is intentionally simple and testable as a design rule. Majority/all-escape alternatives remain future policy versions, not hidden implementation switches.

### 4.2 Required policy input/output tuple

Evaluate(snapshot, policyVersion) -> Decision, reason, policyVersion.

Decision is one of:
- Continue
- SurvivorVictory
- ThreatVictory
- Draw
- Pending

Snapshot must include:
- MatchId and phase;
- ExtractionReady and deadline state;
- roster revision;
- counts and UserIds for Escaped, Active, Downed, Revived, Eliminated, DisconnectedPending and DisconnectedTerminal;
- unresolved infrastructure/recovery flags.

The policy must be deterministic for the same snapshot and version. It must not mutate participant state or write rewards.

## 5. Why these defaults

- AtLeastOneEscaped provides a clear, understandable success condition while preserving individual outcomes and contribution-based rewards.
- Cooperative objective prerequisites keep extraction teamwork-oriented even when only one participant reaches the exit.
- A threat disconnect grace period avoids an immediate result from a transient network loss.
- A terminal forfeit avoids an indefinitely stalled match.
- No AI fallback avoids silently changing the player-controlled asymmetric role and introducing an unreviewed second threat behavior system.
- A deterministic, versioned reward model prevents retries from changing a player's grant.

These are design recommendations, not measured balance outcomes. They require owner approval and future balancing after a complete V1 exists; no playtesting is authorized now.

## 6. Future ideas

- Alternative SurvivorVictoryPolicy versions for event modes or map difficulty.
- Personal escape streaks that do not override the team outcome.
- Role-specific contribution breakdown with anti-farm caps.
- A disconnected participant recovery panel with clear grace-period state.
- Post-match timeline separating team victory from individual survival.
- Threat forfeit recap that distinguishes voluntary quit, network loss and server failure without exposing private telemetry.

## 7. Owner approval gates

- RewardDefinitionVersion and numeric reward values.
- Participation eligibility rule and minimum meaningful-play requirement.
- Contribution weights/caps and anti-farm rules.
- Survivor reconnect grace duration and recovery eligibility.
- Threat reconnect grace duration and pause behavior.
- AtLeastOneEscaped victory rule versus a threshold policy.
- Timeout behavior and draw eligibility.
- Whether AI threat fallback is removed from V1 or retained as a separately approved mode.

## 8. Status truth

- [x] RewardPolicy inputs, deterministic outputs and idempotency requirements defined.
- [x] DisconnectPolicy provisional behavior defined for survivors, threat, pre-start and infrastructure failure.
- [x] SurvivorVictoryPolicy interface and provisional AtLeastOneEscaped recommendation defined.
- [x] Numeric tuning and owner approvals explicitly preserved.
- [ ] Contracts reconciled to exact source tuples.
- [ ] Source modules authored (not authorized in this phase).
- [ ] Testing/verification (explicitly prohibited).
- [ ] Production approval.

No Lua implementation or testing occurred. AFTERLIFE remains incomplete, non-operational and not monetized.
