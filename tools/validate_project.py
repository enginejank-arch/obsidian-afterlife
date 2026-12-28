#!/usr/bin/env python3
"""Structural checks for the canonical Ruined Season source snapshot.

This deliberately does not claim to build Rojo, parse Luau, run Studio, or
prove runtime readiness. Run from any directory with Python 3.10+.
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "Games" / "Project 001 - Ruined Season" / "Source Code"
REQUIRED_FILES = (
    "default.project.json",
    "match.project.json",
    "src/server/WaitingRoomBootstrap.server.lua",
    "src/match/MatchPlaceBootstrap.server.lua",
    "src/server/Services/MatchBackend.lua",
    "src/server/Services/MatchRecordRepository.lua",
    "src/server/Services/MatchArrivalService.lua",
    "src/server/Services/PlayerDataService.lua",
    "src/server/Services/PlayerProfileSessionService.lua",
    "src/server/Services/MapLoader.lua",
    "src/server/Services/MatchRuntimeService.lua",
    "src/server/Services/MatchService.lua",
    "src/server/Services/RoleService.lua",
    "src/server/Services/ObjectiveService.lua",
)


def fail(message: str) -> None:
    print(f"FAIL: {message}")
    raise SystemExit(1)


def mapped_paths(node: object) -> list[str]:
    found: list[str] = []
    if isinstance(node, dict):
        path = node.get("$path")
        if isinstance(path, str):
            found.append(path)
        for value in node.values():
            found.extend(mapped_paths(value))
    elif isinstance(node, list):
        for value in node:
            found.extend(mapped_paths(value))
    return found


def main() -> int:
    if not SOURCE.is_dir():
        fail(f"canonical source directory not found: {SOURCE.relative_to(ROOT)}")

    missing = [p for p in REQUIRED_FILES if not (SOURCE / p).is_file()]
    if missing:
        fail("required source files missing: " + ", ".join(missing))

    for config_name in ("default.project.json", "match.project.json"):
        config_path = SOURCE / config_name
        try:
            config = json.loads(config_path.read_text(encoding="utf-8"))
        except (OSError, json.JSONDecodeError) as exc:
            fail(f"{config_name} is not valid JSON: {exc}")
        if not isinstance(config.get("tree"), dict):
            fail(f"{config_name} has no object-valued tree")
        for relative in mapped_paths(config["tree"]):
            target = (SOURCE / relative).resolve()
            try:
                target.relative_to(SOURCE.resolve())
            except ValueError:
                fail(f"{config_name} maps outside Source Code: {relative}")
            if not target.exists():
                fail(f"{config_name} maps to missing path: {relative}")

    runtime_files = list((SOURCE / "src").rglob("*.lua"))
    if not runtime_files:
        fail("no runtime Lua files found under src")

    print("PASS: canonical source directory and required runtime modules exist")
    print("PASS: both Rojo project files parse as JSON and all $path mappings resolve")
    print(f"INFO: {len(runtime_files)} Lua files found; no Luau parser/type check was run")
    return 0


if __name__ == "__main__":
    sys.exit(main())
