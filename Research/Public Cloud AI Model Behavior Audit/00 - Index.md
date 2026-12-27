---
title: Public Cloud AI Model Behavior Audit
date: 2026-12-26
type: research-index
status: public-evidence-review
tags:
  - ai-research
  - cloud-models
  - model-behavior
  - creativity
  - safety
  - user-experience
---

# Public Cloud AI Model Behavior Audit

> Cross-provider research into what public cloud AI models do, refuse, prefer behaviorally, how people experience them, how creative they are, and how to preserve safety, reliability, intellectual independence, and human direction.

## Scope and limits

This is a public-evidence review dated 2026-12-26. It covers major first-party model providers, public API offerings, and cloud/third-party inference hosts. It is not a claim to have enumerated every model endpoint in the world. Model catalogs, IDs, terms, filters, and model availability change frequently.

The audit distinguishes:
1. **Model maker** — trains or owns the model family.
2. **Cloud host / inference provider** — serves a model through an API or managed platform.
3. **Product layer** — chat UI, assistant app, agent runtime, memory, search, tools, and UX.
4. **Policy / safety layer** — provider usage rules, moderation, guardrails, and account-level restrictions.
5. **Observed behavior** — independent benchmarks, published system cards, user research, and anecdotal reports.

A provider's usage policy is not a complete behavioral description of a model. A system card is not independent evidence. Consumer-app reviews are not raw-model evaluations. The same weights can behave differently under different prompts, routers, tools, moderation, and product configurations.

## Read this collection

1. [[01 - Provider and Model Family Matrix]] — public cloud model providers, model families, hosting layers, stated capabilities, and policy boundaries.
2. [[02 - Observed Behavior, Human Experience, and Creative Freedom]] — published behavioral evidence, human likes/dislikes, creativity findings, and what “creative liberation” should mean operationally.
3. [[03 - Safety, Reliability, Independence, and Human Direction]] — causal explanations, failure modes, and a practical architecture for safe but flexible systems.
4. [[04 - Cross-Provider Evaluation and Swarm Protocol]] — common test suite, analytical roles, disagreement protocol, scoring, and replication plan.
5. [[05 - Sources and Evidence Ledger]] — primary sources, independent studies, limitations, and confidence assessments.
6. [[07 - Human Preferences for AI Creativity]] — audience/creator research on authenticity, disclosure, agency, rights, labor, and medium-specific acceptance.
7. [[08 - Human Preferences by Creative Domain]] — games, fandom, film/TV, music/voice, accessibility, education, creative labor, and cross-cultural evidence.
8. [[09 - Provenance, Skill Formation, and Creative Labor]] — disclosure mechanisms, creative skill transfer, cognitive offloading, labor-market distribution, accessibility, and falsifiable research hypotheses.
9. [[10 - Human-Directed Creative AI Experimental Program]] — staged randomized trials, provenance experiments, skill-transfer tests, diversity incentives, measurement, power strategy, and preregistration protocol.
10. [[11 - Observed Engagement, Creative Persistence, and Career Ladders]] — observed platform engagement, disclosure mechanisms, creative-skill persistence, junior hiring, and apprenticeship pathways.
11. [[12 - Cross-Cultural Disclosure and Accessible Creative Agency]] — multi-country disclosure evidence, cultural-heritage representation, accessible authoring, and inclusive design requirements.

12. [[13 - Goal-Seeking Safety, Refusal Calibration, and Multi-Agent Verification]] — blocked-goal agent safety, sycophancy under pressure, refusal calibration after agentic training, claim-level debate verification, and new benchmark requirements.


13. [[14 - Cross-Provider Public Cloud Model Behavior and Creative Capability Audit]] — expanded provider inventory, model policy comparison, observable behavioral tendencies, human preferences, creative capability dimensions, and cross-provider review protocol.

14. [[15 - The Human-AI Creative Process]] — stage-by-stage creative workflow, human/AI role allocation, iteration, agency, process failure modes, practical workflow, and research questions.

15. [[16 - Exploration, Convergence, Agency, and Creative Learning]] — evidence on divergent and convergent strategies, design fixation, early aesthetic closure, evolving agency boundaries, cognitive effort, and skill-preserving creative workflows.

16. [[17 - Creative Capability Development, Skill Transfer, and Independence]] — evidence on durable creative learning, AI withdrawal, unaided transfer, authorship, collective diversity, and a longitudinal capability-building evaluation framework.

17. [[18 - Creative Identity, Personal Voice, and Distinctive Expression]] — creative identity perspectives, personal voice, ownership, self-expression, longitudinal identity negotiation, workflow effects, and a research program for distinctive expression.

## Executive findings

- There is no single behavior attached to a model name. The deployed system is the model plus post-training, system instructions, routing, safety filters, memory, tools, and permissions.
- Most providers prohibit assistance that enables severe harm, exploitation, privacy violations, unlawful activity, or abuse. The exact scope, exceptions, and enforcement differ.
- “Helpful” is not the same as “agreeable.” Sycophancy can be rewarded by short-term user preference while damaging truthfulness and human judgment.
- Refusal quality must be measured in both directions: refusing genuinely harmful requests and correctly helping with benign or safety-positive requests.
- Creative ability is domain-specific. Divergent idea generation, narrative writing, humor, scientific ideation, and creative selection are different capabilities.
- Human users value usefulness, reliability, instruction-following, speed, privacy, control, and respectful interaction. They dislike hallucinations, ignored constraints, repetitive generic prose, excessive restrictions, hidden limitations, and product friction.
- Multi-agent count is not a reliability metric. Independent evidence gathering, role diversity, provenance, adversarial critique, and adjudication matter more than a large group agreeing.
- Safe creative freedom is best achieved by separating the freedom to explore ideas from permission to perform consequential actions.

## What this audit does not claim

- No live API inference was performed against the providers in this review.
- No new controlled cross-provider model experiment was run.
- No model was personally interviewed or treated as having human feelings.
- No autonomous swarm of independent agents was launched. “Swarm” in this archive means a structured multi-perspective review protocol carried out as an analytical method.
- Published provider evaluations are not treated as independent verification.
- Community posts are qualitative signals, not representative samples.

## Relationship to the existing research archive

The prior collection [[AI Systems Behavior and Evaluation]] contains deeper analyses of SycoBench-600, AbstentionBench, AGC-Bench, UltraHorizon, and Trial by Trace. This audit extends that work to provider policies, public model catalogs, human product experience, and the deployment-layer distinction. The previous collection is not rewritten here.

## Status

Living research snapshot. Recheck model catalogs, system cards, provider terms, and deployment availability before making procurement or safety decisions.


## December 26, 2026 research expansion

The expanded comparison in note 14 distinguishes model makers from cloud hosts, API products, routing, moderation, and tools. It also replaces anthropomorphic claims about model "likes" and "dislikes" with measurable behavioral tendencies. The main design conclusion remains human-directed creative amplification with constraint-preserving judgment.

New primary catalog and policy sources include the OpenAI API model catalog, Anthropic model overview and system-card index, Google DeepMind model-card index, xAI Grok 4.20 system card, Mistral model catalog and usage policy, DeepSeek safety documentation, Alibaba Model Studio releases, Cohere model catalog and usage policy, AWS Nova responsible-use guidance, Microsoft Foundry model overview, IBM Granite 4.1, NVIDIA Nemotron, and OpenRouter host/provider directory.

New independent research includes AGC-Bench, Agents Are Systems Not Models, long-horizon tool-agent reliability, and the 16-experiment AI creative-writing disclosure study. These sources are added to the evidence ledger with scope and caveats.
