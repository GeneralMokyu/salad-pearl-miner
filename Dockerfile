# Pearl (GPU) + Monero (CPU) dual miner for SaladCloud
# Miners are downloaded from their official GitHub releases and verified
# against pinned SHA256 checksums at build time.
#
# Pinned versions (checked 2026-12-02):
#   SRBMiner-Multi 3.9.2  (official MD5 also matched: d7487f5c525ad96343ba9b2054d32566)
#   XMRig 6.27.0          (official SHA256SUMS matched)
# Pearl hard-forks often make old miners produce invalid shares.
# If mining stops earning, bump SRB_VERSION/SRB_FILE/SRB_SHA256 first.

FROM nvidia/cuda:12.6.3-base-ubuntu22.04

ARG SRB_VERSION=3.9.2
ARG SRB_FILE=SRBMiner-Multi-3-9-2-Linux.tar.gz
ARG SRB_SHA256=c358fea20d6ae4d48445d8ad25d8b7bd5aaf6f30270bd3f13b2b8ac3ef701a55
ARG XMRIG_VERSION=6.27.0
ARG XMRIG_FILE=xmrig-6.27.0-linux-static-x64.tar.gz
ARG XMRIG_SHA256=1357440946eff0ee02042473c2da96b0543f88ba4e45d9abde62ec7eb428ccdb

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      curl wget ca-certificates libcurl4 libssl3 \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /opt/miners

RUN curl -fsSL -o srb.tar.gz \
      "https://github.com/doktor83/SRBMiner-Multi/releases/download/${SRB_VERSION}/${SRB_FILE}" \
 && echo "${SRB_SHA256}  srb.tar.gz" | sha256sum -c - \
 && mkdir -p srb \
 && tar xzf srb.tar.gz -C srb --strip-components=1 \
 && rm srb.tar.gz \
 && chmod +x srb/SRBMiner-MULTI

RUN curl -fsSL -o xmrig.tar.gz \
      "https://github.com/xmrig/xmrig/releases/download/v${XMRIG_VERSION}/${XMRIG_FILE}" \
 && echo "${XMRIG_SHA256}  xmrig.tar.gz" | sha256sum -c - \
 && mkdir -p xmrig \
 && tar xzf xmrig.tar.gz -C xmrig --strip-components=1 \
 && rm xmrig.tar.gz \
 && chmod +x xmrig/xmrig

COPY entrypoint.sh /opt/miners/entrypoint.sh
RUN chmod +x /opt/miners/entrypoint.sh

ENTRYPOINT ["/opt/miners/entrypoint.sh"]
