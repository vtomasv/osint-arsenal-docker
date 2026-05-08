#!/usr/bin/env bash
set -Eeuo pipefail

export OSINT_HOME="${OSINT_HOME:-/opt/osint-arsenal}"
export GOPATH="${GOPATH:-/opt/go}"
export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:${GOPATH}/bin:${OSINT_HOME}/bin:${PATH:-}"
export HISTFILE="/workspace/.bash_history"
export TERM="${TERM:-xterm-256color}"

mkdir -p /workspace /loot /cases "${OSINT_HOME}" /root/.config /root/.cache
chmod 0777 /workspace /loot /cases 2>/dev/null || true

if [[ -f /etc/osint-arsenal.profile ]]; then
  # shellcheck disable=SC1091
  source /etc/osint-arsenal.profile
fi

if [[ "${1:-}" == "arsenal" ]]; then
  shift
  exec /usr/local/bin/arsenal "$@"
fi

if [[ "${OSINT_AUTO_TOR:-0}" == "1" ]] && command -v tor >/dev/null 2>&1; then
  if ! pgrep -x tor >/dev/null 2>&1; then
    tor >/var/log/tor-osint.log 2>&1 &
  fi
fi

if [[ -t 1 && "${OSINT_SKIP_BANNER:-0}" != "1" ]]; then
  /usr/local/bin/arsenal intro || true
fi

exec "$@"
