# Optional Bonus Completion Matrix

Branch: `codex-bonus-padding-mask`

This report answers the submission requirement: optional bonus items must be listed one by one, with completion status and evidence by result, log summary, or report reference.

Raw simulator logs and generated outputs under `sim_build/` are intentionally not committed because they are build artifacts ignored by `.gitignore`. The committed evidence is the tracked report `reports/bonus_results.md`, plus the test scripts and source files listed below.

## Status Summary

| # | Bonus item | Status | What is implemented in this branch | Evidence |
|---:|---|---|---|---|
| 1 | BF16/FP16 attention | Not completed | No BF16/FP16 datapath or floating-point exp/reciprocal hardware has been added. | No source changes claim this item. |
| 2 | Multi-head support | Not completed | The design remains single batch, single head. | Baseline/top tests still instantiate one attention task. |
| 3 | Longer sequence or configurable S | Completed for compile-time configurable S | Adds an independent top E2E smoke script for S=64 and S=128 using the same AXI-Lite/DMA flow and output checker. This does not claim a full S=512, D=64 run. | `reports/bonus_results.md`, `bash ./sim/run_bonus_sequence_smoke.sh`, S=64 PASS with FP32 MaxE 0.003906, S=128 PASS with FP32 MaxE 0.003906. |
| 4 | Padding mask | Completed | Adds `VALID_LEN` control and masks invalid tokens while preserving causal behavior. Invalid query rows are zeroed. | `reports/bonus_results.md`, padding smoke `S=16,D=8,VALID_LEN=5`, PASS, cycles 779, RD_BYTES 1152, WR_BYTES 256, FP32 MaxE 0.003906. |
| 5 | Other fixed-point formats | Completed for compile-time Q6.10 and Q4.12 modes | Adds checker/test support for `FRAC_W=10` and `FRAC_W=12`; top E2E smoke runs both modes through the existing AXI-Lite/DMA flow. This is not a runtime-selectable format register. | `reports/bonus_results.md`, Q6.10 PASS with MAE 0.000443 / MaxE 0.000977, Q4.12 PASS with MAE 0.000109 / MaxE 0.000244. |
| 6 | Dropout training mode | Not completed | No dropout path or seeded RNG has been added. | No source changes claim this item. |
| 7 | INT8/FP8 or lower precision exploration | Not completed | No block quantization, FP8, or INT8 scaling datapath has been added. | No source changes claim this item. |
| 8 | AXI4-Stream interface | Not completed | The design still uses AXI4-Lite control plus AXI master/DMA data movement. | Top-level interface remains AXI-Lite + AXI master. |
| 9 | DMA/task queue | Not completed | No chained descriptor queue or multi-task scheduler has been added. | No queue registers or queue tests exist. |
| 10 | Other optimization | Not claimed as a bonus item | Baseline performance optimizations exist on the baseline branch, but this bonus branch only claims padding mask and fixed-point-format bonus work. | Baseline evidence remains in prior reports/commits; not counted as a separate optional bonus here. |

## Evidence Index

| Evidence | Location |
|---|---|
| Bonus result summary | `reports/bonus_results.md` |
| Padding mask RTL control register | `rtl/axi/axi_lite_regs.sv`, register `0x54 VALID_LEN` |
| Padding mask top/core connection | `rtl/top/flash_attn_top.sv`, `rtl/core/flash_core.sv` |
| AXI-Lite register regression | `tb/sv/tb_axi_lite_regs_ctrl.sv` |
| Top E2E smoke including padding, Q6.10, Q4.12 | `sim/run_top_e2e_smoke.sh` |
| Bonus configurable S smoke | `sim/run_bonus_sequence_smoke.sh` |
| Configurable fixed-point checker | `model/check_top_e2e_output.py` |
| Parametric top E2E testbench | `tb/sv/tb_flash_attn_top_e2e_smoke.sv` |

## Commands Used For Current Evidence

```bash
./sim/run_top_e2e_smoke.sh
./sim/run_top_compile.sh
bash ./sim/run_bonus_sequence_smoke.sh
```

Both commands passed locally on 2026-05-20 before this report was committed.

## Commit Evidence

| Commit | Meaning |
|---|---|
| `e7aca46` | Adds padding mask valid-length bonus. |
| `1e96e5d` | Adds Q6.10/Q4.12 fixed-point format bonus smoke tests and result summary. |
| `c9c7fa5` | Fixes committed smoke metrics in the bonus result summary. |
| `92caef1` | Adds the item-by-item optional bonus evidence matrix. |

## Current Submission Claim

This bonus branch should claim:

- Bonus 4: Padding mask.
- Bonus 5: Other fixed-point formats, specifically compile-time Q6.10 and Q4.12 variants.
- Bonus 3: Compile-time configurable sequence length, evidenced by S=64 and S=128 top E2E smoke tests.

It should not claim Bonus 1, 2, 6, 7, 8, or 9 yet.
