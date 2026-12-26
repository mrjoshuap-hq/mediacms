---
name: FFmpeg PR-A self-build 8.1.4
overview: Replace donor FFmpeg 7.0.2 binaries in the MediaCMS Dockerfile with the pinned linux/amd64 8.1.4-build5 GPLv3 self-build, including qt-faststart, and record the GPL corresponding-source offer.
date: 2026-12-26
todos:
  - id: pin
    content: Add deploy/docker/ffmpeg.pin with version, image digests, release URL, and binary checksums
    status: completed
  - id: dockerfile
    content: Copy ffmpeg, ffprobe, and qt-faststart from the pinned scratch image and verify checksums during the build
    status: completed
  - id: parity
    content: Add scripts/assert_ffmpeg_parity.sh and run it in the base image so Compose builds enforce codec and muxer parity
    status: completed
  - id: notices
    content: Add NOTICE and docs/en/releases/third-party.md with the GPL-3.0-or-later notice and corresponding-source offer
    status: completed
isProject: false
---

# FFmpeg PR-A: pinned 8.1.4-build5 self-build

- Date: 2026-12-26

## Goal

Replace the FFmpeg 7.0.2 binaries copied from `mediacms/mediacms:7.2.0` with the publicly pullable `ffmpeg-8.1.4-build5` GPLv3 static self-build for linux/amd64. Copy `qt-faststart` from the same self-build and remove the 7.2.0 donor image. Do not change Bento4, Python encode commands, GPU encoders, or arm64 image support.

## Pins

- Binary image: `ghcr.io/mrjoshuap-hq/ffmpeg-static:ffmpeg-8.1.4-build5-linux-amd64@sha256:fd6cb90bbdf42c507a0409d11ad6e90c1b2cddd17f7d7683c0c106976f44131e`
- Corresponding-source image: `ghcr.io/mrjoshuap-hq/ffmpeg-static:ffmpeg-8.1.4-build5-linux-amd64-source@sha256:856a1bec6dba6bfcbd631ec272179faab6f5c4fa533d2521060ce320f320c173`
- Release: `https://github.com/mrjoshuap-hq/ffmpeg-static/releases/tag/ffmpeg-8.1.4-build5`
- `/ffmpeg` SHA-256: `4277b7290a25329279528b443a7b6b193a943d3d4bf4017a5bc5cd66dfc4204c`
- `/ffprobe` SHA-256: `e9406d1f55df97a839261cc7b97b1c0eb8ba1ff16c9666f549126841dc109e20`
- `/qt-faststart` SHA-256: `a5cfc2dafa19603cf97205574dc1db6a0108c19053e802f0f46739bd1e7c1530`

## Work

1. Record the pin in `deploy/docker/ffmpeg.pin`.
2. Add a `ffmpeg-bin` stage in `Dockerfile`. Copy `/ffmpeg`, `/ffprobe`, and `/qt-faststart` into `/usr/local/bin/`. Fail the build if the copied binaries do not match `ffmpeg.pin` and the image `/SHA256SUMS`.
3. Run `scripts/assert_ffmpeg_parity.sh` in the `base` stage so `docker compose -f docker-compose-dev.yaml build` checks version 8.1.4, GPL version 3, required encoders, muxers, the concat demuxer, required filters, and `qt-faststart`.
4. Publish the GPL-3.0-or-later notice and corresponding-source offer in `NOTICE` and `docs/en/releases/third-party.md`.

## Out of scope

- Bento4
- Python, preset, profile, encoder-mapping, or command-line changes
- GPU or hardware-encoder work
- Multi-arch or arm64 MediaCMS images
