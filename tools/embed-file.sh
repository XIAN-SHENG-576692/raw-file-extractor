#!/usr/bin/env bash
set -euo pipefail

if (( $# != 1 )) || [[ ! -f ${1:-} ]]; then
    printf 'Usage: %s INPUT_FILE\n' "$0" >&2
    exit 1
fi

cat <<'HEADER'
#ifndef BUNDLED_FILE_H
#define BUNDLED_FILE_H

#include <stdint.h>

static const uint8_t bundled_bytes[] = {
HEADER

LC_ALL=C od -An -v -t u1 < "$1" |
    LC_ALL=C awk '{
        printf "    "
        for (field = 1; field <= NF; ++field)
            printf "%s%d,", field == 1 ? "" : " ", $field
        printf "\n"
    }'

cat <<'FOOTER'
    0 /* Sentinel keeps the array valid for an empty payload. */
};

#endif
FOOTER
