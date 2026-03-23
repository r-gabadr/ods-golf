#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RUNNER="${ROOT}/scripts/run_server_candidate.sh"
MODE="${MODE:-shared2specmlp3m32bg4k_lr003}"
SEEDS="${SEEDS:-1337 1338}"

for seed in ${SEEDS}; do
  run_id="transfer_h100_${MODE}_s${seed}"
  echo "=== ${run_id} ==="
  RUN_ID="${run_id}" \
  SEED="${seed}" \
  bash "${RUNNER}" "${MODE}"
done
