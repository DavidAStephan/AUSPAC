<!-- model-sha1: 0b951ee2b478e019127d9e30833159b64aea3b34 | repo-head: 9d1ba581 | flags:  | written: 2026-10-31 -->
# PREREG row BC2.U — the house-price anchor becomes rent / user cost (R393)

Written 2026-10-31 BEFORE the row is run. The principal: "the long-run asset price relationship should be house price = rent/usercost";
"keep working on the BC workflow". Evidence: BC2U/BC2V/BC2W (§1.-1094..-1096) and the pre-build Tier 0 `evidence/bc2u_row/t0.txt`.

## What T0 measured, and what it forces
- Launch: raw z +1.93 against the law's centre ≈ +1.1. A raw-z anchor would be a launch dive. No-shock: log uc falls 21 % by the terminal
  (uc 8.2 → 6.6 %), so a LAUNCH normalisation is the DP2c/IR8.2 class (a permanent anchor shift). **Hence the anchor is a GAP against the
  STEADY-STATE user cost**, zero on the steady state, and real rent is measured from the launch. T0(C): real rent reverts (≈ 0 by Q60) on
  eps_i, eps_g, eps_s, so the integrator does not leak a permanent level on those three; the LR mini reads the rest.
- `AU_PH_GAP` has LEVEL readers (AU_WEALTH_GAP, AU_MAPI_HAT): its de-trended data history is NOT touched.

## The row
    AU_UC_H   = 4*(AU_I_LH - AU_PIBAR)/100 + au_uc_wedge                 identity, annual fraction (au_uc_wedge = 4*delta_h - g)
    AU_RENT_L = AU_RENT_L(-1) + AU_PI_AU_RENT/100 - (log(AU_PQ) - log(AU_PQ(-1)))    identity, fraction, 0 at launch
    AU_PH_EQ  = AU_RENT_L - log(AU_UC_H/au_uc_ss) - au_theta_stamp*AU_TAU_STAMP_GAP    identity; the loading on rent and on log uc IS 1 (R393)
    AU_DLN_PH = rho1*DLN(-1) + rho2*DLN(-2) + rho3*DLN(-3) + alpha_y*Y(-1) [0, held] + alpha_r*rr(-1) - lambda*(PH_GAP - PH_EQ)(-1) + alpha_hd*HD(-1) + res
`au_uc_ss` = 4*(au_lh_anchor - pi_ss)/100 + au_uc_wedge. AU_UC_TREND, res_AU_UC_TREND, au_rho_uc_tr, au_theta_uc are DELETED (nothing else reads them).
**Estimated inside `dwelling.m`** (after prices and financial, so rents, the F5 rate and PIBAR exist): rho1-3, alpha_r, alpha_hd, lambda, on the RAW anchor
z = real P − real R + log uc + theta_stamp*stamp with a constant (the data's anchor: the trend in real prices is what falling uc explains), 1995Q1 to launch.
The constant is NOT carried (the simulated anchor is centred on the steady state; disclosed). alpha_ph_y stays 0, theta_stamp stays ported.
**Three lags** (the data's BIC choice, BIC 15 better on T0; the third-lag reversal survives on the ABS-only sample, −0.59, t −7.3). Disclosed: on 2004Q4+
the anchor loading is weak (t −1.12 with 3 lags, n 87), and year-ended CPI as πe fails (BC2U U3).

## Stops, in order (a stop is read and reported; nothing is tuned)
1. Pilot wall: `dwelling.m` errors unless lambda > 0 with t_NW ≤ −1.96 and the log-P dominant root < 1 (the R393 gate, self-asserting at every vintage).
2. C1 declarations: var +AU_UC_H, +AU_RENT_L, −AU_UC_TREND; varexo −res_AU_UC_TREND; parameters +au_rho_ph2, +au_rho_ph3, +au_uc_wedge, +au_uc_ss, −au_rho_uc_tr, −au_theta_uc. Nothing else.
3. Row screen (run_screen.sh): pilot gate incl. WALL 1 on the new identities; recalibration + Check RC; R0 panel; R0 LR mini — **every FAIL row diffed against lr_pin**; PF gates.
4. Launch trigger (the rvx2 instrument): |YUP| ≤ 2× record; GDP and consumption Q1–Q4 within 1 % of the record. **Read beside it (reported, not gated): the no-shock PH_GAP path to Q40 against the record.**
5. Every class-table R0 row read to Q40, not only the peak; house prices, wealth, dwellings, consumption, u (the slow-EC lesson).
6. Landing battery BCUL1 with the landing examples, sector probe, sentinel, sweep. D-rows all read. Then the T3 close owed by a model row (R97) is a separate overnight act.

No outcome is predicted (a GE model; memory: predict nothing from one equation). T0 says only WHAT to read: the +100 bp arm's log uc peaks +8.6 % at Q8, so the
anchor moves far more than the live one; the house-price and consumption responses are to be measured.

## Amendment 1 (2026-10-31, after the first pilot's abort, before any IRF was read)
The pilot's parity exhibit `eps_pibar_au` (res_AU_PIBAR +0.25 every quarter) stopped the backward solver: trend inflation runs away from the mortgage rate, so
AU_UC_H crossed zero between Q4 and Q8 (−0.86 % at Q8) and log(uc) has no solution. It is a DOMAIN failure of one extreme arm, not an instability (the no-shock path solves).
AU_UC_H now passes through a smooth floor, au_uc_fl*log(1 + exp(raw/au_uc_fl)), au_uc_fl = 0.005. A numerical guard, not a coefficient: at the data's minimum 4.6 % it moves uc by about 5e-7.
It is applied identically in the equation and the block's history, so WALL 1 still tests the identity. C1 gains +au_uc_fl. Stated limit: where the floor binds the anchor is not P = R/uc; it binds only in that arm.

## Amendment 2 (2026-10-31, after the first complete screen; recorded as a design change made AFTER seeing a result)
The screen's LR mini showed new R0 failures, all on the trend-inflation arms: real rent settles permanently at +2.24 % on eps_pibar_au (T0(C) had read three shocks only, none of them this one),
carried into house prices, wealth and consumption for ever. Cause: the rent law's incomplete wage pass-through (0.0967/(1−0.6848) ≈ 0.31). R392 keeps the rent LAW, so the fix is in the anchor's STATE:
AU_RENT_L = au_rent_rho*AU_RENT_L(−1) + dlog real rent, with au_rent_rho ESTIMATED in the block as the AR(2) dominant root of the de-trended real rent level
(0.9718, 0.967 ex-2020-21; `evidence/bc2u_row/rho.txt`). Data support, not a patch: on that state the law fits better (r 0.97, 3 lags: BIC −1030.6 vs −1029.4) and the gate strengthens
(lambda −0.0198, t −3.39; ex-2020-21 t −3.51). Stated limit: the anchor's R is the real rent's reverting component, so a PERMANENT real-rent shock moves house prices only for as long as this state remembers it. C1 gains +au_rent_rho.
W3e: its planted-wedge control read 4.92e-03 against the bar 1e-2 (record 1.42e-02) on the as-built row. The bar is not moved by this row; it is re-read on this build and, if it still does not fire, goes to the principal.

## Amendment 3 (2026-10-31, after the second complete screen; a design change made AFTER seeing a result)
The screen still showed eps_pibar_au far too strong (consumption +1.4 % vs +0.39 %, K −0.10 at Q200): the user cost subtracted AU_PIBAR, so a perceived-trend shock cut uc by a full point on impact. That is BC2U's U1 choice, and it caused Amendment 1's domain failure too.
Expected inflation becomes the TARGET: raw uc = 4*(AU_I_LH − AU_PITAR_EFF)/100 + au_uc_wedge, wedge = 4*delta_h − g − 4*pi_ss/100, the mortgage gap AU_BLR_HAT and AU_DSR_GAP already read. Data (`evidence/bc2u_row/rho_u4.txt`): lambda −0.0180, t −3.34; ex-2020-21 t −3.39; BIC −1029.63 vs −1030.52 on PIBAR. Gate met. `AU_PITAR_EFF` is zero on the sample, so on history this is a fixed 2.5 %. The floor stays as a guard. AU_PIBAR leaves the anchor; C1 unchanged (AU_PITAR_EFF is exogenous in the block and endogenous in the joint).
Not moved by this row: the W3e control's bar, and the K tail's tolerance.
