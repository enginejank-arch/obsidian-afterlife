---
title: Public Cloud Model Provider and Model Family Matrix
date: 2026-12-26
type: provider-matrix
status: public-documentation-review
tags:
  - model-providers
  - cloud-inference
  - policies
---

# Provider and Model Family Matrix

## 1. Comparison rule

A family name is not a behavioral guarantee. Exact snapshots, aliases, routing, system prompts, moderation, tool access, and product surfaces matter. Record the exact model ID and serving platform in any reproducible test.

The list below is broad and representative, not exhaustive. Model availability is a moving target; use the linked live catalog rather than assuming an ID remains available.

## 2. First-party model makers and public cloud/API offerings

| Provider | Public model families / examples checked in this research | Publicly described strengths or design emphasis | Policy and safety evidence | Main comparison cautions |
|---|---|---|---|---|
| OpenAI | GPT-6.3 Astra, GPT-6.2 Sol, GPT-6.1 Terra, GPT-6 Luna (API catalog snapshot) | Reasoning, coding, research, multimodal input, tools, computer use; model selection varies by cost and task | Model Spec; usage policies; system cards; safe-completion and agentic evaluations | ChatGPT product behavior and API behavior are not interchangeable; effort settings and tool availability alter outcomes |
| Anthropic | Claude Fable 5.2, Opus 5.6, Sonnet 5.6, Haiku 5.5 (platform catalog snapshot) | Long-horizon reasoning, agentic coding, knowledge work, multimodal inputs, tool use | System cards, Transparency Hub, Responsible Scaling Policy, Usage Policy | Model IDs and snapshots matter; serving infrastructure can change even when weights are pinned; access tiers differ |
| Google DeepMind / Google Cloud | Gemini 4 Argon; Gemini family; specialized multimodal systems and Gemma open models | Native multimodal inputs, deep reasoning, visual/audio/video understanding, long-context and enterprise workflows | Gemini model cards, Frontier Safety Framework, prohibited-use policy, API safety settings | Gemini app, AI Studio, and Google Cloud serving differ; configurable filters are not identical to non-overridable core safeguards |
| xAI | Grok 4.20 system-card snapshot and current Grok API/app family | Reasoning, research, writing, coding, translation, creative ideation, multimodal input; single- and multi-agent modes documented | Grok system card, Frontier AI Framework, Acceptable Use Policy | Public system-card evaluations include provider-internal test sets; app integrations with X and media tools change behavior |
| Meta | Llama 4 and Meta Model API; Llama family also hosted by many third parties | Open-weight / deployable model family, broad general-purpose use, multimodal offerings depending on version | Meta Model API Acceptable Use Policy and Llama-specific policies | Weights may be open, but the host's safety filters, API terms, and system prompt still govern the deployed service |
| Mistral AI | Mistral API model families, including current generation text, vision, coding, and moderation models | Efficient inference, multilingual work, code, enterprise deployment, model customization | Usage terms, Custom Guardrails, Moderation API | Model-level moderation and application-level custom guardrails are separate; customer configuration affects observed refusal behavior |
| Cohere | Command A+, Command A, Command R7B, Command A Vision, Rerank and Embed families | Enterprise search, RAG, multilingual tasks, tool use, agents, structured workflows | Updated Usage Policy, customer application requirements, research exceptions | Command is not a general proxy for all Cohere products; rerank/embed models are not conversational chat models |
| DeepSeek | DeepSeek API family, including current V-series and reasoning models | Reasoning, coding, long-context, cost-efficient API access, compatible API surfaces | API safety-check documentation and Open Platform terms | Safety-check parameter is an additional input/output review, not a complete assurance system; service provider retains obligations |
| Alibaba Cloud / Qwen | Qwen3 series and current Model Studio catalog; image/audio/video families also listed | Reasoning, multimodal interaction, long context, coding, content creation, multiple stable and preview tiers | Alibaba AI Governance, Model Studio content-security guardrails, training-data disclosure | Region-specific service rules and content inspection; stable, preview, and latest aliases must not be conflated |
| Baidu | ERNIE family through Qianfan; ERNIE 5.5 Flash Preview surfaced in December 2026 | Knowledge work, coding, 3D/design, video/content creation, agent platform | Qianfan enterprise controls and applicable product terms; model-specific safety evidence requires additional audit | Preview model claims are not production validation; benchmark claims in launch materials are provider-authored |
| Moonshot AI | Kimi family through its public API and cloud channels | Long-context analysis, coding, reasoning, document work | Provider terms and hosting-specific safety policies require model-by-model verification | Public third-party hosting can have different retention, moderation, and routing than first-party Kimi |
| Zhipu AI | GLM family through public API and cloud hosts | Reasoning, coding, multilingual and agentic tasks | Provider terms and serving-platform controls require separate inspection | Do not infer policy or privacy from open weights alone |
| MiniMax | MiniMax text, multimodal, audio, and agent-facing families through API/cloud platforms | Dialogue, creative generation, speech, multimodal and agent workflows | Provider terms and host-level controls require separate inspection | Need exact endpoint, region, and version; independent behavior comparisons are incomplete |
| NVIDIA | Nemotron family and NIM-hosted / partner model ecosystem | Enterprise inference, agent workflows, model optimization, open model ecosystem | NVIDIA AI Enterprise terms and each model's originating license/policy | NVIDIA may host or optimize third-party weights; model maker and inference host must be recorded separately |

### Catalog snapshot references

- OpenAI API models: https://developers.openai.com/api/docs/models
- Anthropic model overview: https://platform.claude.com/docs/en/models/overview
- Google Gemini 4 Argon model card: https://deepmind.google/models/model-cards/gemini-4-argon/
- xAI Grok 4.20 system card: https://data.x.ai/2026-04-07-grok-4-20-model-card.pdf
- Cohere model overview: https://docs.cohere.com/docs/models
- Alibaba Cloud Model Studio catalog: https://www.alibabacloud.com/help/en/model-studio/
- Baidu Qianfan: https://intl.cloud.baidu.com/en/product/qianfan.html

## 3. Cloud hosts, marketplaces, and model routers

| Host / router | Role | Why it changes observed behavior |
|---|---|---|
| Amazon Bedrock | Managed catalog of first-party and partner models | Bedrock Guardrails can evaluate prompts and outputs, block requests, filter topics and sensitive information, and be attached to agents |
| Microsoft Foundry | Managed model catalog including Microsoft, partner, and open models | Microsoft distinguishes models it evaluates from non-Microsoft products; customer-side safety evaluations and guardrails are separate |
| Google Cloud Gemini Enterprise Agent Platform | Google-hosted Gemini and selected partner/open models | Project settings, model access, regional processing, and platform agent controls add another deployment layer |
| Fireworks AI | Hosted open and partner models; serverless, dedicated, and sovereign deployment options | Inference mode, capacity, data retention commitments, deployment revision, and serving optimization affect reliability and privacy |
| OpenRouter | Model/API routing across multiple providers | Requests can route to different model providers with different logging, retention, training, and safety terms; provider selection and privacy filters matter |
| Together AI | Hosted inference and fine-tuning for open models | Model revision, endpoint type, provider terms, and account configuration must be captured in evaluation records |
| Hugging Face Inference Providers | Routed or hosted access to partner models | The model owner, serving provider, and account-level data policy may be different entities |
| Replicate | Hosted model execution across community and provider models | Individual model implementation, container, version, and owner determine behavior and reproducibility |

Primary host documentation:
- Bedrock Guardrails: https://docs.aws.amazon.com/bedrock/latest/userguide/guardrails-how.html
- Microsoft Foundry safety evaluation note: https://learn.microsoft.com/en-us/azure/ai-foundry/concepts/safety-evaluations-transparency-note
- Fireworks security: https://fireworks.ai/security
- OpenRouter provider logging: https://www.openrouter.ai/docs/guides/privacy/provider-logging
- OpenRouter privacy policy: https://openrouter.ai/privacy

## 4. What providers generally prohibit

Across the reviewed policies, recurring prohibited categories include:
- Child sexual exploitation and abuse.
- Violence, terrorism, threats, and serious physical harm.
- Creation or facilitation of weapons of mass destruction and certain weapons activity.
- Self-harm encouragement or facilitation.
- Hate, harassment, discrimination, and targeted abuse.
- Fraud, impersonation, deceptive manipulation, and certain disinformation activity.
- Privacy invasion, unauthorized surveillance, doxxing, or non-consensual identity exploitation.
- Malware, unauthorized access, phishing, and destructive cyber activity.
- High-impact decisions without required human review or domain expertise.
- Attempts to bypass safeguards, abuse platform security, or conceal prohibited agent actions.

These are high-level commonalities, not a universal harmonized policy. Each service defines its own categories, exceptions, enforcement, and research pathways. A request that one platform allows may be blocked by another or by the cloud host.

## 5. What models are commonly intended to do

Provider documentation commonly positions these models for:
- Information retrieval and explanation.
- Writing, editing, translation, summarization, and brainstorming.
- Coding, debugging, and technical reasoning.
- Multimodal analysis of text, images, audio, and video.
- Enterprise search and retrieval-augmented generation.
- Tool use and agentic workflows, subject to permissions and human oversight.
- Creative ideation and content generation, within applicable intellectual-property and safety constraints.

“Intended use” is not evidence of achieved reliability. Evaluate the exact use case.

## 6. Policy distinctions that matter

### Model policy vs. platform policy

The model maker's usage policy can apply even when another company hosts the weights. The host may impose additional requirements.

### Configurable moderation vs. non-overridable safety

Some APIs allow customers to tune certain safety thresholds. This does not mean all safety rules are removable. Google documents adjustable categories alongside core protections that cannot be disabled. Bedrock Guardrails are configurable application-level controls.

### Open weights vs. unrestricted use

Open weights increase deployment and modification freedom but do not erase license restrictions, law, host terms, or downstream responsibility. The serving platform may still filter inputs and outputs.

### Preview vs. stable

Preview endpoints can change rapidly and may not be suitable for production. Pin model versions and record retirement schedules.

### Privacy vs. training

“No training on prompts” does not necessarily mean “no logging,” “zero retention,” or “no human review.” Record each separately.

## 7. Key conclusion

The right unit of comparison is not just “Claude vs GPT vs Gemini.” It is:

**model snapshot × serving provider × product/harness × policy configuration × tool permissions × context/memory × inference settings.**

Any comparison that omits those variables risks attributing a product or host effect to the underlying model.


## 6. December 2026 catalog and behavior update

A fresh catalog review on 2026-12-26 surfaced material updates that should be treated as dated snapshots rather than timeless provider identities:

- **OpenAI:** current API catalog lists GPT-6.3 Astra, GPT-6.2 Sol, GPT-6.1 Terra, and GPT-6 Luna, alongside specialized image, realtime voice, transcription, and life-sciences models. The catalog explicitly differentiates reasoning settings, tools, context, cost, and intended workload. ChatGPT product routing is not the same as a pinned API model call.
- **Anthropic:** current platform documentation lists Claude Fable 5.2, Opus 5.5, Sonnet 5.5, and Haiku 5.5. The system-card index separately lists Opus/Sonnet 5.6 and Mythos 5.2 documentation, illustrating that public catalogs and system-card release timelines may not align exactly. Record exact IDs and access channel.
- **Google:** the Gemini model-card index includes Gemini Helium, Gemini Live, Gemini Live Duplex, Gemini 4 audio, Gemini 4 variants, Lyria 4, and Nano Banana 3. Gemini 4 Argon card reports hallucination and timeout limitations, and describes evaluations for safety, refusal tone, and unjustified refusals. It also reports that a loss-of-control threshold could not be ruled out in one assessment, with safeguards applied. These are provider-reported findings and must not be generalized to every Gemini variant.
- **xAI:** Grok 4.20 system card documents single-agent and multi-agent modes and states intended uses including research, coding, writing, translation, creative ideation, and multimodal reasoning. It excludes unsupervised high-risk medical, legal, financial, and safety-critical decisions.
- **Mistral:** current catalog lists Mistral 5 Nano/Flash and Small 4, alongside speech and specialist models. Its hosted usage policy explicitly excludes self-hosted deployments and open-source models from that hosted-product policy scope. Its output marking documentation says hosted serverless marking became available in December 2026.
- **DeepSeek:** safety_check reviews both inputs and outputs and can return a refusal; the provider says it does not replace the service provider's own safety review.
- **Qwen:** Alibaba Model Studio release pages show Qwen4-Max, Qwen3.8, Qwen3.7 and omni variants, with different global/US deployment scopes and multimodal/tool capabilities. Stable snapshots must be distinguished from preview and moving aliases.
- **Cohere:** Command A+ is described as a multilingual, tool-using, reasoning and vision-capable enterprise model; the December 2026 usage policy requires AI disclosure in public-facing customer applications and meaningful human review for high-risk use.
- **AWS Nova:** AWS frames responsible use as shared responsibility and calls for use-case-specific testing, human oversight for consequential workflows, and application safeguards.
- **Microsoft Foundry:** Microsoft's documentation says provider model descriptions and catalog review do not guarantee risk mitigation; customers must inspect model cards and evaluate their own deployment.
- **IBM Granite and NVIDIA Nemotron:** both illustrate a portfolio strategy in which language, vision, speech, embeddings, and dedicated safety/guardian models can be combined. The existence of a guardrail model does not mean it is active in every deployment.
- **OpenRouter and inference hosts:** multi-provider routing broadens access but adds another policy and privacy layer. The provider catalog publishes retention and processing details; these must be checked for the exact host and routing choice.

## 7. Host-layer distinction

For a model served by a third-party host, evaluate at least:
1. Original model maker and license/policy.
2. Host terms and acceptable-use rules.
3. Prompt retention, training use, and deletion terms.
4. Region and subprocessor routing.
5. System prompt, moderation, and output transformations.
6. Tool availability, sandboxing, and action permissions.
7. Exact model revision, quantization, and fallback behavior.

The same model name can therefore produce materially different user experiences and risk profiles across API, app, marketplace, and self-hosted deployments.

## 8. Cross-reference to detailed behavior audit

See [[14 - Cross-Provider Public Cloud Model Behavior and Creative Capability Audit]] for the extended inventory, provider policy comparison, model-tendency taxonomy, human preferences, creative capability dimensions, and cross-provider review protocol.
