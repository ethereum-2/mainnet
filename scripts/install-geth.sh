#!/usr/bin/env bash
# Download the ethereum-2 node client (CoreGeth) and verify its checksum.
# Linux/amd64 prebuilt binary only. For other platforms use Docker (recommended)
# or build CoreGeth from source — see docs/RUN-A-NODE.md.
set -euo pipefail
cd "$(dirname "$0")/.."

REL_TAG="${REL_TAG:-client-coregeth-v1.12.23}"
ASSET="geth-linux-amd64"
EXPECTED_SHA="8a70993cc46977ba320d6fcae28aee5573d2af6f2f2128ff8eea2ca217bfb9e6"
URL="https://github.com/ethereum-2/mainnet/releases/download/${REL_TAG}/${ASSET}"

os="$(uname -s)"; arch="$(uname -m)"
if [ "$os" != "Linux" ] || [ "$arch" != "x86_64" ]; then
  echo "This prebuilt binary is Linux/amd64 only (you are $os/$arch)."
  echo "Use the Docker path (docker compose up -d) or build CoreGeth from source."
  exit 1
fi

mkdir -p bin
echo "Downloading $URL ..."
curl -fsSL "$URL" -o bin/geth

echo "Verifying sha256 ..."
echo "${EXPECTED_SHA}  bin/geth" | sha256sum -c -
chmod +x bin/geth
echo "OK -> ./bin/geth"
./bin/geth version | head -6
