#!/usr/bin/env bash
# Write the ethereum1 genesis state into the datadir (run once; safe to re-run).
set -euo pipefail
cd "$(dirname "$0")/.."

GETH="${GETH:-./bin/geth}"
DATADIR="${DATADIR:-./ethereum1-data}"

if [ ! -x "$GETH" ]; then
  echo "geth not found at $GETH — run scripts/install-geth.sh first." >&2
  exit 1
fi

"$GETH" --datadir "$DATADIR" init genesis.json
echo "Genesis initialized in $DATADIR"
