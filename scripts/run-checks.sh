#!/usr/bin/env bash
# Run each test project through `antt check` and print verdict lines and timings.
# Usage: run-checks.sh [--mathlib]
set -uo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
antt="$root/work/rattle/antt/target/release/antt"
lib="$root/work/rattle/antt/lib"
export TERM=dumb
run=$(mktemp -d)
for case in true false hole axiom; do
    mkdir -p "$run/$case/src"
    cp "$root/tests/$case/Bag.antt" "$run/$case/src/Bag.antt"
    echo "mod Bag" > "$run/$case/src/Lib.antt"
    echo "{\"name\": \"scratch\", \"mounts\": {\"std\": \"$lib\"}}" > "$run/$case/antt-project.json"
    echo "== $case"
    (cd "$run/$case" && "$antt" check src 2>&1 | grep -v 'cache:' | grep -v '^src/Lib')
    echo "exit status: $?"
done
echo "== axiom, allowed with --allow-axioms"
(cd "$run/axiom" && "$antt" check --allow-axioms scratch.Bag.cheat src 2>&1 | grep -v 'cache:' | grep -v '^src/Lib')
echo "== standard library"
(cd "$lib" && "$antt" check . 2>&1 | tail -2)
if [ "${1:-}" = "--mathlib" ]; then
    threads=$(python3 -c "import json;print(json.load(open('$root/config.json'))['antt_threads'])")
    echo "== Mathlib translation, $threads threads"
    (cd "$root/work/rattle/antt/mathlib" && "$antt" check -j "$threads" . 2>&1 | tail -1)
fi
rm -rf "$run"
