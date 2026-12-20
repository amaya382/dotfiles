---
trigger: always_on
description: Applies in a baretree repository (`bt status` succeeds), before the first state-mutating action of a task. / baretree リポジトリ（`bt status` が成功する環境）で、タスク中最初に状態を変える操作の前に適用する。
---

# baretree Worktree Rule

Applies only when `bt status` succeeds. Otherwise skip this rule entirely.

## MUST: Pre-work confirmation

**In a baretree repository, before changing any state (editing files, running commands with side effects, committing), you MUST ask the user, as a multiple-choice question, whether to create a new worktree.** No exceptions — not for "small" fixes, not for "just one line", not for follow-up asks in the same session. Read-only exploration (reading and searching files, `bt status`) is allowed before the ask; anything that mutates state is not.

The question must include at minimum:
- Create a new worktree (recommended default for feat / fix / task)
- Continue in the current worktree (only when the user explicitly wants to stay)

Skip the ask only if the user has already answered it in this session for the current task. A new task = a new ask.

## Rules

- **Decide**: new features, multi-file changes, or large edits need a new worktree. The pre-work ask above covers this.
- **Create**: `bt add -b feat/<name>` (bugs: `fix/<name>`, exploration: `task/<id>`). If the shell's working directory does not persist between commands, run every later command as `cd "<worktree>" && <cmd>`.
- **Shared files**: anything listed by `bt post-create list` or shown as a symlink affects every worktree. Warn the user and get confirmation before editing.
- **Cleanup**: after merge, ask the user, then `bt rm <path> --with-branch`. Remove `task/*` immediately on completion.
