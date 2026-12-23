#!/bin/sh
# Installs ltt-addon-quickstart. Run it with make install-skill. It takes the same AGENT and SKILL_DIR as CheckThat.
set -eu
name=ltt-addon-quickstart
root=$(cd "$(dirname "$0")/.." && pwd -P)
tmp=""
trap 'rm -rf "$tmp"' EXIT

install_one() {
    case "$1" in
        "~"*) echo "SKILL_DIR starts with ~: the shell did not expand it; use \$HOME/..." >&2; exit 1 ;;
    esac
    mkdir -p "$1"
    dest=$(cd "$1" && pwd -P)
    case "$dest/" in
        "$root"/*) echo "SKILL_DIR must be outside this checkout" >&2; exit 1 ;;
    esac
    # Copy first, so a failed copy keeps the installed skill.
    tmp=$(mktemp -d "$dest/.$name.XXXXXX")
    cp -R "$root/skills/$name/." "$tmp"
    chmod 755 "$tmp"
    rm -rf "${dest:?}/$name"
    mv "$tmp" "$dest/$name"
    tmp=""
    echo "installed $name to $dest"
}

if [ -n "${SKILL_DIR:-}" ]; then
    install_one "$SKILL_DIR"
    exit
fi
agents=$(printf '%s' "${AGENT:-claude}" | tr ',' ' ')
folders=""
for agent in $agents; do
    case "$agent" in
        claude|codex|agy) folders="$folders $agent" ;;
        all) folders="claude codex agy" ;;
        *) echo "install-skill: unknown AGENT '$agent' (expected claude, codex, agy, or all)" >&2; exit 1 ;;
    esac
done
for agent in $folders; do
    case "$agent" in
        claude) install_one "$HOME/.claude/skills" ;;
        codex) install_one "${CODEX_HOME:-$HOME/.codex}/skills" ;;
        agy) install_one "$HOME/.gemini/config/skills" ;;
    esac
done
