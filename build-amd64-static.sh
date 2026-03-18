#!/bin/bash
set -euxo pipefail

source ./build-config.sh

IMAGE_NAME="${IMAGE_PREFIX}:${SNAP_VERSION}_web-${SNAP_WEB_VERSION}-amd64"

DEFAULT_CFLAGS="-fPIC -O2"

# set library versions
LIB_FLAC_VERSION=1.5.0
LIB_OGG_VERSION=1.3.6
LIB_VORBIS_VERSION=1.3.7
LIB_OPUS_VERSION=1.5.2

# set dependency versions
LIB_ALSA_VERSION=1.2.14
LIB_DBUS_VERSION=1.16.2

# remaining dependencies come from alpine / apk
# openssl
# expat
# soxr
# avahi
# boost

docker buildx build --load \
  -t $IMAGE_NAME \
  --target deployment_image \
  --build-arg ALPINE_VERSION=$ALPINE_VERSION \
  --build-arg SNAP_VERSION=$SNAP_VERSION \
  --build-arg SNAP_WEB_VERSION=$SNAP_WEB_VERSION \
  --build-arg NODE_VERSION=$NODE_VERSION \
  --build-arg DEFAULT_CFLAGS="$DEFAULT_CFLAGS" \
  --build-arg TAR_OPTS="$TAR_OPTS" \
  --build-arg CONFIG_PREFIX="$CONFIG_PREFIX" \
  --build-arg CONFIG_FLAGS_STATIC="$CONFIG_FLAGS_STATIC" \
  --build-arg CONFIG_FLAGS_DEFAULT="$CONFIG_FLAGS_DEFAULT" \
  --build-arg LIB_FLAC_VERSION="$LIB_FLAC_VERSION" \
  --build-arg LIB_OGG_VERSION="$LIB_OGG_VERSION" \
  --build-arg LIB_VORBIS_VERSION="$LIB_VORBIS_VERSION" \
  --build-arg LIB_OPUS_VERSION="$LIB_OPUS_VERSION" \
  --build-arg LIB_ALSA_VERSION="$LIB_ALSA_VERSION" \
  --build-arg LIB_DBUS_VERSION="$LIB_DBUS_VERSION" \
  -f Dockerfile .

source ./build-extract.sh

