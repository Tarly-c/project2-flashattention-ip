# FlashAttention IP Bonus Branch: Dropout Training Mode

Branch: `codex-bonus-dropout`

This branch adds Bonus #6 on top of the integrated bonus work: deterministic training-mode dropout after softmax and before the V accumulator update. Dropout is disabled by default, so baseline and non-dropout bonus behavior is preserved unless the new registers are programmed.

## Registers

| Address | Name | Access | Meaning |
|---:|---|---|---|
| `0x60` | `DROPOUT_CFG` | R/W | bit0 enable, bits `[31:16]` threshold. Drop when `rand16 < threshold`. |
| `0x64` | `DROPOUT_SEED` | R/W | bits `[15:0]` deterministic mask seed. |
| `0x68` | `DROPOUT_SCALE` | R/W | bits `[15:0]` Q8.8 inverted dropout scale. |

The tested configuration uses threshold `16384` for about 25% drop probability and scale `341`, the Q8.8 approximation of `1 / (1 - 0.25)`.

## Verification

```bash
bash ./sim/run_bonus_dropout_smoke.sh
RUN_FULL=1 bash ./sim/run_bonus_dropout_smoke.sh
```

Summary:

| Case | Shape | Result | Cycles | FP32 dropout MAE | FP32 dropout MaxE |
|---|---:|---|---:|---:|---:|
| Small bitexact | S=8,D=8 | PASS | 443 | 0.002625 | 0.007812 |
| Medium optimized path | S=32,D=16 | PASS | 4685 | 0.001793 | 0.003906 |
| Full random-vector | S=256,D=64 | PASS | 269041 | 0.001412 | 0.042969 |

All cases also match the RTL fixed-point mirror with `MaxE = 0`.
