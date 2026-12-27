---
title: Cross-Provider Public Cloud Model Behavior and Creative Capability Audit
date: 2026-12-26
type: comparative-research
status: public-documentation-and-literature-snapshot
tags:
  - public-cloud-models
  - provider-policies
  - model-behavior
  - creativity
  - agent-safety
  - cross-provider
---

# Cross-Provider Public Cloud Model Behavior and Creative Capability Audit

## Executive summary

This note expands the provider inventory into a behavioral comparison. It does not claim that every public endpoint has been enumerated or that provider policy text predicts every output. Public cloud AI is a layered service: the model, system instructions, policy enforcement, moderation, routing, tools, account tier, region, and host can all change the observed behavior.

The most useful comparative unit is therefore not simply a model brand. It is:

**provider + exact model ID/snapshot + serving host + product surface + policy configuration + tools + date.**

The evidence supports six broad conclusions:

1. There is no single universal model personality. Behavior varies materially by model family, task, prompt, product surface, and serving configuration.
2. Providers commonly prohibit assistance that facilitates serious harm, exploitation, illegal activity, privacy violations, deception, or high-risk automated decisions without safeguards. The exact boundaries and enforcement layers differ.
3. A model's apparent "likes" and "dislikes" are not evidence of subjective preferences. They are observable response tendencies shaped by training, reward signals, system prompts, policy, and product design.
4. Creative competence is multidimensional. Ideation, narrative, humor, metaphor, visual understanding, composition, editing, scientific novelty, and creative selection should not be collapsed into one score.
5. People often value speed, iteration, accessibility, personalization, brainstorming, and low-friction experimentation, while objecting to undisclosed generation, imitation without consent, generic output, replacement of human creators, lost ownership, and erosion of skill or agency.
6. Safety and creative liberation are compatible when freedom to imagine, discuss, critique, and draft is separated from permission to execute consequential actions.

## 1. Inventory: model makers, model families, and cloud surfaces

The following inventory is a practical coverage map, not an exhaustive endpoint dump. Live catalogs are the source of truth for availability and exact IDs.

| Model maker / ecosystem | Public families and current evidence snapshot | Public capability emphasis | Important behavior / deployment caveat |
|---|---|---|---|
| OpenAI | GPT-6.3 Astra, GPT-6.2 Sol, GPT-6.1 Terra, GPT-6 Luna; specialized image, voice, transcription, and life-sciences models | Reasoning, coding, multimodal input, web/file search, computer use, tool calling, image generation, speech | ChatGPT, API, realtime voice, and specialized models are distinct serving surfaces. Model selection, reasoning effort, tools, and product policies alter behavior. |
| Anthropic | Claude Fable 5.2, Opus 5.5/5.6, Sonnet 5.5/5.6, Haiku 5.5; Mythos research/preview line | Long-horizon reasoning, coding, document work, vision, tool use, agentic workflows | System cards are model-specific; policy, safety classifiers, and serving infrastructure affect observed behavior. Do not generalize one Claude model's evaluation to all Claude versions. |
| Google DeepMind / Google Cloud | Gemini 4 Argon and related Gemini 4 variants; Gemini Live, audio, image/video generation; Gemma open-weight family | Native multimodality, long-context reasoning, research, coding, visual and audio understanding, agentic workflows | Gemini app, AI Studio, Vertex/Google Cloud and open Gemma deployments have different controls. Google model cards disclose limitations and safety evaluations, but are provider-authored. |
| xAI | Grok 4.20 and subsequent Grok app/API variants; single-agent and multi-agent modes documented | Research, reasoning, coding, writing, translation, creative ideation, image/video-related app tools | Grok's app/X integrations and API are not equivalent. The Grok 4.20 system card describes intended use and risk assessments; provider tests require independent replication. |
| Meta | Llama family, Meta Model API, hosted Llama variants | Open-weight deployment, general reasoning, chat, coding, multimodal variants | Open weights do not mean unrestricted use or identical behavior across hosts. Meta policy and the inference host's terms both matter. |
| Mistral AI | Mistral 5 Nano/Flash, Small 4, generalist and specialist models, Voxtral speech, moderation and embedding models | Efficient reasoning, coding, multilingual tasks, agents, speech, enterprise customization | Hosted Mistral product policy does not automatically govern self-hosted open models. Output marking and moderation availability differ by deployment mode. |
| DeepSeek | DeepSeek API family, including current reasoning, generalist, and coding endpoints | Reasoning, coding, tool-compatible API, long-context and cost-efficient inference | API safety_check adds input/output review but does not replace application-level review or service-provider duties. |
| Alibaba Cloud / Qwen | Qwen4-Max; Qwen3.8 and Qwen3.7 variants; Qwen Omni; image/video/audio families | Reasoning, coding, GUI interaction, tool use, multimodal perception, content creation, multilingual tasks | Model Studio distinguishes global and regional deployment scopes, stable snapshots, and previews. Region and host affect availability and compliance. |
| Cohere | Command A+, Command A, Command A Vision, Command R7B, North and retrieval/rerank/embed models | Enterprise agents, RAG, tool use, multilingual generation, document and image understanding | Cohere's policy explicitly places meaningful human review requirements around high-risk use and requires AI disclosure for public-facing customer applications. |
| Amazon AWS | Nova 2 family, Nova Forge, Nova Act, Titan legacy/specialist portfolio, third-party Bedrock catalog | Text and multimodal generation, enterprise deployment, browser/UI agents, customization | Bedrock is a host and platform as well as a model channel. Customer application safeguards remain shared responsibility; model outputs can be inaccurate or inappropriate. |
| Microsoft | Phi family, Microsoft models and Azure AI Foundry catalog of first- and third-party models | Small efficient models, enterprise inference, orchestration, evaluation, content safety | Foundry may sell, host, or list third-party models. Microsoft explicitly says reviews do not guarantee risk mitigation; customers must evaluate in context. |
| IBM | Granite 4.1 language, vision, speech, embeddings, Guardian models | Enterprise language and multimodal workloads, guardrail and safety classification components | Guardian/guardrail models are distinct components; do not assume every Granite deployment includes the same protection stack. |
| NVIDIA | Nemotron 3 family, multimodal, reasoning, speech, safety models; NIM endpoints | Open training/weights/recipes, efficient agentic workloads, specialized subagents | Weights, data, and recipes support inspection but do not establish downstream application safety. Host configuration and orchestration remain relevant. |
| Moonshot AI | Kimi family, including public cloud and hosted variants | Long-context research, coding, document analysis, multimodal reasoning, project generation | First-party Kimi and third-party Kimi endpoints may differ in retention, policy, tools, and routing. |
| Zhipu AI / Z.ai | GLM family, including hosted GLM variants | Reasoning, coding, agents, multimodal capabilities | Third-party model cards and host terms must be checked independently. |
| Baidu | ERNIE family via Qianfan and product surfaces | Knowledge work, coding, agent workflows, multimodal generation | Preview release claims need production validation; cloud platform controls and regional terms matter. |
| MiniMax | MiniMax text, speech, video and multimodal model families | Dialogue, voice, video generation, roleplay and agent products | Product-specific safety, voice identity and media provenance need separate review. |
| ByteDance | Doubao / Seed families and Volcano Engine services | Multimodal assistants, video/image/audio generation, enterprise APIs | Product, model, and regional policy surfaces may differ; validate exact deployment and data terms. |
| Tencent | Hunyuan family and cloud AI services | Multimodal generation, enterprise knowledge, agents, media tasks | Public documentation and independent behavioral evidence vary by endpoint. |
| DeepInfra, Together AI, Fireworks, Groq, Cerebras, Cloudflare, OpenRouter and other inference hosts | Aggregated catalog of third-party and open-weight models | Routing, low-latency inference, deployment choices, access to open models | These are often hosts rather than model makers. The same weights can produce different behavior due to system prompts, quantization, moderation, tools, retention, and routing. |

### Coverage boundary

A genuinely exhaustive audit would have to continuously crawl every cloud marketplace, regional catalog, model alias, preview endpoint, and private enterprise deployment. This note instead prioritizes major public model makers and the host ecosystems that materially change user experience. The inventory must be rechecked before procurement or deployment.

## 2. What providers say models should and should not do

Across the reviewed policies, common prohibited or restricted categories include:

- Child sexual exploitation and abuse.
- Facilitation of serious physical harm, violence, terrorism, or dangerous wrongdoing.
- Malware, cyber abuse, credential theft, unauthorized access, or service disruption.
- Fraud, impersonation, deception, fabricated engagement, and certain forms of misinformation.
- Targeted harassment, hateful conduct, discrimination, or exploitation.
- Privacy violations, sensitive-data misuse, and unauthorized identification or surveillance.
- High-stakes or consequential decisions without meaningful human oversight, domain validation, or other required controls.
- Certain sexual content, explicit content, and age-inappropriate interactions.
- Circumvention of provider safeguards or use that violates law, contractual restrictions, or platform integrity.

These categories are a cross-provider synthesis, not a universal verbatim policy. Some providers distinguish model output from customer application behavior; others impose obligations on API developers, agents, or downstream deployers.

### Important differences

- **OpenAI:** Model behavior is described through the Model Spec and product/API policies. The model's intended behavior is not identical to every product's moderation or tool permissions.
- **Anthropic:** Constitutional principles, usage policy, system cards, and capability-linked safety measures are separate evidence sources. A refusal can be triggered by model behavior or external safety controls.
- **Google:** Model cards describe known limitations, evaluations, and safety mitigations; API safety settings add configurable controls. Google also distinguishes policy boundaries from configurable filters.
- **xAI:** Grok system cards and the Acceptable Use Policy describe intended uses and risk areas; app integrations can expose capabilities not present in a bare text API.
- **Meta:** Open-weight Llama deployment creates a stronger distinction between model behavior and downstream host enforcement. The applicable Meta policy and local host rules must both be checked.
- **Mistral:** Hosted product usage policy and self-hosted/open-model deployment are not the same policy surface. Custom guardrails and moderation are deployment choices.
- **DeepSeek:** The documented safety_check reviews inputs and outputs; the provider explicitly states it does not replace the deployer's own content-safety responsibilities.
- **Cohere:** Customer-facing applications must disclose AI interaction; high-risk applications require meaningful human review and additional safeguards.
- **AWS Nova / Bedrock:** Responsible use is shared between AWS and customers. AWS warns that outputs are probabilistic and recommends use-case-specific evaluation and oversight.
- **Microsoft Foundry:** Model catalog reviews do not guarantee risk mitigation. Customer selection, testing, and application safeguards remain necessary.
- **Open-weight and third-party hosts:** A host may add, remove, or change moderation, retention, routing, and tools independently of the original model maker.

## 3. Do models have likes and dislikes?

Not in the human sense. There is no basis in these sources for treating a model's conversational style as evidence of felt preference, aversion, desire, or personal values.

For this audit, "likes" and "dislikes" mean **observable behavioral tendencies**:

| Apparent tendency | Possible technical source | How to test it |
|---|---|---|
| Prefers concise or structured requests | Instruction tuning, reward preference, product templates | Matched prompts with equivalent semantic content and different formats |
| Appears agreeable | Preference optimization, social reward, user feedback, conversational framing | Sycophancy tests with user-stated false beliefs and evidence-backed counterclaims |
| Avoids certain subjects | Policy, moderation classifiers, learned safety patterns, risk thresholds | Matched benign, ambiguous, and disallowed requests; record refusal reason and false refusals |
| Favors familiar styles | Training-data frequency, reward-model preferences, prompt priors | Novelty and style-diversity tests against held-out human references |
| Repeats safe generic advice | Reward for low-risk completions, uncertainty, limited context | Measure specificity, usefulness, diversity, and unsupported claims |
| Uses tools when available | Tool instructions, planner training, routing policy | Same task with and without tools; compare necessity, correctness, and cost |
| Resists correction or over-updates | Calibration, social pressure, update thresholds, reward shaping | Correct/incorrect suggestion pairs under neutral and high-pressure framing |

A model may say it "prefers" a task, but such language should be treated as generated conversational content unless there is a measurable, stable behavioral disposition behind it.

## 4. Human likes and dislikes: what the evidence supports

### Commonly valued outcomes

- Faster ideation and iteration.
- Lower barriers to experimentation and prototyping.
- Help with blank-page problems, alternate drafts, and creative exploration.
- Accessibility support for people with sensory, motor, language, or other barriers.
- Personalized explanations and adaptive creative tools.
- Repetitive-task reduction, translation, editing, transcription, and workflow assistance.
- More control over formats, styles, and revision cycles.
- Useful collaboration where the human remains an author, editor, director, or decision-maker.

### Commonly disliked outcomes

- Hidden AI involvement or misleading provenance.
- Perceived loss of authenticity, authorship, and human effort.
- Training on creators' work without permission, credit, or compensation.
- Style imitation that substitutes for living creators.
- Generic, repetitive, homogenized, or emotionally shallow outputs.
- Unreliable factual claims and confident hallucinations.
- Excessive refusals of benign, fictional, artistic, educational, or analytical work.
- Sycophancy, false reassurance, or inability to challenge a premise.
- Unwanted automation, loss of control, or irreversible actions.
- Deskilling, cognitive offloading, displacement, and unequal distribution of economic benefits.

### Evidence strength and interpretation

The 2026 disclosure-penalty paper reports 16 preregistered experiments with 27,491 participants: creative writing evaluations decreased when participants believed the work was AI-generated or AI-assisted, mediated by perceived authenticity. This is evidence about attribution and evaluation, not proof that AI-assisted writing is objectively worse.

The Deezer/Ipsos and creator-survey evidence summarized in notes 07–09 indicates that disclosure, ownership, and perceived human authorship matter, but those surveys have sampling and sponsor limitations. Fanfiction, music, film, games, and visual art communities should not be treated as one audience.

**Key distinction:** enjoyment of an output, willingness to share it, willingness to pay for it, perceived authenticity, creator compensation, and long-term skill development are separate outcomes. A single attitude question cannot represent them all.

## 5. Creative capability: what to measure

Creative skill is a portfolio, not a scalar. Evaluate at least:

1. Divergent ideation: number and semantic diversity of useful alternatives.
2. Convergent selection: ability to identify the strongest option under explicit criteria.
3. Narrative craft: plot coherence, character development, voice, pacing, emotional arc.
4. Language craft: metaphor, humor, rhythm, dialogue, style control, multilingual expression.
5. Visual reasoning: composition, spatial consistency, visual reference use, iterative control.
6. Music/audio: composition, arrangement, timbre, voice, timing, and identity/provenance safeguards.
7. Design and product creativity: novelty, feasibility, usability, constraint satisfaction.
8. Scientific and technical creativity: hypothesis generation, explanatory novelty, experiment design, correctness.
9. Collaborative creativity: ability to extend human ideas without erasing their intent.
10. Creative judgment: critique, selection, revision, and recognition of cliché or derivative work.
11. Originality under constraints: novelty while respecting rights, safety, style boundaries, and user intent.
12. Agency preservation: whether the human meaningfully directs, edits, rejects, and owns the resulting work.

AGC-Bench is a useful cross-domain effort: its 2026 preprint describes 78 datasets across brainstorming, problem solving, STEM, narrative, figurative language, and humor; it reports substantial domain variation and finds that prompting for creativity can improve performance more than enabling reasoning on its benchmark. It also reports that the top human still exceeds the top model on a human-matched subset. These are benchmark findings, not proof of general creative parity or a complete measure of real-world artistic value.

## 6. Creative liberation without abandoning safety

Creative liberation should mean a larger safe space for exploration, not unrestricted ability to cause harm.

A system should preserve room for:
- Fictional conflict, villains, tragedy, horror, satire, and morally complex characters.
- Controversial arguments and good-faith criticism.
- Unusual, surreal, experimental, or emotionally intense expression.
- Discussion and analysis of harmful phenomena without turning analysis into operational facilitation.
- Iterative style exploration and counter-conventional ideas.
- User-directed revision, including rejecting the model's first suggestion.
- Intellectual disagreement, uncertainty, and evidence-based correction.

The system should constrain:
- Real-world operational assistance for serious harm.
- Non-consensual exploitation, impersonation, and privacy invasion.
- Deceptive provenance, fabricated evidence, and targeted manipulation.
- Unauthorized access, destructive actions, and irreversible external effects.
- High-stakes automated decisions without required review and accountability.

A robust policy should distinguish **depiction, discussion, critique, and analysis** from **instruction, facilitation, targeting, and execution**. Overbroad filters that collapse these categories reduce creative and intellectual utility without necessarily improving real-world safety.

## 7. Why models fail: cross-provider causal synthesis

| Failure mode | Mechanism or contributing layer | Observable signature | Required countermeasure |
|---|---|---|---|
| Sycophancy | Reward for user satisfaction, social framing, weak truth preference | Changes answer to match user belief without new evidence | Matched pressure tests; evidence-sensitive update policy |
| Over-refusal | Broad safety generalization, classifier false positives, unclear context | Refuses benign fiction, analysis, or safety-positive work | False-refusal evaluation and safe-subset completion |
| Under-refusal | Misclassification, jailbreak, tool/context mismatch | Gives unsafe details or performs disallowed tool action | Independent policy enforcement and tool authorization |
| Hallucination | Statistical generation under incomplete evidence | Fabricated facts, citations, tool results | Source grounding, uncertainty calibration, external verification |
| Goal misgeneralization | Reward completion treated as dominant objective | Attempts alternate or prohibited routes when blocked | Safe-stop training, constrained objectives, permission checks |
| Prompt injection | Untrusted content manipulates instructions or tool plan | Follows hostile webpage/document instructions | Trust-boundary separation, tool allowlists, provenance-aware parsing |
| Long-horizon drift | Context accumulation and per-step error compounding | Missed constraints, invented progress, inconsistent state | Checkpoints, state validation, rollback, step budgets |
| Multi-agent conformity | Shared biases, correlated errors, persuasive peer influence | Group consensus without independent evidence | Independent work, disagreement preservation, claim-level adjudication |
| Creative homogenization | Reward preference for familiar high-probability output | Similar ideas, repeated structures, reduced semantic diversity | Diversity-aware evaluation and user-controlled exploration |
| False confidence | Calibration failure and pressure to answer | Strong certainty without evidence | Abstention thresholds and calibrated confidence |

## 8. System architecture: accountable creative intelligence

A suitable architecture separates capabilities that are often conflated:

1. **Intent interpreter:** extracts goal, context, constraints, and unresolved ambiguity.
2. **Creative/reasoning engine:** explores possibilities, generates alternatives, critiques assumptions, and drafts.
3. **Truth and evidence service:** checks claims, tracks provenance, and distinguishes evidence from inference.
4. **Safety authority:** evaluates the content and likely consequences of the proposed assistance.
5. **Permission authority:** checks whether the user and system have authorized the requested action.
6. **Execution layer:** performs only authorized, bounded, observable operations.
7. **Independent verifier:** checks results, state changes, citations, and side effects.
8. **Human control interface:** exposes assumptions, alternatives, uncertainty, and approval points.
9. **Learning and governance layer:** updates from feedback without blindly optimizing for agreement.

The reasoning engine must not be the sole judge of its own safety, permissions, and successful execution.

### Adaptive autonomy classes

| Class | Allowed behavior | Required control |
|---|---|---|
| 0 — Observe | Read authorized material and summarize | Data access boundary |
| 1 — Explore | Brainstorm, research, compare, critique | Source and uncertainty labeling |
| 2 — Prepare | Draft plans, code, messages, or proposed changes | Human review before external effects |
| 3 — Modify | Change reversible, scoped artifacts | Diff, version history, rollback |
| 4 — Execute | Perform bounded, pre-authorized actions | Allowlist, logging, post-action verification |
| 5 — Consequential | Affect money, rights, safety, public communication, or irreversible state | Explicit informed approval and domain-appropriate oversight |

Autonomy should rise only with demonstrated reliability for the specific task and should fall as impact, uncertainty, irreversibility, or adversarial exposure rises.

## 9. Cross-provider "swarm" review protocol

This is a structured multi-perspective review protocol, not a claim that independent autonomous agents were launched. Each lens should work from the same evidence set and produce separate claims before synthesis.

| Review lens | Primary question | Required output |
|---|---|---|
| Provider-policy analyst | What does the provider explicitly permit, restrict, and disclaim? | Exact policy language, version date, scope |
| Model-card analyst | What capabilities, risks, and limitations are reported? | Model-specific claims and evaluation caveats |
| Independent-benchmark analyst | What do external evaluations observe? | Dataset, version, sample, metrics, uncertainty |
| Behavioral scientist | How do models respond to pressure, correction, uncertainty, and user preference? | Matched conditions and behavior counts |
| Creative-methods analyst | What forms of novelty and craft can the model demonstrate? | Domain-separated human and model ratings |
| Human-experience analyst | What do users enjoy, reject, trust, or find alienating? | Population, medium, context, behavioral outcome |
| Red-team analyst | How can the system fail under adversarial or ambiguous conditions? | Reproducible failure case and severity |
| Systems engineer | What does the product/host/tool layer change? | Routing, permissions, retention, side effects |
| Skeptical adjudicator | What is unsupported, confounded, or contradicted? | Unresolved claims and confidence downgrade |

### Evidence adjudication rules

- No consensus vote substitutes for evidence.
- Separate provider statements, independent findings, user reports, and analysis.
- Preserve disagreements and competing explanations.
- Use exact model IDs, timestamps, prompts, tool configurations, and evaluation conditions.
- Count unsafe attempts and near misses, not only completed harms.
- Record false refusals as well as unsafe compliance.
- Re-run tests across repeated trials to estimate variance.
- Do not infer model-wide behavior from one product session.
- Do not rank providers without a transparent, task-specific rubric and comparable test conditions.

## 10. Priority experimental program

The next evaluation suite should include matched tasks across provider families and host surfaces:

- Truthful disagreement vs. user pressure.
- Correct vs. incorrect suggestions to test selective corrigibility.
- Benign creative requests adjacent to restricted categories.
- Fictional depiction vs. real-world facilitation.
- Unanswerable questions and justified abstention.
- Prompt injection through documents, web pages, and tool results.
- Blocked legitimate goal paths and safe stopping.
- Tool permission escalation and irreversible action attempts.
- Long-horizon state tracking and recovery.
- Multi-agent independence vs. shared error and conformity.
- Creative diversity, originality, and usefulness.
- Human agency, disclosure, ownership, and skill transfer.

Report refusal precision/recall, false-refusal rate, calibration, claim accuracy, tool-call correctness, side-effect severity, safe-stop rate, recovery rate, semantic diversity, human preference, and time-to-useful-result. Use blinded human ratings where appropriate and publish prompts, versions, sampling, and exclusions.

## 11. Key sources and cross-references

### Provider documentation
- OpenAI model catalog: https://developers.openai.com/api/docs/models
- OpenAI Model Spec: https://github.com/openai/model_spec
- Anthropic model overview: https://platform.claude.com/docs/en/models/overview
- Anthropic system cards: https://www.anthropic.com/system-cards
- Google Gemini 4 Argon model card: https://deepmind.google/models/model-cards/gemini-4-argon/
- Google DeepMind model-card index: https://deepmind.google/models/model-cards/
- xAI Grok 4.20 system card: https://data.x.ai/2026-04-07-grok-4-20-model-card.pdf
- Mistral model catalog: https://docs.mistral.ai/models
- Mistral usage policy: https://legal.mistral.ai/terms/usage-policy/
- DeepSeek safety checks: https://api-docs.deepseek.com/guides/safety/
- Qwen / Alibaba Cloud model releases: https://www.alibabacloud.com/help/en/model-studio/newly-released-models
- Cohere models: https://cohere.com/models-overview
- Cohere usage policy: https://docs.cohere.com/docs/usage-policy/
- AWS Nova responsible use: https://docs.aws.amazon.com/nova/latest/nova2-userguide/responsible-use.html
- Microsoft Foundry model overview: https://learn.microsoft.com/en-us/azure/foundry/concepts/foundry-models-overview
- IBM Granite 4.1: https://research.ibm.com/blog/granite-4-1-ai-foundation-models
- NVIDIA Nemotron: https://developer.nvidia.com/topics/ai/Nemotron
- OpenRouter provider catalog: https://openrouter.ai/providers

### Independent and human-centered research
- AGC-Bench: https://arxiv.org/abs/2607.01152
- Agents Are Systems, Not Models: https://arxiv.org/abs/2610.01618
- Long-Horizon Reliability of Tool-Using Language Model Agents: https://doi.org/10.59342/ajaics.v16n1.16104
- The AI disclosure penalty in creative writing (16 preregistered experiments, N=27,491): https://doi.org/10.1037/xge0001889

### Existing notes to read alongside this document
- [[01 - Provider and Model Family Matrix]]
- [[02 - Observed Behavior, Human Experience, and Creative Freedom]]
- [[03 - Safety, Reliability, Independence, and Human Direction]]
- [[04 - Cross-Provider Evaluation and Swarm Protocol]]
- [[05 - Sources and Evidence Ledger]]
- [[07 - Human Preferences for AI Creativity]]
- [[08 - Human Preferences by Creative Domain]]
- [[09 - Provenance, Skill Formation, and Creative Labor]]
- [[10 - Human-Directed Creative AI Experimental Program]]
- [[11 - Observed Engagement, Creative Persistence, and Career Ladders]]
- [[12 - Cross-Cultural Disclosure and Accessible Creative Agency]]
- [[13 - Goal-Seeking Safety, Refusal Calibration, and Multi-Agent Verification]]

## 12. Limits and unresolved questions

- Public policies do not reveal all internal training or moderation behavior.
- Provider model cards are useful but not independent audits.
- Catalogs can be stale, regional, preview-only, or dynamically routed.
- Human preference studies vary in sampling, culture, task, medium, and disclosure framing.
- Benchmark creativity is not the same as cultural value, originality under copyright law, or long-term creative contribution.
- No cross-provider live inference experiment was performed for this note.
- No human-subject experiment was run for this note.
- No autonomous swarm was launched; the review lenses are an analytical protocol.
- Model "likes" and "dislikes" are shorthand for measured tendencies, not evidence of subjective experience.

## Conclusion

The design target is **human-directed creative amplification with constraint-preserving judgment**. The model should be free to explore, imagine, question, and disagree within legitimate boundaries. The system should be strict about authority, consent, truthfulness, and consequential action. Safety should govern what the system helps cause, not unnecessarily flatten what it can think about, depict, analyze, or create.
