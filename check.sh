#!/bin/bash
# Everything that has to pass before a change is done. Leaves the program in build/.
set -euo pipefail
cd "$(dirname "$0")"
# The tests run every command through the real tmux as well, so they need the version btmux copies.
tmux_version="$(tmux -V)"
if [ "$tmux_version" != "tmux 3.5a" ]; then
    echo "check.sh needs tmux 3.5a, and this machine has $tmux_version" >&2
    exit 1
fi
# The PTY package has a little C in it, and Blood only takes a clang from the system folders.
export BLOOD_CC="${BLOOD_CC:-/usr/bin/clang-19}"
blood check
blood lint
mkdir -p build
blood build btmux.main -o build/btmux
blood test
