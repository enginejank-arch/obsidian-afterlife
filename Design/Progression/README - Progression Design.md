# Ruined Season — Progression Design Index

**Scope:** player XP, CareerLevel, Prestige, quest board, match rewards and earned-currency progression.  
**Authority:** Owner decisions OD-072/OD-073; root navigation only.

## Canonical specifications

- [[Architecture/Ruined Season Salvage Economy, Progression and Prestige Architecture]] — system authority for Salvage, reward rates, XP curve, infinite CareerLevel and optional Prestige.
- [[Design/Progression/Ruined Season Daily and Weekly Quest Board Specification]] — exact daily, weekly and long-contract objectives, rewards, period resets and UI states.
- [[Design/Client/Ruined Season Progression HUD, Quest Board and Dual-Route Shop UI]] — screen specification for lobby progression, profile flex, quests and the dual-route Shop.
- [[API Contracts/ProgressionService, QuestService and EconomyService - API Contract]] — server API boundaries, profile fields, remote security and durable transactions.
- [[Research/2026-12-27 Ruined Season Progression, Soft Currency and Quest Systems Research Delta]] — Roblox platform research, vault research cross-references and actual source branch audit.

## Production and implementation

- [[Production/Ruined Season Shop Catalog Expansion/Codex Handoff - Salvage Economy, Progression, Quests and Prestige]] — dependency-ordered Codex implementation plan, profile migration and acceptance criteria.
- [[Production/Ruined Season Shop Catalog Expansion/Codex Start Prompt - Salvage Economy and Progression Systems]] — paste-ready Codex start prompt after GitHub and Studio MCP are connected.
- [[Production/Ruined Season Shop Catalog Expansion/Progression, Economy and Quest Balance Simulation and Adversarial Review]] — first-pass arithmetic/scenarios and second-pass failure/exploit review.
- [[Production/Ruined Season Shop Catalog Expansion/Roblox SKU Placeholder Reconciliation and Proposed Prices]] — exact 114-row ProductId/name/Robux/Salvage crosswalk.

- [[Architecture/Ruined Season Progression and Salvage Integration Crosswalk - Existing Project Authority]] — explains how the new features fit the existing Project 001 service, persistence, match result, inventory, monetization and UI contracts.

## Authority and truth rules

- Owner decisions OD-072 and OD-073 govern feature policy. Numeric values remain initial proposed tuning until telemetry review unless a decision explicitly says otherwise.
- Roblox Developer Product purchases are Robux transactions. Salvage purchases are separate in-experience server transactions.
- Daily objectives remain role/map-neutral. Standard weekly completion remains flexible. Threat-specialist progression is optional and persistent.
- CareerLevel and LifetimeXP never reset. Prestige is opt-in and only resets current-cycle state.
- PlayerDataService is the sole profile writer. Client displays never create rewards or authoritatively advance progress.
- Specifications and Codex prompts are not proof of source implementation. Runtime status requires Studio evidence.

## Filing policy

Keep progression design here; shared progression patterns are not portfolio-wide standards until separately reviewed and promoted through Development Intelligence.
