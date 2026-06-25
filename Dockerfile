# Ethereum-2 node image.
#
# Builds CoreGeth from the exact commit the ethereum-2 mainnet runs in production
# (10f1ea745 — the v1.12.22 release merge; the binary self-reports 1.12.23-unstable).
# Building from source keeps the image trust-minimized and cross-architecture.

FROM golang:1.21-bookworm AS build
ARG COREGETH_COMMIT=10f1ea745cd89d72c398484a234cdc7fb29ecc32
RUN apt-get update \
 && apt-get install -y --no-install-recommends git make ca-certificates \
 && rm -rf /var/lib/apt/lists/*
WORKDIR /src
# Shallow-fetch just the pinned commit (fast, no full history).
RUN git init -q . \
 && git remote add origin https://github.com/etclabscore/core-geth.git \
 && git fetch -q --depth 1 origin "${COREGETH_COMMIT}" \
 && git checkout -q FETCH_HEAD \
 && make geth

FROM debian:bookworm-slim
RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates \
 && rm -rf /var/lib/apt/lists/*
COPY --from=build /src/build/bin/geth /usr/local/bin/geth
COPY genesis.json /genesis.json
COPY config.toml  /config.toml
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh
VOLUME ["/data"]
# P2P (TCP+UDP) and optional JSON-RPC.
EXPOSE 30303 30303/udp 8545
ENTRYPOINT ["/entrypoint.sh"]
