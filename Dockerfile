FROM ghcr.io/linuxserver/baseimage-selkies:ubunturesolute

ENV TITLE="Staircase"
ENV PIXELFLUX_WAYLAND=true

# Staircase's desktop package uses xdg-utils from its maintainer scripts and at
# runtime for opening links. ca-certificates is needed for HTTPS, and the GTK/
# GStreamer stack covers media and file dialogs used by the bundled runtime.
RUN apt-get update && \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      ca-certificates \
      curl \
      libasound2t64 \
      libgtk-3-0t64 \
      libnss3 \
      libxkbcommon-x11-0 \
      xdg-utils && \
    apt-get autoclean && \
    rm -rf /var/lib/apt/lists/* /var/tmp/* /tmp/*

# The version file is the source of truth for local builds. CI can pass
# STAIRCASE_VERSION as a build arg so a new release bypasses the download cache.
ARG STAIRCASE_VERSION=""
COPY staircase-version /tmp/staircase-version

RUN set -eux; \
    version="${STAIRCASE_VERSION:-$(cat /tmp/staircase-version)}"; \
    arch="$(dpkg --print-architecture)"; \
    case "$arch" in \
      amd64) asset="staircase_${version}_amd64.deb" ;; \
      *) echo "Unsupported architecture: $arch (Staircase publishes amd64 Linux packages)" >&2; exit 1 ;; \
    esac; \
    curl -fsSL --retry 3 -o /tmp/staircase.deb \
      "https://code.relay.tools/api/v4/projects/12/packages/generic/staircase/${version}/${asset}"; \
    apt-get update; \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends /tmp/staircase.deb; \
    apt-get autoclean; \
    rm -rf /var/lib/apt/lists/* /tmp/staircase.deb /tmp/staircase-version /var/tmp/*; \
    printf '%s\n' "$version" > /etc/staircase-version

COPY /root /

RUN gtk-update-icon-cache -f -t /usr/share/icons/hicolor || true

EXPOSE 3001
VOLUME /config
