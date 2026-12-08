#!/bin/sh
set -eu
script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
if [ -n "${SRB2_DATA_DIR:-}" ]; then
    game_dir=$SRB2_DATA_DIR
elif [ -r ./srb2.pk3 ]; then
    game_dir=.
elif [ -r "$script_dir/srb2.pk3" ]; then
    game_dir=$script_dir
elif [ -r "$script_dir/../srb2.pk3" ]; then
    game_dir=$script_dir/..
else
    printf '%s\n' 'Set SRB2_DATA_DIR to your SRB2 2.2.15 game-data folder, then run this launcher again.' >&2
    exit 2
fi
cd -- "$game_dir"
exec "$script_dir/srb2-v1.7.1-linux-x86_64" "$@"
