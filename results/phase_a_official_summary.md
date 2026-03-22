# Phase A Official Summary

Solo las corridas `complete` entran en las medias.

| variant | runs_total | runs_complete | model_params | unique_layers | spectral_mixer | spectral_impl | mean_roundtrip_val_bpb | min_roundtrip_val_bpb | max_roundtrip_val_bpb | mean_step_val_bpb | mean_step_avg_ms | mean_submission_bytes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| baseline | 1 | 1 | 592144 | 4/4 | False |  | 3.3188 | 3.3188 | 3.3188 | 3.3187 | 247.63 | 1008197 |
| shared2 | 1 | 1 | 361736 | 2/4 | False |  | 3.3316 | 3.3316 | 3.3316 | 3.3314 | 124.43 | 580273 |
| shared2spec | 3 | 3 | 378376 | 2/4 | True | complex | 3.3074 | 3.3049 | 3.3111 | 3.3068 | 288.49 | 607624 |
| shared2specmlp3 | 2 | 2 | 443912 | 2/4 | True | complex | 3.2953 | 3.2950 | 3.2956 | 3.2947 | 241.45 | 732391 |
| shared2specmlp3m24 | 3 | 3 | 443912 | 2/4 | True | complex | 3.2783 | 3.2781 | 3.2787 | 3.2773 | 267.16 | 737549 |
| shared2specreal | 2 | 2 | 370184 | 2/4 | True | real | 3.3364 | 3.3364 | 3.3364 | 3.3365 | 196.48 | 599013 |
