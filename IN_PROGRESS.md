## Next Steps
- Read the outstanding Gentoo news item with `eselect news read`; festival now builds and installs without failures, so no other changes are pending.

## Progress
- 2026-09-23: Fixed `portage.exception.PermissionDenied: .../profiles/thirdpartymirrors` when emerging with the overlay on the `/yhteinen` ntfs3 share (portage `userfetch` subprocess could not traverse 0770 `/yhteinen/active`; fix `chmod o+x`). Documented in README.md Troubleshooting and IN_PROGRESS.md.
- 2026-09-23: Rebuilt `sci-electronics/magic-8.3.582` with compiler-compat and termio-compat patches. Fixed three issues in the ebuild: (1) the patches modify `scripts/configure.in` which is renamed to `configure.ac` by `src_prepare`, so added `autotools` inherit and `eautoreconf` to regenerate the configure script from the patched `configure.ac`; (2) `termio_compat.h` was not in the source tree, so added `cp` in `src_prepare` to copy it to `${S}`; (3) `INSTALL_LIBDIR` was hardcoded to `@DIST_DIR@/lib` instead of `${libdir}`, causing files to install to `lib` instead of `lib64`, so added `sed` to fix the libdir.

## Related Information
- Build log: `/var/tmp/portage/app-accessibility/festival-2.5.1/temp/build.log` existed for the last run but Portage removed it after a successful install; reruns will generate a new log in the same path if needed.
