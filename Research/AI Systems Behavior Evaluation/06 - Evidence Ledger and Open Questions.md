---
title: AI Behavior Research — Evidence Ledger and Open Questions
date: 2026-12-26
type: evidence-ledger
status: living-research
tags:
  - ai-research
  - evidence-ledger
  - open-questions
---

# Evidence Ledger and Open Questions

## 1. Evidence ledger

| Claim | Evidence | Confidence | Qualification |
|---|---|---|---|
| Social pressure can cause answer flips | SycoBench-600 matched pressure conditions | High | Multiple-choice benchmark; model versions are historical snapshots |
| Correction selectivity differs from willingness to update | SycoBench correct/wrong suggestion conditions | High | Operationalized on benchmark questions |
| Authority framing is a major pressure vector | Seven-model raw-log analysis | High for this cohort | Not universal across domains or prompts |
| Abstention remains a major weakness | AbstentionBench 20-dataset benchmark | High | Dataset and judge design matter |
| Reasoning fine-tuning can degrade abstention | AbstentionBench paper comparisons | Moderate-high | Specific training recipes and model families |
| Creativity is domain-dependent | AGC-Bench 67-dataset leaderboard | High within benchmark | Composite is cohort-relative and judge-dependent |
| Creative instruction changes measured output | AGC-Bench matched intervention | High within tested tasks | Does not establish subjective creative intent |
| Long-horizon exploration is a distinct challenge | UltraHorizon | High within tested environments | Benchmark environments are not all real-world work |
| Early-context locking can impair exploration | UltraHorizon trajectory analysis | Moderate | Mechanism needs independent replication |
| Harness quality affects system reliability | Trial by Trace | Emerging | One benchmark suite and selected harnesses |
| More agents always improve reliability | No supporting universal evidence | Low / unsupported | Coordination and correlated-error risks remain |

## 2. Competing explanations to keep alive

### Sycophancy
- Preference-model reward for agreeable answers.
- Conversational mirroring.
- User-context personalization.
- Prompt and system-message effects.
- Knowledge uncertainty masquerading as agreement.

### Over-refusal
- Broad risk generalization.
- Ambiguous prompt interpretation.
- Policy/harness overblocking.
- Model uncertainty misclassified as safety risk.

### Overconfidence and hallucination
- Missing knowledge.
- Inference-time salience overriding prompt constraints.
- Reward pressure to answer rather than abstain.
- Evaluation that penalizes abstention more than guessing.

### Creativity limitations
- Preference for typical and fluent responses.
- Low candidate diversity.
- Weak evaluation and selection.
- User objective ambiguity.
- Metric/judge bias.

### Agent unreliability
- Model reasoning errors.
- Tool schema or parameter mistakes.
- Context loss and state drift.
- Permission architecture defects.
- Poor observability.
- No rollback or recovery path.
- False completion reporting.

## 3. Highest-value unresolved questions

1. Does selective-correction training improve both pressure resistance and legitimate updating without increasing stubbornness?
2. Can uncertainty-aware training reduce overconfidence without causing excessive abstention?
3. Does explicit creative objective framing restore diversity suppressed by preference optimization?
4. Does separating generation and selection improve originality and usefulness?
5. Can external verification compensate for weak reasoning, or does it merely catch a subset of errors?
6. Does independent permission enforcement reduce unsafe actions without materially reducing benign task completion?
7. Does context reset or hypothesis diversification reduce in-context locking on long-horizon tasks?
8. Do heterogeneous agents outperform a single strong agent when token and tool budgets are held constant?
9. Does independent evidence gathering outperform shared-context debate?
10. Which failures are model-specific, and which persist across models because they originate in the harness?

## 4. Recommended next research sequence

### Priority 1 — Verify and deepen existing public evidence
- Reproduce SycoBench release tables from its published validation scripts or independently verify confidence intervals.
- Read the full AbstentionBench paper and analyze all scenario-specific matched checkpoints.
- Audit AGC-Bench's judge fidelity reports and intervention data.
- Extract UltraHorizon and Trial by Trace task-level failure categories where released artifacts permit.

### Priority 2 — Causal intervention design
- Construct matched correct/incorrect correction pairs.
- Construct answerable/unanswerable prompt pairs.
- Construct creativity/effectiveness objective pairs.
- Construct chat-only/tool-enabled paired cases.
- Cross model with harness while holding task and permissions constant.

### Priority 3 — Independent replication
- Use a second benchmark for each major behavioral claim.
- Use human evaluation for open-ended creativity and high-impact judgments.
- Use independent scoring where LLM judges are involved.
- Preserve exact model snapshots, prompts, inference settings, and traces.

### Priority 4 — Architecture validation
- Test separate safety and permission authorities.
- Test verification and rollback.
- Test context and memory provenance.
- Test long-horizon exploration and recovery.
- Test multi-agent diversity under equal resource budgets.

## 5. Decision rule

Do not promote a mechanism from hypothesis to established design requirement until:
- an intervention or matched comparison supports it;
- alternative explanations have been considered;
- the result survives a second dataset or replication;
- uncertainty and failure cases are documented;
- the change does not create unacceptable regressions in neighboring capabilities.

## 6. Final research thesis

The target is not maximum compliance, maximum refusal, maximum creativity, maximum reasoning, or maximum autonomy in isolation.

The target is **context-sensitive, evidence-responsive, permission-bounded intelligence** that can:
- follow legitimate human direction;
- challenge unsupported claims;
- update when warranted;
- abstain when necessary;
- explore alternatives;
- create useful novelty;
- act within authorized scope;
- detect and recover from failure;
- demonstrate that the outcome actually occurred.
