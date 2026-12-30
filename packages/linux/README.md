# Linux x86-64 packages

From a full Git checkout on an x86-64 Linux host with Docker, run:

```sh
JOBS=4 ./packages/linux/build.sh
```

The default output is `../build` relative to the repository. Set `OUT` to
an absolute directory to change it. Run `sha256sum -c SHA256SUMS` there.
Docker builds as root. Use a fresh output directory when changing compiler
or dependency flags; `.work` holds cached downloads, builds and staging trees.
The AppImage continuous runtime is pinned by checksum. If it changes upstream,
review the release before updating the pin in `compile.sh`.

Ubuntu 22.04 provides the glibc 2.35 baseline. Target Debian 12 / Ubuntu
22.04 or newer, Fedora/openSUSE with compatible system libraries, and Arch.
Native packages share `/usr/bin/aegisub` and desktop files with upstream and
conflict with `aegisub`. Use apt, dnf/zypper or pacman -U to resolve dependencies.
The AppImage includes GTK 3; run with `--appimage-extract-and-run` without FUSE.
Use a desktop D-Bus session, X11 or XWayland, system OpenGL, ALSA/PulseAudio
and optional Hunspell dictionaries. GTK theme availability varies by host.

Outputs are unsigned. For public redistribution review the bundled library
notices in `/usr/share/licenses/aegisub-dark` and provide corresponding source
for dependencies whose licenses require it.
