# Monitoring

Several layers watch the print server. Only the last one needs to be set up by hand,
and it is optional.

| What happens | Who notices | What follows | Set up |
|---|---|---|---|
| A service crashes (CUPS, Avahi, D-Bus) | **s6**, the process supervisor in the app | restarts the service within a second | automatic |
| CUPS hangs and port 631 stops answering, or the container stops | **Supervisor watchdog**, from outside | restarts the app | automatic: the app switches its watchdog on at the first start |
| CUPS runs, but a driver or the Bonjour announcement is broken | **self-test**, daily and at every start | notification; after a package update also the [rollback](updates.md#when-an-update-breaks-something) | automatic |
| The app does not start at all, or the watchdog gave up | **guard blueprint** in Home Assistant | restarts the app once, then notifies you | by hand, optional |

The watchdog is switched on only once. If you switch it off on the app page, it
stays off.

## Self-test

The self-test checks every printer queue **without printing anything**:

| Check | |
|---|---|
| Scheduler | CUPS is running |
| Queue | enabled and accepting jobs |
| Driver | a test page renders through the queue's driver into printer data, written to a temporary file |
| Bonjour | shared queues are announced. While Avahi runs as a reflector it ignores answers from its own host, so the test then asks CUPS for the queue's registered DNS-SD name instead |

The result is published as **`sensor.cups_selftest`** with the state `ok` or
`error`. Attributes:

| Attribute | |
|---|---|
| `problems` | what failed |
| `queues` | per queue: state, `bonjour`, `dns_sd_name`, `rendered_bytes`, `note` |
| `updates` | `package_updates`, `image_built`, `last_run`, `last_result`, `last_changes`, `paused_until`, `good_packages`, `good_since` |
| `checked_at` | time of the result |
| `app_version`, `cups_version`, `hplip_version`, `debian_version` | |

Home Assistant forgets states that are set this way when it restarts. The app
notices that within a minute and publishes the last result again.

## Notifications

The app sends a notification for a rollback, for its result, and when restoring
the last good state fails. It always appears in Home Assistant's notifications,
and additionally as a push when the option `notify_service` names a notify
service, for example `notify.mobile_app_my_phone`. `notify_title` sets the title.

## Guard blueprint

[![Import the blueprint into my Home Assistant](https://my.home-assistant.io/badges/blueprint_import.svg)](https://my.home-assistant.io/redirect/blueprint_import/?blueprint_url=https%3A%2F%2Fgithub.com%2Ftux1337%2Fha-cups-print%2Fblob%2Fmain%2Fblueprints%2Fautomation%2Fcups_selftest.yaml)

An app that does not run cannot report that. The blueprint
[`cups_selftest.yaml`](../blueprints/automation/cups_selftest.yaml) watches
`sensor.cups_selftest` from outside, every 30 minutes:

1. no result for more than **26 hours** (adjustable): it restarts the app;
2. still no new result 30 minutes later: it runs your notification, with the
   text in `{{ message }}`;
3. it acts at most every 6 hours.

To set it up, import the blueprint, create an automation from it, and choose a
notification, for example:

```yaml
action: notify.mobile_app_my_phone
data:
  title: Printer
  message: "{{ message }}"
```
