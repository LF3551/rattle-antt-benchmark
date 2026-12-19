#!/usr/bin/env bash
# Clone the pinned upstream commit into ./work/rattle.
set -euo pipefail
cd "$(dirname "$0")/.."
commit=$(python3 -c "import json;print(json.load(open('config.json'))['commit'])")
url=$(python3 -c "import json;print(json.load(open('config.json'))['upstream'])")
mkdir -p work
if [ ! -d work/rattle ]; then
    git clone --depth 1 "$url" work/rattle
fi
actual=$(git -C work/rattle rev-parse HEAD)
if [ "$actual" != "$commit" ]; then
    git -C work/rattle fetch --depth 1 origin "$commit"
    git -C work/rattle checkout -q "$commit"
fi
echo "rattle at $(git -C work/rattle rev-parse HEAD)"
