# Scripts

Minimal public scripts for:

- local smoke reruns
- phase-A style replication
- server-side candidate validation
- local mode sweeps on a fixed family
- local budget ladders over width/depth on a fixed family
- local attention head / KV-head sweeps on a fixed family
- two-seed transfer checks on datacenter hardware
- minimal H100 sweeps on the current best family
- result collection

All scripts assume they are run from this repo tree and use relative paths.

## Reproducibility defaults

- `SEED` is passed explicitly by the runners.
- `scripts/run_phase_a.sh` now derives seeds from `BASE_SEED` (`1337`, `1338`, ...).
- `scripts/run_mode_sweep.sh` sweeps `SPECTRAL_MODES` over a chosen local family.
- `scripts/run_budget_ladder.sh` sweeps `MODEL_DIM x NUM_LAYERS` over a chosen local family.
- `scripts/run_head_sweep.sh` sweeps `NUM_HEADS x NUM_KV_HEADS` over a chosen local family.
- `scripts/run_unique_sweep.sh` sweeps `NUM_UNIQUE_LAYERS` over a chosen local family.
- `scripts/run_transfer_check.sh` runs the current best candidate at seeds `1337 1338`.
- `scripts/run_h100_sweeps.sh` covers:
  - `spectral_modes = 20 24 28 32` with `NUM_UNIQUE_LAYERS=2`
  - `NUM_UNIQUE_LAYERS = 1 2 3` with `BEST_MODES_FOR_UNIQUE` (default `32`)
  - `SEEDS_PER_SETTING=2` by default so sweep summaries can be selected by mean
- `python3 scripts/collect_results.py` now emits local, transfer, and H100 sweep summaries into `results/`
