#!/usr/bin/env bash
# System packages, .venv and Python dependencies; then authenticate Earth Engine once.
set -euo pipefail
cd "$(dirname "$0")"
if command -v apt-get >/dev/null; then sudo apt-get update && xargs -a apt-packages.txt sudo apt-get install -y; fi
python3 -m venv .venv
. .venv/bin/activate
pip install --upgrade pip
pip install -r requirements.txt
echo
echo "Done. Next: source .venv/bin/activate && earthengine authenticate && export EE_PROJECT=<your-cloud-project>"
