#!/usr/bin/env bash
# Linux/macOS port of run.ps1: build + render + export a box-rig creature, then outline / sheet / gif.
# Usage: scripts/run.sh <path/to/creature.py> [all|render|export|video] [outdir]
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$HERE/_env.sh"

creature="$(realpath "${1:?usage: run.sh <creature.py> [mode] [outdir]}")"
mode="${2:-all}"
name="$(sed -nE "s/^NAME\s*=\s*'([^']+)'.*/\1/p" "$creature" | head -1)"
out="${3:-$(dirname "$creature")/out/$name}"

"$BLENDER" -b --factory-startup --python "$HERE/studlib.py" -- "$creature" "$mode" "$out" 2>&1 \
  | grep -E 'STUD_RESULT|WARNING|Traceback|Error|line [0-9]+' || true
if [[ "$mode" != export ]]; then
  stud_py "$HERE/post.py" "$out"
fi
