#!/usr/bin/env bash
# Installs headless Blender 4.5 LTS (studlib needs the 4.4+ slotted-actions API) (Linux x64) into /opt/blender. Idempotent.
set -euo pipefail
VER="${BLENDER_VERSION:-4.5.3}"
DIR="/opt/blender/blender-$VER-linux-x64"
if [[ -x "$DIR/blender" ]]; then
  echo "$DIR/blender"
  exit 0
fi
mkdir -p /opt/blender
curl -sSfL "https://download.blender.org/release/Blender${VER%.*}/blender-$VER-linux-x64.tar.xz" | tar -xJ -C /opt/blender
# Headless Blender still links a few X/GL libs.
if command -v apt-get >/dev/null && ! "$DIR/blender" --version >/dev/null 2>&1; then
  apt-get install -y -qq libxi6 libxxf86vm1 libxfixes3 libxrender1 libxkbcommon0 libsm6 libgl1 libegl1 >/dev/null
fi
"$DIR/blender" --version | head -1
