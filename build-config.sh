
# for snapcast client/server
SNAP_VERSION=v0.35.0
SNAP_WEB_VERSION=v0.9.3

# enable avahi - YES/NO
SNAP_ENABLE_AVAHI=YES

# for snapweb
NODE_VERSION=22.19.0-bookworm-slim

# for usable / clean docker image with final output
ALPINE_VERSION="3.22"

# for output image with binaries only
IMAGE_PREFIX=danbo/snapcast-static

# NOTE: in case tar author gave different permissions
TAR_OPTS="--no-same-owner --extract --file"

# match prefix used by snapcast deps build reference
# https://github.com/snapcast/snapcast-deps/blob/develop/build_android.sh

CONFIG_PREFIX="/usr/local"

# ensure static compilation
CONFIG_FLAGS_STATIC="--enable-static --disable-shared"

CONFIG_FLAGS_DEFAULT="--prefix=$CONFIG_PREFIX $CONFIG_FLAGS_STATIC"
