#!/usr/bin/env bash
set -euo pipefail

if (( $# < 1 || $# > 2 )) || [[ ! -f ${1:-} ]]; then
    printf 'Usage: %s INPUT_FILE [OUTPUT_DIRECTORY]\n' "$0" >&2
    exit 1
fi

platform_dir=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
repo_dir="$platform_dir/../.."
platform=${platform_dir##*/}
input=$1
filename=${input##*/}
output_dir=${2:-dist}
output="$output_dir/raw-file-extractor_${filename}_${platform}.elf"

. "$platform_dir/vendor.lock"
device_include="$platform_dir/vendor/cmsis-device-u3-$device_revision/Include"
core_include="$platform_dir/vendor/CMSIS_6-$core_revision/CMSIS/Core/Include"
if [[ ! -f $device_include/stm32u3c5xx.h || ! -f $core_include/core_cm33.h ]]; then
    printf 'Run platform/%s/setup/init-dev-ubuntu.sh to fetch CMSIS headers.\n' "$platform" >&2
    exit 1
fi

mkdir -p -- "$output_dir"
build_dir=$(mktemp -d -- "$output_dir/.raw-file-extractor.XXXXXXXX")
trap 'rm -rf -- "$build_dir"' EXIT

"$repo_dir/tools/embed-file.sh" "$input" > "$build_dir/bundled_file.h"
arm-none-eabi-gcc -mcpu=cortex-m33 -mthumb -mfloat-abi=soft \
    -std=c99 -Os -Wall -Wextra -Werror -pedantic -ffreestanding \
    -ffunction-sections -fdata-sections -fno-unwind-tables -fno-asynchronous-unwind-tables \
    -DSTM32U3C5xx -I "$repo_dir/core" -I "$build_dir" \
    -isystem "$device_include" -isystem "$core_include" \
    -nostdlib -T "$platform_dir/flash.ld" -Wl,--gc-sections,-z,noexecstack \
    -o "$build_dir/extractor.elf" "$platform_dir/startup.S" "$platform_dir/extract.c"
mv -fT -- "$build_dir/extractor.elf" "$output"
printf '%s\n' "$output"
