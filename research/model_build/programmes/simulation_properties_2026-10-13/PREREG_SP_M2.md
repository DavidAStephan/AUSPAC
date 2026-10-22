<!-- model-sha1: f3858af7c52cc2c51eb9fcf0e1861ce1f80828fd | repo-head: c7590d9 | flags:  | written: 2026-10-22 -->
# PREREG SP.M2 — the tax-rate gaps on data (R291 item 10; audit M2; RULINGS R304–R306, register §1.-952)

Written 2026-10-22 before any run. On the landed record SPM5L1 (f3858af7c52c).

## What the histories are now
AU_TAU_GST_GAP (prices.m:190–201) and AU_TAU_CIT_GAP (fiscal_cit_history.m, rebuilt in fiscal.m STEP E with the C2c identity assert): AR laws on the output gap,
≈ 0 throughout, zero residuals. AU_TAU_PROP_GAP, AU_TAU_STAMP_GAP (dwelling.m:190–191): ZERO, and the identities AU_PH_EQ and AU_UC_H_GAP read them as zeros.

## Data (`data/build_tax_rates_q.py` → `data/tax_rates_q.csv`; ABS 5206 taxes, HFCE, Table 7 GOS (downloaded 2026-10-22), 5232 residential stock)
GST: (GST + sales taxes)/nominal consumption, 0.041 (pre-2000Q3 mean) → 0.065; the within-regime gap sd 0.0030 (2000Q3 the transition quarter, −0.0075, one-off).
CIT: company tax / total corporations' GOS, mean 0.189, gap sd 0.022. PROP: 4 × land taxes / residential land and dwellings, 0.0011–0.0019 a year, HP gap sd
0.00010. STAMP: 4 × taxes on financial and capital transactions / the stock, 0.0025–0.0069 a year, HP gap sd 0.00032 (a stock rate, not the transaction rate:
the transaction rate is about 1/annual turnover times larger — disclosed). The stock ends 2025Q4 (carried flat two quarters).

## The row (`apply_SP_M2.py`)
GST and CIT histories = the data; PROP = prop_gap / 4 (per quarter, the housing user cost's unit), STAMP = stamp_gap; the identities PH_EQ and UC_H_GAP read
them; the laws' existing residuals (res_pq_taugst, res_fisc_taucit, res_AU_TAU_PROP_GAP, res_AU_TAU_STAMP_GAP) = data − law on data lags. No declaration change.
Downstream on history: the turnover law (AU_TO_GAP) reads the stamp gap, the household debt residual reads turnover; the PQ host's expectation reads the GST
gap — estimates can move; REPORTED.

## Bars (fixed now)
Clone + apply: pilot ALL PASS; C1 no declaration change; **P1** (`tools/sp_m2_p1.py`): each history = its data construction to 1e-10 over ≥ 120 q; the four laws +
residuals hold to 1e-12; Check H PASS (the two identities); REPORTED the residuals, launch values, the block estimates that move, YUP. Then the ROW SCREEN.
A KILL → the principal with an R272 rework. Control C0 (the checker on the record): the four laws hold to 0.0 — PASS (run 2026-10-22).

## Result (2026-10-22; register §1.-953)
Pilot ALL PASS; C1 no change; P1 0.0 / ≤ 3.5e-18; Check H PASS. REPORTED residuals and launch values in §1.-953. ROW SCREEN SPM2 PASS; M2's own R0 moves ≤ 11 %
on near-zero cells (measured against the SP.M5/FIX1 screen file). Every bar met.
