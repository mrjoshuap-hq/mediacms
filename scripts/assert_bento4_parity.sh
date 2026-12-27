#!/usr/bin/env bash
# Fail the image build when the pinned Bento4 source build cannot package HLS.
set -euo pipefail

BENTO4_ROOT=/home/mediacms.io/bento4

fail() {
    echo "assert_bento4_parity: $*" >&2
    exit 1
}

need_exec() {
    local path="$1"
    test -e "$path" || fail "$path is missing"
    test -x "$path" || fail "$path is not executable"
}

need_exec "$BENTO4_ROOT/bin/mp4hls"
need_exec "$BENTO4_ROOT/bin/mp42hls"
need_exec "$BENTO4_ROOT/bin/mp4info"
need_exec "$BENTO4_ROOT/bin/mp4dump"
need_exec "$BENTO4_ROOT/utils/mp4-hls.py"

"$BENTO4_ROOT/bin/mp4hls" --help >/dev/null || fail "mp4hls --help failed"

for tool in mp42hls mp4info mp4dump; do
    status=0
    output="$("$BENTO4_ROOT/bin/$tool" 2>&1)" || status=$?
    [[ "$status" -eq 1 ]] || fail "$tool exited ${status}, expected usage status 1"
    printf '%s\n' "$output" | grep -q "Bento4 Version" \
        || fail "$tool did not print a Bento4 version banner"
    printf '%s\n' "$output" | grep -q "usage: ${tool}" \
        || fail "$tool did not print usage: ${tool}"
done

test -x /usr/local/bin/ffmpeg || fail "ffmpeg is missing from /usr/local/bin/ffmpeg"
/usr/local/bin/ffmpeg -y -f lavfi -i testsrc=duration=4:size=320x240:rate=25 \
    -f lavfi -i sine=frequency=1000:duration=4 \
    -c:v libx264 -pix_fmt yuv420p -c:a aac -shortest /tmp/smoke.mp4 \
    >/tmp/ffmpeg-smoke.log 2>&1 || fail "ffmpeg failed to synthesize /tmp/smoke.mp4"

"$BENTO4_ROOT/bin/mp4info" /tmp/smoke.mp4 >/dev/null \
    || fail "mp4info failed to read /tmp/smoke.mp4"
"$BENTO4_ROOT/bin/mp4dump" /tmp/smoke.mp4 >/dev/null \
    || fail "mp4dump failed to read /tmp/smoke.mp4"

"$BENTO4_ROOT/bin/mp4hls" --segment-duration=4 --output-dir=/tmp/hls_smoke /tmp/smoke.mp4 \
    || fail "mp4hls failed to package /tmp/smoke.mp4"
test -s /tmp/hls_smoke/master.m3u8 || fail "master.m3u8 is missing or empty"

rm -rf /tmp/smoke.mp4 /tmp/hls_smoke /tmp/ffmpeg-smoke.log
echo "assert_bento4_parity: Bento4 source-build checks passed"
