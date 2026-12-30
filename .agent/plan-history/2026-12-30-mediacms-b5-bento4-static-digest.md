---
name: MediaCMS B5 Bento4 static digest pull
overview: Pull prebuilt Bento4 from the published bento4-static release by digest instead of building Bento4 inside the MediaCMS image, keeping the existing install layout and upstream commit.
date: 2026-12-30
todos:
  - id: pin
    content: Record the amd64 binary image, source image, release URL, and SHA256SUMS hash in deploy/docker/bento4.pin
    status: completed
  - id: dockerfile
    content: Replace the Bento4 build-image stage with a digest-pinned bento4-bin stage and verify copied files at build time
    status: completed
  - id: notices
    content: Update NOTICE and docs/en/releases/third-party.md with the GPL-2.0-or-later notice and corresponding-source locations
    status: completed
isProject: false
---

# MediaCMS B5: pull Bento4 from `bento4-static` by digest

- Date: 2026-12-30

## Goal

Make the MediaCMS container image copy prebuilt Bento4 from the published release `bento4-1.6.0.0-gebe3afb7-build1` of `mrjoshuap-hq/bento4-static`, pinned by digest, instead of compiling Bento4 during every image build. The upstream commit stays `ebe3afb759a9036a2d5fc1c2458d19a74d0e6eb2`, and the install location stays `/home/mediacms.io/bento4/{bin,utils}`. One PR into `mediacms-next`.

## Facts

### MediaCMS baseline

- `mediacms-next` head: `ea7219cca3b96eac737489880a35e6329f8be2dd`. The only Dockerfile is the root `Dockerfile`.
- **FFmpeg pin pattern:** [mediacms#157](https://github.com/mrjoshuap-hq/mediacms/pull/157), merged Dec 26, 2026, `972faa5`. `Dockerfile:1` is `FROM ghcr.io/mrjoshuap-hq/ffmpeg-static:ffmpeg-8.1.4-build5-linux-amd64@sha256:fd6cb90bbdf42c507a0409d11ad6e90c1b2cddd17f7d7683c0c106976f44131e AS ffmpeg-bin`. Lines 100–113 copy its files, check each copied binary with `sha256sum -c` against hashes in `deploy/docker/ffmpeg.pin`, cross-check the image's `/SHA256SUMS`, and remove the temporary files. The pin file records both the binary and the paired `-source` image as `<image>:<tag>@sha256:<digest>`. These pins are literal values, not `ARG`s. `NOTICE` and `docs/en/releases/third-party.md` carry the license and source information.
- **Bento4 source-build pin:** [mediacms#158](https://github.com/mrjoshuap-hq/mediacms/pull/158), merged Dec 26, 2026, `ea7219c`. The `build-image` stage (`Dockerfile:3-36`, `python:3.13.16-slim-trixie`) installs `git cmake g++ make ca-certificates`, fetches `BENTO4_COMMIT` from `deploy/docker/bento4.pin`, checks the commit, builds with CMake, and installs tools, Python scripts and wrappers. Line 114 copies the result: `COPY --from=build-image /home/mediacms.io/bento4 /home/mediacms.io/bento4`. Nothing else uses `build-image`.
- `deploy/docker/local_settings.py:41` sets `MP4HLS_COMMAND = "/home/mediacms.io/bento4/bin/mp4hls"`. `files/tasks.py:892-901` (`_run_mp4hls`) runs it with `--segment-duration=4`; `create_hls` uses it.
- `Dockerfile:133-135` runs `scripts/assert_ffmpeg_parity.sh` and `scripts/assert_bento4_parity.sh` during the build. The Bento4 script checks five executable files, the `Bento4 Version` banners of `mp42hls`, `mp4info` and `mp4dump` (exit status 1 without arguments), `mp4hls --help`, and HLS packaging of a 4-second clip.
- CI: `.github/workflows/ci.yml` has `changes`, `pre-commit`, `test`, `frontend` and `ci-gate`. Its `docker` path filter includes `Dockerfile`, and `ci-gate` needs the other four jobs. `test` calls `.github/workflows/python.yml`, which builds `docker-compose-dev.yaml` (target `base`) and runs `TESTING=True` pytest. `ci.yml` is active. `.github/workflows/docker-build-push.yml` builds `base` and `full` on `ubuntu-26.04` with no arm64 platform set. No workflow refers to `build-image`.

### Release and images

- GitHub Release [`bento4-1.6.0.0-gebe3afb7-build1`](https://github.com/mrjoshuap-hq/bento4-static/releases/tag/bento4-1.6.0.0-gebe3afb7-build1): published Dec 30, 2026; `draft: false`, `prerelease: false`, `immutable: true`. The repo is public. The git tag points to `f124604c31b13b054e06e516e151b3b18c731386`.
- Release assets: binary and `-source` `.tar.gz` files for linux-amd64 and linux-arm64, plus `SHA256SUMS`. All four match `SHA256SUMS` and GitHub's asset digests:

```text
8249b6c0a17aaada0ad5ebd25c06d4214a085e596c4822b72a6b5647cf8b4a01  bento4-1.6.0.0-gebe3afb7-build1-linux-amd64.tar.gz
0ddedcbb1c23b0d64a99e41af4a3c21b9c088ddb3922fad7b370670964c1ac49  bento4-1.6.0.0-gebe3afb7-build1-linux-amd64-source.tar.gz
dbc52ff663d697ca563a299ee96b76c3dbc37bd2b75b927f974b4d01d9c253ca  bento4-1.6.0.0-gebe3afb7-build1-linux-arm64.tar.gz
bfc7dceb6fbfabf2ad84af1d6e5dde57c7979d0d19076a7d10f470143d980b7e  bento4-1.6.0.0-gebe3afb7-build1-linux-arm64-source.tar.gz
```

- GHCR package `ghcr.io/mrjoshuap-hq/bento4-static` is public. All four index digests match the release notes.

| Tag | Index digest | Platform manifest |
|---|---|---|
| `bento4-1.6.0.0-gebe3afb7-build1-linux-amd64` | `sha256:5390cc81e2e84717fbf1b64b3d1f0979c34880984926a71013a9291e81937afe` | `linux/amd64`: `sha256:5ce85aa0ce6a14dee18e33026e496e1ef3a43e34f90dcb0af0788a5046346083` |
| `bento4-1.6.0.0-gebe3afb7-build1-linux-amd64-source` | `sha256:2debd8539b33fd0feb85d73332ea5fc0078db407f65c0c830cd8b61b5812f5cb` | `linux/amd64`: `sha256:d120a42960407097c94a2014890eede4d728c03d30b062c8ef4447f54f41afc0` |
| `bento4-1.6.0.0-gebe3afb7-build1-linux-arm64` | `sha256:8806ca57aa94968c8712b9a4143bd7ed04c8d537ed8bf4e38f5ac49a41bff7bb` | `linux/arm64`: `sha256:69f3bc1a7e6dbda5240e57689b09d2ad726c0fed6eb9c3e41283128bb7907ff9` |
| `bento4-1.6.0.0-gebe3afb7-build1-linux-arm64-source` | `sha256:dc3f63b46b74b9ab9950da4600f7cb5df3c9c451bfe56c77510fedee289430dd` | `linux/arm64`: `sha256:1ef252c23249aab05de3d7c7e0dfef2f20ae56ba208cd56a0cfa56d38f1aa60f` |

- **No combined multi-arch tag exists.** `bento4-1.6.0.0-gebe3afb7-build1` and `bento4-1.6.0.0-gebe3afb7-build1-source` both return HTTP 404 on GHCR. Each per-arch tag is an OCI index with one platform manifest and one attestation manifest. This is the same layout used for ffmpeg.
- The GitHub Release is immutable. GHCR tags are protected by the `bento4-static` publishing workflow, which refuses to overwrite existing tags. Digest pinning protects the MediaCMS build even if a GHCR tag later changes.

### Image layout

- Both binary images have `/bin`, `/utils`, `/licenses`, `/BUILDINFO.json`, `/LICENSE`, `/NOTICE` and `/SHA256SUMS`. There is no `/home/mediacms.io/bento4` inside them.
- `/bin`: 26 compiled tools plus the executable wrappers `mp4hls`, `mp4dash` and `mp4dashclone` (29 files). Each wrapper starts with `#! /bin/bash` and runs `python3` on a script under `$BASEDIR/../utils/`. `/utils`: 11 Python files, including executable `mp4-hls.py`. All 14 wrappers and Python files are byte-identical to those in the paired source archive. Both architectures have the same paths and modes. Files are root-owned; no symlinks.
- `/BUILDINFO.json` in all four images names Bento4 commit `ebe3afb759a9036a2d5fc1c2458d19a74d0e6eb2`, build 1, source SHA-256 `b0003aa0015d8962ea3f41b6b10c3a5db2741b21ccfa5954ecb469147db74a23`, and glibc requirement 2.38. Built on Ubuntu 24.04 with the C++ runtime linked statically. The source images' paired tags match their binary tags.
- Internal checksums passed for all four images, and each release tarball's files and modes equal its image. The amd64 image's `/SHA256SUMS` has SHA-256 `3f22b98014f78dcff6327c601eb83ba9e09dc2cdaf128cfd697869370287abea` (46 entries).
- amd64 `bin` + `utils`: 23,200,906 bytes. amd64 `mp4info` prints `MP4 File Info - Version 1.3.4` and `(Bento4 Version 1.6.0.0)`, and dynamically needs only `libm`, `libc` and the dynamic loader. `mp4dash --help` exited 0 on the planning machine.
- Other Python imports: `utils/skm.py` and `utils/wv-request.py` import `requests`, which is already in `requirements.txt` (2.33.0). `utils/mp4-dash-encode.py` imports `pipes`, which was removed in Python 3.13. The previous source-build image already ships these same upstream scripts; MediaCMS HLS does not call them.

## Scope

One PR, one issue, into `mediacms-next`. Title: `build(docker): pull Bento4 from pinned bento4-static build1`. At most about 200 changed lines outside the plan-history copy, counting additions and deletions.

Allowed files only:

| File | Change |
|---|---|
| `Dockerfile` | Only the Bento4 sections: replace `build-image` (current lines 3–36) with the pinned `bento4-bin` stage, replace line 114 with the copies and verification below, and adjust the Bento4 wording of the comment on lines 98–99. |
| `deploy/docker/bento4.pin` | Add the image, source and checksum pins below. |
| `NOTICE` | Update only the Bento4 section. |
| `docs/en/releases/third-party.md` | Update the Bento4 section and the intro sentence describing Bento4. This page is the published source-availability notice. |
| `.agent/plan-history/2026-12-30-mediacms-b5-bento4-static-digest.md`, `INDEX.md`, `manifest.json` | Plan copy and generated index. |

Out of scope:

- No ffmpeg change: the `ffmpeg-bin` stage, its copies, `deploy/docker/ffmpeg.pin`, the ffmpeg notices and `scripts/assert_ffmpeg_parity.sh` stay unchanged.
- No application code, settings, `MP4HLS_COMMAND` or HLS change. Never commit `deploy/docker/local_settings.py`.
- No CI workflow change. None is needed.
- `scripts/assert_bento4_parity.sh` stays unchanged and keeps running in the build.
- Keep the package installs in `base`, including `build-essential`, which builds Python dependencies and is purged afterwards. Remove only the Bento4 stage's own `git cmake g++ make ca-certificates` install.
- No multi-arch MediaCMS image, no change to `deploy/openshift-4.19`, no change to `bento4-static` or `ffmpeg-static`, no publishing, no repository settings, nothing upstream.

Follow-up, separate docs PR: four existing docs say that Docker builds Bento4 from the pinned commit: `docs/en/getting-started/install.md:68`, `docs/en/guides/admin/processing.md:45`, `docs/en/guides/developer/local-dev.md:60` and `docs/en/releases/fixes.md:49`. The upgrade-tips note at `docs/en/releases/upgrade-tips.md:223` is similar.

## Exact change

Remove the whole `build-image` stage and put this named stage after `ffmpeg-bin`:

```dockerfile
FROM ghcr.io/mrjoshuap-hq/bento4-static:bento4-1.6.0.0-gebe3afb7-build1-linux-amd64@sha256:5390cc81e2e84717fbf1b64b3d1f0979c34880984926a71013a9291e81937afe AS bento4-bin
```

Replace current line 114, directly after the unchanged ffmpeg block, with:

```dockerfile
COPY --from=bento4-bin /bin/ /home/mediacms.io/bento4/bin/
COPY --from=bento4-bin /utils/ /home/mediacms.io/bento4/utils/
COPY --from=bento4-bin /licenses/ /usr/share/doc/bento4-static/licenses/
COPY --from=bento4-bin /LICENSE /usr/share/doc/bento4-static/LICENSE
COPY --from=bento4-bin /NOTICE /usr/share/doc/bento4-static/NOTICE
COPY --from=bento4-bin /BUILDINFO.json /tmp/bento4-check/BUILDINFO.json
COPY --from=bento4-bin /SHA256SUMS /tmp/bento4-check/SHA256SUMS
COPY deploy/docker/bento4.pin /tmp/bento4.pin
RUN set -a && . /tmp/bento4.pin && set +a && \
    [ "$(uname -m)" = "x86_64" ] && \
    echo "${BENTO4_SHA256SUMS_SHA256_AMD64}  /tmp/bento4-check/SHA256SUMS" | sha256sum -c - && \
    cd /tmp/bento4-check && \
    ln -s /home/mediacms.io/bento4/bin bin && \
    ln -s /home/mediacms.io/bento4/utils utils && \
    ln -s /usr/share/doc/bento4-static/licenses licenses && \
    ln -s /usr/share/doc/bento4-static/LICENSE LICENSE && \
    ln -s /usr/share/doc/bento4-static/NOTICE NOTICE && \
    sha256sum -c SHA256SUMS && \
    grep -F "\"bento4_commit\": \"${BENTO4_COMMIT}\"" BUILDINFO.json && \
    grep -F '"platform": "linux/amd64"' BUILDINFO.json && \
    cd / && rm -rf /tmp/bento4-check /tmp/bento4.pin
```

This mirrors the FFmpeg pin: a named stage pinned to `tag@sha256`, with a second checksum check at build time. A direct `COPY --from=ghcr.io/mrjoshuap-hq/bento4-static@sha256:5390cc81e2e84717fbf1b64b3d1f0979c34880984926a71013a9291e81937afe` would pull the same content, but the named stage keeps the reference in one place. Copy only the listed paths, never the image root. Do not add `--chmod`, so the published executable bits are preserved. The temporary symlinks let one checksum command verify files installed in different locations. The `base` stage already uses `SHELL ["/bin/bash", "-c"]`.

`deploy/docker/bento4.pin` keeps `BENTO4_REPO`, `BENTO4_COMMIT` and `BENTO4_COMMIT_DATE` unchanged, changes its first comment to describe the pinned prebuilt image, and adds:

```text
BENTO4_VERSION=1.6.0.0
BENTO4_BUILD=build1
BENTO4_IMAGE_AMD64=ghcr.io/mrjoshuap-hq/bento4-static:bento4-1.6.0.0-gebe3afb7-build1-linux-amd64@sha256:5390cc81e2e84717fbf1b64b3d1f0979c34880984926a71013a9291e81937afe
BENTO4_SOURCE_IMAGE_AMD64=ghcr.io/mrjoshuap-hq/bento4-static:bento4-1.6.0.0-gebe3afb7-build1-linux-amd64-source@sha256:2debd8539b33fd0feb85d73332ea5fc0078db407f65c0c830cd8b61b5812f5cb
BENTO4_RELEASE_URL=https://github.com/mrjoshuap-hq/bento4-static/releases/tag/bento4-1.6.0.0-gebe3afb7-build1
BENTO4_SHA256SUMS_SHA256_AMD64=3f22b98014f78dcff6327c601eb83ba9e09dc2cdaf128cfd697869370287abea

# Informational only; this Dockerfile builds linux/amd64.
# arm64 binary: ghcr.io/mrjoshuap-hq/bento4-static:bento4-1.6.0.0-gebe3afb7-build1-linux-arm64@sha256:8806ca57aa94968c8712b9a4143bd7ed04c8d537ed8bf4e38f5ac49a41bff7bb
# arm64 source: ghcr.io/mrjoshuap-hq/bento4-static:bento4-1.6.0.0-gebe3afb7-build1-linux-arm64-source@sha256:dc3f63b46b74b9ab9950da4600f7cb5df3c9c451bfe56c77510fedee289430dd
```

## GPL source and NOTICE

Follow the FFmpeg pin notices. In the Bento4 section of `NOTICE` and in `docs/en/releases/third-party.md`:

- Say that MediaCMS linux/amd64 images copy Bento4 1.6.0.0 (build1) from `ghcr.io/mrjoshuap-hq/bento4-static:bento4-1.6.0.0-gebe3afb7-build1-linux-amd64@sha256:5390cc81e2e84717fbf1b64b3d1f0979c34880984926a71013a9291e81937afe`, built from upstream commit `ebe3afb759a9036a2d5fc1c2458d19a74d0e6eb2`.
- Keep the existing GPL-2.0-or-later wording. Bento4 is distributed under its GPL option, not the commercial license.
- State that anyone who receives a MediaCMS image containing these binaries may obtain the complete corresponding source from `ghcr.io/mrjoshuap-hq/bento4-static:bento4-1.6.0.0-gebe3afb7-build1-linux-amd64-source@sha256:2debd8539b33fd0feb85d73332ea5fc0078db407f65c0c830cd8b61b5812f5cb` and from the `-source` tarball on the immutable GitHub Release `https://github.com/mrjoshuap-hq/bento4-static/releases/tag/bento4-1.6.0.0-gebe3afb7-build1`. Keep the upstream commit link as an additional reference only. Add no new written-offer promise.
- Mention that the binaries link the GCC runtime statically and that `/usr/share/doc/bento4-static/` holds `LICENSE`, the upstream license text, the GCC Runtime Library Exception and the Brian Gladman AES notice.
- Do not copy the source image into the MediaCMS runtime image. Keep both halves of the pinned pair for as long as any MediaCMS image containing it is distributed, per `bento4-static` `docs/retention.md`. Do not delete or retag anything.
- The published image's own `/NOTICE` still contains the sentence "Until those artifacts are published...". Leave that immutable artifact as is; MediaCMS's `NOTICE` gives the published locations.

## Risks and mitigations

| Risk | Mitigation |
|---|---|
| Digest drift or wrong tag | Pin `tag@sha256` index digests and the SHA-256 of the internal checksum list. The build fails on mismatch. Never use `latest` or `-dev` artifacts. Later updates change binary and source pins together in one reviewed PR. |
| GHCR package becomes private or an image is deleted | Both halves are public today, and tests build anonymously. The retention policy keeps every pair MediaCMS references. If a pull fails, stop and report; do not add credentials. |
| arm64/amd64 coverage | Bento4 is published for both, but MediaCMS pins amd64 ffmpeg, so this change pins amd64 Bento4 the same way. The architecture check fails an arm64 build instead of installing amd64 Bento4 binaries. Today the source-build image compiles native Bento4 on arm64, although the full arm64 image still cannot run amd64 ffmpeg. Arm64 Bento4 is tested separately below; native arm64 MediaCMS is a follow-up. |
| Python wrapper dependencies | Wrappers need `/bin/bash` and `python3`, both present in `python:3.13.16-slim-trixie`, and need `bin` and `utils` as sibling directories. The build runs the existing parity script, and the wrapper help commands are run after the build. No dependency is added. |
| glibc compatibility | Published binaries need glibc 2.38 or later. The build-time parity script executes them on MediaCMS's actual Trixie base. |
| Image size | Published binaries are stripped, so Bento4 should be similar in size to the source-build image or smaller. License files add about 50 KB. Copying directly into the destination avoids a duplicate payload layer. The `full` stage inherits `base`. Record before and after sizes and explain any increase. |
| Layout mismatch | The Bento4 image keeps tools at `/bin` and `/utils`. Separate copies preserve MediaCMS's destination layout. Compare file lists with the source-build image. |

## Test plan

1. **Pins.** Before building, anonymously fetch the amd64 binary and source tags and confirm they equal the pinned digests. Review that `Dockerfile`, `deploy/docker/bento4.pin`, `NOTICE` and `docs/en/releases/third-party.md` agree.
2. **Build both architectures.**
   - **linux/amd64:** build the PR head with `docker build --platform linux/amd64 --target base` and `--target full`. Build the `base` target of the pre-change `mediacms-next` commit as the source-build baseline, and retain that image for rollback and comparison. Build logs must show every checksum OK and both `assert_ffmpeg_parity.sh` and `assert_bento4_parity.sh` passing. Confirm the `build-image` stage no longer runs.
   - **linux/arm64:** first attempt one build of the PR head with `--platform linux/arm64` and record the result. It is expected to fail because the committed MediaCMS image is amd64-only (ffmpeg, and the new Bento4 architecture check). This expected failure is not a regression. Then, on a native arm64 machine or with emulation, build an uncommitted test image from `python:3.13.16-slim-trixie` that copies `/bin` and `/utils` from the arm64 Bento4 digest above into `/home/mediacms.io/bento4/`, with ffmpeg installed from the distribution packages, and run the same Bento4 checks. If no arm64 environment is available, record "could not check"; do not mark it passed.
3. **Commands in the built image.** Run `/home/mediacms.io/bento4/bin/mp4info` with no arguments: expect exit status 1 and the banner `(Bento4 Version 1.6.0.0)`. Run `mp4dash --help` and `mp4hls --help` from the same directory: both exit 0 and print usage. Run `ldd` on `mp4info` and confirm no missing libraries.
4. **File list comparison with the source-build image.** For both images, list `/home/mediacms.io/bento4` with relative path, type, mode and owner, sorted. Expected paths: the same 29 files in `bin/` and 11 files in `utils/`. Any difference must be explained before PASS. Compare wrapper and Python file hashes; they should be identical. Compiled binaries are not expected to be byte-identical because the published build strips them and uses different compiler settings; they must match the published image. Check `/usr/share/doc/bento4-static/` and that `/tmp/bento4-check` and `/tmp/bento4.pin` are gone. Record `docker image` sizes and build times for both.
5. **Negative check.** In a disposable local checkout, change `BENTO4_SHA256SUMS_SHA256_AMD64` to a different value and build; the build must fail at the checksum step. Do not commit this change. Also run a provenance check against both images: it passes only if every installed `bin` and `utils` file matches the published Bento4 image's checksums and `/usr/share/doc/bento4-static/` exists. Expected result: the source-build baseline fails because the license directory is absent, and the PR head passes.
6. **Actual HLS encode through MediaCMS.** In a disposable local Docker Compose stack, upload a generated video of at least 8 seconds with H.264 and AAC, encode it with MediaCMS `EncodeProfile` profiles `h264-144` and `h264-240` through the normal encoding path, and run `files.tasks.create_hls`. Confirm the encodings succeed, `master.m3u8` and variant playlists exist, segments exist, and `ffprobe` reads the result. Repeat on the source-build baseline and compare variant count, codecs, resolution, segment count and durations. Rule out silently skipped tests: `tests/_support/bento.py` skips some HLS tests when `mp4hls` is unavailable.
7. **CI.** `pre-commit run --all-files`, `TESTING=True` pytest, and the required `ci-gate` are green on the head commit, with `test` actually run rather than skipped. `semantic-pull-request` passes.
8. **ffmpeg unchanged.** Confirm `/usr/local/bin/ffmpeg`, `ffprobe` and `qt-faststart` still match the hashes in `deploy/docker/ffmpeg.pin`.

## Review gate

- Independent review of the PR into `mediacms-next` records PASS on the head commit, in a review pinned to that commit. A new push needs a new PASS. Reviewers do not merge.
- Review checks the before-and-after or negative check, reported results backed by actual logs, and no unrelated files changed. Review also checks the pin consistency, license files and the public-text self-check.
- Automated review comments on the latest push are resolved, either fixed or answered with a reason. At most two automated review rounds.
- Required CI: the required `ci-gate` check and the other workflows must be green.
- PR metadata: Conventional Commits title, `Closes #N` for a public MediaCMS issue, test results in the body, and the AI disclosure footer. Agents leave disclosure and attestation boxes unticked.
- Merge only after all gates pass. Promotion from `mediacms-next` to `main` remains a separate step.

## Rollback

Revert this PR in a new PR into `mediacms-next`. This restores the in-image build stage, its build dependencies, the original pin and the original notices. The revert goes through the same PASS, green CI and required `ci-gate`. Record the pre-change image ID or digest before merging so the previous image can be redeployed through the normal release path if needed. No database or data migration is involved. Do not delete or retag the Bento4 release or images.

## Open questions

1. **Architecture pin:** this plan uses the amd64 pin, matching the FFmpeg pin. Native arm64 MediaCMS would still need an ffmpeg change. Recommended: amd64 now; native arm64 MediaCMS as a separate later plan.
