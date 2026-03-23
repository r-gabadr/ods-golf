#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RUNNER="${ROOT}/scripts/run_server_candidate.sh"
PHASE="${PHASE:-both}"
BASE_SEED="${BASE_SEED:-1337}"
SEEDS_PER_SETTING="${SEEDS_PER_SETTING:-2}"
MODE_SWEEP_VALUES="${MODE_SWEEP_VALUES:-20 24 28 32}"
UNIQUE_SWEEP_VALUES="${UNIQUE_SWEEP_VALUES:-1 2 3}"
BEST_MODES_FOR_UNIQUE="${BEST_MODES_FOR_UNIQUE:-32}"
MODE_FAMILY="${MODE_FAMILY:-shared2specmlp3m32bg4k_lr003}"

run_mode_sweep() {
  local idx=0
  local modes
  for modes in ${MODE_SWEEP_VALUES}; do
    local rep
    for rep in $(seq 1 "${SEEDS_PER_SETTING}"); do
      local rep_tag
      local seed
      local run_id
      rep_tag="$(printf '%02d' "${rep}")"
      seed="$((BASE_SEED + idx))"
      run_id="h100_modes_m${modes}_r${rep_tag}_s${seed}"
      echo "=== ${run_id} ==="
      RUN_ID="${run_id}" \
      SEED="${seed}" \
      NUM_UNIQUE_LAYERS=2 \
      MLP_MULT=3 \
      SPECTRAL_MIXER=1 \
      SPECTRAL_IMPL=complex \
      SPECTRAL_MODES="${modes}" \
      bash "${RUNNER}" "${MODE_FAMILY}"
      idx="$((idx + 1))"
    done
  done
}

run_unique_sweep() {
  local idx=0
  local unique
  for unique in ${UNIQUE_SWEEP_VALUES}; do
    local rep
    for rep in $(seq 1 "${SEEDS_PER_SETTING}"); do
      local rep_tag
      local seed
      local run_id
      rep_tag="$(printf '%02d' "${rep}")"
      seed="$((BASE_SEED + 100 + idx))"
      run_id="h100_unique_u${unique}_m${BEST_MODES_FOR_UNIQUE}_r${rep_tag}_s${seed}"
      echo "=== ${run_id} ==="
      RUN_ID="${run_id}" \
      SEED="${seed}" \
      NUM_UNIQUE_LAYERS="${unique}" \
      MLP_MULT=3 \
      SPECTRAL_MIXER=1 \
      SPECTRAL_IMPL=complex \
      SPECTRAL_MODES="${BEST_MODES_FOR_UNIQUE}" \
      bash "${RUNNER}" "${MODE_FAMILY}"
      idx="$((idx + 1))"
    done
  done
}

case "${PHASE}" in
  mode)
    run_mode_sweep
    ;;
  unique)
    run_unique_sweep
    ;;
  both)
    run_mode_sweep
    run_unique_sweep
    ;;
  *)
    echo "usage: $0 with PHASE=mode|unique|both" >&2
    exit 2
    ;;
esac
