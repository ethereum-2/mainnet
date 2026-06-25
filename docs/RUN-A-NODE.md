# Running an Ethereum-2 node

This guide covers both boot paths in depth and how to expose JSON-RPC safely.

## Requirements

- **Docker path:** Docker Engine 24+ with the Compose plugin. Any OS/arch.
- **Native path:** Linux/amd64 (glibc 2.34+, e.g. Ubuntu 22.04/24.04, Debian 12). ~2 GB
  RAM and a few GB of disk for the current chain; grows over time.
- Outbound access to the bootnode at `185.194.219.116:30303` (TCP **and** UDP).

## Path A — Docker

```bash
git clone https://github.com/ethereum-2/mainnet.git
cd mainnet
cp .env.example .env
docker compose up -d
docker compose logs -f
```

What happens:
1. The image builds CoreGeth from commit `10f1ea745` (first build only; cached after).
2. `entrypoint.sh` runs `geth init genesis.json` on the empty volume (first boot only).
3. geth starts with `config.toml`, dials the bootnode, and begins syncing.

Healthy logs look like `Wrote genesis block OK ... hash=10c89f..23275a`, then
`Looking for peers` followed by `Imported new chain segment`.

Useful commands:

```bash
docker compose logs -f             # follow logs
docker compose ps                  # status
docker compose down                # stop (keeps the data volume)
docker compose exec node geth attach /data/geth.ipc   # JS console (eth.blockNumber, admin.peers)
```

### Tunables (`.env`)

| Variable | Default | Meaning |
|---|---|---|
| `P2P_PORT` | `30303` | P2P listen port (TCP+UDP). Forward it on your router for inbound peers. |
| `RPC_ENABLED` | `false` | `true` serves `eth,net,web3`. |
| `RPC_PORT` | `8545` | RPC port, **published to `127.0.0.1` only** by compose. |
| `RPC_API` | `eth,net,web3` | RPC module allowlist. |
| `EXTRA_FLAGS` | _(empty)_ | Extra geth flags appended verbatim. |

## Path B — native (Linux/amd64)

```bash
git clone https://github.com/ethereum-2/mainnet.git
cd mainnet
./scripts/install-geth.sh      # -> ./bin/geth (sha256-verified)
./scripts/init-node.sh         # writes genesis state into ./ethereum2-data
./scripts/run-node.sh          # runs in the foreground
```

Pass extra flags through `run-node.sh`, e.g. enable a localhost RPC:

```bash
./scripts/run-node.sh --http --http.addr 127.0.0.1 --http.api eth,net,web3
```

### Run it as a service

Edit [`systemd/ethereum2-node.service`](../systemd/ethereum2-node.service), replacing
`__USER__` and `__INSTALL_DIR__` with your user and the absolute path to this clone:

```bash
sudo cp systemd/ethereum2-node.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now ethereum2-node
journalctl -u ethereum2-node -f
```

### Build the client yourself

```bash
git clone https://github.com/etclabscore/core-geth.git
cd core-geth && git checkout 10f1ea745 && make geth
# then point the scripts at it:
GETH=$(pwd)/build/bin/geth ../mainnet/scripts/run-node.sh
```

## Exposing JSON-RPC safely

- Keep RPC bound to `127.0.0.1`. Never bind `0.0.0.0` on a public host without a firewall
  and a method allowlist in front of it.
- Only enable the modules you need (`eth,net,web3`). Do **not** expose
  `admin`, `personal`, `debug`, `txpool`, or `miner` publicly.
- If you need a public endpoint, put a reverse proxy / allowlist in front — or just use
  the hosted `https://rpc.ethereum-2.org`.

## Troubleshooting

- **0 peers:** confirm outbound TCP **and UDP** 30303 to `185.194.219.116` aren't blocked.
  Check peers with `geth attach` → `admin.peers`.
- **Wrong genesis / won't sync:** the init must print `hash=10c89f..23275a`. If it differs,
  your `genesis.json` was modified — re-clone.
- **Stuck height:** compare against the explorer or `https://rpc.ethereum-2.org`
  (`eth_blockNumber`).
