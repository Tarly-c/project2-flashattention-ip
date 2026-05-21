# FlashAttention IP Branch: Optimized Baseline

Branch: `codex-bq16-performance-baseline`

This branch is the optimized baseline version for the required Project 2 evaluation. It has also been merged into `main`.

Use this branch for the required baseline claims before doing any bonus work.

## Baseline Scope

| Requirement Area | Status |
|---|---|
| Algorithm | FlashAttention-style SDPA with online softmax |
| Shape | Single batch, single head, `S=256`, `D=64` |
| Data format | Q/K/V/O are signed Q8.8, 16-bit |
| Core storage rule | No full score matrix or probability matrix |
| Tiling | K/V tile processing with `BK=16` |
| Control interface | AXI4-Lite START / STATUS / config registers |
| Data interface | AXI master read/write through DMA |
| Causal mask | Supported and verified |
| Performance target | Baseline smoke is configured with `MAX_CYCLES=300000` |

## Main Implementation Points

- `flash_core` is AXI-agnostic and talks to DMA through Q row, K/V tile, and O row handshakes.
- Q-block reuse uses `BQ=16` to reduce repeated K/V tile traffic.
- `dot_product_engine` has a tree mode for the optimized path.
- Causal future keys are skipped before dot-product work when enabled.
- Output normalization is sequential per row to avoid instantiating many parallel dividers.
- `CYCLES`, `RD_BYTES`, and `WR_BYTES` are exposed through AXI-Lite readable counters.

## Verification Evidence

Useful commands:

```bash
./sim/run_top_compile.sh
./sim/run_top_e2e_smoke.sh
RUN_VECTORS=1 ./sim/run_top_e2e_smoke.sh
RUN_FULL=1 ./sim/run_top_e2e_smoke.sh
```

Known local full-vector evidence from this baseline line:

| Case | Shape | Result | FP32 MAE | FP32 MaxE |
|---|---:|---|---:|---:|
| Random-vector top E2E | `S=256,D=64,BK=16,BQ=16` | PASS | 0.000125 | 0.058594 |

The project thresholds are `mean_abs_error <= 0.03` and `max_abs_error <= 0.10`, so this result is within the required accuracy range.

The deterministic full-size Q8.8 smoke path has also been used as the baseline performance reference:

| Case | Shape | Cycles | RD_BYTES | WR_BYTES |
|---|---:|---:|---:|---:|
| Full-size Q8.8 top E2E | `S=256,D=64,BK=16,BQ=16` | 269040 | 589824 | 32768 |

## What This Branch Should Not Claim

- No optional bonus item should be evaluated from this branch.
- Do not mix BF16/FP16, multi-head, dropout, AXI4-Stream, or other bonus changes into this branch.
- Backend/PPA for the required score should be run from this branch or from `main` after verifying it matches this branch.

## Recommended Branch Map

| Need | Branch |
|---|---|
| Required baseline evaluation | `main` or `codex-bq16-performance-baseline` |
| Bonus #3/#4/#5/#9 stable version | `codex-bonus-3-4-5-9-stable` |
| Bonus #8 AXI4-Stream version | `codex-bonus-axi-stream` |
| Early integration debug history | `codex-top-e2e-integration-fixes` |
