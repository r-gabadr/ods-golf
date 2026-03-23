# Compute Playbook

This repo is a public worklog and staging area, not the final submission repo.

## Phase 1: transfer check

First confirm that the current best local candidate transfers without architecture
 changes:

- variant: `shared2specmlp3m32bg4k_lr003`
- fixed settings:
  - `NUM_UNIQUE_LAYERS=2`
  - `SPECTRAL_MIXER=1`
  - `SPECTRAL_IMPL=complex`
  - `MLP_MULT=3`
  - `SPECTRAL_MODES=32`
  - `BIGRAM_HASH_BUCKETS=4096`
  - `BIGRAM_HASH_LR=0.03`
- seeds: `1337 1338`

Runner:

```bash
bash scripts/run_transfer_check.sh
```

Acceptance criteria:

- score does not materially regress versus the current local result
- variance across the two seeds is reasonable
- final artifact size remains safely below the challenge cap

## Phase 2: minimal profitable sweep

Only sweep the current winning family.

### Sweep 1: spectral modes

- `spectral_modes = 20 24 28 32`
- keep `NUM_UNIQUE_LAYERS=2`
- use `SEEDS_PER_SETTING=2` and select by mean roundtrip `val_bpb`

### Sweep 2: unique layers

- use the best `spectral_modes` from sweep 1
- sweep `NUM_UNIQUE_LAYERS = 1 2 3`
- keep `SEEDS_PER_SETTING=2` here as well

Runner:

```bash
bash scripts/run_h100_sweeps.sh
```

Override the second sweep after mode selection:

```bash
BEST_MODES_FOR_UNIQUE=32 PHASE=unique bash scripts/run_h100_sweeps.sh
```

## Promotion rule

Only one candidate should move forward toward an official fork. It must:

- beat the current local best repeatedly
- stay within the artifact cap
- keep a small, explainable diff relative to the official starter

## Official submission path

Do not submit from this repo.

When a single candidate is clearly ahead:

1. fork `openai/parameter-golf`
2. port only the minimal winning changes
3. rerun logs/score in the official tree
4. open the PR there with code, logs, score, and a short write-up
