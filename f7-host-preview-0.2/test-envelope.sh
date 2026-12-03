#!/bin/sh
set -eu
if [ "$#" -lt 1 ]; then printf 'Usage: %s BUILT_HOST_SOURCE [CC [FLAGS...]]\n' "$0" >&2; exit 2; fi
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
root=$(CDPATH= cd -- "$1" && pwd)
shift
if [ "$#" -eq 0 ]; then set -- "${CC:-cc}"; fi
app=$root/applications/services/rpc
nano=$root/lib/nanopb
proto=$root/build/f7-firmware-C/assets/compiled
cap=$(awk '/^#define RPC_GUI_SCREEN_FRAME_OVERHEAD [0-9]+u$/ {print $3}' "$app/rpc_gui.c")
test -n "$cap"
test -f "$proto/flipper.pb.c"
out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT
"$@" -std=gnu11 -O1 -g -Wall -Wextra -Werror -fno-strict-aliasing -fsanitize=undefined \
    -fno-sanitize-recover=all -DPB_ENABLE_MALLOC -DEXPECTED_OVERHEAD="$cap" \
    -I "$app" -I "$proto" -I "$nano" "$app/community_vgm_wire.c" "$here/tests/rpc-envelope.c" \
    "$nano/pb_common.c" "$nano/pb_encode.c" "$nano/pb_decode.c" "$proto"/*.pb.c -o "$out/rpc-envelope"
"$out/rpc-envelope"
