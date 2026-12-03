#!/bin/sh
set -eu
if [ "$#" -lt 2 ]; then printf 'Usage: %s HOST_SOURCE VGM_SOURCE [CC [FLAGS...]]\n' "$0" >&2; exit 2; fi
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
app=$1/applications/services/rpc
vgm=$2/app
shift 2
if [ "$#" -eq 0 ]; then set -- "${CC:-cc}"; fi
out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT
"$@" -std=c11 -O1 -g -Wall -Wextra -Werror -fsanitize=undefined -fno-sanitize-recover=all \
    -I "$app" -I "$vgm" "$app/community_vgm_wire.c" "$vgm/hvg2-final.c" \
    "$here/tests/wire.c" -o "$out/wire"
"$out/wire"
"$@" -std=c11 -O1 -g -Wall -Wextra -Werror -fsanitize=undefined -fno-sanitize-recover=all \
    -I "$app" -I "$vgm" "$app/community_vgm_wire.c" "$vgm/hvg2-final.c" \
    "$vgm/vgm-control-v2.c" "$here/tests/receiver.c" -o "$out/receiver"
"$out/receiver"
