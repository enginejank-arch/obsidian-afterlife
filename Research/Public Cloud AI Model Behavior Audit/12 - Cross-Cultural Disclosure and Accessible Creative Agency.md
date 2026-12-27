---
title: Cross-Cultural Disclosure and Accessible Creative Agency
date: 2026-12-26
type: research-synthesis
status: public-evidence-review
tags:
  - ai-research
  - cross-cultural
  - accessibility
  - creative-agency
  - disclosure
  - media-literacy
---

# Cross-Cultural Disclosure and Accessible Creative Agency

## Executive synthesis

This tranche adds two constraints to the human-directed creative AI model:

1. **Disclosure is not culturally or psychologically uniform.** A large five-country experiment found that disclosure formats changed perceived accuracy and uncertainty, but did not reliably improve people's ability to distinguish true from false videos or increase engagement. Country-level differences exceeded the intervention effects in that study.
2. **Accessibility can be a form of creative agency, not merely accommodation.** ADCanvas, a 2026 CHI system study with 12 blind and low-vision creators, demonstrates how conversational AI can support end-to-end authoring while creators retain curatorial control through verification and editing.

The implication is that one universal disclosure label or one standard interaction mode is unlikely to serve every audience and creator.

## 1. Cross-national experiment on AI disclosure formats

Shibuya & Amichai-Hamburger (2026), *AI disclosure formats and user responses to AI-generated video: Evidence from a cross-national experiment*, Computers in Human Behavior.

- DOI: https://doi.org/10.1016/j.chb.2026.109113
- 5,435 participants and 43,512 video-level observations.
- Five countries: United States, Japan, Germany, France, and Indonesia.
- Compared pre-exposure message-style warnings with embedded label-style disclosure.
- Message-style warnings reduced perceived accuracy but did not improve differentiation between true and false videos.
- Embedded labels increased midpoint responses, consistent with greater uncertainty or ambivalence, but did not increase observable engagement or improve perceived differentiation between true and false videos.
- Individual characteristics—including AI attitudes, conspiracy beliefs, social-media trust, and personality—were stronger predictors of perceived accuracy than warning format.
- Cross-national differences exceeded the intervention effects.

Sources:
- https://www.sciencedirect.com/science/article/pii/S0747563226002104
- Research group summary: https://shibuyalab.github.io/news/2026/07/16/new-paper-chb/

**Interpretation:** a disclosure label may change confidence without improving epistemic discrimination. Transparency is not equivalent to media literacy, and a warning that makes users more skeptical of everything may fail to help them distinguish synthetic falsehood from authentic evidence.

**Caution:** the five countries are not a representative sample of all cultures. Country-level differences should not be essentialized as fixed national traits. The abstract does not provide enough detail to assert that every disclosure effect is identical across each country or content category.

## 2. Disclosure and cultural heritage representation

Wei, Liu, Wang & Sun (2026), *How AI disclosure influences consumers' purchase intention toward AI-generated Chinese ethnic-minority fashion: the roles of perceived usefulness, perceived authenticity, and algorithm aversion*, Frontiers in Psychology.

- DOI: https://doi.org/10.3389/fpsyg.2026.1905449
- 410 valid responses; participants were randomly assigned to AI-disclosure and no-disclosure conditions.
- Stimuli were six AI-generated fashion illustrations derived from Tujia costume elements.
- AI disclosure significantly reduced ratings of design aesthetics, cultural identity, perceived usefulness, and perceived authenticity in this study.
- Perceived usefulness was the strongest predictor of purchase intention.
- The authors argue that cultural identity and authenticity are important pathways in consumer evaluation.

Source: https://www.frontiersin.org/journals/psychology/articles/10.3389/fpsyg.2026.1905449/full

**Interpretation:** in cultural-heritage design, provenance concerns can be entangled with questions of who has authority to represent a tradition, whether symbols are used appropriately, and whether the artifact carries credible cultural meaning.

**Limitations:** this is one culturally specific product category, using a Tujia-inspired stimulus set and purchase-intention measures. It does not establish how members of the represented community themselves evaluate the outputs, nor whether disclosure effects generalize to other cultural contexts. A culturally responsible follow-up must recruit and compensate members of the represented communities as research partners, not treat them only as consumers.

## 3. Accessibility as authorship and creative control

Li, Liu, Bennett & Kane (2026), *ADCanvas: Accessible and Conversational Audio Description Authoring for Blind and Low Vision Creators*, CHI 2026.

- DOI: https://doi.org/10.1145/3772318.3791158
- System supports nonvisual authoring of audio descriptions through conversational interaction, keyboard-based video control, visual question answering, script generation, and a plain-text screen-reader-accessible editor.
- Qualitative study with 12 blind and low-vision video creators.
- Participants used the AI as an information aide and drafting assistant while maintaining agency through verification and editing.
- Creators described themselves as curators who received information from the model and filtered it for their audiences.
- The paper identifies needs for precise editing controls, accessible ideation, and configurable collaboration rules.

Sources:
- https://hcirxiv.org/2026.chi.874/
- https://research.google/pubs/adcanvas-accessible-and-conversational-audio-description-authoring-for-blind-and-low-vision-creators/
- https://arxiv.org/abs/2602.07266

**Interpretation:** AI can expand access to creative production when it makes previously inaccessible workflows controllable. The key design property is not automated completion alone; it is the user's ability to inspect, correct, select, and author the final work.

**Limitations:** the study is a small qualitative investigation of blind and low-vision video creators, not a population-level estimate. It should not be generalized to all disability groups or all creative workflows.

## 4. Additional evidence on disclosure and engagement

### AI content labeling on social media

A 2026 *Electronic Markets* study examines AI involvement level, content type, and disclosure timing in two Instagram-profile experiments.

- Study 1: N=325; Study 2: N=371.
- Conditions include human-created, AI-enhanced, and AI-generated content; emotional versus rational content; early versus late disclosure.
- Search-indexed abstract reports that AI-generated and AI-enhanced labels reduced affective and behavioral engagement compared with human-created labels, particularly for emotional content.
- Late disclosure improved affective engagement for AI-enhanced content but not for fully AI-generated content.

Source: https://link.springer.com/article/10.1007/s12525-026-00883-2

**Evidence status:** publisher page was inaccessible in the retrieval session; details are based on the indexed abstract. Treat the timing result as provisional until full methods and outcome definitions are checked.

### Consumer preference for human-generated artwork

A 2025 study reports one field study and three lab experiments finding a preference for human-generated artwork, mediated by empathy and identification with the creator. It reports that perceived similarity to AI and framing AI developers as in-group members can mitigate the preference gap.

Source: https://onlinelibrary.wiley.com/doi/10.1002/cb.70063

This offers a social-identification mechanism, but the specific interventions do not resolve issues of consent, compensation, or cultural legitimacy.

## 5. Revised model of cross-cultural and accessibility effects

The effect of an AI system is conditional on at least four interacting layers:

1. **User capabilities and access needs:** sensory, motor, cognitive, language, and communication access.
2. **Cultural and community context:** authorship norms, cultural ownership, language, media trust, and local creative economies.
3. **Interface design:** disclosure format, user control, editing precision, interaction timing, and verification support.
4. **Task and artifact context:** expressive versus utilitarian use, public versus private context, cultural representation, and the stakes of error.

The same feature can be enabling in one context and disempowering in another. A conversational interface can open a creative workflow for a blind creator while a poorly designed conversational workflow can still be imprecise or overly agentic. A warning label can improve awareness while failing to improve truth discrimination.

## 6. Design requirements

### Disclosure design
- Distinguish AI-generated, AI-assisted, AI-edited, and human-directed co-creation.
- Do not imply that disclosure itself guarantees reliability or authenticity.
- Evaluate whether a disclosure improves users' ability to make correct distinctions, not only whether it increases awareness or skepticism.
- Test labels in the relevant country, language, platform, and content domain.
- Preserve legally and ethically required transparency; do not optimize for engagement by hiding AI involvement.

### Accessible creative systems
- Support keyboard-only, screen-reader, voice, switch, and alternative input workflows where appropriate.
- Provide precise local editing rather than forcing whole-output regeneration.
- Expose source descriptions, uncertainty, and alternatives in accessible formats.
- Let creators verify and curate generated information before publication.
- Allow users to configure how proactive the AI should be.
- Evaluate end-to-end authorship and control, not just task completion time.

### Cultural representation
- Involve communities whose cultural material is represented in stimulus design and evaluation.
- Distinguish aesthetic appeal from cultural legitimacy and contextual accuracy.
- Record provenance of cultural references and permissions where relevant.
- Avoid assuming that consumer purchase intention is a proxy for community consent.
- Include community-defined failure criteria, not only researcher-defined quality scales.

## 7. Revised hypotheses

1. Disclosure formats can increase uncertainty without improving true/false discrimination.
2. Effects of disclosure format will be smaller than individual differences and local media-trust conditions in some cross-national settings.
3. Role-specific provenance will improve contribution comprehension more reliably than generic warnings, but its effect on engagement will vary by content type.
4. AI disclosure will have stronger consequences where cultural authenticity and representational authority are central to the task.
5. Accessible, precise editing and verification controls will increase perceived agency and independent authorship for creators who face barriers in conventional interfaces.
6. Conversational AI will be most enabling when creators can inspect and edit outputs at a fine-grained level.
7. Accessibility effects will vary by sensory, motor, cognitive, language, and communication needs; no single disability-inclusive interface should be assumed to work for all.
8. Community partnership and cultural-provenance controls will improve perceived legitimacy more than aesthetic quality optimization alone in culturally sensitive tasks.

## 8. Evidence confidence

- **Moderate confidence:** disclosure format can affect perceived accuracy, uncertainty, and engagement, but effects vary with the outcome and context.
- **Moderate confidence:** cross-national variation is material and can exceed the average effect of a particular warning format in a multi-country experiment.
- **Low-to-moderate confidence:** culturally specific disclosure effects generalize beyond the studied product and community.
- **Moderate confidence:** accessible multimodal authoring can support agency for blind and low-vision creators in the tested workflow.
- **Low confidence:** current small-sample accessibility findings generalize to other disability groups and creative domains.

## Sources

- Shibuya & Amichai-Hamburger (2026), cross-national disclosure-format experiment, N=5,435: https://doi.org/10.1016/j.chb.2026.109113
- Wei et al. (2026), Tujia-inspired fashion and AI disclosure, N=410: https://doi.org/10.3389/fpsyg.2026.1905449
- Li et al. (2026), ADCanvas, CHI 2026, 12 blind and low-vision creators: https://doi.org/10.1145/3772318.3791158
- *AI content labeling and user engagement on social media* (2026), two Instagram experiments: https://doi.org/10.1007/s12525-026-00883-2
- *Consumers' Preference for Human-Generated Versus AI-Generated Artwork* (2025), field study and three lab experiments: https://doi.org/10.1002/cb.70063

---
