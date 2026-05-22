#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BUILD="$ROOT/sim_build"
TB_INCLUDE="$ROOT/tb/sv"
mkdir -p "$BUILD"

OUT="$BUILD/tb_flash_attn_axis_top_fullsize.vvp"
HEX="$BUILD/tb_flash_attn_axis_top_fullsize_o.hex"
LOG="${OUT%.vvp}.log"

SOURCES=(
    "$ROOT/rtl/include/flash_attn_pkg.sv"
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
    "$ROOT/rtl/top/flash_attn_axis_top.sv"
    "$ROOT/tb/sv/tb_flash_attn_axis_top_smoke.sv"
)

iverilog -g2012 -Wall \
    -I "$TB_INCLUDE" \
    -s tb_flash_attn_axis_top_smoke \
    -P tb_flash_attn_axis_top_smoke.S_LEN=256 \
    -P tb_flash_attn_axis_top_smoke.D_MODEL=64 \
    -P tb_flash_attn_axis_top_smoke.BK=16 \
    -P tb_flash_attn_axis_top_smoke.BQ=16 \
    -P tb_flash_attn_axis_top_smoke.SOFTMAX_FRAC=16 \
    -P tb_flash_attn_axis_top_smoke.SCALE_Q8_8=32 \
    -P tb_flash_attn_axis_top_smoke.TIMEOUT_CYCLES=2000000 \
    -o "$OUT" \
    "${SOURCES[@]}"

vvp "$OUT" \
    "+USE_VECTOR_FILES=1" \
    "+Q_HEX=$ROOT/tb/vectors/input_q.hex" \
    "+K_HEX=$ROOT/tb/vectors/input_k.hex" \
    "+V_HEX=$ROOT/tb/vectors/input_v.hex" \
    "+OUT_HEX=$HEX" 2>&1 | tee "$LOG"
if grep -qE "FAIL|FATAL" "$LOG"; then
    echo "ERROR: full-size AXI4-Stream simulation reported FAIL/FATAL" >&2
    exit 1
fi

python "$ROOT/model/check_top_e2e_output.py" \
    --hex "$HEX" \
    --s-len 256 \
    --d-model 64 \
    --bk 16 \
    --scale-q8-8 32 \
    --frac-w 8 \
    --softmax-frac 16 \
    --valid-len 256 \
    --check-fp32 \
    --max-mae 0.03 \
    --max-maxe 0.10 \
    --q-hex "$ROOT/tb/vectors/input_q.hex" \
    --k-hex "$ROOT/tb/vectors/input_k.hex" \
    --v-hex "$ROOT/tb/vectors/input_v.hex" \
    --golden-hex "$ROOT/tb/vectors/golden_o.hex"

echo "Full-size random-vector AXI4-Stream bonus check passed."
