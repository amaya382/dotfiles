---
trigger: always_on
description: Applies when changing the settings, instructions, rules or skills of Claude Code, Codex or Antigravity, whether in the dotfiles repository or in a machine-local overlay. / Claude Code・Codex・Antigravity の設定・指示・rule・skill を変えるときに適用する。dotfiles リポジトリの base と、マシン固有の local 設定のどちらを変える場合も含む。
---

# rules for agent config sync

- Claude Code・Codex・Antigravity のどれかの設定を変えるときは、sync-agent-config skill の手順に従い、残り2つにも同じ意味の変更を入れること
  - dotfiles リポジトリの base を変えるときは、他の2つの base も変える
  - local 設定 (`settings.local.json`、`config.local.toml`、`~/.codex/rules/default.rules`) を変えるときは、他の2つの local 設定も変える。local の変更を base に移さない
- 対応する設定がないツールには変更を入れず、どのツールのどの設定が対応なしで残ったかをユーザーに報告すること
