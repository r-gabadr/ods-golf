#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RUNNER="${ROOT}/scripts/run_local_smoke.sh"
MODE="${MODE:-shared2specmlp3m32bg4k_lr003}"
LOG_DIR="${LOG_DIR:-${ROOT}/logs}"
RUN_PREFIX="${RUN_PREFIX:-heads}"
SEED="${SEED:-1401}"
MODEL_DIM="${MODEL_DIM:-256}"
NUM_LAYERS="${NUM_LAYERS:-8}"
HEAD_SWEEP="${HEAD_SWEEP:-4x2 8x2 8x4}"

mkdir -p "${LOG_DIR}"

for entry in ${HEAD_SWEEP}; do
  num_heads="${entry%x*}"
  num_kv_heads="${entry#*x}"
  run_id="${RUN_PREFIX}_${MODE}_d${MODEL_DIM}_l${NUM_LAYERS}_h${num_heads}_kv${num_kv_heads}_s${SEED}"
  log_path="${LOG_DIR}/${run_id}.txt"
  echo "=== ${run_id} ==="
  env \
    RUN_ID="${run_id}" \
    MODEL_DIM="${MODEL_DIM}" \
    NUM_LAYERS="${NUM_LAYERS}" \
    NUM_HEADS="${num_heads}" \
    NUM_KV_HEADS="${num_kv_heads}" \
    SEED="${SEED}" \
    bash "${RUNNER}" "${MODE}" | tee "${log_path}"
done
