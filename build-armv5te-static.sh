#!/bin/bash
set -euxo pipefail

#https://github.com/dockcross/dockcross
DOCKCROSS_IMAGE_VARIANT="linux-armv5-musl"

# some dependencies have different names for targets or need to use a slightly different version
DEFAULT_TARGET="armv5te"
LIB_DAEMON_TARGET="arm-linux-gnueabi"
LIB_OPENSSL_TARGET="linux-armv4"
LIB_AVAHI_TARGET="arm-unknown-linux-musleabi"

# architecture settings for meson / building dbus
# this will be used by the Dockerfile
cat <<'EOF' > ./meson-target.txt
[host_machine]
system = 'linux'

# for specific for arm v5
cpu_family = 'arm'
cpu = 'armv5te'
endian = 'little'
EOF

# Recommended CFLAGS for ARMv5TE per Google Gemini
DEFAULT_CFLAGS="-march=armv5tej -mtune=arm926ej-s -mfloat-abi=soft -Os -fomit-frame-pointer -fPIC -pipe"

# This runs child.sh as if its code was typed directly here
source ./build-dockcross.sh