# ROW N1.2 — the mining-capacity export slice gains production's effective-labour leg — PRE-REGISTRATION

Status: **DESIGN + PREDICTION, WRITTEN BEFORE ITS BATTERY** (smoke-measured on a fresh clone stacked on N1.1). Opened by
`ROW_N1.1.md` SMOKE 1, cause 1. Script `research/model_build/programmes/dd_form_production_2026-09-16/apply_N1_2.py` (5 anchors, `--root` required). Lands
AFTER N1.1's battery (one model change per battery, prompt §9).

## Object, read
Production: `ln_x_eq = (1-w_x_res-w_x_ag)*beta_x*ln_wdr + w_x_res*ln_QN_m + w_x_ag*ln_Q_ag + gamma_x*competitiveness` (`au_pac.mod:2961`)
with `ln_QN_m = kappa_qk_m*ΣK_m lags + (1-kappa_qk_m)*(ln_Leff_cyc + ln_pot_trend)` (:2456), `kappa_qk_m` = 0.51 (compiled).
Twin: `AU_X_O = … + au_w_x_res*(AU_QNM_CYC + AU_QM_TREND) + …` — the capital leg plus an exogenous trend; no labour leg.

## Change
`+ au_w_x_res*au_x_qm_leff*(AU_ELS_L - AU_QM_TREND)`, `au_x_qm_leff = 1 - kappa_qk_m` READ in `exports.m`. The difference is constant
on the `bgp` baseline (both drift at `g_EFF + g_LSUP`, `twin_baseline.m` qm_trend_mode) and moves one-for-one with effective labour.
The target constant is re-estimated in the block (smoke: 4.3148 → 2.0707).

## Reach — every arm that moves `AU_ELS_L`
`AU_ELS_L = log(1 - AU_UBAR_EFF/100) + AU_EFF_L + AU_LSUP_L`: `eps_pop_bar` (A/B), `eps_ustar` (A/B, through the NAIRU margin) and the LR
arms `eps_part_bar`, `eps_hours_bar`, `eps_eff_bar`. `AU_UBAR_EFF` also reads `AU_USTAR_GAP`, so any arm moving the NAIRU gap. No
temporary demand, monetary, fiscal, FX or price arm moves `AU_ELS_L` (all exogenous inputs). Predicted sign on the class cells:
`eps_ustar`/exports_pct and `eps_pop_bar`/exports_pct rise (toward production's +0.61 on population), GDP rises with them.

## ⚠ RE-BASED 2026-09-16 23:30: N1.1 REVERTED on L99A, so N1.2 lands ALONE on the L98A model (GDP scored on `AU_YER`, the unchanged
## expenditure identity). Fresh-clone smoke, N1.2 only, R0 population +1 % @T=400: `AU_YER` +0.868 (L98A +0.814), `AU_Y_GAP` −0.149
## (−0.209), exports +0.516 (+0.263), `AU_YHAT_NM_DEM` −0.081 (−0.129), consumption +0.886 (+0.857), `KB_NM` +1.119 (+1.165); PILOT ALL PASS;
## every arm solves. The table below is SUPERSEDED by these numbers; P4/P5 stand. Added risk named: R51's spiral control reads the
## trend-OFF leg, where AU_ELS_L and AU_QM_TREND are both flat, so the new term is constant there (predicted: no state change).

## Predictions (superseded table — written on top of N1.1, kept as the record)
| # | quantity | prediction (smoke, R0) |
|---|---|---|
| P1 | LR1 R0 GDP `AU_Q_L` @T | +0.92 (smoke +0.9224); still FAIL at ±0.05 |
| P2 | LR1 R0 `AU_Y_GAP` @T | −0.09 (smoke −0.0858) |
| P3 | LR1 R0 exports @T | ≈ +0.51 (0.516 × 1.0 resource slice, before feedbacks) |
| P4 | LR3 temporary arms | unchanged (no temporary arm moves `AU_ELS_L`) |
| P5 | D3 | no class sign lost on arms that do not move `AU_ELS_L`; on `eps_ustar`/`eps_pop_bar` cells, movement toward production |
**KILL:** D1/D5 wall failure; a NEW D0 failure beyond the adjudicated re-pin; a D3 sign lost beyond R50/R54/R59.

## Still open after this row (measured in the N1.2 smoke, `diag_paths.m`)
The residual gap (−0.086 vs production's ≈ −0.04 at Q200) is a chain of feedbacks of the parked gap itself: the corporate-tax gap reads
`AU_Y_GAP`, lowers the user cost `AU_RKB_GAP` (−0.0025) and lifts the non-mining investment target +0.055 above effective labour
(`AU_KB_NM` +1.065); consumption's target nets foreign-owned mining income and government spending in levels (+0.935).

## VERDICT — L100A (2026-09-17 00:18): ⛔ REVERTED ON A SOLVER WALL, NOT ON ITS ECONOMICS. Evidence `research/model_build/programmes/dd_form_production_2026-09-16/ROW_N1_2_L100A/`.

Scoreboard `KILL(S): D1; D4 (anticipation); D5`.
- **D0 OPEN, NO NEW FAILURE.** 356 standing (was 370), 14 pinned rows HEALED.
- **D3 PASS**, 0 lost.
- **D2′ PASS.**
- Predictions met: R0 `AU_YER` **+0.868** (smoke +0.868), gap **−0.149**, exports **+0.516**, HY `AU_YER` +0.850. LR1 failing rows R0 10 → 8.

⛔ **The kill:** `pf_phase2_probe` (line 380, the trend-OFF HISTORICAL seed) calls `pf_solve_ramp` → `pf_uref_twin`. The drive-OFF wage-slack reference solve **truncated at rung 37 and the pereq finish DIVERGED (relres Inf)**; the assert fired, the PF battery ABORTED, MATLAB then crashed (fatal signal). So `pf_monetary_irf`, `hyb_monetary_irf`, `pf_e2_e3` and `pf_gates_twin` never ran → D1/D4/D5.
- **This reference solve was already marginal:** row 10.2m-b recorded it truncating at rung 62 on a correct residual at L96A.
- N1.2's changes (a re-estimated export constant 4.31 → 2.07 plus the new term) moved it from truncating to diverging.
- ⚠ **Unattributed WHICH of the two does it:** no run separated them. Stop rule: one build, no identified fix → revert.

Also owed on a re-land: Check V FAIL — `au_x_qm_leff` has no provenance tag in `exports_block_report.txt` (a `PORTED` line).

Revert: `exports.mod`/`.m` == `snap_N1.2/` hashes == HEAD. Restoration battery `L100R` launched.

⇒ **Row N1.2b:** attribute the trend-OFF drive-OFF reference divergence (run `pf_phase2_probe` on a clone with N1.2's constant alone vs its term alone) and harden `pf_uref_twin`'s finish (it grows the last solved rung straight to N = 400; the ramp itself reaches rung 37 only). N1.2 re-lands after it.
