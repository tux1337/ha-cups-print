<p align="center">
  <img src="cups/logo.png" alt="CUPS print server" width="420">
</p>

<h1 align="center">Home Assistant apps</h1>

<p align="center">
  Apps (formerly add-ons) for Home Assistant OS and Supervised installations.
</p>

<p align="center">
  <a href="https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2Ftux1337%2Fha-apps">
    <img src="https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg" alt="Add this repository to my Home Assistant">
  </a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/dynamic/yaml?url=https%3A%2F%2Fraw.githubusercontent.com%2Ftux1337%2Fha-apps%2Fmain%2Fcups%2Fconfig.yaml&query=%24.version&label=CUPS%20app&color=038FC7" alt="CUPS app version">
  <img src="https://img.shields.io/badge/arch-aarch64%20%7C%20amd64-41BDF5" alt="Architectures: aarch64, amd64">
  <img src="https://img.shields.io/badge/base-Debian%2013-A81D33?logo=debian&logoColor=white" alt="Debian 13">
  <img src="https://img.shields.io/badge/Home%20Assistant-app-41BDF5?logo=homeassistant&logoColor=white" alt="Home Assistant app">
  <img src="https://img.shields.io/github/license/tux1337/ha-apps?color=4CAF50" alt="MIT license">
</p>

---

## Apps

| | App | What it does |
|:---:|---|---|
| <img src="cups/icon.png" width="48" alt=""> | **[CUPS print server](#cups-print-server)** | Turns any printer on your network into an AirPrint and IPP printer, with a broad free driver set and a self-test that never prints |

---

## CUPS print server

Your printer has no AirPrint, but your phone has no driver. This app sits in between:
Home Assistant becomes the print server, announces the printer via Bonjour, runs the
printer's driver, and hands finished print data to the printer.

```mermaid
flowchart LR
    subgraph Clients
        A[iPhone / iPad]
        B[Mac]
        C[Windows]
        D[Android]
    end
    subgraph HA[Home Assistant]
        S["CUPS print server<br/>Avahi · CUPS · driver"]
    end
    P[(Printer)]
    A -- AirPrint --> S
    B -- AirPrint / IPP --> S
    C -- IPP --> S
    D -- IPP --> S
    S -- "socket · LPD · IPP · USB" --> P
```

### Features

- 🖨️ **AirPrint and IPP** for iOS, iPadOS, macOS, Windows and Android, without any client driver
- 🧰 **Broad free driver set**: HPLIP/hpcups, Gutenprint, foo2zjs, SpliX, brlaser, Epson ESC/P-R,
  the OpenPrinting PPDs and everything in `printer-driver-all`; driverless IPP Everywhere printers need nothing
- ✅ **Self-test after every start** that renders a test page through each queue's driver into a
  temporary file, so nothing is printed, and reports the result as `sensor.cups_selftest`
- 💾 **Printers survive updates**: queues, PPDs and certificates live in the app's own folder and are
  part of your Home Assistant backups
- 🔒 **No secrets in the image**: the administrator password is an app option, and without it the
  administration stays locked
- 📌 **Pinned base image** (Debian 13), with current security updates applied on every new version
- 🩺 **Watchdog** and a **blueprint** for a nightly check with alerts
- 🔌 Network printers (socket, LPD, IPP) and USB printers

### Installation

1. Click the button above, or go to **Settings → Apps → App store → ⋮ → Repositories** and add
   `https://github.com/tux1337/ha-apps`.
2. Install **CUPS print server**. The image is built on your device, which takes a while on a Raspberry Pi.
3. Under **Configuration**, set an **Administrator password**, then start the app.

### Adding a printer

1. Open `http://<home-assistant-ip>:631` and go to **Administration → Add Printer**.
2. Log in as user **`print`** with the administrator password.
3. Pick the printer, choose the driver, and tick **Share This Printer**.

That's it: the printer now shows up in the print dialogue of every AirPrint device on the network.
Windows adds it as `http://<home-assistant-ip>:631/printers/<queue-name>`.

### Options

| Option | Default | |
|---|---|---|
| `admin_password` | *(empty)* | Password of the CUPS administrator `print`. Empty locks the administration pages. |
| `mdns_hostname` | *(container name)* | Fixed Bonjour host name. Printers are announced as `<printer> @ <host name>`. Set it to keep the name that AirPrint devices already know. |

### Self-test

After every start, the app checks every queue without printing anything:

| Check | |
|---|---|
| Scheduler | CUPS is running |
| Queue | enabled and accepting jobs |
| Driver | a test page renders through the queue's PPD filters into printer data, written to a temporary file |
| Bonjour | shared queues are announced; while Avahi runs as a reflector (it then ignores its own host's answers), CUPS is asked for the queue's registered DNS-SD name instead |

The result is published as **`sensor.cups_selftest`**, with the state `ok` or `error`. The attributes
hold the details for each queue and the CUPS, HPLIP and Debian versions.

### Nightly check and alerts (blueprint)

[![Import the blueprint into my Home Assistant](https://my.home-assistant.io/badges/blueprint_import.svg)](https://my.home-assistant.io/redirect/blueprint_import/?blueprint_url=https%3A%2F%2Fgithub.com%2Ftux1337%2Fha-apps%2Fblob%2Fmain%2Fblueprints%2Fautomation%2Fcups_selftest.yaml)

The blueprint [`cups_selftest.yaml`](blueprints/automation/cups_selftest.yaml) turns the self-test into
a daily check:

| When | What |
|---|---|
| restart time (03:00) | restarts the app, which runs the self-test |
| a result arrives | runs your notification if the result is `error` |
| check time (03:20) | runs your notification if no result arrived since the restart, for example because the app did not start after an update |

Pick any action as notification and use `{{ message }}` for the text, for example:

```yaml
action: notify.mobile_app_my_phone
data:
  title: Printer
  message: "{{ message }}"
```

The trigger and the alert live in Home Assistant on purpose, outside the app: an app that does not
start cannot report that it did not start.

> [!NOTE]
> The sensor is set through the REST API. After a restart of Home Assistant it is gone until the app
> starts again.

### Watchdog

Switch on **Watchdog** on the app's page. The Supervisor then checks port 631 from outside and
restarts the app when CUPS stops answering or the container stops unexpectedly.

### Updates

Every change to the app gets a new version, and Home Assistant offers it as an update.

| | What happens | If the build fails |
|---|---|---|
| **Update** | builds the new image while the old one keeps running, and switches only after success | nothing changes, the old container keeps printing |
| **Rebuild** | deletes the running image first, then builds | no print server until the build works again |

> [!IMPORTANT]
> Update through **Update**, never through **Rebuild**. Tick **Create backup** first: a backup of a
> locally built app contains its image, so restoring it brings back exactly the previous state.

### Drivers

| Driver | Typical printers |
|---|---|
| HPLIP / hpcups | HP inkjets, OfficeJets, DeskJets, most LaserJets |
| Gutenprint | Canon and Epson inkjets, many photo printers |
| Epson ESC/P-R | Epson inkjets |
| brlaser | Brother lasers |
| SpliX | Samsung, Xerox and Dell lasers with SPL |
| foo2zjs | ZjStream and other host-based lasers (Konica Minolta, Samsung, Xerox, older HP) |
| OpenPrinting PPDs | PostScript and PCL printers |
| IPP Everywhere | modern network printers, no driver at all |

**Not included**, because these drivers are proprietary or download firmware at run time: the HPLIP
binary plug-in for host-based HP LaserJets (for example P1102, M1132), Canon UFR II, and the
firmware for foo2zjs printers that need it.

### Moving from another CUPS app

1. Install this app, but don't start it yet.
2. Set the old app to manual start and stop it.
3. Copy the old app's `cups` folder into `/addon_configs/90aeb281_cups/cups`, using the Samba,
   SSH or File editor app.
4. Set `mdns_hostname` to the old app's container name, for example `local-mycups` for a local app
   with the slug `mycups`. AirPrint devices then keep seeing the same printer name.
5. Start this app and point your automations at `90aeb281_cups`.

To go back, stop this app and start the old one; its configuration was never touched.

### Troubleshooting

<details>
<summary><b>The web interface answers "400 Bad Request"</b></summary>

CUPS only accepts host names it knows. Use the IP address, or add `ServerAlias *` to
`/addon_configs/90aeb281_cups/cups/cupsd.conf`. New installations already have it.
</details>

<details>
<summary><b>The printer does not show up on the iPhone</b></summary>

Look at the attributes of `sensor.cups_selftest`: the queue must be `shared`, and `bonjour` must
read `announced` or `registered with Avahi`. Bonjour does not cross
VLANs or VPNs unless your network forwards mDNS.
</details>

<details>
<summary><b>Jobs end with "Filter failed"</b></summary>

The self-test runs the same driver chain; its `note` attribute shows the driver's last error lines.
Usually the wrong driver was chosen, or the printer needs a proprietary plug-in.
</details>

---

## Credits

The CUPS app follows the approach of
[zajac-grzegorz/homeassistant-addon-cups-airprint](https://github.com/zajac-grzegorz/homeassistant-addon-cups-airprint)
(CUPS plus Avahi in the host network). The files in this repository were written from scratch.

## License

[MIT](LICENSE) © 2026 tux1337
