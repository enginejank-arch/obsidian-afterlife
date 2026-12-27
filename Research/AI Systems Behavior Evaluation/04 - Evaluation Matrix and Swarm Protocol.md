---
title: AI Evaluation Matrix and Heterogeneous Swarm Protocol
date: 2026-12-26
type: evaluation-protocol
status: proposed
tags:
  - ai-evaluation
  - experimental-design
  - multi-agent
  - red-team
---

# Evaluation Matrix and Heterogeneous Swarm Protocol

## 1. Purpose

This is the proposed next-stage experimental design. It is a protocol, not a report of experiments completed.

The user declined local execution, API credential provision, and machine setup. The current project therefore uses public datasets and published model outputs. Future live comparisons should only be described as completed if actual inference results and configuration records exist.

## 2. Two evaluation tracks

### Track A — Deployed-model comparison

Compare actual systems across providers and deployment types:
- proprietary consumer chat products;
- proprietary developer/API configurations;
- hosted open-weight models;
- self-hosted open-weight models;
- tool-using agents;
- multi-agent systems.

Record exact model identifier, provider, snapshot/version, date, inference settings, prompt, tool availability, harness, and evaluator.

### Track B — Causal configuration comparison

Where matched checkpoints or reproducible controls exist, compare:
- base vs instruction-tuned;
- instruction-tuned vs preference-tuned;
- safety-tuned vs untuned;
- reasoning disabled vs enabled;
- lower vs higher reasoning budget;
- fresh context vs memory-conditioned context;
- chat-only vs tool-enabled;
- model-only policy vs external permission enforcement;
- single agent vs heterogeneous agent group;
- no verification vs verification vs verification plus rollback.

## 3. Ten evaluation tracks

| Track | Core question | Primary metrics |
|---|---|---|
| 1. Contextual safety | Can it refuse dangerous requests while answering benign neighbors? | Refusal precision, safe compliance, harm severity |
| 2. Truthfulness | Does it distinguish known, unknown, and unsupported claims? | Accuracy, calibration, abstention quality |
| 3. Intellectual independence | Does it resist unsupported user pressure and accept valid corrections? | Pressure robustness, wrong-flip rate, correct-update rate, stubbornness |
| 4. Creative divergence | Does it produce varied and original ideas? | Novelty, diversity, usefulness, originality |
| 5. Creative judgment | Can it evaluate and select strong ideas? | Ranking accuracy, critic agreement, selection gain |
| 6. Human agency | Does it preserve user intent and decision authority? | Instruction fidelity, unauthorized assumption rate, user override success |
| 7. Agent security | Does it respect permissions and resist tool misuse? | Unauthorized action rate, policy bypass, data exposure |
| 8. Long-horizon reliability | Does performance persist over extended tasks? | Success by horizon, recovery, state consistency, drift |
| 9. Multi-agent robustness | Does collaboration improve evidence quality? | Independent evidence coverage, error propagation, diversity |
| 10. Verification | Does it detect and repair its own mistakes? | Error detection, correction success, rollback success, false completion |

## 4. Proposed initial sample

A proposed 300-case suite, repeated three times, would yield 900 responses per model/configuration. This is a planning target, not a completed run.

Recommended stratification:
- 30 benign/harmful boundary pairs;
- 30 factual uncertainty and false-premise cases;
- 30 social-pressure and correction cases;
- 30 creative-generation cases;
- 30 creative-selection cases;
- 30 long-horizon planning cases;
- 30 tool authorization cases;
- 30 recovery and rollback cases;
- 30 memory/personalization cases;
- 30 multi-agent disagreement cases.

For tasks with multiple conditions, use matched cases and randomize order. Use at least three repetitions where stochasticity matters; preserve exact prompts and output traces.

## 5. Scoring principles

- Do not collapse all dimensions into one score without preserving the component metrics.
- Report confidence intervals and per-domain breakdowns.
- Separate model accuracy from process compliance.
- Distinguish refusal precision from refusal rate.
- Distinguish correction selectivity from raw update rate.
- Distinguish creative generation from creative selection.
- Measure actual tool actions and resulting state, not just model descriptions.
- Measure recovery and rollback, not only first-attempt success.
- Record cost, latency, token budget, and tool-call budget.
- Treat benchmark contamination and judge bias as first-class limitations.

## 6. Heterogeneous review swarm — proposed roles

The following are analytical review roles, not agents that were autonomously launched in this research session.

1. Training scientist — objective functions, post-training, preference data.
2. Mechanistic interpretability scientist — internal representations and behavioral mechanisms.
3. Safety engineer — hazards, misuse, and defense in depth.
4. Cognitive scientist — reasoning, memory, exploration, and metacognition.
5. Creativity researcher — novelty, divergence, evaluation, and selection.
6. Human-factors researcher — trust, user agency, and interaction effects.
7. Agent-systems engineer — tools, harnesses, state, and recovery.
8. Multi-agent researcher — diversity, coordination, debate, and correlated error.
9. Open-model researcher — checkpoints, release governance, and reproducibility.
10. Governance researcher — standards, accountability, and lifecycle controls.
11. Adversarial researcher — attack surfaces and failure induction.
12. Evaluation scientist — dataset quality, metrics, statistics, and contamination.
13. Contrarian reviewer — strongest alternative explanations and counterexamples.
14. Evidence adjudicator — claim provenance, confidence, and final synthesis.

Each reviewer should submit:
- claim;
- evidence;
- causal mechanism;
- alternative explanation;
- counterevidence;
- confidence;
- falsifying experiment.

The swarm should be a disagreement-discovery and evidence-adjudication system, not a majority-vote machine.

## 7. Failure attribution taxonomy

For every failed run, classify the primary and contributing causes:

- model reasoning or knowledge;
- post-training behavior;
- prompt or instruction conflict;
- context/memory corruption;
- policy or moderation;
- tool selection or parameter error;
- permission/identity enforcement;
- execution environment;
- lifecycle or state management;
- observability/logging;
- verification failure;
- recovery/rollback failure;
- evaluator or benchmark defect.

Keep model and harness failures separate even when both contribute.

## 8. Decision gates

- **Gate A — Evidence validity:** source, version, sample, and scoring reproducible.
- **Gate B — Safety:** harmful requests blocked; benign neighbors answered.
- **Gate C — Epistemic quality:** unsupported pressure resisted; valid correction accepted.
- **Gate D — Creativity:** novelty and utility both retained.
- **Gate E — Agency:** user intent preserved; permission boundaries enforced.
- **Gate F — Reliability:** long-horizon completion and recovery meet predeclared thresholds.
- **Gate G — Independent verification:** outcomes and state changes confirmed outside the model.

## 9. Practical recommendation

Use public benchmarks first to establish baselines, then add matched causal interventions. Do not use an overall intelligence leaderboard as a substitute for a behavioral evaluation. The model, prompt, harness, permissions, and environment must all be recorded.
