# Maintaining the repository

## What runs where

There is no CI. Home Assistant builds the app on each device from this
repository, and the app updates its Debian packages itself
([updates](updates.md)). The repository changes for new features, fixes and a
new base image.

## Base image

The Dockerfile pins `ghcr.io/hassio-addons/debian-base` to one version. A moving
tag would turn any rebuild into an unreviewed upgrade; `stable` switched from
Debian 12 to Debian 13 in 2025.

Dependabot (`.github/dependabot.yml`, no GitHub Actions) opens a pull request
when a new version of the base image appears. To take it:

1. merge the pull request, or close it to skip that version;
2. raise `version` in `cups/config.yaml` and add a line to `cups/CHANGELOG.md`;
3. push. Devices see the update within about 3 hours, or at once with
   *Check for updates* in the app store.

A new major version of the base image usually means a new Debian release. Take it
only after testing it on one device.

Dependabot pauses only when its own pull requests are left untouched for 90 days;
merging or closing them keeps it active. No regular commits are needed.

## Releasing

- Every change to the app needs a new `version`, otherwise Home Assistant does
  not offer it.
- Devices update through **Update**, which builds first. **Rebuild** deletes the
  running image first and is never the way to update.
- The persistent printer configuration (`/addon_configs/<id>_cups/cups`) is never
  part of the repository.

## Testing on a device

Files in the app's config folder start a run by hand:

| File | Effect |
|---|---|
| `run-update-now` | runs the daily package update and self-test now |
| `test-rollback` | pretends that an update broke the self-test; the app sends the rollback notification, restarts itself and reports the result. No package changes, updates do not pause |

The app deletes the file when it starts the run.

## Pitfalls the self-test ran into

- **bashio switches on `errexit`, `nounset` and `pipefail`.** Scripts that expect
  failing commands have to switch them off, or they end silently at the first one.
- **`avahi-browse` writes to a file in blocks.** Ended by `timeout`, it loses its
  output; use `--terminate` and `stdbuf -oL`.
- **With `enable-reflector=yes`, Avahi does not cache answers from its own host**
  (`avahi-core/server.c`, `handle_response_packet`). The app's own announcement is
  invisible from inside; the test asks CUPS for `printer-dns-sd-name` instead.
- **`ipptool` prints a table without `-t`**, not `name (type) = value`.
