#!/usr/bin/env bash
# Runs SRBMiner (Pearl, GPU) and XMRig (Monero, CPU) side by side,
# both paying into the same Kryptex account (e-mail = wallet).
# Each miner restarts itself after 10s if it exits (pool hiccups,
# Pearl fork transitions). Stop the container to stop billing.

set -u

if [ -z "${KRYPTEX_EMAIL:-}" ]; then
  echo "[entrypoint] ERROR: KRYPTEX_EMAIL is not set. Set it to the e-mail registered at Kryptex."
  exit 1
fi

WORKER="${WORKER:-salad1}"
PRL_POOL="${PRL_POOL:-prl.kryptex.network:7048}"
XMR_POOL="${XMR_POOL:-xmr.kryptex.network:7029}"
ENABLE_XMR="${ENABLE_XMR:-1}"

echo "[entrypoint] worker=${WORKER} prl_pool=${PRL_POOL} xmr_pool=${XMR_POOL} enable_xmr=${ENABLE_XMR}"
nvidia-smi -L 2>/dev/null || echo "[entrypoint] nvidia-smi not available (GPU may still work)"
nproc | sed 's/^/[entrypoint] vCPUs: /'

run_srb() {
  while true; do
    echo "[srb] starting Pearl miner"
    /opt/miners/srb/SRBMiner-MULTI \
      --disable-cpu \
            --gpu-id 0 \
      --algorithm pearlhash \
      --pool "${PRL_POOL}" \
      --wallet "${KRYPTEX_EMAIL}/${WORKER}" \
      --password x
    echo "[srb] exited (code $?), restarting in 10s"
    sleep 10
  done
}

run_xmrig() {
  while true; do
    echo "[xmrig] starting Monero miner"
    /opt/miners/xmrig/xmrig \
      -o "${XMR_POOL}" \
      -u "${KRYPTEX_EMAIL}/${WORKER}" \
      -p x
    echo "[xmrig] exited (code $?), restarting in 10s"
    sleep 10
  done
}

run_srb &
if [ "${ENABLE_XMR}" = "1" ]; then
  run_xmrig &
fi

wait
