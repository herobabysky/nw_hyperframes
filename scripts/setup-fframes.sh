#!/bin/bash
# Installs fframes (https://github.com/dmtrKovalenko/fframes, MIT): the Rust video framework
# behind the /fframes-video skill. Run it before the first fframes build in a session.
# It is not run at session start, because it takes a few minutes. Safe to run again.
#
# Why this script and not just `cargo install cargo-fframes`:
# - cargo-fframes needs a newer Rust than the container ships (it uses Option::map_or_default).
# - The prebuilt FFmpeg links against x264 build 163, but Ubuntu 24.04 ships 164, so the link
#   fails. Building FFmpeg from source against the system x264 fixes it: export FFMPEG_FORCE_BUILD=1
#   for every fframes `cargo build` / `cargo run` (the first build takes about 10-20 minutes).
# - There is no GPU in cloud sessions: create projects with `--backend cpu` (no preview window).
set -euo pipefail

pkgs="yasm nasm libx264-dev libx265-dev libopus-dev libclang-dev clang ninja-build libvpx-dev libasound2-dev pkg-config"
if ! dpkg -s $pkgs >/dev/null 2>&1; then
  SUDO=$([ "$(id -u)" = 0 ] && echo "" || echo sudo)
  $SUDO apt-get install -y -q $pkgs >/dev/null 2>&1 || { $SUDO apt-get update -q >/dev/null && $SUDO apt-get install -y -q $pkgs >/dev/null; }
fi

if ! cargo install --list | grep -q '^cargo-fframes '; then
  cargo install --locked cargo-fframes >/dev/null 2>&1 || { rustup update stable >/dev/null 2>&1 && cargo install --locked cargo-fframes; }
fi

echo "fframes ready: $(cargo fframes --version 2>/dev/null || echo cargo-fframes)"
echo "remember: export FFMPEG_FORCE_BUILD=1 before building a project; use --backend cpu without a GPU"
