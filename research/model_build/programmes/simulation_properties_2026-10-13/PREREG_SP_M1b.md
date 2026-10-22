<!-- model-sha1: 488de49328a10b8e61b815e3d72e94c2e8199212 | repo-head: fd9a137b | flags:  | written: 2026-10-22 -->
# PREREG SP.M1b — the government accounts on data (R291 item 6; audit M1, government; RULINGS R294 + R295, register §1.-938)

Written 2026-10-22 before any run. On the landed record SPM1L1 (488de49328a1).

## What the history is now
`fiscal.m` STEP E (the e7 loop, 1993Q2..2026Q2, seeded at the steady state in 1993Q1) solves the SCC {B_G, TAU_G, W_G} in closed form from the laws —
`fiscal.mod` [S7] the transfer rule, [S8] net lending, [S13] the W_G accumulation identity — none with a residual. Their histories are law outputs: W_G
−0.60..−0.83 quarters of GDP throughout (data +0.53 in 2008Q1, −1.04 in 2022Q1, −0.887 at 2025Q4), TAU_G gap +0.03..+0.06 (data −0.006..+0.013).

## Data (`data/build_govt_accounts_q.py` → `data/govt_accounts_q.csv`; raw ABS 5232 Table 28, general government, $bn)
- net lending A83822809X (ORIGINAL, 1988Q3–2025Q4), SEASONALLY ADJUSTED in the builder by one pass of the classical X-11 moving-seasonal steps, additive
  (centred 2×4 trend; 3×5 seasonal by quarter across years; normalised by a 2×4 MA). Measured: the quarter means of the detrended series fall from
  [+0.44, −0.48, −0.28, +0.40] to [−0.11, +0.20, +0.05, 0.00] $bn (1993–2008) and from [+7.87, −0.13, −9.56, +2.00] to [−0.67, +0.27, +0.64, −0.13] (2009–2025).
- net financial position A3416768J (end of quarter, 1988Q2–2025Q4).
- social assistance benefits 5206 A2302919C (SA, $m; get_series), M1c's source.
Ratios to the model's nominal GDP AU_YEN ($bn, quarterly), formed in fiscal.m; the seed quarter (no AU_YEN) uses AU_YEN(e7t0)·D_ss, the loop's own C-SEED
convention (dil = ero there). The 5232 ratios are carried flat beyond 2025Q4 (two quarters to the launch, disclosed).

## The row (`apply_SP_M1b.py`)
Units from the equations (W_G in quarterly-GDP units: the interest leg applies a %/q rate to it; B_G and TAU_G fractions of quarterly GDP):
- W_G_GAP(t) = nfp(t)/YEN(t) − w_G_ss;  B_G(t) = nl_sa(t)/YEN(t) − w_G_ss·(1 − D_ss)  (the identity's steady-state net lending; D_ss = exp(−(g_y+π_ss)/100));
  TAU_G_GAP(t) = SA(t)/YEN(t) − tau_G_ss.  Seeded the same way at 1993Q1.
- inside the loop, after the closed-form solve: the three set to data; residuals on data lags (the joint model's own equations):
  res_AU_TAU_G = data − rule [S7] (with B_G(t) on data); res_AU_B_G = data − [S8] (X − TAU_G(t)); res_AU_W_G = data − identity [S13] (revaluations and
  other flows). The three are NEW varexo, added to the three equations in `fiscal.mod` (zero in simulation). Everything downstream in the loop (B_ROW,
  the country premium, household transfer and income legs) reads the data. The resource-only twins (TAU_G_RES, B_G_RES, W_G_RES; no data concept) unchanged.
- Not in this row: deposits and the deposit rate; the tax-ratio gaps TAU_CIT / TAU_GST (laws; a later row).

## Bars (fixed now)
Clone (on the record) + apply: pilot ALL PASS; C1 varexo adds exactly {res_AU_B_G, res_AU_TAU_G, res_AU_W_G} (180 → 183), no other declaration change;
**P1** (Python, on the clone's `dbase_updated.mat`, independent of fiscal.m): the three histories equal the data constructions above to 1e-10 on
1993Q2..2025Q4 (≥ 130 q); each of the three joint-model equations (`consumption_joint.mod`, compiled parameter values) plus its residual holds on
history to 1e-12; REPORTED: the residuals' mean/sd (res_AU_W_G with and without 2008Q4–2009Q1 and 2020), the launch values of the three gaps against
the record's, YUP. Then the ROW SCREEN (R284). A KILL → the principal with an R272 rework.
Control C0 (on the record, before the apply): the same P1 equation check run on the record's dbase with the new residuals read as zero must hold to 1e-12
— so a P1 failure after the apply is the row's, not the checker's.

## Result (2026-10-22, the clone chain and the ROW SCREEN; register §1.-939)
C0 PASS (≤ 1.1e-16). Pilot ALL PASS; C1 exactly {res_AU_B_G, res_AU_TAU_G, res_AU_W_G}; P1 histories = data 0.0 over 131 q; equations + residuals ≤ 2.2e-16.
REPORTED: res_AU_B_G −0.059 / 0.017, res_AU_TAU_G −0.012 / 0.015, res_AU_W_G +0.014 / 0.074; launch W_G +0.013, B_G −0.035, TAU_G −0.004; YUP −0.0570662.
ROW SCREEN SPM1B PASS (R0 0 moves; W3e true; PF gates ALL PASS). Every bar met; the row lands with the next batch battery (R284).
