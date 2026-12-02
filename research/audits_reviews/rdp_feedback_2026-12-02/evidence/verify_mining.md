<!-- model-sha1: 547db798bba715a568f42edc3f393555f5fa09b0 | repo-head: 39a2efe | flags:  | written: 2026-12-02 -->

# Verification of the external review against the model: mining, commodity prices, oil and fuel, resource exports, the farm stock

Read-only. No MATLAB was run. Model of record: `auspac/model/consumption_joint.mod`, joint 547db798bba7 (`model_facts.py --check`: FRESH).
Line numbers `:NNNN` are lines of that file unless another file is named. `[stated]` = read in code, a block report or a run log;
`[inferred]` = my arithmetic or reasoning from stated numbers. Two small data reads were made in Python on files under `data/`
(marked "my read"); they are not AUSPAC artefacts and should be repeated in the block's own frame before they are quoted.

Comments covered: 58, 66, 98, 103, 109, 114, 179, 191, 242, 194, 208, 221, 277, 302, 303, 265, 295, 314.

## Summary

| n | title | verdict | importance for the model |
|---|---|---|---|
| 58 | Conflicting evidence on the mining speed | EMPIRICAL-CHECK-NEEDED | medium |
| 66 | Mining coefficients below the adoption threshold | DESIGN-CHOICE-RULED | low |
| 98 | Oil and fuel tied to the bulk commodity index | TEST-NEEDED | high |
| 103 | Wage spill-over subtracts trend growth twice | PAPER-ONLY | low |
| 109 | Which commodity innovation drives the impact results | PAPER-ONLY | low |
| 114 | Resource export target against realised shipments | PAPER-ONLY | low |
| 179 | Mining deflator's accounting elasticity | PAPER-ONLY | low |
| 191 | Linearised capital law leaves K/I unpinned | DESIGN-CHOICE-RULED (new argument, measured small) | low |
| 242 | Linearised capital law uses the balanced-path I/K | TEST-NEEDED | medium |
| 194 | Live target and backward forecast conflated | PAPER-ONLY | low |
| 208 | Farm stock runs down independently of shipments | DESIGN-CHOICE-RULED | low |
| 221 | Zero commodity drift against a significant estimate | EMPIRICAL-CHECK-NEEDED | medium |
| 277 | Mining price elasticity and China coefficient | PAPER-ONLY | low |
| 302 | Mining utilisation reads only the US gap | DESIGN-CHOICE-RULED | low |
| 303 | How mining output reaches GDP | PAPER-ONLY | low |
| 265 | Indirect effects on resource exports | PAPER-ONLY (a read would add the split) | low |
| 295 | "Ignore" overstated for R0 mining | PAPER-ONLY | low |
| 314 | Rees, Smith and Hall's mining response | TEST-NEEDED (a read, no edit) | low |

No comment in this area is a MODEL-DEFECT. Two tests are worth a Tier D run (98, 242) and two empirical reads are owed (58, 221).

---

## 58. Conflicting evidence on the mining adjustment speed — EMPIRICAL-CHECK-NEEDED (medium)

**What the model does.** `au_ecm_pac_mining = 0.03` (`:1476`), held, in `diff(log(AU_IB_M)) = au_ecm_pac_mining*(AU_IB_M_O(-1)-log(AU_IB_M(-1)))+...` (`:2606`) [stated].
The hold is `AUSPAC_MK`, default `'0.03'`, `auspac/blocks/mining.m:468-490` [stated].

**The two diagnostics, side by side** [stated, from the artefacts named]:

| | native NLS (block report) | profile (TR2 Tier 0) |
|---|---|---|
| artefact | `auspac/blocks/mining_block_report.txt` ("ANCHOR TEST au_ecm_pac_mining") | `research/model_build/programmes/close_out_2026-11-13/evidence/a3/tr2/tr_pac_t0_mining.txt` |
| sample | 1996Q2..2026Q2, T 121 | 1996Q2..2026Q2, T 121 |
| estimator | Dynare `pac.estimate.nls`, annealing, all four coefficients free | grid of 38 speeds x 24 own lags, the expectation re-minted at every point, short-run legs concentrated out by OLS |
| point | 0.0000, s.e. 0.0017 | optimum 0.020 (no trend), 0.050 (linear + kink 2011Q3) |
| test of 0.03 | Wald t -17.28 | likelihood ratio 0.3 (no trend); 2.1 to 3.6 at the record point; 3.84 is the 5 % value |
| 95 % set | not printed | 0.002..0.050, lower end is THE GRID EDGE |

So the reviewer's questions have answers in the record: same sample; the profile re-mints the expectation and re-fits the other legs; and the
lower end of the profile set is the grid edge, so the profile does not exclude a speed near zero either (likelihood ratio 1.1 at 0.005).

**What follows** [inferred]. The two statistics cannot both be right. A Wald t of -17.3 implies a likelihood ratio near 300 between 0 and 0.03;
the profile on the same sample gives 0.3 to 1.1 across 0.005..0.03. The Wald standard error (0.0017) is taken at a boundary estimate from a
numerical Hessian and is not credible. The annealing fit is also unstable across vintages: the register's row 1.5 entry (§1.-1169) records a
native speed of 0.0037 (t 2.15) and a Wald t of -15.3; the comment in `mining.m:472-475` quotes an unrestricted OLS of 0.013 (s.e. 0.017);
the report now prints 0.0000. The honest summary is: the data put the speed between about zero and 0.05, reject 0.07 and above
(likelihood ratio 8.0 at 0.07, 19.6 at 0.10, so the reference's 0.1269 is rejected), and do not distinguish 0.03 from 0.005.
"The Australian data dispute 0.03" is not supported; "the data do not identify the speed below 0.05" is.

**Caveat.** The profile was run on 2026-11-22 (joint dcf03cf8483b). The mining host has not changed since, but the exchange-rate legs of the
A$ commodity price have (rows AB, EM, EU, UF, LG, SD, ST), and the target reads that price.

**Action.** One block-frame run (MATLAB, minutes): re-run `tools/a3/tr_pac_t0.m` for mining on the current build with the speed grid extended to
0.0005, and print its likelihood ratio at 0.03 and at the NLS point beside the NLS's own SSR at those two points. If confirmed, the block
report's anchor line for this parameter should print the profile's likelihood ratio in place of the Wald t. No model change.
The standing 14-point flow gap the reviewer mentions is ruled (R495, disclosure 105 (c)); see 191.

## 66. Mining coefficients below the adoption threshold — DESIGN-CHOICE-RULED (low)

**What the model does.** `au_ib_m_pac_L1 = 0.19703` (`:1479`), `au_ib_m_pcom_sr = 0.31460` (`:1480`), `au_ib_m_kgap = 0.05440` (`:1478`), each the [superseded] (trial settings, or the record before this review, joint 547db798bba7)
conditional NLS estimate with the speed held; t 0.90, 1.49, 0.75 (`mining_block_report.txt`, "last NLS t") [stated]. The reference's values
(0.0742, 0.0986, and no stock-gap term) are NOT carried, so the stated adoption rule is not what was applied here [stated: `mining.m:476-490`].

**Ruling.** Review row 1.5, register §1.-1169 (batch R434), disclosure 68: "no shipped leg is significant conditional on the hold ... A calibration,
disclosed as one." The mode `'ported'` exists and was not chosen because the reference's set fits far worse (SSR 0.95 against 0.70, same entry).

**What the reviewer adds.** The inconsistency with the adoption rule as the paper states it. And the record holds a fact the paper does not use:
in the profile's OLS frame the two legs ARE significant at the profile optimum (A$ commodity price change +0.248, t 2.45; capital-stock gap
+0.091, t 4.22; `tr_pac_t0_mining.txt`, "record form") [stated]. The annealing NLS and the concentrated OLS disagree on the t-statistics of the
same legs on the same sample (stock gap 0.75 against 4.22); the same run as in 58 would settle which is reported.

**Optional Tier D** (parameter-only; the own lag is left alone because the minted loadings depend on it):
`DEV_SET="au_ib_m_pcom_sr=0.2484,au_ib_m_kgap=0.0909"` (the profile's values) and `DEV_SET="au_ib_m_pcom_sr=0.0986,au_ib_m_kgap=0"` (the rule's values).
Read the commodity arm: business investment lead (+0.617 % at Q2 in R0 on the record) and peak (+2.42 % at Q55). Predicted: the first raises
damping (peak lower and earlier) and the standing gap rises to about 16 points; the second cuts the Q2 lead to about a third and leaves the
mining cycle lightly damped (R0 long-run rows on the supply arms move at Q200, as Tier D MK1 found before row 1.5) [inferred].

## 98. Oil and fuel prices hard-wired to the bulk commodity index — TEST-NEEDED (high)

**What the model does** [stated].
- `:2690` `AU_P_OIL_USD_L = AU_P_OIL_USD_L(-1)+100*(AU_PCOM_L-AU_PCOM_L(-1))+res_AU_P_OIL_USD_L` (elasticity 1, literal).
- `:2693` `AU_P_FUEL_USD_L = ...+100*(AU_PCOM_L-AU_PCOM_L(-1))*au_beta_fp+...`, `au_beta_fp = 0.9253` (PORTED).
- `:2696` `AU_PCM_F_L = ...+100*au_beta_pcmf_com*(AU_PCOM_L(-1)-AU_PCOM_L(-2))+...`, `au_beta_pcmf_com = 0.1`.
- Fuel is live: `:3092` `AU_P_FUEL_AUD_L = AU_PQ_NM_CYC+100*AU_XUSD_W+AU_S_BAR+AU_S_GAP+AU_P_FUEL_USD_L+au_m9b_lvl`; `:3107` `AU_PI_M_E = ...+AU_P_FUEL_AUD_L-AU_P_FUEL_AUD_L(-1)+...`
  (one for one, same quarter); `:3110`, `:3125`, `:3128` carry it to the CPI energy component (`au_en_omega = 0.3656`, `au_en_rho = 0.1518`, `au_cpi_w_en = 0.07`).
- Oil is zero-loaded: its only reader is `:3134` `AU_P_FOOD_STAR_L = AU_P_QNM_L+au_food_omega*(AU_P_OIL_AUD_L-AU_PQ_NM_CYC)` with `au_food_omega = 0` (R140).
- The manufactures leg cancels in A$ import prices: `:3086` subtracts `(AU_PCM_F_L-AU_PCM_F_L(-1))` from the nominal exchange rate and `:3089` adds it back
  (`AU_PCM_AUD_L = AU_E_L+AU_PCM_F_L`), so it moves only `AU_E_L`, read by the reporting split `AU_PI_AU_TRAD` (`:3053`).
- On history oil and fuel are DATA (real Brent, the ABS 6457 fuel import price in real US$; `mining.m:288-300`, row SP.H5F), the residuals absorb the difference.
  The tie binds on the projection only.

So the reviewer is right that the commodity arm is also a fuel import-price shock; of the three legs named, only fuel reaches the CPI.

**Design, disclosed.** Ported from the reference; disclosure 66 (programme XD, row 1.1, R434): "the oil price and the fuel price follow the OBSERVED
commodity price level".

**What the reviewer adds: the decomposition nobody has run.** By arithmetic on the compiled coefficients [inferred]: on the class arm (+0.10 log, trend and
observed level together, `shock_defs.m:71`) the US$ fuel price rises 9.25 %, the real exchange rate appreciates about 2.2 % on impact, so the A$ fuel
price and the energy import deflator rise about 7.05 % in Q1; the CPI energy component rises 0.848 x 0.3656 x 7.05 = 2.19 pp and headline CPI
0.07 x 2.19 = **+0.15 pp**. The record's Q1 CPI on this arm is **+0.142 pp** (R0; +0.141 MCE, +0.141 HY; `class_table_report.txt`). The fuel leg is
therefore about all of the initial rise; without it Q1 CPI is about zero or slightly negative. Disclosure 66 points the same way: on a trend-only
(news) shock, where the observed price and hence fuel do not move at once, CPI FALLS first (-0.07 pp y/y).

**Is the unit tie supported by data?** My read (Python, `data/foreign_prices_q.csv` on `data/real_commodity_prices_q.csv`, quarterly changes, 1992Q2..2026Q3,
T 137): real Brent on the real commodity index 1.015 (s.e. 0.178, R2 0.19); real fuel import price 1.045 (s.e. 0.156, R2 0.25); 0.99 and 1.03 from
2003; fuel on oil 0.80. The elasticities 1 and 0.9253 are not rejected, with low R2; the RBA index contains energy commodities, so part of the
co-movement is mechanical. [stated as my read, not an AUSPAC artefact]

**Tier D.** `DEV_SET="au_beta_fp=0" zsh auspac/run_dev.sh FUEL0` (R0, about 2.5 min; add `DEV_MCE=1 DEV_CERTS=eps_tot_perm` for MCE), against its null control. [superseded] (trial settings, or the record before this review, joint 547db798bba7)
Read arm `eps_tot_perm`: `cpi_inflation_qtr_pp` at Q1 (record +0.1420 R0), `cpi_inflation_yy_pp` (record -0.2084 at Q11 in R0, +0.1540 at Q2 in MCE),
consumption and GDP. Predicted: Q1 CPI falls to between -0.03 and +0.02 pp; the y/y early rise disappears in all regimes (MCE's signed extreme flips to a
trough); GDP and consumption move by less than 0.02. Control: `DEV_SET="au_beta_pcmf_com=0"` should move no real cell (the leg cancels).

## 103. Mining wage spill-over subtracts trend growth twice — PAPER-ONLY (low)

**What the model does.** `:3161` `...+au_wage_mspill*(diff(log(AU_IB_M))-au_g_km/100-AU_DLN_KM)+res_AU_W` in all three regime files (one hit each in
`consumption_joint.mod`, `_mce.mod`, `_hyb.mod`) [stated]. `AU_DLN_KM` is DE-DRIFTED capital growth (`:2615` `AU_KM_L = au_g_km/100+AU_DLN_KM+AU_KM_L(-1)`), so on any
steady path with investment growing at rate gamma the bracket is gamma - g - (gamma - g) = 0 [inferred]. No double subtraction in the model.
The paper's display (`main_slim.md:4933`) writes the undashed capital growth; it should be the de-drifted one.

**Beside it, already disclosed.** The reporting-only sibling `:3071` `AU_PI_W_M = ...+au_theta_wm*100*(diff(log(AU_IB_M))-AU_DLN_KM)+...` is NOT de-drifted and
carries a constant +0.0007 pp a quarter; it is read by no equation in any regime file (4 name hits each: declaration, residual, tag, law) and the
block source says so (`auspac/blocks/prices.mod:2026-2027`, row RV2.6: "disclosed, not fixed") [stated].

**Action.** None for the model.

## 109. Which commodity innovation drives the impact results — PAPER-ONLY (low)

**What the model does.** The class arm fires BOTH innovations: `auspac/parity/shock_defs.m:71` `{'res_AU_PCOM_BAR','res_AU_PCOM_STEP'}` ("a REALISED rise -- the trend AND
the observed level step together. [superseded] the trend alone (news)"); `class_table_report.txt:29` `ARM eps_tot_perm ... exo={res_AU_PCOM_BAR,res_AU_PCOM_STEP} impulse=0.1`;
`lr_probe.m:145` the same pair at log(1.10) [stated]. Laws: `:2627` trend random walk; `:2624` observed level closes the gap at `au_lambda_pcom = 0.1` plus the step.
The paper's "rise in the commodity-price trend" under-describes the experiment; the numbers quoted (GDP -0.17 % at Q5, +0.46 / +0.49 / +0.53) are the realised arm's [stated].
Small wrinkle for whoever edits: the class arm's impulse is 0.10 in logs (+10.5 %), the long-run probe's is log(1.10).

## 114. Resource export targets versus realised shipments — PAPER-ONLY (low)

**What the model does** [stated].
- Target `:3197` `AU_X_RES_O = log((AU_Q_M-AU_XR_M*AU_MN_DOM)/(AU_XR_M*au_mn_xres_c))`.
- Shipments `:3191` `diff(log(AU_X_RES)) = diff(AU_X_RES_O(-1))+au_xres_a*(diff(AU_X_RES_O)-diff(AU_X_RES_O(-1)))+au_ecm_xres*AU_X_RES_GAP(-1)+res_AU_X_RES`, `au_xres_a = 0.882`, `au_ecm_xres = 0.722`.
- Buffer `:3212` `AU_BUF_M = AU_Q_M-AU_XR_M*(AU_MN_DOM+AU_X_RES*au_mn_xres_c)`, booked in inventories `:3554` and so in GDP(E) `:3665`.

The buffer uses the SAME ratio `AU_XR_M`, the same `AU_MN_DOM` and the same `au_mn_xres_c` as the target: substituting `AU_X_RES = exp(AU_X_RES_O)` gives `AU_BUF_M = 0`
identically [inferred, one line of algebra]. The reviewer's reading is correct in each part: the one-for-one statements hold for the target in mining value-added
units; shipments adjust by their own estimated law; the buffer absorbs the difference along the path. Nothing to change in the model.

## 179. Mining deflator's accounting elasticity — PAPER-ONLY (low)

**What the model does.** `:3113` the mining VA price law with `au_pqm_alpha0 = 1.023674`, `au_pqm_alpha1 = -0.022246`, `au_pqm_rho = 0.2226`, long-run elasticity 1.2882, IMPOSED (row CO5) [stated].
**The inputs the reviewer asks for are in the block report** (`auspac/blocks/prices_block_report.txt:493-498`) [stated]: `au_pxr_wb` 0.902118 (the resource export deflator's
weight on the bulk price, estimated) x S_IO 1.427945 (commodity-priced mining sales outside the division over division value added, ABS 5209 2021-22 Table 5,
`data/io_division_rows.csv`; exports alone 1.134407) = 1.2882. The test is on financial-year slopes: data slope 1.2231 (s.e. 0.0538), restricted law's slope 1.1539, t +1.29, df 28;
the unrestricted pair implies 1.3663. Ruling R436 (PROVISIONAL), disclosure 73 (b).
The reviewer is right that it is a direct sales-price contribution with volumes and intermediate prices held fixed, and that stability across price regimes is not tested.
**Optional empirical read:** the FY slope on two halves of the sample (30 annual points, so low power).

## 191. Linearised mining capital law leaves the capital-investment ratio unpinned — DESIGN-CHOICE-RULED with a new argument, measured small (low)

**What the model does.** `:2639` `AU_DLN_KM = (1-au_delta_k_m-au_g_km/100)*AU_DLN_KM(-1)+(au_delta_k_m+au_g_km/100)*(diff(log(AU_IB_M))-au_g_km/100)+res_AU_DLN_KM`,
`:2615` `AU_KM_L = au_g_km/100+AU_DLN_KM+AU_KM_L(-1)`, `:2618` `AU_KM_TGAP = AU_IB_M_O-AU_KM_L-au_km_tgap_c`, x* = 0.0154 + 0.0055368 = 0.0209368 [stated].

**The reviewer's algebra is right** [inferred]. With the residual zero, `AU_DLN_KM(t) - x*(ib(t) - k(t-1))` (de-drifted logs) is constant along any path, so the resting
log capital-investment ratio is the launch ratio plus (1-x*)/x* = 46.76 times launch de-drifted capital growth. The law's own balanced ratio log(delta+g) is not an attractor.

**Measured on the record** (`research/model_build/programmes/ecbmc_review_fixes_2026-11-29/evidence/MD_mining_gap_read.txt`, R0 no-shock path) [stated numbers, inferred arithmetic]:
`log AU_IB_M - AU_KM_L` is -4.0635 at Q1 and rests at **-3.8891** at Q400; the exact law's value is log(0.020937) - g = **-3.8717**. Resting I/K(-1) is 0.02058 against 0.02094 (0.983 of it).
The prediction from the conserved quantity, r*exp(1-r) with r = launch I/K over x* = 0.8225, is 0.982: it matches. So the gap is a second-order linearisation effect of
a launch 18 % under the benchmark ratio, and it is always one-sided (r*exp(1-r) <= 1).

**Share of the 14-point standing gap** [inferred]: d(flow gap)/d(ib-k) = -kgap/(ec+kgap) = -0.6446. The constant `au_km_tgap_c` (-3.6721, the history mean) against the exact
balanced ratio (-3.8717) accounts for 12.9 points; the launch-set shift (-3.8891 against -3.8717) for **1.1 points**. Check: 0.6446 x (3.8891 - 3.6721) = 13.99, the record's 14.0.
Across vintages the launch part scales with log(r*exp(1-r)): about 1 point at r = 0.82, about 7 at r = 0.6.

**Ruling.** R495 (register §1.-1231, disclosure 105 (c)): the history-mean constant stays and the 14-point gap is accepted. R349 (row SP.DN3) put the ABS-anchored stock on the
linear law with a reported residual. Neither had the launch-dependence argument; it is small on this vintage. The fix, if wanted, is the exact law tested under 242.

## 242. Linearised mining capital law uses a balanced-path investment-capital ratio — TEST-NEEDED (medium)

**What the model does.** As 191: the loading on investment growth is the constant 0.020937 (`:2639`) [stated].
**History is built by the EXACT law.** `auspac/data/build_dbase.m:1163` `AU_KM_ABS = pim_stock_bench(AU_IB_M, delta_k_m, ...)`, `:1982-2008`: `K(t) = (1-d)*K(t-1) + I(t)`, re-anchored at each ABS June
benchmark, `delta_k_m` after the last; `:1175` `AU_DLN_KM = diff(log(AU_KM_ABS)) - g_km/100`; `mining.m:200-206` `AU_KM_L = log(AU_KM_ABS)` [stated]. So the stock changes law at the
hand-over: exact on history, linearised on the projection; the linear law's residual on history has s.d. 0.0011 (`mining.m:67`).

**How far the local ratio is from the benchmark** [inferred from `MD_mining_gap_read.txt`]: I(t)/K(t-1) on the R0 no-shock path is 0.0173 at Q1, 0.0161 at Q4, 0.0152 at Q8, 0.0154 at Q20,
0.0188 at Q40, 0.0218 at Q80, 0.0206 at rest. The fixed loading overstates the exact law's local one by 21 % at Q1, 38 % at Q8, 36 % at Q20, 12 % at Q40 and is within 4 % from Q80.
In level deviations both laws are `khat(t) = (1-a)*khat(t-1) + a*ihat(t)`, with a = 0.0209 in the model and a = I/K in the exact law; the long run is the same (khat = ihat), the
build-up over the first ten years is not. The reviewer's suspicion is true of the model in direction; the size in the commodity arm is not measured.

**Tier D (one-equation edit, `DEV_PATCH`).** Anchor (`consumption_joint.mod:2639`, assert exactly one hit):
`AU_DLN_KM =  (1-au_delta_k_m-au_g_km/100)*AU_DLN_KM(-1)+(au_delta_k_m+au_g_km/100)*(diff(log(AU_IB_M))-au_g_km/100)+res_AU_DLN_KM;`
replace by
`AU_DLN_KM =  log(1-au_delta_k_m+AU_IB_M/exp(AU_KM_L(-1)))-au_g_km/100+res_AU_DLN_KM;`
(`AU_IB_M` and `exp(AU_KM_L)` are both $bn: `build_dbase.m:153`, `:1161`; timing as in `pim_stock_bench`.) Run with `DEV_MCE=1` (the MCE file is generated from the patched joint) and compare with a NULL
patch, not with the record (stale launch calibration moves levels).
Read: arm `eps_tot_perm`, GDP, exports and business investment paths at Q20, Q40, Q80 and their extremes; arm `eps_s`; the R0 long-run arms; on the no-shock path `log AU_IB_M - AU_KM_L` and
`AU_IB_M_O - log AU_IB_M` at Q400.
Predicted [inferred]: no-shock resting ratio -3.871 (from -3.889) and standing gap about 12.9 points (from 14.0); on the commodity arm mining capacity, resource exports and GDP rise more slowly
between Q10 and Q60 (GDP lower by up to a few hundredths of a per cent), long-run values unchanged (+0.46 GDP, +0.86 exports in R0), the Q5 dip unchanged (time to build is four quarters or
more, `:2687`). If confirmed, the exact law also removes the hand-over inconsistency and comment 191 with it. `au_delta_k_m` cannot be used as a `DEV_SET` proxy: `AU_OWN_N` (`:2840`) reads it too.

## 194. Mining's live target and backward forecast are conflated — PAPER-ONLY (low)

**What the model does** [stated]. Live target `:2609` `AU_IB_M_O = res_AU_IB_M_O+au_mining_tar_const+au_ibm_cf_load*AU_CF_IBM_GAP+au_ibm_leff*AU_ELS_L`; `:2612` `AU_CF_IBM_GAP = AU_PCOM_AUD_L*(1-au_s_rent_m)`;
`:3674` `AU_PCOM_AUD_L = AU_PCOM_L + (AU_S_GAP + AU_S_BAR)/100 + AU_XUSD_W`: the A$ price, not the world price. Own-target slot `:2603`:
`h_pac_mining_var_AU_IB_M_O_lag_1*(au_ibm_cf_load*(1-au_s_rent_m)*(AU_PCOM_L(-1)+(AU_S_GAP(-1)+AU_S_BAR(-1))/100+au_theta_feer*AU_FEER_L(-1)+...-au_em_on*AU_SEI_L(-1)/100+...+au_pcib_theta*AU_PCIB_L(-1)))`.
With `:2774` for `AU_S_BAR` the bracket reduces to `AU_PCOM_L + AU_S_GAP/100 - au_theta_rer_com*(AU_PCOM_BAR - au_pcom_norm)` [inferred]: it leaves out effective labour, the US$ cross-rate wedge,
the trade term, the slower commodity part AND the spread integral `AU_SEI_L` (`au_em_on = 1`), which the reviewer's list does not name. The host also carries `au_ib_m_kgap*AU_KM_TGAP(-1)` and
the short-run leg on `diff(AU_PCOM_AUD_L)` (`:2606`). The reviewer's description of the equations is accurate; the appendix synopsis is the generated description's prose.

## 208. Farm stock runs down independently of shipments — DESIGN-CHOICE-RULED (low)

**What the model does.** `:3557` `AU_S_AGS = (1-au_ags_d)*AU_S_AGS(-1)+au_ags_on*(AU_Q_AG-au_ags_cx*AU_X_AG-exp(AU_ELS_L)*X_AU_AGSREF)`, `:3560` `AU_IV_AGS = AU_S_AGS-AU_S_AGS(-1)`, in inventories `:3554`;
`au_ags_d = 0.480509` CALIBRATED ("weakly identified, 0.48 to 0.81 by procedure", `:2467`), `au_ags_cx = 0.5120` [stated]. Two deductions, as the reviewer says: the farm content of shipments, and a
run-down of 48 % of the lagged stock whatever is shipped. The run-down has no expenditure counterpart; through `:3692` (`AU_Q_NM` as the residual) it is the residual market sector that takes it,
spread over later quarters, which is the design's stated purpose.
**Ruling.** Row CO7, R436 (PROVISIONAL), disclosure 73 (e); context in disclosure 52.
**What the reviewer adds.** The stock deviation can turn negative when a later shipment exports a harvest the stock has already run down. True of the equation [inferred]; whether it happens depends on
the farm export host (`:3182`, impact 0.375, error correction 0.102). The record's own drought specs (`research/model_build/programmes/ausm_ideas_2026-12-01/`) could show the path of `AU_S_AGS`; not worth a run of its own.

## 221. Imposing zero commodity drift against a significant estimate — EMPIRICAL-CHECK-NEEDED (medium)

**What the model does.** `:2627` `AU_PCOM_BAR = AU_PCOM_BAR(-1)+res_AU_PCOM_BAR`, no drift [stated].
**The "significant drift" belongs to a superseded series** [stated + my read]. The estimate "+0.010012/q and SIGNIFICANT" (`auspac/blocks/mining.mod:298`, repeated in `mining_block_report.txt`) dates from
§1.-82, when `AU_PCOM_L` was the log of the NOMINAL A$ index. Since row SP.H5 (R279, 2026-10-19) `AU_PCOM_L` is the REAL US$ price (`build_dbase.m:156-161`, `data/real_commodity_prices_q.csv`).
My read of that file: mean quarterly change of the real US$ series from 1995Q1 **+0.32 % a quarter, t 0.57** (Newey-West 0.40); from 1990Q1 +0.10 %, t 0.21; from 2003Q1 +0.69 %, t 0.93. The nominal A$
index over 1995Q1 on gives +1.01 % (simple-mean t 1.67), which is the old number. On the series the model uses, zero drift is not imposed against a significant estimate.

**The reviewer's second question, how the historical trend is built, is the live one** [stated]. On history `AU_PCOM_BAR = AU_PCOM_L` (`build_dbase.m:1187`; block report "HISTORY CONVENTION"): the gap is
identically zero and every historical price move is a permanent trend shock. So (i) the drift choice changes no historical trend or gap series, and the mining fit does not depend on it; (ii) the
level-to-trend speed `au_lambda_pcom = 0.1` and the companion's gap persistence are ported and never meet Australian data in this model; (iii) the mining target on history moves one for one with
every observed price change. A target that noisy biases the fitted speed toward zero [inferred], which bears on comment 58.

**Action.** (a) Re-estimate the drift in the block's own form on the current series and correct the stale sentence in the block source, the block report and the paper (a t near 0.6 is expected).
(b) One block-frame profile (the tool of comment 58) with the mining target built on a smoothed commodity trend consistent with the model's own law, against the record's `BAR = L` convention:
does the optimum speed move away from zero? No model change is implied by (a).

## 277. Mining price elasticity and commodity scenarios — PAPER-ONLY (low)

**What the model does** [stated]. `au_ibm_cf_load = 1.9898`, `au_s_rent_m = 0.5`; the two appear only as the product (`:2603`, `:2609` with `:2612`), 0.9949, which is the reference's `theta_ibm`;
the reference's own comment defines the loading as "= theta / (1-s_rent_m)" (`archive/au_pac.mod:1544`) and the block asserts the product bit-exact (`mining_block_report.txt`). The rent share is a
re-parameterisation of one ported number, not an economic restriction that scales the elasticity; changing it alone would change the elasticity only because the loading is not recomputed.
China: `:2630` `...+AU_CN_GAP(-1)*au_b_cn_pcom/100+...`, `au_b_cn_pcom = 1.0014` PORTED from the reference's estimate (`archive/au_pac.mod:1206`, "t=3.2"); `:2633` the gap is an AR(1) with no data, identically
zero on history (block report, Stage 7 Step J). The reviewer is right that this model's history cannot identify it; the provenance table already prints PORTED. Units check: `AU_YHAT_US` is PERCENT
(`build_dbase.m:413`), `AU_DPCOM` is a fraction, so both `/100` bridges in `:2630` are correct.

## 302. Mining utilisation reads only the US gap — DESIGN-CHOICE-RULED (low)

**What the model does.** `:3218` `AU_QM_GAP = au_rho_qm*AU_QM_GAP(-1)+au_psi_qm*(AU_PCOM_L-AU_PCOM_BAR)+au_psi_qm_wd*AU_YHAT_US(-1)/100+res_AU_QM_GAP`, `au_psi_qm = 0`, `au_psi_qm_wd = 0.1987`, `au_rho_qm = 0.6352`;
`AU_CN_GAP` is read only by `:2630` [stated]. True of the model: a China shock moves the commodity price and mining investment, not utilisation; capacity follows after the time-to-build lags.
Ported from the reference (`archive/au_pac.mod:2282`, its `psi_qm_wd` marked STRUCTURAL); no dd ruling re-decided it. A limitation to state; no test proposed (the China gap has no history to fit a leg on).

## 303. Production closure: how mining output reaches GDP — PAPER-ONLY (low)

**What the model does** [stated]. `:3692` `AU_Q_NM = AU_YER - AU_TLS - AU_SD - AU_Q_M - AU_Q_NMK - AU_Q_DW - AU_Q_AG`: the residual identity, exactly as the reviewer reads it. The expenditure link is
`:3212` (buffer) into `:3554` (inventories) into `:3665` (GDP(E)), and `:3197`/`:3191` (resource exports): a unit of extra mining output is a unit of inventories at once and of exports as shipments catch up,
so GDP(E) rises with it and the residual is not squeezed. The reviewer's account is the model's.

## 265. Indirect effects on resource exports — PAPER-ONLY (low)

**What the model does** [stated]. The chain the reviewer describes exists: exchange rate into the A$ commodity price `:3674`, into the mining target `:2609`/`:2612` and the short-run leg `:2606`; investment into
capital `:2639`; capital into capacity with lags 4 to 16 `:2687`; capacity into output `:3689`; output into the export target `:3197`. A second indirect channel is immediate and the paper does not name it:
the target nets domestic use, `:3200` `AU_MN_DOM = au_mnio_c*AU_HH_COR+AU_IB*au_mnio_ibx+...+AU_X_NR*au_mnio_xnr+au_mnio_xag*AU_X_AG`, so when non-resource exports and domestic demand fall after an
appreciation, resource exports RISE a little at once [inferred]. At the trough quarter (Q4-Q5) the capacity channel cannot yet act, so "the trough is the non-resource response" is roughly right for that quarter
and wrong as a general statement. The class table carries total exports only.
**Optional read (no edit):** `AU_X_RES`, `AU_X_NR`, `AU_X_AG` on arms `eps_s` and `eps_wdr`, R0, Q1..Q80.

## 295. Overstated claim that R0 mining would "ignore" equilibrium-rate moves — PAPER-ONLY (low)

**What the model does** [stated]. In R0 and HY the host is `:2606` (HY `consumption_joint_hyb.mod:2562`, identical): besides the error correction and the expectation it carries
`au_ib_m_kgap*AU_KM_TGAP(-1)` with `AU_KM_TGAP = AU_IB_M_O-AU_KM_L-au_km_tgap_c` (`:2618`, the FULL target) and `au_ib_m_pcom_sr*diff(AU_PCOM_AUD_L)`. The slot loading is `-0.03 = -au_ecm_pac_mining` (`:1507`), so
a slot reading the whole equilibrium rate would cancel the flow error correction on those legs and nothing else. The reviewer is right: one channel of three would be lost, not the response. MCE
(`consumption_joint_mce.mod:2587`) has the same two extra legs. Wording only.

## 314. Rees, Smith and Hall estimate a sizeable mining investment response — TEST-NEEDED, a read with no edit (low)

**What the model does** [stated]. No interest-rate or user-cost term in the mining host (`:2606`) or target (`:2609`); the reference's `sigma_ibm` is zero (`mining_block_report.txt`). Policy reaches mining investment
through the exchange rate only: target elasticity 0.9949 and short-run 0.3146 on the A$ commodity price.
**What is not on record.** No published response of `AU_IB_M` to the policy shock; the class table has total business investment (-1.34 / -1.18 / -1.39 % per +100 bp, R0 / MCE / HY) and the real exchange
rate (-0.87 / -0.90 / -0.98 %). From those and the two elasticities the mining trough should be of the order of -0.3 to -0.6 % [inferred, rough], a fifth or less of Rees, Smith and Hall's -3 %, with mining
at 21 % of business investment (`au_w_ib_m`). "Near-insensitive" describes the model; whether it describes Australia is the reviewer's point.
**Read (no edit):** `AU_IB_M` on arm `eps_i` in R0, MCE and HY from the record's panel. **Optional empirical check:** the block-frame profile of comment 58 with the real 10-year rate or the business
user-cost gap added as a regressor (the reference estimated its coefficient at zero).

---

## Side findings (not in any comment)

1. `mining_block_report.txt`'s "NATIVE FIT" table prints the SHIPPED values under the column label "ported", and its anchor tests for the own lag and the short-run leg test the native fit against the shipped
   conditional estimates, not against the reference's values. Labels only.
2. CLAUDE.md's convention list calls `AU_YHAT_*` fraction-class; `AU_YHAT_US` is percent (`build_dbase.m:413`) and every equation that reads it carries the `/100` consistently with that.
3. The stale "+1 % a quarter, significant" drift sentence is printed by `mining.m` as fixed text (see 221).
