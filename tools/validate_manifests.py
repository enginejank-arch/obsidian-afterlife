#!/usr/bin/env python3
"""Validate stable identity fields in the five canonical design manifests.

Uses only Python's standard library and intentionally does not compile YAML,
resolve TBD values, or certify a map as runtime-ready.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MANIFEST_DIR = ROOT / "Games" / "Project 001 - Ruined Season" / "Design" / "Maps" / "Manifests"
EXPECTED = {
    "HollowForest": ("WARDEN", "MonsterSurvival", "embodied-hunter"),
    "ForgottenValley": ("TEMPEST", "DisasterSurvival", "environment-controller"),
    "RookeryFairgrounds": ("BELLMAN", "MonsterSurvival", "embodied-hunter"),
    "AshglassFoundry": ("BREAKER", "MonsterSurvival", "embodied-hunter"),
    "CinderlineRidge": ("WILDFIRE", "DisasterSurvival", "environment-controller"),
}


def scalar(text: str, key: str) -> str | None:
    match = re.search(rf"^{re.escape(key)}:\s*(.*?)\s*$", text, re.MULTILINE)
    if not match:
        return None
    return match.group(1).strip().strip('"').strip("'")


def fail(message: str) -> None:
    print(f"FAIL: {message}")
    raise SystemExit(1)


def main() -> int:
    if not MANIFEST_DIR.is_dir():
        fail(f"manifest directory not found: {MANIFEST_DIR.relative_to(ROOT)}")

    for map_id, (threat, pillar, controller) in EXPECTED.items():
        path = MANIFEST_DIR / f"{map_id}.manifest.yaml"
        if not path.is_file():
            fail(f"missing V1 map manifest: {path.name}")
        content = path.read_text(encoding="utf-8")
        expected_fields = {
            "mapId": map_id,
            "threatArchetypeId": threat,
            "pillar": pillar,
            "controllerMode": controller,
        }
        for key, expected in expected_fields.items():
            actual = scalar(content, key)
            if actual != expected:
                fail(f"{path.name}: {key} expected {expected!r}, found {actual!r}")
        status = scalar(content, "manifestStatus")
        ready = scalar(content, "runtimeReady")
        if status == "design-only" and ready != "false":
            fail(f"{path.name}: design-only manifest must remain runtimeReady: false")
        if status is None or ready is None:
            fail(f"{path.name}: manifestStatus/runtimeReady fields are required")
        print(f"PASS: {map_id} identity = {threat} ({controller})")

    shared = MANIFEST_DIR / "SharedCatalog.v1.yaml"
    if not shared.is_file():
        fail("SharedCatalog.v1.yaml is missing")
    print("PASS: five V1 manifest identities and shared catalog manifest exist")
    print("INFO: YAML compilation, content completeness and runtime readiness are not tested")
    return 0


if __name__ == "__main__":
    sys.exit(main())
