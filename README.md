# ODS Golf

Compact shared-block + low-mode spectral-mixer experiments for the
[OpenAI Parameter Golf](https://openai.com/index/parameter-golf/) challenge.

This repo is a clean public worktree for the compact-model line relevant to
Parameter Golf.

## Current local result

Best short-run architecture result so far:

- `shared2specmlp3m32bg4k_lr003`
- post-quant roundtrip `val_bpb`: `3.0708` on a short full-data local validation run

Best long-run local-proxy result so far:

- repeated winner: `shared2specmlp3m80bg4k_lr003_d512_l16_u8`
- mean post-quant roundtrip `val_bpb` over `3/3` seeds: `0.0187`
- previous repeated winner: `shared2specmlp3m64bg4k_lr003_d512_l16_u8`
- previous repeated mean post-quant roundtrip `val_bpb`: `0.0212`
- repeated winner artifact size: `~11,964,227` bytes

Historical repeated local baseline:

- `shared2specmlp3m24`
- post-quant roundtrip `val_bpb`: `3.2783` mean over `3/3` local phase-A runs

Reference progression:

- baseline: `3.3188`
- shared2spec: `3.3074`
- shared2specmlp3: `3.2953`
- shared2specmlp3m24: `3.2783`
- shared2specmlp3m24bg4k_lr003: `3.0983`
- shared2specmlp3m32bg4k_lr003: `3.0708`
- shared2specmlp3m32bg4k_lr003_d256_l8 @ 64 iters: `0.1228`
- shared2specmlp3m32bg4k_lr003_d320_l10 @ 64 iters: `0.1091`
- shared2specmlp3m32bg4k_lr003_d384_l12 @ 64 iters: `0.0988`
- shared2specmlp3m32bg4k_lr003_d512_l16_u8 @ 64 iters: `0.0661`
- shared2specmlp3m64bg4k_lr003_d512_l16_u8 @ 64 iters: `0.0218`
- shared2specmlp3m80bg4k_lr003_d512_l16_u8 @ 64 iters: `0.0189`

## What is in this repo

- a patched `train_gpt.py` derived from the official challenge starter
- minimal scripts to rerun local smoke and phase-A style comparisons
- result tables used to choose the current best local variant
- short method and roadmap notes

## Current best idea

The current best short-run family combines:

- shared blocks (`NUM_UNIQUE_LAYERS=2`)
- cheap low-mode spectral mixing in `complex` mode
- `MLP3`
- `BigramHash(4096)`
- a dedicated `BIGRAM_HASH_LR=0.03`
- 32 spectral modes

The current best repeated long-run local-proxy variant keeps that family and spends more
budget on width, depth, reduced tying, and a larger low-mode budget:

- `MODEL_DIM=512`
- `NUM_LAYERS=16`
- `NUM_UNIQUE_LAYERS=8`
- `SPECTRAL_MODES=80`

## Exact reproduction of current best

Forward-looking long-run local-proxy reproduction:

```bash
SEED=1401 RUN_ID=repro_shared2specmlp3m80bg4k_lr003_d512_l16_u8_s1401_i64 \
ITERATIONS=64 VAL_LOSS_EVERY=64 TRAIN_LOG_EVERY=8 MAX_WALLCLOCK_SECONDS=1500 \
bash scripts/run_local_smoke.sh shared2specmlp3m80bg4k_lr003_d512_l16_u8
```

Pinned settings for the current best family:

- `NUM_LAYERS=16`
- `MODEL_DIM=512`
- `NUM_UNIQUE_LAYERS=8`
- `SPECTRAL_MIXER=1`
- `SPECTRAL_IMPL=complex`
- `MLP_MULT=3`
- `SPECTRAL_MODES=80`
- `BIGRAM_HASH_BUCKETS=4096`
- `BIGRAM_HASH_LR=0.03`
- `ITERATIONS=64`

How the published repeated winner was calculated:

- sources:
  [s1401](/home/r/z_folder/a/ods-golf/logs/real_bg4k_lr003_m80_d512_l16_u8_s1401_i64.txt),
  [s1402](/home/r/z_folder/a/ods-golf/logs/real_bg4k_lr003_m80_d512_l16_u8_s1402_i64.txt),
  [s1403](/home/r/z_folder/a/ods-golf/logs/real_bg4k_lr003_m80_d512_l16_u8_s1403_i64.txt)
- metric: post-quant roundtrip exact `val_bpb`
- mean/min/max: `0.01873322 / 0.01842193 / 0.01889516`

Previous repeated winner:

- sources:
  [s1401](/home/r/z_folder/a/ods-golf/logs/real_bg4k_lr003_m64_d512_l16_u8_s1401_i64.txt),
  [s1402](/home/r/z_folder/a/ods-golf/logs/real_bg4k_lr003_m64_d512_l16_u8_s1402_i64.txt),
  [s1403](/home/r/z_folder/a/ods-golf/logs/real_bg4k_lr003_m64_d512_l16_u8_s1403_i64.txt)
- mean/min/max: `0.02116019 / 0.02077976 / 0.02177357`

Historical repeated baseline:

- source: [phase_a_official_summary.md](/home/r/z_folder/a/ods-golf/results/phase_a_official_summary.md)
- metric: post-quant roundtrip `val_bpb`
- aggregation: mean over `3/3` complete `shared2specmlp3m24` phase-A runs
- current historical min/max: `3.2781` / `3.2787`

Local environment used for this public replication path:

- WSL Ubuntu 22.04
- single RTX 5070

Updated runner behavior:

- `scripts/run_phase_a.sh` now pins seeds from `BASE_SEED=1337`
- `scripts/run_head_sweep.sh` sweeps `NUM_HEADS x NUM_KV_HEADS` on a fixed family
- `scripts/run_unique_sweep.sh` sweeps `NUM_UNIQUE_LAYERS` on a fixed family
- `scripts/run_transfer_check.sh` is the first datacenter validation step
- `scripts/run_h100_sweeps.sh` covers the planned `modes` and `unique_layers` sweeps

## Current status

This tree is intended to support:

- a compute-grant application
- a `1xH100` validation pass
- and, if it transfers, a future public non-record submission

It is not the final official submission repo. The long-run local-proxy numbers
are direction-finding results, not leaderboard claims. When a candidate is
clearly ahead and repeated across seeds on a faithful setup, the winning diff
should be ported into a fork of `openai/parameter-golf` for the actual PR.
