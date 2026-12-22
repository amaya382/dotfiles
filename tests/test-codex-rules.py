#!/usr/bin/env python3
"""Check the decisions home/.codex/rules/base.rules gives to representative commands."""

from pathlib import Path
import json
import shutil
import subprocess
import sys

RULES = Path(__file__).resolve().parent.parent / "home/.codex/rules/base.rules"

CASES = {
    "git status -s": "allow",
    "gh pr view 1": "allow",
    "gh run list": "allow",
    "npx vitest run": "allow",
    "uv sync --all-groups": "allow",
    "gh pr merge 1": "prompt",
    "gh release delete v1": "prompt",
    "uv run pytest": "prompt",
    "crit share": "forbidden",
    "crit push": "forbidden",
    "gh api graphql -f query=q": None,
    "git reset --hard": None,
    "rm -rf build": None,
}


def decision(command: str) -> str | None:
    result = subprocess.run(
        ["codex", "execpolicy", "check", "--rules", str(RULES), "--", *command.split()],
        check=True, capture_output=True, text=True)
    return json.loads(result.stdout).get("decision")


if __name__ == "__main__":
    if shutil.which("codex") is None:
        print("skip: codex not found")
        sys.exit(0)
    failures = [f"{command}: expected {expected}, got {actual}"
                for command, expected in CASES.items()
                if (actual := decision(command)) != expected]
    if failures:
        sys.exit("\n".join(failures))
