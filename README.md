# FlashAttention IP Branch: Bonus #8 AXI4-Stream Extension

Branch: `codex-bonus-axi-stream`

This branch extends `codex-bonus-3-4-5-9-stable` with Bonus #8, an AXI4-Stream data interface. It is the recommended branch when you want one integrated bonus version containing:

- Bonus #3: configurable / longer sequence evidence.
- Bonus #4: padding mask through `VALID_LEN`.
- Bonus #5: Q6.10 and Q4.12 fixed-point variants.
- Bonus #8: AXI4-Stream wrapper.
- Bonus #9: lightweight DMA/task queue mode.

The required AXI4-Lite + AXI master/DMA top remains available as `flash_attn_top`. The stream wrapper is additional and does not replace the baseline DMA path.

## Branch Relationship

| Need | Branch |
|---|---|
| Required baseline evaluation | `main` or `codex-bq16-performance-baseline` |
| Bonus #3/#4/#5/#9 only | `codex-bonus-3-4-5-9-stable` |
| Bonus #3/#4/#5/#8/#9 integrated version | `codex-bonus-axi-stream` |
| Earlier bonus checkpoint | `codex-bonus-padding-mask` |
| Early top-level debug history | `codex-top-e2e-integration-fixes` |

## Added AXI4-Stream Files

| File | Purpose |
|---|---|
| `rtl/top/flash_attn_axis_top.sv` | AXI4-Stream wrapper around `flash_core`. |
| `tb/sv/tb_flash_attn_axis_top_smoke.sv` | Stream-interface smoke testbench. |
| `sim/run_bonus_axis_stream_smoke.sh` | Compile, simulate, and check the stream wrapper output. |
| `sim/run_bonus_axis_stream_fullsize.sh` | Full-size random-vector stream wrapper check. |
| `README_bonus_axi_stream.md` | Detailed AXI4-Stream interface and verification note. |

## Verification Commands

Quick baseline-plus-bonus sanity:

```bash
./sim/run_top_e2e_smoke.sh
bash ./sim/run_bonus_axis_stream_smoke.sh
bash ./sim/run_bonus_axis_stream_fullsize.sh
```

Stable bonus evidence:

```bash
bash ./sim/run_bonus_sequence_smoke.sh
bash ./sim/run_bonus_acceptance.sh
bash ./sim/run_bonus_task_queue_smoke.sh
bash ./sim/run_bonus_task_queue_fullsize.sh
```

The Python checker now supports threshold gates:

```bash
--max-mae 0.03 --max-maxe 0.10
```

These limits match the project requirement and make simulations fail if the FP32 comparison exceeds the accepted error range.

## Known Evidence

| Case | Shape | Result | FP32 MAE | FP32 MaxE |
|---|---:|---|---:|---:|
| AXI4-Stream smoke | `S=8,D=8,BK=4,BQ=4` | PASS | 0.001770 | 0.003906 |
| AXI4-Stream full random-vector check | `S=256,D=64,BK=16,BQ=16` | PASS | 0.000125 | 0.058594 |
| DMA task queue full random-vector check | `S=256,D=64,BK=16,BQ=16,TASK_COUNT=2` | PASS | 0.000125 per task | 0.058594 per task |

The full random-vector result is below the required thresholds `mean_abs_error <= 0.03` and `max_abs_error <= 0.10`.

## What This Branch Should Not Claim

- It does not implement BF16/FP16.
- It does not implement multi-head attention.
- It does not implement dropout.
- It does not replace the baseline PPA branch.

For backend/PPA, run the required baseline separately from `main` or `codex-bq16-performance-baseline`. This branch can optionally be synthesized as an integrated bonus configuration if time permits.
