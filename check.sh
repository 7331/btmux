#!/bin/sh
# Everything that has to pass before a change is done. Leaves the program in build/.
set -eu
cd "$(dirname "$0")"
# The tests compare btmux with the real thing, so they need the version it copies.
if [ "$(tmux -V)" != "tmux 3.5a" ]; then
    echo "check.sh needs tmux 3.5a, and this machine has: $(tmux -V)" >&2
    exit 1
fi
# The PTY package has a little C in it, and Blood only takes a clang from the system folders.
export BLOOD_CC="${BLOOD_CC:-/usr/bin/clang-19}"
blood check
blood lint
mkdir -p build
blood build btmux.main -o build/btmux
blood test
