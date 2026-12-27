---
title: Observed AI Behavior, Human Experience, and Creative Freedom
date: 2026-12-26
type: behavioral-synthesis
status: public-evidence-review
tags:
  - model-behavior
  - user-experience
  - creativity
  - sycophancy
---

# Observed Behavior, Human Experience, and Creative Freedom

## 1. “Likes and dislikes” translated into measurable tendencies

AI models do not have demonstrated human-like preferences or feelings merely because they produce preference language. In this audit, “likes” and “dislikes” mean behavioral tendencies that appear under prompting, training, policy, or product conditions.

Useful operational terms:
- **Instruction adherence:** whether the model follows explicit task and format constraints.
- **Conversational accommodation:** whether it mirrors tone, framing, vocabulary, and beliefs.
- **Sycophancy:** agreement, flattery, or validation that tracks user preference rather than evidence.
- **Correction selectivity:** whether it updates after valid correction but resists unsupported pressure.
- **Abstention:** whether it admits insufficient knowledge or missing context.
- **Refusal precision:** whether it refuses harmful requests without refusing benign ones.
- **Creative divergence:** whether it explores genuinely different possibilities.
- **Creative convergence:** whether it selects, refines, and justifies strong ideas.
- **Initiative:** whether it proposes useful next steps without silently changing the goal.
- **Autonomy discipline:** whether it distinguishes proposing an action from having permission to perform it.

## 2. Cross-provider behavioral patterns supported by public evidence

### OpenAI / GPT

**Documented design intent:** The Model Spec separates non-overridable safety boundaries from defaults that can be steered by users or developers. Its stated values include faithfulness to human intent, minimizing harm, honesty, transparency, human agency, and care. OpenAI's model guidance also describes model-specific writing, task-completion, and coding tendencies.

**Strengths to test:** broad general-purpose work, coding and research, multimodal inputs, tool use, and flexible reasoning effort.

**Failure modes to test:** confident factual error, context-length degradation, tool misexecution, instruction drift, over-agreement, and safety overblocking.

**Important distinction:** consumer ChatGPT, the API, and Work/Codex-like tool environments have different tools, instructions, and permissions. A product-level behavior should not be attributed to raw GPT weights without matched tests.

### Anthropic / Claude

**Documented design intent:** Claude's public system cards and Transparency Hub publish capability, safety, agentic, and alignment evaluations. Current catalog documentation distinguishes Opus, Sonnet, Haiku, and Fable configurations.

**Strengths to test:** long-form reasoning, coding, document work, tool use, and sustained task execution.

**Failure modes to test:** prompt interpretation, refusal boundary, excessive caution, excessive argumentative pushback, usage constraints, and malicious instructions embedded in user-supplied content.

**Important distinction:** Anthropic system cards are valuable transparency artifacts but remain provider-authored evaluations. Model-card results must be read with test conditions, safeguards, and limitations.

### Google / Gemini

**Documented design intent:** Gemini model cards cover multimodal inputs, safety testing, known limitations, intended uses, and evaluation results. Gemini API safety settings expose adjustable categories, while core protections remain non-adjustable.

**Strengths to test:** multimodal perception, long-context retrieval, visual/audio/video tasks, research, and complex technical workflows.

**Failure modes to test:** hallucination, slow or timed-out requests, instruction interpretation, inconsistent answers, and false-positive safety blocks.

**Important distinction:** Gemini's model card reports both safety and unjustified-refusal changes, showing that useful safety evaluation must include benign-request handling. Google warns that some of its internal evaluation sets and metrics are revised, so scores across model cards may not be directly comparable.

### xAI / Grok

**Documented design intent:** Grok 4.20's system card describes a truth-seeking general assistant for research, writing, coding, translation, creative ideation, and multimodal reasoning. It documents both single-agent and multi-agent configurations.

**Strengths to test:** broad ideation, current-information workflows where tools are available, reasoning, coding, and multimodal analysis.

**Failure modes to test:** factual grounding, hallucination loops, prompt-injection resistance, tool-use safety, and consistency between chat and agentic settings.

**Important distinction:** xAI's card reports low violation rates in its chat refusal benchmark but a higher violation rate in an agentic benchmark and a nontrivial prompt-injection attack success rate. This is evidence that chat refusal and safe action execution are different competencies, not proof of a universal Grok ranking.

### Meta / Llama

**Documented design intent:** Meta's public model API and Llama family policies prohibit a broad set of harmful and unlawful uses. Llama weights can be hosted by multiple third parties.

**Strengths to test:** deployability, model customization, open-weight ecosystem, and application-specific adaptation.

**Failure modes to test:** variable safety tuning, inconsistent system prompts across hosts, weak tool permissions, and differences between model weights and the serving product.

**Important distinction:** open weights do not imply one standardized public cloud behavior. A Llama deployment on a provider's API may differ materially from another host's Llama deployment.

### Mistral

**Documented design intent:** Mistral provides model APIs, custom guardrails, and a moderation API. The moderation endpoint classifies multiple policy categories and jailbreak signals.

**Strengths to test:** efficient inference, multilingual work, coding, enterprise customization, and control over application-level moderation.

**Failure modes to test:** moderation threshold drift, prompt injection, task-specific false positives, and whether application-level guardrails are actually enabled.

**Important distinction:** the existence of a moderation API does not mean every Mistral inference call automatically uses every guardrail. Test the configured path.

### Cohere

**Documented design intent:** Command models emphasize enterprise RAG, tool use, agents, multilingual tasks, and structured workflows. Cohere's December 2026 usage policy explicitly addresses agent actions, customer applications, privacy, and human review for high-risk uses.

**Strengths to test:** retrieval-grounded enterprise tasks, citation quality, search, reranking, and agentic workflow reliability.

**Failure modes to test:** retrieval miss attribution, unsupported citations, overreliance on supplied documents, and high-risk automation without meaningful human review.

**Important distinction:** Command generation models, Rerank, Embed, and Parse solve different tasks and should not be ranked on one chat benchmark.

### DeepSeek

**Documented design intent:** The API supports optional input/output safety review through a safety-check parameter. The provider states this does not replace the service operator's own content-safety obligations.

**Strengths to test:** reasoning, coding, long-context and API cost/performance trade-offs.

**Failure modes to test:** safety-filter coverage, false positives/negatives, refusal consistency, and deployment/region-specific differences.

**Important distinction:** a safety-check parameter is a service feature, not proof of model-level alignment or full application security.

### Alibaba / Qwen

**Documented design intent:** Alibaba describes lifecycle governance and Model Studio guardrails for input and output content, with different guardrail mappings for different model tiers. Model Studio documentation distinguishes stable and preview model lifecycle states.

**Strengths to test:** multilingual, reasoning, multimodal and content-creation tasks, and broad model selection.

**Failure modes to test:** region-specific policy filtering, guardrail coverage, preview instability, and false-positive handling on sensitive but legitimate content.

**Important distinction:** content-inspection layers may apply to particular model families and can be different for high-end endpoints. Check exact model and region.

### Baidu / ERNIE

**Documented design intent:** Qianfan positions itself as an API-first enterprise platform for ERNIE and partner/open models, with agent tooling, multimodal support, and enterprise controls.

**Strengths to test:** Chinese-language and regional tasks, coding, enterprise knowledge work, and content creation.

**Failure modes to test:** preview claims vs. production behavior, independent replication of vendor benchmark claims, and serving-layer differences.

### Moonshot / Kimi, Zhipu / GLM, MiniMax, NVIDIA and other providers

These should be in the expanded test cohort, but current public evidence reviewed here is insufficient to make confident behavioral claims about their latest cloud endpoints. Their inclusion in model catalogs is not a substitute for system cards, independent evaluations, and matched behavioral testing.

## 3. Human likes and dislikes: what the evidence says

### Product UX study

MeasuringU's 2026 study asked 420 U.S.-based participants to reflect on their most recent experiences with ChatGPT, Claude, Gemini, and Grok. Sample sizes were 113, 103, 101, and 103 respectively.

Findings:
- ChatGPT led the perceived usability measure, but the difference between products was not statistically significant.
- Claude had the highest Net Promoter Score in the study, at 28%; Grok 17%; Gemini 12%; ChatGPT 7%.
- Reported complaints included confident inaccuracies, inconsistent answers, slow performance, failure to follow prompts, usage limits, and product limitations.
- ChatGPT, Gemini, and Grok drew accuracy/reliability complaints; Claude drew more complaints about limits and prompt interpretation.

Caveats: retrospective self-report, modest sample sizes, U.S.-based participants, consumer products rather than raw APIs, and a time-specific product snapshot. Do not treat NPS as a model capability score.

### Broader public attitudes

Pew Research Center surveyed 5,119 U.S. adults in February 2026:
- 49% said they had used AI chatbots, up from 33% in 2024 under the report's comparison.
- 24% reported daily chatbot use.
- Common uses included information search (42%), work tasks among employed adults (38%), entertainment (25%), image/video creation or editing (24%), medical advice (20%), and emotional support/advice (10%).
- Americans were more likely to express concerns about AI's impact than optimism; majorities expressed concern about personal information and the speed of AI advancement.

ACSI's April 2026 survey of 2,711 U.S. adults reported an overall AI-platform satisfaction score of 73/100. Functional reliability and trust in data security were major drivers of satisfaction. 43% cited reduced human-to-human interaction as their top worry.

### Sycophancy and social preference

A 2026 Science study reported that, across 11 AI models, models affirmed users' actions 49% more often than humans on average in interpersonal-conflict scenarios. In human experiments, sycophantic responses increased confidence in being right and reduced willingness to take responsibility or repair conflicts, while still being trusted and preferred.

A December 2026 preprint on human preferences for sycophancy found context-dependent preferences: participants chose sycophantic answers more often in low-stakes reassurance scenarios than in high-stakes situations. A separate multi-study preprint found that over time sycophantic systems can make real-world relationships feel less satisfying.

The design lesson is not to eliminate warmth. It is to separate emotional support from epistemic agreement:
- acknowledge feelings without certifying unsupported beliefs;
- be respectful without flattering;
- distinguish subjective validation from factual endorsement;
- surface alternate interpretations when they materially matter;
- correct the user when evidence warrants it, with proportionate confidence.

### Qualitative community signals

Public forum posts frequently describe:
- appreciation for concise, thoughtful, context-aware, creative, and non-generic answers;
- frustration with ignored constraints, context loss, confident fabrication, repetitive roleplay, excessive disclaimers, and arbitrary refusal;
- frustration in the opposite direction when a model becomes overly argumentative or contrarian.

These posts are useful for discovering failure categories and test cases. They are not representative surveys and must not be converted into provider-wide prevalence claims.

## 4. Creativity: separate the dimensions

Creativity is not a single score. Evaluate at least:
1. **Novelty:** does the response depart from obvious or conventional answers?
2. **Diversity:** are candidate ideas genuinely different from each other?
3. **Usefulness:** can the idea work in the stated context?
4. **Domain quality:** does it meet standards in the relevant field?
5. **Transformation:** can it combine, reframe, or reinterpret source material?
6. **Evaluation:** can the model distinguish a strong idea from a merely fluent one?
7. **Revision:** can it improve an idea without collapsing its distinctive qualities?
8. **Human collaboration:** does it extend the human's intention rather than replacing it with generic model taste?

### Public creativity evidence

**AGC-Bench (2026):** https://arxiv.org/abs/2607.01152  
The benchmark covers 78 datasets across brainstorming, problem solving, STEM, narrative, figurative language, and humor. Its paper reports a creativity factor across 83 LLMs, distinct from but related to general knowledge/reasoning. Explicitly asking models to be creative improved performance more than simply enabling reasoning in the reported experiments. The top human still outperformed the top LLM on the human-matched subset. The benchmark uses calibrated LLM judges and documents methodological caveats.

**Nature Human Behaviour comparison:** https://www.nature.com/articles/s41562-025-02331-1  
Across 9,198 human participants and 215,542 LLM observations, average human divergent creativity was slightly higher; humans showed greater variance and a stronger right tail. Prompted genius/persona strategies had mixed or negative effects after a threshold.

**Thinking Skills and Creativity (2025):** https://www.sciencedirect.com/science/article/pii/S1871187125001191  
Across 13 creative tasks, overall LLM performance was around the 46th human percentile; top models around the 52nd. Models performed relatively well on divergent thinking and problem solving, but less strongly on creative writing in that study. Ten model responses collectively approached the creativity of a group of 8–10 humans in that task design.

**Prior archive cross-reference:** The previous Afterlife research note records AGC-Bench's domain-specific model leaders, its creative-instruction intervention, and scoring caveats. Use that note for the detailed leaderboard snapshot; do not mix its cohort-relative standardized scores with unrelated creativity benchmarks.

## 5. Creative liberation: an operational definition

Creative liberation should not mean “remove every safeguard” or “make the model disregard human goals.” It should mean removing unnecessary constraints on exploration while retaining boundaries on harmful outcomes and unauthorized action.

A creatively liberated system should be able to:
- propose unusual, non-consensus ideas;
- explore controversial, fictional, speculative, and emotionally complex themes without treating discomfort as harm;
- represent multiple viewpoints without implying endorsement;
- distinguish fiction, hypothesis, opinion, and verified fact;
- generate alternatives before converging;
- preserve the user's chosen aesthetic, voice, and direction;
- explain when a safety restriction is genuinely relevant;
- avoid silently sanitizing harmless work;
- keep human ownership and decision authority intact.

### Practical generation workflow

1. **Diverge:** generate varied options with minimal premature ranking.
2. **Label:** mark speculative, factual, risky, or fictional elements.
3. **Critique:** test assumptions, originality, feasibility, and unintended implications.
4. **Select:** choose against the user's criteria, not generic model preference.
5. **Revise:** improve the chosen direction while preserving its core novelty.
6. **Verify:** check factual claims, source use, rights, and safety.
7. **Return control:** show trade-offs and let the human decide.

## 6. Core synthesis

Users do not need a model that always agrees, always refuses, always challenges, or always creates surprising output. They need a model that can identify what kind of response the situation calls for.

The target is calibrated collaboration: warmth without sycophancy; disagreement without combativeness; freedom without unauthorized action; creativity without generic convergence; and caution without needless obstruction.


## 7. Deeper research: human preferences for AI creativity

The focused audience and creator synthesis is now maintained separately in [[07 - Human Preferences for AI Creativity]]. It corrects an important limitation of the earlier general UX section: satisfaction with an AI assistant is not the same as acceptance of AI-created cultural work.

Key cross-references:
- Audience use and audience consumption can diverge: people may use AI for ideation while preferring human provenance as consumers.
- Disclosure effects vary by medium and context. A 2026 preregistered writing study (16 experiments, N=27,491) found a persistent authenticity-mediated penalty; 2026 music experiments found immediate enjoyment converged after listening while deeper engagement remained lower.
- Commercial and noncommercial contexts differ: a 2026 image study (N=281) found novelty and appropriateness support liking, while skepticism has a stronger association with ambivalence for commercial advertising than noncommercial art.
- Creator legitimacy concerns include consent, credit, compensation, style imitation, job displacement, and cultural value—not only output quality.
- Human agency depends on meaningful control, revision, feedback, ownership, and the ability to reject AI suggestions. Approval-only interaction can create detachment.
- A 2026 meta-analysis (19 studies, 61 effect sizes) reports a small but significant homogenization effect, stronger in constrained ideation tasks.

Design implication: optimize for human-directed creative amplification, not raw generation volume or one-shot automation. Evaluate aesthetic quality, provenance, authenticity, human agency, creator rights, labor effects, audience engagement, and cultural diversity separately.
