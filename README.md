# Home Assistant apps

[![Add repository to Home Assistant](https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg)](https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2Ftux1337%2Fha-apps)

Apps (formerly add-ons) for Home Assistant OS and Supervised installations.

| App | |
|---|---|
| [CUPS print server](cups/DOCS.md) | CUPS with AirPrint and a broad free driver set |

## Install

*Settings → Apps → App store → ⋮ → Repositories*, add
`https://github.com/tux1337/ha-apps`, then install the app.

The images are built on your device from this repository; nothing is downloaded
except the pinned base image and the Debian packages.

## Credits

The CUPS app follows the approach of
[zajac-grzegorz/homeassistant-addon-cups-airprint](https://github.com/zajac-grzegorz/homeassistant-addon-cups-airprint)
(CUPS plus Avahi in the host network); the files here are written anew.
