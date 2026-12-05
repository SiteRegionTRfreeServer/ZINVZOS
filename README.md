# ZIVNZ OS

**Technology without limits.**

ZIVNZ OS is an x86_64 desktop distribution based on **SliTaz GNU/Linux 5.1**. The project keeps SliTaz as its system base and is developing its own desktop layer incrementally.

## Current architecture

- **Base system:** SliTaz GNU/Linux 5.1 (x86_64).
- **Window manager:** Openbox from the SliTaz flavor.
- **ZIVNZ desktop layer:** ZIVNZ Desktop Shell and ZIVNZ Control Center, developed in this repository.
- **UI toolkit for the first shell iteration:** GTKdialog, using the GTK stack available in SliTaz.
- **File manager and system utilities:** SliTaz applications for now; these are not represented as original ZIVNZ components.
- **Live image builder:** SliTaz Metier, derived from the official `core-x86_64` flavor.
- **Installer and boot:** SliTaz Tazinst and the upstream BIOS/UEFI boot path.
- **CI:** GitLab validates the desktop scripts and builds the ISO.

## ZIVNZ Desktop — first implementation

The first implementation adds original ZIVNZ-owned integration and UI components:

- **ZIVNZ Desktop Shell:** a compact dock-style launcher for Files, Terminal, Software, System Monitor and Screenshot.
- **ZIVNZ Control Center:** a ZIVNZ-branded control window with system identification and shortcuts to the system tools.
- **ZIVNZ application launcher:** a restricted launcher that resolves known tools with SliTaz-compatible fallbacks.
- **Autostart integration:** starts the ZIVNZ shell in the graphical session.
- **Visual identity:** ZIVNZ dark GTK/Openbox theme, red accents, wallpaper and logo.

This is the first desktop-shell milestone, not yet a complete replacement for every upstream desktop service. Openbox remains the window manager; the file manager, package manager and monitor are still SliTaz applications. The older Cocon panel and dock defaults are disabled to avoid duplicating the ZIVNZ shell. Further milestones can replace these remaining services with ZIVNZ-native implementations.

## OS identification

The image installs `/etc/os-release` with:

- `ID=zivnz`
- `ID_LIKE=slitaz`
- `VERSION_ID=0.2.0`
- `VARIANT_ID=zivnz-desktop`

The base distribution remains identifiable through `ID_LIKE` and the release metadata.

## Build locally

On a Linux host with Mercurial, xorriso, mtools, cpio, gzip and xz installed:

```sh
sudo apt-get install mercurial xorriso mtools cpio gzip xz-utils
./scripts/build-slitaz.sh
```

The build script fetches the official SliTaz Metier builder and flavors repository, derives the ZIVNZ flavor from `core-x86_64`, adds the GTKdialog runtime dependency, applies `distro/slitaz/addfiles`, checks dependencies and builds the ISO into `dist/`.

Environment overrides:

- `SLITAZ_WORKSPACE`: build/cache workspace (default: `.slitaz-work`).
- `SLITAZ_CHANNEL`: SliTaz package channel (default: `cooking`).
- `SLITAZ_METIER_URL` and `SLITAZ_FLAVORS_URL`: upstream Mercurial repository URLs.

## GitLab CI

The `validate` job checks shell syntax, desktop entry points, OS identification and required branding files. The `build-amd64` job creates a BIOS/UEFI hybrid ISO and publishes it with SHA-256 checksums.

## Upstream

- SliTaz: https://www.slitaz.org/en/
- SliTaz 5.1 handbook: https://doc.slitaz.org/handbook/get.html
- GTKdialog: https://github.com/step-/gtkdialog
- Metier manual: https://doc.slitaz.org/manuals/metier/metier.en.html

SliTaz, Openbox and GTKdialog retain their respective upstream licenses and notices. ZIVNZ Desktop Shell, Control Center, launcher, branding and integration files are maintained in this repository.
