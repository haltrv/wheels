ARG BUILD_FROM
FROM ${BUILD_FROM}

ARG \
    BUILD_ARCH \
    CPYTHON_ABI \
    PIP_EXTRA_INDEX_URL=https://wheels.home-assistant.io/musllinux-index/

SHELL ["/bin/bash", "-exo", "pipefail", "-c"]

COPY rootfs /

# Install requirements
RUN \
    --mount=type=bind,source=.,target=/usr/src/builder/,rw \
    apk upgrade --no-cache \
    && apk add --no-cache \
        rsync \
        openssh-client \
        patchelf \
        build-base \
        cmake \
        git \
        linux-headers \
        autoconf \
        automake \
        cargo \
        libffi \
        curl ca-certificates musl-dev gcc \
    && (curl https://sh.rustup.rs -sSf | sh -s -- -yq) \
    && apk add --no-cache --virtual .build-dependencies \
        libffi-dev \
    && pip3 install \
        -r /usr/src/builder/requirements.txt \
        -r /usr/src/builder/requirements_${CPYTHON_ABI}.txt \
        git+https://github.com/eshattow/bdraco-index-503@next \
        /usr/src/builder/

# Set build environment information
ENV \
    PATH=/root/.cargo/bin:$PATH \
    ARCH=${BUILD_ARCH} \
    ABI=${CPYTHON_ABI}

# Runtime
WORKDIR /data

ENTRYPOINT [ "run-builder.sh" ]
