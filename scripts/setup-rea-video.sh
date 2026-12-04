#!/bin/bash
# Installs the rea-video CLI (https://github.com/JuneYaooo/rea-video, Apache-2.0), used by the
# /rea-video skill to reverse-engineer a reference video shot by shot. Safe to run again.
# Models (~220 MB) download from GitHub on the first decompose and are cached in ~/.cache/rea-video.
set -euo pipefail
V="$HOME/.local/share/rea-video/venv"
if [ ! -x "$V/bin/rea-video" ]; then
  python3 -m venv "$V"
  "$V/bin/pip" install -q "rea-video[ocr,asr] @ git+https://github.com/JuneYaooo/rea-video"
fi
mkdir -p "$HOME/.local/bin" && ln -sf "$V/bin/rea-video" "$HOME/.local/bin/rea-video"
echo "rea-video ready: ~/.local/bin/rea-video"
