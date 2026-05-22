# Bonus Simulation Results

Branch: `codex-bonus-integrated`

This file records tracked simulation evidence for the independent integrated bonus branch containing Bonus #2/#3/#4/#5/#6/#8/#9. Raw simulator outputs under `sim_build/` remain ignored by Git, so this summary is committed with the source and scripts.

For the item-by-item optional bonus checklist, see `reports/bonus_completion_matrix.md`.

## Implemented Bonus Items

- Bonus 2, multi-head support: `HEAD_COUNT` and `HEAD_STRIDE_BYTES` run multiple heads sequentially.
- Bonus 3, configurable sequence length: S_LEN is verified through independent top E2E smoke cases with S=64 and S=128.
- Bonus 4, padding mask: `VALID_LEN <= S_LEN` masks invalid K/V tokens and zeroes invalid output rows.
- Bonus 5, additional fixed-point formats: Q6.10 and Q4.12 smoke regressions reuse the same top-level AXI-Lite/DMA flow.
- Bonus 6, dropout training mode: deterministic post-softmax dropout with seeded mask and inverted scaling.
- Bonus 8, AXI4-Stream data interface: an additional stream wrapper exposes Q/KV input streams and an O output stream.
- Bonus 9, DMA/task queue: `TASK_COUNT` and `TASK_STRIDE_BYTES` allow one START command to execute multiple attention tasks back to back.

## Register Additions

- `0x54 VALID_LEN` is a read/write AXI-Lite register.
- Default value is `S_LEN`.
- The top-level testbench programs and verifies this register in the normal start/done flow.
- `0x58 TASK_COUNT` is a read/write AXI-Lite register, default `1`.
- `0x5C TASK_STRIDE_BYTES` is a read/write AXI-Lite register, default `S_LEN * D_MODEL * 2`.
- For `TASK_COUNT > 1`, Q/K/V/O base addresses are advanced by `TASK_STRIDE_BYTES` after each task, and STATUS.DONE is set only after the final task drains.
- `0x60 DROPOUT_CFG` is a read/write AXI-Lite register. bit0 enables dropout, and bits `[31:16]` hold the 16-bit keep/drop threshold.
- `0x64 DROPOUT_SEED` is a read/write AXI-Lite register. bits `[15:0]` seed the deterministic mask generator.
- `0x68 DROPOUT_SCALE` is a read/write AXI-Lite register. bits `[15:0]` hold the Q8.8 inverted dropout scale.
- `0x6C HEAD_COUNT` is a read/write AXI-Lite register, default `1`.
- `0x70 HEAD_STRIDE_BYTES` is a read/write AXI-Lite register, default `S_LEN * D_MODEL * 2`.

## Smoke Results

Integrated quick-regression command:

```bash
bash ./sim/run_bonus_all.sh
```

Summary from the local integrated run on 2026-05-22:

| Case | Result | Notes |
|---|---|---|
| Compile | PASS | `flash_attn_top` compiles. |
| Top E2E smoke | PASS | Includes AXI-Lite control, padding, Q6.10/Q4.12, and medium smoke cases. |
| Configurable sequence smoke | PASS | S=64 and S=128. |
| AXI4-Stream smoke | PASS | S=8,D=8 stream wrapper. |
| Task queue smoke | PASS | S=8,D=8,TASK_COUNT=2. |
| Multi-head smoke | PASS | H=4 and H=8 small bitexact checks. |
| Dropout smoke | PASS | Small bitexact and S=32,D=16 dropout checks. |

Command:

```bash
./sim/run_top_e2e_smoke.sh
```

Summary from the local run on 2026-05-20:

| Case | Shape | Config | Result | Cycles | RD_BYTES | WR_BYTES | FP32 MAE | FP32 MaxE |
|---|---:|---|---|---:|---:|---:|---:|---:|
| AXI-Lite control regression | register-only | START, SOFT_RESET, IRQ_EN, DONE W1C, VALID_LEN | PASS | n/a | n/a | n/a | n/a | n/a |
| Q8.8 small top E2E | S=8, D=8, BK=4, BQ=16 | VALID_LEN=8 | PASS | 432 | 384 | 128 | 0.001770 | 0.003906 |
| Padding mask top E2E | S=16, D=8, BK=4, BQ=4 | VALID_LEN=5 | PASS | 779 | 1152 | 256 | n/a | 0.003906 |
| Q6.10 fixed-format top E2E | S=16, D=8, BK=4, BQ=4 | FRAC_W=10, VALID_LEN=16 | PASS | 1340 | 1536 | 256 | 0.000443 | 0.000977 |
| Q4.12 fixed-format top E2E | S=16, D=8, BK=4, BQ=4 | FRAC_W=12, VALID_LEN=16 | PASS | 1340 | 1536 | 256 | 0.000109 | 0.000244 |
| Q8.8 medium top E2E | S=32, D=16, BK=8, BQ=8 | VALID_LEN=32 | PASS | 4684 | 6144 | 1024 | 0.001770 | 0.003906 |

The checker also verifies each output against the RTL fixed-point mirror. All listed smoke cases had fixed-point mirror `MaxE = 0`.

## Configurable Sequence Results

Command:

```bash
bash ./sim/run_bonus_sequence_smoke.sh
```

Summary from the local run on 2026-05-20:

| Case | Shape | Config | Result | Cycles | RD_BYTES | WR_BYTES | FP32 MAE | FP32 MaxE |
|---|---:|---|---|---:|---:|---:|---:|---:|
| Configurable S smoke | S=64, D=16, BK=8, BQ=16 | VALID_LEN=64 | PASS | 14960 | 12288 | 2048 | 0.001732 | 0.003906 |
| Configurable S smoke | S=128, D=16, BK=8, BQ=16 | VALID_LEN=128 | PASS | 53536 | 40960 | 4096 | 0.001623 | 0.003906 |

This supports the Bonus 3 claim as compile-time configurable S_LEN. It does not claim a full S=512, D=64 run.

## Acceptance-Scale Bonus Results

Command:

```bash
bash ./sim/run_bonus_acceptance.sh
```

Summary from the local run on 2026-05-20:

| Case | Shape | Config | Result | Cycles | RD_BYTES | WR_BYTES | FP32 MAE | FP32 MaxE |
|---|---:|---|---|---:|---:|---:|---:|---:|
| Full-size padding mask | S=256, D=64, BK=16, BQ=16 | VALID_LEN=128 | PASS | 155880 | 442368 | 32768 | 0.000785 | 0.003906 |
| Full-size padding corner | S=256, D=64, BK=16, BQ=16 | VALID_LEN=1 | PASS | 39555 | 98304 | 32768 | 0.000000 | 0.000000 |
| Full-size Q8.8 reference | S=256, D=64, BK=16, BQ=16 | FRAC_W=8 | PASS | 269040 | 589824 | 32768 | 0.001110 | 0.003906 |
| Full-size Q6.10 | S=256, D=64, BK=16, BQ=16 | FRAC_W=10 | PASS | 269040 | 589824 | 32768 | 0.000435 | 0.000977 |
| Full-size Q4.12 | S=256, D=64, BK=16, BQ=16 | FRAC_W=12 | PASS | 269040 | 589824 | 32768 | 0.000115 | 0.000244 |
| Longer sequence | S=512, D=16, BK=8, BQ=16 | VALID_LEN=512 | PASS | 780928 | 557056 | 16384 | 0.000654 | 0.003906 |

All acceptance-scale cases also matched the RTL fixed-point mirror with `MaxE = 0`.

The `S=512,D=16` case supports longer-sequence configurability, but it is not subject to the baseline `S=256,D=64 < 300k cycles` target. The full-size Q8.8/Q6.10/Q4.12 comparison uses the baseline attention shape and shows that extra fractional bits reduce FP32 output error without changing the observed cycle and byte counts.

## Task Queue Results

Command:

```bash
bash ./sim/run_bonus_task_queue_smoke.sh
bash ./sim/run_bonus_task_queue_fullsize.sh
```

Summary from the local runs on 2026-05-20 and 2026-05-21:

| Case | Shape | Config | Result | Cycles | RD_BYTES | WR_BYTES | FP32 MAE | FP32 MaxE |
|---|---:|---|---|---:|---:|---:|---:|---:|
| Two-task queued execution | S=8, D=8, BK=4, BQ=4 | TASK_COUNT=2, TASK_STRIDE_BYTES=128 | PASS | 887 | 1024 | 256 | n/a | n/a |
| Full-size random-vector queued execution | S=256, D=64, BK=16, BQ=16 | TASK_COUNT=2, TASK_STRIDE_BYTES=32768 | PASS | 538083 | 1179648 | 65536 | 0.000125 per task | 0.058594 per task |

This supports Bonus 9 as a lightweight chained-task mode. The testbench writes one START command and verifies that two output tensor regions are produced before DONE is observed. The full-size random-vector run splits the combined output into task 0 and task 1 tensors and checks both against the FP32 golden thresholds `MAE <= 0.03` and `MaxE <= 0.10`.

The full-size task-queue testbench allocates non-overlapping Q/K/V/O memory regions large enough for all queued tasks before applying each per-task stride. This prevents test memory aliasing between the second Q tensor and the first K tensor.

## Multi-Head Results

Command:

```bash
bash ./sim/run_bonus_multi_head_smoke.sh
```

Summary from the local run on 2026-05-22:

| Case | Shape | Result | Cycles | RD_BYTES | WR_BYTES |
|---|---:|---|---:|---:|---:|
| Sequential multi-head | S=8,D=8,BK=4,BQ=4,H=4 | PASS bitexact | 1775 | 2048 | 512 |
| Sequential multi-head | S=8,D=8,BK=4,BQ=4,H=8 | PASS bitexact | 3551 | 4096 | 1024 |

This supports Bonus 2 as a sequential multi-head mode. The implementation reuses the existing single-head `flash_core` and advances Q/K/V/O addresses by `HEAD_STRIDE_BYTES` for each head. It is intentionally not a parallel multi-head array, so cycles and bytes scale roughly linearly with `HEAD_COUNT`.

## AXI4-Stream Interface Results

Command:

```bash
bash ./sim/run_bonus_axis_stream_smoke.sh
bash ./sim/run_bonus_axis_stream_fullsize.sh
```

Summary from the local runs on 2026-05-20 and 2026-05-21:

| Case | Shape | Result | Wait cycles | FP32 MAE | FP32 MaxE |
|---|---:|---|---:|---:|---:|
| AXI4-Stream smoke | S=8, D=8, BK=4, BQ=4 | PASS | 563 | 0.001770 | 0.003906 |
| AXI4-Stream full random-vector check | S=256, D=64, BK=16, BQ=16 | PASS | 480721 | 0.000125 | 0.058594 |

The AXI4-Stream wrapper stores only the current Q row, current K/V tile, and current O row. The original AXI4-Lite + AXI master/DMA top remains unchanged.

## Dropout Training Mode Results

Command:

```bash
bash ./sim/run_bonus_dropout_smoke.sh
RUN_FULL=1 bash ./sim/run_bonus_dropout_smoke.sh
```

Configuration:

| Field | Value | Meaning |
|---|---:|---|
| `DROPOUT_THRESHOLD` | `16384` | Drop if `rand16 < threshold`, about 25%. |
| `DROPOUT_SEED` | `0x1234` | Reproducible deterministic mask seed. |
| `DROPOUT_SCALE_Q8_8` | `341` | Q8.8 approximation of `1 / (1 - 0.25)`. |

Summary from local runs on 2026-05-22:

| Case | Shape | Result | Cycles | RD_BYTES | WR_BYTES | Mask kept/dropped | RTL mirror MaxE | FP32 dropout MAE | FP32 dropout MaxE |
|---|---:|---|---:|---:|---:|---|---:|---:|---:|
| Dropout small bitexact | S=8,D=8,BK=4,BQ=4 | PASS | 443 | 512 | 128 | 30 / 6 | 0.000000 | 0.002625 | 0.007812 |
| Dropout medium | S=32,D=16,BK=8,BQ=8 | PASS | 4685 | 6144 | 1024 | 396 / 132 | 0.000000 | 0.001793 | 0.003906 |
| Dropout full random-vector | S=256,D=64,BK=16,BQ=16 | PASS | 269041 | 589824 | 32768 | 24672 / 8224 | 0.000000 | 0.001412 | 0.042969 |

Dropout is applied after the online softmax weight is produced and before the V accumulator update. The online softmax denominator is not renormalized, matching standard inverted-dropout training semantics. The mask is deterministic for verification: it is generated from `(query_index, key_index, seed)` and therefore reproducible across RTL and Python.

## Baseline Reference

The current optimized baseline branch previously produced this full vector-backed FP32 comparison:

| Case | Shape | Result | FP32 MAE | FP32 MaxE |
|---|---:|---|---:|---:|
| Q8.8 vector-backed top E2E | S=256, D=64, BK=16, BQ=16 | PASS by checker | 0.000125 | 0.058594 |

This is below the project requirement of `mean_abs_error <= 0.03` and `max_abs_error <= 0.10`.

The output checker now accepts `--max-mae 0.03 --max-maxe 0.10` and exits with failure if the FP32 comparison exceeds the project thresholds. The top-level and bonus simulation scripts pass these limits into the checker, so future regressions are treated as test failures instead of manual log inspection.

## Notes

- No full score or probability matrix is stored by these bonus tests.
- Padding mask is implemented as a pre-skip on invalid keys plus zero output rows for invalid queries.
- Q6.10 and Q4.12 are currently bonus verification modes driven by parametrized testbench/checker paths. They do not change the preserved Q8.8 baseline behavior.
- Dropout mode is disabled by default, so the baseline and other bonus tests preserve their existing numerical behavior unless the new dropout registers are programmed.
