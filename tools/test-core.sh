#!/usr/bin/env bash
set -euo pipefail

tools_dir=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
test_dir=$(mktemp -d)
trap 'rm -rf -- "$test_dir"' EXIT

"${CC:-cc}" -std=c99 -Wall -Wextra -Werror -pedantic "$tools_dir/../core/test_raw_file.c" -o "$test_dir/test-raw-file"
"$test_dir/test-raw-file"
