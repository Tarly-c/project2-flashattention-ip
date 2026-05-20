#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BUILD="$ROOT/sim_build"
TB_INCLUDE="$ROOT/tb/sv"
mkdir -p "$BUILD"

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

run_vvp() {
    local path="$1"
    shift
    local log="${path%.vvp}.log"
    vvp "$path" "$@" 2>&1 | tee "$log"
    if grep -qE "FAIL|FATAL" "$log"; then
        echo "ERROR: Simulation reported FAIL/FATAL: $path" >&2
        exit 1
    fi
}

check_output() {
    local hex_path="$1"
    local s_len="$2"
    local d_model="$3"
    local bk="$4"
    local scale="$5"
    local frac_w="$6"
    local valid_len="$7"

    python "$ROOT/model/check_top_e2e_output.py" \
        --hex "$hex_path" \
        --s-len "$s_len" \
        --d-model "$d_model" \
        --bk "$bk" \
        --scale-q8-8 "$scale" \
        --frac-w "$frac_w" \
        --softmax-frac 16 \
        --valid-len "$valid_len" \
        --check-fp32 \
        --max-mae 0.03 \
        --max-maxe 0.10
}

run_case() {
    local name="$1"
    local s_len="$2"
    local d_model="$3"
    local bk="$4"
    local bq="$5"
    local frac_w="$6"
    local scale="$7"
    local valid_len="$8"
    local timeout_cycles="$9"
    local max_cycles="${10}"

    local out="$BUILD/tb_flash_attn_top_e2e_${name}.vvp"
    local hex="$BUILD/tb_flash_attn_top_e2e_${name}_o.hex"

    echo "=== bonus acceptance: $name S=$s_len D=$d_model BK=$bk BQ=$bq FRAC_W=$frac_w VALID_LEN=$valid_len ==="
    iverilog -g2012 -Wall \
        -I "$TB_INCLUDE" \
        -s tb_flash_attn_top_e2e_smoke \
        -P tb_flash_attn_top_e2e_smoke.S_LEN="$s_len" \
        -P tb_flash_attn_top_e2e_smoke.D_MODEL="$d_model" \
        -P tb_flash_attn_top_e2e_smoke.BK="$bk" \
        -P tb_flash_attn_top_e2e_smoke.BQ="$bq" \
        -P tb_flash_attn_top_e2e_smoke.FRAC_W="$frac_w" \
        -P tb_flash_attn_top_e2e_smoke.SOFTMAX_FRAC=16 \
        -P tb_flash_attn_top_e2e_smoke.VALID_LEN="$valid_len" \
        -P tb_flash_attn_top_e2e_smoke.SCALE_Q8_8="$scale" \
        -P tb_flash_attn_top_e2e_smoke.CHECK_BITEXACT=0 \
        -P tb_flash_attn_top_e2e_smoke.TIMEOUT_CYCLES="$timeout_cycles" \
        -P tb_flash_attn_top_e2e_smoke.MAX_CYCLES="$max_cycles" \
        -P tb_flash_attn_top_e2e_smoke.PROGRESS_EVERY=100000 \
        -o "$out" \
        "${SOURCES[@]}"

    run_vvp "$out" "+OUT_HEX=$hex"
    check_output "$hex" "$s_len" "$d_model" "$bk" "$scale" "$frac_w" "$valid_len"
}

# Bonus 4: full-size padding mask evidence at baseline S=256, D=64.
run_case "bonus_padding_s256_d64_valid128" 256 64 16 16 8 32 128 2000000 300000
run_case "bonus_padding_s256_d64_valid1"   256 64 16 16 8 32 1   2000000 300000

# Bonus 5: same full-size shape for Q8.8, Q6.10, and Q4.12 comparison.
run_case "bonus_fixed_q8_8_s256_d64"   256 64 16 16 8  32  256 2000000 300000
run_case "bonus_fixed_q6_10_s256_d64"  256 64 16 16 10 128 256 2000000 300000
run_case "bonus_fixed_q4_12_s256_d64"  256 64 16 16 12 512 256 2000000 300000

# Bonus 3: longer S evidence. D=16 keeps this acceptance run practical in Icarus.
run_case "bonus_sequence_s512_d16" 512 16 8 16 8 64 512 6000000 1500000

echo "Bonus acceptance checks passed."
