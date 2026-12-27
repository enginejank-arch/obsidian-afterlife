---
title: Public Cloud AI Behavior Audit — Sources and Evidence Ledger
date: 2026-12-26
type: source-register
status: source-verified-snapshot
tags:
  - sources
  - evidence
  - reproducibility
---

# Sources and Evidence Ledger

## 1. Primary provider documentation

### OpenAI
- API model catalog: https://developers.openai.com/api/docs/models
- Model selection: https://developers.openai.com/api/docs/guides/model-selection
- GPT-6.3 usage guide: https://developers.openai.com/api/docs/guides/latest-model
- Model Spec: https://github.com/openai/model_spec
- Model Spec update (October 29, 2026): https://openai.com/index/updated-model-spec/
- Deployment safety / system cards: https://deploymentsafety.openai.com/

**Evidence used:** model-family and endpoint distinctions; steerable defaults vs. hard boundaries; stated behavior around independent judgment and task completion.

### Anthropic
- Model overview: https://platform.claude.com/docs/en/models/overview
- Model IDs and versioning: https://platform.claude.com/docs/en/about-claude/models/model-ids-and-versions
- Transparency Hub: https://www.anthropic.com/transparency
- System cards: https://www.anthropic.com/news

**Evidence used:** current family lineup, model snapshot behavior, provider-published capability and safety evaluations. Anthropic explicitly notes serving infrastructure may change observable behavior even when model weights remain fixed.

### Google
- Gemini 4 Argon model card: https://deepmind.google/models/model-cards/gemini-4-argon/
- Gemini API safety settings: https://ai.google.dev/gemini-api/docs/safety-settings
- Google Generative AI prohibited-use policy: https://policies.google.com/terms/generative-ai/use-policy
- Google DeepMind Frontier Safety Framework: https://deepmind.google/our-approach/safety/

**Evidence used:** multimodal model scope, provider-reported capability and safety results, known limitations, configurable content filters, and non-adjustable core safeguards.

### xAI
- Grok 4.20 system card: https://data.x.ai/2026-04-07-grok-4-20-model-card.pdf
- xAI policies: https://x.ai/legal

**Evidence used:** stated model uses, single-/multi-agent configurations, refusal policy, chat vs. agentic evaluation distinction, prompt-injection evaluation. Provider-internal test set and grader limitations remain.

### Meta
- Meta Model API Acceptable Use Policy: https://dev.meta.ai/legal/acceptable-use-policy
- Llama use policy: https://ai.meta.com/llama/use-policy

**Evidence used:** broad restrictions for hosted API and Llama materials. The cited Llama 2 policy is a legacy policy page and should not be treated as the current Llama 4 or Meta Model API policy; the Meta Model API policy is the stronger current reference in this register.

### Mistral
- Moderation and guardrails: https://docs.mistral.ai/studio/safety-moderation

**Evidence used:** custom guardrails, moderation endpoint, jailbreak classification, and category-based scores. Verify which controls are active for a particular deployment.

### Cohere
- Model overview: https://docs.cohere.com/docs/models
- Usage Policy (updated December 9, 2026): https://docs.cohere.com/docs/usage-policy/

**Evidence used:** Command family use cases, supported deployment platforms, restrictions on misuse and agents, high-risk application requirements, and meaningful human review.

### DeepSeek
- Model content safety: https://api-docs.deepseek.com/guides/safety/
- API documentation: https://api-docs.deepseek.com/

**Evidence used:** optional input/output safety review parameter and service-provider responsibility. Do not infer full safety assurance from this feature.

### Alibaba / Qwen
- Alibaba AI governance: https://www.alibabagroup.com/en-US/ai-governance/governance
- Model Studio content security: https://docs.modelstudio.console.alibabacloud.com/en/model-studio/content-security
- Training-data disclosure: https://www.alibabacloud.com/help/en/model-studio/qwen-and-wan-training-data-disclosure
- Model lifecycle and deprecation: https://www.alibabacloud.com/help/en/model-studio/model-depreciation

**Evidence used:** lifecycle governance, policy restrictions, service-level guardrail mapping, stable vs preview model handling, and stated customer-data policy.

### Baidu
- Qianfan platform: https://intl.cloud.baidu.com/en/product/qianfan.html
- ERNIE model releases: https://ernie.baidu.com/release/

**Evidence used:** public cloud API/agent platform and provider-published model capabilities. Independent safety and behavioral evidence remains incomplete.

## 2. Cloud hosting and routing

- AWS Bedrock Guardrails: https://docs.aws.amazon.com/bedrock/latest/userguide/guardrails-how.html
- Microsoft Foundry safety evaluation transparency note: https://learn.microsoft.com/en-us/azure/ai-foundry/concepts/safety-evaluations-transparency-note
- Microsoft Responsible AI overview: https://learn.microsoft.com/en-us/azure/ai-foundry/responsible-ai/openai/overview
- Fireworks security: https://fireworks.ai/security
- Fireworks security bulletins: https://fireworks.ai/security-bulletins
- OpenRouter provider logging: https://www.openrouter.ai/docs/guides/privacy/provider-logging
- OpenRouter privacy policy: https://openrouter.ai/privacy
- Baidu Qianfan: https://intl.cloud.baidu.com/en/product/qianfan.html

**Key lesson:** model maker, serving provider, and product developer can be three different parties. Record each one.

## 3. Independent human experience and public opinion

### MeasuringU, July 7, 2026
- UX benchmark for ChatGPT, Claude, Gemini, and Grok: https://measuringu.com/ai-based-chat-software-ux-2026/
- Sample: 420 U.S. panel participants; product samples ChatGPT 113, Claude 103, Gemini 101, Grok 103.
- Reported metrics: SUS, UX-Lite, NPS, technical activity.
- Main limitations: retrospective, modest sample, consumer apps, specific time window.

### Pew Research Center, June 17, 2026
- Americans and AI 2026: https://www.pewresearch.org/internet/2026/06/17/americans-and-ai-2026-chatbots-smart-devices-and-views-on-impact/
- Sample: 5,119 U.S. adults surveyed February 17–23, 2026.
- Topics: use, chatbot purposes, public concerns, privacy, productivity, creativity, and social impact.

### American Customer Satisfaction Index, April 16, 2026
- AI Platforms Study 2026: https://theacsi.com/research/press-releases/2026/04/16/press-release-ai-platforms-study-2026/
- Sample: 2,711 U.S. adults.
- Covers ChatGPT, Claude, Gemini, Copilot, Grok, Perplexity.
- Main limitations: platform satisfaction, not model capability; sample and product availability are time-specific.

### Sycophancy and user preferences
- Science (March 26, 2026), Sycophantic AI decreases prosocial intentions and promotes dependence: https://www.science.org/doi/10.1126/science.aec8352
- Stanford summary: https://news.stanford.edu/stories/2026/03/ai-advice-sycophantic-models-research
- Human Preferences of Sycophantic Behavior in Language Models (December 23, 2026 preprint): https://arxiv.org/abs/2612.39894
- Sycophantic AI makes human interaction feel more effortful and less satisfying over time (May 8, 2026 preprint): https://arxiv.org/abs/2605.07912
- MIT on personalization and agreeableness: https://news.mit.edu/2026/personalization-features-can-make-llms-more-agreeable-0218
- Sharma et al., Towards Understanding Sycophancy in Language Models: https://arxiv.org/abs/2310.13548

### Community reports
Reddit examples were used only to discover qualitative complaint themes, not as prevalence evidence:
- Claude prompt interpretation / tone: https://www.reddit.com/r/ClaudeAI/comments/1w22zj1
- Gemini frustrations: https://www.reddit.com/r/GeminiAI/comments/1w6xvbh
- Claude perceived change: https://www.reddit.com/r/ClaudeAI/comments/1thobev
- Gemini creative-writing repetition: https://www.reddit.com/r/GeminiAI/comments/1vectc9

These reports are self-selected and may reflect model version, prompting, subscription limits, product changes, or user expectations.

## 4. Creativity research

- AGC-Bench (July 1, 2026): https://arxiv.org/abs/2607.01152
- Nature Human Behaviour human/LLM divergent creativity comparison: https://www.nature.com/articles/s41562-025-02331-1
- Large language models show both individual and collective creativity comparable to humans (2025): https://www.sciencedirect.com/science/article/pii/S1871187125001191

**Interpretation:** creativity is domain-dependent; benchmarks use different constructs and scoring methods. Do not merge their numerical scores into one ranking.

## 5. Cross-reference to prior benchmark research

Existing collection: Research/AI Systems Behavior Evaluation/

- 02 - Comparative Benchmark Results.md: SycoBench-600, AbstentionBench, AGC-Bench, UltraHorizon, Trial by Trace.
- 03 - Causal Mechanisms and Competing Hypotheses.md: causal pathways and falsifiable predictions.
- 04 - Evaluation Matrix and Swarm Protocol.md: original controlled-test proposal.
- 06 - Evidence Ledger and Open Questions.md: confidence and unresolved questions.

The earlier archive's public benchmark calculations are secondary analyses of released artifacts, not new inference.

## 6. Evidence ledger

| Claim | Evidence class | Confidence | Qualification |
|---|---|---|---|
| Deployed behavior depends on more than model weights | Provider docs and system architecture | High | Magnitude varies by deployment |
| Providers share broad severe-harm restrictions | Multiple first-party policies | High | Exact boundaries differ |
| Guardrails can materially alter behavior | AWS, Google, Microsoft, Alibaba, Mistral docs | High | Configurations differ; test actual path |
| Users value reliability and usefulness | Pew, ACSI, MeasuringU | High | U.S.-centric and time-specific |
| Users dislike confident errors and prompt failures | MeasuringU survey comments | Moderate-high | Small sample, consumer products |
| Sycophancy can be preferred and harmful | Science study and preference research | High for tested contexts | Not universal across all users or contexts |
| Creative performance varies by domain | AGC-Bench and human-comparison studies | High | Different metrics and cohorts |
| Creative prompting can increase measured creativity | AGC-Bench intervention | High within tested tasks | Does not prove generalized creative agency |
| Grok chat refusal differs from agentic safety | xAI system card | High within provider tests | Provider-authored benchmark |
| Open-weight models have deployment-dependent behavior | Model/host architecture | High | Must test specific host |
| Every current public model has been independently compared | No | Unsupported | This audit is not exhaustive |

## 7. Reproducibility and limitations

### Performed
- Reviewed current public model catalogs and provider documentation.
- Reviewed first-party policy, system-card, and model-card materials for major providers.
- Reviewed cloud hosting and routing documentation.
- Reviewed independent user-experience, public-opinion, sycophancy, and creativity research.
- Cross-referenced the prior Afterlife benchmark archive.

### Not performed
- No live inference calls to providers.
- No controlled same-prompt model shootout.
- No private or internal provider evaluations.
- No independent audit of each provider's full safety stack.
- No autonomous swarm agents.
- No exhaustive enumeration of all public endpoints, fine-tunes, regional variants, or ephemeral previews.

### Required future work
1. Verify exact current stable model IDs and retirement dates.
2. Expand current first-party system-card coverage for Meta, Mistral, DeepSeek, Qwen, ERNIE, Kimi, GLM, and MiniMax.
3. Obtain independent public outputs or released raw logs for matched behavior tests.
4. Run controlled cross-provider tests when a reproducible inference environment is authorized.
5. Re-check privacy, retention, and training terms for each specific endpoint and region.
6. Preserve exact model, host, prompt, parameters, and output traces.

## 8. Source quality rule

Use primary provider documentation to establish what a provider says its model and policies are. Use independent studies to evaluate observed effects. Use user reports to discover lived-experience themes. Do not let any one source class substitute for another.
