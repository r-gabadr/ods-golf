#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RUNNER="${ROOT}/scripts/run_local_smoke.sh"
MODE="${MODE:-shared2specmlp3m32bg4k_lr003}"
LOG_DIR="${LOG_DIR:-${ROOT}/logs}"
RUN_PREFIX="${RUN_PREFIX:-unique}"
SEED="${SEED:-1401}"
MODEL_DIM="${MODEL_DIM:-512}"
NUM_LAYERS="${NUM_LAYERS:-16}"
UNIQUE_SWEEP="${UNIQUE_SWEEP:-2 4 8}"

mkdir -p "${LOG_DIR}"

for unique_layers in ${UNIQUE_SWEEP}; do
  run_id="${RUN_PREFIX}_${MODE}_d${MODEL_DIM}_l${NUM_LAYERS}_u${unique_layers}_s${SEED}"
  log_path="${LOG_DIR}/${run_id}.txt"
  echo "=== ${run_id} ==="
  env \
    RUN_ID="${run_id}" \
    MODEL_DIM="${MODEL_DIM}" \
    NUM_LAYERS="${NUM_LAYERS}" \
    NUM_UNIQUE_LAYERS="${unique_layers}" \
    SEED="${SEED}" \
    bash "${RUNNER}" "${MODE}" | tee "${log_path}"
done
