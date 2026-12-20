#!/bin/bash
# Sets up a new machine: installs mise, clones this repo, links ~/.config/mise
# to it and runs `mise bootstrap`. Idempotent, so it can be re-run at any time.
#
# Usage: setup.sh [clone-path]
#   clone-path defaults to the clone this script runs from, or ~/.dotfiles
#   when the script is piped from curl. DOTFILES_REPO overrides the clone URL.
set -eu

repo_url=${DOTFILES_REPO:-git@github.com:amaya382/dotfiles.git}

script_path=${BASH_SOURCE[0]:-}
if [ -f "$script_path" ] && [ -f "$(dirname "$script_path")/mise/config.toml" ]; then
  default_dir=$(cd "$(dirname "$script_path")" && pwd)
else
  default_dir=$HOME/.dotfiles
fi
dotfiles_dir=${1:-$default_dir}
case $dotfiles_dir in
  /*) ;;
  *) dotfiles_dir=$PWD/$dotfiles_dir ;;
esac

export PATH=$HOME/.local/bin:$PATH
if ! command -v mise >/dev/null 2>&1; then
  curl -fsSL https://mise.run | sh
fi

if [ ! -e "$dotfiles_dir" ]; then
  git clone "$repo_url" "$dotfiles_dir"
elif [ ! -f "$dotfiles_dir/mise/config.toml" ]; then
  echo "error: $dotfiles_dir exists but is not a clone of the dotfiles repo" >&2
  exit 1
fi

mkdir -p "$HOME/.config"
link=$HOME/.config/mise
if [ -L "$link" ] && [ "$(readlink "$link")" = "$dotfiles_dir/mise" ]; then
  :
elif [ -e "$link" ] || [ -L "$link" ]; then
  echo "error: $link already exists and does not point to $dotfiles_dir/mise; move it away and re-run" >&2
  exit 1
else
  ln -sn "$dotfiles_dir/mise" "$link"
fi

mise trust "$link/config.toml"
mise bootstrap --yes
