# ZIVNZ OS

ZIVNZ OS is a desktop-oriented derivative of the Umbrel OS codebase.

## Current direction

- Debian Trixie and the upstream Linux kernel / Rugix image pipeline.
- AMD64 as the first supported build target.
- A customized GNOME desktop session with Wayland and GDM.
- A ZIVNZ GNOME Shell theme, wallpaper, and Plymouth boot splash.
- The upstream Umbrel dashboard and application services remain available.
- No separate ZIVNZ Store is being added. The upstream Umbrel app ecosystem is not removed by this decision.

## Build

The GitLab CI pipeline validates the desktop integration and builds the AMD64 system image and USB installer. Build outputs and SHA-256 checksums are published to the GitLab Generic Package Registry.

For a local build, follow the upstream build instructions in packages/os/README.md. The build requires Docker with Buildx and the dependencies documented upstream.

## Upstream and licensing

This repository imports the upstream source from getumbrel/umbrel. Keep upstream notices and the upstream license intact. The current upstream LICENSE.md is PolyForm Noncommercial 1.0.0; this fork must comply with that license and all third-party component licenses. Do not assume commercial redistribution is permitted.

ZIVNZ branding assets and ZIVNZ-specific build integration are maintained in this repository.
