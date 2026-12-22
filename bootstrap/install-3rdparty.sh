#!/bin/bash
# Invoked from the mise bootstrap post-packages hook.
# Installs user tools that no system package manager carries (Homebrew on
# Linux / anyrc / dein.vim) and, on macOS, applies Homebrew casks from ~/Brewfile.
# Idempotent: exits silently when everything is already present.
set -eu

mkdir -p ~/.local/bin

# Homebrew itself (Linux)
# mise's brew: backend pours formulae into the prefix without installing brew.
if [ "$(uname -s)" = "Linux" ] && [ ! -x /home/linuxbrew/.linuxbrew/bin/brew ]; then
  NONINTERACTIVE=1 bash -c \
    "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

# anyrc
# The installer's example ~/.anyrc would block the [dotfiles] symlink applied after this hook.
if [ ! -x ~/.local/bin/anyrc ]; then
  had_anyrc=$([ -e ~/.anyrc ] || [ -L ~/.anyrc ] && echo 1 || true)
  curl -sSL https://raw.githubusercontent.com/amaya382/anyrc/master/install.sh \
    | DIR=~/.local/bin bash
  [ -n "$had_anyrc" ] || rm -f ~/.anyrc
fi

# dein.vim
# Not via dein-installer.vim, which prompts interactively and overwrites ~/.vimrc.
if [ ! -d ~/.cache/dein/repos/github.com/Shougo/dein.vim ]; then
  git clone --depth=1 https://github.com/Shougo/dein.vim \
    ~/.cache/dein/repos/github.com/Shougo/dein.vim
fi

# crit plugin for Antigravity
if command -v agy >/dev/null 2>&1 && [ ! -d ~/.gemini/config/plugins/crit ]; then
  agy plugin install https://github.com/tomasz-tomczyk/crit/tree/main/integrations/claude-code
fi

# Homebrew casks (macOS). `brew bundle` reads ~/Brewfile, which is symlinked
# from home/Brewfile via the [dotfiles] entry in mise/config.macos.toml.
# No --cleanup: mise's brew: backend installs formulae into the same prefix
# and cleanup would remove them since they are not listed in Brewfile.
if [ "$(uname -s)" = "Darwin" ] && [ -f ~/Brewfile ]; then
  if command -v brew >/dev/null; then
    # --no-upgrade keeps this call to installing what is missing; `brew bundle`
    # otherwise upgrades every outdated cask, turning a re-run of `mise
    # bootstrap` into an unasked-for GUI app update. Upgrades are handled below.
    brew bundle --file=~/Brewfile --no-upgrade

    outdated_casks=$(comm -12 \
      <(brew bundle list --cask --file=~/Brewfile | sort) \
      <(brew outdated --cask --quiet | sort))

    if [ -n "$outdated_casks" ]; then
      # A controlling terminal is what makes the prompt answerable; stdin alone
      # is not, since mise runs this hook with its own stdin. MISE_YES (mise's
      # `yes` setting) means the caller already opted out of being asked.
      if [ -z "${MISE_YES:-}" ] && [ -c /dev/tty ] && : 2>/dev/null >/dev/tty; then
        selected_casks=""
        for cask in $outdated_casks; do
          printf 'install-3rdparty: upgrade %s? [y/N]: ' "$cask" >/dev/tty
          read -r reply </dev/tty || reply=""
          case "$reply" in
            [yY]*) selected_casks="$selected_casks $cask" ;;
          esac
        done
        if [ -n "$selected_casks" ]; then
          # shellcheck disable=SC2086  # intentional word splitting into args
          brew upgrade --cask $selected_casks
        fi
      else
        # shellcheck disable=SC2086  # intentional word splitting into args
        brew upgrade --cask $outdated_casks
      fi
    fi
  else
    echo "install-3rdparty: Homebrew not installed; skipping cask bundle." >&2
    echo "install-3rdparty: install it from https://brew.sh then re-run 'mise bootstrap'." >&2
  fi
fi
