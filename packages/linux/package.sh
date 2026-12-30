#!/bin/bash
set -euo pipefail
src=/ws/aegisub-dark
out=/ws/build
cd "$out/.work"
name=aegisub-dark
version=$(awk '/^#define BUILD_GIT_VERSION_NUMBER / {print $3}' app/git_version.h)
[[ $version =~ ^[0-9]+$ ]]
url=https://github.com/ufalsalman/aegisub-dark
author='Ufal Salman <35857106+ufalsalman@users.noreply.github.com>'
summary='Aegisub subtitle editor with automatic GTK dark theme support'
release=2
deb=${name}_${version}-${release}_amd64.deb
rpm=$name-$version-$release.x86_64.rpm
arch=$name-$version-$release-x86_64.pkg.tar.zst
image=Aegisub-Dark-$version-x86_64.AppImage
rm -rf native portable AppDir rpmbuild
cp -a stage native
lib=usr/lib/$name
doc=usr/share/licenses/$name
mkdir -p native/{"$lib","$doc"}
cp "$src/LICENCE" "$src"/subprojects/LuaJIT-*/COPYRIGHT wxWidgets-*/docs/{licence,lgpl,gpl}.txt ffmpeg-*/COPYING.LGPLv2.1 "native/$doc/"
sys=/usr/lib/x86_64-linux-gnu
# Collect SONAMEs from the actual linked libraries, retaining system GL and audio.
bundle() {
    local root=$1 pattern=$2 soname file pkg
    shift 2
    LD_LIBRARY_PATH="$PWD/wx/lib:$PWD/media/lib" ldd "$@" > linked.txt
    if grep 'not found' linked.txt; then exit 1; fi
    while read -r soname file; do
        [[ $soname =~ $pattern ]] || continue
        cp -L "$file" "$root/$lib/$soname"
        if [[ $file != /ws/* ]]; then
            path=$(realpath "$file")
            pkg=$(dpkg-query -S "$path" 2>/dev/null || dpkg-query -S "${path#/usr}")
            pkg=${pkg%%:*}
            if [[ -f /usr/share/doc/$pkg/copyright ]]; then
                cp "/usr/share/doc/$pkg/copyright" "$root/$doc/$pkg.copyright"
            fi
        fi
    done < <(awk '$2=="=>" {print $1,$3}' linked.txt | sort -u)
}
bundle native '^lib(wx|ass\.|boost_|icu|ffms2|fftw3|hunspell|uchardet|portal|jpeg|tiff|notify|pcre2-32|secret|avcodec|avformat|avutil|swscale|swresample|webp|jbig|deflate|vpx|dav1d|Xtst|gcrypt|gpg-error|zstd|lzma)' native/usr/bin/aegisub
strip --strip-unneeded native/"$lib"/*.so.*
patchelf --force-rpath --set-rpath '$ORIGIN/../lib/aegisub-dark' native/usr/bin/aegisub
ldd -r native/usr/bin/aegisub > native.ldd
if grep -E 'not found|undefined symbol' native.ldd; then exit 1; fi
# Keep the original internal layout for AppImage and Flatpak.
cp -a native portable
share=native/usr/share
id=io.github.ufalsalman.AegisubDark
old=org.aegisub.Aegisub
mv "$share/aegisub" "$share/$name"
mv "$share/locale" "$share/$name/"
mv native/usr/bin/aegisub "native/$lib/aegisub"
patchelf --force-rpath --set-rpath '$ORIGIN' "native/$lib/aegisub"
cat > "native/usr/bin/$name" <<'EOF'
#!/bin/sh
export AEGISUB_DATA_DIR="${AEGISUB_DATA_DIR:-/usr/share/aegisub-dark}"
export AEGISUB_USER_DIR="${AEGISUB_USER_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/aegisub-dark}"
exec /usr/lib/aegisub-dark/aegisub "$@"
EOF
chmod 755 "native/usr/bin/$name"
for file in "$share"/{applications,metainfo,icons/hicolor/*/apps}/"$old".*; do
    mv "$file" "${file/$old/$id}"
done
sed -i -e "s/^Icon=.*/Icon=$id/" -e 's/^Name\(\[[^]]*\]\)\?=.*/Name\1=Aegisub Dark/' \
    -e 's/^\(TryExec\|Exec\)=aegisub/\1=aegisub-dark/' "$share/applications/$id.desktop"
sed -i -e "s/$old/$id/g" -e 's|<name>Aegisub</name>|<name>Aegisub Dark</name>|' "$share/metainfo/$id.metainfo.xml"
desktop-file-validate "$share/applications/$id.desktop"
ldd -r "native/$lib/aegisub" > native.ldd
if grep -E 'not found|undefined symbol' native.ldd; then exit 1; fi
size=$(du -sk native/usr | cut -f1)
mkdir native/DEBIAN
cat > native/DEBIAN/control <<EOF
Package: $name
Version: $version-$release
Architecture: amd64
Section: video
Priority: optional
Maintainer: $author
Homepage: $url
Installed-Size: $size
Depends: libc6 (>= 2.35), libstdc++6 (>= 12), libgtk-3-0, libgl1, libopengl0, libglx0, libpulse0, libasound2, libfontconfig1, libx11-6, libxi6, libxext6, libxkbcommon0, libexpat1, zlib1g
Description: $summary
EOF
dpkg-deb -Zxz -z4 --root-owner-group --build native "$out/$deb"
rm -r native/DEBIAN
cat > build.spec <<EOF
Name: $name
Version: $version
Release: $release
Summary: $summary
License: BSD-3-Clause AND LGPL-2.1-or-later AND GPL-2.0-or-later
URL: $url
AutoReqProv: no
Requires: glibc >= 2.35, libstdc++.so.6(GLIBCXX_3.4.30)(64bit), libgtk-3.so.0()(64bit), libGL.so.1()(64bit), libGLX.so.0()(64bit), libOpenGL.so.0()(64bit), libpulse.so.0()(64bit), libasound.so.2()(64bit), libfontconfig.so.1()(64bit), libXi.so.6()(64bit), libXext.so.6()(64bit), libxkbcommon.so.0()(64bit), libexpat.so.1()(64bit), libz.so.1()(64bit)
%global __os_install_post %{nil}
%global _build_id_links none
%description
$summary
%install
mkdir -p %{buildroot}
cp -a $PWD/native/usr %{buildroot}/
%files
/usr/bin/$name
/$lib
/$doc
/usr/share/$name
/usr/share/applications/*.desktop
/usr/share/metainfo/*.xml
/usr/share/icons/hicolor/*/apps/*
EOF
rpmbuild --define "_topdir $PWD/rpmbuild" -bb build.spec
cp "rpmbuild/RPMS/x86_64/$rpm" "$out/"
cat > native/.PKGINFO <<EOF
pkgname = $name
pkgbase = $name
pkgver = $version-$release
pkgdesc = $summary
url = $url
builddate = $(date +%s)
packager = $author
size = $((size*1024))
arch = x86_64
license = BSD-3-Clause
EOF
for dep in 'glibc>=2.35' gcc-libs gtk3 libglvnd libpulse alsa-lib fontconfig libxi libxext libxkbcommon expat zlib; do
    echo "depend = $dep" >> native/.PKGINFO
done
bsdtar --format=mtree --options='!all,type,uid,gid,mode,time,size,sha256,link' -czf native/.MTREE -C native .PKGINFO usr
bsdtar --zstd -cf "$out/$arch" -C native .PKGINFO .MTREE usr
mkdir AppDir
cp -a portable/usr AppDir/
mv AppDir/usr/share/locale AppDir/usr/share/aegisub/
cp -a /usr/share/glib-2.0 AppDir/usr/share/
cp -a /usr/share/icons/Adwaita AppDir/usr/share/icons/
cp -a "$sys/gdk-pixbuf-2.0/2.10.0/loaders" AppDir/usr/lib/
cp "$sys/gdk-pixbuf-2.0/gdk-pixbuf-query-loaders" AppDir/usr/bin/
bundle AppDir '^lib(gtk-3|gdk|gmodule|glib-2|gio-2|gobject|pango|cairo|atk|epoxy|fribidi|harfbuzz|fontconfig|freetype|png|pixman|thai|datrie|graphite|pcre|ffi|atspi|rsvg|xml2|brotli|wayland|xkbcommon|X[a-z]|xcb|X11|Xau|Xdmcp|expat|uuid|mount|blkid|selinux|dbus|bz2|z\.)' portable/usr/bin/aegisub AppDir/usr/lib/loaders/*.so
cp AppDir/usr/share/applications/*.desktop AppDir/
sed -i '/^TryExec=/d' AppDir/*.desktop
cp AppDir/usr/share/icons/hicolor/64x64/apps/*.png AppDir/
ln -s org.aegisub.Aegisub.png AppDir/.DirIcon
install -m755 "$src/packages/linux/AppRun" AppDir/
mksquashfs AppDir app.squashfs -comp zstd -noappend -all-root -no-progress -processors "${JOBS:-4}"
cat runtime app.squashfs > "$out/$image"
chmod +x "$out/$image"
test "$("$out/$image" --appimage-offset)" = "$(stat -c%s runtime)"
flatpak=$name-$version-x86_64.flatpak
bash "$src/packages/linux/flatpak.sh" "$out/$flatpak"
cd "$out"
sha256sum "$deb" "$rpm" "$arch" "$image" "$flatpak" > SHA256SUMS
