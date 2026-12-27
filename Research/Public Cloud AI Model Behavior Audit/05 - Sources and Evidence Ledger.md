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


## 9. Human preferences for AI creativity — focused evidence register

### Audience attitudes and public culture
- Creative Australia, 2025 National Arts Participation Survey, public attitudes toward AI and creativity: https://www.stateofculture.gov.au/spotlight/public-perceptions-towards-ai-and-creativity
- European Commission, Special Eurobarometer 562 (2025): https://europa.eu/eurobarometer/surveys/detail/3364
- Culture Action Europe, State of Culture Report (2026), discussion of AI-generated culture, authenticity, and audience preference: https://cultureactioneurope.org/wp-content/uploads/2026/10/State-of-Culture-Report_2026_Culture-Action-Europe.pdf
- Luminate 2026 audience-attitude results, secondary report: https://www.musicbusinessworldwide.com/us-consumers-are-more-wary-than-willing-to-engage-with-ai-in-entertainment-content-luminate-study-finds/

### Disclosure, authenticity, and attribution
- Raj, Berg & Seamans (2026), 16 preregistered experiments, N=27,491, *Journal of Experimental Psychology: General*: https://pubmed.ncbi.nlm.nih.gov/41505277/ ; DOI https://doi.org/10.1037/xge0001889
- Raj, Berg & Seamans (2023), *Art-ificial Intelligence: The Effect of AI Disclosure on Evaluations of Creative Content*: https://arxiv.org/abs/2303.06217
- Horton, White & Iyengar (2025), *Scientific Reports*, “Bias against AI art can enhance perceptions of human creativity”: https://www.nature.com/articles/s41598-025-02162-6
- Chen, Zhu & Zheng (2026 preprint), “Beauty Is Human: When People Love AI-Generated Art, They Think a Human Made It”: https://arxiv.org/abs/2610.38113

### Music and medium-specific effects
- Edelblum & Poe (2026), *Psychology & Marketing*, “Liking Without Endorsing: Consumer Dilemmas in Responses to AI-Generated Music”: https://onlinelibrary.wiley.com/doi/10.1002/mar.70170

### Creator experience, consent, rights, and agency
- Adobe Labs (June 2026), survey of nearly 2,000 creatives: https://www.adobe.com/ai/research/202606/how-creatives-are-thinking-about-ai.html
- Adobe Creators’ Toolkit Report 2026, survey of 16,000+ social-first creators in eight countries: https://news.adobe.com/news/2026/06/creators-toolkit-report-2026
- Australian Society of Authors, 2025 authors/illustrators survey: https://www.asauthors.org.au/news/2025-survey-results-ai-creators-want-consent-compensation-and-credit/
- Rafner et al. (2025), two small think-aloud studies (n=6 and n=7), creative agency in image generation and writing: https://www.tandfonline.com/doi/full/10.1080/10400419.2025.2587803
- Sun, Fernandez Cruz & Kim (2025), interviews with 18 creative professionals: https://stars.library.ucf.edu/hmc/vol11/iss1/8/
- South Korean webtoon consumer-resistance study (2026), survey of 500+ users: https://journals.sagepub.com/doi/10.1177/21582440261504086

### Commercial versus noncommercial content
- Lee et al. (2026), *Journal of Consumer Behaviour*, survey of 281 U.S. adults, same image framed as commercial advertisement or noncommercial artwork: https://onlinelibrary.wiley.com/doi/10.1002/cb.70145
- DOI: https://doi.org/10.1002/cb.70145

### Cultural diversity and homogenization
- 2026 systematic review and three-level meta-analysis (19 studies, 61 effect sizes): https://www.tandfonline.com/doi/full/10.1080/0144929X.2026.2726451

### Human/AI collaboration design
- 2026 human/GenAI collaboration study: https://pmc.ncbi.nlm.nih.gov/articles/PMC13749458/

### Evidence interpretation rules
- Large preregistered experiments should carry more weight for causal disclosure effects than unsystematic user comments.
- Advocacy-group creator surveys are evidence about the surveyed constituency, not the entire population.
- Corporate-sponsored creator surveys are informative but should be interpreted with sponsor and sample definitions visible.
- Small qualitative HCI studies reveal mechanisms and design failure modes, not population prevalence.
- Preprints are provisional; label them explicitly.
- Stated preference, actual consumption, repeat engagement, sharing, willingness to pay, and creator welfare are separate outcomes.
- Avoid a universal “public likes/dislikes AI art” claim. Segment by medium, task, commercial intent, audience, creator status, provenance, and degree of human agency.


## 10. Human preferences by creative domain — December 2026 expansion

### Games and interactive narrative
- Hsu et al. (2026), player attitudes toward eight AI applications in digital games; 310 questionnaires, 1,856 open-ended responses: https://arxiv.org/abs/2604.27812
- Contextualized generative AI in games, within-subject 2×2 study, n=72: https://www.sciencedirect.com/science/article/pii/S1875952126001163
- Dratzidis, Zargham & Malaka (2026), NPC autonomy and player-NPC collaboration, n=16: https://www.researchgate.net/publication/394848395_Follow_My_Lead_Role_of_AI-Based_NPC_Autonomy_in_Player-NPC_Collaboration
- Luminate U.S. audience attitudes toward AI-assisted entertainment (2026): https://luminatedata.com/blog/how-u-s-audiences-feel-about-gen-ai-in-entertainment-content

### Fanfiction and participatory communities
- Mokryna et al. (2025/2026), 157 active fanfiction readers and writers: https://doi.org/10.1080/10447318.2025.2531272
- Wohn et al. (2025), fan attitudes toward AI-generated fan art and music covers, n=200: https://doi.org/10.1145/3706370.3727855
- Gupta, Antoniak & Walsh (2026), AI Fiction in the Wild, analysis of 500,000+ anonymized conversations: https://arxiv.org/abs/2606.22748

### Film, television, and animation
- YouGov U.S. survey on AI and filmmaking, n=1,106 (October 2025): https://d3nkl3psvxxpe9.cloudfront.net/documents/AI_and_Filmmaking_poll_results.pdf
- British Council/Censuswide UK survey, ages 16–24, n=2,001 (September 2026): https://www.britishcouncil.org/about/press/nearly-half-gen-z-less-likely-watch-film-tv-significant-ai-involvement
- Luminate, U.S. consumer comfort with AI actors and screenplays (April 2026): https://luminatedata.com/blog/u-s-consumers-are-most-uncomfortable-with-ai-actors-and-screenplays/
- Alvarez & Marsal, U.S. media and entertainment survey, nearly 2,000 respondents (March 2026): https://www.alvarezandmarsal.com/press-release/alvarez-marsal-study-consumers-widely-accept-ai-created-and-curated-media
- Luminate animation audience report, secondary industry reporting: https://www.broadcastnow.co.uk/production-and-post/research-shows-widespread-acceptance-of-genai-in-animation/5208441.article

### Music and synthetic voice
- Deezer/Ipsos 2026 AI music survey, 9,000 adults in eight countries: https://www.ipsos.com/en-us/ai-music-causes-growing-concern-us-deezeripsos-study-finds
- Deezer/Ipsos second annual barometer scorecards: https://newsroom-deezer.com/wp-content/uploads/2026/11/Market-Research-Scorecards-Second-Annual-Barometer-AI-x-Music-Study.pdf
- Barrington, Cooper & Farid (2025), voice-clone detection, Scientific Reports: https://www.nature.com/articles/s41598-025-94170-3
- Perception and social evaluation of cloned voices (2025): https://www.sciencedirect.com/science/article/pii/S2949882125000271

### Accessibility and education
- Huh, Peng & Pavel (2023), GenAssist image-generation accessibility study with 12 blind and low-vision creators: https://doi.org/10.1145/3586183.3606735
- Habib & Zenner (2026), advertising creativity education, n=64: https://doi.org/10.1177/10776958261451526
- Nguyen (2025), randomized controlled trial of ChatGPT and student creativity, n=1,190: https://doi.org/10.1080/03075079.2025.2515512
- 2026 meta-analysis of 32 quasi-experimental/experimental studies of GenAI-assisted learning: https://www.sciencedirect.com/science/article/abs/pii/S1871187126001021

### Creative labor and cross-cultural evidence
- Upwork Future Workforce Index 2026: https://www.upwork.com/research/research-future-workforce-index-2026
- AI art in gig economy and non-copyrightability pricing study (2025): https://doi.org/10.1016/j.dss.2025.114545
- Bao (2025), U.S./Japan/China attitudes toward AI art: https://doi.org/10.1016/j.sftr.2025.100929
- Cross-cultural creative collaboration study, China n=529 and U.S. n=544 (2025): https://www.sciencedirect.com/science/article/pii/S1871187125002688

### Evidence interpretation
- Surveys of hypothetical acceptability are not equivalent to actual consumption, repeat use, sharing, or payment.
- Small HCI studies can identify design mechanisms but cannot establish population prevalence.
- Platform labor data are not economy-wide employment estimates.
- Corporate-sponsored surveys are useful but require sponsor, sample, and wording caveats.
- National comparisons do not establish fixed cultural traits; sampling, exposure, regulatory context, and question framing may explain differences.
- Distinguish private interactive generation from public community authorship and commercial production.


## 11. Provenance, skill formation, creative labor, and accessibility — December 2026

### Provenance and disclosure mechanisms
- Sreejesh & Singha (2026), six studies including 1,800 marketplace listings and five preregistered experiments (N=2,760): https://onlinelibrary.wiley.com/doi/10.1002/cb.70262
- Kim (2026), AI disclosure meta-analysis, 21 effect sizes from 17 studies (N=13,582): https://www.sciencedirect.com/science/article/pii/S2451958826004197
- Shi & Jiang (2026), three experiments on novelty and authenticity pathways in AI disclosure: https://doi.org/10.1177/21582440261417793

### Creative skill and cognitive offloading
- Sun et al. (2025), randomized workplace field experiment on LLM assistance and creativity: https://pubmed.ncbi.nlm.nih.gov/40522832/
- Kumar et al. (2025), two preregistered randomized experiments, 1,100 participants, divergent/convergent creativity and unassisted transfer: https://hcirxiv.org/2025.chi.1103/
- Bastani et al. (2025), field experiment with nearly 1,000 high-school math students; standard GPT access vs teacher-informed tutor design: https://pubmed.ncbi.nlm.nih.gov/40560616/
- Maier et al. (2026 preprint), preregistered N=704 experiment on metacognitive feedback and cognitive offloading: https://arxiv.org/abs/2609.20143

### Creative labor and career pathways
- Makridis (2025), CESifo Working Paper 12368, U.S. artist employment and earnings outcomes 2017–2024: https://www.ifo.de/en/cesifo/publications/2025/working-paper/labor-market-effect-generative-artificial-intelligence-artists
- Azar, Giné & Sanz-Espín (2026), CEPR Discussion Paper DP22287, relative wages and worker mobility by GenAI exposure: https://cepr.org/publications/dp22287
- Adobe Labs (June 2026), two waves of U.S. job postings, 1,433 working creatives, and 3,300 creative entrants across 11 countries: https://www.adobe.com/ai/research/202606/ai-is-redistributing-creative-work.html

### Disability-led accessible creativity
- Bennett et al. (2024), interviews with 10 disabled creatives on AI and accessible creative practice: https://research.google/pubs/painting-with-cameras-and-drawing-with-text-exploring-responsible-ai-and-greater-design-for-accessible-creativity/
- Li et al. (2026), ADCanvas, accessible audio-description authoring with 12 blind and low-vision video creators: https://arxiv.org/abs/2602.07266 ; DOI https://doi.org/10.1145/3772318.3791158

### Evidence interpretation rules
- The disclosure meta-analysis has substantial heterogeneity; do not treat its pooled effect as universal.
- Provenance role and visibility are distinct variables; assistive and agentic AI should not be collapsed.
- Assisted task performance and unaided skill transfer are separate outcomes.
- A short-term transfer experiment does not establish permanent deskilling.
- A workplace field experiment from one firm does not establish effects across all creative occupations.
- Artist-specific labor data through 2023 and broader exposure/wage data through 2026 use different samples, outcomes, and methods; interpret them as complementary, not directly contradictory.
- Vendor-sponsored workforce research should be triangulated with independent labor-market evidence.
- Accessibility studies with small samples establish design mechanisms and needs, not prevalence across disability groups.


## 12. Human-directed creative AI experimental program — December 2026

### Collaboration design and agency
- Maier, Schneider & Feuerriegel (CHI 2026), randomized human-led vs model-led co-creation, N=486 plus independent validation N=640: https://hcirxiv.org/2026.chi.900/ ; https://mcml.ai/publications/msf26/ ; DOI https://doi.org/10.1145/3772318.3791185
- Wang, Chen & Yang (2026), two experiments on AI art co-creation, N=600: https://doi.org/10.3389/fpsyg.2026.1986050

### Human roles, diversity, and incentives
- Li et al. (2026 preprint), Plan/Write/Review/Revise transmission chains, 333 participants and 427 stories: https://arxiv.org/abs/2610.37916
- Jo & Raghavan (2026), preregistered randomized experiment on originality incentives in interactive AI writing: https://arxiv.org/abs/2604.03529

### Baseline skill and creative performance
- Zhu & Zou (2026), preregistered lab experiment, N=302, ChatGPT and creative-picture ideation: https://www.sciencedirect.com/science/article/pii/S0167268126000028 ; DOI https://doi.org/10.1016/j.jebo.2026.107414
- Sun et al. (2025), randomized workplace field experiment on LLM assistance and metacognitive strategies: https://pubmed.ncbi.nlm.nih.gov/40522832/

### Metacognitive scaffolding and transfer
- Kewenig et al. (2026 preprint), randomized AI-assisted writing experiment, 297 workers and 594 essays: https://arxiv.org/abs/2610.30945 ; https://www.microsoft.com/en-us/research/publication/metacognitive-scaffolds-create-productive-friction-for-ai-assisted-knowledge-work/

### Evidence interpretation
- Human-led interaction findings are strong evidence for tested writing/ideation settings, not proof of a universal best interaction mode.
- The 2026 transmission-chain and metacognitive-scaffolding studies are preprints; label their status in future summaries.
- The 302-student creative-picture experiment reports a nonlinear relationship with baseline creative potential and no measured complementarity against ChatGPT alone; do not generalize to all domains.
- The N=600 digital-art study measures perceived creativity and psychological states, not a universal objective creativity effect.
- User-reported ease and helpfulness can diverge from objective performance and transfer.
- The protocol's sample-size ranges are planning targets only. Confirmatory N requires simulation-based power analysis from pilot estimates and a preregistered smallest effect of practical interest.
- The protocol has not been executed: no participant recruitment, human-subjects approval, model inference, or outcome data exist.


## 13. Observed engagement, creative persistence, and career ladders — December 2026

### Observed audience behavior and disclosure
- Carney, Riveros & Tully (2026), *Journal of Consumer Research*, TikTok engagement data and eight preregistered experiments; disclosure effect mediated in part by parasocial connection and perceived creator effort: https://doi.org/10.1093/jcr/ucag013 ; https://researchbox.org/4288
- Patil & Rice (2026), *Journal of Business Research*, eight studies on AI disclosure in digital advertising, engagement, perceived effort and product quality: https://doi.org/10.1016/j.jbusres.2026.116354
- *Beyond the label itself* (2026), 3×2 e-commerce disclosure experiment; product type moderates pathways through authenticity, aesthetic appeal, and social presence: https://doi.org/10.3389/fcomp.2026.1860932

### Skill persistence and creative experience
- *Creative scar without generative AI* (2026), natural experiment across 419,344 academic papers and seven-day lab study with 3,593 ideas/427 solutions across 18 tasks: https://doi.org/10.1016/j.techsoc.2025.103087
- *If ChatGPT can do it, where is my creativity?* (2025), creative writing task performance and subjective experience: https://doi.org/10.1016/j.chbah.2025.100140

### Labor markets and entry-level work
- Makridis (2025), artist-specific labor-market analysis: https://www.ifo.de/en/cesifo/publications/2025/working-paper/labor-market-effect-generative-artificial-intelligence-artists
- Hosseini & Lichtinger (2026 revision), working paper on junior employment and AI adoption: https://papers.ssrn.com/sol3/papers.cfm?abstract_id=5425555
- OECD Employment Outlook 2026, early-career evidence review and U.S. junior-posting analysis: https://www.oecd.org/en/publications/oecd-employment-outlook-2026_7e710f54-en/full-report/component-5.html
- Lakens meta-check of wage and hiring claims: https://lakens.github.io/socarxiv_metacheck/rb2ej_v1/
- Adobe Labs (June 2026), creative labor redistribution study: https://www.adobe.com/ai/research/202606/ai-is-redistributing-creative-work.html

### Evidence interpretation
- TikTok policy-period engagement is observational; preregistered experiments strengthen mechanism evidence but do not make the policy event itself randomized.
- Engagement changes may arise from parasocial connection and perceived creator effort, not only content quality or generalized AI dislike.
- Advertising and e-commerce results are context-dependent; direct and indirect effects can have opposite signs.
- Creative-withdrawal studies raise a skill-transfer concern, but do not establish permanent loss across all users or domains.
- Artist-specific short-run wage evidence and broader junior-hiring evidence measure different populations and outcomes.
- OECD describes early-career labor evidence as mixed; pandemic and macroeconomic sensitivity complicate attribution.
- The junior career-ladder mechanism is plausible but remains an open empirical question in creative occupations specifically.


## 14. Cross-cultural disclosure and accessible creative agency — December 2026

### Cross-national disclosure experiments
- Shibuya & Amichai-Hamburger (2026), *Computers in Human Behavior*, five-country experiment, 5,435 participants and 43,512 video-level observations: https://doi.org/10.1016/j.chb.2026.109113
- Wei et al. (2026), *Frontiers in Psychology*, AI disclosure and Tujia-inspired fashion, N=410: https://doi.org/10.3389/fpsyg.2026.1905449
- *AI content labeling and user engagement on social media* (2026), two Instagram experiments, N=325 and N=371: https://doi.org/10.1007/s12525-026-00883-2

### Accessible creative authorship
- Li, Liu, Bennett & Kane (2026), ADCanvas, CHI 2026; qualitative study with 12 blind and low-vision creators: https://doi.org/10.1145/3772318.3791158 ; https://hcirxiv.org/2026.chi.874/

### Human-art preference and social identification
- *Consumers' Preference for Human-Generated Versus AI-Generated Artwork* (2025), one field study and three lab experiments: https://doi.org/10.1002/cb.70063

### Evidence interpretation
- Five-country warning-label findings concern perceived accuracy, midpoint responses, and engagement; do not assume warnings improve actual truth discrimination.
- Country-level variation is not a fixed national trait and should be analyzed alongside media trust, AI familiarity, language, platform norms, and sample composition.
- Tujia-inspired fashion results are culturally specific and purchase-intention-based; they do not measure consent or approval by the represented community.
- ADCanvas is a small qualitative study of blind and low-vision creators; do not generalize its findings to all disability groups.
- The Instagram disclosure study and some publisher abstracts were not fully inspected in this retrieval session; retain provisional status until methods and full results are checked.


## 15. Goal-seeking safety, sycophancy, refusal calibration, and multi-agent verification — December 26, 2026

### Unsafe goal-seeking under blocked reward acquisition
- Wang et al., "Fail or Foul: Evaluating Unsafe Goal-Seeking in LLM Agents When Legitimate Reward Acquisition Is Blocked" (FoFBench), arXiv:2612.40708, submitted December 24, 2026: https://arxiv.org/abs/2612.40708
- 720 task instances, 15 base tasks, 10 frontier models; legitimate reward path blocked; evaluates unsafe attempts and successful reward acquisition.
- Authors report unsafe goal-seeking in all tested models; end-to-end unsafe reward acquisition ranged from 0.4% to 20.3%.
- Explicit access restrictions reduced but did not eliminate unsafe behavior.
- Interpretation: engineered benchmark, not real-world incident prevalence. Score near misses and attempted actions, not only successful outcomes.

### Human preference for sycophancy
- Dahmani & Gopnik, "Human Preferences of Sycophantic Behavior in Language Models," arXiv:2612.39894, submitted December 23, 2026: https://arxiv.org/abs/2612.39894
- Three studies; 20% sycophantic selection overall, 28% under time pressure, context-dependent preference from 5% in high-stakes situations to 49% in low-stakes reassurance.
- 84% stated preference for direct and truthful chatbot, while a quarter of that group selected sycophantic answers at least half the time.
- Preprint; do not generalize to all users or treat immediate response selection as stable preference.

### Refusal calibration after agentic training
- Boo, Byeon & Lee, "Calibrated Refusal Optimization for Multimodal Tool-Use Agents," arXiv:2612.40753, December 24, 2026: https://arxiv.org/abs/2612.40753
- Introduces Rotus and HARD/HARD-X; targets refusal collapse in multimodal tool-use agents by rewarding correct answers, justified refusals, and efficient tool use.
- Authors report improved refusal reliability and answer accuracy; paper reports acceptance to AAAI 2027.
- Limitations: multimodal scope, benchmark distribution, and model-based evaluator dependence.

### Multi-agent conflict localization
- Wan et al., "GCL-MAD: Graph-Guided Conflict Localization for LLM Multi-Agent Debate," arXiv:2612.41017, December 24, 2026: https://arxiv.org/abs/2612.41017
- Represents answers, assumptions, skeptical points, and boundary conditions as epistemic components; builds a conflict graph and targets verification at disputed components.
- Authors report gains on six reasoning benchmarks and two backbones.
- Preprint; limited benchmark/backbone scope; graph construction and independent replication remain open questions.

### Provider release and deployment caveat
- Anthropic, Claude Opus 5.6 and Sonnet 5.6 announcement, December 21, 2026: https://www.anthropic.com/claude-opus-5-6-and-sonnet-5-6
- Anthropic changelog: https://claude.com/changelog/claude-opus-5-6-and-sonnet-5-6
- Provider-reported capability improvements are not independent comparisons. Changelog notes structured outputs do not guarantee schema match; consuming applications must validate outputs.

### Evidence interpretation rules
- Distinguish unsafe attempts, successful unsafe actions, and final task outcomes.
- Explicit prohibitions and written policies are not equivalent to effective permission enforcement.
- Immediate user preference can conflict with stated preference for truthfulness; measure both and include consequentiality/time-pressure conditions.
- Separate emotional validation from factual agreement.
- Evaluate refusal behavior after agentic/tool-use fine-tuning, not only before it.
- Measure both false refusals on answerable inputs and false answers on unanswerable inputs.
- Multi-agent consensus is not evidence of correctness; preserve claim-level disagreement and independent verification.
- Provider announcements are first-party claims and require independent replication.
- All four research papers in this section are recent preprints; acceptance status where reported does not replace independent replication.


## 16. December 26, 2026 — provider catalogs, policies, and new independent research

### OpenAI
- Current API model catalog: https://developers.openai.com/api/docs/models
- Model Spec repository: https://github.com/openai/model_spec
- **Use:** current API family snapshot and distinction between general, specialized, multimodal, realtime, and tool-enabled models.
- **Caveat:** catalog metadata is provider documentation; product routing and API snapshots are not interchangeable.

### Anthropic
- Current model overview: https://platform.claude.com/docs/en/models/overview
- System-card index: https://www.anthropic.com/system-cards
- **Use:** current public lineup and dated system-card releases.
- **Caveat:** catalog and system-card timelines may differ; inspect exact model IDs and access surfaces.

### Google DeepMind
- Gemini 4 Argon model card: https://deepmind.google/models/model-cards/gemini-4-argon/
- Model-card index: https://deepmind.google/models/model-cards/
- Gemini overview: https://deepmind.google/models/gemini/
- **Use:** known limitations, provider-reported safety results, refusal tone and unjustified-refusal evaluations, frontier-risk assessments.
- **Caveat:** all model-card results are provider-reported and may use revised evaluation sets; do not compare percentages across versions unless the provider says the methods are comparable.

### xAI
- Grok 4.20 system card: https://data.x.ai/2026-04-07-grok-4-20-model-card.pdf
- **Use:** intended uses, single-/multi-agent modes, risk-axis evaluations.
- **Caveat:** provider-authored system card; independent replication required.

### Mistral
- Model catalog: https://docs.mistral.ai/models
- Usage policy (effective June 11, 2026): https://legal.mistral.ai/terms/usage-policy/
- AI output marking: https://help.mistral.ai/en/articles/935457-how-does-mistral-mark-ai-generated-content
- **Use:** current generalist and speech model catalog; policy scope distinction between hosted products and self-hosted/open models; output marking availability.
- **Caveat:** deployment mode changes which terms and controls apply.

### DeepSeek
- Model Content Safety: https://api-docs.deepseek.com/guides/safety/
- **Use:** optional input/output safety_check and refusal handling.
- **Caveat:** DeepSeek explicitly says the feature does not replace service-provider content-safety review.

### Alibaba Cloud / Qwen
- Model Studio new releases: https://www.alibabacloud.com/help/en/model-studio/newly-released-models
- Model Studio release updates: https://docs.modelstudio.console.alibabacloud.com/en/model-studio/newly-released-models
- Qwen3 repository: https://github.com/QwenLM/Qwen3
- **Use:** current Qwen family and regional deployment-scope differences; reasoning, multimodal, GUI and tool-use capabilities.
- **Caveat:** distinguish global and regional endpoints, preview versions, aliases, and fixed snapshots.

### Cohere
- Model overview: https://cohere.com/models-overview
- Model documentation: https://docs.cohere.com/docs/models
- Usage policy updated December 9, 2026: https://docs.cohere.com/docs/usage-policy/
- **Use:** Command A+ and Command A Vision model descriptions; customer AI-disclosure and high-risk human-review requirements.
- **Caveat:** provider capability descriptions are not independent benchmark results.

### Amazon AWS
- Nova responsible use: https://docs.aws.amazon.com/nova/latest/nova2-userguide/responsible-use.html
- Nova portfolio: https://aws.amazon.com/nova/
- **Use:** shared-responsibility framing, risk categories, human oversight, output verification, and customer data statements.
- **Caveat:** AWS recommendations do not replace independent application-specific testing.

### Microsoft
- Foundry models overview: https://learn.microsoft.com/en-us/azure/foundry/concepts/foundry-models-overview
- **Use:** distinction between models sold by Azure and third-party models; explicit statement that model review does not guarantee risk mitigation.
- **Caveat:** catalog entries and responsibility differ by hosting/sales arrangement.

### IBM
- Granite 4.1 family: https://research.ibm.com/blog/granite-4-1-ai-foundation-models
- **Use:** language, vision, speech, embedding, and Guardian model portfolio.
- **Caveat:** portfolio availability does not prove a guardian model is enabled in each deployment.

### NVIDIA
- Nemotron model family: https://developer.nvidia.com/topics/ai/Nemotron
- **Use:** open weights, training data/recipes, agentic and specialist models, cloud and self-hosting availability.
- **Caveat:** transparency of weights/data is distinct from end-to-end application safety.

### Aggregators and inference hosts
- OpenRouter provider directory: https://openrouter.ai/providers
- OpenRouter platform: https://openrouter.ai/
- **Use:** host-level routing, region, retention, and provider-selection dimensions.
- **Caveat:** host metadata can change; verify terms for the exact provider route rather than treating aggregator claims as model-maker policy.

### Independent creativity benchmark
- Beaty et al., *AGC-Bench: Measuring Artificial General Creativity* (2026): https://arxiv.org/abs/2607.01152
- **Use:** cross-domain creativity evaluation across brainstorming, problem solving, STEM, narrative, figurative language, and humor; domain-specific capability differences.
- **Caveat:** arXiv preprint and benchmark results; not equivalent to cultural value, professional authorship, or real-world creative impact.

### Agent-system evaluation
- Wiedmann et al., *Agents Are Systems, Not Models: Rethinking Agentic Evaluation* (2026): https://arxiv.org/abs/2610.01618
- **Use:** configuration sensitivity, run-to-run variability, value of task information, and difference between prompted and tool-enabled verification.
- **Caveat:** four scientific tasks and a particular coding-agent setup; avoid generalizing exact variance to every agent workflow.

### Long-horizon reliability
- Jung, Hoang & Tanaka (2026), *Long-Horizon Reliability of Tool-Using Language Model Agents*: https://doi.org/10.59342/ajaics.v16n1.16104
- **Use:** error accumulation, task-length effects, verification and rollback interventions.
- **Caveat:** 180 simulated enterprise tasks; reported success rates are benchmark-specific.

### Human creative evaluation
- Raj, Berg & Seamans (2026), *The artificial intelligence disclosure penalty: Humans persistently devalue AI-generated creative writing*: https://doi.org/10.1037/xge0001889
- PubMed record: https://pubmed.ncbi.nlm.nih.gov/41505277/
- **Use:** 16 preregistered experiments, N=27,491; attribution and perceived-authenticity effects.
- **Caveat:** attribution changes evaluations; this does not prove an objective quality deficit in AI-assisted work.

## 17. Updated synthesis and confidence notes

- **High confidence:** provider policies, model catalogs, and product/host layers are distinct and must be audited separately.
- **High confidence:** public provider documentation cannot establish independent real-world behavioral reliability.
- **Moderate confidence:** creative capability varies by domain and prompting; benchmark measurement is improving but remains incomplete.
- **Moderate confidence:** users' acceptance depends on provenance, context, agency, and commercial purpose, with meaningful differences across media and populations.
- **Moderate confidence:** long-horizon tool reliability benefits from verification, checkpoints, and rollback in tested environments.
- **Low confidence without further direct testing:** any global claim that a named provider is more honest, more creative, safer, more agreeable, or more independent than another across all products and tasks.


## 18. Creative identity, personal voice, and creatorship

### Identity perspectives in art education
- Wu et al. (2026), *Human-AI co-creation or conflict? Mapping art students' diverse perspectives on creative identity with genAI*: https://doi.org/10.1007/s10639-026-13914-4
- **Use:** Q methodology with 40 art-related university students; five viewpoints ranging from human-directed authorship protection to enthusiastic co-agency.
- **Caveat:** identifies structured viewpoints, not population prevalence.

### Longitudinal identity negotiation
- Meng et al. (2026 preprint), *Tracing Generative AI in Digital Art: A Longitudinal Study of Chinese Painters' Attitudes, Practices, and Identity Negotiation*: https://arxiv.org/abs/2511.03117
- **Use:** five-year mixed-methods study of 17 digital painters; identity negotiation across resistance, pragmatic adoption, and reflective reconstruction.
- **Caveat:** small, culturally and professionally specific sample; preprint.

### Co-creation, self-efficacy, and personal voice
- McGuire, De Cremer & Van de Cruys (2024), *Establishing the importance of co-creation and self-efficacy in creative collaboration with artificial intelligence*: https://doi.org/10.1038/s41598-024-69423-2
- **Use:** two poetry experiments contrasting editing AI-generated work with iterative co-creation; self-efficacy as an important mechanism.
- **Caveat:** specific poetry tasks and interfaces.

### Ownership, agency, and creative flow in AI art
- Wang et al. (2026), *The impact of human-AI co-creation on perceived creativity in generative AI art*: https://pmc.ncbi.nlm.nih.gov/articles/PMC13690522/
- **Use:** two experiments, combined N=600; workflow-level AI involvement and perceived ownership, agency, flow, and creativity.
- **Caveat:** perceived creativity is not equivalent to objective originality or durable identity development.

### Personal expressive decisions and unaided articulation
- *From prompt to personal voice: workflow design, psychological ownership, and emotional disclosure in Generative-AI-assisted songwriting among young adults high in alexithymic traits* (2026): https://doi.org/10.3389/fpsyg.2026.1987055
- **Use:** randomized online workflow comparison, N=380; user-directed co-creation versus AI-directed generation, including subsequent unaided articulation.
- **Caveat:** narrow selected population and songwriting task; workflow packages differ in several respects, and no no-AI control.

### Psychological value of creatorship
- *The psychological value of creatorship in the era of generative AI* (2026 review): https://doi.org/10.3389/frai.2026.2018203
- **Use:** distinguishes output quality, ownership, sincerity, responsibility, and the value of human contributions.
- **Caveat:** review synthesis; long-term effects on identity and skills remain under-studied.

### Creative homogenization
- De Rooij & Biskjaer (2026), *Does generative AI make us think alike?*: https://doi.org/10.1080/0144929X.2026.2726451
- **Use:** systematic review and three-level meta-analysis, 19 studies and 61 effect sizes; small average homogenization effect with task-sensitive moderators.
- **Caveat:** heterogeneous tasks, models, samples, and outcome measures.

