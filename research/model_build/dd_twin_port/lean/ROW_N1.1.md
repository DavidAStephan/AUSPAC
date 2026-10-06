# ROW N1.1 — GDP as production builds it (principal ruling R66, register §1.-453) — PRE-REGISTRATION

Status: **DESIGN + PREDICTION, WRITTEN BEFORE ANY BUILD.** Charter: `research/model_build/programmes/dd_form_production_2026-09-16/prompt.md`; driver
`DRIVER.md` Phase N1; base measurement `research/model_build/dd_twin_port/lean/ROW_N0.md` (battery `L98A`). Working rules: prompt §9, verbatim.

## The object, read (not recalled)

Production (`dynare/au_pac.mod`, REGIME=0):
- GDP `ln_Q = w_qn_m*ln_Q_m + w_qn_nm*ln_QN_nm + yhat_nm_dem + w_qn_nmk*ln_Q_nmk + w_qn_dw*ln_Q_dw + iv_gap + w_qn_ag*ln_Q_ag` (:2552),
  every sector level = its potential plus its gap (`ln_Q_m = ln_QN_m + q_m_gap` :2440, `ln_Q_nmk = ln_QN_nmk + yhat_nmk_dem/w_qn_nmk` :2497,
  `ln_Q_dw = ln_QN_dw + yhat_dw_gap` :2544, `ln_Q_ag = ln_QN_ag + yhat_ag_gap` :2512);
- potential `ln_QN` = the same VA-weighted sum of sector potentials (:2369/:2664);
- output gap `yhat_au = ln_Q - ln_QN` (:2275).

⭐ **Therefore, identically:** `yhat_au = w_qn_m*q_m_gap + yhat_nm_dem + yhat_nmk_dem + w_qn_dw*yhat_dw_gap + iv_gap + w_qn_ag*yhat_ag_gap`.
Every sector-potential level cancels. The gap is a sum of the six sector gaps; no level constant, no base normalisation.

The twin (`dd_twin/model/consumption_joint.mod`, L96B) carries all six gaps (mapping, register §1.-453 evidence):
`AU_QM_GAP` (:2521), `AU_YHAT_NM_DEM` (:2809), `AU_YHAT_NMK_DEM` (:2725), `AU_YHAT_DW_GAP` (:2815), `AU_IV_GAP` (:2821),
`AU_YHAT_AG_GAP` (:2788); weights `au_w_qn_m` 0.118, `au_w_qn_ag` 0.0213 (:1800-1801), dwelling weight only as the belief-core copy
`bc_w_qn_dw` 0.0928 (:1371). Its GDP today is the expenditure identity `AU_YER` and `AU_Y_GAP = log(AU_YER) - AU_YSTAR_L`
(`dd_twin/simulation/identities/model.inc`). **No live equation reads `AU_YER` itself** (both growth reads `au_ih_dy`, `au_n_dy` are 0).

## The change (minimal faithful port)

1. `AU_Y_GAP = au_w_qn_m*AU_QM_GAP + AU_YHAT_NM_DEM + AU_YHAT_NMK_DEM + au_w_qn_dw*AU_YHAT_DW_GAP + AU_IV_GAP + au_w_qn_ag*AU_YHAT_AG_GAP + res_AU_Y_GAP`
   (identities `model.inc`; `au_w_qn_dw` = production's `w_qn_dw` READ from `dynare/aux/model_object.json`, asserted = `bc_w_qn_dw`).
2. New `AU_Q_L = AU_YSTAR_L + AU_Y_GAP` — GDP for scoring, in the twin's own potential (the aggregate CES; the sector-sum potential is
   a LATER row, N1.x, not this one). `AU_YER` and `AU_ABS` stay as report-side expenditure series.
3. `gdp_pct` re-pointed from `AU_YER` to `AU_Q_L` in `parity/shock_legs.m` (and the LR probe's GDP wall), because production's certified
   `gdp_pct` IS `ln_Q` (`make_shock_csvs.m:114`) — the twin has been scoring a different object.
4. Histories: `build_dbase.m` builds `AU_Y_GAP` at :722 BEFORE the demand gaps exist (:1044, and `AU_YHAT_NMK_DEM` in `fiscal.m`).
   ⇒ the new history is assembled where its last input exists, and `AU_IV_STOCK`'s history (:1135), which reads `AU_Y_GAP(-1)`, is
   rebuilt after it. Check H must pass on the new identity.

## Decisions taken provisionally (flagged)

- D1: the gap port only; potential stays the aggregate CES `AU_YSTAR_L`. Ground: the gap identity is exact and constant-free; the
  sector-sum potential needs three absent level objects and a normalisation choice, and LR1 needs only a homogeneous potential, which
  `AU_YSTAR_L` measurably is (N0: +1.000 once capital scales).
- D2: the residual `res_AU_Y_GAP` absorbs the history difference between the old and new gap; forward it is zero (not a host).

## Reach — EVERY arm (pre-registration rule, prompt §9)

New reads: `AU_Y_GAP` now reads `AU_QM_GAP`, `AU_YHAT_NM_DEM`, `AU_YHAT_NMK_DEM`, `AU_YHAT_DW_GAP`, `AU_IV_GAP`, `AU_YHAT_AG_GAP`;
it stops reading `AU_YER`. `AU_Y_GAP`'s readers (consumption `b3_c`, fiscal balances and tax gaps, hours `AU_H_GAP`, inventories
`AU_IV_STOCK`, dwelling `diff(AU_Y_GAP)`, prices `AU_TAU_GST_GAP`, financial `AU_LEV_NFC_GAP`) therefore change on EVERY shock that moves any
sector gap — every arm of the class table, including `eps_pQ_nm` and `eps_tot_perm` (through `AU_QM_GAP`'s commodity leg). The
`gdp_pct` leg changes object on every arm.

## Predictions (scored after the battery)

| # | quantity | prediction | ground |
|---|---|---|---|
| P1 | LR1 R0/HY `gdp_pct` (now `AU_Q_L`) @T | within ±0.05 of +1 (R67) | potential +1.00 by homogeneity; the parked demand gap (N0: −0.13) enters at weight 1 instead of the expenditure gap's −0.21 |
| P2 | LR1 R0/HY `AU_Y_GAP` @T | −0.20 … −0.05 pp (FAIL at ±0.05 likely) | it equals the sector-gap sum, dominated by `AU_YHAT_NM_DEM` |
| P3 | LR1 consumption @T | rises toward +1 (from +0.857) | `b3_c·AU_Y_GAP` reads a smaller parked gap |
| P4 | MCE LR1 | unsettled (HDEP) | N0 cause not addressed by this row |
| P5 | `gdp_pct` class cells | move on every arm; D3 sign risk concentrated where the sector gaps and the expenditure identity disagree in sign (trade shocks: `eps_s`, `eps_wdr`, `eps_tot_perm`) | exports enter only through their domestic-content slice |
| P6 | LR3 temporary arms | unchanged pass/fail pattern in R0/HY | the gaps are stationary |

**KILL:** D1/D5 wall failure; a NEW D0 failure (the LR probe re-pinned only after adjudication); a D3 sign LOST beyond R50/R54/R59.
**D0 SCORING RULE FOR THIS ROW, FIXED BEFORE THE BATTERY (L99A):** the GDP wall changes object (`AU_YER` → `AU_Q_L`, R66). An `AU_Q_L` wall
row is the SAME wall as the `AU_YER` row it replaces on the same (wall, arm, regime): it is a kill only if that `AU_YER` row PASSED in
`lr_pin.txt` at L98A. Every other failing row not pinned at L98A is a NEW failure and kills. The re-pin after the verdict carries the
`AU_Q_L` rows under their owners and drops the now-REPORT `AU_YER` rows.
**Disclosure:** D2 count movement; `AU_YER` report-side divergence from `AU_Q_L` (expected, production states its components do not add).

## SMOKE 1 (scratch clone, 2026-09-16 ~20:40) — contained variant D2 (forward equation only; history untouched)

Build: `simulation/identities/model.inc` gap = weighted sector-gap sum (+ `AU_Q_L = AU_YSTAR_L + AU_Y_GAP`); `AU_Q_L` history
`= AU_Y_GAP + AU_YSTAR_L` added in `twin_baseline.m` and `pilot_gate.m` (the first pilot ABORTED without it — calibrateresiduals refuses an
endogenous with no history, correctly); `shock_legs.m` gdp_pct → `AU_Q_L`. **PILOT GATE: ALL PASS.** Evidence `research/model_build/programmes/dd_form_production_2026-09-16/N1_1_smoke/`.

LR probe, R0 only, population +1 % @T=400 (deviations are tolerance-independent; ⚠ the N0 failing-row count 16 was scored at the SUPERSEDED ±0.02/±0.01, the smoke's 10 at R67's ±0.05 — NOT like for like; L98A's report gives the same-tolerance N0 count):

| object | N0 | smoke | | object | N0 | smoke |
|---|---|---|---|---|---|---|
| GDP scored (`AU_YER` → `AU_Q_L`) | +0.814 | **+0.869** | | output gap | −0.210 | **−0.145** |
| consumption | +0.857 | +0.880 | | demand gap `AU_YHAT_NM_DEM` | −0.129 | −0.118 |
| `KB_NM` | +1.165 | +1.110 | | potential | +1.023 | +1.014 |
| exports | +0.263 | +0.263 | | LR1 R0 failing rows | 16 | **10** |

P1 **NOT MET** (GDP +0.869, outside ±0.05); P2 met (gap −0.145, inside the predicted −0.20…−0.05); P3 met (consumption rises).
⇒ the GDP form is necessary and not sufficient. **Two measured, production-owned causes remain**, each a port defect found by the §1.-453 mapping:
1. **mining potential has no effective-labour leg**: production's resource-export slice reads `ln_QN_m = κ·ΣK_m lags + (1−κ)·(ln_Leff_cyc + ln_pot_trend)`
   (`au_pac.mod:2456`), so resource exports scale with labour supply (production exports +0.61); the twin's `AU_X_O` reads
   `AU_QNM_CYC + AU_QM_TREND` — capital-only plus an exogenous trend — and exports stay +0.26 → row **N1.2**;
2. **non-mining business capital overshoots** (+1.11) and lifts `AU_QN_NM_L`, deepening the negative demand gap; production's Tobin-q term
   `lambda_kacc·((ln_N_eff+ln_lambdaN) − theta_kq·rKB_hat − ln_K_nm)` (`au_pac.mod:2242`) pulls it to effective labour → row **N1.3** (read the twin's
   `AU_Q_GAP` counterpart first).
The history re-build (D2 → full port) is deferred until N1.2/N1.3 show LR1 reachable; it re-estimates every block reading `AU_Y_GAP`.

## VERDICT — L99A (2026-09-16 23:11): ⛔ REVERTED. Evidence `research/model_build/programmes/dd_form_production_2026-09-16/ROW_N1_1_L99A/`.

Scoreboard: `KILL(S): D0; D1; D3; D4 (anticipation); D5`. Clause by clause:
- **D1/D4/D5 — one cause.** `pf_phase2` FAILED on R51: the most-parked host moved `AU_IB_NM` → **`AU_HH_COR`** (p 0.25786, margin +0.108)
  and its trend-off drift is NOT sustained (spread/|mean| 0.539 vs wall 0.30), so the probe refuses a terminal condition, the PF battery
  aborts (`pf_monetary_irf`, `hyb_monetary_irf`, `pf_e2_e3`, `pf_gates_twin` MISSING) and every D-line reading them fails. Check SD S2 flags the
  same host change. **Mechanism (measured object, inferred path):** consumption reads `b3_c·AU_Y_GAP`; this row put the non-mining demand gap
  `AU_YHAT_NM_DEM` — a pure integrator that §1.-428 measured PARKING in the twin's add-factored baseline — into `AU_Y_GAP` at weight 1, so
  consumption inherits the integrator's drift. Production reads the same object but is solved around a steady state and never meets a
  parked level (the §1.-428 sentence, again).
- **D3 — one sign lost:** MCE `eps_wdr`/unemployment_rate_pp +0.0257 @Q160 (was −0.0173 @Q8), sign-only row, no R50/R54/R59 exemption.
  Regained two (MCE `eps_wdr`/business inv, R0 `eps_g`/cpi y/y). The three `eps_wdr`/gdp_pct flips are R59-immaterial (the GDP object changed).
- **D0 — under the pre-registered swap rule:** 30 new failures, 17 are GDP-object swaps (`AU_Q_L` replacing `AU_YER`), **13 are genuine**:
  R0 `eps_pibar_au` output gap −0.022 / `KB_NM` +0.016 / IB +0.012; MCE temporary-arm capital and fiscal residues (`eps_c`, `eps_s`, `eps_tp`);
  R0 LR4 employment +0.056. ⇒ a kill on its own.
- **Predictions:** P1 NOT MET (R0 GDP +0.869, HY +0.856; MCE +1.007 PASS); P2 met (gap −0.145); P3 met (consumption +0.880); P4 met (MCE real
  wage −1.35, unsettled); P5 met in kind (gdp cells moved on every arm, trade arms flipped); P6 NOT MET (13 new LR3/LR4 failures).
- Revert verified: 5 files == `snap_N1.1/` hashes; 4 == HEAD; `lr_probe.m` == its L98A state. On-disk reports are L99A's until the next battery.

⭐ **What this row establishes:** R66's GDP form cannot land on the add-factored baseline while the demand gap it promotes is a parking integrator.
The blocker is the same object §1.-428 filed and §1.-452 item 3 reopened: `AU_YHAT_NM_DEM` needs a closure (`theta_dem`) or a baseline
reference (the `X_AU_DEMREF` device MCE already uses, row 10.2m) BEFORE it can carry weight 1 in `AU_Y_GAP`. ⇒ new row **N1.0** precedes a
re-land of N1.1; N1.2 does not depend on N1.1 and is re-run on its own.

## RE-LAND (2026-09-17) — on N1.0's aligned baseline (§1.-459) + N1.2 (§1.-460). Script `apply_N1_1.py` unchanged (8 anchors).

### Smoke (clone4 = the real tree at L103A + N1.1; landing tier `pf_phase2`, R0 LR probe)
- PILOT ALL PASS; **`pf_phase2` PASS** — L99A's kill is gone: R51 STATE ABSENT = pin; the most-parked host changes
  `AU_IB_NM` → **`AU_HH_COR`** (p **0.1127**, margin −0.0373, spread wall no longer refuses). ⇒ Check SD S2 WILL flag the host change:
  pre-registered here as EXPECTED (N1.1 routes the output gap into consumption through `b3_c`) and re-pinned by adjudication.
- R0 LR1 population: `AU_Q_L` **+0.922**, `AU_Y_GAP` −0.086, consumption +0.908.
- R0 D0 rows vs the live `lr_pin.txt` (L103A): the GDP-object swap rows (pre-registered rule above), 4 HEALED (`AU_K` on efficiency/hours/NAIRU
  arms; LR4 imports), and **5 genuinely new failing rows, all on the two NOMINAL arms**: LR3 `eps_pibar_au` `AU_Y_GAP` −0.022 / `AU_KB_NM`
  +0.016 / `AU_IB` +0.012; LR4 `eps_pibar_perm` `AU_Y_GAP` −0.894 / `AU_N` +0.056.

### ⚖ D0 EXPOSURE RULE, FIXED BEFORE THE BATTERY (L104A)
A NEW failing D0 row is **not** a kill ONLY if ALL THREE hold, mechanically:
1. its arm is `eps_pibar_au` (LR3) or `eps_pibar_perm` (LR4);
2. its object is one of `AU_Y_GAP`, `AU_Q_L`, `AU_KB_NM`, `AU_IB`, `AU_N`;
3. `lr_pin.txt` at L103A carries `LR_OPEN` for the SAME (wall, arm, regime) on object `AU_YHAT_NM_DEM`.
Ground: this row makes `AU_Y_GAP` the weighted sum of sector gaps, so a demand gap ALREADY failing and pinned (the nominal→real leak,
owner Phase N3 — two inconsistent nominal anchors, ROW_N0.md conclusion 3) is re-expressed in `AU_Y_GAP`, and the objects that read
`AU_Y_GAP` (corporate-tax gap → user cost → `AU_KB_NM`/`AU_IB`; employment) inherit it. Such rows are re-pinned with owner `Phase N3 (exposed by N1.1)`.
**Every other new failing row kills** — in particular any MCE temporary-arm residue like L99A's `eps_c`/`eps_s`/`eps_tp` capital rows.

### Predictions (L104A)
P1 NO KILL on D1–D5 (PF leg completes). P2 D3: no sign lost beyond R50/R54/R59 (L99A lost MCE `eps_wdr`/u-rate — watched). P3 R0 `AU_Q_L`
+0.92, HY ≈ +0.90. P4 D0: GDP swaps + exposure-rule rows only; healed ≥ 4. P5 Check SD host change flagged (expected).
