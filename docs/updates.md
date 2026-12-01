# Updates and rollback

HA-Cups-Print keeps itself up to date. There are two kinds of updates, and both
can go back to the state before them.

| | What changes | Who starts it | How often | Way back |
|---|---|---|---|---|
| **Package updates** | Debian packages in the running app: CUPS, cups-filters, HPLIP, Avahi, Ghostscript, libraries | the app itself, at `update_time` | daily | automatic, to the last good state |
| **App versions** | the image: base image, package list, scripts | you, with **Update** on the app page | rarely | restore the app from the backup made before the update |

## Package updates

Once a day at `update_time` (default 03:00) the app:

1. loads the package lists and installs all updates within the Debian release of
   its image (Debian 13). A new Debian release is never installed this way;
2. restarts D-Bus, Avahi and CUPS when packages changed. Printing pauses for a few
   seconds;
3. runs the [self-test](monitoring.md#self-test);
4. **self-test ok:** the new state becomes the **last good state**. The app keeps
   the package files of every package that differs from its image in its own
   data folder (`/data/updater/good`), which survives restarts and is part of
   Home Assistant backups;
5. **self-test failed:** see below.

When nothing changed, only the self-test runs. When the package lists cannot be
loaded (no internet), the app keeps its packages and tries again the next day.

### When an update breaks something

1. Package updates **pause for 7 days**.
2. You get a notification in Home Assistant, and a push when `notify_service` is set.
3. The app **restarts itself**. The Supervisor creates every container fresh from
   the image, so the faulty update is gone.
4. At the start the app installs the stored packages of the last good state again,
   from its own data folder, without internet.
5. The self-test runs and you get a second notification with its result.

Only the faulty update is undone. Example:

| Day | What happens | Last good state |
|---|---|---|
| Monday | 5 security updates, self-test ok | image + 5 updates |
| Tuesday | 2 more updates, self-test fails | stays image + 5 updates |
| Tuesday, a minute later | the app restarts and installs the 5 updates again | image + 5 updates |
| Next Tuesday | the pause ends, the 2 updates are tried again | |

### Every start

At every start (an update, a restart of Home Assistant or of the host, a restart by
the watchdog) CUPS starts at once with the packages of the image. Right after
that the app installs the last good state in the background and restarts its
services for a few seconds. This happens in the background on purpose: the
Supervisor watchdog expects port 631 to answer shortly after the start.

### Only the image, without updates

Switch off `package_updates` and restart the app. It then runs exactly the
packages of its image. This is also the way out if the stored good state itself
is damaged; the app tells you when restoring it fails.

## App versions

A new app version replaces the image, for example for a new base image. Home
Assistant shows it as an update of the app.

- **Update** builds the new image while the old container keeps running, and
  switches only after the build succeeded. A failed build changes nothing.
- Tick **Create backup**. A backup of an app that is built on your device
  contains its image and its data, so **restoring only this app** brings back
  exactly the previous version.
- **Never use Rebuild to update.** It deletes the running image first; if the
  build then fails, there is no print server until it works again.

After a new app version, the last good state is measured against the new image:
packages that the new image already contains are no longer stored.
