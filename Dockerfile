ARG UBUNTU_VERSION=26.04
FROM ubuntu:${UBUNTU_VERSION}

LABEL org.opencontainers.image.authors="DO <songpon.p@do.co.th>"

ARG DEBIAN_FRONTEND="noninteractive"
# Note: must not be named PYENV_VERSION — that env var is used by pyenv itself.
ARG PYENV_TAG=v2.9.1
ARG PYTHON_VERSION=3.15.3

ENV PYENV_ROOT="/opt/pyenv" \
    PATH="/opt/pyenv/shims:/opt/pyenv/bin:$PATH" \
    LC_ALL="C.UTF-8" \
    LANG="C.UTF-8"

RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential \
        ca-certificates \
        curl \
        git \
        libbz2-dev \
        libffi-dev \
        liblzma-dev \
        libncurses-dev \
        libreadline-dev \
        libsqlite3-dev \
        libssl-dev \
        libxml2-dev \
        libxmlsec1-dev \
        llvm \
        make \
        netbase \
        pkg-config \
        tk-dev \
        wget \
        xz-utils \
        zlib1g-dev \
 && rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

RUN git clone -b "${PYENV_TAG}" --single-branch --depth 1 https://github.com/pyenv/pyenv.git "$PYENV_ROOT" \
    && pyenv install "${PYTHON_VERSION}" \
    && pyenv global "${PYTHON_VERSION}" \
    && find "$PYENV_ROOT/versions" -type d '(' -name '__pycache__' -o -name 'test' -o -name 'tests' ')' -exec rm -rf '{}' + \
    && find "$PYENV_ROOT/versions" -type f '(' -name '*.pyo' -o -name '*.exe' ')' -exec rm -f '{}' + \
    && rm -rf /tmp/*

RUN python -m pip install --no-cache-dir --upgrade pip
