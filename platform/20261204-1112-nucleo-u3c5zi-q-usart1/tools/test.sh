#!/usr/bin/env bash
set -euo pipefail

tools_dir=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
platform_dir=$(dirname -- "$tools_dir")
repo_dir="$platform_dir/../.."
platform=${platform_dir##*/}
test_dir=$(mktemp -d)
trap 'rm -rf -- "$test_dir"' EXIT

sample="$test_dir/sample file.bin"
printf '\000\012\177\200\377' > "$sample"
artifact=$("$repo_dir/build.sh" "$platform" "$sample" "$test_dir/output dir")
[[ $artifact == "$test_dir/output dir/raw-file-extractor_sample file.bin_${platform}.elf" ]]

arm-none-eabi-objcopy -O binary -j .payload "$artifact" "$test_dir/payload"
{ cat "$sample"; printf '\000'; } > "$test_dir/expected"
cmp "$test_dir/expected" "$test_dir/payload"

arm-none-eabi-objcopy -O binary -j .vectors "$artifact" "$test_dir/vectors"
read -r stack reset < <(od -An -N8 -t x4 --endian=little "$test_dir/vectors")
read -r entry type symbol < <(arm-none-eabi-nm "$artifact" | awk '$3 == "reset_handler"')
[[ $stack == 20030000 && $type == T && $symbol == reset_handler ]]
(( 0x$entry >= 0x08000000 && 0x$entry < 0x08200000 ))
(( 0x$reset == (0x$entry | 1) ))

: > "$test_dir/empty.bin"
artifact=$("$repo_dir/build.sh" "$platform" "$test_dir/empty.bin" "$test_dir")
arm-none-eabi-objcopy -O binary "$artifact" "$test_dir/empty.img"
[[ -s $test_dir/empty.img ]]
