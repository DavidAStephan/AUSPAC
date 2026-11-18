# Programme A3, group CL: consumption's short-run legs, the hours output leg, the real wage in labour demand, the cash-flow legs, the wealth-income leg

<!-- model-sha1: 124cabfbb2df2dee114436db1dadc4d7e4f70f5f | repo-head: 609bb05 | flags:  | written: 2026-11-17 -->

Design spec (no MATLAB was run; every number below that is not quoted from a file is arithmetic, marked `[inferred]`). Findings: audit 3 item 7
(A1 F1), item 9 (A1 F2), the consumption part of item 12 (C F1), A1 F3 and A1 F5 (`evidence/audit3/`). Ruling R448 (§1.-1184): test and fix all.
Joint read: `auspac/model/consumption_joint.mod`, hash `124cabfbb2df` [stated: `git hash-object`]; values from `model_facts.py` (FRESH) [stated].
Reference texts: the page-tagged extractions of `references/wp736.pdf`, `FR-BDF-update.pdf`, `ecb-base.pdf`, `ecb-mc.pdf`; page = PDF file page.

Deliverables (all under `tools/a3/`, all validated as stated in each section): `dev_patch_cl_f7.py`, `dev_patch_cl_lmkt.py`, `dev_patch_cl_rw.py`
(run on a scratch copy of the joint, exit 0, diffs below); `cl_arm_paths.m` + `cl_ws_run.sh` (a path probe with free arms, incl. the new wage
arm; DRAFTS, not run); `cl_csv_exact.py` (the exact-control read of two dev-panel CSVs; smoke-tested on synthetic CSVs); `cl_consumption_t0.m`,
`cl_hours_rw_t0.m` (data tests; DRAFTS, not run). `$T` below = `research/model_build/programmes/close_out_2026-11-13/tools/a3`, `$WS` = `~/AUSPAC_devws`.

---------------------------------------------------------------------------------------------------------------------------------------------------
## F7. Consumption's short-run legs read gaps whose trend steps (audit item 7, A1 F1)

**F7.1 Finding.** Host, joint `:2349-2350` `[name='AU_HH_COR']` [stated]:
`diff(log(AU_HH_COR)) = au_ecm_pac_consumption*(AU_HH_TARGET(-1)-log(AU_HH_COR(-1))) + au_hh_cor_pac_L1*diff(log(AU_HH_COR(-1))) + b3_c*AU_Y_GAP + alpha_c_wb*diff(AU_WT_H_REAL_GAP(-1)) + au_c_dsr*(AU_DSR_GAP-AU_DSR_GAP(-1)) + au_c_dep*(AU_DEP_INC_GAP-AU_DEP_INC_GAP(-1)) + au_c_trwb*(AU_TR_H_REAL_GAP(-1)-AU_TR_H_REAL_GAP(-2)) + pe_ocor + GN*diff(AU_HH_OCOR_L(-1)) + au_c_tw_i*pe_i_gap + au_c_tw_pi*pe_pi_gap + au_c_tw_yh*pe_yh + res`
(each difference written as two additive terms in the file). Block source `auspac/blocks/consumption.mod:799` (`b3_c*AU_Y_GAP`), `:802` (the wage leg).
Live: `alpha_c_wb` 0.18 PORTED (archive `au_pac.mod:4103`, "FR-BDF-update WP1044: Dlog real (wages+transfers) replaced the output-gap RoT proxy"; production's
P5 pass 0.10 -> 0.18, t_NW 2.27, register line 9436); `b3_c` 0.08 CALIBRATED (R380, `consumption.m:97-101`); EC 0.12 CALIBRATED (SP.D4, R223); L1 0.01 PORTED [stated].
The objects, joint `:3186-3187`, `:2361-2362`, `:3252-3256` [stated]:
`AU_WT_H_REAL_GAP = AU_WB_L + au_alpha_wth_payg*AU_TAU_PAYG_GAP(-1) + res_AU_WT_H` (`au_alpha_wth_payg` -0.4; source `fiscal.mod:873`);
`AU_WB_L = log(AU_HH_DIR) - AU_NSTAR_L - AU_EFF_L - AU_LSUP_L + AU_NSUP_L - au_wb_l_launch` (source `consumption.mod:780`);
`AU_NSTAR_L = AU_NSUP_L + log(1-AU_UBAR_EFF/100)`, so **`AU_WB_L = log(AU_HH_DIR) - AU_ELS_L - const`** with `AU_ELS_L = log(1-AU_UBAR_EFF/100)+AU_EFF_L+AU_LSUP_L`
(efficient labour supply) [stated: algebra on the two lines]. `AU_UBAR_EFF = AU_USTAR_GAP + AU_UBAR`; `AU_USTAR_GAP` is an AR on its own residual;
`AU_EFF_L`, `AU_LSUP_L`, `AU_NSUP_L`, `AU_UBAR`, `AU_G_QNM` are varexo [stated]. So **`AU_ELS_L` moves on no endogenous variable**. `AU_Y_GAP = log(AU_YER) - AU_YSTAR_L`
(`:3450`); `AU_YSTAR_L` is the CES on `AU_ELS_L` and `AU_K` (`:3258`), so it steps with `AU_ELS_L` and also moves with capital (endogenous) [stated].

**What steps on each LR-probe arm** (`lr_probe.m:98-102`; quarter 1 = the step) [stated objects; sizes inferred]:

| arm | exogenous moved | step in `AU_ELS_L` | other trend objects in the legs | actual `AU_HH_DIR` on impact |
|---|---|---|---|---|
| eps_pop_bar_B | POP_L, NSUP_L, LSUP_L +0.01 | +0.010 | YSTAR_L +theta_L*0.01 (capital fixed) | heads: NMK/M/AG follow a 4-q average of NSTAR (row 3.3), market heads = hours/trend hours per head: ~0 |
| eps_part_bar | NSUP_L, LSUP_L +0.01 | +0.010 | as above | as above |
| eps_hours_bar | LSUP_L +0.01 | +0.010 | as above; trend hours per head (`AU_HRS_TR_L`, `AU_PROD_LAB`) +0.01 | market heads FALL ~1 % at fixed hours, so measured COE falls [inferred] |
| eps_ustar_A | UBAR -1 pp | +0.0104..0.0105 (= -log of the ratio of (1-u/100), u* about 4-5 %) | as above | ~0 |
| eps_eff_bar | EFF_L +0.01 | +0.010 | `AU_PROD_LAB` +0.01, so the wage takes `au_w_prod_sr` 0.86 of it in quarter 1 | W +0.86 % at Q1, so the WT step nets to about -0.14 % [inferred] |

The wage leg reads `diff(AU_WT_H_REAL_GAP(-1))`, so at Q2 it adds `0.18*(-0.010)` = -0.18 % to consumption growth on four of the five arms although
no income fell. `AU_TAU_PAYG_GAP` (reads `AU_Y_GAP(-1)` at 0.05) adds a second-order echo (0.18*0.4*0.05*theta_L*1 % ~ 0.0002, negligible) [inferred].
The output-gap leg adds `b3_c*(y_t - theta_L*0.01)` EVERY quarter while actual output y_t catches up. Class table (record) [stated,
`auspac/probes/class_table_report.txt`]: eps_pop_bar B consumption LEAD R0 -0.2697 @Q2, HY -0.2700 @Q2, MCE (PF) +0.3714 @Q5; eps_ustar A R0
-0.2877 @Q2, HY -0.2881, PF +0.3410 @Q5; eps_eff_bar R0 +0.2569 @Q6 (no early dip printed). Decomposition at Q2 [inferred, illustrative path
y = 0.08, 0.15 % at Q1-Q2, theta_L ~ 0.6 assumed]: wage leg -0.18, gap leg 0.08*((0.08-0.6)+(0.15-0.6)) = -0.078, sum -0.26 against the printed -0.27.

**F7.2 History.** No register or disclosure record of this mechanism [stated: grep of `AU_WB_L`, `AU_WT_H_REAL_GAP`, `alpha_c_wb` in the register
and `DISCLOSURES.txt`]. Bearing on it: R231 (§1.-836) put the after-tax object `AU_WT_H_REAL_GAP` in the leg; IG7a (§1.-568) the income account
at consumption prices; SP.D2 (§1.-818; `evidence/sp_d/sp_d_pacnls.txt:48-49,93-94`): the wage leg 0.182 (t 1.24) full, 0.045 (t 0.68, **t vs 0.18
-2.07**) ex-2020/21; cons_htm_tier0 (2026-10-30, `evidence/cons_opt1/cons_htm_tier0.txt`): 0.187 (t 1.22) full, 0.130 (t 1.20) ex-2020-21.
`b3_c`: **R236** (§1.-845, "no change, disclose") and its bars (§1.-844: the estimated 0.267 failed eps_i consumption -0.996 vs bar -0.35..-0.15,
eps_i GDP, eps_g GDP 1.528); **R380** (§1.-1079, supersedes R236 for this leg): IV ex-2020-21 0.165 (t 1.28), OLS 0.216; the IV point failed D2'
(§1.-1080, MCE commodity consumption 5.1x the band, fiscal consumption 2x FR-BDF); 0.08 landed (§1.-1082, "Land 0.08"); disclosures 38 and 47.
Memory note `feedback_check_closed_rulings_before_calibrating.md` [read]: b3_c had a closed ruling; this spec does NOT re-set its value.

**F7.3 Reference forms.** FR-BDF 2019 eq. 61 (wp736 p. 59): `+beta2*Delta(y-hat_t)`, the change of the output gap, beta2 0.26 (s.e. 0.11), the
rule-of-thumb term. FR-BDF 2026 eq. 35 (FR-BDF-update p. 46; Table 3.5.2 p. 47): `+beta2*[Delta log(W_H,t + TG_H,t) - p^AT_VC,t - y~_t]`, beta2
0.32 (s.e. 0.10), with **y~_t = "Hodrick-Prescott trend of output growth"** (notation table p. 45); the text (p. 46): "the replacement of an output
growth term with the sum of wage income and government transfers" -- FR-BDF 2026 has NO output-gap leg. ECB-BASE eq. 7 (ecb-base p. 16; Table D.1
p. 96): `+theta*Delta(yh^L_t + yh^T_t)`, actual labour-plus-transfer income growth, theta 0.361, with (1-theta) on the PAC part, so it is
growth-neutral by weights. None subtracts the change of a level trend: the subtracted trend growth is smooth (HP) or absent.

**F7.4 Proposed fix.** (a) PREFERRED, the wage-and-transfer leg on actual real labour-income growth less trend growth that does not carry a step:
`alpha_c_wb*[diff(AU_WT_H_REAL_GAP(-1)) + au_cwg_on*(diff(AU_ELS_L(-1)) - X_AU_DELSREF(-1))]`
`= alpha_c_wb*[diff(log AU_HH_DIR(-1)) - X_AU_DELSREF(-1) + au_alpha_wth_payg*diff(AU_TAU_PAYG_GAP(-2)) + diff(res_AU_WT_H(-1))]` when au_cwg_on = 1,
with `X_AU_DELSREF` = diff(AU_ELS_L) on history and the no-shock path's diff(AU_ELS_L) on the projection. Both sides are log differences (FRACTION),
no bridge. The transfer leg (`au_c_trwb`, `AU_TR_H_REAL_GAP`) has no ELS term and needs nothing [stated: `:3189-3190`].
**Path-neutral by construction**: on history and on the no-shock path the added term is exactly zero, so history, the inverted residuals, the
estimates and the no-shock path are bit-identical [inferred from the algebra]. **Control**: on every temporary arm (eps_i, eps_c, eps_g, eps_s,
eps_tp, eps_pQ_nm, eps_pibar_au, eps_tot_perm, eps_wdr) `AU_ELS_L` is identical on the shocked and the no-shock path (it reads only exogenous
variables), so the leg and EVERY cell of those arms are EXACTLY unchanged in the landing form [inferred, stated premise].
Landing: a text patch in `auspac/model/apply_review_rows.m` (the gap-form idiom of rows CT/A1/TR: switch `au_cwg_on`, `X_AU_DELSREF` declared under
varexo, filled on history in `apply_review_rows.m` and on the projection in `auspac/parity/auspac_baseline.m` by adding `au_cwg_on` to the
all-gates-off reference pass `gnm` (`auspac_baseline.m:1084-1110`); `build_joint_pf.m` picks it up through `apply_review_rows.m`). No re-estimation
(alpha_c_wb is ported, not estimated, and the regressor is unchanged on history). Simpler equivalent: reference the LEVEL (`X_AU_ELSREF` = the
no-shock `AU_ELS_L`, term `diff(AU_ELS_L(-1)) - diff(X_AU_ELSREF(-1))`).
**Tier D form** (no reference exogenous can be added in the dev tier): `X_AU_DELSREF(-1)` -> `AU_G_QNM(-1)/100` (%/q -> fraction, the visible /100).
AU_G_QNM is varexo, identical on shocked and no-shock paths, so the DEVIATIONS equal the landing form's; under `auspac_baseline`'s 'bgp' de-drift
(`:792-803`) AU_G_QNM = g_EFF + g_LSUP = 100*diff(AU_ELS_L) on the projection except while AU_USTAR_GAP decays and at Q1 (which reads history,
where AU_G_QNM is 0.75), so the no-shock path shifts slightly and the R0 cells of temporary arms can differ only at print precision through
nonlinearity [inferred].
(b) The output-gap leg, algebra for a potential step s = theta_L*0.01 at Q1, actual output deviation y_t, contribution to the consumption LEVEL
(growth host, before the EC's 0.12/q pull-back) [inferred]:

| form | Q1 | Q2 | Q3 | Q4 | cumulative level by Q4 | temporary arms |
|---|---|---|---|---|---|---|
| keep `b3_c*AU_Y_GAP` | b(y1-s) | b(y2-s) | b(y3-s) | b(y4-s) | b*(sum y - 4s): illustrative -0.13 % | the record |
| `b3_c*diff(AU_Y_GAP)` (FR-BDF 2019) | b(y1-s) | b*dy2 | b*dy3 | b*dy4 | b*(y4-s): illustrative -0.024 % | change: a different spec on every arm |
| `b3_c*(dlog YER - AU_G_QNM/100)` | b*y1 | b*dy2 | b*dy3 | b*dy4 | +b*y4: illustrative +0.024 % | change (YSTAR_L moves with K, so not even eps_i is exact) |
| strip `b3_c = 0` (FR-BDF 2026) | 0 | 0 | 0 | 0 | 0 | change: R380's 0.08 reverses |

(illustrative: b = 0.08, s = 0.6 %, y = 0.08/0.15/0.23/0.30 %.) A trend-neutral LEVEL gap (Y_GAP + YSTAR_L - its no-shock path) is REJECTED:
on a permanent supply arm output ends 1 % above the no-shock potential, so the leg adds b*0.01 to consumption growth forever and consumption
settles b*0.01/0.12 = 0.67 % off target -- a long-run neutrality failure [inferred]. **Recommendation: KEEP the gap leg's form (`b3_c*AU_Y_GAP`)
and fix the wage leg only**; the gap leg's residual dip (about -0.08 % at Q2 on population, -0.13 % cumulated to Q4 before the EC) is a genuine
negative output gap the leg reads as lost income, and changing its form touches R380/R236 (every temporary arm moves). Put the diff/growth forms
and b3_c = 0 to the principal as an option with their Tier D results attached (memory: a ruling question touching a closed ruling carries its test).

**F7.5 Tier D.** Patch `$T/dev_patch_cl_f7.py` (env `CL_F7_WAGE` 1/0, `CL_F7_GAP` keep/diff/growth; b3_c by DEV_SET). Validated on a copy:
exit 0 for (1,keep), (0,keep), (0,diff), (1,growth); a bad value exits 1. Diff (default) [stated]:
`> au_cl_wg_on` (parameters) / `> au_cl_wg_on = 1;` (before `model;`) / host: `+b3_c*AU_Y_GAP+alpha_c_wb*(diff(AU_WT_H_REAL_GAP(-1))+au_cl_wg_on*(diff(AU_ELS_L(-1))-AU_G_QNM(-1)/100))+`
(gap=diff: `+b3_c*diff(AU_Y_GAP)+`; gap=growth: `+b3_c*(diff(log(AU_YER))-AU_G_QNM/100)+`). No new term contains `pe_` (build_joint_mce.m:143 drops such terms).
```
LR="DEV_LR_ARMS=eps_pop_bar_B,eps_part_bar,eps_hours_bar,eps_ustar_A,eps_eff_bar"
env DEV_MCE=1 $LR CL_F7_WAGE=0 DEV_PATCH=$T/dev_patch_cl_f7.py zsh auspac/run_dev.sh CLF7N          # NULL: the patch text at switch 0
env DEV_MCE=1 $LR CL_F7_WAGE=1 DEV_PATCH=$T/dev_patch_cl_f7.py zsh auspac/run_dev.sh CLF7W          # the fix
env DEV_MCE=1 $LR CL_F7_GAP=diff   DEV_PATCH=$T/dev_patch_cl_f7.py zsh auspac/run_dev.sh CLF7WD     # option: + gap on its change
env DEV_MCE=1 $LR CL_F7_GAP=growth DEV_PATCH=$T/dev_patch_cl_f7.py zsh auspac/run_dev.sh CLF7WG     # option: + output growth
env DEV_MCE=1 $LR DEV_SET="b3_c=0" DEV_PATCH=$T/dev_patch_cl_f7.py zsh auspac/run_dev.sh CLF7W0     # option: + strip (FR-BDF 2026)
python3 $T/cl_csv_exact.py $WS/devcache/record_124cabfbb2df_R200_M100_R0MCE_all.csv <CLF7W ..._v1.csv>   # the exact control
A="eps_pop_bar:AU_POP_L+AU_NSUP_L+AU_LSUP_L:0.01:level;eps_part_bar:AU_NSUP_L+AU_LSUP_L:0.01:level;eps_hours_bar:AU_LSUP_L:0.01:level;eps_ustar:AU_UBAR:-1:level;eps_eff_bar:AU_EFF_L:0.01:level;eps_i:res_AU_I_GAP+res_bs_i_gap:0.25:res;eps_g:res_AU_G:0.043798265:res"
env CL_PATCH=$T/dev_patch_cl_f7.py CLA_REGIMES=R0,MCE CLA_ARMS="$A" CLA_VARS="log:AU_HH_COR,x100:AU_WT_H_REAL_GAP,log:AU_HH_DIR,x100:AU_ELS_L,x100:AU_Y_GAP,log:AU_YER,AU_U" zsh $T/cl_ws_run.sh CLF7P
```
**Read.** (i) CLF7N: `DEV PANEL DIFF: 0 sign, 0 move` and `cl_csv_exact` max|diff| <= 1e-5 on every arm; else the harness, not the fix, is wrong: stop.
(ii) CLF7W, exact control: eps_i, eps_c, eps_g, eps_s, eps_tp, eps_pQ_nm, eps_pibar_au, eps_tot_perm, eps_wdr max|diff| <= 1e-5 in R0 and MCE
(`cl_csv_exact.py`); any larger = something endogenous reaches `AU_ELS_L` or the no-shock shift is not negligible: STOP and dump. (iii) the trend
arms (CLF7P, Q1-Q5): R0 consumption at Q2 on population from -0.27 to about -0.09 (the gap leg's part) and on NAIRU from -0.29 to about -0.10;
`x100:AU_WT_H_REAL_GAP` still steps (the object is unchanged), `log:AU_HH_DIR` shows actual income; MCE moves up by about the same at Q2 [inferred];
eps_eff_bar moves by about +0.025 at Q2; eps_hours_bar shows a real income fall from the head count (not this fix's business; report it).
(iv) LR mini: no LR row moves (the leg is transitory) [inferred]. **Reject the fix** if (ii) fails or if any trend-arm consumption at Q1-Q4
moves the wrong way (more negative). Options CLF7WD/WG/W0: read eps_i consumption (bar -0.35..-0.15), eps_i GDP, eps_g GDP (<= 1.25) and D2'
(eps_tot_perm MCE consumption) -- R236/R380's tests -- before offering any to the principal.

**F7.6 Data.** Not needed for the landing form (history unchanged). `cl_consumption_t0.m` PART B sizes the candidate forms in the host frame (dBIC,
t) as information for the option question. **F7.7 Risks.** W3e: the host's own roots do not depend on an exogenous term [inferred], but read the
consumption host's late roots (0.986 on the record) in the workspace test. HY: not in Tier D; the HY arms run the backward host, so R0's read
carries over [inferred]; confirm on the light battery.

---------------------------------------------------------------------------------------------------------------------------------------------------
## F3. The hours host's short-run output leg reads the aggregate gap (A1 F3)

**F3.1 Finding.** Joint `:2724-2725` `[name='AU_L_MKT']` [stated]: `diff(log(AU_L_MKT)) = au_ecm_pac_l*(AU_L_TARGET(-1)-log(AU_L_MKT(-1))) + ... +
au_l_hat_w*pe_l_hat + au_l_ygap_sr*AU_YHAT_NM_DEM + au_l_dy*diff(AU_Y_GAP) + res`; source `employment.mod:338-339`. `au_l_dy` 0.23136 HELD
(SP.C1 v2 set rule; native 1.472, t 2.71; conditional ex-2020-21 0.273, t 1.72; `employment_block_report.txt:45,50,53-54`) [stated]. The target
reads the MARKET gap since row 3.1: `AU_L_HAT = 0.743*AU_L_HAT(-1) + ((AU_YHAT_NM_DEM - 0.743*AU_YHAT_NM_DEM(-1))/au_w_qn_nm + au_n_rw*AU_RW_L(-1)) + AU_DPOP_BAR(-1) + res`
(`:2742-2743`), `AU_YHAT_NM_DEM = au_w_qn_nm*(log AU_Q_NM - AU_QN_NM_L - AU_QADJ_NM)` (`:3474-3475`), `au_w_qn_nm` 0.583 [stated].
**F3.2 History.** DP5 (R142, §1.-683): the leg on market GVA growth; SP.C1 v3 (§1.-811/-812): moved to `diff(AU_Y_GAP)` because output GROWTH
broke the efficiency and markup signs ("supply-neutral"); row 3.1 (§1.-1169, disclosure 68(b)) moved the target only; disclosure 46: "a likely cause
... market hours read the AGGREGATE output gap, including the government output whose hiring the non-market block already counts" [stated].
**F3.3 Reference.** FR-BDF 2019 eq. 56 (p. 54; Table 4.5.6 p. 55): `+beta4*Delta(q-hat_t)`, the market-branches VA gap, 0.15 (s.e. 0.03); FR-BDF
2026 eq. 30 (p. 42): 0.13 (0.03) [stated].
**F3.4 Fix.** PREFERRED (`agg`): `au_l_dy*diff(AU_YHAT_NM_DEM)` -- the market gap's contribution to the aggregate gap: a market-only shock moves the
leg as before, the government's own output drops out; per unit of the market gap the loading is 0.2314*0.583 = 0.135, inside FR-BDF's 0.13-0.15
[inferred arithmetic]. Alternative (`unit`): `au_l_dy*diff(AU_YHAT_NM_DEM)/au_w_qn_nm`, 0.2314 per unit (1.72x the market-shock response).
Both FRACTION class; `/au_w_qn_nm` is a share, not a unit bridge. Both are gaps, so SP.C1 v3's supply-neutrality is kept [inferred]; both still
carry a potential step once (`AU_QN_NM_L` steps with `AU_ELS_L`, `:3288`), as `diff(AU_Y_GAP)` does. The no-shock path moves (a different object);
the landing form edits `employment.mod:339` and re-runs the block (the set rule re-prints the native estimate on the new regressor; `au_l_dy` stays
HELD unless the set rule passes), re-mint through the pilot.
**F3.5 Tier D.** `$T/dev_patch_cl_lmkt.py` (env `CL_LMKT_FORM` agg/unit/none). Validated: exit 0 for all three; diff `au_l_dy*diff(AU_Y_GAP)` ->
`au_l_dy*diff(AU_YHAT_NM_DEM)` (agg) / `.../au_w_qn_nm` (unit) / unchanged (none) [stated].
```
env DEV_MCE=1 DEV_PATHS=$WS/auspac/ledger/logs/CLLM_paths.txt DEV_PATCH=$T/dev_patch_cl_lmkt.py zsh auspac/run_dev.sh CLLM
env DEV_MCE=1 CL_LMKT_FORM=unit DEV_PATCH=$T/dev_patch_cl_lmkt.py zsh auspac/run_dev.sh CLLMU
env CL_PATCH=$T/dev_patch_cl_lmkt.py CLA_REGIMES=R0,MCE CLA_ARMS="eps_g:res_AU_G:0.043798265:res;eps_i:res_AU_I_GAP+res_bs_i_gap:0.25:res" \
    CLA_VARS="log:AU_L_MKT,AU_U,x100:AU_Y_GAP,x100:AU_YHAT_NM_DEM,log:AU_YER" zsh $T/cl_ws_run.sh CLLMP
```
**Read.** eps_g: R0 hours at Q1 from +0.236 % to about +0.10 % (agg: 0.2314 x the market part of the Q1 gap move, 0.43 of +1.02 %) [inferred];
unemployment: record R0 -0.4429 @Q5 (band -0.44..-0.19, OUTSIDE by 0.003), MCE -0.5096 @Q2, Q1 LEAD R0 -0.3238 [stated]; expect R0 about 0.04-0.05 pp
less negative at Q1 (A1's estimate) and the peak inside the band [inferred]. Controls: eps_i unemployment (record R0 +0.069, below the band
0.11..0.22) about unchanged under agg, larger under unit; eps_eff_bar and eps_pQ_nm unemployment SIGNS as the record (SP.C1 v3's failure mode).
**Reject** if eps_eff_bar or eps_pQ_nm flips sign, or the eps_g peak does not move toward the band. **F3.6 Data.** The block's own print after
the edit (native and conditional au_l_dy on the new regressor). **F3.7 Risks.** W1/W3e on the hours host (EC 0.30, roots modulus 0.66) in the
workspace test; LR rows unaffected (a difference term) [inferred].

---------------------------------------------------------------------------------------------------------------------------------------------------
## F9. The real wage has no live reader in labour demand (audit item 9, A1 F2)

**F9.1 Finding.** `AU_L_HAT` carries `au_n_rw*AU_RW_L(-1)` with `au_n_rw` = 0 (`:2293`, "REVIEW ROW 3.2a (R434, §1.-1168): the real-wage leg OFF.
Since ROW WP3 AU_RW_L is minus the MARKUP gap, so the leg hired into a cost push") [stated]; `AU_RW_L = AU_PQ_O - log(AU_PQ_NM)` (`:2967-2968`),
`AU_PQ_O = res + log(AU_W) + au_pq_c0 - AU_PROD_LAB - au_kd_on*AU_KDEEP(-1)` (`:2757-2758`; c0 7.7557, kd_on 1), `AU_PROD_LAB = AU_EFF_L + AU_LSUP_L
- AU_NSUP_L` (`:3264`). So AU_RW_L = log W - log PQ_NM - e - h + c0 - capital deepening: FR-BDF's efficient real wage net of deepening; FRACTION
class (differences of logs) [stated]. The siblings on the wage side are also zero: `au_ecm_pac_w` 0, `au_w_rw_gap` 0 (`AU_W`, `:2964-2965`).
`AU_W_O` is read by nothing (A1's reader sweep). No class arm shocks `res_AU_W` [stated: `class_table_report.txt` ARM lines, `dev_panel.m:18-33`].
**F9.2 History, each zero with its reason.** Disclosure 60 (WP3, R421-R425, §1.-1151..-1156): "The wage equation's real-wage level and change
corrections are REMOVED (au_ecm_pac_w = 0, au_w_rw_gap = 0) ... one real-wage relation is enforced once, on the price side, as in FR-BDF and EMMA";
the data DID support the wage-side correction ("0.125, t -3.4"), dropped by the ruling; price-ULC not cointegrated (ADF -2.48/-2.88). Disclosure 67(e)
(row 3.2a, R434): "The hiring target's real-wage leg is off (au_n_rw = 0): a cost push now RAISES unemployment (+0.04/+0.06/+0.04 pp; it was
-0.26/-0.30/-0.25), at the cost of a smaller unemployment response to the policy rate (+0.063/+0.105/+0.067 pp per 100 bp, BELOW the class band
0.11-0.22 in all three; +0.088/+0.128/+0.090 before)". Disclosure 68(b) (row 3.1): "the relative factor-price leg stays off (au_n_rw = 0; a wage-side
leg vanishes identically under markup-over-unit-labour-cost pricing, and with it on unemployment FELL after a tightening)"; §1.-1169: "tested and
rejected at Tier D (unemployment fell after a tightening, -0.10 pp)". Earlier: N1.14/N1.14b (§1.-500, register `:2809`): `au_n_rw =
-au_ces_sigma*(1-au_n_hat_rho)`, -0.1379, long run -0.537; review L1 (`REVIEW_AND_FIX_PLAN.md:111`): the leg was also the source of the second
unemployment lobe (disclosure 16). Ported `a_n_rw` -0.0159 on a /100 object (`employment.m:316`) [stated]. `au_ces_sigma` 0.5366 is the archive's
`sigma_nm` (`build_dbase.m:841`), IMPOSED in the supply block [stated].
**F9.3 Reference.** FR-BDF 2019 eq. 55 (p. 54) and 2026 eq. 29 (p. 41): `n*_S = b0 + q - e - h - sigma*(w~ - pQ - e - h)`, sigma 0.53 estimated
in the investment/CES step and imposed (2026: "the only estimated parameter ... is the constant"), contemporaneous level in the TARGET. ECB-BASE
eq. 42 (p. 32) and ECB-MC eq. 34 (p. 44): `n* = mc + log(1-alpha) + y - w`, unit elasticity. ECB-BASE eq. 45 (p. 35) adds a wage gap to the wage
Phillips curve (A1: 0.50) [stated]. In FR-BDF the price target is also a markup over unit labour cost, so FR-BDF's employment also reads the
realised markup gap: row 3.2a's objection (hiring into a cost push) is a property of the reference form too [inferred].
**F9.4 Design.** (i) **A wage arm**: `eps_w = res_AU_W` +0.01 in quarter 1 (`kind=res`), R0 and MCE, through `cl_arm_paths.m` (dev_panel's machinery;
`res_AU_W` is mapped in MCE by `pf_map_auspac.m:33` unless in `pf_x_drop.m`, which lists only the two wedge references [stated]). `DEV_CERTS` cannot
take it: `run_dev.sh:72` fixes `DEV_IMPULSES` to the record's class table, whose ARM lines have no wage arm [stated]. Since WP3 the wage level is
I(1) and the price closes the real wage at the price EC 0.05, so +1 % wage raises AU_RW_L about +1 % at Q1, half-life about 14 q [inferred].
(ii) **The data test** `cl_hours_rw_t0.m` (block frame; rule below). (iii) **Tier D** `$T/dev_patch_cl_rw.py`: `CL_RW_FORM=hat` (default) sets
`au_n_rw = -sigma*(1-au_l_hat_rho)` = -0.5366*0.257 = **-0.1379062** (long run -sigma; the record's referenced slot, `build_joint_mce.m:407-408`
references it against X_AU_RWREF) -- equivalent to `DEV_SET="au_n_rw=-0.1379062"`; `CL_RW_FORM=target` adds `+au_cl_rwt*AU_RW_L` to `AU_L_TARGET` [superseded] (a design-time test setting, not the model's value)
(FR-BDF's contemporaneous form, au_cl_rwt = -sigma, not referenced in MCE: its no-shock path moves); `CL_RW_SIGMA` (an estimate) and `CL_RW_SCALE`
(0 = null). Sign and units are ASSERTED from the equations' text (W enters AU_PQ_O with +, PQ_NM with -; both sides logs). Validated: exit 0 for
hat, hat x0, target, target at 0.30; diff (hat) `au_n_rw = 0;` -> `au_n_rw = -0.1379062;`; (target) `> au_cl_rwt`, `> au_cl_rwt = -0.5366;`,
`AU_L_TARGET =  AU_L_O+AU_L_HAT*au_l_hat_w+au_cl_rwt*AU_RW_L;` [stated]. R0's companion is not re-minted (pe_l_hat as at au_n_rw = 0).
**F9.5 Commands and reads.**
```
W="eps_w:res_AU_W:0.01:res"; V="log:AU_W,log:AU_PQ_NM,x100:AU_RW_L,log:AU_L_MKT,x100:AU_L_TARGET,AU_U,lsh,log:AU_YER,log:AU_HH_COR,AU_I_GAP"
env CL_SET="au_n_rw=-0.1379062" CLA_REGIMES=R0,MCE CLA_ARMS="$W" CLA_VARS="$V" zsh $T/cl_ws_run.sh CLW1           # record vs the hat leg, wage arm   # [superseded] a design-time test setting, not the model's value
env CL_PATCH=$T/dev_patch_cl_rw.py CL_RW_FORM=target CLA_REGIMES=R0,MCE CLA_ARMS="$W" CLA_VARS="$V" zsh $T/cl_ws_run.sh CLW2
env DEV_MCE=1 DEV_SET="au_n_rw=-0.1379062" zsh auspac/run_dev.sh CLRWH                                          # every class arm   # [superseded] a design-time test setting, not the model's value
env DEV_MCE=1 CL_RW_FORM=target DEV_PATCH=$T/dev_patch_cl_rw.py zsh auspac/run_dev.sh CLRWT
```
Read on the wage arm: the record shows hours moving only through demand (the rate response); with the leg, market hours below the record by up
to about 0.5 x AU_RW_L's deviation in the long run (hat form slower, target form faster), unemployment up, the labour share's rise smaller [inferred].
Read on the class panel the costs row 3.2a named: eps_pQ_nm unemployment SIGN (with the leg it fell, -0.26 pp, on the 3.2a record), eps_i
unemployment (with the leg +0.088 vs +0.063 then; band 0.11..0.22), eps_s's second lobe (disclosure 16). The principal decides between FR-BDF's
property (hiring into a cost push) and the current zero; this spec does not pre-judge it. **F9.6 Data rule** (`cl_hours_rw_t0.m` header, stated
before the run): Part 3(a) ex-2020-21 on the model's AU_RW_L (else rwA): (1) beta < 0 and |t vs 0| >= 1.96 -> the leg at the ESTIMATE (never the anchor
against a significant estimate); (2) |t vs 0| and |t vs -0.5366| both < 1.96 -> not identified, the theory anchor may be IMPOSED (a ruling; reopens
3.2a); (3) |t vs anchor| >= 1.96 with t vs 0 insignificant, or beta > 0 significant -> closed by measurement, disclose. Tested against the ANCHOR as
well as zero (memory note `feedback_test_against_the_anchor.md`). Parts 1-2 (FR-BDF eq. 29 in levels; DOLS; ADF) are cointegration diagnostics.
Run: `cd auspac/blocks && $AUSPAC_MATLAB -batch "addpath('<abs $T>'); cl_hours_rw_t0"` (reads a COPY of dbase_updated; writes `evidence/a3/cl_hours_rw_t0.txt`).
**F9.7 Risks.** The hat form re-opens 3.2a's cost-push sign; the target form's MCE no-shock path moves with the no-shock real wage (relres refusals
possible at T 100); W3e on the hours host; LR: the supply arms' real wage ends -0.053..-0.061 from its required level (disclosure 67) and a real-wage
leg would carry that into hours [inferred]: read the LR mini's eps_eff_bar/eps_hours_bar rows.

---------------------------------------------------------------------------------------------------------------------------------------------------
## F12c. Consumption's debt-service and deposit legs (audit item 12, consumption part; C F1)

**F12.1 Finding.** In the host (`:2350`; source `consumption.mod:828-829`): `au_c_dsr*(AU_DSR_GAP - AU_DSR_GAP(-1))`, `au_c_dep*(AU_DEP_INC_GAP -
AU_DEP_INC_GAP(-1))`, live -0.001006 and +0.0005, PORTED: `= alpha_DSR/100, alpha_dep/100` (`consumption.mod:284-285`), archive `au_pac.mod:4090`
"(insig, right-signed)" and `:4102` "(>0; savers' cash-flow MPC < borrowers')" (a calibration) [stated]. Both gaps PERCENT class (`AU_DSR_GAP`,
`:3207-3208`; `AU_DEP_INC_GAP`, `:3165-3166`) [stated]. The host's speed moved 0.2006 -> 0.12 (SP.D4, R223). Size (C's partial simulation, not a run):
-0.046 % of the -0.20 % trough at Q5 per +100 bp, positive after Q15 [inferred by C].
**F12.2 History.** SP.D2 (§1.-818): "the wage-bill, debt-service and deposit legs insignificant"; at the optimum full -0.02619 (t -0.89) / +0.04337
(t +0.67), ex-2020/21 -0.01405 (t -1.57) / +0.02234 (t +1.14) [stated, `sp_d_pacnls.txt:51-52,96-97`]; cons_htm_tier0 (2026-10-30): full +0.00143
(t +0.11) / +0.00159 (t +0.06), ex-2020-21 +0.00337 (t +0.47) / -0.00025 (t -0.02) [stated]. Neither identified in any earlier read; dsr wrong-signed
in the second. **F12.3 Reference.** No debt-service or deposit-income leg in FR-BDF 2019 eq. 61, FR-BDF 2026 eq. 35 or ECB-BASE eq. 7 (ECB-BASE's
x_t is a lending-rate SPREAD, -0.003) [stated, p. 59 / p. 46 / p. 16 and D.1].
**F12.4 Fix.** Data first (`cl_consumption_t0.m` PART A). Rule (header, before the run): governing = C0 (five legs free + constant) ex-2020Q1-2021Q4
with dummies; KEEP a loading at its estimate iff |t vs 0| >= 1.96 under BOTH OLS and NW(4) AND theory sign (dsr < 0, dep > 0); else set to 0 and
disclose with both samples. Landing if zeroed: `consumption.m` sets `port.au_c_dsr = 0; port.au_c_dep = 0` with a comment and the measurement
(the IMPOSED-zero idiom of `provenance_pin.txt` rows, e.g. FC2), pilot; the no-shock path moves through the legs' history contribution (a level
shift at launch), so it goes through the pilot and recalibration, not gap form [inferred].
**F12.5 Tier D.**
```
env DEV_MCE=1 DEV_SET="au_c_dsr=0,au_c_dep=0" DEV_CERTS=eps_i,eps_tp,eps_c,eps_g,eps_s DEV_PATHS=$WS/auspac/ledger/logs/CLF12_paths.txt zsh auspac/run_dev.sh CLF12
env CL_SET="au_c_dsr=0,au_c_dep=0" CLA_REGIMES=R0,MCE CLA_ARMS="eps_i:res_AU_I_GAP+res_bs_i_gap:0.25:res;eps_tp:res_AU_TP:0.25:res" \
    CLA_Q="1 2 3 4 5 6 8 10 12 15 16 18 20 24 30 40" CLA_VARS="log:AU_HH_COR,AU_DSR_GAP,AU_DEP_INC_GAP,log:AU_YER" zsh $T/cl_ws_run.sh CLF12P
```
(eps_tp = `res_AU_TP`, kind res, 0.25 = the pin file's first `100bp term-prem eps_tp: i_10y` Q1, exactly as `dev_panel.m:28-30` and
`shock_defs.m:102-103` define it [stated].) DEV_PATHS' grid has Q4/Q6/Q16/Q20/Q24, not Q5/Q15 (`dev_panel.m:91`), hence CLF12P. **Read**: eps_i consumption at Q5 (record trough R0 -0.2065 @Q10, MCE -0.2358
@Q8; band -0.30..-0.12) less negative by up to about 0.05 at Q5, and slightly lower from Q15 on [inferred]; GDP and the trough inside the band.
**The consumption host's W3e roots are NOT read in Tier D** (no PF walls): the forward walls must be read in the workspace test before landing.
**F12.6 Risks.** Small; a trough moving out of the band (-0.12 edge) is a comparator, disclosed, not a wall.

---------------------------------------------------------------------------------------------------------------------------------------------------
## F5. The housing-wealth leg nets household income (A1 F5)

**F5.1 Finding and algebra.** `AU_HH_TARGET = AU_PV_YH + AU_HH_OCOR_L + ... + au_c_w*AU_WEALTH_GAP(-1) - ...` (`:2364-2365`); `AU_WEALTH_GAP =
(1-rho)*(au_kappa_ph*AU_PH_GAP(-1) + au_kappa_ihq*(...) - au_kappa_nwy*(AU_YH_DIS_REP(-1) - X_AU_YHREF(-1) + (pC-pQ)(-2)/100 - X_AU_PCREF(-1)) -
au_kappa_debt*AU_D2Y_GAP(-1) + au_kappa_fw*AU_FWSTOCK_GAP(-1)) + rho*lag + res` (`:3213-3214`; source `fiscal.mod:975`, the income term inserted by
`apply_income_ratio_gap.m:17`); au_c_w 0.1 (CALIBRATED at the t 0.74 estimate, row NW), au_kappa_ph = au_kappa_nwy = 0.6887 (DERIVED, ABS 5232 T35
share), rho 0, kappa_ihq 0 [stated]. The house price: `AU_PH_GAP = AU_DLN_PH + AU_PH_GAP(-1)`, `AU_DLN_PH` with `au_alpha_ph_y` 0, an EC to
`AU_PH_EQ = -au_theta_uc*AU_UC_TREND(-1) - au_theta_stamp*AU_TAU_STAMP_GAP(-1)` (`:2703-2707`): no income term [stated]. So a permanent +x in
household income relative to its reference changes the target by x*(1 - 0.1*0.6887) = 0.931x once the PV has converged: the target under-responds
by 0.0689x [inferred arithmetic]. YH_DIS_REP is income over the efficient-labour trend, so the effect is on arms that raise income RELATIVE to
trend (eps_tot_perm, eps_wdr); on eps_eff_bar the income term returns toward zero and acts in transition only [inferred].
**F5.2 History.** Row NW (R405, §1.-1123/-1124), disclosure 50: "housing over nominal income (net of the no-shock income reference and the
consumer-to-VA price)"; the weight not identified (t 0.74) [stated]. The consequence: no record found [stated: grep].
**F5.3 Reference.** ECB-BASE eq. 5 (p. 16): `c* = eta0 + etaT*eyh^T + etaP*eyh^P + etaD*hw^D + etaL*eyh^L`, weights sum to 1 by construction,
etaD 0.078 (Table D.1 p. 96); eq. 63-64 (p. 44): the house-price target `rp^H* = alpha + beta1*yh - beta1*kh + beta3*uc`, i.e. house prices follow
income per housing stock [stated]. AUSPAC's ratio form IS the weights-sum-to-one form (0.931 on income, 0.0689 on housing); what AUSPAC lacks is
ECB-BASE's income term in the house-price target [inferred].
**F5.4 Recommendation: DISCLOSE now; the reference-form fix belongs to the house-price block.** Stripping the income term (`au_kappa_nwy = 0`) makes [superseded] (a design-time test setting, not the model's value)
the target homogeneous only while house prices ignore income; with an ECB-BASE eq. 64 house-price target it would over-weight income (1.069). The
fix in the reference form is an income-per-housing-stock term in `AU_PH_EQ` with its own data test (dwelling block frame), which interacts with the
open house-price loading menu (memory: the principal's) -- a separate row. **Tier D strip (sizing only):**
`env DEV_MCE=1 DEV_SET="au_kappa_nwy=0" DEV_LR_ARMS=eps_eff_bar,eps_tot_perm,eps_wdr_perm,eps_pop_bar_B zsh auspac/run_dev.sh CLF5S` [superseded] (a design-time test setting, not the model's value)
Read: MCE/R0 consumption on eps_eff_bar (the audit's +0.957 beside GDP +1.028), eps_tot_perm (D2' already NOT MET at +0.95/+0.83/+0.91 vs 0.72: the
strip RAISES it [inferred]), eps_wdr, eps_i (the income offset goes, so the monetary consumption fall deepens slightly [inferred]); LR mini consumption
rows against `lr_pin.txt`. If the strip moves long-run consumption by >= 0.05 on any arm, file the ECB-BASE eq. 64 row; otherwise the disclosure closes it.

---------------------------------------------------------------------------------------------------------------------------------------------------
## Data tests: how to run, and what each needs

`cl_consumption_t0.m`: CWD = `auspac/model` of the dev workspace synced to the record (control C-H asserts the host text, so a variant joint stops
it): `cd $WS/auspac/model && $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); addpath('<abs $T>'); cl_consumption_t0"`, token `CL CONSUMPTION T0:
DONE`, report `evidence/a3/cl_consumption_t0.txt`. Frame and controls as SP.D2 / cons_htm_tier0 (rebuilt pe_* at the record h; a constant because
auspac_baseline's ROW BL1b shifts the target's history by its add-factor). `cl_hours_rw_t0.m`: CWD = `auspac/blocks` (reads a COPY of
`dbase_updated.mat`; uses AU_PROD_LAB or EFF+LSUP-NSUP and AU_RW_L if present; the target T0 is REBUILT in the live form, AU_LSTAR_MKT_L(-1) +
market gap, because the dbase's AU_L_HAT history is the block's Okun-forced one, `employment.m:133`; every other input asserted). Neither changes anything.

## Risks across the group
W3e (consumption host 0.986, dwelling 0.989 on the record) is NOT in Tier D: F7, F12 and F5 touch the consumption host or its target, F3/F9 the hours
host; read the forward walls in the workspace test. W2 (8.4e-3 vs 1e-2): F9 moves prices only through demand [inferred]. LR rows: F7 and F3 change
transitory terms (none expected); F9 and F5 can move LR rows (read the mini). Check SEC S3 (global efficiency 0.85..1.15): F9's leg changes hours on
eps_eff_wdr through the real wage [inferred]. HY is not in Tier D for any of these.

## 15-line summary
1. F7 fix (wage leg): `alpha_c_wb*(diff(AU_WT_H_REAL_GAP(-1)) + diff(AU_ELS_L(-1)) - X_AU_DELSREF(-1))`, gap form, path-neutral; Tier D proxy AU_G_QNM(-1)/100.
2. F7 command: `env DEV_MCE=1 DEV_LR_ARMS=eps_pop_bar_B,eps_part_bar,eps_hours_bar,eps_ustar_A,eps_eff_bar DEV_PATCH=$T/dev_patch_cl_f7.py zsh auspac/run_dev.sh CLF7W` (+ null CL_F7_WAGE=0, + cl_ws_run.sh CLF7P).
3. F7 rule: temporary arms max|diff| <= 1e-5 (cl_csv_exact.py) else STOP; population/NAIRU Q2 consumption from -0.27/-0.29 toward -0.1; keep the gap leg's form (R380), offer diff/growth/strip with their tests.
4. F3 fix: `au_l_dy*diff(AU_YHAT_NM_DEM)` (0.135 per unit of the market gap, FR-BDF 0.13-0.15); `unit` form as the alternative.
5. F3 command: `env DEV_MCE=1 DEV_PATCH=$T/dev_patch_cl_lmkt.py zsh auspac/run_dev.sh CLLM` (+ CLLMU, + cl_ws_run.sh CLLMP for hours at Q1).
6. F3 rule: eps_g unemployment peak (R0 -0.443, edge -0.44) moves inside; eps_eff_bar/eps_pQ_nm signs unchanged; else reject.
7. F9 (i) wage arm `eps_w = res_AU_W +0.01` via cl_arm_paths.m / cl_ws_run.sh (dev panel cannot take it); (iii) hat leg au_n_rw = -0.1379062 or target form -0.5366. [superseded] (a design-time test setting, not the model's value)
8. F9 commands: `cl_ws_run.sh CLW1` (CL_SET au_n_rw), `CLW2` (target form), `run_dev.sh CLRWH` / `CLRWT` on every class arm.
9. F9 (ii) data: cl_hours_rw_t0.m, Part 3(a) ex-2020-21; estimate if beta<0 & |t|>=1.96; anchor -0.5366 may be imposed (ruling) if neither 0 nor anchor rejected; else closed.
10. F9 decision is the principal's: FR-BDF's form hires into a cost push (row 3.2a's reason); the Tier D cost-push, monetary and lobe cells go with the question.
11. F12 data: cl_consumption_t0.m PART A, C0 ex-2020-21; keep a loading iff |t|>=1.96 (OLS and NW) with the theory sign, else 0 and disclose (earlier reads: all |t| < 1.6).
12. F12 command: `env DEV_MCE=1 DEV_SET="au_c_dsr=0,au_c_dep=0" DEV_CERTS=eps_i,eps_tp,eps_c,eps_g,eps_s zsh auspac/run_dev.sh CLF12` + cl_ws_run.sh CLF12P (Q5, Q15+).
13. F12 read: eps_i consumption Q5 less negative by up to ~0.05, later slightly lower; W3e only in the workspace test.
14. F5: target loses 0.0689 x a permanent income-to-trend rise (0.1 x 0.6887); ECB-BASE's weights sum to 1 too but its house price follows income (eq. 64).
15. F5: DISCLOSE; size with `env DEV_MCE=1 DEV_SET="au_kappa_nwy=0" zsh auspac/run_dev.sh CLF5S`; >= 0.05 LR move on any arm files an eq.-64 house-price row. [superseded] (a design-time test setting, not the model's value)
