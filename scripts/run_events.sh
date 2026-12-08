#!/usr/bin/env bash
# Runs the whole notebook headless for both events (September and October 2024) and keeps the executed copies.
# Needs Earth Engine credentials (earthengine authenticate) and EE_PROJECT set to your Cloud project.
set -euo pipefail
cd "$(dirname "$0")/.."
for M in sept oct; do
  python3 - "$M" <<'PY'
import json, sys
nb = json.load(open('flood_analysis.ipynb'))
for c in nb['cells']:
    s = ''.join(c['source'])
    if 'MONTH = "oct"' in s:
        c['source'] = s.replace('MONTH = "oct"', f'MONTH = "{sys.argv[1]}"')
json.dump(nb, open(f'run_{sys.argv[1]}.ipynb', 'w'))
PY
  jupyter nbconvert --to notebook --execute --ExecutePreprocessor.timeout=1800 "run_$M.ipynb" --output "executed_$M.ipynb"
  echo "$M: executed_$M.ipynb"
done
