# Changelog

## 2.1.1

- Rollback test: the simulated failure now reaches the self-test. It was passed as
  an environment variable, which `with-contenv` discards; the test therefore ran
  as a normal update and never rolled back. It is an argument now, and the
  rollback test always takes the rollback path.

## 2.1.0

- **Package updates by the app itself**, daily at `update_time` (default 03:00),
  within the Debian release of the image. CUPS, Avahi and D-Bus restart for a few
  seconds when packages changed.
- **Last good state**: after an update that passes the self-test, the app keeps
  the package files that differ from its image and restores them at every start.
- **Rollback**: an update that fails the self-test is undone by a restart of the
  app; updates pause for 7 days; notifications before and after.
- **Watchdog** switched on by the app at its first start.
- **Notifications** in Home Assistant and optionally as a push (`notify_service`,
  `notify_title`).
- Self-test runs daily and at every start, also without a restart from outside.
  After a restart of Home Assistant the app publishes its last result again.
  New attribute `updates`.
- Options `package_updates`, `update_time`, `notify_service`, `notify_title`.
- The base image is pinned in the `FROM` line, so Dependabot can propose new versions.

## 2.0.6

- Watchdog: with *Watchdog* switched on, the Supervisor restarts the app when
  port 631 stops answering or the container stops unexpectedly.

## 2.0.5

- Self-test: call `ipptool` with `-t`. Without it ipptool prints a table, the
  DNS-SD name was never found and every shared queue counted as unregistered.

## 2.0.4

- Self-test no longer reports a false Bonjour error. With `enable-reflector=yes`
  Avahi does not cache answers from its own host, so the lookup inside the app
  can never see the app's own announcements. In that case the test asks CUPS for
  the queue's `printer-dns-sd-name` (via `ipptool`, new package `cups-ipp-utils`).
- Per-queue attributes: `bonjour` (`announced`, `registered with Avahi ...`,
  `missing`, `not shared`), `dns_sd_name`, `seen_in_lookup`, `airprint_urf_seen`.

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
