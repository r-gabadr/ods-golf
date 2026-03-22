#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RUNNER="${ROOT}/scripts/run_local_smoke.sh"
COLLECTOR="${ROOT}/scripts/collect_results.py"

ITERATIONS="${ITERATIONS:-8}"
MAX_WALLCLOCK_SECONDS="${MAX_WALLCLOCK_SECONDS:-300}"
COUNT_BASELINE="${COUNT_BASELINE:-1}"
COUNT_SHARED2="${COUNT_SHARED2:-1}"
COUNT_SHARED2SPEC="${COUNT_SHARED2SPEC:-3}"
COUNT_SHARED2SPECMLP3="${COUNT_SHARED2SPECMLP3:-2}"
COUNT_SHARED2SPECMLP3M24="${COUNT_SHARED2SPECMLP3M24:-3}"

run_mode() {
  local mode="$1"
  local count="$2"
  local rep
  for rep in $(seq 1 "${count}"); do
    local rep_tag
    rep_tag="$(printf '%02d' "${rep}")"
    local run_id="phase_a_5070_${mode}_r${rep_tag}"
    echo "=== ${run_id} ==="
    ITERATIONS="${ITERATIONS}" \
    MAX_WALLCLOCK_SECONDS="${MAX_WALLCLOCK_SECONDS}" \
    RUN_ID="${run_id}" \
    bash "${RUNNER}" "${mode}"
  done
}

run_mode baseline "${COUNT_BASELINE}"
run_mode shared2 "${COUNT_SHARED2}"
run_mode shared2spec "${COUNT_SHARED2SPEC}"
run_mode shared2specmlp3 "${COUNT_SHARED2SPECMLP3}"
run_mode shared2specmlp3m24 "${COUNT_SHARED2SPECMLP3M24}"

python3 "${COLLECTOR}"

