---
name: studio-verification
description: Use when preparing or executing Roblox Studio, TestService, reserved-server, teleport, multi-server, physics, UI, or playtest verification for Ruined Season.
---

# Studio verification

1. Confirm Roblox Studio, Rojo, Luau toolchain, test place IDs and authorized test credentials are actually available. Never infer availability.
2. Build the intended place from the correct Rojo project file and record the exact tool versions and command exit codes.
3. Run static parsing/type checks before opening Studio. Keep static and runtime evidence separate.
4. Use TestService/approved test harnesses for deterministic tests; use Studio multi-client/server testing for replication, physics, UI and role behavior.
5. Exercise both 1 Survivor + 1 Threat Controller and the approved 12-player composition where the environment permits.
6. Test exact map routing, map-specific objectives/counterplay/extraction, reconnects, shutdown, teleport and persistence failure recovery.
7. Never use production commerce or publish/deploy without separate authorization. Use approved test products/config only.
8. Capture commit SHA, place/version, environment, scenario, logs, pass/fail and known limitations.
9. Do not set RuntimeReady or mark release acceptance from a partial scenario. Obtain map-owner and release-owner sign-off.
