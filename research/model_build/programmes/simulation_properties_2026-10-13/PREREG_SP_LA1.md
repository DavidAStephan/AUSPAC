<!-- model-sha1: 4322e661e7aa1d19a100e7fbac32c2543523313c | repo-head: 0394312 | flags:  | written: 2026-10-23 -->
# PREREG SP.LA1 — the 10-year yield gap against the model's reference (audit L1; RULING R312, register §1.-964)

Written 2026-10-23 before any run; the second row of the batch with SP.M8 (the clone is the SP.M8 clone after its screen, SPM8b).

## What the history is now / the row
`auspac/data/build_dbase.m:950`: AU_I10Y_GAP = 10y/4 − its 1993–2026 sample mean (yields 8.1 % → 2.8 % → 4.9 %). The row (`apply_SP_LA1.py`): 10y/4 − (AU_IBAR + tp_ss),
AU_IBAR the cash-rate anchor path saved since SP.M4, tp_ss 0.3 (read, not typed). Measured on the record: launch −0.15 %/q (was +0.02), mean −0.25. The 10-year
yield is data either way; its law's residual (res_AU_I10Y) and the launch state change. The user-cost OLS (financial.m, au_rkb_i10y / ar) regresses on this gap,
so those estimates and the derived legs can move — REPORTED; the TP law reads nothing of it (R303 holds AU_TP at 0).

## Bars (fixed now)
Pilot ALL PASS; C1 no declaration change; **P1** (`tools/sp_la1_p1.py`): AU_I10Y_GAP = 10y/4 − (AU_IBAR + 0.3) to 1e-12 over ≥ 120 q; REPORTED the user-cost estimates,
the launch values, YUP. Then the ROW SCREEN. A KILL → the principal. C0 (the record's sample-mean form): 2.2e-16 — PASS.

## Result (2026-10-23; register §1.-965)
Pilot ALL PASS; C1 no change; P1 0.0. REPORTED: au_rkb_i10y 0.068 (t 3.88), au_rkb_ar_L1 0.891 (t 35.7), long-run gain 0.62; YUP −0.05904. ROW SCREEN SPL1 PASS.
