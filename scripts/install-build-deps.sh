#!/usr/bin/env bash
#
# Install the system packages required to build the FFmpeg distribution
# shipped with ClipForge: the compiler toolchain, autotools/assemblers, and
# the codec development libraries FFmpeg links against.
#
# Idempotent: apt-get install is safe to re-run. Uses sudo when not already
# root. Targets Debian/Ubuntu (the Cloud Agent base image).
#
set -euo pipefail

PACKAGES=(
  # toolchain + build system
  build-essential
  clang
  make
  cmake
  pkg-config
  autoconf
  automake
  libtool
  nasm
  yasm
  # fetch/extract source archives
  git
  curl
  wget
  ca-certificates
  xz-utils
  # TLS (GPL-compatible) + compression
  libgnutls28-dev
  zlib1g-dev
  # video codecs
  libx264-dev
  libx265-dev
  libnuma-dev
  libvpx-dev
  libdav1d-dev
  # audio codecs
  libmp3lame-dev
  libopus-dev
  libvorbis-dev
  # subtitles / text rendering
  libass-dev
  libfreetype6-dev
  libfontconfig1-dev
  libfribidi-dev
)

if [[ "$(id -u)" -eq 0 ]]; then
  SUDO=""
elif command -v sudo >/dev/null 2>&1; then
  SUDO="sudo"
else
  echo "ERROR: need root or sudo to install system packages" >&2
  exit 1
fi

echo "==> Installing FFmpeg build dependencies (${#PACKAGES[@]} packages)"
export DEBIAN_FRONTEND=noninteractive
$SUDO apt-get update -qq
$SUDO apt-get install -y --no-install-recommends "${PACKAGES[@]}"
echo "==> Build dependencies installed"
