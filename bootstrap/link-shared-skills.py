#!/usr/bin/env python3
"""Link each shared skill directory into ~/.agents/skills, then into ~/.claude/skills."""

from pathlib import Path
import os
import sys


def link(source: Path, target: Path) -> int:
    skills = sorted(path for path in source.iterdir()
                    if not path.name.startswith(".") and (path / "SKILL.md").is_file())
    def linked(path: Path, skill: Path) -> bool:
        return path.is_symlink() and path.resolve() == skill.resolve()

    conflicts = [target / skill.name for skill in skills
                 if (target / skill.name).exists() or (target / skill.name).is_symlink()
                 if not linked(target / skill.name, skill)]
    if conflicts:
        raise ValueError("Refusing to replace existing skills: " + ", ".join(map(str, conflicts)))

    target.mkdir(parents=True, exist_ok=True)
    for skill in skills:
        path = target / skill.name
        if not path.is_symlink():
            path.symlink_to(skill, target_is_directory=True)
    for path in target.iterdir():
        if (path.is_symlink() and not path.exists()
                and Path(os.readlink(path)).parent == source):
            path.unlink()
    return len(skills)


if __name__ == "__main__":
    # Codex skips a SKILL.md that is itself a symlink, so each skill is linked as a whole directory.
    chain = [Path(__file__).resolve().parent.parent / "home/.agents/skills",
             Path.home() / ".agents/skills",
             Path.home() / ".claude/skills"]
    try:
        for source, target in zip(chain, chain[1:]):
            print(f"Linked {link(source, target)} shared skills into {target}")
    except (OSError, ValueError) as error:
        sys.exit(str(error))
