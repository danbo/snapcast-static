#!/bin/bash
set -euxo pipefail

#https://github.com/dockcross/dockcross
DOCKCROSS_IMAGE_VARIANT="linux-armv7l-musl"

# some dependencies have different names for targets or need to use a slightly different version
DEFAULT_TARGET="armv7l"
LIB_DAEMON_TARGET="arm-linux-gnueabihf"
LIB_OPENSSL_TARGET="linux-armv4"
LIB_AVAHI_TARGET="armv7l-unknown-linux-musleabihf"

# architecture settings for meson / building dbus
# this will be used by the Dockerfile
cat <<'EOF' > ./meson-target.txt
[host_machine]
system = 'linux'

# for specific for arm v7l
cpu_family = 'arm'
cpu = 'armv7-a'
endian = 'little'
EOF

# Recommended CFLAGS for ARMv7l per Google Gemini
DEFAULT_CFLAGS="-march=armv7-a -mtune=generic-armv7-a -mfloat-abi=hard -mfpu=vfpv3-d16 -Os -fomit-frame-pointer -fPIC -pipe"

# This runs child.sh as if its code was typed directly here
source ./build-dockcross.sh