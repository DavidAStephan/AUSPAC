<!-- model-sha1: 54b06077eb05cb1d56583287b05b1028df2164e0 | repo-head: 22025129 | flags:  | written: 2026-10-21 -->
# PREREG SP.H5F — the oil, fuel and foreign-competitor prices and the nominal exchange rate on data (R291 queue item 3, "H5-rest"; audit H5 remainder)

Written 2026-10-21 before any run. Record 54b06077eb05 (SPH3L1). Scoping `SCOPING_SP_H5rest_foreign_prices.md`. Batched with SP.H2b3 (R292) for one landing
battery (R284). The business-investment and import price LAWS stay parked (R282/R283); this row changes the histories of two of their DRIVERS.

## Data (`data/build_foreign_prices_q.py` → `data/foreign_prices_q.csv`; raw files only, FRED for foreign series)
oil = 100·log(Brent POILBREUSDM / US CPI); fuel = 100·log(ABS 6457 SITC-3 fuel import price × US$/A$ / US CPI), US$/A$ = the RBA commodity index's US$/A$ ratio
(control C1: q/q corr 0.998 with RBA F11 A$/US$ over 2023–2026); nominal rate = 100·log nominal TWI (RBA F11 spliced, FXRTWI_full); foreign competitor price
= 100·log(nominal TWI × CPI / real TWI F15), the trading-partner price the real TWI the model reads (SP.P6) is built on (C2: the identity holds exactly).

## Tier 0 (`tools/sp_h5f_t0.py` → `evidence/sp_h5f/sp_h5f_t0.txt`; quarterly changes, 1995Q1..launch)
oil: corr 0.45 (the history DOUBLE-COUNTS the commodity change, §1.-930; history-only), drift data − law +12.3; fuel: corr 0.51, +38.0; foreign price: corr 0.01,
sd law/data 0.64/1.02, +56.4; nominal rate (AU_E_L = −100·log TWI convention, prices.m PPP leg): corr 0.91, +9.7; CONTROL commodity 100·AU_PCOM_L: corr 1.000,
drift 0.0.

## The row (`apply_SP_H5F.py`)
H2a's overlay pattern; laws, coefficients and the forward model unchanged but for one residual declaration.
1. `mining.m` B1: AU_P_OIL_USD_L, AU_P_FUEL_USD_L, AU_PCM_F_L = the data levels, zero at the first quarter (the accumulators' convention), carried flat beyond
   the data; residuals on history = Δdata − the law's increment. The oil law had NO residual: **res_AU_P_OIL_USD_L** is added (`mining.mod`; varexo); fuel and
   PCM_F carry their existing residuals.
2. `prices.m` PHASE B: AU_E_L = −100·log nominal TWI shifted to the law's own seed at the history's first quarter (so control B-C2, the PPP disequilibrium
   exactly zero there, still holds), AU_PCM_AUD_L = AU_PCM_F_L + AU_E_L recomputed; res_AU_E_L on history = data − the law on data lags (it was zero).

## Bars (fixed now)
Clone + apply (on the SP.H2b3 clone after its screen; `tools/sp_h5f_clone.sh`): pilot ALL PASS; C1 varexo adds exactly {res_AU_P_OIL_USD_L}; P1 (dbase): the
four histories' quarterly changes equal the data's to 1e-10 on 1995Q1..launch (≥ 120 q), B-C2 holds (the pilot asserts it); REPORTED the residuals' means and
sds; then the ROW SCREEN (R284). A screen failure on W3e is attributed per object before any rework (SP.H2a-R's precedent: the import histories' launch
channel); a KILL → the principal with an R272 rework. Measured, not predicted: YUP; the R0 panel; the SP.H2b3 estimate (it reads AU_E_L and re-estimates
every pilot, so s moves with this row — reported, not barred here).

## Addendum A (2026-10-21, after the first clone pilot) — an environment slip, bars unchanged
The first clone pilot ABORTED in mining.m: the SP.H2b3 clone had copied data/ before data/foreign_prices_q.csv was built. The data files were copied in, the
clone reset to its SP.H2b3 commit, and the chain re-run from the apply.

## Addendum B (2026-10-21, after the screen) — the screen STOPPED at Check RC; the row is SPLIT (attribution before rework; bars unchanged)
Clone (Addendum A re-run): pilot ALL PASS; C1 exactly {res_AU_P_OIL_USD_L}; P1 all four histories = the data (≤ 3e-14). The ROW SCREEN stopped at S3:
Check RC NOT CONVERGED (terminal AU_Y_GAP −0.0234 %, AU_U_GAP −0.0083 pp; bar 0.01). Measured: res_AU_E_L mean **+3.39 %/q** (sd 2.54) — the PPP leg compares
the foreign price with a DE-DRIFTED domestic price (pqcyc; the PCM_F law moves only with US inflation's DEVIATION from its steady state), so the model's
AU_E_L is the nominal rate NET of the steady-state inflation differential, and raw TWI / trading-partner LEVELS put a drifting PPP gap into the leg and the
launch. The H2b3 estimate also moves (it reads AU_E_L): FY slope 1.048 (se 0.075), s 0.765. Split: **SP.H5F-a** = oil + fuel (`apply_SP_H5F.py --parts oil,fuel`,
`tools/sp_h5fa_clone.sh`), screened now under the same bars; **SP.H5F-b** = AU_E_L + AU_PCM_F_L, re-preregistered with the de-drifting (the data net of the
steady-state inflation trends the laws carry) before any further run.

## Addendum C (2026-10-21, before any H5F-b run) — SP.H5F-b, the de-drifted design (`apply_SP_H5Fb.py`, `tools/sp_h5fb_clone.sh`)
The PPP leg works in prices NET of steady-state inflation: AU_PQ_NM_CYC is the domestic price net of the target (pi_ss_au 0.625), the PCM_F law moves only with
US inflation's DEVIATION from pi_ss_us (0.5), the AU_E_L law has no drift. So AU_PCM_F_L = 100·log trading-partner price − 0.5·(quarters since the first) (the data
trend is 0.485 %/q), AU_E_L = −100·log nominal TWI − (0.625 − 0.5)·(quarters since i0c), at the law's own seed (B-C2 holds). In e* + pf* the trends cancel, so the
PPP gap becomes the data real-rate gap up to the CPI-vs-VA price level. On the H5F-a clone after its screen: pilot ALL PASS; C1 no declaration change; P1
ΔAU_PCM_F_L = Δpf − 0.5 and ΔAU_E_L = −Δtwi − 0.125 to 1e-10 (1995Q1..launch); REPORTED res_AU_E_L's mean (was +3.39 undrifted) and the launch PPP gap; then the
ROW SCREEN. A STOP at Check RC again → H5F-b is parked with its diagnosis and H5F-a lands alone with H2b3.

## Addendum D (2026-10-21, after the H5F-b screen) — SP.H5F-b PARKED (W3e STOP, knife-edge); SP.H5F-a lands with SP.H2b3 and SP.M4
H5F-b clone: pilot ALL PASS; C1 no declaration change; P1 both histories = the de-drifted data (≤ 9e-16); res_AU_E_L mean −0.80 %/q (+3.39 undrifted),
res_AU_PCM_F_L −0.05; Check RC PASS (YUP −0.0871, was −0.0590); the R0 panel 1 sign (eps_wdr consumption, −0.014; also moved by H2b3) and 11 moves. **The ROW
SCREEN STOPPED at S6: WALL W3e false** — the consumption host's rho1 **0.99293 vs the bar 0.99288** (every other host passes; the witness v2 5.91e-3 PASS, its
negative FIRES; K5 PASS). The launch PPP gap is **−24.5** points: the de-drift is not fully consistent — the PPP leg's domestic price is the VA price
(AU_PQ_NM_CYC) while the real TWI the data rest on is CPI-based, so the gap carries the CPI-vs-VA level drift. Parked with that diagnosis; the R272 rework
candidates (for the principal): normalise AU_E_L so the PPP gap is zero at LAUNCH (B-C2 restated at the launch quarter), or measure the foreign price against
the VA-price real rate. R0 LR in that screen: R0 eps_pibar_au AU_IB −0.0128, an R96 family row (AU_IB joined by R278).
