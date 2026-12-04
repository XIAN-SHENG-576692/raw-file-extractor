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

mkdir -p -- "$output_dir"
build_dir=$(mktemp -d -- "$output_dir/.raw-file-extractor.XXXXXXXX")
trap 'rm -rf -- "$build_dir"' EXIT

"$repo_dir/tools/embed-file.sh" "$input" > "$build_dir/bundled_file.h"
"${CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror -pedantic -static \
    -I "$repo_dir/core" -I "$build_dir" \
    -o "$build_dir/extractor" "$platform_dir/extract.c"
mv -fT -- "$build_dir/extractor" "$output"
printf '%s\n' "$output"
