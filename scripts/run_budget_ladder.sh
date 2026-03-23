#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RUNNER="${ROOT}/scripts/run_local_smoke.sh"
MODE="${MODE:-shared2specmlp3m32bg4k_lr003}"
LOG_DIR="${LOG_DIR:-${ROOT}/logs}"
RUN_PREFIX="${RUN_PREFIX:-budget}"
SEED="${SEED:-1401}"

# Entries are MODEL_DIMxNUM_LAYERS.
LADDER="${LADDER:-192x6 256x8 320x10 384x12}"

mkdir -p "${LOG_DIR}"

for entry in ${LADDER}; do
  model_dim="${entry%x*}"
  num_layers="${entry#*x}"
  run_id="${RUN_PREFIX}_${MODE}_d${model_dim}_l${num_layers}_s${SEED}"
  log_path="${LOG_DIR}/${run_id}.txt"
  echo "=== ${run_id} ==="
  env \
    RUN_ID="${run_id}" \
    MODEL_DIM="${model_dim}" \
    NUM_LAYERS="${num_layers}" \
    SEED="${SEED}" \
    bash "${RUNNER}" "${MODE}" | tee "${log_path}"
done
