#!/bin/bash
set -euo pipefail
work=/ws/build/.work
export CC=gcc-12 CXX=g++-12
export PATH="$work/wx/bin:$PATH" LD_LIBRARY_PATH="$work/wx/lib"
mkdir -p "$work"
cd "$work"
fetch() {
    test -f "$1" || curl -fL --retry 3 "$2" -o "$1"
    echo "$3  $1" | sha256sum -c -
}
fetch wx.tar.bz2 https://github.com/wxWidgets/wxWidgets/releases/download/v3.2.8/wxWidgets-3.2.8.tar.bz2 c74784904109d7229e6894c85cfa068f1106a4a07c144afd78af41f373ee0fe6
test -d wxWidgets-3.2.8 || tar xf wx.tar.bz2
cmake -G Ninja -S wxWidgets-3.2.8 -B wx-build -DCMAKE_INSTALL_PREFIX="$work/wx" \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_CXX_FLAGS_RELEASE='-O2 -DNDEBUG' -DwxBUILD_TOOLKIT=gtk3 \
    -DwxBUILD_SHARED=ON -DwxUSE_WEBVIEW=OFF -DwxUSE_MEDIACTRL=OFF -DwxUSE_RICHTEXT=OFF \
    -DwxUSE_PROPGRID=OFF -DwxUSE_RIBBON=OFF -DwxUSE_AUI=OFF -DwxUSE_GLCANVAS=ON -DwxUSE_GLCANVAS_EGL=OFF
cmake --build wx-build -j "${JOBS:-4}" --target install
cd /ws/aegisub-dark
git config --global --add safe.directory "$PWD"
meson setup "$work/app" --prefix=/usr --buildtype=release -Doptimization=2 --strip -Dtests=false \
    -Denable_update_checker=false -Ddefault_library=static -Dsystem_luajit=false -Dffms2=enabled
meson compile -C "$work/app" -j "${JOBS:-4}"
rm -rf "$work/stage"
meson install -C "$work/app" --no-rebuild --destdir "$work/stage" --skip-subprojects
fetch "$work/runtime" https://github.com/AppImage/type2-runtime/releases/download/continuous/runtime-x86_64 617aa77314d57c8b8e4fae9c3f0b35af7b30d5529cb69e98f64f92510ed98a46
