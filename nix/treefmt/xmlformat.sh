#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 KIM Hyunjae
# SPDX-License-Identifier: AGPL-3.0-or-later
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
temp=$(mktemp)
trap 'rm -f "$temp"' EXIT

# xmlformat only writes to stdout, so treefmt needs the output copied back.
for file in "$@"; do
    xmlformat --config-file "$here/xmlformat.conf" "$file" >"$temp"
    if ! cmp -s "$file" "$temp"; then
        cp "$temp" "$file"
    fi
done
