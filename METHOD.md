# Method

## Core idea

The method is a compact transformer variant with two main structural changes:

1. block sharing across depth
2. a cheap AFNO-style spectral mixer over sequence tokens

## Shared blocks

Instead of using a fully distinct block at every depth, a small number of
physical blocks are reused across the network. This keeps the artifact tiny
while preserving useful compute at run time.

Current naming convention:

- `shared2` = two physical blocks reused across four logical layers

## Spectral mixer

The spectral path is not a full heavyweight AFNO implementation. It is a
minimal low-mode sequence mixer:

1. apply `rfft` over the sequence dimension
2. keep only the lowest modes
3. mix channels in groups
4. apply `softshrink`
5. project back with `irfft`

This gives a cheap global mixing path that complements attention.

## Best local variant

Current best replicated local variant:

- `shared2specmlp3m24`

Meaning:

- `shared2`: two shared blocks
- `spec`: spectral mixer enabled
- `mlp3`: MLP expansion = `3x`
- `m24`: 24 low spectral modes

## What is intentionally not in this repo

- the larger ODS runtime
- frontends, games, texture viewers
- papers and theory notes beyond what is needed to explain the compact model
- unrelated private experiments
