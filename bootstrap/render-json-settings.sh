#!/bin/bash
set -euo pipefail

if [ "$#" -ne 4 ]; then
  echo "usage: render-json-settings.sh <base> <live> <overlay> <snapshot>" >&2
  exit 1
fi

base=$1
live=$2
overlay=$3
snapshot=$4

export PATH="$PATH:/home/linuxbrew/.linuxbrew/bin:/opt/homebrew/bin:/usr/local/bin"

# mise renders templates while planning, before jq is installed; with nothing rendered yet the base alone is the result.
if ! command -v jq >/dev/null; then
  if [ -e "$snapshot" ] || { [ -e "$overlay" ] && [ "$(tr -d ' \t\n' <"$overlay")" != "{}" ]; }; then
    echo "render-json-settings: jq not found" >&2
    exit 1
  fi
  cat "$base"
  exit 0
fi

jq_lib='
def union(a; b): a + (b - a);
def merge(a; b):
  reduce (b | keys_unsorted[]) as $k (a;
    if   (a[$k] | type) == "object" and (b[$k] | type) == "object"
    then .[$k] = merge(a[$k]; b[$k])
    elif (a[$k] | type) == "array"  and (b[$k] | type) == "array"
    then .[$k] = union(a[$k]; b[$k])
    else .[$k] = b[$k]
    end);
def delta(old; new):
  reduce (new | keys_unsorted[]) as $k ({};
    if   old[$k] == new[$k]
    then .
    elif (old[$k] | type) == "object" and (new[$k] | type) == "object"
    then .[$k] = delta(old[$k]; new[$k])
    elif (old[$k] | type) == "array"  and (new[$k] | type) == "array"
    then (new[$k] - old[$k]) as $added
         | if ($added | length) == 0 then . else .[$k] = $added end
    else .[$k] = new[$k]
    end);
'

valid_json() { [ -f "$1" ] && [ ! -L "$1" ] && jq -e . "$1" >/dev/null 2>&1; }

die() { echo "render-json-settings: $1" >&2; exit 1; }

# Bail out before rendering so the snapshot is never updated while the overlay is stale.
write_overlay() { mv "$overlay.tmp" "$overlay" 2>/dev/null || die "cannot write $overlay"; }

mkdir -p "$(dirname "$overlay")"

touch "$overlay.tmp" 2>/dev/null ||
  die "cannot write $overlay — run this from a plain terminal, not from inside a sandboxed agent session"

if ! valid_json "$overlay"; then
  printf '{}\n' >"$overlay.tmp"
  write_overlay
fi

if valid_json "$snapshot" && valid_json "$live"; then
  jq -n \
    --slurpfile snapshot "$snapshot" --slurpfile live "$live" --slurpfile overlay "$overlay" \
    "$jq_lib"'merge($overlay[0]; delta($snapshot[0]; $live[0]))' >"$overlay.tmp"
  write_overlay
fi

jq -n --slurpfile base "$base" --slurpfile overlay "$overlay" \
  "$jq_lib"'merge($base[0]; $overlay[0])' | tee "$snapshot.tmp"
mv "$snapshot.tmp" "$snapshot"
