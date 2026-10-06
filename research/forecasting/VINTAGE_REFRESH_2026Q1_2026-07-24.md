# ABS 2026Q1 Vintage Refresh — 2026-07-24

Executes NEXT_STEPS item 2.1 (the "single refresh, three payoffs" item). All three
payoffs collected; no model parameter changed.

## What was refreshed

- **Six ABS 5206 tables** (mar-2026 release, direct ABS downloads): vol (5206002),
  ipd (5206005), industry_gva (5206006), hfce (5206008), household_income (5206020),
  taxes (5206022) → `data/abs_rba/`. Pre-swap verification (`verify_vintage_swap.m`,
  kept for future refreshes): Series-ID rows identical column-for-column in all six
  files (fixed-index consumers safe); sample 2025Q4 → 2026Q1 plus full back-history
  revisions.
- **`abs_5206_vol.csv` regenerated** from the new xlsx via the new `regen_vol_csv.m`
  (the csv previously had no committed converter — provenance gap closed). Identical
  layout (251 fields, 10 header rows, day-first dates), one new data row.
- **Consolidated layer rebuilt**: `build_model_data` → 158/158 series ok, 0 skipped.
- **Forecast observables** (manual mode): `make_manual_data` re-filled from the new
  sources; CPI 2025Q4 spliced onto the old index base from the RBA G1 pull (ABS
  rebased the CPI to Sep-2025=100 at the monthly changeover; ratio-splice at 2025Q3,
  143.6/99.73, exact for q/q growth); `build_from_manual` → common sample now
  **1993Q2..2025Q4 (131 obs)** — jump-off advanced from 2024Q4 to 2025Q4. The US block
  (FRED-gated) is what stops 2026Q1; a FRED API key would buy the last quarter.
- NOT refreshed (unchanged vintage): 5204 annual, 5232/5302/5512/5625, 6202/6302/6345/
  6401 raw files, social_assistance (not in the model-data manifest).

## Payoff 1 — pre-registered lambda_rw_lvl re-test: **STAYS 0.055**

`estimate_lshare_break` on the 2026Q1 chain (n=267): DF-GLS full −1.40 FAIL;
**DF-GLS 1993+ −1.91** (was −1.89) — clears 10% (−1.62), still short of the 5%
criterion (−1.95) by 0.04; Perron-A break-ADF −2.45 FAIL (dummy −0.0034 ≈ nil).
**Verdict PROMOTE_HALF — unchanged.** Per the pre-registered rule, lambda_rw_lvl
remains 0.055; no E4 companion-state cascade triggered. Recorded in the au_pac.mod
comment block. Next re-test at the next ABS vintage.

## Payoff 2 — optimal-control levels: **UNBLOCKED**

`forecast_optcontrol` (HYBRID default) on the refreshed jump-off: the audit's
baseline-extremeness flag now reads **plausible** (baseline peak cash 5.6%, peak wage
8.8%) — the caveat that made OC levels illustrative-only is cleared. Loss 87.57 →
74.35 (**15.1% optimal-control gain**); forward-guidance channel active (0.0923);
multiplier-vs-state-space agreement 1.8e-15; IRF decay negligible at Hopt.

## Payoff 3 — per-flag stability on the new vintage: **STABLE**

- Imports (post-fix chain): b0_m_ne = 0.0480 (t=−2.00), b1_m_ne = 0.0803 (t=1.08) —
  the promoted values reproduce to the 4th decimal under revisions + one new quarter.
- Saving identity: w_sav_L/T/P = 0.896/0.154/0.132, c_share_sav = 0.826 — identical
  to the pinned values.
- No re-estimated value moved enough to open a promotion question.

## Notes / follow-ups

- **CPI rebase**: ABS moved the CPI to Sep-2025=100 (monthly changeover). Any future
  consumer of a raw CPI *index* must splice; q/q-growth consumers are unaffected.
  The 6401 raw file in-repo is still the old-base quarterly vintage (ends 2025Q3) —
  fine for estimation history; flag when 6401-based estimators are next re-run.
- Model parameters, pins, and gates are UNTOUCHED by this refresh (data-only; the
  .mod edit is a comment). estimation_data.mat is unversioned by design; rebuilt in
  MANUAL mode — rerun `build_from_manual` to reproduce.
- 2026Q1 jump-off (one further quarter) needs a US-block source (FRED API key) and a
  2026Q1 row in the manual csv (GDP/consumption/COE already available in the new
  5206 files).
