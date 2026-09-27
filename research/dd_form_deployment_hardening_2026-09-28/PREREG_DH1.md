<!-- model-sha1: 24eb6e0ba45d | consumption_joint.mod md5 c8b1c29030c9 | written 2026-09-28 BEFORE the recalibration ran | R131 -->
# Pre-registration: DH1 — the rebase calibration re-solved on the record (R131 lifts R102)

## §0 The object
`twin_baseline` (res_carry = 'rebase') reads YUP, NADD, MUP and the legs-OFF pair YUP_REF, NADD_REF, MUP_REF from
`dd_twin/parity/rebase_calibration.txt`, solved on model 8db7b8b8dc4f (2026-09-26) and held by R102. No equation changes. The compiled
model is byte-identical before and after; only the baseline input moves.

## Build
1. Copy `rebase_calibration.txt` and `rebase_calibration_HOLD.txt` to `evidence/dh1/pre/` (the held record).
2. `tools/dh1_levels.m` on the HELD calibration: no-shock R0 path, T = 200: log AU_YER, AU_Y_GAP, AU_U_GAP, AU_I_AU, AU_PI_AU at
   Q1/4/8/20/40/100/200 → `evidence/dh1/levels_held.txt`.
3. Delete the HOLD file (R131). `zsh dd_twin/run_unconditional.sh 200`.
4. `python3 dd_twin/aux/check_rebase_calibration.py`.
5. `tools/dh1_levels.m` on the new calibration → `levels_recal.txt`; fc1 → `fc1_forecast_mode_recal.txt`; `tools/dh1_diff.py`.

## Predictions (not STOPs)
- P1: |ΔYUP|, |ΔNADD|, |ΔMUP| ≤ 0.002 each.
- P2: terminal Y-gap and u-gap within ±0.01 at T = 200 in R0 (Check RC S3), the REF pair converged (S4), MUP converged (S5).

## STOPs (named)
- **STOP-1:** the sign of the no-shock GDP level revision at Q200 (recal − held, 100·Δlog AU_YER) differs from the sign of the
  held path's own terminal Y-gap closure direction — i.e. the recalibration turns a terminal shortfall into a surplus or the reverse by
  more than the held terminal gap. Operationally: STOP iff sign(Δ level @Q200) ≠ −sign(held Y-gap @Q200) AND |Δ level @Q200| >
  |held Y-gap @Q200| + 0.01. (The §1.-622 pathology: a supply loss re-closed as a demand boost.)
- **STOP-2:** Check RC FAIL after step 4.

## Kill clauses at the scoring battery (DH7)
`dd_twin/aux/STANDING_CLAUSES.md` as cited by every row; D0–D5 unchanged. A calibration moves the no-shock path the LR probe
differences against, so R75 movers on LR3 rows are expected and disclosed; a NEW failure outside the R96 family, or beyond 3× tol
inside it, kills.

## Hand acts
None at the row (no pin reads the scalars except Check RC, which reads the file itself). The phase battery's re-pins at DH7.
