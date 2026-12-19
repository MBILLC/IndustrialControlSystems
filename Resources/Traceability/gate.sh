#!/bin/bash
# The release gate of IndustrialControlSystems.
# The release gate: `csp modelica gate` (credible-process-tools). --strict: open sign-off items fail too.
cd "$(dirname "$0")/../.." || exit 1
PY="${PY:-$(sed -n 's/^ *python: *//p' credible-process.yaml | head -1)}"
exec "${PY:-python3}" -m credible_process.cli modelica gate "$@"
