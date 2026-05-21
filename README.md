# FlashAttention IP Branch: Bonus Development Checkpoint

Branch: `codex-bonus-padding-mask`

This branch began as the padding-mask bonus branch and later accumulated more bonus work. Because the name no longer describes everything in the branch, treat it as an intermediate checkpoint, not the recommended final bonus submission branch.

For bonus evaluation, prefer `codex-bonus-3-4-5-9-stable`.

## What This Branch Contains

- Bonus #4 padding mask through `VALID_LEN`.
- Early configurable sequence length evidence.
- Early additional fixed-point format tests for Q6.10 and Q4.12.
- Early lightweight task queue support.
- Bonus reports under `reports/`.

## Why This Branch Is Not The Preferred Final Bonus Branch

- The branch name only mentions padding, which is misleading after later commits.
- The stable branch has a clearer README and is the intended frozen version for Bonus #3/#4/#5/#9.
- The AXI4-Stream branch extends the stable branch for Bonus #8.

## Useful Commands

```bash
./sim/run_top_e2e_smoke.sh
bash ./sim/run_bonus_sequence_smoke.sh
bash ./sim/run_bonus_acceptance.sh
bash ./sim/run_bonus_task_queue_smoke.sh
```

## Recommended Branch Map

| Need | Branch |
|---|---|
| Required baseline evaluation | `main` or `codex-bq16-performance-baseline` |
| Bonus #3/#4/#5/#9 stable version | `codex-bonus-3-4-5-9-stable` |
| Bonus #8 AXI4-Stream version | `codex-bonus-axi-stream` |
| This branch | Historical bonus checkpoint, superseded by stable |
