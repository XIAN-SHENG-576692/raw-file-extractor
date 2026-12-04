#!/usr/bin/env bash
set -euo pipefail

. /etc/os-release
if [[ ${ID:-} != ubuntu ]]; then
    printf 'This setup script requires Ubuntu.\n' >&2
    exit 1
fi

apt_command=(apt-get)
if (( EUID != 0 )); then
    apt_command=(sudo apt-get)
fi

"${apt_command[@]}" update
"${apt_command[@]}" install -y --no-install-recommends bash coreutils diffutils gcc libc6-dev mawk
