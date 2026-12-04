#!/usr/bin/env bash
set -euo pipefail

setup_dir=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)

. /etc/os-release
if [[ ${ID:-} != ubuntu || ${VERSION_ID:-} != 26.10 ]]; then
    printf 'This target setup requires Ubuntu 26.10.\n' >&2
    exit 1
fi

"$setup_dir/../../../tools/setup/init-dev-ubuntu.sh"
