#!/bin/sh
# Rebuilds CATALOG.md, catalog/*.md and docs/index.html from data/, offline.
set -e
cd "$(dirname "$0")/.."
MODE=embedding python3 tools/gen.py
