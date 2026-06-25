#!/usr/bin/env bash
# Run the ethereum-2 full node. Extra args are passed straight to geth.
# Example (enable localhost RPC):
#   ./scripts/run-node.sh --http --http.api eth,net,web3
set -euo pipefail
cd "$(dirname "$0")/.."

GETH="${GETH:-./bin/geth}"
DATADIR="${DATADIR:-./ethereum2-data}"

if [ ! -d "$DATADIR/geth/chaindata" ]; then
  echo "No chaindata in $DATADIR — running init first ..."
  "$GETH" --datadir "$DATADIR" init genesis.json
fi

exec "$GETH" --datadir "$DATADIR" --config config.toml "$@"
