<!-- model-sha1: 600dd3623c08d4f4aba12e52747d52f92c2b3f1b | repo-head: fd9a137 | flags:  | written: 2026-10-22 -->
# PREREG SP.M5 — the user cost's real rate on data (R291 item 8; audit M5; RULINGS R300 + R301, register §1.-945)

Written 2026-10-22 before any run. On the landed record SPM1BL1 (600dd3623c08).

## What the history is now
`auspac/data/build_dbase.m:161-163`: AU_RKB_GAP = au_10y/4 − 100·Δlog(au_cpi) (REALISED quarterly CPI inflation), demeaned — sd 0.74 %/q, the 2000Q3 GST
quarter −2.77, 2022Q1 −2.12. LIVE: AU_Q_GAP (the business-investment target), AU_IB_NM_HAT, the binv PAC expectation (h-vector loading), prices.m's mean wall;
`financial.m` estimates au_rkb_i10y (record 0.7005) and au_rkb_ar_L1 (0.2304) on it every pilot by dyn_ols (rangeRKB 1995Q1..).

## Data (`data/build_real_rate_q.py` → `data/real_rate_q.csv`; raw RBA files downloaded 2026-10-22 in `data/abs_rba/`)
The 10-year indexed bond yield (F2 historical monthly 1986-07..2013-05 + F2.1 FCMYGBAGI 2014-11..), quarterly means; its hole 2013Q3..2014Q3 (5 q) filled with
the 10y nominal yield less market economists' 2-year expectations (G3 GMAREXPYY) plus an offset interpolated between the mean (ix10 − b) over the 4 quarters
before (0.429 pp) and after (0.451 pp). corr(ix10, b) 0.945 over 103 q. Measured on the record: sd 0.38 %/q (old 0.74), corr with the old history 0.66.

## The row (`apply_SP_M5.py`)
build_dbase.m: AU_RKB_GAP = rr/4, demeaned over the panel's finite quarters (the same demeaning rule); the header comments for AU_RKB_GAP and AU_PCOM_L corrected
(the latter stale since SP.H5). No equation, parameter or declaration change. R301: the leverage → spreads chain (no live reader) is untouched.

## Prediction — none on the outcome (feedback: predict nothing from one equation)
The history is smoother and more persistent, so the re-estimated au_rkb_ar_L1 is expected to RISE and au_rkb_i10y to move; both are REPORTED, not barred.
Because the estimated user-cost law and the binv h-vector both move, simulation properties CAN move — the screen and the landing battery measure it.

## Bars (fixed now)
Clone (on the record) + apply: pilot ALL PASS; C1 no declaration change; **P1** (`tools/sp_m5_p1.py`): AU_RKB_GAP = rr/4 demeaned to 1e-10 over ≥ 120 q;
REPORTED: the new au_rkb_i10y / au_rkb_ar_L1 (and their standard errors as printed), res_AU_RKB_GAP's mean/sd, the launch value, the business-investment
block's estimates that move, YUP. Then the ROW SCREEN. A KILL → the principal with an R272 rework (R300 names the alternative measure B).
Control C0 (on the record): the same checker rebuilds the record's history from the panel to 2.2e-16 — PASS (run 2026-10-22).

## Result (2026-10-22, clone chain + ROW SCREEN; register §1.-947)
Pilot ALL PASS; C1 no change; P1 0.0 over 134 q. REPORTED: sd 0.37 (0.74), launch +0.050 (+0.104); au_rkb_i10y 0.7005 → 0.2422 (t 7.5), au_rkb_ar_L1 0.2304 →
0.6678 (t 16.1), long-run gain 0.91 → 0.73; the derived legs scale with (1 − ar); binv native estimates barely move (live calibrated unchanged); YUP −0.05835.
ROW SCREEN SPM5 PASS: R0 16 moves (15 on eps_tp, business investment −0.437 → −0.337; exports after eps_pibar_au), 0 sign, 0 band; W3e true; PF ALL PASS.
