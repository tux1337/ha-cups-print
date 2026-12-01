# The base image is pinned on purpose: a moving tag would turn any rebuild into an
# unreviewed distribution upgrade. Dependabot proposes new versions as pull requests;
# a new base goes out together with a new app version.
FROM ghcr.io/hassio-addons/debian-base:9.6.0

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# CUPS, mDNS and the free driver set. printer-driver-all only *recommends* the
# drivers, so with --no-install-recommends it would install none of them;
# printer-driver-all-enforce depends on them instead.
# This layer stays cached as long as the base image and this list do not change.
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        avahi-daemon \
        avahi-utils \
        colord \
        cups \
        cups-filters \
        cups-ipp-utils \
        dbus \
        gnupg \
        hp-ppd \
        hpijs-ppds \
        hplip \
        libnss-mdns \
        locales \
        lsb-release \
        openprinting-ppds \
        printer-driver-all-enforce \
        printer-driver-brlaser \
        printer-driver-cups-pdf \
        printer-driver-escpr \
        printer-driver-foo2zjs \
        printer-driver-gutenprint \
        printer-driver-hpcups \
        printer-driver-splix \
        procps \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Security updates. BUILD_VERSION changes with every app version, so this layer is
# rebuilt on every update even when the base image and the package list stay the same.
ARG BUILD_VERSION
ENV CUPS_APP_VERSION=${BUILD_VERSION}
RUN echo "Applying updates for ${BUILD_VERSION}" \
    && apt-get update \
    && apt-get -y upgrade \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

COPY rootfs /

# "print" is the CUPS administrator. Its password is set at start from the
# app option admin_password; without it the account stays locked.
RUN useradd \
        --groups=lp,lpadmin \
        --create-home \
        --home-dir=/home/print \
        --shell=/usr/sbin/nologin \
        print \
    && chmod a+x \
        /etc/s6-overlay/scripts/init-cups \
        /etc/s6-overlay/s6-rc.d/dbus/run \
        /etc/s6-overlay/s6-rc.d/avahi/run \
        /etc/s6-overlay/s6-rc.d/cupsd/run \
        /etc/s6-overlay/s6-rc.d/updater/run \
        /usr/local/bin/cups-selftest \
        /usr/local/bin/cups-updater

# The package state of this image. cups-updater keeps every package that differs
# from it as the last good state, and the self-test reports the image's age.
RUN mkdir -p /usr/local/share/ha-cups-print \
    && dpkg-query -W -f='${Package} ${Version}\n' | sort -k1,1 \
        > /usr/local/share/ha-cups-print/image.list \
    && date -u +%Y-%m-%d > /usr/local/share/ha-cups-print/image-built

EXPOSE 631
