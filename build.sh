#!/usr/bin/env bash
set -euo pipefail

if (( $# < 2 || $# > 3 )) || [[ ! ${1:-} =~ ^[a-z0-9][a-z0-9_-]*$ ]]; then
    printf 'Usage: %s PLATFORM INPUT_FILE [OUTPUT_DIRECTORY]\n' "$0" >&2
    exit 1
fi

repo_dir=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
platform=$1
shift
platform_build="$repo_dir/platform/$platform/build.sh"

if [[ ! -x $platform_build ]]; then
    printf 'Unknown platform: %s\n' "$platform" >&2
    exit 1
fi

exec "$platform_build" "$@"
