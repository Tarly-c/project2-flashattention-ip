#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

echo "=== integrated bonus: compile ==="
bash ./sim/run_top_compile.sh

echo "=== integrated bonus: top E2E smoke ==="
bash ./sim/run_top_e2e_smoke.sh

echo "=== integrated bonus: configurable sequence ==="
bash ./sim/run_bonus_sequence_smoke.sh

echo "=== integrated bonus: AXI4-Stream smoke ==="
bash ./sim/run_bonus_axis_stream_smoke.sh

echo "=== integrated bonus: task queue smoke ==="
bash ./sim/run_bonus_task_queue_smoke.sh

echo "=== integrated bonus: multi-head smoke ==="
bash ./sim/run_bonus_multi_head_smoke.sh

echo "=== integrated bonus: dropout smoke ==="
bash ./sim/run_bonus_dropout_smoke.sh

if [[ "${RUN_FULL:-0}" == "1" ]]; then
    echo "=== integrated bonus: acceptance-scale #3/#4/#5 ==="
    bash ./sim/run_bonus_acceptance.sh

    echo "=== integrated bonus: AXI4-Stream full random-vector ==="
    bash ./sim/run_bonus_axis_stream_fullsize.sh

    echo "=== integrated bonus: task queue full random-vector ==="
    bash ./sim/run_bonus_task_queue_fullsize.sh

    echo "=== integrated bonus: dropout full random-vector ==="
    RUN_FULL=1 bash ./sim/run_bonus_dropout_smoke.sh
else
    echo "Skipping slow acceptance/full random-vector bonus tests; rerun with RUN_FULL=1 to include acceptance, AXI4-Stream, task queue, and dropout full-size checks."
fi

echo "Integrated bonus checks passed."
