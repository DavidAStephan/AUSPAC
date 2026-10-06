<!-- model-sha1: 775264808132 (DH3 + DH4 applied, committed a5028de6) | written 2026-09-28 BEFORE apply_DH5.py ran | R135 -->
# Pre-registration: DH5.2 — the residents' real trading gain in the household income anchor (R135)

Clauses: dd_twin/aux/STANDING_CLAUSES.md @ e06c8ded3527
R8 block status: EMPTY (§1.-323/-324).

## §0 The object, measured first (`evidence/dh5/tot_decomp.txt`, `ypot_decomp.txt`; R0, eps_tot_perm = +10 % commodity trend)
- Consumption −0.246 % at Q200 is the anchor `AU_HH_OCOR_L = const + log AU_HH_YPOT(−1)` falling: log YPOT −0.255 % while GDP +0.52 %.
- YPOT = exp(Y*)·(1 − φ_fo·w_qn_m·(e^q − 1)) − w_nm_g·G is a POTENTIAL-OUTPUT concept. Mining output rises 4.96 % (Q200) and potential
  +0.434 %, but the foreign-owned mining slice subtracts 0.596 % — more than mining's whole contribution (finding F-DH5a, below).
- The price gain itself reaches the anchor nowhere: the relative price of mining VA to consumer prices rises 12.6 % and the residents'
  share of that gain is +0.56 % of YPOT, uncounted. Channel switches: removing the slice regains the sign (+0.30 % at Q200); β_cp × 2 helps
  mid-horizon only; the food-oil pass-through carries most of the CPI overshoot (+0.107 without it vs +0.274) and not consumption.

## The design (R135 (a); LIVE-ONLY, like AU_PV_YH)
The joint anchor gains the log of one plus the residents' real trading gain relative to potential private income:
`AU_HH_OCOR_L = … + au_hh_ypot·log(AU_HH_YPOT(−1)) + au_c_tg·log(1 + au_tg_res·(AU_VN_M(−1)/P_C(−1) − au_tg_rp0·AU_Q_M(−1))/AU_HH_YPOT(−1))`
with P_C = exp((AU_P_C_L + AU_P_STAR_L + AU_PADJ_C)/100) (the deflator `AU_HH_DIR` uses), **au_tg_res = 1 − au_phi_fo** (the resident
share, the model's own 0.3), **au_tg_rp0** = the relative price AU_VN_M/(AU_Q_M·P_C) at the launch quarter (last finite AU_IB_M, the E4c
convention), READ from `dd_twin/data/dbase_updated.mat` at build time, and **au_c_tg = 1** IMPOSED (the anchor's income elasticity,
au_hh_ypot = 1, applied to purchasing-power income: YPOT becomes an RGDI concept). No /100 bridge is needed beyond the price-index one
already inside P_C (the AU_HH_DIR idiom).
- **Zero at launch by construction** (the term reads launch values at projection Q1), so the rebase add-factor (computed on the block's
  AU_HH_TARGET history, twin_baseline.m:431) and C-Q1 are unaffected; the inversion's res_AU_HH_OCOR absorbs the term on history.
- **No estimate moves:** the consumption block's dyn_ols reads its own YPOT history, untouched. **C-PV strict with NO allowance.**
- **Build:** a new `dd_twin/model/apply_tg_income.m`, called from `build_joint.m` and `build_joint_pf.m` right after
  `apply_wage_slack`; MCE and HY are generated from the base text and carry it (verified after the build by grepping every joint).

## Per-row gates: the DH row chain, STOPs P1–P7 as PREREG_DH3 (C-PV with no allowance).

## Predictions (from the anchor arithmetic of `ypot_decomp.txt` — a PARTIAL-EQUILIBRIUM read, so LOW confidence; NOT STOPs)
- eps_tot_perm consumption: Q200 POSITIVE in R0 (anchor +0.31 %); a positive argmax (the D3 exit).
- eps_tot_perm CPI y/y +0.27 unchanged ± 0.02; GDP Q200 within +0.4..+0.8.
- W3E-R HH_COR ρ1 within ±4e-4 of 0.98773 (the DH4 value).
- Arms that move the AUD commodity price (eps_s, eps_i through the appreciation): consumption lower than the record by a small amount;
  directions disclosed at DH7, and the standing D3 kill applies to all.

## Findings filed, NOT built here
- **F-DH5a:** the anchor's foreign-owned mining slice subtracts φ_fo·w_qn_m = 0.0826 per unit of mining-capacity gap while potential
  carries mining at an effective 0.0875 and the slice's nonlinear form overshoots: −0.596 % against +0.434 % at Q200. The slice is a
  ported production term (P63, NL4-E2d); re-weighting it is a ruling about a PORT, recorded as a recommendation to the principal.
- **F-DH5b:** the food-oil pass-through (au_food_omega) carries most of the ToT CPI overshoot (DH5.6).
