<!-- model-sha1: 488de49328a10b8e61b815e3d72e94c2e8199212 | repo-head: fd9a137b | flags:  | written: 2026-10-22 -->
# PREREG SP.M1d — deposits and deposit income on data (R291 item 6, the last of M1; RULINGS R296 + R297, register §1.-940)

Written 2026-10-22 before any run; on top of SP.M1b (batched, R284; the clone is the SP.M1b clone after its screen).

## What the history is now
`fiscal.m` STEP F (the F7 loop, wave 1/2): AU_I_DEP_GAP = rho_idep·(t−1) + (1−rho_idep)·(omega_dep·(AU_I_AU − i_ss) + (1−omega_dep)·AU_I10Y_GAP) and
AU_DEP_INC_GAP = rho_dep_inc·(t−1) + (1−rho_dep_inc)·dep2y_ss·AU_I_DEP_GAP — laws, zero residuals. Consumption reads the deposit-income gap (au_c_dep).

## Data (`data/build_deposits_q.py` → `data/deposits_q.csv`; raw RBA F4 downloaded 2026-10-22 → `data/abs_rba/rba_f4_data.csv`; ABS 5206)
- FRDIRBTD10K3M, banks' 3-month term deposit rate ($10000), % p.a., the quarterly mean of complete quarters (1982Q1–2026Q3). AU_I_DEP_GAP = td3m/4 − i_ss
  (%/q; PITAR_EFF is identically zero on history). An ADVERTISED rate: its spread to the cash rate moves (−1.38 / +0.07 / −0.57 pp by era), disclosed.
- dep_inc = 100 × A85125541J (interest receivable, imputed interest excluded) / A2302939L (gross disposable income), SA, 1959Q3–2026Q2; the gap = minus its
  HP(1600) trend over its own span (sparse solve, first-order condition asserted). Measured: gap sd 0.40 pp, last −0.24 (linear-trend gap sd 1.56, last +1.69).

## The row (`apply_SP_M1d.py`)
After the F7 loop (nothing in it reads the two but depi ← idep): both set to the data on q0..f7t1 (seeded at q0, carried flat beyond the data's end);
res_AU_I_DEP and res_AU_DEP_INC (declared, zero before) = data − each law on data lags. No declaration change.

## Bars (fixed now)
Clone + apply: pilot ALL PASS; C1 no declaration change; **P1** (`tools/sp_m1d_p1.py`, Python on the clone's dbase, independent of fiscal.m): the two
histories = the data constructions to 1e-10 over ≥ 120 q; the two joint-model equations (compiled values) + residuals hold to 1e-12; REPORTED residual
means/sds, the launch values, the consumption block's estimates that move, YUP. Then the ROW SCREEN. A KILL → the principal with an R272 rework.
Control C0 (the checker on the record, before the apply): the two equations hold with the record's (zero) residuals to 1e-12.

## Result (2026-10-22, clone chain + ROW SCREEN; register §1.-941)
C0 PASS (≤ 8.9e-16). Pilot ALL PASS; C1 no change; P1 histories = data 0.0 over 125 q, equations + residuals ≤ 3.3e-16. REPORTED: res_AU_I_DEP −0.041 / 0.077,
res_AU_DEP_INC +0.58 / 0.67 (the law's spread-driven income vs the HP gap of the data — disclosed); launch I_DEP −0.224, DEP_INC −0.242; YUP unchanged.
The consumption-block estimates that move are read in the batch's live chain (the clone does not print a diff). ROW SCREEN SPM1D PASS. Every gated bar met.
