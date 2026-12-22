#!/bin/bash
set -euo pipefail

script_dir=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$script_dir/.." && pwd)

exec "$script_dir/render-json-settings.sh" \
  "$repo/home/.claude/settings.base.json" \
  "$HOME/.claude/settings.json" \
  "$HOME/.claude/settings.local.json" \
  "$HOME/.claude/.settings.rendered.json"
