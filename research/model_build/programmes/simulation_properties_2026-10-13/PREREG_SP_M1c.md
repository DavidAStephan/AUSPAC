<!-- model-sha1: 8a4325e931fd0b4c9b6187e88db5a7262c43ff26 | repo-head: 6c36705d | flags:  | written: 2026-10-21 -->
# PREREG SP.M1c — household transfer income on data (R291 item 6; audit M1, transfers; SCOPING_SP_M1_balance_sheets.md)

Written 2026-10-21 before any run; on top of SP.M3 + SP.M1a (the third row of the batch, R284).

## What the history is
`fiscal.m` STEP F (the F7 loop, wave 1): AU_TR_H_REAL_GAP(t) = rho_tr·(t−1) + alpha_tr_u·U_GAP(t−1)/100 + alpha_tr_payg·TAU_PAYG(t−1) + (1−rho_tr)·alpha_tr_tauG·(tau_G −
tau_G_res)(t−1)/tau_G_ss — the law, zero residual; it feeds saving (S_H), household income (YH_INC_AGG, YH_DIS_REP) and the consumption target (au_c_trwb).

## Data and concept
5206 A2302919C social assistance benefits receivable (SA, $m; get_series) at consumption prices (the HFCE IPD A2303940R — IG7a's deflator, as AU_PROP_HR).
The gap follows the model's OWN convention for its sibling household-income flow, property income (ROW IG7c2, fiscal.m: log real flow − the economy's real
trend AU_NSTAR_L + AU_EFF_L + AU_LSUP_L − AU_NSUP_L, re-centred at its launch value), not R293's HP rule (R293 ruled the balance-sheet GAPS; this is an
income FLOW with an existing convention). Stated for the principal; reversible.

## The row (`apply_SP_M1c.py`)
In the F7 loop, after the transfer law: res(t) = trflow(t) − law(t), trh(t) = trflow(t) — so saving, income and wealth downstream read the data (M1a's
FW/WEALTH residuals are computed after the loop on the data-based saving gap). res_AU_TR_H set from it (it was zero).

## Bars (fixed now)
On the M1a clone after its screen: pilot ALL PASS; C1 no declaration change; P1 AU_TR_H_REAL_GAP = log(A2302919C/HFCE IPD) − the trend, re-centred at launch, to
1e-10 on 1995Q1..launch; REPORTED res_AU_TR_H's mean/sd; then the ROW SCREEN. A KILL → the principal with an R272 rework.

## Addendum A (2026-10-21, after the landing battery SPM1L1) — P1 as registered, run late
The clone's P1 (`tools/sp_m1c_clone.sh`) checked only that the history was finite, varied, re-centred at launch and carried a nonzero residual — weaker than
the bar fixed above. The registered identity was run afterwards, independently in Python on the live `auspac/data/dbase_updated.mat` (raw A2302919C and
A2303940R from `data/model_data_quarterly.csv`, the trend AU_NSTAR_L + AU_EFF_L + AU_LSUP_L − AU_NSUP_L, re-centred at 2026Q2): max |model − independent|
**0.0 over 125 q, 1995Q2..2026Q2**. 1995Q1 is NaN in the dbase before and after the row (the household window's export starts at 1995Q2; m1c_base_dbase.mat
shows the same first finite index), so "1995Q1..launch" in the bar reads 1995Q2..launch. The bar is met; the late run is disclosed here.
