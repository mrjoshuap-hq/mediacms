---
name: FFmpeg PR-A self-build 8.1.4
overview: Replace donor FFmpeg 7.0.2 binaries in the MediaCMS Dockerfile with the pinned linux/amd64 8.1.4-build4 GPLv3 self-build, and record the GPL corresponding-source offer.
date: 2026-12-26
todos:
  - id: pin
    content: Add deploy/docker/ffmpeg.pin with version, image digests, release URL, and binary checksums
    status: completed
  - id: dockerfile
    content: Copy ffmpeg and ffprobe from the pinned scratch image, keep qt-faststart from the donor image, and verify checksums during the build
    status: completed
  - id: parity
    content: Add scripts/assert_ffmpeg_parity.sh and run it in the base image so Compose builds enforce codec and muxer parity
    status: completed
  - id: notices
    content: Add NOTICE and docs/en/releases/third-party.md with the GPL-3.0-or-later notice and corresponding-source offer
    status: completed
isProject: false
---

# FFmpeg PR-A: pinned 8.1.4-build4 self-build

- Date: 2026-12-26

## Goal

Replace the FFmpeg 7.0.2 binaries copied from `mediacms/mediacms:7.2.0` with the publicly pullable `ffmpeg-8.1.4-build4` GPLv3 static self-build for linux/amd64. Keep `qt-faststart` from the existing donor image. Do not change Bento4, Python encode commands, GPU encoders, or arm64 image support.

## Pins

- Binary image: `ghcr.io/mrjoshuap-hq/ffmpeg-static:ffmpeg-8.1.4-build4-linux-amd64@sha256:9d8214a04e0b6d95678b02f7d304250466e55b418332d0b33b0305b4974e072b`
- Corresponding-source image: `ghcr.io/mrjoshuap-hq/ffmpeg-static:ffmpeg-8.1.4-build4-linux-amd64-source@sha256:0747748da86774ec4ddc3ac28a8261f9d24cea9a06eee0ebaf1c07faf2654102`
- Release: `https://github.com/mrjoshuap-hq/ffmpeg-static/releases/tag/ffmpeg-8.1.4-build4`
- `/ffmpeg` SHA-256: `b5a171bce3e230f8ff867d275a2f2026889355966580ae36d4f4fac0b0cc598f`
- `/ffprobe` SHA-256: `b72438dcae1d6cf4e33afa178cbd6a1b6e6c0c9144953d25e79d5263a74f07a2`

## Work

1. Record the pin in `deploy/docker/ffmpeg.pin`.
2. Add a `ffmpeg-bin` stage in `Dockerfile`. Copy `/ffmpeg` and `/ffprobe` into `/usr/local/bin/`. Keep a separate `COPY --from=` line for `qt-faststart`. Fail the build if the copied binaries do not match `ffmpeg.pin` and the image `/SHA256SUMS`.
3. Run `scripts/assert_ffmpeg_parity.sh` in the `base` stage so `docker compose -f docker-compose-dev.yaml build` checks version 8.1.4, GPL version 3, required encoders, muxers, the concat demuxer, required filters, and `qt-faststart`.
4. Publish the GPL-3.0-or-later notice and corresponding-source offer in `NOTICE` and `docs/en/releases/third-party.md`.

## Out of scope

- Bento4
- Python, preset, profile, encoder-mapping, or command-line changes
- GPU or hardware-encoder work
- Multi-arch or arm64 MediaCMS images
