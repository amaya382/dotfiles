#!/usr/bin/env python3
"""Render the shared AGENTS.md and rules as global Codex instructions on stdout."""

from pathlib import Path
import sys


def split_frontmatter(path: Path) -> tuple[list[str], list[str]]:
    lines = path.read_text(encoding="utf-8").splitlines()
    if not lines or lines[0] != "---":
        return [], lines
    try:
        end = lines.index("---", 1)
    except ValueError:
        raise ValueError(f"Unclosed frontmatter: {path}") from None
    return lines[1:end], lines[end + 1:]


def render(agents_dir: Path) -> str:
    sections = [(agents_dir / "AGENTS.md").read_text(encoding="utf-8").strip() + "\n"]
    paths = sorted((agents_dir / "rules").glob("*.md"))
    if not paths:
        raise ValueError(f"No Markdown rules found in {agents_dir / 'rules'}")
    for path in paths:
        metadata, lines = split_frontmatter(path)
        section = f"## {path.name}\n"
        description = next((line.removeprefix("description:").strip()
                            for line in metadata if line.startswith("description:")), None)
        if description:
            section += f"\n適用条件: {description}\n"
        section += "\n" + "\n".join(lines).strip() + "\n"
        sections.append(section)
    voice = agents_dir.parent / ".codex/voice-instructions.md"
    sections.append(voice.read_text(encoding="utf-8").strip() + "\n")
    return "\n".join(sections)


if __name__ == "__main__":
    agents_dir = (Path(sys.argv[1]) if len(sys.argv) > 1 else
                  Path(__file__).resolve().parent.parent / "home/.agents")
    try:
        sys.stdout.write(render(agents_dir))
    except (OSError, ValueError) as error:
        sys.exit(str(error))
