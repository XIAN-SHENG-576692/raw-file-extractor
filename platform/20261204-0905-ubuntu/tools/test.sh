#!/usr/bin/env bash
set -euo pipefail

tools_dir=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
repo_dir="$tools_dir/../../.."
platform=20261204-0905-ubuntu
test_dir=$(mktemp -d)
trap 'rm -rf -- "$test_dir"' EXIT

# Identical rows exercise od's repeated-line handling.
for ((row = 0; row < 4; ++row)); do
    printf '\000\012\177\200\377\001\002\003\004\005\006\007\010\011\013\014'
done > "$test_dir/sample file.raw.bin"
for ((row = 0; row < 4; ++row)); do
    printf '000A7F80FF0102030405060708090B0C'
done > "$test_dir/expected.hex"

artifact=$("$repo_dir/build.sh" "$platform" "$test_dir/sample file.raw.bin" "$test_dir/output dir")
[[ $artifact == "$test_dir/output dir/raw-file-extractor_sample file.raw.bin_${platform}.elf" ]]
"$artifact" > "$test_dir/actual.hex"
cmp "$test_dir/expected.hex" "$test_dir/actual.hex"

: > "$test_dir/empty.bin"
artifact=$("$repo_dir/build.sh" "$platform" "$test_dir/empty.bin" "$test_dir")
"$artifact" > "$test_dir/empty.hex"
[[ ! -s $test_dir/empty.hex ]]
