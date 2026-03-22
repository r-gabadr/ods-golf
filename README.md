# ODS Golf

Compact shared-block + low-mode spectral-mixer experiments for the
[OpenAI Parameter Golf](https://openai.com/index/parameter-golf/) challenge.

This repo is a clean public slice of a larger private research program. It only
contains the compact-model work relevant to Parameter Golf.

## Current local result

Best local replicated variant so far:

- `shared2specmlp3m24`
- post-quant roundtrip `val_bpb`: `3.2783` mean over `3/3` local phase-A runs
- artifact size: `~737,549` bytes

Reference local numbers:

- baseline: `3.3188`
- shared2spec: `3.3074`
- shared2specmlp3: `3.2953`
- shared2specmlp3m24: `3.2783`

## What is in this repo

- a patched `train_gpt.py` derived from the official challenge starter
- minimal scripts to rerun local smoke and phase-A style comparisons
- result tables used to choose the current best local variant
- short method and roadmap notes

## Current best idea

The best local variant combines:

- shared blocks (`shared2`)
- cheap low-mode spectral mixing
- `MLP3`
- 24 spectral modes

## Current status

This tree is intended to support:

- a compute-grant application
- a `1xH100` validation pass
- and, if it transfers, a future public non-record submission

It does not expose the broader private ODS runtime.
