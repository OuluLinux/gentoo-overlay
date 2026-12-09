# Agents Log
- 2025-10-04T09:46:58Z: Initialized Book logging system; recorded initial chapter and compact summary.
- 2026-09-23T10:40:00Z: Diagnosed and fixed `portage.exception.PermissionDenied` on `profiles/thirdpartymirrors` for the overlay on the `/yhteinen` ntfs3 share (portage `userfetch` subprocess could not traverse 0770 `/yhteinen/active`; fix `chmod o+x`). Documented in README.md Troubleshooting and IN_PROGRESS.md.
- 2026-12-09T16:50:00Z: Added draft `x11-drivers/xlibre-xorgxrdp-0.10.5` ebuild (AUR XLibre patches ported to 0.10.5, `x11-base/xlibre-server:=[xorg]` dep, blocks `net-misc/xorgxrdp`). Manifest generated; `emerge -pv` resolves except the expected blocker on installed `net-misc/xorgxrdp`. Compile untested until Xlibre migration installs `xlibre-server`.
