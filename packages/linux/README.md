# Linux x86-64 packages

From a full Git checkout on an x86-64 Linux host with Docker, run:

```sh
JOBS=4 ./packages/linux/build.sh
```

The terminal and GitHub Actions job summary show the build status and total
elapsed time (`HH:MM:SS`), including Docker startup, dependency installation,
compilation and packaging. Separate CI verification and upload steps are excluded.

The default output is `../build` relative to the repository. Set `OUT` to
an absolute directory to change it. Run `sha256sum -c SHA256SUMS` there.
Docker builds as root. Use a fresh output directory when changing compiler
or dependency flags; `.work` holds cached downloads, builds and staging trees.
The AppImage continuous runtime is pinned by checksum. If it changes upstream,
review the release before updating the pin in `compile.sh`.

Ubuntu 22.04 provides the glibc 2.35 baseline. Target Debian 12 / Ubuntu
22.04 or newer, Fedora/openSUSE with compatible system libraries, and Arch.
Native packages install `aegisub-dark` alongside `aegisub` or `aegisub-wxqt`.
Run `aegisub-dark` or select **Aegisub Dark**. Automation and translations live
under `/usr/share/aegisub-dark`; the default profile (including cache and logs)
is `$XDG_CONFIG_HOME/aegisub-dark` or `~/.config/aegisub-dark`. Existing
profiles are left untouched. Use apt, dnf/zypper or pacman -U to install.
The AppImage includes GTK 3; run with `--appimage-extract-and-run` without FUSE.
Use a desktop D-Bus session, X11 or XWayland, system OpenGL, ALSA/PulseAudio
and optional Hunspell dictionaries. GTK theme availability varies by host.

## Flatpak and GitHub Actions

The fifth output is a standalone Flatpak bundle. `flatpak.sh` repackages the
same compiled native files under `/app` and uses GNOME Platform 50 for GTK 3.
The runtime is downloaded separately from Flathub. From the output directory:

```sh
flatpak remote-add --user --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
flatpak install --user flathub org.gnome.Platform//50
flatpak install --user --bundle ./aegisub-dark-9978-x86_64.flatpak
flatpak run io.github.ufalsalman.AegisubDark
```

Use the filename for your build. The sandbox permits read/write access to
Documents, Videos and Downloads, X11/XWayland, IPC, GPU and PulseAudio. It
requests GTK file portals and has no blanket home or network permission.
This workflow does not submit a source manifest to Flathub.

On GitHub, choose **Actions → Linux packages → Run workflow**. The manual
job uploads all five packages and `SHA256SUMS` together as one artifact.

Outputs are unsigned. For public redistribution review the bundled library
notices in `/usr/share/licenses/aegisub-dark` and provide corresponding source
for dependencies whose licenses require it.
