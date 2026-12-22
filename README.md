# dotfiles

Uses [mise](https://mise.jdx.dev/) as a dotfile manager, system-package manager, and language-runtime manager, driven by `mise bootstrap` and `mise dotfiles` (both stabilized in mise 2026.7.4).

## Repository layout

```
dotfiles/
├── mise/
│   ├── config.toml         # main config, deployed as ~/.config/mise/config.toml
│   └── config.macos.toml   # macOS-only extras (auto-merged by mise on macOS)
├── home/                # dotfile bodies placed under ~/
│   ├── .miserc.toml     # early-init config that enables auto_env for the macOS overlay
│   ├── .zshrc.tera      # tera template (OS-conditional)
│   ├── .tmux.conf.tera
│   ├── .vimrc
│   ├── .anyrc
│   ├── .gitconfig
│   ├── .gitignore_global
│   ├── Brewfile         # macOS-only Homebrew casks (linked to ~/Brewfile on macOS)
│   ├── .agents/         # instructions, rules and skills shared by Claude Code, Codex and Antigravity
│   │   ├── AGENTS.md
│   │   ├── rules/
│   │   └── skills/
│   ├── .claude/         # Claude Code-only config
│   │   ├── keybindings.json   # Claude Code keybindings (CLI and VS Code chat input)
│   │   ├── skills/             # Claude Code-only skills
│   │   ├── settings.base.json  # shared Claude settings
│   │   └── settings.json.tera
│   ├── .codex/
│   │   ├── AGENTS.md.tera
│   │   ├── voice-instructions.md  # included in generated AGENTS.md
│   │   ├── config.base.toml       # shared Codex settings
│   │   ├── rules/base.rules       # shared Codex command rules
│   │   └── config.toml.tera
│   └── .gemini/
│       └── antigravity-cli/
│           ├── settings.base.json # shared Antigravity CLI settings
│           └── settings.json.tera
├── setup.sh             # one-shot setup for a new machine (see Setup)
└── bootstrap/           # scripts invoked from bootstrap.hooks, templates and tasks
    ├── install-3rdparty.sh
    ├── link-shared-skills.py
    ├── render-claude-settings.sh
    ├── render-json-settings.sh
    ├── render-codex-agents.py
    └── render-codex-config.py
```

## Setup

On a new machine, `setup.sh` runs the steps below in one go:

```bash
curl -fsSL https://raw.githubusercontent.com/amaya382/dotfiles/master/setup.sh | bash
# or, with a clone path other than ~/.dotfiles:
curl -fsSL https://raw.githubusercontent.com/amaya382/dotfiles/master/setup.sh | bash -s -- <clone-path>
```

Run from an existing clone (`<clone-path>/setup.sh`), it uses that clone. `DOTFILES_REPO` overrides the clone URL, e.g. with an HTTPS URL on a machine without a GitHub SSH key yet. It stops without changing anything when `~/.config/mise` already points elsewhere.

The equivalent manual steps:

```bash
# 1. Install mise itself (needed to drive bootstrap).
curl https://mise.run | sh
export PATH=$HOME/.local/bin:$PATH

# 2. Clone this repo. The path is flexible; the config discovers it via the
#    ~/.config/mise symlink below.
git clone git@github.com:amaya382/dotfiles.git <clone-path>

# 3. Symlink the entire mise config directory. Every mise config file
#    (config.toml, config.macos.toml, ...) becomes visible in one step, and
#    the repo's location stops being hardcoded in the config.
mkdir -p ~/.config
ln -sn <clone-path>/mise ~/.config/mise
mise trust ~/.config/mise/config.toml

# 4. Bootstrap: system packages → dotfile placement → language runtimes, in one command.
mise bootstrap --yes
```

`mise bootstrap` is idempotent, so re-run it any time to reconverge.

## What bootstrap does

`mise bootstrap` runs these phases declaratively, in order:

1. **`bootstrap.packages`** — reconciles apt (build-essential, ...) and brew (tmux, vim, gh, uv, custom taps, ...). Brew formulae are installed by mise's built-in bottle installer, so Homebrew itself is not required. On macOS, `config.macos.toml` adds the GNU coreutils variants (`gawk` / `grep` / `gnu-sed`).
2. **`post-packages` hook** — runs `bootstrap/install-3rdparty.sh` to install anyrc and dein.vim. On macOS it also runs `brew bundle` against `~/Brewfile` (symlinked from `home/Brewfile`) to install GUI casks such as Docker Desktop, DBeaver, and AltTab. Installing and upgrading are separated: `brew bundle --no-upgrade` only adds what is missing, and each already-installed cask that is outdated is offered one at a time as `upgrade <cask>? [y/N]` (default: skip). Without a controlling terminal — `mise bootstrap` from a script or CI — there is nobody to ask, so every outdated cask is upgraded as before. Requires Homebrew; missing brew emits a warning and skips. zplug is installed as a Homebrew formula in the previous phase.
3. **`pre-dotfiles` hook** — creates parent directories and captures changes to the live Codex config into its local overlay.
4. **`dotfiles`** — applies `[dotfiles]` entries, symlinking or templating from `home/` into `~/`. Rule and skill directories use `symlink-each`, so machine-local files dropped into those dirs stay outside mise's management. `~/.claude/settings.json`, `~/.gemini/antigravity-cli/settings.json`, `~/.codex/config.toml` and `~/.codex/AGENTS.md` are rendered, and `~/.codex/rules/base.rules` is copied. The `post-dotfiles` hook records the applied Codex config and links shared skills into `~/.claude/skills`.
5. **`bootstrap.user`** — sets `login_shell` (`/usr/bin/zsh` on Linux, `/bin/zsh` on macOS via `config.macos.toml`).
6. **`tools`** — installs the node / python / go / java versions declared in `[tools]`, plus `github:` releases (`baretree`, `ftgrep`) fetched via ubi since those personal taps have no Homebrew API metadata.

Individual phases can be targeted with `mise bootstrap --skip <phase>` or `--only <phase>`.

## Per-machine Claude Code and Antigravity CLI settings

Claude Code and Antigravity CLI (`agy`) each read one user-scope settings file, so machine-specific values live in an untracked local overlay and are merged on render via `bootstrap/render-json-settings.sh`:

```
home/.claude/settings.base.json                 (tracked)   ─┐
                                                              ├─→  ~/.claude/settings.json  (rendered)
~/.claude/settings.local.json                   (untracked) ┘

home/.gemini/antigravity-cli/settings.base.json (tracked)   ─┐
                                                              ├─→  ~/.gemini/antigravity-cli/settings.json  (rendered)
~/.gemini/antigravity-cli/settings.local.json   (untracked) ┘
```

`bootstrap/render-json-settings.sh` performs the merge (`bootstrap/render-claude-settings.sh` delegates to it); objects merge recursively and arrays merge as an order-preserving union, with the overlay winning on scalars. Put anything machine-specific — a different Vertex project, sandbox settings, or a path that only exists on this box — into the corresponding `settings.local.json`.

Both tools also write to their rendered settings file on their own (`/permissions`, `/config`, `/plugin`). Each render diffs the live file against the previous render, recorded in `.settings.rendered.json` next to the live file, and folds whatever changed into the overlay. Those writes survive the next apply and stay out of git, while edits to the base still reach every machine. The overlay cannot express a deletion, though: to drop a setting, edit the base or the overlay itself.

Two constraints come with this:

- **Apply from a plain terminal.** Claude Code sandboxes its own settings files against writes from processes it spawns, so `mise dotfiles apply` fails on this entry when run from inside a session. The render aborts before touching the snapshot, so nothing is lost — just re-run it outside.
- **Do not start Claude Code from `$HOME`.** `$HOME` is not a git repository, so a session started there treats its working directory as the project root and claims `~/.claude/settings.local.json` as its repository-local settings — reading the overlay a second time at higher precedence, and writing to it whenever a permission is granted at local scope. Such a grant would then be absorbed into the overlay and merged into the global settings for good.

## Shared agent instructions, rules and skills

`home/.agents/` holds the sources shared by Claude Code, Codex and Antigravity. Write them as actions any agent can carry out, without naming one tool's features.

| Source | Claude Code | Codex | Antigravity |
|---|---|---|---|
| `AGENTS.md` | `~/.claude/CLAUDE.md` (symlink) | `~/.codex/AGENTS.md` (rendered) | `~/.gemini/AGENTS.md` (symlink) |
| `rules/*.md` | `~/.claude/rules/` | appended to `~/.codex/AGENTS.md` | `~/.gemini/config/rules/` |
| `skills/<name>/` | `~/.claude/skills/<name>` → `~/.agents/skills/<name>` | `~/.agents/skills/<name>` (directory symlink) | `~/.agents/skills/<name>` |

Codex has no rule loader, so `bootstrap/render-codex-agents.py` appends every rule, with its `description` as the applicability condition, and `home/.codex/voice-instructions.md` to `AGENTS.md`.

Each rule carries frontmatter for both loaders. Claude Code reads only `paths`; Antigravity silently drops a rule without a valid `trigger`. A rule without `paths` uses `trigger: always_on`. A rule with `paths` uses `trigger: glob` and a `globs` value listing the same patterns, comma-separated. Keep rules at the top level of `rules/`, since Antigravity does not scan subdirectories. `tests/test-rules-frontmatter.py` checks these constraints.

`bootstrap/link-shared-skills.py` links each `home/.agents/skills/<name>` into `~/.agents/skills` as a directory symlink, since Codex skips a `SKILL.md` that is itself a symlink. It then links each `~/.agents/skills/<name>` into `~/.claude/skills`, next to the Claude-only skills deployed from `home/.claude/skills`. It stops without changing anything when a skill of the same name already exists there, and removes links whose shared skill is gone.

## Per-machine Codex settings

`home/.codex/config.base.toml` stores shared model, reasoning effort, approval, web search, TUI and voice preferences. `bootstrap/render-codex-config.py` recursively merges these defaults with `~/.codex/config.local.toml`; local values win and arrays are replaced. On first apply, it preserves existing live settings that differ from the shared defaults in the local overlay.

The pre-dotfiles hook captures later live edits relative to `~/.codex/.config.rendered.toml`. The post-dotfiles hook records the result after applying it. Template rendering is read-only, so previews do not update the overlay or snapshot. Project trust settings, device-specific state and other machine-only values stay outside the repository, alongside the generated `~/.codex/config.toml`. Removing a local-only key from the live config removes its override on apply; removing a shared key restores its default. Edit the base to remove a shared default.

## Codex command rules

`home/.codex/rules/base.rules` carries the command permissions of `home/.claude/settings.base.json` as Codex `prefix_rule` entries: `allow`, `ask` and `deny` become `allow`, `prompt` and `forbidden`. A `prefix_rule` matches a literal command prefix, so Claude Code rules that match later arguments (`gh api` methods, `gh api graphql` mutations, `find -delete`) have no counterpart. Codex runs those commands in its sandbox and sends anything that leaves it to the auto-reviewer (`approvals_reviewer = "auto_review"`).

The file is copied to `~/.codex/rules/base.rules` instead of linked, because Codex skips `.rules` files that are symlinks. The TUI writes approvals granted with "always allow" to `~/.codex/rules/default.rules`, which stays machine-local. `tests/test-codex-rules.py` checks the decisions for representative commands with `codex execpolicy check`.

## Updating shared config

Edit the sources in this repository, then apply the relevant change:

| Change | Source | Command |
|---|---|---|
| Instructions or rules | `home/.agents/AGENTS.md`, `home/.agents/rules/` | `mise dotfiles apply` (Claude Code and Antigravity follow the symlinks; Codex needs the render) |
| Codex voice preferences | `home/.codex/voice-instructions.md` | `mise dotfiles apply ~/.codex/AGENTS.md` |
| Shared Claude Code settings | `home/.claude/settings.base.json` | `mise dotfiles apply ~/.claude/settings.json` |
| Shared Antigravity CLI settings | `home/.gemini/antigravity-cli/settings.base.json` | `mise dotfiles apply ~/.gemini/antigravity-cli/settings.json` |
| Shared Codex settings | `home/.codex/config.base.toml` | `mise dotfiles apply ~/.codex/config.toml` |
| Shared Codex command rules | `home/.codex/rules/base.rules` | `mise dotfiles apply ~/.codex/rules/base.rules` |
| Add a shared skill | `home/.agents/skills/<name>/` | `mise dotfiles apply` |
| Add a Claude Code-only skill | `home/.claude/skills/<name>/` | `mise dotfiles apply ~/.claude/skills` |

## Day-to-day commands

```bash
mise bootstrap status               # convergence dashboard for every phase
mise bootstrap --dry-run            # preview what would change
mise dotfiles status                # dotfile-only status
mise dotfiles apply                 # re-apply dotfiles
mise dotfiles edit ~/.zshrc         # edit the managed source
mise dotfiles add ~/.foo            # start tracking a new file
```

`mise dotfiles edit ~/.claude/settings.json` opens the template, not the settings. Edit `home/.claude/settings.base.json` and re-apply instead.

## Adding tools

- **Homebrew formulae**: add `"brew:foo" = "latest"` under `[bootstrap.packages]` in `mise/config.toml` (or `config.macos.toml` for macOS-only formulae), then run `mise bootstrap`.
- **Homebrew casks (macOS GUI apps)**: add a `cask "foo"` line to `home/Brewfile`, then run `mise bootstrap`. Upgrades of already-installed casks are asked per cask (see phase 2 above); answering `n` leaves the app where it is until the next run. Do not duplicate formulae here — keep those under mise's `brew:` backend — and do not use `brew bundle cleanup`, which would remove mise-managed formulae.
- **GitHub-release binaries**: add `"github:owner/repo" = "latest"` under `[tools]` for tools that Homebrew doesn't carry.
- **Language runtimes**: add an entry under `[tools]`, then run `mise install`.
- **New dotfile**: drop the file under `home/`, add a `[dotfiles]` entry, and run `mise dotfiles apply`. Alternatively `mise dotfiles add ~/.foo` captures a live file automatically.
