#!/usr/bin/env sh
# Ethereum-2 node container entrypoint.
# Idempotent: initializes the genesis state on first boot, then runs geth.
set -e

DATADIR="${DATADIR:-/data}"
GENESIS="${GENESIS:-/genesis.json}"
CONFIG="${CONFIG:-/config.toml}"

if [ ! -d "$DATADIR/geth/chaindata" ]; then
  echo "[entrypoint] First run — writing genesis state to $DATADIR ..."
  geth --datadir "$DATADIR" init "$GENESIS"
else
  echo "[entrypoint] Existing chaindata found in $DATADIR — skipping init."
fi

# Base command: datadir + bootnode-baked config + P2P port.
set -- geth --datadir "$DATADIR" --config "$CONFIG" --port "${P2P_PORT:-30303}"

# Optional JSON-RPC. Bound to 0.0.0.0 *inside* the container; docker-compose only
# publishes it to 127.0.0.1 on the host. Keep RPC_ENABLED=false unless you need it.
if [ "${RPC_ENABLED:-false}" = "true" ]; then
  set -- "$@" --http --http.addr 0.0.0.0 --http.port "${RPC_PORT:-8545}" \
            --http.api "${RPC_API:-eth,net,web3}" --http.vhosts '*' --http.corsdomain '*'
fi

# Anything extra the operator wants to append.
if [ -n "${EXTRA_FLAGS:-}" ]; then
  # shellcheck disable=SC2086
  set -- "$@" $EXTRA_FLAGS
fi

echo "[entrypoint] exec: $*"
exec "$@"
