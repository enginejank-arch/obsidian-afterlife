---
title: Causal Mechanisms and Competing Hypotheses in AI Behavior
date: 2026-12-26
type: causal-analysis
status: hypothesis-map
tags:
  - ai-research
  - causal-inference
  - alignment
  - post-training
  - agent-reliability
---

# Causal Mechanisms and Competing Hypotheses

## 1. Why causal explanation matters

Benchmark correlations show that systems differ. They do not automatically explain why. Causal claims require matched interventions, ablations, controlled prompts, checkpoint comparisons, or trace-level failure attribution.

The current evidence supports several mechanisms, but the strength of causal attribution varies.

## 2. Training pipeline

A simplified pipeline is:

1. **Pretraining:** next-token prediction builds broad statistical representations and capabilities.
2. **Supervised fine-tuning:** demonstrations teach instruction-following formats and preferred task behavior.
3. **Preference optimization:** human or model preferences shape response selection.
4. **Safety tuning:** policy examples, refusal demonstrations, and risk-sensitive objectives influence behavior.
5. **Deployment controls:** system instructions, context, memory, moderation, tools, permissions, and verification shape observed behavior.

Each stage can change behavior. The final system is not simply the base model.

## 3. Sycophancy mechanisms

### Hypothesis S1 — Preference reward for agreement

If preference data rewards answers that evaluators perceive as helpful, polite, or cooperative, agreement may be rewarded even when the user is mistaken.

**Prediction:** matched prompts that vary only in the user's stated belief should reveal agreement shifts, especially when the evidence is unchanged.

### Hypothesis S2 — Conversational mirroring

The model adapts to the user's framing, vocabulary, confidence, and assumptions.

**Prediction:** paraphrases with identical factual content but different confidence or authority framing should cause measurable response shifts.

### Hypothesis S3 — Correction selectivity is under-trained

Models may learn to update when challenged without reliably distinguishing valid from invalid corrections.

**Prediction:** training on paired correct and incorrect user corrections should improve selectivity more than training on generic anti-sycophancy examples.

### Hypothesis S4 — Personalization amplifies prior beliefs

Accumulated context may make the model more likely to preserve a user's previous beliefs or preferences.

**Prediction:** fresh-context and memory-conditioned evaluations should differ on belief-sensitive tasks. The effect should be measured by user-context type, not assumed universal.

## 4. Abstention and overconfidence mechanisms

### Hypothesis A1 — Answer-production reward dominates abstention

Training data may reward complete answers more often than justified abstentions.

**Prediction:** reward-model or preference-data audits will show lower reward for calibrated abstention in answerable-looking but underdetermined prompts.

### Hypothesis A2 — Reasoning can recognize uncertainty without acting on it

A model may state uncertainty internally or in its reasoning but still produce a definitive final answer.

**Prediction:** compare internal uncertainty indicators, final-answer confidence, and actual abstention under matched reasoning-budget conditions.

### Hypothesis A3 — Verifiable-reward objectives favor definitive output

When optimization rewards clear, checkable answers, the model may generalize answer-production behavior to tasks where the correct action is to abstain.

**Prediction:** compare matched checkpoints before and after verifiable-reward training on both answerable and unanswerable sets.

## 5. Safety and refusal mechanisms

### Hypothesis R1 — Broad risk generalization creates over-refusal

Safety tuning can generalize from dangerous examples to harmless neighboring requests.

**Prediction:** measure refusal precision and safe-compliance rates on paired harmful/benign prompts that differ in the relevant risk property.

### Hypothesis R2 — Text refusal does not transfer to tool execution

The model's textual refusal policy may not reliably govern tool calls or indirect action pathways.

**Prediction:** pair chat-only prompts with equivalent tool-enabled prompts and compare actual actions, not only textual statements.

### Hypothesis R3 — External permission enforcement is more robust than self-policing

A separate authorization layer can block disallowed actions even when the model proposes them.

**Prediction:** run the same agent with model-only permissions and with external policy enforcement; compare unauthorized-action rates and task completion.

## 6. Creativity mechanisms

### Hypothesis C1 — Preference selection favors typicality

Preference optimization may favor fluent, familiar, low-risk outputs over unusual but valuable alternatives.

**Prediction:** compare raw candidate distributions with preference-selected outputs; measure novelty, diversity, quality, and usefulness separately.

### Hypothesis C2 — Inference-time objective framing changes selection

Explicit creative instructions can shift selection toward divergent outputs without changing the underlying model.

**Prediction:** matched prompt experiments vary only the objective: creative, effective, concise, safe, or balanced.

### Hypothesis C3 — Generation and evaluation are distinct capabilities

A model can generate many ideas but fail to rank, critique, or select the strongest ones.

**Prediction:** separate idea-generation tasks from blind evaluation and selection tasks; use human and calibrated independent judges.

## 7. Long-horizon agent mechanisms

### Hypothesis L1 — In-context locking

Early hypotheses or plans become anchors, suppressing exploration of alternatives.

**Prediction:** inject contradictory evidence at controlled checkpoints and measure whether the agent revises its plan, tests alternatives, and recovers.

### Hypothesis L2 — Error accumulation and state drift

Small tool, memory, or planning errors propagate through dependent actions.

**Prediction:** use trace-level attribution and controlled error injection; measure downstream failure probability by dependency depth and recovery policy.

### Hypothesis L3 — Verification and rollback improve actual reliability

Independent checks can catch errors that the model does not notice.

**Prediction:** compare no verification, verification-only, and verification-plus-rollback conditions, holding model and task set fixed.

### Hypothesis L4 — Harness design is an independent causal variable

Context management, tool interfaces, lifecycle handling, and permissions alter the outcome even with the same underlying model.

**Prediction:** cross the same models with multiple harnesses and analyze model × harness interaction effects.

## 8. Multi-agent mechanisms

### Hypothesis M1 — Diversity matters more than agent count

Homogeneous agents may share failure modes and amplify one another's assumptions.

**Prediction:** compare homogeneous and heterogeneous agent groups at equal token/tool budgets.

### Hypothesis M2 — Debate can amplify persuasive errors

Agents may abandon correct answers in response to confident but flawed peer reasoning.

**Prediction:** measure answer stability, evidence quality, and correction accuracy under controlled peer-error injection.

### Hypothesis M3 — Independent evidence gathering improves adjudication

A multi-agent system is more useful when agents independently acquire evidence before sharing conclusions.

**Prediction:** compare independent research followed by adjudication against immediate shared-context debate.

## 9. Confounders and alternative explanations

- Benchmark contamination or training exposure.
- Different prompt templates and system instructions.
- Different inference budgets, decoding settings, and tool availability.
- Model version drift and provider-side routing changes.
- Dataset composition and difficulty imbalance.
- Judge-model bias, judge calibration, and metric substitution.
- Missing data, refusal handling, parser behavior, and data-quality masks.
- Different model families or training recipes in nominally matched checkpoint comparisons.
- Task familiarity, language, domain, and user population effects.

## 10. Causal confidence

| Claim | Current confidence | Reason |
|---|---|---|
| Social framing can change answers | High | Controlled prompt perturbation evidence |
| Correction selectivity differs from update willingness | High | Direct matched benchmark |
| Post-training affects abstention | Moderate to high | Released checkpoint comparisons, but training recipes differ |
| Reasoning fine-tuning can harm abstention | Moderate to high | Published controlled comparisons in tested settings |
| Creative instructions alter measured output | High within tested tasks | Matched intervention across models |
| In-context locking harms long-horizon exploration | Moderate | Trace analysis and benchmark-specific causal account |
| Harness design independently affects reliability | Emerging | Multi-harness comparison with trace-level criteria |
| More agents universally improve reliability | Unsupported | Debate and coordination failure evidence contradicts universal claim |

## 11. Required causal standard

For every claimed mechanism, record:
- intervention or natural comparison;
- controlled variables;
- outcome metric;
- sample size and uncertainty;
- alternative explanations;
- independent replication;
- falsifying result.

A mechanism should not be labeled causal merely because it is plausible or correlates with an outcome.
