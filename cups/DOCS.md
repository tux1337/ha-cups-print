# HA-Cups-Print

Shares printers on your network via IPP and AirPrint, so iPhones, iPads, Macs,
Windows and Android can print to printers that cannot do that by themselves.

The image carries the free Debian driver set: HPLIP/hpcups, Gutenprint, foo2zjs,
SpliX, brlaser, Epson ESC/P-R, the OpenPrinting PPDs and everything in
`printer-driver-all`. Driverless IPP Everywhere printers work without any driver.

## Setup

1. Set **Administrator password** and start the app.
2. Open `http://<home-assistant-ip>:631`, go to *Administration → Add Printer* and
   log in as user `print` with that password.
3. Tick *Share This Printer*. The printer is then announced via Bonjour/AirPrint.

Printers, PPDs and certificates are stored in the app's own folder
(`/addon_configs/<id>_cups/cups`) and are part of Home Assistant backups.
Updates never touch them.

## Options

| Option | |
|---|---|
| `admin_password` | Password of the CUPS administrator `print`. Empty locks the administration. |
| `mdns_hostname` | Optional fixed Bonjour host name; printers are announced as `<printer> @ <host name>`. |
| `package_updates` | Daily Debian package updates with rollback to the last good state (default on). |
| `update_time` | When the daily update and self-test run, default `03:00` (00:00 to 22:59). |
| `notify_service` | Optional push target, for example `notify.mobile_app_my_phone`. |
| `notify_title` | Title of the notifications, default `HA-Cups-Print`. |

## What the app does by itself

- **Package updates** every day at `update_time`. CUPS restarts for a few
  seconds when packages changed.
- **Self-test** after every update, every day and at every start, without
  printing anything. Result: `sensor.cups_selftest` (`ok` or `error`).
- **Rollback**: when an update fails the self-test, the app goes back to the last
  state that passed it, pauses updates for 7 days and notifies you.
- **Watchdog**: switched on at the first start; the Supervisor then restarts the
  app when port 631 stops answering. Switch it off on this page if you do not
  want it.
- **Notifications** in Home Assistant, and as a push via `notify_service`.

An app that does not run cannot report it. For that, the repository has an
optional guard blueprint (`blueprints/automation/cups_selftest.yaml`) that
restarts the app and notifies you when no self-test result arrives for 26 hours.

Details: `docs/updates.md` and `docs/monitoring.md` in the repository.

## Updating the app

Use **Update** and tick **Create backup**; the old container keeps printing until
the new image is built. Never use **Rebuild** to update: it deletes the running
image first.

## Not included

Proprietary vendor drivers (for example the HPLIP binary plug-in for host-based
HP LaserJets, Canon UFR II) cannot be shipped in the image.
