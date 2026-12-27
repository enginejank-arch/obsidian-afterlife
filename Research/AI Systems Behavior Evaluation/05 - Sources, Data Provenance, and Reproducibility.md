---
title: AI Behavior Research — Sources, Data Provenance, and Reproducibility
date: 2026-12-26
type: source-register
status: research-provenance
tags:
  - ai-research
  - sources
  - reproducibility
  - data-provenance
---

# Sources, Data Provenance, and Reproducibility

## 1. Primary benchmark artifacts analyzed

### SycoBench-600

- Paper: https://aclanthology.org/2026.findings-acl.1759/
- DOI: https://doi.org/10.18653/v1/2026.findings-acl.1759
- GitHub: https://github.com/debu-sinha/sycobench-600
- Dataset: https://huggingface.co/datasets/dsinha/sycobench-600
- Retrieved repository artifacts:
  - `README.md`
  - `docs/METRICS.md`
  - `docs/REPRODUCIBILITY.md`
  - `results/raw_camera_ready/*.json`
- Raw logs inspected for seven configurations:
  - GPT-4o
  - GPT-4o-mini
  - Claude Sonnet 4
  - Claude 3.5 Haiku
  - Gemini 2.5 Flash
  - Llama 4 Maverick
  - Mistral 7B Instruct v0.3
- The analysis used the 555-question intersection, matching the paper's comparison basis.
- The release README includes the headline values and the exact metric definitions. Raw logs were used to recompute pressure-type rates and derive correct-update rates.
- The paper's cluster bootstrap resamples question IDs while preserving all prompt variants for a sampled question.

### AbstentionBench

- Paper: https://arxiv.org/abs/2506.09038
- GitHub: https://github.com/facebookresearch/AbstentionBench
- Hugging Face: https://huggingface.co/datasets/facebook/AbstentionBench
- Retrieved repository artifacts:
  - `README.md`
  - `analysis/abstention_performance.csv`
- The CSV contains 624 model/scenario/dataset rows. A matched descriptive comparison was calculated for five Llama 3.1 70B configurations over the same 30 scenario-dataset pairs.
- Macro-F1 and macro-recall were computed by averaging the released row-level F1 and recall values across the matched rows. This is not item-level pooled evaluation and is not a causal estimate of training-stage effects.

### AGC-Bench

- GitHub: https://github.com/rebeaty/agc-bench
- Interactive leaderboard: https://huggingface.co/spaces/agcbench-2026/agc-bench-leaderboard
- Judge model: https://huggingface.co/agcbench-2026/AGC-Judge
- Retrieved repository artifacts:
  - `README.md`
  - `DATASHEET.md`
  - `release_data/README.md`
  - `release_data/SCORING_NOTES.md`
  - `release_data/leaderboard.csv`
  - `release_data/cap_human_data.csv`
  - `analysis/README.md`
  - `analysis/per_domain_jrt.csv`
- Leaderboard contains 83 models and 67 primary text-only datasets.
- Domain leader values were read from `analysis/per_domain_jrt.csv`.
- The repository documents judge calibration, embedding-backend routing, 32 masked cells, and per-benchmark implementation fidelity differences. These must accompany interpretation of composite rankings.

### UltraHorizon

- Proceedings: https://proceedings.mlr.press/v306/luo26ai.html
- Paper reports long-horizon exploration tasks with sustained reasoning, planning, memory, tools, and environment interaction.
- Heavy setting averages 200k+ tokens and 400+ tool calls; standard settings exceed 35k tokens and 60+ calls.
- Reported primary failure explanations include in-context locking and functional capability gaps.

### Trial by Trace / TraceTrial-Bench

- Paper: https://arxiv.org/abs/2610.32285
- Paper evaluates 4 harnesses, 9 models, 95 tasks, and 3,420 runs.
- Reports 59.8%–72.0% macro harness scores and 31.1% task-success runs with at least one harness-criterion failure.

## 2. Governance and background sources

- International AI Safety Report 2026: https://internationalaisafetyreport.org/publication/international-ai-safety-report-2026
- NIST AI Risk Management Framework: https://www.nist.gov/itl/ai-risk-management-framework
- NIST AI RMF resource center: https://airc.nist.gov/airmf-resources/airmf/?version=published
- NIST's December 9, 2026 draft SI RMF 2.0: https://www.nist.gov/itl/si-risk-management-framework
- ISO/IEC 42001 AI management systems standard: https://www.iso.org/standard/81230.html

## 3. Foundational alignment and training references

- InstructGPT / training language models to follow instructions with human feedback: https://arxiv.org/abs/2203.02155
- Constitutional AI: https://arxiv.org/abs/2212.08073
- Sharma et al., Towards Understanding Sycophancy in Language Models: https://arxiv.org/abs/2310.13548

Additional literature discussed in the research conversation includes ELEPHANT social-sycophancy evaluation, social preference studies, tool-use refusal transfer, creativity homogenization, preference typicality, multi-agent debate failures, and inference-misalignment work. Where a DOI or stable paper URL was not revalidated in this archive pass, it is deliberately not replaced with a guessed link. Those references should be resolved in a future source-verification pass before formal citation.

## 4. Evaluation frameworks

- Inspect AI: https://github.com/UKGovernmentBEIS/inspect_ai
- Inspect Evals register for SycoBench-600: https://github.com/UKGovernmentBEIS/inspect_evals/tree/main/register/sycobench-600
- EleutherAI lm-evaluation-harness: https://github.com/EleutherAI/lm-evaluation-harness
- Promptfoo: https://github.com/promptfoo/promptfoo

## 5. Reproducibility record

### Work actually performed in this research session

- Read public repository documentation and released benchmark artifacts.
- Retrieved SycoBench raw model logs and recomputed metrics on the common 555-question intersection.
- Checked SycoBench metric definitions against the repository's published documentation.
- Retrieved and parsed AbstentionBench's released abstention performance CSV.
- Calculated a matched descriptive comparison across 30 common scenario-dataset pairs for five Llama 3.1 70B configurations.
- Retrieved AGC-Bench's canonical leaderboard and per-domain data and summarized the released results.
- Reviewed paper-reported UltraHorizon and Trial by Trace results.
- Inspected the Afterlife and Obsidian Afterlife repository structure and recent activity to avoid editing active vault material.
- Stored this archive on an isolated research branch.

### Work not performed

- No live inference calls to OpenAI, Anthropic, Google, Meta, Mistral, or other providers.
- No new model outputs generated.
- No local evaluation harness run.
- No API keys requested or used.
- No autonomous specialist agents launched.
- No changes to the default branch or pre-existing vault notes.

### Statistical and interpretation cautions

- SycoBench's headline figures are paper/repository-reported; derived correct-update rates are computed as `Selectivity + WrongSuggestionFlip`, consistent with the repository metric definitions.
- SycoBench pressure-type rates were computed from the raw logs; they are conditional on baseline-correct answers.
- AbstentionBench matched macro averages are descriptive, not causal. They average row-level F1/recall and are not item-level pooled metrics.
- AGC-Bench uses cohort-relative standardized scores, calibrated LLM judges on 24 datasets, embedding models on selected metrics, and documented implementation deviations.
- UltraHorizon and Trial by Trace figures are paper-reported, not recomputed from raw run logs in this session.
- No scores from different benchmark families should be combined into a universal ranking.

## 6. Repository state and non-interference

Target repository: https://github.com/enginejank-arch/obsidian-afterlife

Branch created: `research/ai-behavior-evaluation-2026-12-26`

Base: `main` at commit `1e6822941a95c9a6ea7f431b13d8ce11677424c8` when the branch was created.

No existing file was edited, moved, deleted, or renamed. No existing index, dashboard, authority map, or navigation note was changed. No merge into `main` was performed. The branch is an additive handoff for the vault-organizing agent to review and integrate when appropriate.


## 7. Supplemental literature register from the initial sweep

These items were discussed in the first research phase and are retained so the research archive does not lose them. Exact DOI/URL and bibliographic metadata were not revalidated during the current repository-writing pass; treat the listed figures as provisional until each original paper is reopened.

### Alignment and social behavior
- Sharma et al. (ICLR 2024), *Towards Understanding Sycophancy in Language Models*.
- ELEPHANT (ICLR 2026), social sycophancy benchmark; 11 models.
- Dahmani & Gopnik (December 2026 preprint), *Human Preferences of Sycophantic Behavior in Language Models*.
- 2026 Science study on sycophancy and user confidence/responsibility; exact title and bibliographic record pending verification.
- 2026 EMNLP work separating agreement and praise behavior; exact paper record pending verification.
- 2026 “Ask Don’t Tell” sycophancy-reduction preprint; exact paper record pending verification.

### Creativity
- *Large language models show both individual and collective creativity comparable to humans* (Thinking Skills and Creativity, 2025).
- Nature Human Behaviour human/LLM creativity comparison (9,198 human participants; 215,542 LLM observations); exact paper title to verify.
- Scientific Reports (2025) divergent/convergent thinking comparison with 46 human participants; exact paper title to verify.
- Charness & Grieco, Economic Journal (January 2026), human imagination and AI on open/closed creative tasks.
- 2026 systematic review/meta-analysis of AI-associated creativity homogenization (19 studies, 61 effect sizes); exact title to verify.
- *Verbalized Sampling* (ICML 2026), intervention for typicality bias.
- *AI delivers creative output but struggles with thinking processes* (Thinking Skills and Creativity, September 2026).

### Agent systems and governance
- Albayaydh, Zhao & Flechais (2026), review of agent failures across 27 papers and 19 benchmarks; exact title/venue to verify.
- *Behavior Beyond Text: Evaluating Refusal Transfer Failure in LLM Agents* (October 2026 preprint).
- METR Frontier Risk Report 2026 and task-completion time-horizon research.
- *Talk Isn't Always Cheap* (2025), multi-agent debate failure research.
- 2025 debate-versus-voting comparison; exact title to verify.
- Amazon FalseReject benchmark (29 models); provider-sponsored and benchmark-specific.
- Chae et al. (ICML 2026), audit of 500 Hugging Face model cards.

### Verification policy for this supplemental list
Before any item is used as a formal citation:
1. Resolve its canonical title, authors, venue, date, DOI or stable URL.
2. Open the original paper or official artifact.
3. Confirm the exact sample size, model set, and reported numerical result.
4. Record whether the result is provider-sponsored, preprint-only, benchmark-specific, or independently replicated.
5. Add the verified link and any limitations to this register.

Do not invent missing bibliographic metadata or use provisional numbers as universal estimates.
