# Roadmap

## Immediate

1. validate `shared2specmlp3m24` on `1xH100`
2. carry `shared2` as the control run
3. check whether local gains transfer under the official CUDA path

## Next

1. test `BigramHash`
2. test mixed `int6/int8`
3. test `QAT`

## Submission path

- if the H100 result looks promising, use this public tree as the base for:
  - a compute-grant application
  - or a non-record public submission

## Non-goals for this repo

- exposing the full private ODS codebase
- publishing unfinished theoretical machinery
- mixing unrelated runtime or paper infrastructure into the public challenge repo
