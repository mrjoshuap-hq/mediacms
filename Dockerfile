FROM ghcr.io/mrjoshuap-hq/ffmpeg-static:ffmpeg-8.1.4-build5-linux-amd64@sha256:fd6cb90bbdf42c507a0409d11ad6e90c1b2cddd17f7d7683c0c106976f44131e AS ffmpeg-bin

FROM python:3.13.16-slim-trixie AS build-image

# Build tools for the pinned Bento4 source checkout
RUN apt-get update -y && \
    apt-get install -y --no-install-recommends git cmake g++ make ca-certificates && \
    rm -rf /var/lib/apt/lists/*

COPY deploy/docker/bento4.pin /tmp/bento4.pin

# Build Bento4 from the pinned commit and install the SDK 637 layout
RUN set -a && . /tmp/bento4.pin && set +a && \
    mkdir -p /tmp/bento4-src /home/mediacms.io/bento4/bin /home/mediacms.io/bento4/utils && \
    cd /tmp/bento4-src && \
    git init && \
    git remote add origin "${BENTO4_REPO}" && \
    git fetch --depth 1 origin "${BENTO4_COMMIT}" && \
    git checkout --detach FETCH_HEAD && \
    [ "$(git rev-parse HEAD)" = "${BENTO4_COMMIT}" ] && \
    cmake -S . -B build -DCMAKE_BUILD_TYPE=Release && \
    cmake --build build -j"$(nproc)" && \
    find build -maxdepth 1 -type f -executable -exec cp -a {} /home/mediacms.io/bento4/bin/ \; && \
    cp -a Source/Python/utils/. /home/mediacms.io/bento4/utils/ && \
    for wrapper in Source/Python/wrappers/*; do \
        case "$wrapper" in *.bat) continue ;; esac; \
        cp -a "$wrapper" /home/mediacms.io/bento4/bin/; \
    done && \
    chmod +x /home/mediacms.io/bento4/bin/mp4hls /home/mediacms.io/bento4/bin/mp4dash /home/mediacms.io/bento4/bin/mp4dashclone /home/mediacms.io/bento4/utils/mp4-hls.py && \
    test -x /home/mediacms.io/bento4/bin/mp4hls && \
    test -x /home/mediacms.io/bento4/bin/mp42hls && \
    test -x /home/mediacms.io/bento4/bin/mp4info && \
    test -x /home/mediacms.io/bento4/bin/mp4dump && \
    test -x /home/mediacms.io/bento4/utils/mp4-hls.py && \
    rm -rf /tmp/bento4-src /tmp/bento4.pin

############ BASE RUNTIME IMAGE ############
FROM python:3.13.16-slim-trixie AS base

SHELL ["/bin/bash", "-c"]

ENV PYTHONUNBUFFERED=1
ENV PYTHONDONTWRITEBYTECODE=1
ENV CELERY_APP='cms'
ENV VIRTUAL_ENV=/home/mediacms.io
ENV PATH="$VIRTUAL_ENV/bin:$PATH"

# Install system dependencies first
RUN apt-get update -y && \
    apt-get -y upgrade && \
    apt-get install --no-install-recommends -y \
        supervisor \
        nginx \
        imagemagick \
        procps \
        build-essential \
        pkg-config \
        zlib1g-dev \
        zlib1g \
        libxml2-dev \
        libxmlsec1-dev \
        libxmlsec1t64-openssl \
        libpq-dev \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Set up virtualenv first
RUN mkdir -p /home/mediacms.io/mediacms/{logs} && \
    cd /home/mediacms.io && \
    python3 -m venv $VIRTUAL_ENV

# Copy requirements files
COPY requirements.txt requirements-dev.txt ./

# Install Python dependencies using pip (within virtualenv)
ARG DEVELOPMENT_MODE=False
RUN pip install --no-cache-dir uv && \
    uv pip install --no-binary lxml --no-binary xmlsec -r requirements.txt && \
    if [ "$DEVELOPMENT_MODE" = "True" ]; then \
        echo "Installing development dependencies..." && \
        uv pip install -r requirements-dev.txt; \
    fi && \
    apt-get purge -y --auto-remove \
        build-essential \
        pkg-config \
        libxml2-dev \
        libxmlsec1-dev \
        libpq-dev

# git is needed by the plan-history tests; install it only in development/test builds
RUN if [ "$DEVELOPMENT_MODE" = "True" ]; then \
        apt-get update -y && \
        apt-get install --no-install-recommends -y git && \
        apt-get clean && \
        rm -rf /var/lib/apt/lists/*; \
    fi

# Copy the pinned FFmpeg 8.1.4 self-build, including qt-faststart, and copy
# Bento4 from the build image.
COPY --from=ffmpeg-bin /ffmpeg /usr/local/bin/ffmpeg
COPY --from=ffmpeg-bin /ffprobe /usr/local/bin/ffprobe
COPY --from=ffmpeg-bin /qt-faststart /usr/local/bin/qt-faststart
COPY --from=ffmpeg-bin /SHA256SUMS /tmp/ffmpeg-SHA256SUMS
COPY deploy/docker/ffmpeg.pin /tmp/ffmpeg.pin
RUN chmod 755 /usr/local/bin/ffmpeg /usr/local/bin/ffprobe /usr/local/bin/qt-faststart && \
    set -a && . /tmp/ffmpeg.pin && set +a && \
    echo "${FFMPEG_SHA256}  /usr/local/bin/ffmpeg" | sha256sum -c - && \
    echo "${FFPROBE_SHA256}  /usr/local/bin/ffprobe" | sha256sum -c - && \
    echo "${QT_FASTSTART_SHA256}  /usr/local/bin/qt-faststart" | sha256sum -c - && \
    grep -F "${FFMPEG_SHA256}  ffmpeg" /tmp/ffmpeg-SHA256SUMS && \
    grep -F "${FFPROBE_SHA256}  ffprobe" /tmp/ffmpeg-SHA256SUMS && \
    grep -F "${QT_FASTSTART_SHA256}  qt-faststart" /tmp/ffmpeg-SHA256SUMS && \
    rm -f /tmp/ffmpeg.pin /tmp/ffmpeg-SHA256SUMS
COPY --from=build-image /home/mediacms.io/bento4 /home/mediacms.io/bento4

# Copy application files
COPY . /home/mediacms.io/mediacms
WORKDIR /home/mediacms.io/mediacms

# required for sprite thumbnail generation for large video files
COPY deploy/docker/policy.xml /etc/ImageMagick-7/policy.xml

# Set process control environment variables
ENV ENABLE_UWSGI='yes' \
    ENABLE_NGINX='yes' \
    ENABLE_CELERY_BEAT='yes' \
    ENABLE_CELERY_SHORT='yes' \
    ENABLE_CELERY_LONG='yes' \
    ENABLE_MIGRATIONS='yes'

EXPOSE 9000 80

RUN chmod +x ./deploy/docker/entrypoint.sh ./scripts/assert_ffmpeg_parity.sh ./scripts/assert_bento4_parity.sh && \
    ./scripts/assert_ffmpeg_parity.sh && \
    ./scripts/assert_bento4_parity.sh

ENTRYPOINT ["./deploy/docker/entrypoint.sh"]
CMD ["./deploy/docker/start.sh"]

############ FULL IMAGE ############
FROM base AS full
COPY requirements-full.txt ./
RUN mkdir -p /root/.cache/ && \
    chmod go+rwx /root/ && \
    chmod go+rwx /root/.cache/
RUN uv pip install -r requirements-full.txt
