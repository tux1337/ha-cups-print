# Changelog

## 2.0.3

- Self-test diagnostics: `mdns_service_types` (all service types Avahi sees),
  `cups_settings` (sharing settings from `cupsctl`) and `cups_log` (latest lines
  of the CUPS error log).

## 2.0.2

- Self-test: the Bonjour lookup now ends on its own and writes line by line.
  Killed by timeout, avahi-browse lost its buffered output, so every queue
  looked unannounced. Up to three attempts, 10 s apart.
- New attributes `mdns_ipp_services` and `mdns_error` show what the lookup saw.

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
