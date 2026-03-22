# Official Local Smoke Matrix

| run_id | model_params | status | unique_layers | spectral_mixer | spectral_impl | spectral_modes | roundtrip_val_bpb | delta_roundtrip_bpb_vs_baseline | roundtrip_val_loss | final_val_bpb | submission_int8_zlib_bytes | submission_bytes_ratio_vs_baseline | final_eval_mode | eval_stride | peak_mem_mib | step_avg_ms |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| local_smoke_5070 | 592144 | complete |  |  |  |  | 3.41287002 | +0.0000 | 5.76248807 | 3.4126 | 991551 | 100.0% |  |  | 150 | 210.06 |
| local_smoke_5070_spec | 625424 | complete | 4/4 | True | complex | 16 | 3.40108824 | -0.0118 | 5.74259503 | 3.4006 | 1051141 | 106.0% |  |  | 164 | 220.13 |
| local_smoke_5070_shared2 | 361736 | complete | 2/4 |  |  |  | 3.43346314 | +0.0206 | 5.79725869 | 3.4335 | 564428 | 56.9% |  |  | 151 | 120.07 |
| local_smoke_5070_shared2_mlp3 | 427272 | complete | 2/4 | False | complex | 16 | 3.43121610 | +0.0183 | 5.79346466 | 3.4307 | 689877 | 69.6% |  |  | 161 | 117.97 |
| local_smoke_5070_shared2_spec | 378376 | complete | 2/4 | True | complex | 16 | 3.39746330 | -0.0154 | 5.73647446 | 3.3975 | 591421 | 59.6% |  |  | 170 | 254.39 |
| local_smoke_5070_shared2_spec_mlp3 | 443912 | complete | 2/4 | True | complex | 16 | 3.38737988 | -0.0255 | 5.71944903 | 3.3872 | 718910 | 72.5% |  |  | 143 | 246.63 |
| local_smoke_5070_shared2_spec_mlp3_slide | 443912 | complete | 2/4 | True | complex | 16 | 3.29717247 | -0.1157 | 5.56713618 | 3.2946 | 737297 | 74.4% | sliding_window | 64 | 143 | 225.00 |
| local_smoke_5070_shared2_spec_real | 370184 | complete | 2/4 | True | real | 16 | 3.40694240 | -0.0059 | 5.75247953 | 3.4069 | 584406 | 58.9% |  |  | 160 | 227.68 |
| local_smoke_5070_shared1 | 246532 | complete | 1/4 |  |  |  | 3.44021099 | +0.0273 | 5.80865215 | 3.4401 | 352420 | 35.5% |  |  | 150 | 117.74 |
| local_smoke_5070_shared1_spec | 254852 | complete | 1/4 | True | complex | 16 | 3.41713932 | +0.0043 | 5.76969661 | 3.4304 | 362206 | 36.5% |  |  | 130 | 321.62 |
| local_smoke_5070_shared2_spec_mlp3_lr003 | 443912 | complete | 2/4 | True | complex | 16 | 3.32255223 | -0.0903 | 5.60999027 | 3.3230 | 735926 | 74.2% | standard |  | 143 | 236.35 |
| local_smoke_5070_shared2_spec_mlp3_modes24 | 443912 | complete | 2/4 | True | complex | 24 | 3.27851056 | -0.1344 | 5.53562775 | 3.2774 | 737311 | 74.4% | standard |  | 173 | 256.62 |
