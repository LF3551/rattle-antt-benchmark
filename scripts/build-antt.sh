#!/usr/bin/env bash
# Build the AnTT checker and print wall time and peak memory.
set -euo pipefail
cd "$(dirname "$0")/../work/rattle/antt"
if [ "$(uname)" = Darwin ]; then timer=(/usr/bin/time -l); else timer=(/usr/bin/time -v); fi
"${timer[@]}" cargo build --release -p antt -p antt-core
