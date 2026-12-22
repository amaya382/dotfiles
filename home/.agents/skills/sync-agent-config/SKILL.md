---
name: sync-agent-config
description: Claude Code・Codex・Antigravity のどれかの設定 (権限、モデル、effort、UI、通知など)、指示、rule、skill を変えるときに使い、残り2つに同じ意味の変更を入れる。dotfiles リポジトリの base を変える場合も、マシン固有の local 設定 (settings.local.json、config.local.toml、~/.codex/rules/default.rules) を変える場合も含む。Use whenever you change the settings, permissions, instructions, rules or skills of Claude Code, Codex or Antigravity, in the dotfiles base or in a machine-local overlay, to mirror the change into the other two tools.
---

# sync-agent-config

dotfiles リポジトリは `~/.config/mise` の symlink 先の親ディレクトリにある (`readlink -f ~/.config/mise/..`)。以下のパスで `home/` から始まるものはこのリポジトリ内のパスを指す。

## 1. 変更する層を決める

変更を base と local のどちらに入れるかを決め、3つのツールで同じ層に入れる。

- base：すべてのマシンで共有する設定。dotfiles リポジトリで管理する
- local：このマシンだけの設定。リポジトリの外にあり、git 管理しない

ユーザーが層を指定していない場合は、変更の性質で決める。マシン固有のパス、プロジェクトの trust、このマシンでだけ試す設定は local、それ以外は base にする。迷ったらユーザーに確認する。

## 2. 変更先のファイル

| 種類 | 層 | Claude Code | Codex | Antigravity |
|---|---|---|---|---|
| 設定 | base | `home/.claude/settings.base.json` | `home/.codex/config.base.toml` | `home/.gemini/antigravity-cli/settings.base.json` |
| 設定 | local | `~/.claude/settings.local.json` | `~/.codex/config.local.toml` | `~/.gemini/antigravity-cli/settings.local.json` |
| コマンド権限 | base | `home/.claude/settings.base.json` の `permissions` | `home/.codex/rules/base.rules` | `home/.gemini/antigravity-cli/settings.base.json` の `permissions` |
| コマンド権限 | local | `~/.claude/settings.local.json` の `permissions` | `~/.codex/rules/default.rules` | `~/.gemini/antigravity-cli/settings.local.json` の `permissions` |

指示 (`home/.agents/AGENTS.md`)、rule (`home/.agents/rules/`)、共有 skill (`home/.agents/skills/`) は3つのツールが同じソースを読むため、ソースを1か所変えれば同期できる。ツール固有の書き方を避け、どのエージェントでも実行できる行動として書く。rule の frontmatter は `tests/test-rules-frontmatter.py` の制約に従う。ツール専用の置き場 (`home/.claude/skills/` など) にあるものを変えたときは、他のツールに同等の機能があるかを確認し、あれば共有の置き場への移動をユーザーに提案する。

レンダリングされた設定ファイル (`~/.claude/settings.json`、`~/.codex/config.toml`、`~/.gemini/antigravity-cli/settings.json`) は直接編集せず、上の表のファイルを編集する。ユーザーやツール自身がレンダリング後のファイルを変えていた場合は、次の apply でその差分が同じツールの local 設定に取り込まれる。その差分も local の変更として扱い、他の2つの local 設定に反映する。

## 3. 設定項目の対応

| 意味 | Claude Code | Codex | Antigravity |
|---|---|---|---|
| 権限の既定モード | `permissions.defaultMode` | `approval_policy`、`approvals_reviewer` | `agentMode` |
| モデル | `model` | `model` | `model` |
| 推論の強さ | `effortLevel` | `model_reasoning_effort` | `model` の名前の括弧 (`Gemini Neon (Medium)` など) |
| 全画面表示 | `tui` | `tui.alternate_screen` | `altScreenMode` |
| 通知 | `agentPushNotifEnabled` | `tui.notifications` | `notifications` |

モデル名はベンダーごとに異なり、1対1で対応しない。モデルを変えるときは、他のツールで選ぶモデルをユーザーに確認する。表にない項目は、各ツールの現在の設定ファイルと公式ドキュメントで対応する項目を探す。見つからなければ対応なしとして扱う。

## 4. コマンド権限の書き換え

Claude Code の `Bash(<cmd> *)` を基準に、次のように書き換える。

| Claude Code | Codex (`prefix_rule`) | Antigravity |
|---|---|---|
| `allow` の `Bash(<cmd> *)` | `decision` 省略 (allow) の `pattern` | `allow` の `command(<cmd>)` |
| `ask` | `decision = "prompt"` | `ask` |
| `deny` | `decision = "forbidden"` | `deny` |
| 途中の引数に一致するパターン (`Bash(gh api *-X POST*)`) | 対応なし | `command(regex:gh api .*-X POST.*)` |

Codex の `prefix_rule` はリテラルの前置きにしか一致しないため、途中の引数に一致するパターンは書けない。既存の `prefix_rule` に同じ前置きのグループ (`pattern` 内のリスト) があればそこに追加し、`match` / `not_match` の例も合わせて更新する。`forbidden` には禁止の理由を `justification` に書く。`WebFetch`、`WebSearch` のようにコマンド以外の権限は、他のツールに同じ権限の仕組みがあるときだけ反映する。

## 5. 反映と検証

base を変えたときは、リポジトリのルートで次を実行して制約を確かめる。

```bash
python3 tests/test-rules-frontmatter.py
python3 tests/test-codex-rules.py
python3 tests/test-codex-config.py
python3 tests/test-link-shared-skills.py
```

次に、変更したファイルに応じて `mise dotfiles apply <対象>` を実行する。対象ごとのコマンドはリポジトリの `README.md` の「Updating shared config」に従う。local を変えたときも、レンダリングされた設定ファイルへの反映に同じ apply が必要になる。

Claude Code のセッション内からは `~/.claude/settings.json` の apply が失敗し、`~/.claude/settings.local.json` も編集できないことがある。Claude Code が自身の設定ファイルへの書き込みを禁止しているため、その場合は実行すべきコマンドと変更内容をユーザーに示し、通常のターミナルで実行してもらう。

## 6. 報告

次の3点をユーザーに報告する。

- ツールごとに変更したファイルと内容
- 対応する設定がなく、変更を入れなかったツールと設定
- apply をユーザーに依頼したものと、そのコマンド
