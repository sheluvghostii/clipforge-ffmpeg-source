# Base image for building the FFmpeg distribution shipped with ClipForge.
#
# Provides the compiler toolchain, autotools/assemblers, and the codec
# development libraries required to build FFmpeg from source. The FFmpeg
# source itself is fetched and compiled by scripts/build-ffmpeg.sh during the
# environment's install phase (after the repository is checked out).
FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        # toolchain + build system
        build-essential \
        clang \
        make \
        cmake \
        pkg-config \
        autoconf \
        automake \
        libtool \
        nasm \
        yasm \
        # fetch/extract source archives
        git \
        curl \
        wget \
        ca-certificates \
        xz-utils \
        # TLS (GPL-compatible) + compression
        libgnutls28-dev \
        zlib1g-dev \
        # video codecs
        libx264-dev \
        libx265-dev \
        libnuma-dev \
        libvpx-dev \
        libdav1d-dev \
        # audio codecs
        libmp3lame-dev \
        libopus-dev \
        libvorbis-dev \
        # subtitles / text rendering
        libass-dev \
        libfreetype6-dev \
        libfontconfig1-dev \
        libfribidi-dev \
    && rm -rf /var/lib/apt/lists/*

# The Ubuntu 24.04 image ships a non-root "ubuntu" user (uid 1000); create it
# defensively in case a future base image drops it.
RUN id ubuntu >/dev/null 2>&1 || useradd -m -u 1000 -s /bin/bash ubuntu

USER ubuntu
