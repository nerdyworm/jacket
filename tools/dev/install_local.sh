#!/bin/sh
# Builds the tools from this checkout and installs them beside any released versions:
#
#   tools/dev/install_local.sh               build, install and switch to this checkout's tools
#   tools/dev/install_local.sh --use 0.42.0  switch to an installed version (`dev` is this build)
#
# The tools are copied, but `stdlib` is a link to this checkout, so it follows the branch checked out.
#
# Environment (as in install.sh):
#   JAI_INSTALL_DIR  one folder per version; this build goes in `dev` (default: ~/.local/share/jai)
#   JAI_BIN_DIR      where the command symlinks go (default: ~/.local/bin)
set -eu

TOOLS="jaic jailsp jailint jaifmt jacket"
root="$(cd "$(dirname "$0")/../.." && pwd -P)"
install_dir="${JAI_INSTALL_DIR:-$HOME/.local/share/jai}"
bin_dir="${JAI_BIN_DIR:-$HOME/.local/bin}"

say() { printf '%s\n' "$*"; }
fail() { printf 'error: %s\n' "$*" >&2; exit 1; }

# Points the commands at the tools in folder $1. Checks everything first, so it never half switches.
use() {
    for tool in $TOOLS; do
        [ -x "$1/$tool" ] || fail "$1 has no $tool"
        if [ -e "$bin_dir/$tool" ] && [ ! -L "$bin_dir/$tool" ]; then
            fail "$bin_dir/$tool exists and is not a symlink; remove it or set JAI_BIN_DIR"
        fi
    done
    mkdir -p "$bin_dir"
    for tool in $TOOLS; do
        ln -sfn "$1/$tool" "$bin_dir/$tool"
    done
    say "Using $("$bin_dir/jacket" --version) from $1"
    case ":${PATH:-}:" in
        *":$bin_dir:"*) ;;
        *) say "Add $bin_dir to PATH to run it" ;;
    esac
}

case "${1:-}" in
    "") ;;
    --use)
        [ $# -eq 2 ] && [ -n "$2" ] || fail "--use needs a version, such as 0.42.0 or dev"
        [ -d "$install_dir/$2" ] || fail "$2 is not installed; $install_dir has: $(ls "$install_dir" 2> /dev/null | tr '\n' ' ')"
        use "$install_dir/$2"
        exit
        ;;
    *) fail "unknown argument '$1'; usage: install_local.sh [--use VERSION]" ;;
esac

cd "$root"
built="${CARGO_TARGET_DIR:-target}/release"

cargo build --release --locked -p jaic-cli -p jai-language-server -p jailint -p jacket
PYTHONPATH=tools python3 tools/native/build_native_libs.py --missing
JAIC_STDLIB="$root/stdlib" "$built/jaic" jaifmt/main.jai -O2 -exe "$built/jaifmt"

dev="$install_dir/dev"
mkdir -p "$dev"
for tool in $TOOLS; do
    # Moved into place, so a tool that is running (an editor's jailsp) is not written over.
    cp "$built/$tool" "$dev/$tool.new"
    mv -f "$dev/$tool.new" "$dev/$tool"
done
ln -sfn "$root/stdlib" "$dev/stdlib"
use "$dev"
