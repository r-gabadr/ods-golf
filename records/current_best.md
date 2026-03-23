# Current Best Local Candidate

- short-run architecture winner: `shared2specmlp3m32bg4k_lr003`
- best short-run full-data roundtrip `val_bpb`: `3.0708`
- best repeated long-run local-proxy winner: `shared2specmlp3m80bg4k_lr003_d512_l16_u8`
- repeated long-run local-proxy mean `val_bpb` over `3/3` seeds: `0.0187`
- previous repeated local-proxy winner: `shared2specmlp3m64bg4k_lr003_d512_l16_u8`
- previous repeated mean `val_bpb`: `0.0212`
- repeated winner artifact size: `11,964,227` bytes
- repeated winner model params: `22,568,993`

## Short reading

The short-run architectural improvement came from extending the old winning family with:

- shared depth with `NUM_UNIQUE_LAYERS=2`
- spectral mixing in `complex` mode
- `MLP_MULT=3`
- `BigramHash(4096)`
- a lower dedicated bigram-hash learning rate: `BIGRAM_HASH_LR=0.03`
- more spectral modes: `32`

The long-run local-proxy improvement then came from two additional steps:

- widening/deepening the same family up to `MODEL_DIM=512`, `NUM_LAYERS=16`
- relaxing the tying from `NUM_UNIQUE_LAYERS=2` to `NUM_UNIQUE_LAYERS=8`
- increasing spectral modes again from `32` to `64` on the larger model
- keeping the same `bg4k + lr003` family
- giving the model a longer budget (`64` iterations on the local proxy)

The latest repeated step then pushed modes once more:

- `m64` repeated cleanly across seeds
- `m80` then repeated cleanly across seeds and beat `m64`
- so `m80` is now the repeated winner and `m64` is the previous fallback

## Exact forward-looking reproduction

Command:

```bash
SEED=1401 RUN_ID=repro_shared2specmlp3m80bg4k_lr003_d512_l16_u8_s1401_i64 \
ITERATIONS=64 VAL_LOSS_EVERY=64 TRAIN_LOG_EVERY=8 MAX_WALLCLOCK_SECONDS=1500 \
bash scripts/run_local_smoke.sh shared2specmlp3m80bg4k_lr003_d512_l16_u8
```

Pinned settings:

- `NUM_UNIQUE_LAYERS=8`
- `NUM_LAYERS=16`
- `MODEL_DIM=512`
- `SPECTRAL_MIXER=1`
- `SPECTRAL_IMPL=complex`
- `MLP_MULT=3`
- `SPECTRAL_MODES=80`
- `BIGRAM_HASH_BUCKETS=4096`
- `BIGRAM_HASH_LR=0.03`
- `ITERATIONS=64`
- local environment assumption: WSL Ubuntu 22.04 + single RTX 5070

Historical note:

- the best phase-A mean that has already been repeated across `3/3` runs is still
  `shared2specmlp3m24` at `3.2783`; that remains the clean multi-run baseline in
  [phase_a_official_summary.md](/home/r/z_folder/a/ods-golf/results/phase_a_official_summary.md)
- `shared2specmlp3m32bg4k_lr003` is the best short-run architecture win so far
- `shared2specmlp3m80bg4k_lr003_d512_l16_u8` is the best long-run local-proxy win so far
- the intermediate ladder points improved monotonically: `192x6 -> 256x8 -> 320x10 -> 384x12 -> 512x16`
- the first useful relaxation of tying was `NUM_UNIQUE_LAYERS=8` at `512x16`
- on that bigger model, `SPECTRAL_MODES=64` beat both `32` and `48` across repeated runs
- `SPECTRAL_MODES=80` then beat `64` across `3/3` local repeats
- the long-run local-proxy numbers are useful for direction-finding, but they should
  not be treated as a leaderboard-grade claim until repeated on a more faithful setup

## Caveats

- this is a local result on the public replication path
- it is not yet a leaderboard-grade claim
- transfer to datacenter hardware still needs validation
- this repo is the public worklog, not the final official submission repo
