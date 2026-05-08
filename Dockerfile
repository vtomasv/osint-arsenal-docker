# syntax=docker/dockerfile:1.7

FROM kalilinux/kali-rolling

ARG INSTALL_PROFILE=core
ARG IMAGE_CREATED_BY="Manus AI"

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    PIP_BREAK_SYSTEM_PACKAGES=1 \
    GO111MODULE=on \
    GOPATH=/opt/go \
    OSINT_HOME=/opt/osint-arsenal \
    OSINT_PROFILE=${INSTALL_PROFILE} \
    PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/opt/go/bin:/opt/osint-arsenal/bin

LABEL org.opencontainers.image.title="OSINT Arsenal Docker" \
      org.opencontainers.image.description="Kali Linux based Docker environment for Awesome OSINT Arsenal with a cinematic Bash console." \
      org.opencontainers.image.source="https://github.com/rawfilejson/awesome-osint-arsenal" \
      org.opencontainers.image.licenses="MIT" \
      org.opencontainers.image.authors="${IMAGE_CREATED_BY}"

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

COPY scripts/install-tools.sh /usr/local/sbin/install-tools.sh

RUN chmod 0755 /usr/local/sbin/install-tools.sh \
    && /usr/local/sbin/install-tools.sh "${INSTALL_PROFILE}"

COPY scripts/arsenal /usr/local/bin/arsenal
COPY scripts/username-scan /usr/local/bin/username-scan
COPY scripts/entrypoint.sh /usr/local/bin/osint-entrypoint
COPY scripts/healthcheck.sh /usr/local/bin/osint-healthcheck
COPY config/bashrc /etc/osint-bashrc

RUN chmod 0755 /usr/local/bin/arsenal /usr/local/bin/username-scan /usr/local/bin/osint-entrypoint /usr/local/bin/osint-healthcheck \
    && mkdir -p /workspace /loot /cases /root/.config /root/.cache \
    && chmod 0777 /workspace /loot /cases \
    && printf '\n# OSINT Arsenal Docker shell\nif [ -f /etc/osint-bashrc ]; then source /etc/osint-bashrc; fi\n' >> /root/.bashrc \
    && printf 'source /etc/osint-bashrc\n' > /etc/profile.d/osint-arsenal.sh

WORKDIR /workspace

HEALTHCHECK --interval=1m --timeout=10s --start-period=30s --retries=3 CMD ["/usr/local/bin/osint-healthcheck"]

ENTRYPOINT ["/usr/local/bin/osint-entrypoint"]
CMD ["bash", "-l"]
