# SliTaz flavor integration

This directory contains the ZIVNZ-specific Metier flavor metadata and filesystem overlay.

The build script copies the official SliTaz `core-x86_64` flavor into its workspace, replaces only the flavor receipt, and merges `addfiles/` into the upstream overlay. The official package list is deliberately retained so the Cocon desktop, login, package manager, kernel and Tazinst installer stay aligned with the SliTaz release.

Do not copy UmbrelOS, Debian, systemd, Rugix or Docker build assumptions into this flavor. SliTaz 5.1 uses its own package tools, init system, Metier image builder and Tazinst installer.
