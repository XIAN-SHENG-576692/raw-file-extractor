#!/usr/bin/env bash
set -euo pipefail

platform_dir=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
repo_dir="$platform_dir/../.."
vendor_dir="$platform_dir/vendor"
. "$platform_dir/vendor.lock"

"$repo_dir/tools/setup/init-dev-ubuntu.sh"
apt_command=(apt-get)
if (( EUID != 0 )); then
    apt_command=(sudo apt-get)
fi
"${apt_command[@]}" install -y --no-install-recommends gcc-arm-none-eabi binutils-arm-none-eabi curl tar

mkdir -p -- "$vendor_dir"
download_dir=$(mktemp -d -- "$vendor_dir/.download.XXXXXXXX")
trap 'rm -rf -- "$download_dir"' EXIT

fetch_headers() {
    local owner=$1 repository=$2 revision=$3 archive_dir
    shift 3
    archive_dir="$repository-$revision"
    if [[ -d $vendor_dir/$archive_dir ]]; then
        return
    fi

    local member
    local -a members=()
    for member in "$@"; do
        members+=("$archive_dir/$member")
    done

    curl --fail --silent --show-error --location --retry 3 \
        "https://codeload.github.com/$owner/$repository/tar.gz/$revision" |
        tar -xz -C "$download_dir" -- "${members[@]}"
    find "$download_dir/$archive_dir" -type f -exec chmod a-w {} +
    mv -nT -- "$download_dir/$archive_dir" "$vendor_dir/$archive_dir"
}

fetch_headers STMicroelectronics cmsis-device-u3 "$device_revision" \
    Include/stm32u3xx.h Include/stm32u3c5xx.h Include/system_stm32u3xx.h LICENSE.md
fetch_headers ARM-software CMSIS_6 "$core_revision" CMSIS/Core/Include LICENSE
