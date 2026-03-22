# Current Best Local Candidate

- variant: `shared2specmlp3m24`
- local phase-A roundtrip `val_bpb`: `3.2783` mean over `3/3`
- mean artifact size: `737,549` bytes

## Short reading

The local win appears to come from the combination of:

- sharing depth with `NUM_UNIQUE_LAYERS=2`
- enabling the spectral mixer
- increasing `MLP_MULT` to `3`
- increasing low spectral modes to `24`

## Caveats

- these are local results on the small public replication path
- they are not yet a leaderboard-grade claim
- transfer to `1xH100` still needs validation

