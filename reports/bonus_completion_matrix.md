# Optional Bonus Completion Matrix

Branch: `codex-bonus-integrated`

This report answers the submission requirement: optional bonus items must be listed one by one, with completion status and evidence by result, log summary, or report reference.

Raw simulator logs and generated outputs under `sim_build/` are intentionally not committed because they are build artifacts ignored by `.gitignore`. The committed evidence is the tracked report `reports/bonus_results.md`, plus the test scripts and source files listed below.

## Status Summary

| # | Bonus item | Status | What is implemented in this branch | Evidence |
|---:|---|---|---|---|
| 1 | BF16/FP16 attention | Not completed | No BF16/FP16 datapath or floating-point exp/reciprocal hardware has been added. | No source changes claim this item. |
| 2 | Multi-head support | Completed as sequential H=4/H=8 mode | Adds `HEAD_COUNT` and `HEAD_STRIDE_BYTES` AXI-Lite registers. The top-level runner executes heads sequentially by advancing Q/K/V/O base addresses by `HEAD_STRIDE_BYTES` while reusing the existing single-head core. | `reports/bonus_results.md`, `bash ./sim/run_bonus_multi_head_smoke.sh`, H=4 PASS cycles 1775 RD_BYTES 2048 WR_BYTES 512; H=8 PASS cycles 3551 RD_BYTES 4096 WR_BYTES 1024. |
| 3 | Longer sequence or configurable S | Completed for compile-time configurable S | Adds independent top E2E smoke and acceptance scripts. Evidence includes S=64, S=128, and S=512 variants using the same AXI-Lite/DMA flow and output checker. This does not claim a full S=512, D=64 run. | `reports/bonus_results.md`, `bash ./sim/run_bonus_acceptance.sh`, S=512,D=16 PASS, cycles 780928, RD_BYTES 557056, WR_BYTES 16384, FP32 MaxE 0.003906. |
| 4 | Padding mask | Completed | Adds `VALID_LEN` control and masks invalid tokens while preserving causal behavior. Invalid query rows are zeroed. | `reports/bonus_results.md`, full-size S=256,D=64 padding cases: VALID_LEN=128 PASS, cycles 155880, FP32 MaxE 0.003906; VALID_LEN=1 PASS, cycles 39555, FP32 MaxE 0.000000. |
| 5 | Other fixed-point formats | Completed for compile-time Q6.10 and Q4.12 modes | Adds checker/test support for `FRAC_W=10` and `FRAC_W=12`; top E2E acceptance runs Q8.8, Q6.10, and Q4.12 on the same S=256,D=64 shape. This is not a runtime-selectable format register. | `reports/bonus_results.md`, full-size Q8.8 MaxE 0.003906, Q6.10 MaxE 0.000977, Q4.12 MaxE 0.000244; all cycles 269040. |
| 6 | Dropout training mode | Completed as deterministic training dropout | Adds post-softmax dropout before the V accumulator, with AXI-Lite registers for enable, threshold, seed, and inverted scale. The mask is reproducible from `(query_index, key_index, seed)`. | `reports/bonus_results.md`, `bash ./sim/run_bonus_dropout_smoke.sh`, small bitexact PASS with mask kept/dropped 30/6; `RUN_FULL=1 bash ./sim/run_bonus_dropout_smoke.sh`, S=256,D=64 random-vector PASS, cycles 269041, FP32 dropout MaxE 0.042969. |
| 7 | INT8/FP8 or lower precision exploration | Not completed | No block quantization, FP8, or INT8 scaling datapath has been added. | No source changes claim this item. |
| 8 | AXI4-Stream interface | Completed as an additional stream wrapper | Adds `flash_attn_axis_top`, a separate AXI4-Stream wrapper around `flash_core`. Q rows and K/V tiles are accepted by streams, and O rows are emitted by stream. The original AXI4-Lite + AXI master/DMA top remains available. | `reports/bonus_results.md`, `bash ./sim/run_bonus_axis_stream_smoke.sh`, S=8,D=8 PASS, FP32 MaxE 0.003906; `bash ./sim/run_bonus_axis_stream_fullsize.sh`, S=256,D=64 random-vector PASS, wait_cycles 480721, FP32 MaxE 0.058594. |
| 9 | DMA/task queue | Completed as a lightweight chained-task mode | Adds `TASK_COUNT` and `TASK_STRIDE_BYTES` registers. One START launches multiple back-to-back attention tasks; Q/K/V/O bases advance by the configured task stride, and DONE is reported after the last task drains. | `reports/bonus_results.md`, `bash ./sim/run_bonus_task_queue_smoke.sh`, TASK_COUNT=2 PASS, cycles 887, RD_BYTES 1024, WR_BYTES 256; `bash ./sim/run_bonus_task_queue_fullsize.sh`, S=256,D=64,TASK_COUNT=2 random-vector PASS, cycles 538083, RD_BYTES 1179648, WR_BYTES 65536, FP32 MaxE 0.058594 per task. |
| 10 | Other optimization | Not claimed as a bonus item | Baseline performance optimizations exist on the baseline branch, but this integrated bonus branch claims Bonus #3, #4, #5, #6, #8, and #9. | Baseline evidence remains in prior reports/commits; not counted as a separate optional bonus here. |

## Evidence Index

| Evidence | Location |
|---|---|
| Bonus result summary | `reports/bonus_results.md` |
| Padding mask RTL control register | `rtl/axi/axi_lite_regs.sv`, register `0x54 VALID_LEN` |
| Padding mask top/core connection | `rtl/top/flash_attn_top.sv`, `rtl/core/flash_core.sv` |
| AXI-Lite register regression | `tb/sv/tb_axi_lite_regs_ctrl.sv` |
| Top E2E smoke including padding, Q6.10, Q4.12 | `sim/run_top_e2e_smoke.sh` |
| Bonus configurable S smoke | `sim/run_bonus_sequence_smoke.sh` |
| Bonus acceptance-scale checks | `sim/run_bonus_acceptance.sh` |
| Bonus AXI4-Stream smoke | `sim/run_bonus_axis_stream_smoke.sh` |
| Bonus full-size random AXI4-Stream | `sim/run_bonus_axis_stream_fullsize.sh` |
| Bonus task queue smoke | `sim/run_bonus_task_queue_smoke.sh` |
| Bonus full-size random task queue | `sim/run_bonus_task_queue_fullsize.sh` |
| Bonus multi-head smoke | `sim/run_bonus_multi_head_smoke.sh` |
| Bonus dropout smoke and full random-vector check | `sim/run_bonus_dropout_smoke.sh` |
| Configurable fixed-point checker | `model/check_top_e2e_output.py` |
| Parametric top E2E testbench | `tb/sv/tb_flash_attn_top_e2e_smoke.sv` |

## Commands Used For Current Evidence

```bash
bash ./sim/run_bonus_all.sh
./sim/run_top_e2e_smoke.sh
./sim/run_top_compile.sh
bash ./sim/run_bonus_sequence_smoke.sh
bash ./sim/run_bonus_acceptance.sh
bash ./sim/run_bonus_axis_stream_smoke.sh
bash ./sim/run_bonus_axis_stream_fullsize.sh
bash ./sim/run_bonus_task_queue_smoke.sh
bash ./sim/run_bonus_task_queue_fullsize.sh
bash ./sim/run_bonus_multi_head_smoke.sh
bash ./sim/run_bonus_dropout_smoke.sh
RUN_FULL=1 bash ./sim/run_bonus_dropout_smoke.sh
```

The integrated quick command `bash ./sim/run_bonus_all.sh` passed locally on this integrated branch on 2026-05-22. The slower full-size commands listed above passed locally across the source bonus branches on 2026-05-20, 2026-05-21, and 2026-05-22 before the integrated report was assembled.

## Backend/PPA Strategy

Baseline should be synthesized and reported separately because it is the required scoring configuration. The bonus branch should be treated as one independent integrated bonus version, not as nine separate backend projects.

Recommended backend reporting:

| Backend run | Required? | Purpose |
|---|---|---|
| Baseline S=256,D=64,Q8.8 | Required | Main Genus frequency, area, cycles, RD_BYTES, and WR_BYTES evidence. |
| Bonus integrated S=256,D=64,Q8.8 with padding/task-queue features enabled if present | Strongly recommended | Shows the bonus RTL additions do not break area/timing. |
| Bonus S=512 representative config | Optional | Useful if time permits, to quantify longer-sequence area impact. |

Q6.10 and Q4.12 are compile-time fixed-point variants. They need separate simulation/error evidence, but they do not require nine independent full backend flows unless the final implementation creates materially different RTL for each mode.

## Commit Evidence

| Commit | Meaning |
|---|---|
| `e7aca46` | Adds padding mask valid-length bonus. |
| `1e96e5d` | Adds Q6.10/Q4.12 fixed-point format bonus smoke tests and result summary. |
| `c9c7fa5` | Fixes committed smoke metrics in the bonus result summary. |
| `92caef1` | Adds the item-by-item optional bonus evidence matrix. |
| `0e06225` | Adds the AXI4-Stream wrapper bonus. |
| `25d7a58` | Adds full-size random AXI4-Stream and task-queue evidence. |
| `1337513` | Adds dropout bonus implementation and verification evidence. |

## Current Submission Claim

This bonus branch should claim:

- Bonus 4: Padding mask.
- Bonus 5: Other fixed-point formats, specifically compile-time Q6.10 and Q4.12 variants.
- Bonus 3: Compile-time configurable sequence length, evidenced by S=64 and S=128 top E2E smoke tests.
- Bonus 2: Sequential multi-head support, evidenced by H=4 and H=8 bitexact smoke tests.
- Bonus 6: Dropout training mode, evidenced by deterministic seeded-mask smoke and full-size random-vector checks.
- Bonus 8: AXI4-Stream data interface, evidenced by stream-wrapper smoke and full-size random-vector tests.
- Bonus 9: Lightweight DMA/task queue, evidenced by small and full-size two-task queued top E2E tests.

It should not claim Bonus 1 or 7 yet.
