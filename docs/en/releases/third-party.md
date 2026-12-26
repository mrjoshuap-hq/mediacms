# Third-party notices

MediaCMS redistributes a pinned GPLv3 FFmpeg self-build in the linux/amd64 container image. This page records the license, the bundled libraries, and how to obtain corresponding source.

## FFmpeg 8.1.4 (`build4`)

The image copies `ffmpeg` and `ffprobe` from this digest-pinned binary image:

```text
ghcr.io/mrjoshuap-hq/ffmpeg-static:ffmpeg-8.1.4-build4-linux-amd64@sha256:9d8214a04e0b6d95678b02f7d304250466e55b418332d0b33b0305b4974e072b
```

`qt-faststart` still comes from the existing MediaCMS donor image. Pin values and binary checksums live in `deploy/docker/ffmpeg.pin`.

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

Host glibc and the other essential system libraries remain dynamically linked from the host. This linux/amd64 build requires glibc 2.43 or newer. The repository root `NOTICE` file records the same offer in plain text.

## Corresponding source

Anyone who receives a MediaCMS image that contains these binaries may obtain the complete corresponding source from the paired GHCR image:

```text
ghcr.io/mrjoshuap-hq/ffmpeg-static:ffmpeg-8.1.4-build4-linux-amd64-source@sha256:0747748da86774ec4ddc3ac28a8261f9d24cea9a06eee0ebaf1c07faf2654102
```

The immutable GitHub Release also publishes the matching source bundle:

[ffmpeg-8.1.4-build4](https://github.com/mrjoshuap-hq/ffmpeg-static/releases/tag/ffmpeg-8.1.4-build4)

## Related pages

| Page | Role |
|------|------|
| [Releases](index.md) | Compare upstream and fork lines |
| [Fixes and known issues](fixes.md) | Image media-tool notes |
