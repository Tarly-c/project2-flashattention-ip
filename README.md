# FlashAttention IP Branch: Top E2E Integration Bring-Up

Branch: `codex-top-e2e-integration-fixes`

This is a historical integration branch. It was used to connect the top-level AXI4-Lite register block, AXI master read/write path, DMA controller, and `flash_core` into one end-to-end simulation flow.

Use this branch only when you need to inspect the early top-level bring-up history. For final baseline evaluation, use `main` or `codex-bq16-performance-baseline`.

## What This Branch Proves

- The top module can be compiled as an integrated design.
- The host-style AXI4-Lite START / BUSY / DONE flow exists.
- The DMA path can feed Q rows and K/V tiles into `flash_core`.
- The output row path can write O data back through the AXI write side.
- WSL / Git Bash helper scripts and Claude/Codex workflow files were introduced.

## What This Branch Should Not Claim

- It is not the final optimized baseline.
- It should not be used for the `<300k cycles` performance claim.
- It should not be used for bonus evaluation.
- It may not include the later BQ=16 Q-block reuse, dot-tree performance path, full vector-backed FP32 threshold gate, or bonus reports.

## Useful Commands

```bash
./sim/run_top_compile.sh
./sim/run_top_e2e_smoke.sh
```

## Recommended Branch Map

| Need | Branch |
|---|---|
| Required baseline evaluation | `main` or `codex-bq16-performance-baseline` |
| Bonus #3/#4/#5/#9 stable version | `codex-bonus-3-4-5-9-stable` |
| Bonus #8 AXI4-Stream version | `codex-bonus-axi-stream` |
| Early integration debug history | `codex-top-e2e-integration-fixes` |
