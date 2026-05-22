# FlashAttention IP Integrated Bonus Version

Branch: `codex-bonus-integrated`

This is the independent bonus version built on top of the optimized baseline. The required baseline branch remains separate for baseline scoring; this branch collects the optional bonus features into one verifiable project version.

## Claimed Bonus Items

| # | Item | Implementation |
|---:|---|---|
| 2 | Multi-head support | Sequential head execution with `HEAD_COUNT` and `HEAD_STRIDE_BYTES`. |
| 3 | Longer/configurable sequence | Parametric `S_LEN` tests, including S=64, S=128, and S=512 evidence. |
| 4 | Padding mask | `VALID_LEN` register masks invalid keys and zeroes invalid query rows. |
| 5 | Other fixed-point formats | Compile-time Q6.10 and Q4.12 test/checker variants. |
| 6 | Dropout | Deterministic post-softmax dropout with seed, threshold, and inverted scale registers. |
| 8 | AXI4-Stream interface | Additional stream wrapper `flash_attn_axis_top`; DMA top remains available. |
| 9 | DMA/task queue | `TASK_COUNT` and `TASK_STRIDE_BYTES` run multiple attention tasks from one START. |

## Key Files

| File | Purpose |
|---|---|
| `rtl/top/flash_attn_top.sv` | AXI4-Lite + AXI master/DMA top with bonus registers. |
| `rtl/top/flash_attn_axis_top.sv` | AXI4-Stream wrapper for Bonus #8. |
| `rtl/core/flash_core.sv` | Shared FlashAttention-style tiled online-softmax compute core. |
| `model/check_top_e2e_output.py` | RTL mirror and FP32 golden checker, including dropout mode. |
| `reports/bonus_results.md` | Committed simulation evidence summary. |
| `reports/bonus_completion_matrix.md` | Item-by-item bonus claim matrix. |

## Verification

Quick integrated regression:

```bash
bash ./sim/run_bonus_all.sh
```

Full-size bonus evidence can be rerun through the integrated wrapper or explicitly:

```bash
RUN_FULL=1 bash ./sim/run_bonus_all.sh
bash ./sim/run_bonus_acceptance.sh
bash ./sim/run_bonus_axis_stream_fullsize.sh
bash ./sim/run_bonus_task_queue_fullsize.sh
RUN_FULL=1 bash ./sim/run_bonus_dropout_smoke.sh
```

The full-size tests are much slower under Icarus/VVP, so the quick integrated script keeps them behind `RUN_FULL=1`.

## Current Evidence Summary

| Feature | Full-size evidence |
|---|---|
| Multi-head | H=4 and H=8 small bitexact smoke PASS; full-size H=4 not rerun yet because it is a slow sequential-head simulation. |
| Baseline-shaped Q8.8 reference | S=256,D=64 PASS, FP32 MaxE 0.003906 in bonus acceptance script. |
| Padding mask | S=256,D=64,VALID_LEN=128 PASS, FP32 MaxE 0.003906. |
| Q6.10/Q4.12 | S=256,D=64 PASS, FP32 MaxE 0.000977 / 0.000244. |
| Dropout | S=256,D=64 random-vector PASS, FP32 dropout MaxE 0.042969. |
| AXI4-Stream | S=256,D=64 random-vector PASS, FP32 MaxE 0.058594. |
| Task queue | S=256,D=64,TASK_COUNT=2 random-vector PASS, FP32 MaxE 0.058594 per task. |

See `reports/bonus_results.md` for cycles, RD_BYTES, WR_BYTES, and command details.
