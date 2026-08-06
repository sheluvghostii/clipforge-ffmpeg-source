#!/usr/bin/env bash
#
# Build materials for the FFmpeg distribution shipped with ClipForge.
#
# Downloads a pinned FFmpeg source release, verifies its integrity, configures
# it with the codec set ClipForge relies on, and builds/installs it into a
# local prefix. The script is idempotent: re-running it reuses a verified
# source archive and skips the build when the target version is already
# installed (pass FORCE=1 to rebuild).
#
# Configuration (all overridable via environment variables):
#   FFMPEG_VERSION  FFmpeg release to build           (default: 7.1.2)
#   PREFIX          install prefix                     (default: <repo>/dist)
#   BUILD_DIR       scratch build directory            (default: <repo>/build)
#   JOBS            parallel make jobs                 (default: nproc)
#   FORCE           set to 1 to force a clean rebuild  (default: unset)
#
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

FFMPEG_VERSION="${FFMPEG_VERSION:-7.1.2}"
PREFIX="${PREFIX:-$REPO_ROOT/dist}"
BUILD_DIR="${BUILD_DIR:-$REPO_ROOT/build}"
JOBS="${JOBS:-$(nproc)}"

# Pinned SHA-256 checksums for supported release tarballs.
declare -A FFMPEG_SHA256=(
  ["7.1.2"]="089bc60fb59d6aecc5d994ff530fd0dcb3ee39aa55867849a2bbc4e555f9c304"
)

SRC_DIR="$BUILD_DIR/src"
TARBALL="ffmpeg-$FFMPEG_VERSION.tar.xz"
TARBALL_PATH="$SRC_DIR/$TARBALL"
EXTRACT_DIR="$SRC_DIR/ffmpeg-$FFMPEG_VERSION"
DOWNLOAD_URL="https://ffmpeg.org/releases/$TARBALL"

log() { printf '\n\033[1;34m==>\033[0m %s\n' "$*"; }

verify_checksum() {
  local expected="${FFMPEG_SHA256[$FFMPEG_VERSION]:-}"
  if [[ -z "$expected" ]]; then
    echo "ERROR: no pinned checksum for FFmpeg $FFMPEG_VERSION" >&2
    echo "       add its sha256 to FFMPEG_SHA256 in $0" >&2
    exit 1
  fi
  echo "$expected  $TARBALL_PATH" | sha256sum --check --status
}

# Skip the (expensive) build when the desired version is already installed.
if [[ -z "${FORCE:-}" && -x "$PREFIX/bin/ffmpeg" ]]; then
  installed="$("$PREFIX/bin/ffmpeg" -version 2>/dev/null | head -1 || true)"
  if [[ "$installed" == *"ffmpeg version $FFMPEG_VERSION"* || "$installed" == *"ffmpeg version n$FFMPEG_VERSION"* ]]; then
    log "FFmpeg $FFMPEG_VERSION already installed at $PREFIX (set FORCE=1 to rebuild)"
    "$PREFIX/bin/ffmpeg" -version | head -1
    exit 0
  fi
fi

mkdir -p "$SRC_DIR"

log "Fetching FFmpeg $FFMPEG_VERSION source"
if [[ -f "$TARBALL_PATH" ]] && verify_checksum; then
  echo "Reusing verified archive: $TARBALL_PATH"
else
  curl -fSL --retry 3 --retry-delay 2 -o "$TARBALL_PATH" "$DOWNLOAD_URL"
  verify_checksum
  echo "Checksum verified."
fi

log "Extracting source"
rm -rf "$EXTRACT_DIR"
tar -C "$SRC_DIR" -xf "$TARBALL_PATH"

log "Configuring (prefix: $PREFIX)"
cd "$EXTRACT_DIR"
./configure \
  --prefix="$PREFIX" \
  --enable-gpl \
  --enable-version3 \
  --enable-gnutls \
  --enable-libx264 \
  --enable-libx265 \
  --enable-libvpx \
  --enable-libmp3lame \
  --enable-libopus \
  --enable-libvorbis \
  --enable-libdav1d \
  --enable-libass \
  --enable-libfreetype \
  --enable-libfontconfig \
  --enable-libfribidi \
  --enable-zlib \
  --disable-debug \
  --disable-doc

log "Building with $JOBS job(s)"
make -j"$JOBS"

log "Installing to $PREFIX"
make install

log "Done. FFmpeg $FFMPEG_VERSION installed:"
"$PREFIX/bin/ffmpeg" -version | head -1
echo "Binaries: $PREFIX/bin"
