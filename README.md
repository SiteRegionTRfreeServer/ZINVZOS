# ZIVNZ OS

**Technology without limits.**

ZIVNZ OS is an independent desktop distribution based on **SliTaz GNU/Linux 5.1 (x86_64)** and its **Cocon** GTK3 desktop. UmbrelOS is no longer the operating-system base and its former image-build pipeline has been removed from this branch.

## Current architecture

- **Base:** SliTaz GNU/Linux 5.1, x86_64.
- **Desktop:** Cocon (GTK3 applications + Openbox), customized with ZIVNZ branding and defaults.
- **Live image builder:** SliTaz Metier, using the official `core-x86_64` flavor as its starting point.
- **Package source:** official SliTaz stable x86_64 package channel.
- **Installer:** the SliTaz Tazinst installer inherited from the core flavor.
- **Boot:** hybrid x86_64 ISO for BIOS and UEFI, using SliTaz's GRUB2 boot path.
- **CI:** GitLab validates the flavor and builds the ISO. Downloaded SliTaz packages are cached between pipelines.

## ZIVNZ desktop identity

The first customization layer provides:

- ZIVNZ dark GTK theme (near-black surfaces and red accents).
- ZIVNZ wallpaper and logo.
- Cocon wallpaper, panel and dock defaults.
- ZIVNZ release identification in the live environment.

Cocon remains the actual desktop environment; this project customizes it rather than replacing it with GNOME or another desktop.

## Build locally

On a Linux host with Mercurial, xorriso, mtools, cpio, gzip and xz installed:

```sh
sudo apt-get install mercurial xorriso mtools cpio gzip xz-utils
./scripts/build-slitaz.sh
```

The script fetches the official SliTaz Metier builder and flavors repository, derives the ZIVNZ flavor from `core-x86_64`, applies the files in `distro/slitaz/addfiles`, checks dependencies and builds the ISO into `dist/`.

Environment overrides:

- `SLITAZ_WORKSPACE`: build/cache workspace (default: `.slitaz-work`).
- `SLITAZ_CHANNEL`: SliTaz package channel (default: `stable`).
- `SLITAZ_METIER_URL` and `SLITAZ_FLAVORS_URL`: upstream Mercurial repository URLs.

## GitLab CI

The `validate` job checks the build scripts and branding files. The `build-amd64` job creates a BIOS/UEFI hybrid ISO and publishes it as a pipeline artifact together with its checksum.

The first pipeline also verifies the availability of the upstream flavor and the SliTaz package dependencies. The target of **15 minutes for incremental builds is a performance goal, not a measured guarantee**.

## Upstream

- SliTaz: https://www.slitaz.org/en/
- SliTaz 5.1 release notes: https://doc.slitaz.org/releases/5.1/relnotes.en.html
- Cocon manual: https://doc.slitaz.org/manuals/cocon/cocon.en.html
- Metier manual: https://doc.slitaz.org/manuals/metier/metier.en.html

SliTaz and Cocon retain their respective upstream licenses and notices. ZIVNZ branding and integration files are maintained in this repository.
