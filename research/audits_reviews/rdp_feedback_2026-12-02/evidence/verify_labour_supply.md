<!-- model-sha1: 547db798bba715a568f42edc3f393555f5fa09b0 | repo-head: 39a2efe | flags:  | written: 2026-12-02 -->

# Verification: labour market, wages, potential output, supply side, industry partition (22 comments)

Read-only. No MATLAB was run. `J` = `auspac/model/consumption_joint.mod` (joint 547db798bba7), `JM` = `consumption_joint_mce.mod`.
Values are from `python3 auspac/aux/model_facts.py`. Each claim is marked [stated] (read in code or a run artefact) or [inferred].

Summary of verdicts

| n | title | verdict | importance for the model |
|---|---|---|---|
| 47 | one CES pair on all capital | TEST-NEEDED | high |
| 57 | MCE hours not growth-neutral | DESIGN-CHOICE-RULED | medium |
| 68 | hours companion dynamics | DESIGN-CHOICE-RULED | medium |
| 101 | supply scale factor omits the NAIRU | MODEL-DEFECT (small) | low |
| 60 | CES intercept and input ratio | PAPER-ONLY | low |
| 91 | NAIRU projection | PAPER-ONLY | low |
| 165 | scaling of the unemployment gap | PAPER-ONLY | low |
| 219 | Okun-NAIRU degeneracy | PAPER-ONLY | low |
| 255 | public hiring lowers market potential | TEST-NEEDED (ruled design, R435) | high |
| 135 | identification of `au_gn_rho` | PAPER-ONLY (weak identification noted) | low |
| 312 | non-market employment is not public payrolls | PAPER-ONLY | low |
| 317 | relative hours in the target gap | PAPER-ONLY | low |
| 330 | employment timing | TEST-NEEDED (a read) | medium |
| 121 | hours host and the MCE unemployment peak | TEST-NEEDED | medium |
| 195 | hours block coefficient policy | DESIGN-CHOICE-RULED | low |
| 150 | world demand and potential, indirect | PAPER-ONLY | low |
| 158 | world-demand capacity leg, history against shocks | DESIGN-CHOICE-RULED (test added) | medium |
| 63 | baseline term in the backward market-gap input | PAPER-ONLY | low |
| 269 | netting non-market output | PAPER-ONLY (R217) | low |
| 333 | when the discrepancy is zero | PAPER-ONLY | low |
| 29 | chain-volume reconciliation | EMPIRICAL-CHECK-NEEDED | medium |
| 120 | match to ABS sector accounts | PAPER-ONLY | low |

---

## 47. Aggregate potential treats all capital alike — TEST-NEEDED (high)

What the model does [stated]:
- `J:3470` `AU_K = AU_KB+AU_KH;` (all business capital, mining included, plus dwellings).
- `J:3479` `AU_YSTAR_L = AU_ELS_L+au_ces_gamma_l+au_ces_sigma/(au_ces_sigma-1)*log(au_ces_alpha*exp((au_ces_sigma-1)/au_ces_sigma*(log(AU_K)-AU_ELS_L))+1-au_ces_alpha);`
  with `au_ces_alpha = 0.35`, `au_ces_sigma = 0.5366`. The reviewer's reading is true of the model.
- `J:3671` `AU_Y_GAP = log(AU_YER) - AU_YSTAR_L + res_AU_Y_GAP;` the stock enters in the same quarter. Mining capacity follows mining capital
  with lags 3 to 15 (`J:2687`, `AU_QNM_CYC`), dwelling output reads `AU_KDW_L(-1)` (`J:3701`). So new mining or dwelling capital lowers the
  aggregate gap before it raises its own sector's output: the timing mismatch is real.
- Readers of `AU_Y_GAP` (18 equations): consumption `J:2510` (`b3_c*AU_Y_GAP`), the income ratio `J:2528`, house prices `J:2903`, hours per
  worker `J:3578`, dwelling investment `J:2882`, four tax-rate gaps, the term premium `J:2819`, the fiscal instrument `J:3293`, inventories
  `J:3545`, GNI gap `J:2852`, the wealth stock `J:3407`.
- The market price target reads AGGREGATE deepening: `J:2954` `AU_PQ_O = res_AU_PQ_O+log(AU_W)+au_pq_c0-AU_PROD_LAB-au_kd_on*AU_KDEEP(-1);`
  `J:2957` `AU_KDEEP = AU_YSTAR_L-AU_ELS_L-X_AU_KDREF;` `au_kd_on = 1`. So mining and dwelling capital lower the NON-MINING MARKET value-added
  price target. The market sector's own deepening would be `AU_QN_NM_L` less labour (`J:3509`, which reads `AU_KB_NM`).

Rulings: row KD (review row 3.7, register §1.-1173, disclosure 72(e), 60) adds the term; no ruling found on applying the non-mining pair to
total capital (it is the port: `auspac/data/build_dbase.m:834-842`, `:886`). The register (§1.-1227 area, line 731) already lists row KD as
"Open, not sized" for a different reason (no companion state in the price expectation).

Evidence that exists [stated]: `research/model_build/programmes/ecbmc_review_fixes_2026-11-29/evidence/F14_kd_off_dev.out` (Tier D, R0,
`au_kd_on=0`, on the MDL-era build, not 547db798bba7): 18 moves of 208 cells. Permanent commodity arm: consumption +0.9986 (record) against [superseded] (trial settings, or the record before this review, joint 547db798bba7)
+0.7703 (off), GDP +0.4468 against +0.3889, policy rate -0.0114 against -0.0419; CPI on that arm is not over the move threshold.
So capital deepening carries about a quarter of the commodity arm's consumption response, and most of that capital is mining [inferred].

Action: (a) re-run `DEV_SET="au_kd_on=0"` on the current build and read `eps_tot_perm`, `eps_c` and the housing cells. (b) A structural [superseded] (trial settings, or the record before this review, joint 547db798bba7)
variant, market-sector deepening in the price target, needs the reference in `auspac/parity/auspac_baseline.m:1186`
(`kq = sref.AU_YSTAR_L.data - sref.AU_ELS_L.data`) changed with the equation, so it is a clone run, not a pure `DEV_PATCH` (a patch of the
joint alone leaves a non-zero term on the no-shock path).

## 57. MCE hours equation not growth-neutral — DESIGN-CHOICE-RULED (medium)

[stated] `JM:2797` `diff(log(AU_L_MKT)) = au_ecm_pac_l*(AU_L_TARGET(-1)-log(AU_L_MKT(-1)))+diff(log(AU_L_MKT(-1)))*au_l_pac_L1+AU_DLN_L2*au_l_pac_L2+AU_DLN_L2(-1)*au_l_pac_L3+au_l_ygap_sr*AU_YHAT_NM_DEM+au_l_dy*diff(AU_YHAT_NM_DEM)+PE_MCE_AU_L_MKT+res_AU_L_MKT;`
`JM:3469` `PE_MCE_AU_L_MKT = (1-au_ecm_pac_l)*0.98*PE_MCE_AU_L_MKT(+1) + au_ecm_pac_l*(AU_L_TARGET - AU_L_TARGET(-1));`
Values: `au_ecm_pac_l = 0.3`, lags 0.4, -0.0048, 0.0201. At constant growth g: PE = 0.3g/(1-0.98*0.7) = 0.9554g; lags 0.4153g; total
1.3707g. The reviewer's 1.371 and the level offset 1.24g are exact for this build [stated, arithmetic on compiled values].
R0 carries the term (`J:2921`, coefficient -0.003449).

Ruling [stated]: disclosure 100(b), register §1.-1224/-1225 (the principal, 2026-11-30): with the term on the hours host (light battery
MCL3) wall W3e read FALSE and after `eps_g` the MCE unemployment gap at quarter 3 went from -0.45 to -0.54 pp, because the hours trend
`AU_L_O` nets ACTUAL non-market heads off trend heads (`J:2924`, `J:3833`, `J:3845`). `build_joint_mce.m:200`.
A second form was tested and not adopted (register line 729, `evidence/MC8_test.out`): a term on the TOTAL hours trend left `eps_g`
unchanged and gave a one-quarter blip after a permanent NAIRU shift (+0.54 against +0.30 pp at Q3).

What the reviewer adds: the size (1.24 x quarterly growth of the level offset, about half a per cent of hours at 0.4 % a quarter
[inferred]) and the point that deviations from the no-shock path are not neutral to a CHANGE in trend growth. On transitory shocks the
omitted term would be -0.371 x the growth of `AU_L_O(-1)`, which moves only with other sectors' heads; MCL3 measured that. So the omission
is not what makes the MCE unemployment response larger on the monetary shock [inferred from MCL3 and MC8].
Action: none for the model beyond the standing disclosure; the paper should give the number. No new Tier D run settles more than MCL3 did.

## 68. Hours companion against the live target — DESIGN-CHOICE-RULED (medium)

[stated] Live: `J:2939` `AU_L_HAT = au_l_hat_rho*AU_L_HAT(-1)+au_nlive*au_n_mkt_w*((AU_YHAT_NM_DEM-au_l_hat_rho*AU_YHAT_NM_DEM(-1))/au_w_qn_nm+au_n_rw*AU_RW_L(-1))+au_l_hat_pop*AU_DPOP_BAR(-1)+res_b_lhat;`
with `au_n_rw = 0`: the hat equals the current market gap over `au_w_qn_nm` (0.583), one for one, no persistence of its own.
Companion: `auspac/blocks/employment.mod:264` `AU_L_HAT = au_l_hat_rho*AU_L_HAT(-1) + au_l_hat_y*au_l_hat_okun*(AU_U_GAP(-1)/100) + ...`
a partial adjustment at 0.743 on the LAGGED unemployment gap; `au_l_hat_okun = -1.4411` (block report line 34, t -6.88, R2 0.290), scaled by
1/`au_w_qn_nm` (`employment.m:86-93`, review row 2.5). The `/100` bridge is visible. The reviewer's description is correct.
Ruling: R335 (§1.-1004, row SP.DY1a); the belief VAR cannot read a non-member (`employment.mod:246-258`); the insulated belief VAR is on the
closed list. Not a wrong-signed companion: the long-run weight is one and the sign is the live law's.
What the reviewer adds: an argument for the paper (the R0 to MCE comparison changes the forecast rule AND the law being forecast), not a
test. A re-mint with a different companion law is a screen, not Tier D.

## 101. Supply scale factor omits the NAIRU — MODEL-DEFECT, small (low)

[stated] `J:3908` `AU_GSC = au_gsc_on*(AU_EFF_L+AU_LSUP_L-X_AU_GSCREF);` against `J:3476`
`AU_ELS_L = log(1-AU_UBAR_EFF/100)+AU_EFF_L+AU_LSUP_L;`. The factor scales farm investment (`AU_IB_AG`, `J:3215`, `J:3500`, `J:3665`),
rest-of-economy demand (`AU_REST_DEM`, `J:3665`) and farm inventories (`AU_IV_FARM`, `J:3554`); all three are exogenous (`J:2199`, `:2200`,
`:2232`). Farm output scales with effective labour INCLUDING the NAIRU term: `J:3704` `AU_Q_AG = exp(AU_ELS_L + AU_YHAT_AG_GAP + AU_QADJ_AG);`.
`auspac_baseline.m:1066` fills the reference from efficiency plus labour supply only.
So on the standing long-run arm `eps_ustar_A` (`auspac/probes/lr_probe.m:101`, `AU_UBAR` -1 pp, permanent: effective labour +1.038 %)
farm output rises and the three demand levels do not. That is the case row XN fixed for the efficiency and labour-supply arms
(disclosure 97(a)); the NAIRU arm was left out. Size: about 1 % of three small items [inferred; not measured]. The class shock `eps_ustar`
is the AR(0.97) deviation (`J:3590`), where the omission decays.
The paper's wording ("grows with effective labour") is wrong as the reviewer says.
Action (low): either the paper says "efficiency and trend labour supply", or the factor reads `AU_ELS_L`. Test: joint
`AU_GSC = au_gsc_on*(AU_ELS_L-X_AU_GSCREF)` together with `auspac_baseline.m:1066` adding `log(1 - AU_UBAR/100)` on its own projection;
read the eighteen R0 long-run arms. Predicted: only the `eps_ustar_A` rows move (exports and the real exchange rate towards the
proportional outcome), and the `eps_ustar` class cells by less than the move thresholds.

## 60. CES intercept and the input ratio — PAPER-ONLY (low)

[stated] `au_ces_gamma_l` is outside the bracket (`J:3479`, `J:3509`), as the reviewer says. The normalisation is in the DATA:
`build_dbase.m:853` `au_ces_gamma = AU_YER(ibase)/AU_K(ibase);` and `:859-861` efficiency is the CES residual at actual inputs,
`el = ((AU_YER/au_ces_gamma).^xi - alpha_nm*AU_K.^xi)/(1 - alpha_nm)`, so at the base quarter (2012Q3, `supply_construction_report.txt:63`,
gamma 0.0846) actual effective labour equals capital exactly. Potential uses TREND efficiency and trend labour (`:885`), so `log K - ELS`
at the base quarter is near zero but not exactly zero [inferred; the size is the efficiency residual and labour gap at 2012Q3, not read].
The non-mining CES shifts its argument by `au_ces_kl0_nm = log(AU_KB_NM/AU_K)` at the same quarter (`:911`, -0.8506), so its capital
elasticity there is 0.35 (row 11.27). One line for the paper: gamma = Y/K at the base quarter and efficiency defined as the CES residual
together make K = effective labour there; gamma alone does not.

## 91. Reported NAIRU and the HP-trend effective NAIRU — PAPER-ONLY (low)

[stated] `J:3593` `AU_UBAR_EFF = AU_USTAR_GAP+AU_UBAR;` `J:3596` `AU_NAIRU_REP = AU_USTAR_GAP+au_u_star_ss;` (no equation reads
`AU_NAIRU_REP`). History: `AU_UBAR` is the two-sided HP(1e5) trend of the unemployment rate on 1978Q1 on (`build_dbase.m:500`); at 2026Q2 it
is 4.19 against an actual 4.45 (`supply_construction_report.txt`). Projection: `AU_UBAR` is exogenous, excluded from the trend drivers
(`auspac_baseline.m:35-38`) and held at its launch value (`:156`, `X0 = repmat(Xterm(last).data, T, 1)`) [the hold is inferred from those
two lines; not traced through every later override]. So the effective NAIRU on the projection is the launch HP value, about 4.2, and the
reported series is anchored at 4.5: the two differ by about 0.3 pp in level. The end-point of a two-sided filter at launch is comment 141's
subject (another area).

## 165. Scaling of the unemployment gap — PAPER-ONLY (low)

[stated] `J:3488` `AU_U_GAP = 100*(1-AU_UBAR_EFF/100)*(1-exp(AU_N_LEVEL-au_phi_lfp*AU_LFP_GAP))+res_AU_U_GAP;` exact, with both factors
visible; `AU_N_LEVEL = log(AU_N)-AU_NSTAR_L` (`J:3572`) and `AU_LFP_GAP` are fractions (`J:3575` bridges `AU_U_GAP(-1)/100`). The model is
right; the first-order line in the paper drops `100*(1-ubar/100)`, as the reviewer says.

## 219. Okun-NAIRU degeneracy — PAPER-ONLY (low)

[stated] The only record is `auspac/data/supply_construction_report.txt:17-22`: an Okun construction with (rho, omega) chosen for the
smoothest NAIRU collapsed onto u* = u (gap sd 0.33 pp). That is one specification's fixed point, not a general result, so the reviewer's
objection to the paper's "no independent content" stands. The experiment's script is not in the tree [searched by name; unverified].
The model uses the HP trend; nothing in the model depends on the claim.

## 255. Cyclical public hiring lowers market potential — TEST-NEEDED on a ruled design (high)

[stated] `J:3509` market potential reads `AU_ELS_L+au_gm_on*(AU_NSTAR_MKT_L(-1)-AU_NSTAR_L(-1)-X_AU_NMSREF)`, and
`J:3845` `AU_NSTAR_MKT_L = log(exp(AU_NSTAR_L) - AU_N_M - AU_N_NMK - AU_N_AG);` reads ACTUAL heads of the other sectors. `au_gm_on = 1`.
So a public-hiring shock lowers market potential a quarter later, however much unemployment there is. True of the model.
A second channel the reviewer did not see: the market hours TARGET reads the same object, `J:2924` `AU_L_O = ...+au_hrs_scale*AU_LSTAR_MKT_L(-1)`
with `J:3833` `AU_LSTAR_MKT_L = AU_NSTAR_MKT_L + AU_HRS_TR_L + AU_HMKT_REL_L;`. Public hiring lowers the market sector's hours target one
for one in heads, closed at 0.3 a quarter (register line 729: after `eps_g` the hours trend falls 0.4 to 0.6 % as non-market employment
rises 0.8 to 1.3 %).
Ruling: row GM, register §1.-1170, R435, disclosure 69(b). Measured at landing, with rows 1.7b and GN in the same batch (D1L1 against
C1F1): government spending CPI +0.50 / +0.48 / +0.47 pp (was +0.39 / +0.37 / +0.37) and the policy rate +0.37 / +0.35 / +0.35
(was +0.25 / +0.26 / +0.25), both moved PAST their comparator bands.
What the reviewer adds: (i) row GM's share alone on the current build; (ii) the argument that hires out of the unemployed are not labour
taken from the market sector. The ruling did not have (ii).
Action: Tier D `DEV_SET="au_gm_on=0"`, read `eps_g` (the reference pass already runs with the switch off, `auspac_baseline.m:1104`). [superseded] (trial settings, or the record before this review, joint 547db798bba7)
Predicted: CPI and policy-rate peaks fall back towards +0.39 / +0.25; the unemployment trough is little changed. A slack-dependent form
(subtract only the part of other-sector heads above their trend) is a design row, after the read.

## 135. Identification of `au_gn_rho` — PAPER-ONLY (low)

[stated] `J:3650` `AU_NLEAF_NMK = au_n_q_nmk*(...)+au_gn_on*(1-au_n_q_nmk)*(AU_NMK_XS(-1)-X_AU_NMKXREF)+AU_NADJ_NMK;` the term is zero on
history, as the reviewer infers, so the model equation cannot identify 0.95. The grid was a separate single-equation fit on the
UNCENTRED smoothed output (register §1.-1170, line 1509: scratch `nmk_explore.m`, `nmk_explore2.m`; elasticity 0.96 on the 0.95-smoothed
output, t 13.5; sum of squares 0.02756 at 0.95, 0.03348 at 0.93, 0.02764 at 0.97). The scratch scripts are not in the tree [searched],
so the measurement is a pointer [unverified]. Note 0.95 against 0.97 differ by 0.3 % in the sum of squares: the smoothing is weakly
identified above 0.95.

## 312. Non-market employment and government purchases — PAPER-ONLY (low)

[stated] The non-market sector is industries O + P + Q (`data/build_sector_va_panel.m:58`: public administration and safety, education,
health care and social assistance), private providers included. `AU_N_NMK` is heads in those industries, not public payrolls. The
reviewer is right; disclosure 15's "public-sector hiring" has the same looseness.

## 317. Relative hours in the target gap — PAPER-ONLY (low)

[stated] Target `J:2924` reads `AU_LSTAR_MKT_L(-1)` and the host's distance is `AU_L_TARGET(-1)-log(AU_L_MKT(-1))` (`J:2921`), so the
target side carries `AU_HMKT_REL_L(-2)` and the actual side `AU_HMKT_REL_L(-1)` (`J:3827`, `J:3833`). On history the gap keeps the
one-quarter change in relative hours (and of trend hours); on the projection the series is held at launch and it cancels. The estimation
residual absorbs it; no simulation property depends on it.

## 330. Employment timing and impact productivity — TEST-NEEDED, a read (medium)

[stated] `J:3578` hours per worker respond to the AGGREGATE gap in the quarter at `au_alpha_h_y = 0.0913`; `J:2921` market total hours
respond in the quarter to the market gap at `au_l_ygap_sr + au_l_dy = -0.0396 + 0.2314 = 0.19`; heads are the residual (`J:3827`).
So at quarter 1 heads move by about 0.19 x the market gap less 0.09 x the aggregate gap: heads move in the same quarter and by about as
much as hours per worker [inferred from the coefficients]. "Hours per worker move first and heads follow" is disclosure 2's sentence,
written at row SP.C (2026-10-13), before R375 (target reads output at t), review rows 3.1 and 3.4. It may be stale.
GDP per hour (`J:3839`) rising on impact after a demand shock does follow, since total hours move by a fraction of output [inferred].
Action: no model change. Read `AU_H_GAP`, `log(AU_N_MKT)`, `AU_L_MKT`, `AU_YPH_L` at Q1 to Q8 on `eps_i`, `eps_c`, `eps_g` from the null
Tier D run; correct disclosure 2 and the paper if heads move at Q1.

## 121. Hours host and the MCE unemployment peak — TEST-NEEDED (medium)

[stated] The hybrid regime keeps the belief expectation in the hours host (`consumption_joint_hyb.mod:2772`, identical to R0) and its
unemployment peak equals R0's (paper: +0.12 against +0.20 in MCE). So the difference is created by the real hosts' forward recursions,
not by forward financial markets. Which host is not established: MCE changes the hours expectation (`JM:3469`), drops its
growth-neutrality term (comment 57), changes the hat law's form (`JM:2809`, reference `X_AU_YGAPREF`) and changes the market gap the host
reads through the other hosts.
Action: (a) an accounting read with no new solve: on the existing R0 and MCE `eps_i` paths, split `diff(log(AU_L_MKT))` into its terms
(error correction, lags, `au_l_ygap_sr`/`au_l_dy` on the market gap, and `PE_MCE_AU_L_MKT` against `pe_l_o + gn + pe_l_hat`).
(b) a counterfactual: generate the MCE file with `AU_L_MKT` left out of the forward hosts (it keeps `pe_l_o`, the R0 growth term and
`pe_l_hat`), all other hosts forward, and solve `eps_i`. That is a diagnostic switch in `auspac/model/build_joint_mce.m` (as
`AUSPAC_MC7_ONLY` is), so it runs in a clone, not through `DEV_PATCH`. Predicted: most of the +0.08 pp difference goes with the hours
host [inferred; this is the paper's claim, untested].

## 195. Hours block, coefficient policy — DESIGN-CHOICE-RULED (low)

[stated] `auspac/blocks/employment_block_report.txt:24-25,45,54`: `au_ecm_pac_l = 0.30` CALIBRATED (review row 3.4, §1.-1169; native
0.157, t 1.53); `au_l_pac_L1 = 0.40` CALIBRATED (R379, §1.-1076; conditional estimate 0.445, t 3.74); `au_l_dy = 0.2314` HELD at the
heads host's value by the set rule (R214, R195; conditional estimate 0.327, t 1.96 as printed, two decimals only);
`auspac/blocks/supply_block_report.txt:94`: `au_alpha_h_y = 0.0913` CALIBRATED at the data's own point estimate, t 1.93 (R353, §1.-1046;
the retired 0.50 rejected at t -8.65). Disclosure 35 records the alternatives tested (lag 0, R377; the ex-2020-21 set, R378, a wall).
The reviewer's reading of the facts is right and adds no test. 0.40 against 0.445 is inside one standard error (0.445/3.74 = 0.12).
A lag change alters the minted loadings, so it is a screen row, not Tier D. `au_l_dy` is outside the PAC sum: `DEV_SET="au_l_dy=0.327"` [superseded] (trial settings, or the record before this review, joint 547db798bba7)
is a valid Tier D read if wanted.

## 150. World demand and potential, direct and indirect — PAPER-ONLY (low)

[stated] Direct leg: `J:3506` `AU_WDR_CAP = au_rho_wdrcap*AU_WDR_CAP(-1)+(1-au_rho_wdrcap)*AU_WDR_DD_BAR;` the exogenous reference, not
`AU_WDR_DD`, so a world-demand shock does not enter. Indirect legs exist: `J:3509` reads actual `AU_KB_NM` and the market share of trend
heads (other sectors' actual heads); aggregate potential `J:3479` reads `AU_K`, mining capital included. So "no spillover to domestic
potential" is a statement about the direct leg only. The sizes are a read of `AU_QN_NM_L` and `AU_YSTAR_L` on the `eps_wdr` path.

## 158. World-demand capacity leg, history against shocks — DESIGN-CHOICE-RULED, test added (medium)

[stated] History: `build_dbase.m:806` `AU_WDR_DD_BAR = AU_WDR_DD;` and `:807-811` the capacity state smooths ACTUAL world demand at 0.9;
market potential's history carries 0.24 x that (`:913-916`). Shocks: the reference is held (`:803-805`), so the state does not move.
The asymmetry the reviewer describes is real: the market gap's history nets smoothed world demand out of slack, and the simulated gap
after a world-demand shock does not. Ruling: row N4.2 (R80, §1.-518) introduced the reference for the exchange-rate leg; the capacity
law reads the same reference (`auspac/blocks/supply.mod:620`). I found no ruling that decides the capacity leg on its own merits
[searched the register and disclosures for the capacity leg; none found].
Action: Tier D one-equation edit, `J:3506`: `...+(1-au_rho_wdrcap)*AU_WDR_DD_BAR;` to `...+(1-au_rho_wdrcap)*AU_WDR_DD;` (zero on the
no-shock path, where the two are equal [inferred from `:803-805`]). Read `eps_wdr`. Predicted: market potential rises 0.24 % per 1 % of
world demand with a ten-quarter mean lag, so the market gap, CPI and the policy rate respond less after about a year; GDP little changed
early. If the cells move by less than the thresholds the asymmetry is immaterial and can be disclosed in a line.

## 63. Baseline term in the backward market-gap input — PAPER-ONLY (low)

[stated] `J:2918` (hours, `pe_l_hat`) and the business-investment line read
`AU_YHAT_NM(-1)+au_inv_y_on*(AU_YHAT_NM_DEM(-1)/au_w_qn_nm-AU_YHAT_NM(-1)-X_AU_GNMREF)`, and `auspac_baseline.m:1236-1238` fills
`X_AU_GNMREF` with the no-shock path of `AU_YHAT_NM_DEM/au_w_qn_nm - AU_YHAT_NM`, a quarter earlier. So in levels the input on the
no-shock path is the demand-growth state `AU_YHAT_NM(-1)`, and in deviations it is the level market gap. The reviewer's reading is exact.
`au_inv_y_on` is one switch for both hosts (`J:2442`), so switching it is not an investment-only test. Also [stated]: the hours TREND
component `pe_l_o` (`J:2915`) reads plain `AU_YHAT_NM(-1)` but its loading is 0, so nothing is lost there.

## 269. Netting non-market output — PAPER-ONLY (low)

[stated] `J:2519` `AU_HH_YPOT = exp(AU_YSTAR_L)*(1-phi_fo_w_qn_m*(...));` no government term (R217, §1.-816/-817, disclosure 23).
The retired form subtracted 0.577 x CURRENT G, so a temporary G rise gave a temporary loss, not a permanent one; R217's stated grounds
were the reference models' form and the size of the crowding-out it carried (-0.549 against -0.121 at Q15), not permanence. The paper's
"permanent income loss" is not supported by the record; the reviewer is right.

## 333. When the discrepancy is zero — PAPER-ONLY (low)

[stated] `AU_SD` is exogenous (`J:2233`); history is the ABS wedge less the tax law (`auspac/data/build_sector_layer.m:290`,
`sd = wedge - tls`); the projection sets it to zero and moves the launch discrepancy into the market level (`auspac_baseline.m:1019-1043`).
"Zero on every path" should read "zero on every projection".

## 29. Historical chain-volume reconciliation — EMPIRICAL-CHECK-NEEDED (medium)

[stated] `data/build_sector_va_panel.m:59` `S.q_market = S.q_gva - S.q_mining - S.q_ag - S.q_nonmarket - S.q_dwellings;   % RESIDUAL`
and `:18-19` "the residual absorbs that non-additivity". No independently chain-linked market aggregate is used. The GDP-level identity
(GDP = GVA + taxes + discrepancy) is asserted under 1 % of GDP on 1993Q2 on (`:66-69`; 2.28 % in 1975). The non-additivity that matters
here, total GVA less the sum of ALL published industry volumes, is not measured anywhere I found.
The market deflator's denominator is the same residual: `data/build_industry_deflators_q.py:126`, and `:15` "the volume residual carries
the..." non-additivity; the numerator is benchmarked to its own financial-year totals (`:132-134`).
The model's identity `J:3692` subtracts demand-determined non-market output too (`AU_Q_NMK`, `J:3617`, `J:3698`): the paper's
"supply-determined" description of the subtracted sectors is wrong, as the reviewer says.
On history the level of the market gap is absorbed by the add-factor `AU_QADJ_NM` (`J:3695`), but a time-varying non-additivity is in the
market volume's growth, hence in the gap and in the measured markup.
Action: one data read, no MATLAB solve: from the raw ABS 5206 industry table, total GVA less the sum of the published industry chain
volumes, 1993Q2 to 2026Q2, as a share of the market residual; its level, its drift, and its correlation with the mining relative price.
If it is under about 0.2 % of market value added away from the reference year, disclose it in a line.

## 120. Scope of the match to ABS sector accounts — PAPER-ONLY (low)

[stated] Disclosures 28 and 53 already say it: sector nominal value added equals the ABS 5204 FINANCIAL-YEAR benchmarks to 1e-3; within the
year it is Denton-interpolated on indicators (the domestic-demand deflator for market, government consumption deflator and CPI rents for
non-market and dwellings); the last four quarters are extrapolated (`data/build_industry_deflators_q.py:127-138`). The paper's
"reproduces ABS current-price value added on history" is too broad; the model's data are as the disclosures describe.
