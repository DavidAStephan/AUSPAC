<!-- model-sha1: 24eb6e0ba45dc3da2206a00c83f3dfb3bfcda803 | written 2026-09-28 BEFORE apply_DH3.py ran | R133 | STANDING_CLAUSES cited by file -->
# Pre-registration: DH3.3 — labour hoarding as an hours share θ_h in the live employment target

## §0 The object
The live employment target's cyclical leg (written by `dd_twin/model/apply_live_n_target.m`, default legs `ygap_rw`):
`AU_N_HAT = 0.743·AU_N_HAT(−1) + au_nlive·au_n_mkt_w·(AU_Y_GAP(−1)·0.257 + au_n_rw·AU_RW_L(−1)) + …`, so desired heads carry a long-run
elasticity of exactly 1.0 to the output gap: heads take the whole cyclical labour requirement and hours none. The row multiplies the
output-gap loading by (1 − θ_h) in the base (R0/HY/PF, via `apply_live_n_target.m`) and in the MCE form (`build_joint_mce.m`).

**θ_h (R133 decision line, measured before this file in `evidence/dh3/theta_h_fit.txt`):** the pre-set specification S1 (dynamic, full
sample) gives θ_h = 0.0665, t 0.46 — NOT identified. Per R133 θ_h is CALIBRATED to the class: FR-BDF wp736 Table 4.5.7 (p.52), the
employment-gap auxiliary equation n̂* = 0.30·ŷ(−1) + 0.67·n̂*(−1), long-run heads elasticity 0.30/0.33 = 0.909, so
**θ_h = 1 − 0.30/(1 − 0.67) = 0.0909**, disclosed as calibrated. Not used, disclosed: S3 (excluding 2020–21) gives 0.323, t 2.05; it was
not the pre-set specification.

**Scope limits, disclosed:** (i) LIVE-ONLY. The belief companion's form (`employment.mod` AU_N_HAT on AU_YHAT_NM) and its minted
h_pac literals are unchanged — the live-only real-wage leg is the precedent (ROW 12.7/N1.14b). (ii) The hours law AU_H_GAP (a PORT,
read by no equation) is untouched; the labour-input identity (heads + hours = 1 on the gap) is therefore not closed in the reporting
variable. (iii) The fiscal impact over-response is carried by `au_n_dy·Δlog YER` (0.599, t 3.75, R89-adopted), which this row cannot
and does not touch (Tier 0: eps_g u impact unchanged at θ_h 0.5).

## Build
`apply_DH3.py [--root <dd_twin dir>]`: A1 `apply_live_n_target.m` — the `ygap` and `ygap_rw` live strings gain `*(1-au_theta_h)` on
the output-gap term; `au_theta_h` declared and assigned `1 - 0.30/(1 - 0.67)` in those two modes only. A2 `build_joint_mce.m` — `ancY`,
`ancYR` and `mceform` gain the same factor. Every anchor asserted exactly once; a sentinel refuses a second run. E0 (before any write):
both files' anchors found exactly once; `au_theta_h` appears nowhere in dd_twin sources; the Check T phrase scan of new lines.

## Per-row gates (a failed STOP reverts the row)
1. **STOP P1:** pilot aborts (`grep "PILOT: ABORTED"`), or PILOT GATE not ALL PASS.
2. **STOP P2:** Check H FAIL.
3. **STOP P3 (C-PV strict):** any `dd_twin/simulation/**/*.inc` differs, or any `h_pac_*`/`pac_*` literal in any compiled
   `consumption_joint*.mod` differs, from the pre snapshot.
4. Recalibration (`run_unconditional.sh 200`) after the pilot; Check RC must read PASS (**STOP P4** on FAIL).
5. **STOP P5 (C-Q1, calibration held):** the row's own no-shock effect at Q1, |100·Δlog AU_YER| ≤ 0.005 %.
6. **STOP P6 (mini):** a NEW kill-class LR row (mini_score.py under R75/R96/R99) or any arm not SOLVED; LR1/LR2 exact.
7. **STOP P7:** pf_phase2 not PASS; gates-only not ALL WALLS PASS (W3E-R every host, incl. AU_N_MKT).

## Predictions (Tier 0 at θ_h 0.091, `evidence/dh3/tier0.txt`; NOT STOPs)
| arm (R0) | record | predicted | band (warning) |
|---|---|---|---|
| eps_i unemployment peak | +0.304 | +0.269 ± 0.006 | +0.11..+0.22 |
| eps_i GDP trough | −0.543 | −0.542 ± 0.005 | −0.68..−0.147 |
| eps_g unemployment impact | −0.634 | −0.634 ± 0.005 (unchanged) | −0.44..−0.19 |
| eps_g policy-rate peak | +0.380 | +0.343 ± 0.006 | +0.22..+0.28 |
| eps_g CPI y/y argmax | −0.062 | −0.054 ± 0.006 (still wrong-signed) | +0.147..+0.445 |
MCE and HY: disclosed at the DH7 battery. LR: θ_h multiplies a gap, so LR1/LR2/LR4 are untouched by construction (the mini asserts it).

## Kill clauses at DH7
`dd_twin/aux/STANDING_CLAUSES.md`; D0–D5 as in the workflow §0.5. A D3 sign NEWLY lost kills.

## Hand acts
At DH7: the battery re-pins; Check X/T adjudications if a new parameter is flagged, with the ground "R133, a cited class calibration".
