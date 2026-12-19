#!/usr/bin/env bash
# Raw line counts (blank lines and comments included) per scope and file type.
set -euo pipefail
cd "$(dirname "$0")/../work/rattle"
count() { git ls-files -- "$@" | tr '\n' '\0' | xargs -0 cat 2>/dev/null | wc -l | tr -d ' '; }
echo "files: $(git ls-files | wc -l | tr -d ' ')"
for ext in rt antt rs lean; do echo "all .$ext: $(count "*.$ext")"; done
for dir in rattle/compiler rattle/library rattle/examples/zlib; do
    echo "$dir: rattle=$(count "$dir/**/*.rt") antt=$(count "$dir/**/*.antt")"
done
echo "antt/mathlib: antt=$(count 'antt/mathlib/**/*.antt')"
for role in specs proofs; do
    n=$(git ls-files rattle/examples/zlib | grep "/$role/" | grep '\.antt$' | tr '\n' '\0' | xargs -0 cat | wc -l | tr -d ' ')
    echo "zlib $role: $n"
done
