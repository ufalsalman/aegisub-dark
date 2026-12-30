#!/bin/bash
set -eu
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y --no-install-recommends patchelf bzip2 xz-utils flatpak
apt-get install -y --no-install-recommends g++-12 gcc-12 make cmake ninja-build pkg-config git ca-certificates curl python3-pip gettext intltool \
 libgtk-3-dev libgl-dev libglu1-mesa-dev libpng-dev libjpeg-dev libtiff-dev libexpat1-dev libsecret-1-dev libnotify-dev \
 libfontconfig1-dev libass-dev libboost-chrono-dev libboost-locale-dev libboost-regex-dev libboost-system-dev libboost-thread-dev \
 zlib1g-dev libicu-dev libpulse-dev libasound2-dev libffms2-dev libfftw3-dev libhunspell-dev libuchardet-dev libportal-gtk3-dev \
 rpm zstd squashfs-tools libarchive-tools desktop-file-utils libgdk-pixbuf2.0-bin librsvg2-common adwaita-icon-theme nasm libdav1d-dev libvpx-dev
python3 -m pip install --no-cache-dir meson==1.7.0
