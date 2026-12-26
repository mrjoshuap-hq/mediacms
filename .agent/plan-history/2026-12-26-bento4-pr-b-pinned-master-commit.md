---
name: Bento4 PR-B pinned master commit
overview: Replace the unverified Bento4 SDK 1-6-0-637 zip from bok.net with a source build of the pinned upstream master commit ebe3afb7, keeping the existing /home/mediacms.io/bento4 install layout.
date: 2026-12-26
todos:
  - id: pin
    content: Add deploy/docker/bento4.pin with the upstream repository URL, commit SHA, and date
    status: completed
  - id: dockerfile
    content: Build Bento4 from the pinned commit in the Docker build-image stage and install bin and utils under /home/mediacms.io/bento4
    status: completed
  - id: parity
    content: Add scripts/assert_bento4_parity.sh and run it in the base image so Compose builds check mp4hls, the CLI tools, and a short HLS smoke package
    status: completed
  - id: notices
    content: Extend NOTICE and docs/en/releases/third-party.md with the GPL-2.0-or-later notice and corresponding source for the pinned commit
    status: completed
isProject: false
---

# Bento4 PR-B: pinned master commit ebe3afb7

- Date: 2026-12-26

## Goal

Replace the prebuilt Bento4 SDK 1-6-0-637 x86_64 zip downloaded from bok.net with Bento4 built from source at the pinned upstream master commit. Keep the install layout `/home/mediacms.io/bento4/{bin,utils}`. Do not change FFmpeg, Python encode commands, HLS settings, or arm64 image support.

## Pins

- Repository: `https://github.com/axiomatic-systems/Bento4.git`
- Commit: `ebe3afb759a9036a2d5fc1c2458d19a74d0e6eb2`
- Date: 2026-12-22
- License: `GPL-2.0-or-later`
- Corresponding source: `https://github.com/axiomatic-systems/Bento4/tree/ebe3afb759a9036a2d5fc1c2458d19a74d0e6eb2`

## Work

1. Record the pin in `deploy/docker/bento4.pin`.
2. In the `build-image` stage, install git, cmake, g++, make, and ca-certificates. Fetch the exact pinned commit, verify `HEAD`, build with CMake Release, install the built executables into `/home/mediacms.io/bento4/bin/`, copy `Source/Python/utils` into `/home/mediacms.io/bento4/utils/`, and install the Python wrapper scripts including `mp4hls`. Fail the build if `bin/mp4hls`, `bin/mp42hls`, `bin/mp4info`, `bin/mp4dump`, or `utils/mp4-hls.py` is missing or not executable. Do not ship `docs/`.
3. Keep `COPY --from=build-image /home/mediacms.io/bento4 /home/mediacms.io/bento4` in `base`. Run `scripts/assert_bento4_parity.sh` so `docker compose -f docker-compose-dev.yaml build` checks `mp4hls --help`, the CLI tools, and a 4-second H.264/AAC HLS smoke package.
4. Publish the GPL-2.0-or-later notice and corresponding-source location in `NOTICE` and `docs/en/releases/third-party.md`.
5. Update remaining install notes that still described Bento4 as an x86_64 SDK zip so they match the source-built packaging.

## Out of scope

- FFmpeg
- Python, `MP4HLS_COMMAND`, HLS settings, or segment duration
- `deploy/docker/local_settings.py`, OpenShift manifests, or GitHub workflows
- Multi-arch or arm64 MediaCMS images
