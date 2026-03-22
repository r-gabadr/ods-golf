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

## Interpretation

The main local win is not just from sharing or just from spectral mixing. The
best current numbers come from the combination:

- shared blocks
- spectral low-mode mixing
- wider `MLP3`
- more spectral modes (`24`)

## Negative results already checked

These are intentionally documented so they do not get reopened casually:

- sliding-window eval at `seq_len=256`: worse locally and much slower
- `MATRIX_LR=0.03`: worse
- real-only spectral mixer: lower latency, worse quality
