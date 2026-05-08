#!/usr/bin/env bash
set -Eeuo pipefail

required=(bash python3 git curl)
for bin in "${required[@]}"; do
  command -v "${bin}" >/dev/null 2>&1 || exit 1
done

[[ -d /workspace ]] || exit 1
[[ -x /usr/local/bin/arsenal ]] || exit 1

exit 0
