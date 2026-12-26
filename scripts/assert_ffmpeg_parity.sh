#!/usr/bin/env bash
# Fail the image build when the pinned FFmpeg self-build is missing required
# codecs, muxers, filters, or qt-faststart.
set -euo pipefail

fail() {
    echo "assert_ffmpeg_parity: $*" >&2
    exit 1
}

need_cmd() {
    command -v "$1" >/dev/null 2>&1 || fail "$1 is not on PATH"
}

has_field() {
    local listing="$1"
    local name="$2"
    printf '%s\n' "$listing" | awk -v name="$name" '$2 == name { found = 1 } END { exit !found }'
}

need_cmd ffmpeg
need_cmd ffprobe

ffmpeg -version >/dev/null || fail "ffmpeg failed to execute"
ffprobe -version >/dev/null || fail "ffprobe failed to execute"

version_line="$(ffmpeg -version 2>/dev/null | head -n 1)"
case "$version_line" in
    "ffmpeg version 8.1.4"*) ;;
    *) fail "ffmpeg -version reported '${version_line}', expected 8.1.4" ;;
esac

license_text="$(ffmpeg -L 2>&1)"
printf '%s\n' "$license_text" | grep -q "GNU General Public License" \
    || fail "ffmpeg -L did not mention the GNU General Public License"
printf '%s\n' "$license_text" | grep -q "version 3 of the License" \
    || fail "ffmpeg -L did not report GPL version 3"

encoders="$(ffmpeg -hide_banner -encoders)"
for encoder in libx264 libx265 libvpx-vp9 aac libopus; do
    has_field "$encoders" "$encoder" || fail "missing encoder ${encoder}"
done

muxers="$(ffmpeg -hide_banner -muxers)"
for muxer in mp4 webm matroska segment image2 null; do
    has_field "$muxers" "$muxer" || fail "missing muxer ${muxer}"
done

demuxers="$(ffmpeg -hide_banner -demuxers)"
has_field "$demuxers" concat || fail "missing concat demuxer"

filters="$(ffmpeg -hide_banner -filters)"
for filter in yadif scale fps overlay setsar; do
    has_field "$filters" "$filter" || fail "missing filter ${filter}"
done

test -e /usr/local/bin/qt-faststart || fail "qt-faststart is missing from /usr/local/bin/qt-faststart"
test -x /usr/local/bin/qt-faststart || fail "qt-faststart is not executable"
qt_faststart_status=0
qt_faststart_output="$(/usr/local/bin/qt-faststart 2>&1)" || qt_faststart_status=$?
[[ "$qt_faststart_status" -eq 0 ]] || fail "qt-faststart exited ${qt_faststart_status}, expected 0"
printf '%s\n' "$qt_faststart_output" | grep -q "Usage: qt-faststart" \
    || fail "qt-faststart did not print Usage: qt-faststart"

echo "assert_ffmpeg_parity: ffmpeg 8.1.4 GPL self-build checks passed"
