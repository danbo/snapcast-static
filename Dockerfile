# alpine versions: https://alpinelinux.org/releases/
# alpine packages: https://pkgs.alpinelinux.org/packages
# node versions: https://hub.docker.com/_/node/

ARG ALPINE_VERSION="3.22"
ARG NODE_VERSION="22.19.0"

FROM alpine:${ALPINE_VERSION} AS snapcast_build_tools

WORKDIR /usr/local/src

RUN <<EOF

  # tools to compile snapclient and snapserver
  apk -U add \
    bash nano git \
    boost-dev \
    build-base \
    ccache \
    cmake

  # tools to compile other libraries
  # compile flac, ogg, vorbis to have latest codec versions
  # compile alsa and dbus since there are no static libs available in alpine
  # note: use meson to build dbus since cmake is not producing a static lib despite config
  apk -U add \
    make \
    autoconf \
    automake \
    meson
EOF

FROM snapcast_build_tools AS snapcast_build_deps

RUN <<EOF
    # static libraries used by snapclient and snapserver
    apk -U add \
      openssl-dev openssl-libs-static \
      expat-dev expat-static \
      soxr-dev soxr-static \
      gettext-dev gettext-static \
      avahi-dev avahi-static
EOF

ARG DEFAULT_CFLAGS

ARG TAR_OPTS

ARG CONFIG_PREFIX
ARG CONFIG_FLAGS_STATIC
ARG CONFIG_FLAGS_DEFAULT

# flac dependency
ARG LIB_FLAC_NAME=flac
ARG LIB_FLAC_VERSION=1.5.0
ARG LIB_FLAC_FILE=$LIB_FLAC_NAME-$LIB_FLAC_VERSION.tar.xz
ARG LIB_FLAC_URL="https://downloads.xiph.org/releases/$LIB_FLAC_NAME/$LIB_FLAC_FILE"
RUN <<EOF
  wget $WGET_OPTS "$LIB_FLAC_URL"
  tar $TAR_OPTS $LIB_FLAC_FILE && cd $LIB_FLAC_NAME-*/
  CFLAGS="$DEFAULT_CFLAGS" ./configure $CONFIG_FLAGS_DEFAULT
  make -j$(nproc) && make install
EOF

# ogg dependency
ARG LIB_OGG_NAME=libogg
ARG LIB_OGG_VERSION=1.3.6
ARG LIB_OGG_FILE=$LIB_OGG_NAME-$LIB_OGG_VERSION.tar.gz
ARG LIB_OGG_URL="https://downloads.xiph.org/releases/ogg/$LIB_OGG_FILE"
RUN <<EOF
  wget $WGET_OPTS "$LIB_OGG_URL"
  tar $TAR_OPTS $LIB_OGG_FILE && cd $LIB_OGG_NAME-*/
  CFLAGS="$DEFAULT_CFLAGS" ./configure $CONFIG_FLAGS_DEFAULT
  make -j$(nproc) && make install
EOF

# vorbis dependency
ARG LIB_VORBIS_NAME=libvorbis
ARG LIB_VORBIS_VERSION=1.3.7
ARG LIB_VORBIS_FILE=$LIB_VORBIS_NAME-$LIB_VORBIS_VERSION.tar.gz
ARG LIB_VORBIS_URL="https://downloads.xiph.org/releases/vorbis/$LIB_VORBIS_FILE"
RUN <<EOF
  wget $WGET_OPTS "$LIB_VORBIS_URL"
  tar $TAR_OPTS $LIB_VORBIS_FILE && cd $LIB_VORBIS_NAME-*/
  CFLAGS="$DEFAULT_CFLAGS" ./configure $CONFIG_FLAGS_DEFAULT
  make -j$(nproc) && make install
EOF

# opus dependency
ARG LIB_OPUS_NAME=opus
ARG LIB_OPUS_VERSION=1.5.2
ARG LIB_OPUS_FILE=$LIB_OPUS_NAME-$LIB_OPUS_VERSION.tar.gz
ARG LIB_OPUS_URL="https://downloads.xiph.org/releases/$LIB_OPUS_NAME/$LIB_OPUS_FILE"
RUN <<EOF
  wget $WGET_OPTS "$LIB_OPUS_URL"
  echo "$LIB_OPUS_SHA256 $LIB_OPUS_FILE" | sha256sum -c -
  tar $TAR_OPTS $LIB_OPUS_FILE && cd $LIB_OPUS_NAME-*/
  CFLAGS="$DEFAULT_CFLAGS" ./configure $CONFIG_FLAGS_DEFAULT
  make -j$(nproc) && make install
EOF

# alsa dependecy
ARG LIB_ALSA_NAME=alsa-lib
ARG LIB_ALSA_VERSION=1.2.14
ARG LIB_ALSA_FILE=$LIB_ALSA_NAME-$LIB_ALSA_VERSION.tar.bz2
ARG LIB_ALSA_URL="https://www.alsa-project.org/files/pub/lib/$LIB_ALSA_FILE"
RUN <<EOF
  wget $WGET_OPTS "$LIB_ALSA_URL"
  tar $TAR_OPTS $LIB_ALSA_FILE && cd $LIB_ALSA_NAME-*/
  CFLAGS="$DEFAULT_CFLAGS" ./configure $CONFIG_FLAGS_DEFAULT
  make -j$(nproc) && make install
EOF

# dbus dependency - required since there is no alpine dbus-static package available
ARG LIB_DBUS_NAME=dbus
ARG LIB_DBUS_VERSION=1.16.2
ARG LIB_DBUS_FILE=$LIB_DBUS_NAME-$LIB_DBUS_VERSION.tar.xz
ARG LIB_DBUS_URL="https://dbus.freedesktop.org/releases/$LIB_DBUS_NAME/$LIB_DBUS_FILE"
# https://gitlab.freedesktop.org/dbus/dbus/-/blob/main/INSTALL?ref_type=heads
# https://gitlab.freedesktop.org/dbus/dbus/-/blob/main/meson_options.txt?ref_type=heads
RUN <<EOF 
  wget $WGET_OPTS "$LIB_DBUS_URL"
  tar $TAR_OPTS $LIB_DBUS_FILE && cd $LIB_DBUS_NAME-*/
  meson setup build \
    -Dc_args="$DEFAULT_CFLAGS" \
    -Dmodular_tests=disabled \
    --prefix=$CONFIG_PREFIX \
    --default-library=static 
    
  ninja -j$(nproc) -vC build install
EOF
   
FROM snapcast_build_deps AS snapcast_builder

ARG SNAP_VERSION="v0.32.3"
ARG SNAP_ENABLE_AVAHI="YES"

# https://github.com/snapcast/snapcast/blob/develop/doc/build.md
RUN <<EOF
  git clone --recursive --depth 1 --branch $SNAP_VERSION https://github.com/snapcast/snapcast.git
  cd snapcast

  LD_LIBS="avahi-client avahi-common dbus-1 intl"
  sed -i "/include_directories(\${AVAHI_INCLUDE_DIRS})/a\    list(APPEND CLIENT_LIBRARIES $LD_LIBS)" client/CMakeLists.txt
  sed -i "/include_directories(\${AVAHI_INCLUDE_DIRS})/a\    list(APPEND SERVER_LIBRARIES $LD_LIBS)" server/CMakeLists.txt

  LDFLAGS="-L${CONFIG_PREFIX}/lib" CPPFLAGS="-I${CONFIG_PREFIX}/include" cmake -S . -B build \
    -DCMAKE_C_FLAGS="${DEFAULT_CFLAGS}" \
    -DCMAKE_C_COMPILER_LAUNCHER=ccache \
    -DCMAKE_CXX_COMPILER_LAUNCHER=ccache \
    -DCMAKE_BUILD_TYPE=Release \
    -DBUILD_SHARED_LIBS=OFF \
    -DOPENSSL_USE_STATIC_LIBS=TRUE \
    -DCMAKE_EXE_LINKER_FLAGS="-fopenmp -static -static-libstdc++ -static-libgcc" \
    -DBUILD_CLIENT=ON \
    -DBUILD_SERVER=ON \
    -DBUILD_WITH_SSL=ON \
    -DBUILD_WITH_FLAC=ON \
    -DBUILD_WITH_VORBIS=ON \    
    -DBUILD_WITH_TREMOR=ON \
    -DBUILD_WITH_OPUS=ON \
    -DBUILD_WITH_AVAHI=$SNAP_ENABLE_AVAHI \
    -DBUILD_WITH_EXPAT=ON \
    -DBUILD_WITH_PULSE=OFF \
    -DBUILD_WITH_JACK=OFF \
    -DBUILD_WITH_PIPEWIRE=OFF
    
  cmake --build build --parallel $(nproc)
  
  # remove all debug information from binaries reducing file sizes by about 60%
  strip --strip-all bin/snap*

  cp server/etc/snapserver.conf bin/snapserver.conf
EOF

FROM node:${NODE_VERSION} AS snapweb_builder

ARG SNAP_WEB_VERSION="v0.3.0"

WORKDIR /usr/local/src

RUN <<EOF
    apt update && apt install -y git-core
    git clone --recursive --depth 1 --branch ${SNAP_WEB_VERSION} https://github.com/snapcast/snapweb.git
    cd snapweb
    npm ci
    npm run build
EOF

FROM alpine:${ALPINE_VERSION} AS deployment_image
LABEL maintainer="danbo"

COPY --from=snapcast_builder /usr/local/src/snapcast/bin/snapclient /usr/local/bin/
COPY --from=snapcast_builder /usr/local/src/snapcast/bin/snapserver /usr/local/bin/
COPY --from=snapcast_builder /usr/local/src/snapcast/bin/snapserver.conf /usr/local/bin/
COPY --from=snapweb_builder /usr/local/src/snapweb/dist/ /usr/share/snapserver/snapweb

EXPOSE 1704
EXPOSE 1705
EXPOSE 1780

ENTRYPOINT ["snapserver"]
