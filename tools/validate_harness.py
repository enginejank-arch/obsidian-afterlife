#!/usr/bin/env python3
"""Check that the project harness documents and skill metadata are present."""
from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DOCS = (
    "AGENTS.md", "GOALS.md", "PLANS.md", "SYSTEM_MAP.md",
    "PROJECT_STATUS.md", "WORKSTREAMS.md", "INTERFACE_REGISTRY.md",
    "RELEASE_ACCEPTANCE.md", "IMPLEMENTATION_INVENTORY.md",
)
SKILLS = (
    "project-discovery", "service-implementation", "contract-validation",
    "studio-verification", "agent-handoff", "pr-stack-reconciliation",
    "parallel-workstream-orchestration", "config-schema-reconciliation",
)


def main() -> int:
    missing = [name for name in DOCS if not (ROOT / name).is_file()]
    if missing:
        print("FAIL: missing harness documents: " + ", ".join(missing))
        return 1
    for skill in SKILLS:
        path = ROOT / ".agents" / "skills" / skill / "SKILL.md"
        if not path.is_file():
            print(f"FAIL: missing skill: {path.relative_to(ROOT)}")
            return 1
        content = path.read_text(encoding="utf-8")
        if not re.match(r"^---\s*\nname: .+\ndescription: .+\n---\s*\n", content):
            print(f"FAIL: invalid skill frontmatter: {path.relative_to(ROOT)}")
            return 1
    print("PASS: nine harness documents and eight discoverable skills are present")
    return 0


if __name__ == "__main__":
    sys.exit(main())
