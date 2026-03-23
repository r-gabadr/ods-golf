#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RUNNER="${ROOT}/scripts/run_local_smoke.sh"

MODE="${1:-shared2specmlp3m24bg4k_lr003}"
SHIFTED=0
if [[ $# -gt 0 ]]; then
  SHIFTED=1
  shift
fi

if [[ $# -gt 0 ]]; then
  MODES=("$@")
else
  MODES=(20 24 28 32)
fi

RUN_PREFIX="${RUN_PREFIX:-mode_sweep}"
SEED="${SEED:-1337}"
LOG_DIR="${LOG_DIR:-${ROOT}/logs}"
mkdir -p "${LOG_DIR}"

for mode_count in "${MODES[@]}"; do
  run_id="${RUN_PREFIX}_${MODE}_m${mode_count}"
  log_path="${LOG_DIR}/${run_id}.txt"
  echo "=== ${run_id} ==="
  env \
    RUN_ID="${run_id}" \
    SPECTRAL_MODES="${mode_count}" \
    SEED="${SEED}" \
    bash "${RUNNER}" "${MODE}" | tee "${log_path}"
done
