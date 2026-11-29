#!/usr/bin/env bash
# Linux/macOS port of run_brick.ps1: build + render a brick-pipeline model, then outline/glow post and a contact sheet.
# Usage: scripts/run_brick.sh <path/to/model.py> [view names...]   (no views = all views)
# Output: <model folder>/out_<model name>/ -> <ID>.blend, render/*.png, render/*_fx.png, sheet.png
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$HERE/_env.sh"

model="$(realpath "${1:?usage: run_brick.sh <model.py> [views...]}")"
shift
out="$(dirname "$model")/out_$(basename "$model" .py)"

"$BLENDER" -b --factory-startup --python "$model" -- render "$@" 2>&1 \
  | grep -E 'VOX_OK|PALETTE|BL_OK|RIG_|Traceback|Error|line [0-9]+' || true
if grep -q '^# GLOW: strong' "$model"; then export GLOW_STRONG=1; else unset GLOW_STRONG; fi
stud_py "$HERE/post_glow.py" "$out/render"
stud_py "$HERE/brick_sheet.py" "$out/render" "$out/sheet.png"
