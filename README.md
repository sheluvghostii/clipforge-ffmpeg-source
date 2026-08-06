# clipforge-ffmpeg-source

Corresponding source archives and build materials for FFmpeg distributed with ClipForge.

## Building FFmpeg

The build materials fetch a pinned, checksum-verified FFmpeg source release and
compile it with the codec set ClipForge relies on (H.264/x264, HEVC/x265, VP9,
AV1/dav1d, MP3/LAME, Opus, Vorbis, subtitles via libass).

```sh
# 1. Install the system build toolchain and codec dev libraries (Debian/Ubuntu)
bash scripts/install-build-deps.sh

# 2. Fetch, verify, configure, build, and install FFmpeg into ./dist
bash scripts/build-ffmpeg.sh

# 3. Use the built binaries
./dist/bin/ffmpeg -version
```

Configuration is via environment variables (see the top of
`scripts/build-ffmpeg.sh`): `FFMPEG_VERSION`, `PREFIX`, `BUILD_DIR`, `JOBS`, and
`FORCE`. Build output lands in `dist/` (git-ignored).

## Cloud Agent environment

`.cursor/environment.json` runs both scripts during the environment's install
phase, so Cursor Cloud Agents boot with a ready-to-use FFmpeg build.
