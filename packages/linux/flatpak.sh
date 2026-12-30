#!/bin/bash
set -euo pipefail
# Reuse the native payload (including its relative RPATH), with GTK from GNOME.
cd /ws/build/.work
id=io.github.ufalsalman.AegisubDark
old=org.aegisub.Aegisub
runtime=50
rm -rf flatpak-app flatpak-repo
mkdir -p flatpak-app/var
cp -a portable/usr flatpak-app/files
share=flatpak-app/files/share
mv "$share/locale" "$share/aegisub/"
for file in "$share"/{applications,metainfo,icons/hicolor/*/apps}/"$old".*; do
    mv "$file" "${file/$old/$id}"
done
sed -i -e "s/$old/$id/g" -e 's/^Name\(\[[^]]*\]\)\?=.*/Name\1=Aegisub Dark/' "$share/applications/$id.desktop"
sed -i -e "s/$old/$id/g" -e 's|<name>Aegisub</name>|<name>Aegisub Dark</name>|' "$share/metainfo/$id.metainfo.xml"
desktop-file-validate "$share/applications/$id.desktop"
cat > flatpak-app/metadata <<EOF
[Application]
name=$id
runtime=org.gnome.Platform/x86_64/$runtime
sdk=org.gnome.Sdk/x86_64/$runtime
EOF
flatpak build-finish --command=aegisub --share=ipc --socket=x11 --socket=pulseaudio \
    --device=dri --filesystem=xdg-documents --filesystem=xdg-videos --filesystem=xdg-download \
    --env=AEGISUB_DATA_DIR=/app/share/aegisub --env=GTK_USE_PORTAL=1 flatpak-app
# Docker disallows the icon validator's nested namespaces. This flag affects
# only build-time validation of the repository's own icons.
flatpak build-export --disable-sandbox flatpak-repo flatpak-app stable
flatpak build-bundle --runtime-repo=https://flathub.org/repo/flathub.flatpakrepo \
    flatpak-repo "$1" "$id" stable
