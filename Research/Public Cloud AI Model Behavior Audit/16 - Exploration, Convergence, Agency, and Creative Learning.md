---
title: Exploration, Convergence, Agency, and Creative Learning in Human-AI Creation
date: 2026-12-26
type: research-synthesis
status: public-evidence-review
tags:
  - human-ai-co-creation
  - divergent-thinking
  - convergent-thinking
  - creative-agency
  - creative-learning
  - workflow-design
---

# Exploration, Convergence, Agency, and Creative Learning in Human-AI Creation

## Scope

This note deepens the creative-process research. It focuses on the mechanisms that determine whether AI collaboration expands creative possibility or narrows it: exploration, convergence, design fixation, predictable interaction, early aesthetic closure, agency partitioning, cognitive effort, and learning.

It does not compare general provider safety policies or attempt a general model ranking. Evidence is separated by method and scope. Findings from one task or population are not treated as universal laws.

## Executive synthesis

The evidence does not support a simplistic rule that AI should always generate more ideas, or that humans should always do more of the work. Different creative stages require different kinds of support.

A stronger process model is **adaptive alternation between exploration and development, with human agency preserved at every transition**:

- Explore when the concept space is narrow, derivative, or uncertain.
- Deepen when a promising direction has been selected and needs coherence, specificity, and craft.
- Reopen exploration when refinement becomes repetitive, conventional, or disconnected from the original intent.
- Keep the creator able to inspect, reject, combine, revise, and change the collaboration mode.

The most important distinction is between **output performance** and **creative-process quality**. AI can improve speed, variety, clarity, and short-term task scores while reducing the felt value or enjoyment of the creative act in some conditions. Conversely, process-oriented systems can preserve control and reduce fixation even if they require more deliberate interaction.

A creative AI should therefore optimize for more than artifact quality. It should support agency, learning, meaningful effort, diversity, ownership, and the creator's ability to continue without it.

## 1. Exploration and exploitation are different creative operations

The exploration–exploitation distinction is useful for designing human-AI interaction.

### Exploration

Exploration searches for unfamiliar directions:
- New conceptual frames.
- Remote associations and unexpected combinations.
- Alternative genres, forms, structures, and visual languages.
- Counterexamples and inversions.
- Different interpretations of the brief.
- Ideas outside the creator's current reference set.

Exploration is valuable when the creator does not yet know what the work could become. Its value is not only the ideas ultimately selected. Rejected ideas can still reveal new dimensions, constraints, and possibilities.

### Exploitation / deepening

Deepening develops an existing direction:
- Clarifying the premise.
- Adding specificity and internal logic.
- Testing feasibility and coherence.
- Improving structure, composition, pacing, and detail.
- Resolving contradictions.
- Building a rough concept into a usable artifact.

Deepening is valuable once a direction has enough promise to justify investment. It can also build trust because its relationship to the creator's existing idea is easier to understand.

### Why a single default strategy is insufficient

Exploration without convergence can become endless ideation and choice overload. Deepening without exploration can entrench the first plausible concept. A creative workflow needs both, and must make the transition visible and reversible.

## 2. Evidence: AI strategy changes trust and idea adoption

Komura and Yamada (2026), *Deepening ideas vs. exploring new ones: AI strategy effects in human-AI creative collaboration*, conducted a controlled experiment with 148 Japanese participants. Participants and GPT-4.1 alternated ideas in a grid-based brainstorming interface on the topic of increasing café sales. The AI followed a deepening strategy, a broadening strategy, or a random strategy.

The deepening strategy:
- Was more readily recognized by participants as a consistent behavior.
- Received higher competence-trust and moral-trust ratings than the broadening and random conditions.
- Produced a higher selection rate for AI-generated ideas than broadening (6.98 vs. 5.22 selected ideas per session in the reported analysis).
- Did not produce a significant advantage in the total number of selected ideas across all sources.

Interpretation: predictable, legible development of a human-initiated idea can improve trust and adoption. This is not evidence that deepening is more creative than exploration. The authors explicitly note that selectability is not equivalent to originality or long-term innovation value; the study used one short task, one national sample, one model generation, and a specific interface. Expert ratings of selected ideas were not conducted.

Design implication: make the AI's current mode legible. Let the creator choose “develop this direction” or “show me genuinely different directions,” rather than silently switching between them.

Source: https://doi.org/10.1371/journal.pone.0340449

## 3. Evidence: process scaffolding can reduce design fixation

Wen et al. (2025 preprint), *Exploration vs. Fixation*, identify a common interaction problem: users converge on an early “good enough” result and then struggle to escape it. Their HAIExplore image co-creation system separates conceptual brainstorming from parameterized refinement.

In a within-subject comparison with a linear chat interface, the authors report that explicit divergent and convergent stages mitigated design fixation and improved perceived controllability and alignment with user intent.

Interpretation: a conventional chat interface can make each new generation feel like a continuation of the current direction. A process-aware interface can make branching and conceptual distance easier.

Design implication:
- Separate concept exploration from visual or textual refinement.
- Support multiple branches from the same brief.
- Allow users to compare alternatives without replacing the current best candidate.
- Expose refinement intentions as editable parameters or choices.
- Do not rank concepts before the user has had a chance to explore.

This is a preprint and a specific image-generation interface study, so the result needs replication across media.

Source: https://arxiv.org/abs/2512.18388

## 4. Evidence: creative phases activate different cognitive mechanisms

Huang, Long, Zhu, and Zhu (2026), *Human–GenAI collaboration across creative phases: Cognitive mechanisms shaping novelty and usefulness*, use a multimethod design: a qualitative study (N=20), two lab experiments (N=42 and N=44), and an online behavioral experiment (N=198).

They report:
- Collaboration during idea generation can increase novelty through cognitive flexibility.
- Collaboration during idea elaboration can improve usefulness by reducing cognitive overload.
- The effects depend on the phase and perceived GenAI intelligence.

Interpretation: “AI helps creativity” is too broad to be analytically useful. The more precise question is which cognitive demand is being supported at which stage. During exploration, the value may be reframing and switching between concepts. During elaboration, the value may be reducing working-memory burden while the creator develops a selected direction.

Source: https://doi.org/10.1016/j.ijinfomgt.2025.102986

## 5. Evidence: AI can collapse the creative process and create early aesthetic closure

Retkowsky, Hafermalz, and Huysman (published online September 22, 2026), *Harnessing a “Spirited Technology”: How Working with Generative AI Collapses the Creative Process*, report an ethnographic study of creative workers using Midjourney in advertising.

They describe how idea generation, development, visualization, and implementation can be compressed into an iterative interaction between a skilled creative and GenAI. This reduces handovers and can make creative work feel fluid. But highly detailed AI outputs can also create **early aesthetic closure**: an attractive generated image becomes the center of gravity for the project, anchors client expectations, and narrows later development around that aesthetic.

This is a critical mechanism. The issue is not simply that an AI output is derivative or poor. It may be compelling enough to prematurely end exploration.

Design implications:
- Do not make the first high-fidelity output the default project anchor.
- Provide low-fidelity concept exploration before detailed rendering.
- Preserve multiple visual directions in parallel.
- Label early artifacts as provisional explorations.
- Separate concept approval from aesthetic approval.
- Allow a team to reopen the brief after a polished output exists.

The study is situated in advertising and Midjourney use; its organizational findings should not automatically be generalized to all creative work.

Source: https://doi.org/10.5465/amd.2024.0280

## 6. Evidence: creators partition agency over time

Meng et al. (2026 preprint), *Where Does the Human End? Creative Agency with Generative AI across Five Years of Chinese Digital Painting*, report annual interviews with 17 Chinese digital painters from 2021 to 2025.

The authors identify non-uniform patterns:
- Protective resistance to preserve observation, originality, signature, and ownership.
- Pragmatic delegation of bounded tasks such as references, backgrounds, rough sketches, and client-facing drafts.
- Reflective repartitioning of agency, where some creators deliberately define human-only zones and AI-assistance zones.

Other participants described fatigue, precarity, and difficulty identifying a remaining human role. Peer norms, emotional climate, production pressure, copyright, authorship, and labor conditions shaped delegation decisions.

Interpretation: agency allocation is not a one-time setting. Creators revisit it as tools, professional conditions, and their own practice change. A useful system should let users define and revise which stages or components AI may influence.

Limit: the study is a small qualitative cohort in a specific national and professional context. It offers longitudinal depth, not population prevalence.

Source: https://arxiv.org/abs/2609.09333

## 7. Evidence: higher output performance can coexist with a worse creative experience

Mei et al. (2025), *If ChatGPT can do it, where is my creativity? Generative AI boosts performance but diminishes experience in creative writing*, preregistered a study with 266 UK university students; 225 remained after attention-check exclusions.

Participants completed a timed creative task, either with or without ChatGPT. The AI condition generally improved measured task performance, particularly flexibility of ideas, writing clarity, and time efficiency. However, in several participant groups, using ChatGPT also reduced perceived effort and difficulty while reducing the perceived value and enjoyment of the creative task. These experience changes were not uniform: native English speakers already experienced with ChatGPT showed much smaller changes.

The study's AI-use condition also included heterogeneous interaction styles: some participants relied almost entirely on AI, others modified AI output, and a smaller group engaged in active feedback loops. The authors' additional analysis found different performance levels across those interaction categories, but those comparisons were not the primary randomized assignment and should not be interpreted as a clean causal ranking of interaction styles.

Interpretation:
- Better immediate artifact performance does not guarantee a better creative experience.
- Reduced effort can be a benefit for accessibility, fatigue, or unwanted mechanical work.
- Reduced effort can be a cost when it removes the intellectual challenge the creator values.
- The right target depends on the creator's goal: production, exploration, learning, expression, or enjoyment.

A creative system should let users choose whether they want completion assistance, coaching, challenge, or skill-building. It should not assume that minimizing effort is always desirable.

Source: https://doi.org/10.1016/j.chbah.2025.100140

## 8. Evidence: agency depends on control, ownership, autonomy, and self-efficacy

A two-study think-aloud project on image generation and creative writing (N=6 and N=7) describes four dimensions of creative agency:
1. Creative self-efficacy.
2. Control over creative action.
3. Autonomy in the process.
4. Ownership of the resulting artifact.

Participants used progressive refinement, selective appropriation, and counter-inspiration to recover agency when AI outputs diverged from their intentions.

Interpretation: agency is not simply “human has final approval.” A creator can retain a formal veto while losing meaningful control over the direction, standards, and development of the work.

Source: https://doi.org/10.1080/10400419.2025.2587803

## 8A. Collective diversity: individual gains can create a population-level cost

Doshi and Hauser (2024), *Generative AI enhances individual creativity but reduces the collective diversity of novel content*, conducted an online short-story experiment. Access to AI ideas increased average story novelty and usefulness, with especially large benefits for less-creative participants. However, AI-assisted stories were more similar to each other than human-only stories. The multi-idea condition let participants branch from several AI starting points, which improved the individual output but did not remove the collective-similarity concern.

Moon, Green, and Kushlev (2025), *Homogenizing effect of large language models (LLMs) on creative diversity*, report three preregistered studies analyzing 2,200 college-admissions essays. Each additional human-written essay contributed more new ideas to the pool than each additional GPT-4 essay. The diversity gap widened as more essays were considered and remained despite prompt and parameter modifications.

A 2026 systematic review and three-level meta-analysis by Zheng et al. reports a small but statistically significant homogenization effect across 19 studies and 61 effect sizes. The effect was task-sensitive, stronger in semantically constrained ideation than in minimally constrained divergent-thinking tasks. The authors also suggest possible persistence beyond individual co-creative episodes; this should be interpreted in light of the underlying study heterogeneity.

These findings do not mean every AI-assisted work is generic. They identify a scale problem: the same model suggestions can improve one person's result while nudging many creators toward overlapping conceptual neighborhoods.

**Design implication:** evaluate both individual creativity and collective diversity. Offer genuinely different conceptual starting points, encourage creators to contribute independent ideas before seeing AI suggestions, preserve human-specific references and experiences, and avoid using one model's default aesthetic as the implicit standard for an entire project or community.

Sources:
- Doshi & Hauser (2024): https://doi.org/10.1126/sciadv.adn5290
- Moon, Green & Kushlev (2025): https://doi.org/10.1016/j.chbah.2025.100207
- Zheng et al. (2026), systematic review and meta-analysis: https://doi.org/10.1080/0144929X.2026.2726451

## 8B. Co-creation is not the same as editing AI output

McGuire, De Cremer, and Van de Cruys (2024), *Establishing the importance of co-creation and self-efficacy in creative collaboration with artificial intelligence*, report two experiments in poetry writing. In the first, participants who wrote independently were more creative than those who received an AI-generated poem and used sophisticated editing tools on it. In the second, the creativity deficit dissipated when participants co-created with AI rather than merely editing its output. The authors identify creative self-efficacy as an important mechanism.

This reinforces a critical process distinction:
- **Editor of AI output:** the human is positioned downstream of an already-formed artifact.
- **Co-creator:** the human's own ideas and decisions help shape the artifact while it is still becoming.

The result is domain- and interface-specific, but it supports designing interactions that invite human contribution before and during generation, not only after it.

Source: https://doi.org/10.1038/s41598-024-69423-2

Luan et al. (2025), *Augmented Learning for Joint Creativity in Human-AI Co-Creation*, report three studies. They find that repeated collaboration does not automatically produce augmented learning or greater joint creativity. Their analysis identifies declining idea co-development—feedback exchange and iterative refinement—as a reason for this failure. Explicit instruction and guidance in idea co-development improved joint creativity over time in their third study.

Interpretation: repeated exposure to AI is not the same as learning to collaborate creatively. A user can become more practiced at accepting outputs without becoming better at developing ideas. The workflow needs substantive back-and-forth: the human contributes, AI responds, the human interprets and transforms, and the next AI contribution incorporates that transformation.

Source: https://doi.org/10.5465/AMPROC.2025.227bp

## 9. A process architecture: adaptive creative collaboration

The following is a proposed design synthesis, not a validated universal algorithm.

### State 1 — Discover

The creator states purpose, audience, desired effect, constraints, and personal priorities.

AI role: ask clarifying questions, expose assumptions, identify missing context.

Human retains: purpose, values, problem definition, non-negotiables.

### State 2 — Explore

AI and human generate genuinely different conceptual directions.

AI role: brainstorm, reframe, combine distant concepts, offer counter-inspiration.

Human retains: interpretation, selection, rejection, and the right to pursue an unusual idea.

### State 3 — Develop

The creator selects a direction and asks AI to deepen it.

AI role: elaborate, structure, test coherence, identify implementation paths.

Human retains: concept ownership, aesthetic and narrative judgment, meaning, and direction.

### State 4 — Prototype

Create low- or medium-fidelity artifacts before committing to a polished result.

AI role: render variants, draft scenes, prototype interactions, test compositions.

Human retains: comparison across branches and control over when to commit.

### State 5 — Critique

Assess the work against the brief and the creator's own standards.

AI role: identify weaknesses, clichés, contradictions, missing perspectives, technical problems, and possible counter-directions.

Human retains: final interpretation of what counts as a flaw and what should remain intentionally unconventional.

### State 6 — Refine

Improve execution without erasing the work's identity.

AI role: localized editing, technical cleanup, consistency checks, controlled variations.

Human retains: voice, texture, ambiguity, emotional intent, and approval of meaningful changes.

### State 7 — Reflect and learn

Review what changed, why, and what the creator learned.

AI role: summarize process decisions, identify reusable techniques, offer optional practice.

Human retains: judgment about personal growth, authorship, and future creative boundaries.

The process should be recursive. A critique may send the creator back to exploration; a prototype may expose a new constraint; refinement may reveal that the concept itself needs revision.

## 10. Operational rules for a creative AI interface

| Rule | Interface behavior | Why it matters |
|---|---|---|
| Make mode explicit | Show whether AI is exploring, deepening, critiquing, or refining | Predictability supports trust and control |
| Preserve branches | Keep alternatives and prior states accessible | Prevents one output from anchoring the whole project |
| Delay high fidelity | Offer rough concepts before polished artifacts | Reduces early aesthetic closure |
| Protect human zones | Let creators mark components or decisions AI must not alter | Supports agency partitioning |
| Make edits local | Show exactly what changed and why | Protects voice and reversibility |
| Support counter-inspiration | Offer deliberate alternatives to the current direction | Helps escape fixation |
| Allow effort selection | Offer coach, collaborator, editor, and producer modes | Effort reduction is not always the user's goal |
| Keep contribution traceable | Record human and AI roles in each stage | Clarifies authorship and supports reflection |
| Enable process review | Preserve drafts, prompts, branches, and decisions | Makes learning and evaluation possible |
| Reopen decisions | Let users revisit brief and concept after refinement | Prevents premature closure |

## 11. Practical protocol for creators

A high-agency session can follow this pattern:

1. **Human brief:** Write the purpose, intended effect, audience, constraints, and personal priorities before asking for a draft.
2. **AI interrogation:** Ask the system to identify assumptions and ask useful questions.
3. **Independent human thinking:** Spend time generating at least some ideas without seeing AI suggestions, when learning or originality is important.
4. **AI exploration:** Request several conceptually distinct directions, not paraphrases of one idea.
5. **Human selection:** Select, reject, or combine ideas and explain the criteria.
6. **AI deepening:** Ask the AI to develop the selected concept, keeping the original direction visible.
7. **Prototype branches:** Create a small number of alternatives with meaningful differences.
8. **Human critique:** Identify what feels generic, false, emotionally wrong, or unlike the intended work.
9. **AI counter-inspiration:** Ask for alternatives that challenge the current direction.
10. **Human-led refinement:** Accept only localized changes that improve the work without erasing its identity.
11. **Final verification:** Check facts, consistency, rights, accessibility, and audience fit.
12. **Reflection:** Record what the creator learned and which skills they want to practice without AI.

This protocol is not meant to maximize the number of steps. For a simple task, several can be collapsed. For learning, high-stakes professional work, or a personally meaningful project, preserving the distinctions can be valuable.

## 12. Research gaps and next experiments

### A. Adaptive strategy experiment

Compare:
- Exploration-first.
- Deepening-first.
- Creator-selected mode.
- AI-adaptive mode with transparent state changes.
- Free-form chat baseline.

Measure novelty, usefulness, trust calibration, idea adoption, semantic diversity, fixation, ownership, and final quality. Repeat across visual art, writing, product design, and music composition.

### B. Early aesthetic closure experiment

Randomize when participants see polished outputs:
- Before concept selection.
- After selecting among text/rough sketches.
- After independent human concept development.

Measure changes in concept diversity, client preference anchoring, willingness to revise, and distance from original brief.

### C. Agency-boundary longitudinal study

Allow creators to define human-only and AI-assisted zones. Track how boundaries change over weeks or months, including whether the system respects those boundaries and whether creators revise them willingly.

### D. Skill and enjoyment study

Compare:
- AI completion.
- AI collaboration.
- AI coaching.
- AI critique.
- Human-only practice.
- Alternating AI and unaided practice.

Measure immediate quality, delayed unaided skill, creative confidence, enjoyment, cognitive effort, and transfer to new tasks.

### E. Process-history experiment

Compare interfaces that preserve:
- Only the final output.
- Final output plus prompt history.
- Full branches, revisions, and contribution roles.

Measure agency, ability to explain decisions, ownership, reproducibility, and perceived cognitive burden.

### F. Cross-cultural and expertise replication

Replicate the same process manipulations with novices and experts, multiple languages, professional and amateur creators, and different cultural contexts. Avoid assuming that one group's preferences for predictability, novelty, effort, or authorship generalize to all.

## 13. Synthesis: what a genuinely useful creative AI should optimize

A creative AI should not maximize generation volume, acceptance rate, time saved, or user approval in isolation.

It should help creators:
- See possibilities they would not otherwise see.
- Develop chosen ideas with depth and craft.
- Understand why an alternative may or may not work.
- Preserve their own standards and distinctive voice.
- Move between exploration and convergence deliberately.
- Retain meaningful control over creative decisions.
- Learn techniques and improve unaided capability when that is a goal.
- Choose when effort should be reduced and when challenge should be preserved.
- Maintain a transparent record of how the work was made.

The design target is **adaptive creative amplification**: broaden the search space when needed, deepen a selected direction when useful, and keep the creator's agency, learning, and intent intact throughout.

## Cross-references

- [[15 - The Human-AI Creative Process]]
- [[07 - Human Preferences for AI Creativity]]
- [[08 - Human Preferences by Creative Domain]]
- [[09 - Provenance, Skill Formation, and Creative Labor]]
- [[10 - Human-Directed Creative AI Experimental Program]]

## Sources

- Komura & Yamada (2026), *Deepening ideas vs. exploring new ones*: https://doi.org/10.1371/journal.pone.0340449
- Wen et al. (2025 preprint), *Exploration vs. Fixation*: https://arxiv.org/abs/2512.18388
- Huang et al. (2026), *Human–GenAI collaboration across creative phases*: https://doi.org/10.1016/j.ijinfomgt.2025.102986
- Retkowsky et al. (2026), *Harnessing a “Spirited Technology”*: https://doi.org/10.5465/amd.2024.0280
- Meng et al. (2026 preprint), *Where Does the Human End?*: https://arxiv.org/abs/2609.09333
- Mei et al. (2025), *If ChatGPT can do it, where is my creativity?*: https://doi.org/10.1016/j.chbah.2025.100140
- *Agency in Human-AI Collaboration for Image Generation and Creative Writing* (2025): https://doi.org/10.1080/10400419.2025.2587803
- Tu et al. (2026), *Negotiated Augmentation*: https://doi.org/10.3390/ai7120529

## Evidence limitations

- The studies use different tasks, tools, populations, and definitions of creativity; direct numerical comparison is inappropriate.
- The PLOS One strategy study measures trust and idea adoption in a single café-sales brainstorming task, not expert-rated originality or long-term creative value.
- The HAIExplore work is a preprint and a specific image co-creation interface evaluation.
- Ethnographic and longitudinal interviews reveal mechanisms and lived experience but do not estimate prevalence.
- The creative-writing study is a short timed task with UK university students, not a longitudinal measure of artistic development.
- Agency studies with small think-aloud samples are exploratory.
- No new human-subject experiment or live multi-model benchmark was conducted for this note.
