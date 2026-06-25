# Connect a wallet to Ethereum-2

Ethereum-2 is an EVM chain, so any Ethereum-compatible wallet works once you add the
network.

## Network details

| Field | Value |
|---|---|
| Network name | Ethereum-2 |
| New RPC URL | `https://rpc.ethereum-2.org` |
| Chain ID | `588588` |
| Currency symbol | `ETH2` |
| Block explorer URL | `https://explorer.ethereum-2.org` |

## MetaMask

1. Open MetaMask → network dropdown → **Add network** → **Add a network manually**.
2. Fill in the values from the table above.
3. **Save**, then switch to **Ethereum-2**.

Your existing Ethereum address works as-is — the same key controls your address on every
EVM chain. Balances and history are per-chain.

## Programmatic access

```bash
curl -s -X POST https://rpc.ethereum-2.org \
  -H 'Content-Type: application/json' \
  --data '{"jsonrpc":"2.0","method":"eth_chainId","params":[],"id":1}'
# -> {"jsonrpc":"2.0","id":1,"result":"0x8fb2c"}   (0x8fb2c = 588588)
```

The public RPC exposes the `eth`, `net`, and `web3` modules only. To run against your own
node instead, enable RPC locally — see [RUN-A-NODE.md](RUN-A-NODE.md).

## Verifying you're on the right chain

- `eth_chainId` returns `0x8fb2c` (588588).
- The genesis block hash is
  `0x10c89ff29f807c01de526209dbdb541d4e00390d5076fdf53b6e49f7d923275a`.
