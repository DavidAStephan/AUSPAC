<!-- model-sha1: 38b03821b96200c549ef2f419b461fcfcc1bd19b | repo-head: eab1660 | flags:  | written: 2026-10-19 -->
# PREREG SP.H2a — the expenditure-deflator histories are the ABS data (audit H2; principal R280 under R272)

Written 2026-10-19 before any MATLAB run. Record SPH7L1 (31fe6711, joint 38b03821b962). Scoping: `SCOPING_SP_H2_H3_deflators.md`.

## The objects
The histories of AU_PI_IB / AU_P_IB_L (business investment), AU_PI_IH / AU_P_IH_L (dwellings), AU_PI_X / AU_P_X_L (exports) and AU_PI_M_NE, AU_PI_M_E,
AU_PI_M / their levels (imports) are the ported laws run on history with zero residuals (`prices.m`, "NO DATA" at :324, :529-535). Data:
`data/build_expenditure_deflators_q.py` → `data/abs_expenditure_deflators_q.csv` — 5206 T5 IPDs (SA) A2303710J, A2303713R, A2303728F, A2303729J (and
A2303939F, A2303723V for H2b) and the 6457 SITC-3 fuel import price index A2295777T (June-2026 release, to 2026Q2). **Control C-F PASSED:** the 6457 series
equals the repo's API copy on 179 quarters exactly.

## Tier 0 (`tools/sp_h2a_t0.py`, `evidence/sp_h2/sp_h2a_t0.txt`; record dbase)
Inflation %/q, law vs data, 1995Q1–launch: business investment corr 0.39, cumulative level drift data − law **−42 %**; dwellings 0.23, **+40 %**; exports 0.95,
**−120 %** (law sd 7.9 vs data 4.3); imports 0.71, **−31 %**; household consumption (control, data-backed level) +0.2 %. The laws error-correct to the anchor
path, so they cannot carry the relative-price trends in the data (equipment cheaper, dwellings dearer, export prices with the terms of trade).

## The change (`apply_SP_H2a.py`, prices.m only, plus `blocks/h2a_pick.m`)
After each family's recursion a DATA OVERLAY replaces the inflation history with 100·Δlog of the data (imports: fuel = the 6457 index; non-fuel = (total −
w_m_e·fuel)/w_m_ne, so the composite identity holds on data), re-accumulates the level with the family's own accumulator from its own seed (the EC gap stays
zero at the recursion start), and stores **res = data − the law evaluated on data lags** in res_AU_PI_{IB,IH,X,M_NE,M_E}. Imports first, because the
investment and dwelling laws and stars read the import composite. The laws, the ported coefficients and the joint model's equations are unchanged; the forward
model is unchanged except through (i) launch levels and lags (now data), (ii) everything estimated or normalised on these histories downstream: imports.m's
target constant (AU_RPM_*_GAP), financial.m's AU_RP_K for the AU_RKB_GAP OLS, dwelling.m's relative price (P_IH − P_C), fiscal.m's launch constants, the
nominal layer (build_sector_layer.m: EN_IB, EN_IH, EN_X, EN_M, AU_YEN now real × DATA prices — part of H3). Residuals are zero forward.

**Algebra (what to measure, not a prediction):** the residuals carry the relative-price trends on history; any block that regresses on a relative price
(user cost, dwelling relative price, import relative prices) now sees the trend, so its estimate or constant can move materially — those are the rows to read.

## Bars (fixed now)
- **Pilot (clone):** `PILOT: OK`, the gate ALL PASS — incl. WALL 1 (history replication, 1e-6): the residuals must make the model reproduce the data.
- **C1:** no declaration added or removed.
- **P1 (clone dbase):** AU_PI_IB, AU_PI_IH, AU_PI_X, AU_PI_M_E equal 100·Δlog of their data series on the evaluable range (1e-10); AU_PI_M = w_ne·AU_PI_M_NE +
  w_e·AU_PI_M_E = 100·Δlog of the imports IPD (1e-10); each level satisfies its accumulator; each res_ series is nonzero (sd > 0) and its MEAN is reported.
- **Measured and reported, no bar:** every downstream estimate that moves (imports target constant, the AU_RKB_GAP OLS, dwelling estimates, fiscal launch
  constants), record vs clone; the nominal-layer launch values (AU_YEN, the nominal shares).
- **Check RC; the PF leg + Check MF; the mini; the landing battery SPH2AL1** (D0–D5 as the programme scores them). NO KILL → live chain and hand acts. A KILL →
  the principal, with a rework proposal under R272 (the relative-price trends as deterministic drifts in the laws, estimated on the data), not a return to the
  law histories.

## Addendum A (2026-10-19, after the first clone pilot) — a stale control fired on the data, not a model result
The first clone pilot ABORTED in `dwelling.m` control 2.3b-C4: sd((AU_P_IH_L − AU_P_C_L)/100) = 0.151 against its unit heuristic sd(AU_I_GAP)/10 = 0.045. The
control measures the new-dwelling RELATIVE-PRICE leg of the dwelling target, which left the live target at row SP.L2 (`dwelling.mod`: AU_IH_TARGET_tmp =
AU_IH_O + au_ih_hat_w·AU_IH_HAT; `au_ih_pnew` is not in the compiled model). On the actual dwelling IPD the relative price trends (+40 %), so the
heuristic fired on a leg the model does not have. apply_SP_H2a.py retires C4 SELF-ASSERTING (it fails if the leg returns to the live target, with
the instruction to restore a trend-aware unit test). No bar, value or plan changes; the clone is re-run from scratch.

## Addendum B (2026-10-19, after the second clone's PF leg, before any diagnostic result) — WALL W3e FAILS
Second clone run: pilot ALL PASS (WALL 1 included), C1, P1 PASS (every history = 100·Δlog of its data exactly; residual means IB −1.55, IH +1.52, X −3.00,
M_NE −1.01, M_E −2.67 %/q). Downstream moves (record → clone): imports EC 0.048 → **0.096 ADOPTED by R89** (t 3.11) and L1 0.080 → 0.146; au_imp_tar_const
−0.34 → −0.62; the user-cost OLS au_rkb_i10y 0.70 → **0.16**, au_rkb_ar_L1 0.23 → 0.13, the other legs ×1.13; au_pc_lvl0 −2.26 → −1.50; fiscal constants < 1 %;
no h-vector entry changed. Check RC PASS but the launch add-factor YUP −0.035 → −0.113. **The PF leg: WALL W3e FALSE — the W3E-R witness (T* 320 vs 380) moves
1.07e-1 against its 1e-2 bar (record 9.2e-3)**, though every host's rho passes (≤ 0.99288); PF GATES and HY parity VOID; Check MF fails on stale prose (the
slowest EC half-life 9.989 quoted vs 9.695, because the imports EC moved). W3e is a correctness wall: this is a STOP. **Diagnosis (fixed now):** (1) a per-host
witness print in the clone's gate (`clone_pf_diag.log`) to find the host; (2) attribution clones holding, one at a time, the imports speeds at the record's
values and the user-cost OLS at the record's values; (3) then to the principal with the attribution and a rework proposal (R272). No landing battery runs.

## Addendum C (2026-10-19) — the W3e attribution (clone variants, each = pilot + recalibration + export + PF leg; `evidence/sp_h2/clone_h2a/variant_*`)
A per-host witness print (clone only) puts the whole failure in the CONSUMPTION host's late-window target-growth envelope E(L2) (permanent minus control):
| run | user cost | imports speeds | AU_HH_COR E(L2) at T* | abs move T*→T*+60 | witness (bar 1e-2) |
|---|---|---|---|---|---|
| H2a as built | re-estimated (i10y 0.16) | adopted 0.096 / 0.146 | 5.6e-7 | 6.7e-8 | **0.107** |
| A | re-estimated | held 0.048 / 0.080 | 4.6e-7 | 6.5e-8 | **0.123** |
| B | held (record) | adopted | 3.5e-6 | 4.8e-8 | **0.0135** |
| E | held (record) | held | 3.6e-6 | 4.7e-8 | **0.0129** |
(record: 9.2e-3, host not printed). Every host's own rho passes in every run. Reading: (1) the DATA HISTORIES and their launch state (YUP −0.035 → −0.113 in all
runs) alone take the witness to ≈ 0.013 — 30 % over the bar; (2) the user-cost OLS on the data relative price of capital (which carries a −42 % trend) collapses
the long-rate leg (0.70 → 0.16) and with it the consumption host's late envelope, so the same ~5e-8 horizon dependence becomes a 0.11 ratio; (3) the imports
adoption is immaterial. Diagnosis stops here: H2a as specified cannot pass W3e. To the principal (R-H2a).

## Addendum D (2026-10-19) — R281 (principal: "Diagnose per family first"): four single-family clones
`tools/sp_h2a_family_variants.sh`: for each of IB, IH, X, M — a FRESH clone of the record, only that family's overlay (`apply_SP_H2a.py --families`), its own
downstream re-estimates (as a landing would carry them), pilot, recalibration, export, PF leg; the per-host W3e witness printed. **Rule (fixed now):** a family
whose clone passes the pilot gate and W3e (witness < 1e-2) with PF GATES and HY TIER 1 PASS is a landing candidate (it then goes through the full SP.H2a
chain: P1, mini, battery); a family that fails W3e gets a pre-registered rework under R272 before any retry. No landing from this diagnosis.

## Addendum E (2026-10-19) — the per-family result (R281; `evidence/sp_h2/family_variants/family_variants.log`)
| family on data | downstream moves | YUP | W3e witness (bar 1e-2) | rule |
|---|---|---|---|---|
| IB business investment | user cost: i10y 0.70 → 0.16, ar 0.23 → 0.13, legs ×1.13 | −0.035 | **0.044** (consumption host) | FAIL → rework |
| IH dwellings | fiscal constants < 0.1 % | −0.035 | 0.0092 | **PASS → candidate** |
| X exports | fiscal constants < 0.6 % | −0.035 | 0.0091 | **PASS → candidate** |
| M imports | user cost i10y 0.52 (the IB LAW history reads the import composite); au_pc_lvl0 −2.26 → −1.50; imports EC/L1 adopted | **−0.113** | **0.0175** | FAIL → rework |
All four pass the pilot gate and HY TIER 1. **Next (by this addendum's rule):** SP.H2a-(IH,X) — dwellings and exports together — through the full chain (clone:
P1 for those two families, PF leg, mini; then the landing battery). The combination is not assumed to pass because each does. IB and M: one pre-registered rework,
SP.H2a-R: the user cost reads the relative price of capital NET of its deterministic trend (R272 "trends"; the relative price of business investment goods falls
≈ 0.38 %/q against consumption in the data), and the consumption-price law's launch-level constant on the data import path is examined (the YUP channel) —
written after the (IH,X) landing.
