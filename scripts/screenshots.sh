#!/usr/bin/env bash
# Take screenshots of the bar per preset, dark (kanagawa-wave) and light
# (kanagawa-lotus) from the kanagawa plugin
# (https://github.com/kanagawa-community/wezterm):
# .github/assets/presets/{dark,light}/<preset>.png.
#
# Needs KDE Plasma (spectacle) and wezterm; oxipng is used when installed.
# Run it from a session you leave alone: each shot opens a window that must
# keep the focus until it is captured.
#
#   scripts/screenshots.sh                 # every preset
#   scripts/screenshots.sh pure bubbles    # only these
#   scripts/screenshots.sh --showcase      # every showcase scene
#   scripts/screenshots.sh badges notice   # only these scenes
#
# Showcase scenes (tabs, badges, progress, notices in a live session; see
# `scenes` in screenshot.wezterm.lua) go to
# .github/assets/showcase/{dark,light}/<scene>.png, drawn with the preset in
# MOSAIC_SHOWCASE_PRESET (powerline). They run nvim, gitui, top and yazi.
#
# Settings (environment): MOSAIC_FONT ("FiraCode Nerd Font"), MOSAIC_FONT_SIZE
# (16), MOSAIC_COLS (140), MOSAIC_CWD (home), MOSAIC_DELAY (seconds to wait for
# the window, default 5).
#
# The shot is the bar row of the window at its real pixel size (the window is
# the bar plus one row, so the bar is its top half). Large text keeps it sharp when
# the readme shows it at half width (`<img width="830">`).
set -euo pipefail

repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
out="$repo/.github/assets/presets"
delay=${MOSAIC_DELAY:-5}

for tool in wezterm spectacle; do
  command -v "$tool" >/dev/null || { echo "missing: $tool" >&2; exit 1; }
done

scenes=(programs rules icons badges progress notice mix-group mix-module)
if [ "${1-}" = --showcase ]; then
  presets=("${scenes[@]}")
elif [ $# -gt 0 ]; then
  presets=("$@")
else
  presets=("$repo"/plugin/mosaic/presets/*.lua)
  presets=("${presets[@]##*/}")
  presets=("${presets[@]%.lua}")
fi

showcase="$repo/.github/assets/showcase"
mkdir -p "$out/dark" "$out/light" "$showcase/dark" "$showcase/light"
export MOSAIC_REPO="$repo"

shoot() { # name kanagawa-scheme subfolder
  local tmp w h ok='' preset=$1 scene='' dir=$out rows=1 wait=$delay
  if [ ! -f "$repo/plugin/mosaic/presets/$1.lua" ]; then
    scene=$1 preset=${MOSAIC_SHOWCASE_PRESET:-powerline} dir=$showcase
    # Full-screen programs quit in a small terminal (top and gitui need room).
    # Inactive tabs redraw rarely: give their process names time to show.
    case $1 in programs | rules | icons) rows=30 wait=$((delay + 4)) ;; esac
  fi
  tmp=$(mktemp --suffix=.png)
  for attempt in 1 2 3; do
    MOSAIC_PRESET=$preset MOSAIC_SCENE=$scene MOSAIC_ROWS=$rows MOSAIC_KANAGAWA=$2 \
      wezterm --config-file "$repo/scripts/screenshot.wezterm.lua" start --always-new-process &
    local pid=$!
    sleep "$wait"
    spectacle --activewindow --background --nonotify --output "$tmp"
    kill "$pid" 2>/dev/null || true
    wait "$pid" 2>/dev/null || true
    # The bar is one row of rows + 1: a wide strip. Anything taller is some
    # other window that had the focus (KDE may refuse it to the new one), so
    # it is dropped without being kept.
    read -r w h <<<"$(magick identify -format '%w %h' "$tmp")"
    if [ $((h * 20)) -lt $((w * (rows + 1))) ]; then
      ok=1
      break
    fi
    echo "$3/$1: wrong window captured (attempt $attempt), retrying" >&2
  done
  if [ -n "$ok" ]; then
    magick "$tmp" -gravity North -crop "${w}x$((h / (rows + 1)))+0+0" +repage "$dir/$3/$1.png"
    command -v oxipng >/dev/null && oxipng -q -o4 --strip all "$dir/$3/$1.png"
    echo "$dir/$3/$1.png"
  fi
  rm -f "$tmp"
  [ -n "$ok" ] || { echo "$3/$1: never got the focus; click away and rerun" >&2; exit 1; }
}

for preset in "${presets[@]}"; do
  shoot "$preset" wave dark
  shoot "$preset" lotus light
done
