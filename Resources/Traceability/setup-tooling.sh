#!/bin/bash
# Fetch the credible-process toolchain at the commits pinned in Resources/credible-process.lock and
# install the tools package (editable, with the modelica and report extras) into the interpreter
# that runs the gate.
#
#   Resources/Traceability/setup-tooling.sh            # clone/fetch + checkout + pip install -e
#   PY=/path/to/python3 Resources/Traceability/setup-tooling.sh
set -euo pipefail
cd "$(dirname "$0")/../.."
PY="${PY:-$(sed -n 's/^ *python: *//p' credible-process.yaml | head -1)}"
PY="${PY:-python3}"
LOCK=Resources/credible-process.lock
grep -v '^#' "$LOCK" | while read -r name url sha; do
    [ -z "$name" ] && continue
    dir="Resources/$name"
    if [ ! -d "$dir/.git" ]; then git clone -q "$url" "$dir"; fi
    if [ "$(git -C "$dir" rev-parse HEAD)" != "$sha" ]; then
        git -C "$dir" fetch -q origin
        git -C "$dir" checkout -q "$sha"
    fi
    echo "  $name at $(git -C "$dir" rev-parse --short HEAD)"
done
"$PY" -m pip install -q -e "Resources/credible-process-tools[dev,modelica,report]"
CREDIBLE_PROCESS_SCHEMAS="$PWD/Resources/credible-process-schemas" "$PY" -m credible_process.cli info
