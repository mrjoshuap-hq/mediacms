# Third-party notices

MediaCMS redistributes a pinned GPLv3 FFmpeg self-build and Bento4 1.6.0.0 (`build1`) copied from a digest-pinned `bento4-static` image in the linux/amd64 container image. This page records the licenses, the bundled libraries, and how to obtain corresponding source.

## FFmpeg 8.1.4 (`build5`)

The image copies `ffmpeg`, `ffprobe`, and `qt-faststart` from this digest-pinned binary image:

```text
ghcr.io/mrjoshuap-hq/ffmpeg-static:ffmpeg-8.1.4-build5-linux-amd64@sha256:fd6cb90bbdf42c507a0409d11ad6e90c1b2cddd17f7d7683c0c106976f44131e
```

The MediaCMS 7.2.0 donor image is no longer used for these tools. Pin values and binary checksums live in `deploy/docker/ffmpeg.pin`.

The FFmpeg programs are free software. You can redistribute them and/or modify them under the GNU General Public License, version 3 or (at your option) any later version (`GPL-3.0-or-later`). The self-build uses `--enable-gpl` and `--enable-version3`. `ffmpeg -L` reports GPL version 3 or later.

## Bundled static libraries

The linux/amd64 self-build statically links the libraries listed in the binary image `/BUILDINFO.json` and `/NOTICE`:

| Component | License |
|-----------|---------|
| FFmpeg 8.1.4 | GPL-3.0-or-later |
| zlib 1.3.1 | Zlib |
| x264 | GPL-2.0-or-later |
| x265 4.4 | GPL-2.0-or-later |
| libvpx 1.17.0 | BSD-3-Clause |
| dav1d 1.5.5 | BSD-2-Clause |
| SVT-AV1 4.3.1 | BSD-3-Clause-Clear |
| Opus 1.5.2 | BSD-3-Clause |
| libogg 1.3.5 | BSD-3-Clause |
| libvorbis 1.3.7 | BSD-3-Clause |
| LAME 3.100 | LGPL-2.0-or-later |
| libwebp 1.6.0 | BSD-3-Clause |
| zimg 3.0.6 | WTFPL |
| libass 0.17.5 | ISC |
| FreeType 2.14.3 | FTL OR GPL-2.0-or-later |
| FriBidi 1.0.18 | LGPL-2.1-or-later |
| HarfBuzz 11.5.1 | MIT |
| libvmaf 3.0.0 | BSD-2-Clause-Patent |
| libdrm 2.4.134 | MIT |
| libva 2.24.1 | MIT |
| nv-codec-headers 12.2.72.0 | MIT |

Host glibc and the other essential system libraries remain dynamically linked from the host. The repository root `NOTICE` file records the same offer in plain text.

## Corresponding source

Anyone who receives a MediaCMS image that contains these binaries may obtain the complete corresponding source from the paired GHCR image:

```text
ghcr.io/mrjoshuap-hq/ffmpeg-static:ffmpeg-8.1.4-build5-linux-amd64-source@sha256:856a1bec6dba6bfcbd631ec272179faab6f5c4fa533d2521060ce320f320c173
```

The immutable GitHub Release also publishes the matching source bundle:

[ffmpeg-8.1.4-build5](https://github.com/mrjoshuap-hq/ffmpeg-static/releases/tag/ffmpeg-8.1.4-build5)

## Bento4 1.6.0.0 (`build1`)

The image copies Bento4 1.6.0.0 (`build1`) from this digest-pinned binary image and installs the tools under `/home/mediacms.io/bento4/{bin,utils}`:

```text
ghcr.io/mrjoshuap-hq/bento4-static:bento4-1.6.0.0-gebe3afb7-build1-linux-amd64@sha256:5390cc81e2e84717fbf1b64b3d1f0979c34880984926a71013a9291e81937afe
```

The binaries are built from upstream commit `ebe3afb759a9036a2d5fc1c2458d19a74d0e6eb2`. Pin values live in `deploy/docker/bento4.pin`. Bento4 is distributed under its GPL option, not the commercial license. Bento4 is free software. You can redistribute it and/or modify it under the GNU General Public License, version 2 or (at your option) any later version (`GPL-2.0-or-later`).

The binaries link the GCC runtime statically. `/usr/share/doc/bento4-static/` holds `LICENSE`, the upstream license text, the GCC Runtime Library Exception, and the Brian Gladman AES notice.

Anyone who receives a MediaCMS image that contains these Bento4 binaries may obtain the complete corresponding source from the paired GHCR image:

```text
ghcr.io/mrjoshuap-hq/bento4-static:bento4-1.6.0.0-gebe3afb7-build1-linux-amd64-source@sha256:2debd8539b33fd0feb85d73332ea5fc0078db407f65c0c830cd8b61b5812f5cb
```

The immutable GitHub Release also publishes the matching `-source` tarball:

[bento4-1.6.0.0-gebe3afb7-build1](https://github.com/mrjoshuap-hq/bento4-static/releases/tag/bento4-1.6.0.0-gebe3afb7-build1)

The upstream commit is an additional reference: [Bento4 at ebe3afb759a9036a2d5fc1c2458d19a74d0e6eb2](https://github.com/axiomatic-systems/Bento4/tree/ebe3afb759a9036a2d5fc1c2458d19a74d0e6eb2).

## Related pages

| Page | Role |
|------|------|
| [Releases](index.md) | Compare upstream and fork lines |
| [Fixes and known issues](fixes.md) | Image media-tool notes |
