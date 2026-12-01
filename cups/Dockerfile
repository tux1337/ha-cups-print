ARG BUILD_FROM=ghcr.io/hassio-addons/debian-base:9.6.0
# The base image is pinned on purpose: a moving tag would turn any rebuild into an
# unreviewed distribution upgrade. Bump it deliberately, together with the app version.
FROM ${BUILD_FROM}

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
        /usr/local/bin/cups-selftest

EXPOSE 631
