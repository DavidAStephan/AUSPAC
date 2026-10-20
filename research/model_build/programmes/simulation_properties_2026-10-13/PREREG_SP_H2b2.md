<!-- model-sha1: 434c34a4c6d89735c818870728881fad59fc29ab | repo-head: 5194ed1e | flags:  | written: 2026-10-20 -->
# PREREG SP.H2b2 — the mining VA price law's commodity elasticity ESTIMATED on the annual data (RULING R290)

Written 2026-10-20 before any run; on top of SP.H2b (PREREG_SP_H2b.md), whose overlay makes the mining VA deflator the law's history.

## Ruling R290 (principal, 2026-10-20: "Annual estimate")
The ported law (production rho_pQm 0.2226, alpha_pQm 1.2194, alpha_pQm1 −0.0265) implies an ANNUAL (FY) elasticity of the mining VA relative price to its
commodity regressor of 1.40; the data give 0.528 (se 0.044, T 30 FYs 1995-96..2024-25, extrapolated quarters dropped; t −15.8 against the ported value;
`PREREG_SP_H2b.md` Tier 0). R89 ("a significant estimate is never overridden") governs; R240's Denton caveat does not apply because the estimate uses
only the published FY benchmarks (the quarterly path inside the year is the indicator's). The law's SHAPE and persistence are kept: rho stays ported, and
(alpha0, alpha1) are scaled by one factor s so that the law, simulated on history with a zero residual, has the data's annual elasticity. Measured on the
record's history: s = 0.3763 → alpha0 0.4589, alpha1 −0.0100, long-run leverage 1.53 → 0.58 (±2 se: s 0.313..0.439).

## The row (`apply_SP_H2b2.py`; `blocks/h2b2_mining_scale.m`)
In `prices.m` STAGE 1, after the regressors are built and before the law recursion: the FY OLS (data relative inflation on the law's commodity regressor,
constant, complete FYs from 1995Q1, quarters flagged `extrapolated` dropped); if the slope is positive with |t| ≥ 1.96, s is solved by bisection on the
simulated law's FY slope and alpha0, alpha1 are set to s × ported (set_param_value); else the ported values stay (R89's insignificance rule) — printed
either way, with t against 0 and against the ported law's implied annual elasticity (memory: test against the anchor it replaces). Re-estimated every
pilot (each vintage). The ROW PM0 input-cost leg keeps its homogeneity form −(alpha0 + alpha1 − 1 + rho), so a uniform nominal shift still moves the
mining price 1:1. Provenance: au_pqm_alpha0 and au_pqm_alpha1 become ESTIMATED (R290) in `provenance_pin.txt`.

## Bars (fixed now)
- Pilot ALL PASS; C1 no declaration change (parameter values only); P1: the printed s within 1e-3 of 0.3763 on the same data (the Tier 0 reproduces in
  the block frame — memory: run a Tier 0 in the block's frame), the law's simulated FY slope = the data's to 1e-6.
- ROW SCREEN as SP.H2b (Check RC; R0 panel a report; R0 LR no new failure; PF gates ALL WALLS PASS incl. W3E-R v2 and Check MF).
- Measured, not predicted: the R0 panel's eps_tot_perm and eps_s rows (mining nominal VA → resource revenue, household other income), the launch constants.
  A KILL → the principal with an R272 rework.

## Addendum A (2026-10-20, after the first clone pilot) — an instrument defect, the bar unchanged
The first run STOPPED at P1: the fit slope (printed at 6 decimals, 0.527597) was compared with the DATA slope read from the tag's 4-decimal print (0.5276),
against a 1e-6 tolerance — the rounding of the print (3e-6), not the bisection (80 halvings of [0.01, 2]). Everything else measured: pilot ALL PASS, C1 no
declaration change (two parameter values), s 0.3760 (within 1e-3 of the Tier 0's 0.3763; FY slope 0.5276 se 0.0437, t 12.1 vs 0, −20.0 vs the ported
law's 1.401), the mining residual's sd 7.66 → 3.43 %/q. The pilot line now prints both slopes at 10 decimals and P1 reads them; the bar (1e-6) is unchanged.
The clone is reset to its SP.H2b commit and the chain re-runs from the apply.

