ARG BASE_IMAGE=ghcr.io/zirconium-dev/zirconium:latest
FROM ${BASE_IMAGE}

# Repository this image is published to; its signatures are enforced on updates.
ARG IMAGE_REPO=ghcr.io/tdaniely/zirconium

COPY signing.pub build.sh /tmp/

RUN --mount=type=cache,dst=/var/cache --mount=type=cache,dst=/var/log \
    bash /tmp/build.sh

RUN bootc container lint
