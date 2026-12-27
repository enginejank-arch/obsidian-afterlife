---
title: Human-Directed Creative AI — Experimental Program and Preregistered Protocol
date: 2026-12-26
type: research-protocol
status: proposed-not-executed
tags:
  - ai-research
  - human-ai-co-creation
  - experimental-design
  - preregistration
  - creative-agency
  - skill-transfer
  - provenance
  - diversity
---

# Human-Directed Creative AI — Experimental Program and Preregistered Protocol

## Status and purpose

This is a research protocol derived from the existing evidence archive. It is **proposed, not executed**. No participants have been recruited, no model calls have been run, and no human-subjects approval has been obtained. The document specifies a program that could be implemented by a research team with ethics review, participant recruitment, a fixed model environment, and preregistration.

The central question:

> Which forms of human-AI creative collaboration improve creative quality and human experience while preserving agency, authorship, diversity, trust, and unaided capability?

The program rejects a single composite "AI creativity score." It treats quality, enjoyment, agency, authenticity, diversity, skill transfer, and economic outcomes as separate dependent variables.

## 1. Evidence motivating the design

### Human-led interaction can preserve ownership and diversity

Maier, Schneider, and Feuerriegel's CHI 2026 paper reports a randomized experiment (N=486) comparing two reflective human-led modes—AI suggestions and AI questions—with a model-led rewriting mode. Model-led interaction improved idea quality but reduced idea diversity and perceived ownership. Reflective human-led modes improved quality while preserving diversity and ownership. The authors report an independent validation in a different context (N=640).

Sources:
- https://hcirxiv.org/2026.chi.900/
- https://mcml.ai/publications/msf26/
- DOI: https://doi.org/10.1145/3772318.3791185

### Human planning can influence downstream AI generations

Li et al. (2026 preprint), *What Is the Role for Humans in Creative Writing?*, used a transmission-chain design with 333 participants and 427 stories, comparing human, AI, and hybrid Plan/Write/Review/Revise chains. The reported result is that human planning produced a favorable balance of AI-level creativity, diversity, and enjoyment, with diversity persisting through later AI stages.

Source: https://arxiv.org/abs/2610.37916

This is a preprint. Treat the result as promising and independently replicable, not settled.

### Incentives can change whether AI homogenizes output

Jo and Raghavan (2026) report a preregistered randomized experiment in interactive creative writing. Rewarding originality relative to peers, rather than quality alone, produced more collectively diverse writing. Participants did not need to abandon AI; they used suggestions more selectively and relied more on brainstorming, proofreading, and targeted edits.

Source: https://arxiv.org/abs/2604.03529

### Creative benefits vary with baseline capability

Zhu and Zou (2026), *Generative AI adoption in human creative tasks: Experimental evidence*, report a preregistered lab experiment with 302 university students completing ideas for creative pictures. Access to ChatGPT improved measured creative performance, with an inverted-U treatment pattern by baseline creative potential. The authors report no evidence of complementarity when comparing human-AI teams with ChatGPT alone.

Source: https://www.sciencedirect.com/science/article/pii/S0167268126000028
DOI: https://doi.org/10.1016/j.jebo.2026.107414

The result cautions against assuming AI benefits are largest for the most creative users or that a human-AI combination automatically outperforms the model alone.

### Metacognitive scaffolding can improve performance and short-lag transfer

Kewenig et al. (October 2026 preprint) report a randomized between-subjects AI-assisted writing experiment with 297 workers and 594 essays. Goal-specification and task-decomposition scaffolds improved writing quality; gains persisted in short-lag transfer after scaffolds were removed, with evidence of improved topic recall three days later. Participants nevertheless rated the AI as less helpful and the task as more cognitively demanding.

Source:
- https://www.microsoft.com/en-us/research/publication/metacognitive-scaffolds-create-productive-friction-for-ai-assisted-knowledge-work/
- https://arxiv.org/abs/2610.30945

This supports measuring objective performance and subjective ease separately.

### Moderate AI involvement may maximize perceived creativity

Wang, Chen, and Yang (2026), *The impact of human-AI co-creation on perceived creativity in generative AI art*, report two between-subject experiments (N=600). Human-AI co-creation received higher perceived-creativity ratings than AI-only generation; a moderate-involvement workflow outperformed low- and high-involvement workflows on perceived creativity and psychological states in the tested tasks.

Source:
- https://www.frontiersin.org/journals/psychology/articles/10.3389/fpsyg.2026.1986050/full
- https://doi.org/10.3389/fpsyg.2026.1986050

This is perceived creativity in a specific digital-art paradigm, not a universal optimum for all creative domains.

## 2. Research questions

**RQ1 — Interaction design:** Does human-led questioning, human-led suggestion, coaching, or model-led drafting produce different combinations of quality, diversity, ownership, and agency?

**RQ2 — Human contribution:** Which human role—planning, writing, reviewing, revising, curating, or final selection—has the greatest effect on the final work and the creator's experience?

**RQ3 — Skill transfer:** Which collaboration modes improve unaided performance after AI access is removed, both immediately and after delay?

**RQ4 — Audience provenance:** How do audiences respond to role-specific disclosure compared with binary AI labels, when the artifact itself is held constant?

**RQ5 — Diversity:** Do originality incentives, alternative-generation interfaces, and cross-model variation reduce population-level homogenization?

**RQ6 — Heterogeneity:** How do effects vary with baseline creative skill, metacognition, AI familiarity, domain expertise, age band, disability/access needs, and creative intent?

**RQ7 — Context:** Does the same work receive different judgments when framed as private play, public community contribution, commissioned work, or commercial content?

**RQ8 — Trade-offs:** Are there reliable Pareto improvements, or do quality, speed, agency, authenticity, and skill retention conflict?

## 3. Program architecture

Use a staged program rather than one enormous factorial experiment. A single design crossing every factor would be expensive, hard to interpret, and underpowered for interactions.

### Study A — Collaboration-mode randomized controlled trial

Purpose: estimate causal effects of interaction design on creator outcomes.

Primary creative task: short-form narrative or concept development, with matched task prompts and a fixed time budget.

Arms:
1. **Human-only control:** no generative AI; equivalent time and access to ordinary drafting materials.
2. **AI as questioner:** AI asks structured questions, elicits goals, and challenges assumptions; it does not draft the final work.
3. **AI as brainstorm partner:** AI provides diverse candidate directions; the participant selects and transforms.
4. **AI as coach:** AI provides hints, decomposition, critique, and metacognitive prompts; direct completion is discouraged by the experimental protocol.
5. **AI as editor:** participant authors a draft; AI offers targeted edits and critiques, with changes requiring explicit acceptance.
6. **AI as model-led drafter:** AI creates a full draft or rewrite; participant may accept or revise.
7. **AI as high-autonomy collaborator:** AI plans and drafts proactively within a declared brief; participant retains veto and final approval.

The seventh arm should only be included if it can be meaningfully distinguished from model-led drafting in the deployed interface. Otherwise collapse it into arm 6 and document the operational distinction.

Randomization: individual-level, stratified by baseline creative skill, AI familiarity, and domain familiarity. Block randomization should be generated and held by a statistician or independent study system.

Primary outcomes:
- Blinded expert-rated creative quality.
- Participant-reported creative agency.
- Participant-reported psychological ownership.

Secondary outcomes:
- Originality, usefulness, coherence, emotional impact, and craft.
- Individual and group-level semantic diversity.
- Creative flow, enjoyment, frustration, and cognitive effort.
- Time to completion and number of revisions.
- AI suggestion acceptance, rejection, transformation, and verbatim adoption.
- Attribution beliefs and perceived contribution.

### Study B — Human-role transmission-chain experiment

Purpose: identify where human participation most changes a multi-stage creative pipeline.

Use a Plan → Write → Review → Revise chain. Randomize the human role:
- Human planner, AI writer/reviewer/reviser.
- AI planner, human writer, AI reviewer/reviser.
- AI planner/writer, human reviewer, AI reviser.
- AI planner/writer/reviewer, human reviser.
- All-human chain.
- All-AI chain.

Keep the model, prompts, time budget, and output format constant. Preserve the complete intermediate artifacts and prompts.

Primary outcomes:
- Final artifact quality.
- Within-condition and between-condition diversity.
- Human ownership and agency.
- Human contribution traceability.

This design tests whether human participation at one stage has a persistent downstream effect, rather than assuming all human-in-the-loop placements are equivalent.

### Study C — Provenance and audience evaluation experiment

Purpose: isolate the effects of disclosure and human contribution.

Create matched artifacts from Study A, with independent quality ratings collected before audience assignment. Randomize audience participants to one of the following provenance descriptions:
1. Human-created without AI.
2. Human-created with AI used for brainstorming.
3. Human-created with AI used for editing.
4. Human-AI co-created with substantial human planning and revision.
5. AI-generated from a human brief, lightly edited by a person.
6. AI-generated with minimal human direction.

Where feasible, use the exact same artifact under different randomized provenance descriptions to estimate attribution effects. Do not deceive participants without explicit ethics approval, a clear debrief, and a justification that the deception is necessary. A transparent alternative is to use controlled fictional examples and disclose the experimental manipulation at consent.

Context randomization:
- Private personal use.
- Public fan/community contribution.
- Paid commission.
- Commercial advertisement or product content.

Primary outcomes:
- Perceived quality.
- Authenticity and human intention.
- Trust and disclosure comprehension.
- Willingness to read/listen/watch/use.
- Sharing, recommendation, and willingness to pay.
- Perceived fairness to creators.

### Study D — Unaided skill-transfer and retention study

Purpose: distinguish assisted task performance from learning.

Randomize participants to:
- Direct AI completion.
- AI brainstorming with participant-authored final output.
- Socratic coaching and hints.
- AI critique of participant-authored work.
- Human-only practice.

Measure:
- Baseline unaided creative performance.
- Assisted task performance.
- Immediate unaided transfer to a novel task.
- Delayed unaided performance at 1 week and 4 weeks.
- Retention of domain-specific craft knowledge.
- Confidence calibration and ability to identify weak outputs.

The primary endpoint should be delayed unaided performance, not assisted output quality. Include alternate forms of the task to reduce practice effects.

### Study E — Diversity and incentive experiment

Purpose: test whether interface and reward design can counter homogenization.

Randomize:
- Quality-only reward.
- Originality relative to peers.
- Quality plus originality.
- No performance reward.

Cross with:
- One default model.
- Multiple model suggestions.
- Deliberately contrasting perspectives.
- User-generated constraints before AI generation.

Measure:
- Individual quality and originality.
- Population-level semantic diversity.
- Distribution of themes, tropes, structures, and stylistic features.
- Verbatim AI adoption.
- Novel combinations and user-generated deviations.

Do not use embedding distance as the sole diversity measure. Pair computational measures with blinded human coding and semantic-category analysis.

## 4. Sampling and power strategy

Do not select a sample size by intuition or copy another paper's N.

### Recommended staged recruitment

**Stage 0 — Pilot**
- 30–60 participants per task domain to test instructions, time burden, randomization, and measurement reliability.
- Pilot data should not be pooled into confirmatory tests unless the preregistration explicitly permits it and the protocol remains unchanged.

**Stage 1 — Confirmatory collaboration study**
- Target approximately 1,200–1,800 participants across the seven arms for a multi-arm study, subject to simulation-based power analysis.
- If the budget cannot support this, reduce the number of arms rather than running an underpowered seven-arm experiment.
- Prioritize the contrasts: human-only vs AI coach; human-led vs model-led; coach vs direct completion.

**Stage 2 — Audience provenance study**
- Target approximately 1,500–2,400 participants, with artifact and context effects modeled as crossed random effects.
- The final N must be determined by simulation using pilot estimates for variance, clustering, and smallest effect of interest.

**Stage 3 — Skill-transfer study**
- Target approximately 800–1,200 participants with planned delayed follow-up.
- Inflate recruitment for expected attrition and pre-specify missing-data sensitivity analyses.

These are planning ranges, not power-certified sample sizes. A statistician should run simulation-based power calculations before recruitment. Use the smallest effect size of practical interest, not the observed effect from a single favorable study.

### Sampling requirements

Recruit beyond university convenience samples:
- Working and emerging creatives.
- Hobbyists and non-professional creators.
- People with high and low AI familiarity.
- Different age bands, with appropriate safeguards for minors if included.
- Multiple language and cultural contexts.
- Disabled creators and participants using accessible research interfaces.

Stratify and report, but do not make subgroup claims without adequate power. Do not treat demographic categories as causal explanations.

## 5. Measurement framework

### Creator-side outcomes

| Construct | Measurement approach | Caution |
|---|---|---|
| Creative quality | Blinded expert rubric | Rater training and inter-rater reliability |
| Originality | Expert ratings plus semantic analysis | Novelty is not the same as usefulness |
| Usefulness | Domain-specific rubric | Avoid collapsing with originality |
| Diversity | Pairwise human comparison plus computational analysis | Embedding metrics can misrepresent meaning |
| Agency | Validated perceived-control/agency scales plus behavioral control logs | Self-report alone is insufficient |
| Ownership | Psychological ownership and attribution scales | Ownership feelings do not establish legal rights |
| Enjoyment/flow | Validated self-report measures | Separate during-task and retrospective ratings |
| Effort | Self-report plus interaction traces | More effort is not always better |
| Learning | Unaided novel-task transfer and delayed retention | Do not infer learning from assisted scores |
| Trust | Calibration, reliance, and error-detection tasks | Trust is not simply liking |

### Audience-side outcomes

Measure quality, authenticity, perceived intention, fairness, trust, disclosure comprehension, willingness to engage, actual selection, sharing, repeat engagement, and willingness to pay separately.

Where possible, record consequential behavior:
- Which work the participant actually chooses.
- Whether they open or continue a story.
- Whether they replay or share a music sample.
- Whether they choose to pay from a real study endowment.
- Whether they return to a work after a delay.

Self-reported willingness should not substitute for observed behavior.

### Economic outcomes

For field studies with working creatives, measure:
- Time per deliverable.
- Effective hourly earnings.
- Client budgets and rates.
- Revision burden.
- Attribution and licensing.
- New client acquisition.
- Entry-level task access.
- Portfolio development.
- Bargaining power and contract terms.

Do not infer employment effects from a short laboratory task.

## 6. Analysis plan

### Primary estimands

1. Average treatment effect of each collaboration mode versus human-only control.
2. Difference between human-led and model-led collaboration.
3. Difference between coach/scaffold and direct completion.
4. Effect of human role in the transmission chain.
5. Provenance-label effect on audience evaluation holding artifact constant.
6. Effect of originality incentives on group-level diversity.
7. Treatment effect on delayed unaided performance.

### Statistical approach

- Intention-to-treat as the primary analysis.
- Mixed-effects models for participants, artifacts, raters, and task prompts where appropriate.
- Baseline-adjusted models specified before outcome inspection.
- Report standardized and raw effect sizes with confidence intervals.
- Correct for multiple primary comparisons using a preregistered family-wise procedure or false-discovery strategy.
- Report treatment heterogeneity only for prespecified moderators.
- Use sensitivity analyses for attrition, noncompliance, and missing outcomes.
- Distinguish exploratory mediation from confirmatory causal mediation. Post-treatment mediators require stronger assumptions and should not be overinterpreted.
- Publish null and adverse outcomes.

### Behavioral mechanism analysis

Log:
- Number of AI suggestions shown.
- Suggestion acceptance and rejection.
- Verbatim adoption and degree of transformation.
- User edits and deletions.
- User-initiated versus AI-initiated changes.
- Time spent planning, drafting, reviewing, and revising.
- Whether the user can explain why the final choices were made.

These traces can help distinguish active collaboration from passive acceptance, but interaction logs are not direct measures of thought or intention.

## 7. Experimental controls and reproducibility

Freeze and document:
- Model provider, exact model ID, version, and access date.
- System prompt and developer instructions.
- Sampling parameters and output limits.
- Tool access and retrieval settings.
- Safety and moderation configuration.
- UI layout and interaction affordances.
- Prompt templates and task materials.
- Randomization seed and allocation code.
- Rater instructions and rubric versions.

Do not compare one provider's polished consumer app with another provider's raw API and call it a model comparison. Product layer and model layer must be separated.

If a model changes during data collection, either freeze the environment or record the change and treat it as a protocol deviation. Do not silently pool model versions.

## 8. Ethics, rights, and participant protection

- Obtain institutional ethics review before recruiting or collecting identifiable data.
- Use informed consent that describes AI involvement, data retention, and any third-party processing.
- Do not upload participant work to public model endpoints without explicit permission and an approved data-handling plan.
- Do not train models on participant creations unless separately and explicitly consented.
- Provide attribution and compensation terms.
- Avoid collecting unnecessary sensitive personal information.
- Include accessible consent and participation procedures.
- Do not use unauthorized voice, face, or style replicas as stimuli.
- Pay participants fairly and explain any performance incentives.
- Debrief participants if deception or incomplete disclosure was approved.
- Ensure human judges are blind to condition wherever possible.

## 9. Preregistered hypotheses

H1. Reflective human-led modes will improve creative quality relative to human-only control while preserving more ownership and diversity than model-led drafting.

H2. Human planning will have a stronger positive downstream effect on final diversity than human revision alone in a Plan/Write/Review/Revise chain.

H3. Coach-style assistance will improve delayed unaided performance more than direct AI completion.

H4. Metacognitive scaffolding will improve goal specification and task decomposition, and may increase short-lag transfer even if users report greater cognitive effort.

H5. Role-specific provenance descriptions will improve disclosure comprehension relative to binary AI labels.

H6. Agentic AI provenance will reduce perceived human intention and authenticity relative to assistive provenance, with larger effects in expressive than functional contexts.

H7. Originality-relative incentives will increase group-level diversity and reduce verbatim adoption of AI suggestions compared with quality-only incentives.

H8. Moderate AI involvement will produce higher perceived agency and ownership than either minimal or highly agentic involvement in tasks resembling the tested digital-art paradigm.

H9. AI assistance effects will vary nonlinearly with baseline creative skill and metacognitive strategies.

H10. Private-use framing will produce different acceptance patterns from public-community and commercial framing.

H11. The same AI-assisted artifact will receive different evaluations under different provenance labels, demonstrating an attribution effect independent of artifact quality.

H12. Behavioral control and revision opportunities will mediate the relationship between collaboration mode and perceived ownership, subject to the limits of mediation identification.

## 10. Decision rules for system design

The goal is not to select the arm with the highest output quality alone.

A collaboration design should be considered promising when it:
- Improves quality or useful creative capability.
- Does not materially reduce user agency or ownership.
- Does not create a large and persistent decline in population-level diversity.
- Improves or preserves unaided skill where learning is a goal.
- Provides accurate provenance and user control.
- Avoids unauthorized identity imitation.
- Does not conceal economic or labor costs.

Use a Pareto-frontier analysis rather than a single weighted score. Some users may rationally prefer full automation for a low-stakes task; others may prioritize ownership or skill-building. The system should expose those trade-offs rather than impose one universal preference.

## 11. Independent analytical review protocol

The following are review roles, not claims that independent agents have been launched:

1. Experimental psychologist — construct validity and causal identification.
2. HCI researcher — interaction design and user agency.
3. Creativity researcher — originality, usefulness, and divergent thinking.
4. Education researcher — learning and skill transfer.
5. Sociologist — community norms and identity.
6. Cultural researcher — context and cross-cultural validity.
7. Labor economist — compensation, entry pathways, and bargaining power.
8. Accessibility researcher — inclusive methods and verification.
9. Statistician — power, multiplicity, and model specification.
10. Research ethicist — consent, data rights, and participant welfare.
11. Skeptical reviewer — alternative explanations and publication bias.
12. Replication reviewer — exact materials, model version, and independent reproducibility.

Each reviewer should submit:
- Strongest supporting evidence.
- Strongest counter-evidence.
- One plausible confound.
- One measurement failure.
- One falsifiable prediction.
- A confidence rating with rationale.

Adjudication should preserve unresolved disagreement. Do not resolve conflicts by counting votes or averaging confidence scores.

## 12. Expected deliverables if executed

1. Public preregistration and analysis plan.
2. Reusable task materials and prompts.
3. An anonymized interaction-trace schema.
4. Rater rubric and training materials.
5. Power-analysis simulation.
6. Results report with null and adverse findings.
7. Reproducible analysis code.
8. Model/version manifest.
9. Design recommendations tied to measured outcomes.
10. A replication package with privacy-safe data or synthetic examples where raw creative work cannot be shared.

## 13. What this protocol cannot claim

- It does not prove that one interaction mode is best for all people or domains.
- It does not assume that quality, ownership, agency, and enjoyment move together.
- It does not equate perceived creativity with objective originality.
- It does not infer long-term deskilling from short-term transfer tests.
- It does not treat a small preprint or single lab task as universal evidence.
- It does not assume that more human involvement always improves the artifact.
- It does not assume that AI output diversity metrics capture cultural diversity.
- It does not establish legal authorship or copyright from psychological ownership.
- It does not claim any experiment in this protocol has been run.

## Additional research linkage: durable creative capability

The capability-development and delayed-transfer framework is expanded in [[17 - Creative Capability Development, Skill Transfer, and Independence]]. That note separates assisted performance, learning, transfer, unaided retention, and authorship, and proposes a 12–16 week multi-domain experiment with delayed no-AI assessments. Use it when evaluating whether the human becomes more capable, not merely whether the AI-assisted artifact improves.

## Sources

- Maier, Schneider & Feuerriegel (2026), CHI, human-led vs model-led co-creation: https://hcirxiv.org/2026.chi.900/
- Li et al. (2026 preprint), human roles in creative-writing transmission chains: https://arxiv.org/abs/2610.37916
- Jo & Raghavan (2026), incentives and human-AI co-creation: https://arxiv.org/abs/2604.03529
- Zhu & Zou (2026), preregistered lab experiment on creative-picture ideation: https://www.sciencedirect.com/science/article/pii/S0167268126000028
- Kewenig et al. (2026 preprint), metacognitive scaffolds for AI-assisted writing: https://arxiv.org/abs/2610.30945
- Wang, Chen & Yang (2026), human-AI co-creation and perceived creativity in AI art: https://doi.org/10.3389/fpsyg.2026.1986050
- Sun et al. (2025), workplace field experiment: https://pubmed.ncbi.nlm.nih.gov/40522832/
- Jo & Raghavan (2026), incentives preprint: https://arxiv.org/abs/2604.03529
- Kumar et al. (2025), creativity and unassisted transfer experiments: https://hcirxiv.org/2025.chi.1103/

---
