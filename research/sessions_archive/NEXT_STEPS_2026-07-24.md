# AUSPAC — Next Steps (2026-07-24, updated end-of-day)

Status baseline (all pushed to origin/main through 9fb8378): the 27-item fix-fleet, five
promotions (lambda_w=0.4979, b0_m_ne/b1_m_ne=0.0480/0.0804, b0_ih/b1_ih=0.5397/0.2910,
rho_pop=0.5579, rho_wtH=0.766 + alpha_wtH_u=0), the C15 ERPT robustness test, two RDP
re-sweeps (pins vintage 2026-07-24b), the ABS 2026Q1 vintage refresh, and the FULL
data-gated batch (old Sections 1 and 2) are DONE. Gates pass everywhere; regime ordering
VAR −0.369 < MCE −0.4104 < HYBRID −0.4149; forecast jump-off is 2026Q1 (10/10 observables);
OC levels plausible (loss 22.2, 10.9% gain).

Audit trail: `research/model_build/programmes/fix_workflow_2026-07-23/` (fleet + FINAL_SYNTHESIS + RDP change-logs),
`research/forecasting/VINTAGE_REFRESH_2026Q1_2026-07-24.md`, and the five dated data-gated reports
(BEVERIDGE_IDENTIFICATION / STAMP_DUTY_ELASTICITY / PHIFO_ANCHOR / AWE_ORIGINAL_EXTENSION /
JUMPOFF_2026Q1_CELLS, all `_2026-07-24.md`).

---

## 1. Open now — paper/tooling items (no data or decisions blocking)

- **1.1 App F Table 47 housing GN row** — still flagged "re-derivation pending" in the RDP
  after the b0_ih promotion: regenerate the paper-convention omega through the estimation
  pipeline (do NOT hand-compute; `dynare/check_gn_residuals.m` is a drift detector with a
  different omega proxy). Fold into the next estimation-pipeline run.
- **1.2 Un-flag the remaining vintage-tagged IRF cites** — u-gap peaks per regime
  (extend `dynare/derive_nominal_pins.m` with `u_meas`), term-premium/TFP/cost-push IRFs;
  they still carry "2026-07-09 vintage" tags in the paper.
- **1.3 C18 uncertainty bands re-run** — the published band note predates the 24b vintage
  (trough moved to −0.369); re-run `irf_uncertainty_bands.m` at current parameters, scale
  to N≥200 if the fan chart goes into RDP §11.2 (recommended).
- **1.4 OOS validation appendix decision** — publish BOTH D26 tables (quarterly-origin
  12/16 beat RW; annual-origin 0/6) in an RDP validation appendix. The paper currently has
  no forecast validation; recommended.
- **1.5 repin_irf template fix** — port the nominal + supply pin sections into the
  `repin_irf.m` template so regeneration stops dropping them (manually re-appended twice).
- **1.6 RDP data-section touch-ups now available**: phi_fo footnote (PHIFO_ANCHOR report,
  5302 T20 anchor ≈0.71), the corrected Davidoff-Leigh comparison for the stamp-duty
  paragraph (model −6%/pp is BELOW the D&L −7.5..−17%/pp range — a strength, cite it),
  rho_to=0.771 validation on true 6432 transfer counts, and the Beveridge §7.5 limitation
  can now cite the definitive 6150 stocks-only identification verdict.

## 2. Dated triggers (calendar, not effort)

- **Nov/Dec 2026 — ABS 5204 annual release**: the 2026Q1 nm-investment value is
  benchmark-extrapolated; expect a downward revision — rerun
  `build_nonmining_investment_quarterly.m`, refresh the jump-off row, re-run OC.
- **Next ABS 5206 vintage (Jun-qtr 2026, ~Sep 2026)**: re-run the pre-registered
  lambda_rw_lvl DF-GLS (current: −1.91 vs −1.95; PROMOTE_HALF stands, 0.055). If 5% ever
  passes: the E4 companion-state promotion is REQUIRED (belief regen cascade — own session).
  Tools: `verify_vintage_swap.m` + `regen_vol_csv.m` + `build_model_data` (158/158).
- **CPI rebase**: ABS CPI is now Sep-2025=100 (monthly changeover). The in-repo 6401 raw
  file is old-base to 2025Q3. Before any CPI-component estimator re-runs, refresh 6401 and
  ratio-splice (G1 overlap 2025Q3: new 99.73 ↔ old 143.6). q/q-growth consumers unaffected.
- **borderline re-tests at next vintage**: rho_tr (est 0.21 t=1.88 vs calibrated 0.50),
  alpha_wtH_y sign instability — both documented in-file at the parameter.

## 3. Standing per-vintage battery (after ANY parameter/data change)

1. `matlab -sd dynare -batch "check_bk_var"` and `"check_bk"` — stability gates.
2. `bash dynare/aux/check_tier3_sync.sh` — clean tree only; includes PV-literal Leg C.
3. `research/model_build/programmes/fix_workflow_2026-07-23/C21_fragility_register_run.m` — the five
   stability-zeroed channels (alpha_c_r=0 is LOAD-BEARING; sensitivity only in −0.05..−0.30).
4. `matlab -batch "addpath('dynare'); check_gn_residuals"` (repo root) — GN drift vs its
   own prior output.
5. `dynare/repin_irf.m` + `derive_nominal_pins.m` + `derive_supply_pins.m` — full re-pin
   set (until 1.5 lands, re-append the nominal/supply sections after repin_irf).

## 4. Long-horizon (scoped, deliberately parked — do not start casually)

- **4.1 Fraction-class native re-estimation** (B13 scoping): needs IV/SVAR for sigma_q;
  bridges verified correctly placed; beta_u prototype evidence in the B13 report.
- **4.2 Capital-share reconciliation** (alpha_k=0.45 vs alpha_nm=0.35): staged plan in the
  D25 report; the one internal inconsistency in the RDP limitation list; own session.
- **4.3 Commodity-currency impact-timing gap** (C16): model Q1 elasticity +0.019 vs RF
  +0.062; RDP now says so honestly; reopen only with a concrete timing mechanism
  (beta_s_tot itself is closed).
- **4.4 Microdata pinning** of HtM/DSR/housing-wealth MPCs (HILDA, RBA securitisation):
  the only route left for the weakly-identified consumption channels.
- **4.5 Stamp-duty formal identification**: needs exogenous rate variation (state
  reform-episode IV — QLD 2011, NSW/VIC surcharges; spec in STAMP_DUTY report §8).
  a_to_stamp=1.50 is defensible until then.
- **4.6 Beveridge b_fill_n**: reopen ONLY with an instrument orthogonal to the cycle
  (6150 is stocks-only; cycle-purge fails on collinearity — see the identification report).
  The activation IRF menu is on record (b_fill_n=0.10 halves the monetary u-response).

## 5. CLOSED — do not re-chase

**This cycle (2026-07-23/24):** all 27 fleet items; five promotions + BI-shrinkage DECLINE
(revisit trigger: b0≥0.4 under FULL PAC on future identification); lambda_rw_lvl stays
0.055 (re-tested 2026Q1: −1.91, PROMOTE_HALF); AWE Trend flag REFUTED; CPI-energy seasonal
attenuation REFUTED; imports wrong-series bug FIXED+PROMOTED; dln_prod log-of-logs bug
FIXED in 4 wage estimators (lambda_w re-based); rho_ustar/lfpstar/hstar NOT promoted
(double-HP tautology); ERPT asymmetry ROBUST to free weights (sharpens 4.39→4.57);
regime ordering ROBUST (alpha_s_uip ×4); phi_fo=0.70 CONFIRMED (5302 T20; 5352 dead end);
a_to_stamp=1.50 KEPT (B11's D&L cut was a unit error); Beveridge identification FAILS
structurally (b_fill_n stays 0); rho_to=0.75 VALIDATED (0.771 on true counts).
**Long-standing:** theta_cost, lambda_hyst, kappa_nfa, beta_s_tot, +1 PV restriction,
insulated belief VAR, hand-rolled m=1 recursion.
