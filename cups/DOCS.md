# CUPS print server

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

## Self-test: `sensor.cups_selftest`

After every start the app checks each queue **without printing**: the scheduler
runs, the queue is enabled and accepts jobs, a test page renders through the
queue's driver into a temporary file, and shared queues are announced via
Bonjour. While Avahi runs as a reflector it ignores answers from its own host,
so the test then asks CUPS for the queue's registered DNS-SD name instead. The result is published as `sensor.cups_selftest` (`ok` or `error`,
details in the attributes). For a daily check with alerts, import the blueprint
`blueprints/automation/cups_selftest.yaml` from the repository: it restarts the
app every night and notifies you on `error` or when no result arrives.

The sensor is set through the REST API and is not restored after a Home
Assistant restart; it reappears with the next start of the app.

## Watchdog

Switch on **Watchdog** on this page: the Supervisor then restarts the app when
port 631 stops answering or the container stops unexpectedly.

## Updates

Every change gets a new version. Home Assistant then offers an update, builds
the new image while the old one keeps running and switches only after the build
succeeded. Do not use **Rebuild** to update: it deletes the running image first.

## Not included

Proprietary vendor drivers (for example the HPLIP binary plug-in for host-based
HP LaserJets, Canon UFR II) cannot be shipped in the image.
