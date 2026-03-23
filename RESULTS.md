# Results

## Local phase-A summary

Metric used for decisions:

- **post-quant roundtrip `val_bpb`**

Current local summary:

| variant | mean roundtrip val_bpb | runs | mean bytes |
| --- | ---: | ---: | ---: |
| baseline | 3.3188 | 1/1 | 1,008,197 |
| shared2spec | 3.3074 | 3/3 | 607,624 |
| shared2specmlp3 | 3.2953 | 2/2 | 732,391 |
| shared2specmlp3m24 | 3.2783 | 3/3 | 737,549 |

## Latest serious local validations

These are single-run full-data checks used to decide what to repeat next.

| variant | roundtrip exact val_bpb | runs | bytes |
| --- | ---: | ---: | ---: |
| shared2specmlp3m24bg4k_lr003 | 3.0983 | 1/1 | 1,118,294 |
| shared2specmlp3m32bg4k_lr003 | 3.0708 | 1/1 | 1,111,767 |
| shared2specmlp3m24bg4k_lr002 | 3.1371 | 1/1 | 1,085,036 |
| shared2specmlp3m32bg4k_lr003_d192_l6 @ 32 iters | 0.5334 | 1/1 | 1,554,060 |
| shared2specmlp3m32bg4k_lr003_d192_l6 @ 64 iters | 0.1801 | 1/1 | 1,604,737 |
| shared2specmlp3m32bg4k_lr003_d256_l8 @ 32 iters | 0.4000 | 1/1 | 2,262,262 |
| shared2specmlp3m32bg4k_lr003_d256_l8 @ 64 iters | 0.1228 | 1/1 | 2,334,164 |
| shared2specmlp3m32bg4k_lr003_d320_l10 @ 64 iters | 0.1091 | 1/1 | 2,648,469 |
| shared2specmlp3m32bg4k_lr003_d384_l12 @ 64 iters | 0.0988 | 1/1 | 2,993,921 |
| shared2specmlp3m32bg4k_lr003_d512_l16_u4 @ 64 iters | 0.0861 | 1/1 | 6,724,550 |
| shared2specmlp3m32bg4k_lr003_d512_l16_u8 @ 64 iters | 0.0661 | 1/1 | 11,568,373 |
| shared2specmlp3m32bg4k_lr003_d512_l16_u11 @ 64 iters | 0.0665 | 1/1 | 15,148,141 |
| shared2specmlp3m48bg4k_lr003_d512_l16_u8 @ 64 iters | 0.0345 | 1/1 | 11,513,160 |
| shared2specmlp3m64bg4k_lr003_d512_l16_u8 @ 64 iters | 0.0218 | 1/1 | 11,910,424 |
| shared2specmlp3m80bg4k_lr003_d512_l16_u8 @ 64 iters | 0.0189 | 1/1 | 11,957,791 |

## Repeated large-model comparisons

The current large-model decision is based on repeated local-proxy runs, not just
one-off wins:

| variant | mean roundtrip exact val_bpb | runs | mean bytes |
| --- | ---: | ---: | ---: |
| shared2specmlp3m64bg4k_lr003_d512_l16_u8 | 0.0212 | 3/3 | 11,875,627 |
| shared2specmlp3m80bg4k_lr003_d512_l16_u8 | 0.0187 | 3/3 | 11,964,227 |

## Interpretation

The main local win is not just from sharing or just from spectral mixing. The
original repeated local win came from the combination:

- shared blocks
- spectral low-mode mixing
- wider `MLP3`
- more spectral modes (`24`)

The next jump came from extending that family with:

- `BigramHash(4096)`
- a dedicated `BIGRAM_HASH_LR=0.03`
- rechecking the low-mode budget and moving from `24` to `32`

The latest jump came from changing the **training regime and capacity together**:

- longer training budgets (`32`, then `64`, iterations on the local proxy)
- wider/deeper core (`192x6 -> 256x8 -> 320x10 -> 384x12 -> 512x16`)
- lr auto-scaling so the larger models do not reuse the `128x4` rates unchanged

After that, two more levers started to matter:

- relaxing the tying on the large model:
  - `u4`: `0.0861`
  - `u8`: `0.0661`
  - `u11`: `0.0665`
- increasing `SPECTRAL_MODES` again on the best large model:
  - `m32`: `0.0661`
  - `m48`: `0.0345`
  - `m64`: `0.0218`
  - `m80`: `0.0189`

So the current local-proxy winner is not just “bigger”. It is specifically:

- `MODEL_DIM=512`
- `NUM_LAYERS=16`
- `NUM_UNIQUE_LAYERS=8`
- `SPECTRAL_MODES=80`
- `BigramHash(4096)`
- `BIGRAM_HASH_LR=0.03`

The first explicit attention-head sweep on the `256x8 @ 32 iters` point did **not**
beat the inherited `4x2` GQA layout:

- `8x2`: `0.4040` exact roundtrip `val_bpb`
- `8x4`: `0.4118` exact roundtrip `val_bpb`

So the current direction remains:

- keep the winning family
- keep the default `NUM_HEADS=4`, `NUM_KV_HEADS=2`
- spend budget on width/depth, then relax tying, then raise `SPECTRAL_MODES`
- do not reopen attention layout unless the new winner stalls

## Transfer risk

The local numbers were obtained from a WSL + single-RTX-5070 workflow. A move to
datacenter hardware changes throughput and the amount of sweep budget available,
but it does not automatically improve `val_bpb` if the training regime is
otherwise identical.

What may change between local and H100 validation:

- effective runtime budget inside the challenge wallclock
- batch-size and throughput tradeoffs
- roundtrip/quantization behavior at the end of the run
- seed variance becoming more visible once multiple transfer runs are collected

What should not be claimed:

- that H100 hardware alone improves the score
- that a local win is automatically a leaderboard-grade win

What H100 is good for here:

- validating whether the widened long-run family transfers cleanly
- checking whether the huge local-proxy gains survive on a faithful setup
- then deciding whether the next budget should go into more iterations or another width/depth step

## Negative results already checked

These are intentionally documented so they do not get reopened casually:

- sliding-window eval at `seq_len=256`: worse locally and much slower
- `MATRIX_LR=0.03`: worse
- real-only spectral mixer: lower latency, worse quality

## Compute phases

The intended order is now:

1. transfer check of `shared2specmlp3m80bg4k_lr003_d512_l16_u8`
2. repeat the long-run result across seeds on a faithful setup
3. then decide whether the next H100 budget should go into more iterations or another mode/unique-layer sweep

The repo should stay challenge-native through this process. That means no new
ODS-specific narrative, no tokenizer detours, and no new mixer families unless
the current winning family clearly stalls.
