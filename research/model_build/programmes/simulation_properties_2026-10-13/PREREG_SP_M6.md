<!-- model-sha1: f3858af7c52cc2c51eb9fcf0e1861ce1f80828fd | repo-head: c7590d9 | flags:  | written: 2026-10-22 -->
# PREREG SP.M6 — business investment reconciled to the quarterly national accounts (R291 item 11; audit M6; RULING R307, register §1.-954)

Written 2026-10-22 before any run; the second row of the batch with SP.M2 (R284; the clone is the SP.M2 clone after its screen).

## What the history is now
`auspac/data/build_dbase.m:151, 162`: AU_IB_M = data/mining_investment_quarterly_cvm.csv, AU_IB_NM = the panel's au_nm_investment_cvm — Denton disaggregations of
annual 5204 Table 64 industry GFCF on the 5625 capex survey (the last 4 quarters extrapolated). Their sum is 15–47 % above 5206 private business investment in
level and its q/q growth correlates 0.589 with it. (The panel's non-mining series is an older vintage of the same Denton: differences of a few  early, up to
m late — disclosed; the row reads the current files.)

## Data (`data/build_business_investment_q.py` → `data/business_investment_q.csv`)
Two-level Denton (sparse KKT solve, residual asserted): 5206 private business investment (A2304095K) benchmarked, proportional first differences, to the
annual (FY) industry totals of the existing Denton series (38 benchmark years FY1988–FY2025, max error 2e-16), extrapolated on the 5206 indicator beyond;
split by the existing mining share. Measured: the reconciled total's q/q growth correlation with 5206 0.984 (was 0.589); level ratio 1.14–1.48 (coverage).

## The row (`apply_SP_M6.py`)
build_dbase.m: AU_IB_M, AU_IB_NM = the reconciled series / 1000 (), asserting the same finite quarters. No equation, parameter or declaration change.
Downstream: the business-investment and mining blocks estimate on these histories (native estimates REPORTED; the live speeds are calibrated or ported); the
nominal layer's business-investment add-factor (SP.H3) re-reads the level.

## Bars (fixed now)
Clone + apply: pilot ALL PASS; C1 no declaration change; **P1** (`tools/sp_m6_p1.py`): both histories = the reconciled data / 1000 to 1e-12 over ≥ 120 q; REPORTED
the growth correlation, the launch values, the block estimates that move, YUP. Then the ROW SCREEN. A KILL → the principal with an R272 rework.
Control C0 (the checker on the record, with the record's sources): 0.0 over 134 q — PASS (run 2026-10-22).

## Result (2026-10-22; KILLED at the pilot; RULING R309, register §1.-957)
The clone's pilot ABORTED in tot_parking: the R0 no-shock baseline does not solve at any probe horizon (Newton failure at Q118; the record solves to 520), led by
AU_KB / AU_KB_NM. Not the launch quarters (variant with the old last 4 quarters: same failure), not the stale calibration (re-calibrated and re-piloted: same).
R309: M6 closes as data (the one-level Denton kept, its 0.59 growth correlation disclosed); the reconciliation is revisited inside M8 (capital stocks).
