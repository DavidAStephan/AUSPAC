<!-- model-sha1: 434c34a4c6d89735c818870728881fad59fc29ab | repo-head: 5194ed1e | flags:  | written: 2026-10-20 -->
# PREREG SP.H2b — the sector value-added price histories on actual data (audit H2; R272, R277; principal 2026-10-20 "keep working on h2b")

Written 2026-10-20 before any run. Record 434c34a4c6d8 (SPH5RL1). Scoping: `SCOPING_SP_H2_H3_deflators.md` (H2b row).

## Tier 0 (measured, `tools/sp_h2b_t0.py` → `evidence/sp_h2b/sp_h2b_t0.txt`)
The record's law-generated sector VA price levels (as `build_sector_layer.m` prices them) against the SP.P1d industry deflators
(`data/au_industry_deflators_q.csv`: 5204 FY current-price benchmarks on 5206 T6 SA volumes, Denton within the year on indicators — the GDP IPD; the RBA
A$ non-rural / rural commodity indices for mining / agriculture; 2025Q3..2026Q2 extrapolated with the benchmark ratio held), 1995Q1..launch:

| object | law | corr | sd law / data (%/q) | level drift data − law |
|---|---|---|---|---|
| mining | AU_P_QM_L + AU_PTREND_L | +0.92 | 15.7 / 7.9 | −16.5 (+0.7 without the 4 extrapolated quarters) |
| dwellings | AU_P_QDW_LEVEL + AU_PTREND_L + AU_P_STAR_L | +0.26 | 0.13 / 1.01 | **+44.8** |
| non-market | AU_P_QG_L + AU_P_STAR_L (the G law) | +0.08 | 0.35 / 0.81 | +2.6 |
| agriculture | AU_P_QNM_L (borrows the market price) | −0.24 | 0.82 / 4.62 | −1.0 |
| CONTROL market | AU_P_QNM_L (data since SP.P3) | +1.000 | equal | 0.0 (the alignment holds) |

Algebra (the history conventions, `prices.m:377`, `build_sector_layer.m:76`): ΔAU_P_STAR_L = AU_PIBAR − piss and ΔAU_PTREND_L = piss + AU_PITAR_DEV
(zero on history). So on history mining VA inflation = AU_PI_Q_M + piss, dwellings VA inflation = AU_PI_Q_DW + AU_PIBAR (the CPI rent leg's own form,
`AU_PI_AU = … + w_rent*(AU_PIBAR + AU_PI_Q_DW)`), non-market VA inflation = AU_PI_G.

**Mining pass-through (a diagnostic, not a change in this row).** The law's impact elasticity au_pqm_alpha0 = 1.2194 [superseded] (2026-10-20, row SP.H2b2: 0.4585 under R290) (long-run commodity leverage
(a0 + a1)/(1 − ρ) = 1.53) is rejected by the data: OLS of the law's own form on the data history gives a0 0.607 (t 24), a1 −0.303, ρ 0.349 (quarterly,
T 122, extrapolated quarters dropped; the quarterly path is partly the Denton indicator, R240's caveat); the annual (FY) slope on the law's commodity
regressor is **0.528 (se 0.044; t −15.8 against 1.2194)**, R² 0.84. Whether to re-estimate it touches R89 ("a significant estimate is never
overridden") and R240 (a Denton-constructed quarterly dynamic kept at its ported value): **the principal's ruling**, asked separately. This row keeps
every ported coefficient.

## The row (`apply_SP_H2b.py`)
H2a's pattern: each law's HISTORY is replaced by the data, the level re-accumulates from the law's own seed, the law's residual on history is data minus
the law on data lags (zero in simulation). Laws, coefficients and the forward model unchanged except the two declarations below.
1. **Mining** (`prices.m` STAGE 1): AU_PI_Q_M = 100·Δlog defl_mining − pi_ss_au − AU_PITAR_DEV on the law's evaluable range; AU_P_QM_L re-accumulated; a
   residual **res_AU_PI_Q_M** is ADDED to the law (`prices.mod`; varexo) — the law had none (scoping); control MQ-C1 subtracts it.
2. **Dwellings** (`dwelling_deflator.m` at pilot 7a AND its rebuild in `dwelling.m`, through one shared function `h2b_dwelling_overlay.m` so control
   2.3b-C2 still compares two builds with their own coefficient reads): AU_PI_Q_DW = 100·Δlog defl_dwellings − AU_PIBAR − AU_PITAR_DEV; level
   re-accumulated; res_AU_PI_Q_DW = data − law.
3. **Non-market** (`prices.m` T13): AU_PI_G = 100·Δlog defl_nonmarket; res_AU_PI_G = data − law; T13-C1 subtracts it; T13-C4 ("both residuals exactly
   zero") is narrowed to res_AU_PI_W_NMK, self-asserting that res_AU_PI_G is the data overlay. **Concept:** AU_PI_G is production's pi_g, a unit-labour-cost
   law of non-market output (public wages less productivity), and the model prices non-market VA, government consumption and public investment with it;
   its history is the non-market VA deflator (the law's object). The government-consumption and public-investment EXPENDITURE IPDs (A2303939F, A2303723V)
   differ from it (Tier 0: GG FCE vs non-market VA corr 0.38, drift +5.8; public GFCF vs the law drift −37) and belong to the nominal layer, SP.H3.
   (SP.H2a's prereg planned G and IG and its record is silent on them; this records where they went.)
4. **Agriculture** (`build_sector_layer.m`, identities): agriculture has no price law; VN_AG reads a TIME-VARYING add-factor **AU_PADJ_AG** (new exogenous)
   in place of AU_PADJ_NM, = 100·log defl_agriculture − AU_P_QNM_L − its reference-year mean, carried flat beyond the data and held on the projection (the
   IG7a pattern of AU_PADJ_C). On the projection the farm price moves with the market price, as now.
5. `build_sector_layer.m`'s printed disclosure that the model-law mining and export price LEVELS run far ahead of the data is updated (exports since SP.H2a,
   mining since this row are data).

## Bars (fixed now)
Clone of the live tree + `apply_SP_H2b.py` (`tools/sp_h2b_clone.sh`):
- **Pilot ALL PASS** (WALL 1 replication with the new residuals). STOP otherwise.
- **C1:** varexo adds exactly {res_AU_PI_Q_M, AU_PADJ_AG}; nothing else added or removed. STOP otherwise.
- **P1 (dbase, MATLAB-free):** on each family's overlay range, |Δ(AU_P_QM_L) + pi_ss − 100Δlog defl_mining|, |AU_PI_Q_DW + AU_PIBAR − 100Δlog defl_dwellings|,
  |AU_PI_G − 100Δlog defl_nonmarket| ≤ 1e-10, and log(AU_VN_AG/AU_Q_AG) − log defl_agriculture constant to 1e-10. REPORTED: the ratio AU_VN_x / nom_x
  (P1d) per sector (constant iff the volume panel equals P1d's volumes); each residual's mean and sd; res_AU_PQ_C's sd (the CPI wedge absorbs the new
  rent and core histories, `prices.m:2802`).
- **ROW SCREEN** (`run_screen.sh`, R284): Check RC PASS; R0 critical-response panel (a report); R0 LR rows no new failure against `lr_pin.txt`'s R0 rows;
  PF gates ALL WALLS PASS incl. W3E-R v2 (witness ≤ 1e-2, its in-gate negative ≥ 2e-2) and Check MF.
- On a PASS: applied to the live tree (live pilot blob = the clone's), committed **PROVISIONAL (screened)** per R284; the landing battery runs for the batch.
  A screen or battery KILL → the principal with an R272 rework (calibrate / trends / dummies), never a revert to the law history.

## What is measured, not predicted (memory: predict nothing from one equation)
The launch values of AU_PI_Q_M, AU_PI_Q_DW, AU_PI_G (data vs law); YUP and the fiscal launch constants (au_gosm_y0, au_vnm_y0, au_chi_cit_gos, au_she_gx0,
au_tg_rp0); the nominal VA shares at launch against the P1d shares; the R0 panel's moves on eps_tot_perm, eps_s, eps_i, eps_g.
