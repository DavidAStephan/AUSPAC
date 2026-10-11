<!-- model-sha1: 56c8b9d48061c84f53dbf2abc77d57aa986effd7 | repo-head: 1ecfc8ee | flags:  | written: 2026-10-11  | written BEFORE apply_RI_G.py ran anywhere -->
# PREREG RI.G — the pandemic quarters treated in the two estimators that carry the post-COVID failure

## §0 What G0 and G1 measured (evidence `evidence/ri_g/`; SCOPE_RI_G.md)

- **G0 (control, the record 56c8b9d48061, T2 recursive at 2020Q2..2024Q2):** 1 of 17 origins runs (2023Q3). 2020Q2: `AU_REST_DEM` ≤ 0
  (data class F3). 2020Q3–2022Q1 (7): the backward solver fails at periods 96–113. 2022Q2–2024Q1 except 2023Q3 (7): the pilot gate's
  WALL 3 (the zero-consumption-residual counterfactual) fails at its first quarter (period 75 = 2013Q1). 2024Q2: errorcode 4 at period 120.
  **Headline post-COVID origins (2021Q4–2024Q2, 11): 1 of 11 runs.**
- **G1 (2022Q2 build, `tools/pilot_gate_g1.m`, `g1_knock.m`):** WALL 1 replicates history exactly; WALL 3 solves for every scaling of the
  zeroed residual down to 0.1 and fails only at 0 (a fold), with the residual the same size as the record's (record solves at every scale).
  Knock-outs (residuals re-inverted): resetting the **price host's lag `au_pq_pac_L1` (2.231, t 81.7 on the cut sample; the record keeps
  the ported 0.3037 because its conditional NLS gives 0.935, t 0.98)** alone restores the solve; resetting the **wage lag `au_w_pac_L1`
  (0.630, t 7.2; record 0.526)** alone restores it; the import lag and the rule's smoothing do not.

## §1 The candidate (`apply_RI_G.py`)

Row LB1's device (R153, §1.-708) — the estimate on the ex-2020Q1–2021Q4 sample, EXACTLY, one free dummy per excluded quarter — applied to
the two estimators G1 found: (a) **E1-w** (`wages.m`, the OLS under dynamic homogeneity): the eight quarters dropped from the regression
(identical to eight free dummies in OLS); (b) **E1-pq** (`prices.m`, the conditional NLS with the EC speed and ULC leg held):
`prices_xcovid_nls.m`, an estimation copy of `prices.mod` with eight dummies on `AU_PRICE_PAC`, generated from the block's own text,
compiled aside, globals restored, never reaching the joint. Each block keeps its adoption rule unchanged (adopt iff |t| ≥ 1.96, else the
ported value) applied to the ex-COVID estimate; the full-sample estimate is printed beside it as the comparator. A quarter outside the
estimation range gets no dummy (the E3 rule). Applied at every sample end, the record's own included: **a model row**.

## §2 Statistics (computed exactly as named)

- **PURPOSE P1:** the number of headline post-COVID origins (2021Q4..2024Q2, the 11 of PREREG §3) whose T2 run ends `FE_DONE … WALLS PASS`
  (`run_origin.sh T2`, the evaluation's own harness, every wall unchanged). **Control (G0, measured): 1 of 11. Bar: ≥ 9 of 11.**
- **P2 (reported, no bar):** the same count over 2020Q2..2021Q3 (control 0 of 6; 2020Q2 is F3 data).
- **SIDE S1:** the record's two estimates under the treatment, printed against the full-sample comparators and the anchor tests;
  the record's landing battery (clone, then live): D0–D5, KILL rules unchanged. **S2:** control C1 of the evaluation (T2 at 2026Q2
  reproduces the treated record, difference 0). **S3:** C-Q1 is REPORTED, not a STOP (re-estimated coefficients move the launch path,
  the IR6.2/R184 and DB1.4 precedent), with the whole no-shock path.
- **G4 (after a landing only):** T2 at all 58 origins and the headline re-scored with `tools/score.py`, benchmarks and the PREREG §7
  wording UNCHANGED; REPORT.md gains a dated addendum, the 2026-10-01 headline kept as history.

## §3 What is not predicted

The two ex-COVID estimates (in particular whether the record's price lag stays ported); whether the solver-class origins (2020Q3–2022Q1,
periods 96–113) are this mechanism at all — they are measured, not assumed; any forecast cell's RMSE.

## §4 Stops

P1 below the bar → the row is not landed (recorded with the per-origin classes). A battery KILL → revert per the programme. Neither the
scorer, the benchmarks nor any wall changes in this row.
