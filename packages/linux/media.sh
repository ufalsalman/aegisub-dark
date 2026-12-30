#!/bin/bash
set -euo pipefail
# Match Jammy's FFMS2 ABI, without pulling in network and encoder dependencies.
mkdir -p /ws/build/.work
cd /ws/build/.work
test -f ffmpeg.tar.xz || curl -fL --retry 3 https://ffmpeg.org/releases/ffmpeg-4.4.6.tar.xz -o ffmpeg.tar.xz
echo '2290461f467c08ab801731ed412d8e724a5511d6c33173654bd9c1d2e25d0617  ffmpeg.tar.xz' | sha256sum -c -
test -d ffmpeg-4.4.6 || tar xf ffmpeg.tar.xz
cd ffmpeg-4.4.6
if ! test -f ffbuild/config.mak; then
    ./configure --prefix=/ws/build/.work/media --cc=gcc-12 --enable-shared --disable-static \
        --disable-debug --disable-doc --disable-programs --disable-avdevice --disable-avfilter \
        --disable-encoders --disable-muxers --disable-network --disable-autodetect \
        --enable-zlib --enable-libdav1d --enable-libvpx --disable-protocols --enable-protocol=file,pipe
fi
make -j "${JOBS:-4}" install
