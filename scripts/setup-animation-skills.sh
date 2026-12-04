#!/bin/bash
# Sets up tools/animation-skills/kit (the 11 animation skills: /graph, /map-route, /minecraft ...)
# so it works in this repo's cloud sessions as well as on a laptop. Safe to run again.
# Use this instead of the upstream kit/setup.sh. That script fetches GSAP from cdnjs and
# downloads Playwright's own Chromium, and the cloud network policy blocks both.
#
#   scripts/setup-animation-skills.sh           # quick skills + the two 3D engines' stills/renders
#   scripts/setup-animation-skills.sh --voice   # also the free local voice (~1 GB, for /stick-figure, /zach-d-films)
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
KIT="$ROOT/tools/animation-skills/kit"

[ -d "$KIT/node_modules/three" ] || (cd "$KIT" && npm install --silent --no-audit --no-fund >/dev/null 2>&1)

if [ ! -s "$KIT/vendor/gsap.min.js" ]; then
  tmp=$(mktemp -d)
  (cd "$tmp" && npm pack gsap@3.12.5 --silent >/dev/null && tar xzf gsap-3.12.5.tgz)
  mkdir -p "$KIT/vendor" && cp "$tmp/package/dist/gsap.min.js" "$KIT/vendor/"
  rm -rf "$tmp"
fi

# Cloud container: use the preinstalled Playwright, which already has a matching Chromium.
# Never run `playwright install` here.
if [ "${CLAUDE_CODE_REMOTE:-}" = "true" ]; then
  G=$(npm root -g)
  for p in playwright playwright-core; do
    if [ -d "$G/$p" ] && [ ! -L "$KIT/node_modules/$p" ]; then
      rm -rf "$KIT/node_modules/$p" && ln -s "$G/$p" "$KIT/node_modules/$p"
    fi
  done
elif [ ! -d "$HOME/.cache/ms-playwright" ] && [ ! -d "$HOME/Library/Caches/ms-playwright" ]; then
  (cd "$KIT" && npx --yes playwright install chromium >/dev/null)
fi

if [ "${1:-}" = "--voice" ]; then
  # Same steps as the upstream kit/setup.sh --voice: a venv with Kokoro (voice) and Parakeet (word timings).
  [ -x "$KIT/.venv/bin/python" ] || python3 -m venv "$KIT/.venv"
  "$KIT/.venv/bin/python" -m pip install -q --upgrade pip
  "$KIT/.venv/bin/python" -m pip install -q numpy scipy soundfile kokoro-onnx sherpa-onnx
  M="$KIT/models"; mkdir -p "$M"
  R=https://github.com/thewh1teagle/kokoro-onnx/releases/download/model-files-v1.0
  [ -s "$M/kokoro-v1.0.onnx" ] || curl -fL -o "$M/kokoro-v1.0.onnx" "$R/kokoro-v1.0.onnx"
  [ -s "$M/voices-v1.0.bin" ] || curl -fL -o "$M/voices-v1.0.bin" "$R/voices-v1.0.bin"
  if ! ls -d "$M"/sherpa-onnx-nemo-parakeet* >/dev/null 2>&1; then
    curl -fL -o "$M/p.tar.bz2" https://github.com/k2-fsa/sherpa-onnx/releases/download/asr-models/sherpa-onnx-nemo-parakeet-tdt-0.6b-v2-int8.tar.bz2
    (cd "$M" && tar xjf p.tar.bz2 && rm p.tar.bz2)
  fi
fi
echo "animation skills ready"
