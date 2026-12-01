# Changelog

## 2.0.1

- Fix the self-test ending silently: bashio enables errexit, and the expected
  timeout of the Bonjour lookup stopped the script before it reported anything.

## 2.0.0

- First release in this repository.
- Debian 13 (trixie) base, pinned to `ghcr.io/hassio-addons/debian-base:9.6.0`.
- Security updates are applied on every version.
- Administrator password as an app option instead of a fixed value in the image.
- Optional fixed mDNS host name.
- Self-test after every start, published as `sensor.cups_selftest`.
- Samba, sudo and editor tools removed; they were not part of the print path.
