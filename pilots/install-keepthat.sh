#!/bin/bash
set -euo pipefail
root="$HOME/mnt/wow"
zip="$(dirname "$0")/../build/KeepThat-diagnostics.zip"
unzip -tq "$zip" >/dev/null
for client in _classic_era_ _forever_; do
    dest="$root/$client/Interface/AddOns/KeepThat"
    [[ -d "$dest" && ! -L "$dest" ]] || { echo "Expected existing folder $dest" >&2; exit 1; }
done
backup=$(mktemp -d "$root/KeepThat-backup.XXXXXX")
echo "KeepThat originals will be in $backup"
for client in _classic_era_ _forever_; do
    folder="$backup/$client"
    mkdir -p "$folder/new"
    unzip -q "$zip" -d "$folder/new"
    test -s "$folder/new/KeepThat/Libs/LibThatThat-1.0/LibThatThat-1.0.lua"
done
rollback() {
    for client in _classic_era_ _forever_; do
        folder="$backup/$client"
        dest="$root/$client/Interface/AddOns/KeepThat"
        if [[ -d "$folder/KeepThat" ]]; then
            if [[ -d "$dest" ]]; then mv "$dest" "$folder/failed-preview"; fi
            mv "$folder/KeepThat" "$dest"
        fi
    done
}
trap rollback EXIT
for client in _classic_era_ _forever_; do
    folder="$backup/$client"
    dest="$root/$client/Interface/AddOns/KeepThat"
    mv "$dest" "$folder/KeepThat"
    mv "$folder/new/KeepThat" "$dest"
done
trap - EXIT
echo "Installed KeepThat diagnostics preview in _classic_era_ and _forever_."
