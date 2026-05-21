# FlashAttention IP Bonus Branch: #3, #4, #5, #9

Branch: `codex-bonus-3-4-5-9-stable`

This is the preferred stable bonus branch for Bonus #3, #4, #5, and #9. It supersedes the earlier checkpoint branch `codex-bonus-padding-mask` and remains separate from the required baseline branch.

This branch is an independent bonus version based on the optimized baseline branch. It preserves the baseline AXI4-Lite + AXI master/DMA execution path while adding four optional bonus features:

- Bonus #3: compile-time configurable / longer sequence length evidence.
- Bonus #4: padding mask through `VALID_LEN`.
- Bonus #5: additional fixed-point formats Q6.10 and Q4.12.
- Bonus #9: lightweight chained DMA/task queue mode.

The preserved baseline branch remains separate and should still be used for the required baseline evaluation.

## Branch Relationship

| Need | Branch |
|---|---|
| Required baseline evaluation | `main` or `codex-bq16-performance-baseline` |
| Bonus #3/#4/#5/#9 stable evaluation | `codex-bonus-3-4-5-9-stable` |
| Bonus #8 AXI4-Stream extension | `codex-bonus-axi-stream` |
| Earlier bonus checkpoint | `codex-bonus-padding-mask` |

Do not evaluate this branch as Bonus #8; use `codex-bonus-axi-stream` for the AXI4-Stream wrapper.

## Implemented Bonus Features

### Bonus #3: Configurable Sequence Length

The RTL is parameterized by `S_LEN`, and this branch includes top-level E2E tests for multiple sequence lengths.

Evidence:

| Case | Result | Notes |
|---|---|---|
| `S=64,D=16` | PASS | Fast configurable-S smoke. |
| `S=128,D=16` | PASS | Fast configurable-S smoke. |
| `S=512,D=16` | PASS | Longer-sequence acceptance evidence. |

The `S=512,D=16` run supports longer-sequence configurability. It does not claim full `S=512,D=64` PPA.

### Bonus #4: Padding Mask

This branch adds `VALID_LEN`, allowing effective sequence length `L <= S`. Keys with index `j >= VALID_LEN` are skipped, and output rows with query index `i >= VALID_LEN` are zeroed.

New register:

| Address | Name | Access | Meaning |
|---:|---|---|---|
| `0x54` | `VALID_LEN` | R/W | Effective token length, default `S_LEN`. |

Acceptance evidence:

| Case | Result | Cycles | FP32 MaxE |
|---|---|---:|---:|
| `S=256,D=64,VALID_LEN=128` | PASS | 155880 | 0.003906 |
| `S=256,D=64,VALID_LEN=1` | PASS | 39555 | 0.000000 |

### Bonus #5: Additional Fixed-Point Formats

The testbench and checker support compile-time `FRAC_W` variants in addition to baseline Q8.8.

Acceptance evidence, same full-size shape:

| Format | Shape | Result | Cycles | FP32 MAE | FP32 MaxE |
|---|---|---|---:|---:|---:|
| Q8.8 | `S=256,D=64` | PASS | 269040 | 0.001110 | 0.003906 |
| Q6.10 | `S=256,D=64` | PASS | 269040 | 0.000435 | 0.000977 |
| Q4.12 | `S=256,D=64` | PASS | 269040 | 0.000115 | 0.000244 |

Q6.10 and Q4.12 are compile-time variants, not runtime-selectable formats.

### Bonus #9: Lightweight DMA/Task Queue

This branch adds a small chained-task mode. The host writes one `START`, and the top module runs `TASK_COUNT` attention tasks back to back. Q/K/V/O base addresses advance by `TASK_STRIDE_BYTES` between tasks. `STATUS.DONE` is raised only after the final task drains.

New registers:

| Address | Name | Access | Meaning |
|---:|---|---|---|
| `0x58` | `TASK_COUNT` | R/W | Number of queued attention tasks, default `1`. |
| `0x5C` | `TASK_STRIDE_BYTES` | R/W | Address stride between task tensors, default `S_LEN * D_MODEL * 2`. |

Smoke evidence:

| Case | Result | Cycles | RD_BYTES | WR_BYTES | FP32 MAE | FP32 MaxE |
|---|---|---:|---:|---:|---:|---:|
| `S=8,D=8,TASK_COUNT=2` | PASS | 887 | 1024 | 256 | n/a | n/a |
| `S=256,D=64,TASK_COUNT=2`, random vectors | PASS | 538083 | 1179648 | 65536 | 0.000125 | 0.058594 |

## Verification Commands

Quick regression:

```bash
./sim/run_top_compile.sh
./sim/run_top_e2e_smoke.sh
```

Bonus-specific checks:

```bash
bash ./sim/run_bonus_sequence_smoke.sh
bash ./sim/run_bonus_acceptance.sh
bash ./sim/run_bonus_task_queue_smoke.sh
bash ./sim/run_bonus_task_queue_fullsize.sh
```

The committed reports contain summarized evidence:

- `reports/bonus_results.md`
- `reports/bonus_completion_matrix.md`

Raw simulator artifacts under `sim_build/` are intentionally ignored by Git.

## Backend/PPA Recommendation

Do not run nine separate backend flows for nine optional items. The recommended evaluation structure is:

| Run | Purpose |
|---|---|
| Baseline PPA | Required main scoring configuration: `S=256,D=64,Q8.8`. |
| Bonus integrated PPA | One synthesis run for this integrated bonus branch at `S=256,D=64,Q8.8`, with bonus RTL present. |
| Optional long-S PPA | Optional representative `S=512` synthesis if time permits. |

The baseline branch should remain independently reproducible. This bonus branch should be evaluated as a separate bonus version.

## Current Claim

This branch should claim completion of Bonus #3, #4, #5, and #9.

It should not claim Bonus #1, #2, #6, #7, or #8.
