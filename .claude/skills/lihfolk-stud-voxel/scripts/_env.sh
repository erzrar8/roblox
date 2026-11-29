# Shared setup for run.sh / run_brick.sh. Sourced, not executed.
# Blender: $BLENDER_EXE, else `blender` on PATH, else the newest /opt/blender/*/blender.
BLENDER="${BLENDER_EXE:-$(command -v blender || true)}"
if [[ -z "$BLENDER" ]]; then
  BLENDER="$(ls -d /opt/blender/*/blender 2>/dev/null | sort -V | tail -1 || true)"
fi
if [[ -z "$BLENDER" || ! -x "$BLENDER" ]]; then
  echo "Blender 4.4+ not found: set BLENDER_EXE or run scripts/install_blender.sh" >&2
  exit 1
fi

# Post-processing needs Pillow + numpy (+ ffmpeg for video mode). Use them if installed, else run through uv.
stud_py() {
  if python3 -c 'import PIL, numpy' 2>/dev/null; then
    python3 "$@"
  elif command -v uv >/dev/null; then
    uv run --quiet --no-project --with pillow --with numpy --with imageio-ffmpeg python "$@"
  else
    echo "Need Python with Pillow + numpy (or uv)" >&2
    return 1
  fi
}
