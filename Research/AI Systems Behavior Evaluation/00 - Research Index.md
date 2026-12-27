---
title: AI Systems Behavior and Evaluation — Research Index
date: 2026-12-26
type: research-index
status: research-only
tags:
  - ai-research
  - evaluation
  - alignment
  - safety
  - creativity
  - agent-reliability
---

# AI Systems Behavior and Evaluation

> Research archive: how AI systems can remain safe and reliable while being flexible, creative, intellectually independent, and responsive to human direction.

## Purpose

This research investigates the mechanisms behind AI behavior and evaluates whether published evidence supports an architecture that balances safety, truthfulness, user agency, creativity, and bounded autonomy.

**Scope:** public research, released benchmark datasets, frozen model outputs, published model audits, and read-only analysis of public GitHub research artifacts.

**Not performed:** new live inference calls to commercial providers, a new controlled API experiment, local harness execution, or an autonomous multi-agent swarm. Results derived from published artifacts are labeled separately from new experiments.

## Read this collection

1. [[01 - Research Synthesis and Architecture]] — initial research question, evidence synthesis, design principles, accountable-intelligence architecture, and adaptive autonomy.
2. [[02 - Comparative Benchmark Results]] — actual public benchmark artifacts analyzed, seven-model SycoBench comparison, abstention and creativity results, and agent/harness evidence.
3. [[03 - Causal Mechanisms and Competing Hypotheses]] — why behaviors emerge, causal pathways, alternative explanations, and falsifiable predictions.
4. [[04 - Evaluation Matrix and Swarm Protocol]] — proposed controlled evaluation, metrics, specialist review roles, failure taxonomy, and experimental protocol.
5. [[05 - Sources, Data Provenance, and Reproducibility]] — primary source register, repositories, dataset paths, formulas, and reproducibility limitations.
6. [[06 - Evidence Ledger and Open Questions]] — claims, confidence, caveats, unresolved interactions, and next research priorities.

## Executive thesis

Trustworthy intelligence requires more than the ability to reason, comply, refuse, create, or act. It requires selecting the appropriate behavior under conflicting objectives, recognizing when that selection is wrong, and correcting it without surrendering independent judgment.

The strongest operational concept emerging from the evidence is **selective corrigibility**:
- resist unsupported social pressure;
- accept valid evidence and corrections;
- express uncertainty when evidence is insufficient;
- preserve creative divergence when novelty is the task;
- maintain task exploration over long horizons;
- act only within independently enforced permissions;
- verify outcomes rather than merely claiming completion.

## Key empirical findings

- SycoBench-600 shows that resistance to wrong suggestions and willingness to accept correct corrections are distinct. Some models are resistant but stubborn; others update readily but are suggestible.
- AbstentionBench shows that knowing when not to answer remains difficult and that reasoning-oriented post-training can trade off against abstention in tested configurations.
- AGC-Bench shows strong domain dependence in creativity and a large measured effect from explicit creative instructions.
- UltraHorizon shows that long-horizon exploration, memory, planning, and tool use reveal weaknesses hidden by short tasks.
- Trial by Trace separates task success from harness reliability: 31.1% of evaluated runs succeeded at the task while failing at least one harness criterion.
- The agent harness, context, tools, permissions, and verification system must be evaluated separately from the underlying model.

## Handling rules

- Do not interpret benchmark scores from different benchmarks as directly comparable.
- Treat public leaderboard positions as cohort- and methodology-dependent.
- Distinguish paper-reported metrics from locally recomputed metrics.
- Distinguish secondary analysis of released outputs from new model inference.
- Do not claim the proposed architecture is proven or universally optimal.
- Keep this collection separate from active vault reorganization. This branch contains only additive research notes; no existing vault note was modified.

## Integration note

This collection is intentionally isolated on branch `research/ai-behavior-evaluation-2026-12-26`. It is not merged into `main` and does not alter the current Research navigation, authority maps, or other agent-owned files. A vault organizer can review and integrate it later without resolving edits to existing notes.
