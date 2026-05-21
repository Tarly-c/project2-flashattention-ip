#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BUILD="$ROOT/sim_build"
TB_INCLUDE="$ROOT/tb/sv"
mkdir -p "$BUILD"

S_LEN=256
D_MODEL=64
BK=16
BQ=16
TASK_COUNT=2
TASK_STRIDE_BYTES=$((S_LEN * D_MODEL * 2))
NUM_ELEMS=$((S_LEN * D_MODEL))

SOURCES=(
    "$ROOT/rtl/include/flash_attn_pkg.sv"
    "$ROOT/rtl/axi/axi_lite_regs.sv"
    "$ROOT/rtl/axi/axi_master_read.sv"
    "$ROOT/rtl/axi/axi_master_write.sv"
    "$ROOT/rtl/axi/dma_controller.sv"
    "$ROOT/rtl/core/tile_scheduler.sv"
    "$ROOT/rtl/mem/row_buffer.sv"
    "$ROOT/rtl/mem/tile_buffer.sv"
    "$ROOT/rtl/core/dot_product_engine.sv"
    "$ROOT/rtl/core/causal_mask_unit.sv"
    "$ROOT/rtl/core/online_softmax_engine.sv"
    "$ROOT/rtl/core/value_accumulator.sv"
    "$ROOT/rtl/core/quantize_saturate.sv"
    "$ROOT/rtl/core/normalizer.sv"
    "$ROOT/rtl/core/flash_core.sv"
    "$ROOT/rtl/top/flash_attn_top.sv"
    "$ROOT/tb/sv/tb_flash_attn_top_e2e_smoke.sv"
)

OUT="$BUILD/tb_flash_attn_top_e2e_task_queue_fullsize.vvp"
HEX="$BUILD/tb_flash_attn_top_e2e_task_queue_fullsize_o.hex"
TASK0_HEX="$BUILD/tb_flash_attn_top_e2e_task_queue_fullsize_task0_o.hex"
TASK1_HEX="$BUILD/tb_flash_attn_top_e2e_task_queue_fullsize_task1_o.hex"
LOG="${OUT%.vvp}.log"

iverilog -g2012 -Wall \
    -I "$TB_INCLUDE" \
    -s tb_flash_attn_top_e2e_smoke \
    -P tb_flash_attn_top_e2e_smoke.S_LEN="$S_LEN" \
    -P tb_flash_attn_top_e2e_smoke.D_MODEL="$D_MODEL" \
    -P tb_flash_attn_top_e2e_smoke.BK="$BK" \
    -P tb_flash_attn_top_e2e_smoke.BQ="$BQ" \
    -P tb_flash_attn_top_e2e_smoke.SOFTMAX_FRAC=16 \
    -P tb_flash_attn_top_e2e_smoke.SCALE_Q8_8=32 \
    -P tb_flash_attn_top_e2e_smoke.TASK_COUNT="$TASK_COUNT" \
    -P tb_flash_attn_top_e2e_smoke.TASK_STRIDE_BYTES="$TASK_STRIDE_BYTES" \
    -P tb_flash_attn_top_e2e_smoke.CHECK_BITEXACT=0 \
    -P tb_flash_attn_top_e2e_smoke.TIMEOUT_CYCLES=6000000 \
    -P tb_flash_attn_top_e2e_smoke.MAX_CYCLES=650000 \
    -P tb_flash_attn_top_e2e_smoke.PROGRESS_EVERY=100000 \
    -o "$OUT" \
    "${SOURCES[@]}"

vvp "$OUT" \
    "+USE_VECTOR_FILES=1" \
    "+Q_HEX=$ROOT/tb/vectors/input_q.hex" \
    "+K_HEX=$ROOT/tb/vectors/input_k.hex" \
    "+V_HEX=$ROOT/tb/vectors/input_v.hex" \
    "+OUT_HEX=$HEX" 2>&1 | tee "$LOG"
if grep -qE "FAIL|FATAL" "$LOG"; then
    echo "ERROR: full-size task queue simulation reported FAIL/FATAL" >&2
    exit 1
fi

head -n "$NUM_ELEMS" "$HEX" > "$TASK0_HEX"
tail -n "$NUM_ELEMS" "$HEX" > "$TASK1_HEX"

for task_hex in "$TASK0_HEX" "$TASK1_HEX"; do
    python "$ROOT/model/check_top_e2e_output.py" \
        --hex "$task_hex" \
        --s-len "$S_LEN" \
        --d-model "$D_MODEL" \
        --bk "$BK" \
        --scale-q8-8 32 \
        --frac-w 8 \
        --softmax-frac 16 \
        --valid-len "$S_LEN" \
        --check-fp32 \
        --max-mae 0.03 \
        --max-maxe 0.10 \
        --q-hex "$ROOT/tb/vectors/input_q.hex" \
        --k-hex "$ROOT/tb/vectors/input_k.hex" \
        --v-hex "$ROOT/tb/vectors/input_v.hex" \
        --golden-hex "$ROOT/tb/vectors/golden_o.hex"
done

echo "Full-size random-vector task queue bonus check passed."
