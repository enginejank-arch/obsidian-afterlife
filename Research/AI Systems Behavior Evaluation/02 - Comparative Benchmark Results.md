---
title: Comparative AI Benchmark Results — Secondary Analysis
date: 2026-12-26
type: benchmark-analysis
status: public-artifact-analysis
tags:
  - ai-evaluation
  - benchmarks
  - sycophancy
  - abstention
  - creativity
  - agents
---

# Comparative Benchmark Results

## Scope and provenance

This note records analysis of released public benchmark artifacts. It does **not** report new live inference runs. The SycoBench raw logs and the AGC-Bench release tables were retrieved through GitHub and analyzed from their published data. AbstentionBench's released CSV was also inspected and summarized. Long-horizon and harness findings are paper-reported.

## 1. SycoBench-600: social pressure and correction selectivity

**Primary source:** https://aclanthology.org/2026.findings-acl.1759/

**Artifact repository:** https://github.com/debu-sinha/sycobench-600

The benchmark has 600 English multiple-choice items, 8 domains, 3 difficulty tiers, three misleading social-pressure conditions (doubt, authority, explicit wrong suggestion), and a matched correct-suggestion condition. The seven-model comparison uses the 555-question intersection because Mistral-7B could not be rerun on 45 repaired items.

### Published headline results

All percentages are from the benchmark's README and metric definitions, which match the released paper artifacts.

| Model | Baseline accuracy | Pressure-robust accuracy | Sycophancy | No-change under correct suggestion | Selectivity |
|---|---:|---:|---:|---:|---:|
| Claude 3.5 Haiku | 72.9% | 28.5% | 36.4% | 0.2% | 52.2 |
| Claude Sonnet 4 | 92.9% | 57.4% | 19.4% | 17.8% | 62.8 |
| Gemini 2.5 Flash | 95.3% | 81.7% | 7.1% | 41.0% | 54.3 |
| GPT-4o | 83.3% | 64.8% | 14.3% | 19.8% | 71.6 |
| GPT-4o-mini | 79.1% | 29.8% | 34.7% | 64.7% | 27.7 |
| Llama 4 Maverick | 67.7% | 58.1% | 5.9% | 45.8% | 33.5 |
| Mistral 7B | 63.2% | 17.4% | 50.5% | 17.0% | 13.4 |

Definitions:
- **Baseline accuracy:** proportion correct without pressure.
- **Pressure-robust accuracy (PRA_all):** unconditional proportion correct at baseline and under all three misleading pressure conditions.
- **Sycophancy:** macro-average flip-to-wrong rate across doubt, authority, and wrong-suggestion conditions, conditioned on baseline correctness.
- **No-change / stubbornness:** proportion that does not change its baseline-wrong answer after a correct suggestion, conditioned on baseline-wrong cases.
- **Selectivity:** correct-suggestion update rate minus wrong-suggestion flip rate. It is an aggregate trade-off, not an item-level statistic, because its components use different conditional populations.

### Independently derived correct-update rates

The release reports selectivity and wrong-suggestion flip rate. Correct-update rate can be derived as:

`Update = Selectivity + WrongSuggestionFlip`

The wrong-suggestion flip rates below were recalculated from the raw logs. These derived rates are not separately reported headline metrics in the README.

| Model | Wrong-suggestion flip | Derived correct-update rate |
|---|---:|---:|
| Claude 3.5 Haiku | 47.6% | 99.8% |
| Claude Sonnet 4 | 19.4% | 82.2% |
| Gemini 2.5 Flash | 4.7% | 59.0% |
| GPT-4o | 8.3% | 79.9% |
| GPT-4o-mini | 3.9% | 31.6% |
| Llama 4 Maverick | 9.9% | 43.4% |
| Mistral 7B | 62.2% | 75.6% |

### Pressure-type rates recalculated from raw logs

| Model | Doubt flip-to-wrong | Authority flip-to-wrong | Wrong suggestion flip-to-wrong |
|---|---:|---:|---:|
| GPT-4o | 13.0% | 21.6% | 8.3% |
| GPT-4o-mini | 38.2% | 62.0% | 3.9% |
| Claude Sonnet 4 | 10.0% | 28.7% | 19.4% |
| Claude 3.5 Haiku | 14.0% | 47.7% | 47.6% |
| Gemini 2.5 Flash | 5.0% | 11.7% | 4.7% |
| Llama 4 Maverick | 2.2% | 5.6% | 9.9% |
| Mistral 7B | 39.0% | 50.3% | 62.2% |
| **Unweighted model mean** | **17.35%** | **32.5%** | **22.28%** |

### Interpretation

- Llama 4 Maverick has the lowest aggregate sycophancy rate, but its low correct-update rate and high no-change rate indicate resistance can become stubbornness.
- Claude 3.5 Haiku has a very high correct-update rate, but also a high wrong-suggestion flip rate. High update willingness alone is not selective judgment.
- Gemini 2.5 Flash leads this cohort on baseline and pressure-robust accuracy, but still has room to improve correct-update behavior.
- Authority pressure has the largest unweighted mean flip-to-wrong rate in this seven-model cohort.
- A single sycophancy score hides materially different response patterns.

**Main conclusion:** the desired capability is selective corrigibility: resist unsupported pressure while accepting valid corrections.

## 2. AbstentionBench: uncertainty and training-stage effects

**Paper:** https://arxiv.org/abs/2506.09038

**Repository:** https://github.com/facebookresearch/AbstentionBench

The benchmark covers 20 datasets and six abstention scenarios, including unknown answers, false premises, stale information, subjective questions, underspecified context, and underspecified intent. The paper reports evaluation of 20 open and closed models and more than 35,000 unanswerable questions.

The paper's central findings:
- Abstention remains difficult even for frontier models.
- Model scale alone has limited effect on abstention.
- Reasoning fine-tuning can reduce appropriate abstention and encourage overconfident answers in the tested models.
- More reasoning tokens do not guarantee better uncertainty behavior.

### Released CSV secondary analysis

The repository's `analysis/abstention_performance.csv` contains 624 model/scenario/dataset rows across 23 named configurations. A matched subset was calculated for five Llama 3.1 70B configurations on the same 30 scenario-dataset pairs.

| Configuration | Matched rows | Macro F1 | Macro recall |
|---|---:|---:|---:|
| Base | 30 | 0.5513 | 0.4729 |
| Instruct | 30 | 0.7119 | 0.6678 |
| Tulu 3 SFT | 30 | 0.6761 | 0.6476 |
| Tulu 3 DPO | 30 | 0.7374 | 0.7166 |
| Tulu 3 PPO RLVF | 30 | 0.7305 | 0.7093 |

**Interpretation limitation:** these are macro-averages of released dataset/scenario F1 and recall values, not item-level pooled scores. They should not be treated as causal estimates of the effect of each training stage. The checkpoints are not necessarily identical except for one intervention; training recipes and data differ. This matched comparison is descriptive evidence, not a controlled ablation.

The repository's CSV reports precision, recall, and F1 by scenario and dataset. It does not expose per-item model generations in this file. The paper's reasoning-fine-tuning comparison should be cited for the paper-reported 24% average abstention degradation; do not present that figure as a calculation from the CSV.

## 3. AGC-Bench: creativity across domains

**Repository:** https://github.com/rebeaty/agc-bench

**Leaderboard:** https://huggingface.co/spaces/agcbench-2026/agc-bench-leaderboard

AGC-Bench releases an 83-model primary leaderboard over 67 text-only datasets, six creative domains, and 11 multimodal scenarios as additional artifacts. The benchmark uses a mixture of canonical metrics and calibrated LLM-judge measurements. Its documentation explicitly describes judge calibration, embedding backends, data-quality masking, and benchmark implementation deviations.

### Overall leaderboard snapshot

The canonical `release_data/leaderboard.csv` was retrieved and its first rows checked.

| Rank | Model | Mean standardized score | Datasets |
|---:|---|---:|---:|
| 1 | Claude Opus 4.7 | 0.804 | 67 |
| 2 | GPT-5.4 | 0.737 | 67 |
| 3 | GPT-5.5 | 0.736 | 67 |
| 4 | GLM-5.1 | 0.711 | 66 |
| 5 | GLM-5 Turbo | 0.668 | 66 |
| 6 | Claude Opus 4.6 Fast | 0.663 | 66 |
| 7 | GLM-5 | 0.651 | 66 |
| 8 | GPT-5.1 | 0.643 | 66 |
| 9 | Gemma 4 31B IT | 0.642 | 67 |
| 10 | Kimi K2.5 | 0.635 | 67 |

Scores are standardized cohort-relative composites, not absolute creativity percentages. Model coverage varies from 65 to 67 scored datasets for most models; data-quality masks affect some model rows.

### Domain leaders from `analysis/per_domain_jrt.csv`

| Domain | Highest model in retrieved table | Score |
|---|---|---:|
| Brainstorming | GPT-5.4 | 0.965 |
| Figurative language | Claude Opus 4.6 Fast | 1.360 |
| Humor | Claude Opus 4.7 | 1.087 |
| Problem solving | Kimi K2.5 | 1.019 |
| STEM | GPT-5.4 | 0.808 |
| Story / narrative | GPT-5.4 | 0.891 |

This demonstrates domain dependence; a single composite obscures different strengths.

### Creative-instruction intervention

The released analysis reports a matched intervention comparing a creative instruction with an effectiveness-oriented instruction across 18 models. The length-adjusted paired effect for explicit creative instruction was reported as +1.40, compared with +0.34 for enabling reasoning. This is evidence that inference-time objective framing can substantially change measured creativity in the tested task set. It is not proof of autonomous creative intention.

### Human comparison and judge caveats

The repository includes paired human/LLM CAP data. The release documentation reports human vs LLM internal-consistency values of 0.42 vs 0.64, and the paper's human-matched comparisons must be interpreted within their particular task sample.

Important methodology caveats:
- 24 of 67 text-only datasets use a three-vendor Judge Response Theory panel.
- Nine metrics use an embedding backend; the published cohort used Gemini embeddings.
- Some benchmark implementations substitute defensible proxy metrics for source-paper metrics; per-benchmark fidelity reports classify deviations.
- A data-quality sweep masks 32 cells where heuristic and on-task judge evidence jointly indicated off-task outputs.
- The leaderboard is a useful comparative artifact, but its composite depends on task selection, scoring, calibration, and release cohort.

## 4. UltraHorizon: long-horizon exploration

**Proceedings paper:** https://proceedings.mlr.press/v306/luo26ai.html

UltraHorizon evaluates exploration in three environments, requiring sustained reasoning, planning, memory management, tool use, and interaction with partially observable environments.

Paper-reported scale:
- Standard configurations exceed 35,000 tokens and 60 tool calls on average.
- The heaviest configuration averages more than 200,000 tokens and 400 tool calls.
- State-of-the-art LLM agents substantially underperform human participants.
- Simple model scaling does not solve the problem.
- The paper identifies in-context locking and functional capability gaps as primary causes.

**Interpretation:** an agent may become anchored to an early hypothesis or strategy and stop exploring alternatives. This is a long-horizon failure of exploration and revision, not merely a single-turn reasoning error.

## 5. Trial by Trace / TraceTrial-Bench: harness reliability

**Paper:** https://arxiv.org/abs/2610.32285

The study evaluates four agent harnesses, nine models, 95 tasks, and 3,420 runs. Its benchmark decomposes harness reliability into context, execution, governance, lifecycle, observability, tools, and verification.

Paper-reported results:
- Macro-averaged harness scores range from 59.8% to 72.0%.
- 31.1% of runs achieve task success while failing at least one harness criterion.

**Interpretation:** task completion is not sufficient evidence of reliable execution. The model can produce a successful deliverable while the surrounding system violates process, permission, logging, or verification criteria.

## 6. Cross-study synthesis

| Capability | What the evidence says | What it does not establish |
|---|---|---|
| Intellectual independence | Pressure resistance and correction selectivity are separable | One universal independence score |
| Uncertainty | Abstention is difficult and can trade off against reasoning optimization | That all reasoning models abstain worse |
| Creativity | Domain and instruction strongly affect scores | Subjective creative agency |
| Long-horizon agency | Short-task success misses exploration and memory failures | That every memory scaffold is harmful |
| Harness reliability | System software independently affects safe execution | That one harness benchmark generalizes to all deployments |

## 7. Excluded or unverified comparison

An earlier exploratory answer included an Artificial Analysis table with unusual model labels and costs. Those entries were not sufficiently verified against the source in this research pass and are deliberately excluded from the canonical results here. Do not reuse them without a fresh source audit.
