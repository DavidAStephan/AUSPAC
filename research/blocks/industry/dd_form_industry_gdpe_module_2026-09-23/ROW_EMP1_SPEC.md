# ROW EMP1 — the employment launch seam: RW1c's real-wage rebase reaches the launch STATE too (register §1.-562)
<!-- written 2026-09-24 BEFORE the build, on the principal's "Yes" to the employment launch gap. Model of record 4d65f8f39529 (RW1c, 59315ff7). -->

**Written for:** the session that builds it and the principal reading the result.

## Measured (Tier 0, R0, the landed model)
The no-shock u-gap jumps from +0.08 (Q1) to +0.68 (Q2) and peaks at +0.89 @Q3, while the output gap is −0.15…−0.30 %. The employment
target's live state `AU_N_HAT` drops from +0.0009 (Q0) to −0.0101 at Q1. Its real-wage leg reads `AU_RW_L(−1)`, and at Q1 that is the
launch-quarter HISTORY value, +5.99 %. RW1c re-based `AU_RW_L` on the projection only: `AU_RW_REB` is 0 in the launch state.
- The leg: `au_nlive·au_n_mkt_w·au_n_rw·0.0599` ≈ −0.0083.
- The output-gap leg reading the history `AU_Y_GAP(0)` = −0.99 % adds about −0.0025.

The wage error correction also reads the unshifted `AU_RW_L(0)` at Q1. The price target's launch state was shifted at RW1c (the
`nmshift` pattern); the real wage's was not. That is an omission in RW1c, not a new mechanism.

## The change
`twin_baseline.m`: the launch STATE of `AU_RW_L` is shifted by −D_rw, the same distance `AU_RW_REB` carries on the projection. The whole
init series shifts, so every difference (`diff(AU_RW_L(−1))` in the wage equation) is unchanged and only the level the lags read moves.
The output-gap leg's history reading is NOT touched: it is the recorded gap, and the policy rule reads the same lag.

## Bars (pre-registered)
- **P1:** no-shock u-gap peak (Q1–Q40) under 0.3 pp (record +0.89).
- **P2:** no-shock inflation Q4–Q8 stays within 2.5 ± 0.5 %.
- **P3:** the business-investment launch dip is no worse than RW1c's −2.03 %.
- **P4:** the calibration closes; the mini holds its walls (R82's cells excepted); the landing battery shows no new D0 failure and no lost
  D3 sign.

**Kill:** any bar missed. No second stage.

## ⛔ KILLED on its bars (Tier 0, R0, re-calibrated, 2026-09-24) — REVERTED
| no-shock | RW1c (record) | EMP1 |
|---|---|---|
| u-gap Q1 / Q2 / Q4 / Q8 / Q10 / Q12 | +0.08 / +0.68 / +0.85 / +0.62 / +0.59 / +0.47 | +0.08 / +0.24 / +0.33 / +0.65 / **+0.72** / +0.65 |
| real wage (re-based) peak | +0.76 % | +1.06 % |
| investment dip, Q1–Q12 | −2.03 % | −2.29 % |
| inflation Q4–Q8 | 2.39–2.53 % | 2.37–2.57 % |

- P2 holds; **P1 and P3 miss.**
- **The seam was real, but it was not the cause of the hump.** Shifting the launch state removes the Q2 jump. The hump then builds later,
  because the wage ECM no longer reads the +6 % launch value at Q1, so wage growth runs higher. The re-based real wage climbs ~1 % over
  Q2–Q12, and the CES employment leg turns that into unemployment.
- ⇒ **The remaining u-gap hump is the model's own wage-price dynamics from the launch data** (wage inflation persisting above price
  inflation for about two years), not a construction defect. Treating it would be a wage-block specification question: wage persistence
  and the anchor term at launch. That is for the principal. The patch is in `evidence/emp1_reverted_T0/`.
