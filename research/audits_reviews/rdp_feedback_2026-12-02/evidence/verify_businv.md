<!-- model-sha1: 547db798bba715a568f42edc3f393555f5fa09b0 | repo-head: 39a2efe | flags:  | written: 2026-12-02 -->

# Verify: non-mining business investment and the user cost

Comments 53, 119, 124, 126, 172, 173, 198, 235, 331, 188, 67, 64, 272, 335, 159, 234, 161 of the external review, each checked
against the compiled joint 547db798bba7 (`auspac/model/consumption_joint.mod`, called "joint" below), the generated MCE and HY files,
the block scripts and reports, the disclosures and the register. Read-only; no MATLAB was run. Every claim is marked [stated] (read
in code or in a run's output) or [inferred].

## Summary

| n | title (short) | verdict | importance |
|---|---|---|---|
| 53 | expectation uses a different gap law | DESIGN-CHOICE-RULED (a bounding strip is cheap) | low |
| 119 | speed evidence depends on the retained lag | EMPIRICAL-CHECK-NEEDED (R240, R250, R254 stand) | medium |
| 124 | speed interval from a different target | EMPIRICAL-CHECK-NEEDED (same check as 119) | medium |
| 126 | imposed rate leg rejected by the data | EMPIRICAL-CHECK-NEEDED (the regression is not a clean test) | medium |
| 172 | user-cost persistence and rate leg: sensitivity | TEST-NEEDED | medium |
| 173 | demand accelerator rests on 2020-21 | TEST-NEEDED | medium |
| 198 | demand coefficients not identified | TEST-NEEDED (dwelling accelerator; R261 stands) | low |
| 235 | tax-wedge gain against unit rate gain | PAPER-ONLY (the four gains are one specification) | low |
| 331 | two user-cost elasticities | PAPER-ONLY (consistent: sigma on K/Y, sigma/(1-alpha) on K/L) | low |
| 188 | anchor drift mislabelled | PAPER-ONLY (equation correct) | low |
| 67 | stock-gap loading 0.75 | TEST-NEEDED (two window-edge runs; decomposition already read on RFL1) | medium |
| 64 | user-cost companion matches part of the live law | DESIGN-CHOICE-RULED; one stale literal inside its tolerance | low |
| 272 | overview omits the relative price of capital goods | PAPER-ONLY | low |
| 335 | 24-year half-life ignores growth | PAPER-ONLY | low |
| 159 | PAC restriction "rejected" | PAPER-ONLY (frozen reference's evidence) | low |
| 234 | "explosive" ECM | PAPER-ONLY (frozen reference's evidence) | low |
| 161 | which series is scored | PAPER-ONLY | low |

No MODEL-DEFECT in this area. Two of the triage's "possible equation defects" (188, and 235 with 331) are checked and are not defects.

The block as compiled [stated, joint lines]:

- host, :2705: `diff(log(AU_IB_NM)) = au_ecm_pac_binv*(AU_IB_NM_TARGET(-1)-log(AU_IB_NM(-1))) + au_ib_nm_pac_L1*diff(log(AU_IB_NM(-1))) + au_ib_nm_pac_L2*AU_DLN_IB1(-1) + pe_ibnm_o + gn*diff(AU_IB_NM_O(-1)) + au_binv_hat_w*pe_ibhat + AU_DF_G*au_binv_df + au_binv_kacc*AU_Q_GAP(-1) + res`; EC 0.07, L1 0.33, L2 0.11, `au_binv_df` 0.7762, `au_binv_kacc` 0.
- scale, :2708: `AU_IB_NM_O = const + au_binv_scale*AU_ELS_L(-1) + au_inv_kn_on*au_inv_kn*(CES capital term of (log(AU_KB_NM(-1))-AU_ELS_L(-1)-au_ces_kl0_nm) - X_AU_KNMREF)`.
- target, :2711: `AU_IB_NM_TARGET = AU_IB_NM_O + AU_IB_NM_HAT*au_binv_hat_w + au_inv_k_on*au_binv_k*(AU_Q_GAP(-1)-X_AU_QREF)`; `au_binv_k` 0.75.
- q gap, :2717: `AU_Q_GAP = AU_ELS_L - AU_RKB_GAP*au_theta_kq/au_uc_k_ss - log(AU_KB_NM) - au_q_gap_launch`; `au_theta_kq` 0.82554, `au_uc_k_ss` 2.473908.
- companion, :2720: `AU_IB_NM_HAT = rho_ib_aux_w*AU_IB_NM_HAT(-1) + (1-rho_ib_aux_w)*(AU_YHAT_NM(-1)+AU_RKB_GAP(-1)*sigma_nm_w) + res_b_ibhat + au_inv_y_on*(1-rho_ib_aux_w)*(AU_YHAT_NM_DEM(-1)/au_w_qn_nm-AU_YHAT_NM(-1)-X_AU_GNMREF)`; `rho_ib_aux_w` 0.694, `sigma_nm_w` -0.216904.
- user cost, :2750: `AU_RKB_GAP = (au_rkb_wcash*AU_I_GAP+(1-au_rkb_wcash)*AU_I10Y_GAP)*au_rkb_i10y + au_rkb_ar_L1*AU_RKB_GAP(-1) - au_rkb_fisher*(AU_PIBAR-au_pi_ss-AU_PITAR_EFF) + au_rkb_rpk*AU_RP_K/100 - au_rkb_cgk*AU_CG_K + au_rkb_cit*AU_TAU_CIT_GAP + res_AU_RKB_GAP`; ar 0.890741, i10y 0.109259, fisher 0.109259, rpk 0.270296, cgk 0.107795, cit 0.386138, wcash 0.25.
- relative price and capital gain, :2864 and :2867: `AU_RP_K = AU_P_IB_L+AU_P_STAR_L-AU_P_QNM_L-au_rpk_launch`; `AU_CG_K = au_rho_cg*AU_CG_K(-1)+(1-au_rho_cg)*(AU_RP_K-AU_RP_K(-1))`.

---

## 53. Business-investment forecasts use a different gap law

**Verdict: DESIGN-CHOICE-RULED.** Importance low.

**What the model does** [stated]. The R0 and HY expectation term (joint :2702, HY file :2626) applies the minted loading
`h_pac_binv_component2_var_AU_YHAT_NM_lag_1` (+0.011972) to `(AU_YHAT_NM(-1)+au_inv_y_on*(AU_YHAT_NM_DEM(-1)/au_w_qn_nm-AU_YHAT_NM(-1)-X_AU_GNMREF))`,
which with `au_inv_y_on` 1 is the level market gap less its no-shock-path reference: the same object the live companion :2720 reads.
The loading was minted in the block (`auspac/blocks/business_inv.mod:200`, `var_model`) on a companion whose law for that slot is the
belief IS law, `AU_YHAT_NM = bc_lambda_q*AU_YHAT_NM(-1) - bc_sigma_q*(AU_I_GAP(-1)-AU_PI_GAP(-1)) ...` (`auspac/blocks/belief_core_eqns.inc:39-40`).
So the reviewer's fact is right: the input was aligned, the law behind the loading was not re-minted.

**Rulings and disclosures** [stated]. Row IY, rulings R448 and R452, confirmed R454; disclosure 83(a): "The R0 and HY expectation
vectors still forecast the earlier law", and 83(e): "row IY does not touch ... the R0 and HY expectation vectors". Row MC12
(`auspac/model/apply_review_rows.m:957-963`): "The loading's VALUE is unchanged: a pilot re-mint returns the same number (the block's
companion does not know ROW IY), and the companion's gap law is the belief IS law (the pinning doctrine)". The insulated belief VAR
is on the closed list.

**What the reviewer did not have** [stated, `research/model_build/programmes/close_out_2026-11-13/evidence/a3/inv_stock_t0.txt`, Part 3,
run 2026-11-17]. On history the level market gap G has AR(1) 0.705; `AU_YHAT_NM` has AR(1) 0.116; the belief's persistence
`bc_lambda_q` is 0.6769. The belief law is therefore closer to the level gap's own persistence than to that of the object it was
nominally written for. Row IY moved the input towards the law the loading assumes. The paper's phrase "demand-growth-gap law"
describes the live `AU_YHAT_NM` (joint :3566), not the companion's law.

**What the reviewer adds.** No run isolates how much of an R0 response comes through this term. A strip bounds it.

**Tier D (R0 only; MCE does not read the term).** `DEV_SET="h_pac_binv_component2_var_AU_YHAT_NM_lag_1=0" zsh auspac/run_dev.sh RF53`.
Read eps_i, eps_g and eps_c `business_investment_pct`. Prediction [inferred]: small. The loading is 0.012 per unit of gap; a gap of
about -0.45 % after +100 bp gives -0.005 % a quarter, so the eps_i trough (-1.34 %) should be shallower by less than 0.1 point and
the early rise after eps_g and eps_c smaller by less than 0.05 point. If so, the mismatch is not what separates R0 from MCE for this host.

---

## 119. Non-mining speed evidence depends on the retained lag

**Verdict: EMPIRICAL-CHECK-NEEDED** (the calibrations are ruled: R240 for L1, R250 and R254 for the EC). Importance medium.

**What the model does** [stated]. `au_ecm_pac_binv` 0.07 (joint :1517), `au_ib_nm_pac_L1` 0.33 (:1520), `au_ib_nm_pac_L2` 0.11 (:1521).
Block report (`auspac/blocks/business_inv_block_report.txt:31-37`): native EC +0.051966 (s.e. 0.027092; t against 0.07 -0.67);
native L1 -0.177147 (s.e. 0.085470; t against 0.33 -5.93).

**Evidence the reviewer did not have.**
- The profile with the lag FREE exists, on the specification of 2026-10-15 [stated, register 1.-854]: a 28 by 26 grid of (EC, L1),
  the expectation re-minted at each point, ex 2020-21: EC interval 0.002..0.080, reaching the grid's lower edge; 0.096 rejected
  (LR 28.3); L1 set -0.35..-0.05. So on that specification the interval hardly depends on the lag. It has not been re-run on the
  current specification (final-demand accelerator, composite target, history to 2026Q2).
- On the current block the native NLS does not reject 0.096 [inferred from the report's numbers]: (0.051966-0.096)/0.027092 = -1.63.
  That fit holds the expectation at the record's loadings, so it is not the PAC-consistent profile. The two reads disagree on
  whether 0.096 is rejected; the paper quotes only the one that rejects.
- A simulation at the native values exists on the 2026-10-15 build [stated, register 1.-854]: (EC 0.04, L1 -0.20, no accelerator,
  no capital-gap pull) gives -0.32 % per +100 bp against a class band of -3.3..-0.67. A comparator band is a warning, not a wall,
  so this is not by itself a reason to refuse the native fit.
- A criterion the paper could state [inferred, computed here]: with EC 0.052, L1 -0.177 and L2 0.11 the host's lag polynomial
  `x^3-(1-b0+b1)x^2-(b2-b1)x+b2` has roots 0.951, 0.262 and -0.442. A root of -0.44 is a two-quarter saw-tooth that an adjustment-cost
  polynomial cannot produce. At the carried values the roots are 0.847, 0.622 and -0.209.
- The reviewer's point on interpolation is fair: smooth interpolation alone raises the serial correlation of quarterly growth; a
  negative lag is what noise in the quarterly indicator (the capex survey) gives [inferred]. R240's reason is recorded in the
  register as "[inferred]" (1.-854), and nothing tests it.

**Check (no model change; Tier 0 tools, one MATLAB session).**
1. Re-run the PAC-consistent grid (`tools/sp_k_pacnls.m` of the SP.K programme) on the current block: EC interval with L1 free and
   with L1 at 0.33, both ex 2020-21 and full sample.
2. The interpolation question: fit the same host form on total private business investment (a native quarterly ABS 5206 series)
   and on the annual non-mining series. If the native quarterly aggregate gives a lag near zero or positive and only the constructed
   split gives -0.18, R240's reason is supported by data.

Not a Tier D question: a speed sets the minted loadings, so a simulation at another speed needs the screen.

---

## 124. Speed interval comes from a different target specification

**Verdict: EMPIRICAL-CHECK-NEEDED** (the same check as 119, one more arm). Importance medium.

**What the model does** [stated]. The stock term and the capital part of the scale are in gap form: `X_AU_QREF` and `X_AU_KNMREF`
are set to the realised values a quarter earlier on history (`auspac/model/apply_review_rows.m:1076-1080`: "so the row's term is
zero on history"). On history the model's target IS the flow target, `AU_IB_NM_O + AU_IB_NM_HAT`. Disclosure 83(a): "their terms are
zero on history, no estimate moves". So no second "history specification" exists inside the model, and the profile was run on the
target the model has on history.

**Where the reviewer is right.** The interval is conditional on a specification without the stock gap as a regressor.
`inv_stock_t0.txt` (2026-11-17), Part 2, "indicative: EC free, the expectation held at the record's h", with the q gap in the
regression: EC +0.0920 (t 3.47) ex 2020-21, +0.0902 full sample, +0.1175 to 2019Q4 [stated]. All three lie above 0.070, the first
two beside FR-BDF's 0.096. That fit is not PAC-consistent (no re-mint), so it does not overturn the profile, but it is evidence
that "0.07 is the top of the Australian interval" does not carry over to a specification with the stock term.

**Check.** Add one arm to 119's grid: the q gap at lag 2 (the block's `AU_Q_GAP` on history) as a regressor with its loading free,
then at 0.75. Report the EC interval in each.

---

## 126. User cost: the imposed rate leg is rejected by the data

**Verdict: EMPIRICAL-CHECK-NEEDED.** Importance medium. The reviewer's arithmetic is right; the regression is not a test of the
restriction.

**What the model does** [stated]. `au_rkb_i10y = 1 - au_rkb_ar_L1` = 0.109259 (`auspac/blocks/financial.m:1351`, review row 2.2, [superseded] (trial settings, or the record before this review, joint 547db798bba7)
disclosure 71, ruling R435); persistence held at 0.890741 (`financial.m:1344`, row SP.H2aR4, ruling R326).

**The reviewer's numbers** [stated, `auspac/blocks/financial_block_report.txt:264-265`]. OLS rate leg -0.0235663 (s.e. 0.020272);
persistence +0.9292552 (s.e. 0.028919). Against the imposed 0.109259 the rate leg is at t = -6.55; the persistence against 0.8907
is at t = +1.33. Both as the reviewer says.

**Why this is not a clean test** [stated].
1. The dependent variable is a proxy. `auspac/data/build_dbase.m:184`: `AU_RKB_GAP = r_10y_q - mean(r_10y_q)`, the RBA 10-year
   indexed bond yield over 4, demeaned. It contains no relative price of capital goods, no capital gain and no tax term.
2. The regression subtracts those three terms anyway, at their imposed coefficients (`auspac/blocks/financial.mod:794-799`;
   `financial.m:1298-1302`: `dyn_ols` moves the fixed terms to the left). `AU_RP_K` trends (s.d. 17.2 percent,
   `financial_block_report.txt:186`). The code says what follows: "the OLS above runs on the ACTUAL relative price of capital, which
   trends down about 0.42 %/q; the long-rate leg then turns wrong-signed" (`financial.m:1339-1341`). The baseline says the same of
   the series: "The user-cost history is data and does not carry that level, so the law's history residual absorbs it"
   (`auspac/parity/auspac_baseline.m:511-513`, row RK).
3. With the three terms at zero ("pass 0", `financial_block_report.txt:180-181`) the same sample gives a rate leg of +0.0748 and a
   persistence of 0.9041: right-signed, long-run gain 0.78. That pass carries the Fisher leg at a placeholder (0.7722), so it is
   not clean either.
4. The regressor differs. The block regresses on `AU_I10Y_GAP` alone (`financial.mod:794`); the joint applies the coefficient to
   `0.25*AU_I_GAP + 0.75*AU_I10Y_GAP` (joint :2750; `apply_review_rows.m:40`). -0.024 and 0.109 are coefficients on different objects.
5. A real indexed yield regressed on a nominal yield and an inflation anchor is close to the Fisher identity. Whatever it returns
   says how the indexed bond tracks the nominal one, not what business pays for capital.

**Check (one OLS on the block's database, nothing shipped changes).** `AU_RKB_GAP` on the joint's own blend
`0.25*AU_I_GAP + 0.75*AU_I10Y_GAP`, its lag and the Fisher term with the coefficient tied to the rate leg, the three Jorgenson
terms at zero, 1995Q1..2026Q2. Report the rate leg, its standard error, the long-run gain and a Wald test of gain = 1. Then the
paper can say either "the proxy does not reject a unit gain" or "it does", on a regression that can speak to it.

---

## 172. User-cost persistence and rate leg: sensitivity

**Verdict: TEST-NEEDED.** Importance medium.

**What exists** [stated, register 1.-1233 item D and `research/comparators/cross_model_scope_2026-12-01/evidence/XM_sweep.out`, Tier D
on RFL1, the joint before the record; rows IHE and IBR did not move a business-investment response]. `au_rkb_wcash` 0.5: eps_i
business investment R0 -1.348 to -1.828, MCE -1.184 to -1.504; eps_tp R0 -1.664 to -1.093, MCE -1.460 to -0.920. Nothing has been
read for the persistence or for the gain.

**Tier D, two variants, `DEV_MCE=1`, each against the null control.**
- V1, the gain at the earlier estimate: `DEV_SET="au_rkb_i10y=0.0676986514847918"` (long-run gain 0.62, the value before review [superseded] (trial settings, or the record before this review, joint 547db798bba7)
  row 2.2). Prediction [inferred]: a term-premium shock reaches investment only through this leg, so the eps_tp trough scales by
  about 0.62: R0 -1.66 to about -1.03, MCE -1.46 to about -0.90. eps_i: -1.34 to about -0.95 in R0 and -1.18 to about -0.85 in
  MCE, still inside the band's edge of -0.67.
- V2, the ABS-deflator persistence at unit long-run gains:
  `DEV_SET="au_rkb_ar_L1=0.929,au_rkb_i10y=0.071,au_rkb_fisher=0.071,au_rkb_rpk=0.175647,au_rkb_cit=0.250925,au_rkb_cgk=0.070049"` [superseded] (trial settings, or the record before this review, joint 547db798bba7)
  (each gain is 0.071 times its long-run value: 2.473908, 3.534154, 0.9866). Prediction [inferred]: the impact loadings fall by
  35 %, the long-run gains do not move; troughs two to four quarters later and 10 to 20 % shallower (eps_i R0 about -1.15,
  eps_tp R0 about -1.40).

Caveats. The R0 expectation loadings were minted at persistence 0.891 and a belief loading of 0.0442, so under both variants the R0
panel mixes the change with a stale expectation; MCE is the clean read. The launch add-factor on `res_AU_RKB_GAP` is computed from
`au_rkb_rpk` (`auspac_baseline.m:521`), so V2 should not shift the no-shock level; the null control checks that [inferred]. The
paper's statement that the ABS-deflator estimates fail the forward wall (W3e, 3.15e-2; `financial.m:1340-1341`) is about the
estimated pair with the negative rate leg, and Tier D does not run that wall.

---

## 173. Demand leg adopted on a pandemic-driven, simultaneous estimate

**Verdict: TEST-NEEDED.** Importance medium (the leg decides sign cells).

**What the model does** [stated]. Joint :2705 carries `AU_DF_G*au_binv_df`, contemporaneous, with `au_binv_df` 0.7762 (:1512) and
`AU_DF_G = diff(log(AU_HH_COR+AU_IH+AU_G+AU_IG+AU_X))-au_g_ib/100` (:2732). Block report :21-22: "t 2.20; significant only with
2020-21 in; ex-2020/21 every form is insignificant". Register 1.-854: ex 2020-21 the final-demand form has t 0.62 and its
two-stage first stage has F 0.25, so no instrument is available. Ruled: R242 to R244; disclosure 42.

**What exists** [stated, register 1.-854, the build of 2026-10-15, R0]. With the accelerator at zero business investment after
government spending goes +0.71 to -0.38, after a consumption shock +0.82 to -0.18, after an appreciation -1.14 to +0.22. Not on
this build, and not for MCE.

**Tier D.** `DEV_MCE=1 DEV_SWEEP="au_binv_df=0;au_binv_df=0.39" zsh auspac/run_dev.sh RF173`. The leg is outside the minted
expectation and `AU_DF_G` is zero on the balanced path, so a parameter edit is clean. Read eps_g, eps_c, eps_s and eps_i:
`business_investment_pct` and `gdp_pct`. Prediction [inferred]: at zero the early rise after eps_g (R0 +0.58 at Q1; MCE +0.70 at
Q3) and after eps_c (+0.70 at Q3) disappears; the MCE eps_g cell flips to a later fall and leaves its band (0.58..1.32); the R0
cell, already the later fall (-0.88 at Q14), deepens a little; the impact government-spending multiplier falls by about 0.05 point;
the eps_i trough is 0.1 to 0.2 point shallower. At 0.39 about half of each.

The simultaneity point has no cheap answer on this sample; the sensitivity is what can be reported.

---

## 198. Demand coefficients and quarterly identification

**Verdict: TEST-NEEDED** (the dwelling half; the business half is 173). Ruled: R261 (dwelling accelerator kept as calibrated),
R242 to R244 (business). Importance low.

**What the model does** [stated]. The dwelling host (joint :2882) carries `au_ih_ygap_sr*diff(AU_Y_GAP)` with `au_ih_ygap_sr` 0.2179
(:1634) and a second leg `au_ih_dy*diff(log(AU_YER))` with `au_ih_dy` 0 (:1626; "RETIRED", `auspac/blocks/dwelling_block_report.txt:21`).
Report :16-18: "the ported value KEPT (R261): AU OLS 2.24 is mostly the mechanical part (dwellings are inside GDP; predicted bias
+1.52); dwelling-free 2SLS -4.45 (t -3.23) wrong-signed ex-2020/21, -0.82 (t -1.44) full sample; ECB-BASE 0.227, FR-BDF 0.49".
Both demand legs are labelled CALIBRATED; the model does not claim a common structural demand effect.

**What the reviewer adds.** No read shows what the calibrated dwelling accelerator does. The instrument set behind -4.45 is a paper
matter (`evidence/sp_l/sp_l1_simul.txt`).

**Tier D.** `DEV_MCE=1 DEV_SET="au_ih_ygap_sr=0" zsh auspac/run_dev.sh RF198`. Read `dwelling_investment_pct` on eps_i, eps_g and
eps_c. Prediction [inferred]: small. The leg is 0.2179 times the change in a gap that moves about 0.3 %, so the eps_i trough
(-0.93 %) is shallower by less than 0.1 point and the early rise after eps_g and eps_c smaller by a few hundredths.

---

## 235. User cost: tax-wedge gain inconsistent with unit rate gain

**Verdict: PAPER-ONLY.** Importance low. The four gains are derivatives of one specification.

**What the model does** [stated]. The long-run gains of joint :2750 are 1 on the funding-rate blend, -1 on expected inflation,
`chi_rpk*uc_k_ss` = 2.473908 on `AU_RP_K/100`, `-(1-delta_k)` = -0.9866 on `AU_CG_K` and `alpha_CIT = uc_k_ss/(1-tau_CIT_ss)` =
3.534154 on the tax gap, each multiplied by `(1-au_rkb_ar_L1)` and asserted (`financial.m:1364-1373`). They are the frozen
reference's static identity, `uc_k = (wacc - pibar_au) + 100*delta_k - (1-delta_k)*cg_k + chi_rpk*(uc_k_ss/100)*rp_k + alpha_CIT*tau_CIT_gap`
(`archive/au_pac.mod:2774`), with `alpha_CIT = uc_k_ss/(1 - tau_CIT_ss)` (:4087) and `tau_CIT_ss` 0.30 (:4086).

**Consistency** [inferred, derived here]. Take the level formula with the tax wedge and the relative price normalised at the benchmark:
`UC = (P_I/P)/(P_I/P)_0 * (1-tau_ss)/(1-tau) * (r + 100*delta - (1-delta)*cg)`. At the benchmark its derivatives are 1 for r,
`UC_ss` for the log relative price, `UC_ss/(1-tau_ss)` for tau and `-(1-delta)` for cg: the model's four gains. The unit rate gain
and the tax gain are inconsistent only if the wedge is NOT normalised (then the rate gain would be 1/(1-tau_ss) = 1.43). In logs
the form is `AU_RKB_GAP/uc_k_ss = d r/uc_ss + rp_k/100 + tau_gap/(1-tau_ss)`: the relative-price and tax legs are log-additive and
so exact at any level; only the rate leg is first-order. Units check [stated]: `AU_TAU_CIT_GAP` is a fraction and takes a gain in
percent a quarter per unit; `AU_RP_K` is percent with a visible /100; `AU_CG_K` is percent a quarter.

**Note** [stated]. `uc_k_ss` is the reference's blended cost of funds with its credit spreads (`archive/au_pac.mod:1778`); the dd law
carries no credit chain. The constant scales the semi-elasticities `sigma/uc_ss` and `theta_kq/uc_ss`. Ported; not a defect.

**Paper.** State the normalised level formula once.

---

## 331. User cost enters the non-mining target at two different elasticities

**Verdict: PAPER-ONLY.** Importance low. The two loadings are one capital demand.

**What the model does** [stated]. The companion loads the user cost at `sigma_nm_w = -sigma_nm/uc_k_ss` = -0.216904 per point
(joint :2720; `auspac/blocks/business_inv.m:41`), a proportional elasticity of 0.5366. The q gap loads it at `au_theta_kq/au_uc_k_ss`,
a proportional elasticity of `sigma/(1-alpha)` = 0.82554 (joint :2717), times `au_binv_k` 0.75 in the target (:2711).

**Why they agree** [inferred, derived here; arithmetic checked]. In the long run log I = log K + constant and I = target. With the
scale `O = ELS + f(k-els)`, f' = alpha at the normalisation (row IKN, `au_inv_kn` 1):
`k = els + alpha*(k-els) - sigma*r + kappa*(els - theta*r - k)`, so `(k-els)*(1+kappa-alpha) = -(sigma+kappa*theta)*r`. With
`theta = sigma/(1-alpha)` the right side is `sigma*(1-alpha+kappa)/(1-alpha)*r`, hence `k-els = -sigma/(1-alpha)*r` for ANY kappa:
(0.5366+0.75*0.82554)/(1+0.75-0.35) = 0.82554. sigma is the elasticity of K/Y, sigma/(1-alpha) that of K/L at given labour. The
block report says the same (`business_inv.m:458-460`). The long-run capital rows agree: after a home-only supply rise capital
settles 7 % short of proportional, traced to the relative price of capital goods (register 1.-1188).

It holds only with rows IKN and IQ both on: with the scale on labour alone the long-run elasticity would be
`(sigma+kappa*theta)/(1+kappa)` = 0.66. Disclosure 83(e): the two "were designed to land together".

**The reviewer's caveat is right and small** [inferred]. The slope of the CES term is the local capital share. At launch
`k-els-kl0` is about -0.018 (`inv_stock_t0.txt`: launch value -0.86832; `au_ces_kl0_nm` -0.85061), the local share is 0.3535
against 0.35 and the long-run elasticity 0.828 against 0.8255. A 10 % move in K/L moves it by about 3 %.

**Paper.** Say "at the normalisation point".

---

## 188. Anchor drift mislabelled in the user cost

**Verdict: PAPER-ONLY.** Importance low. The triage listed it as a possible equation defect; it is not one.

**What the model does** [stated]. `AU_P_STAR_L = AU_P_STAR_L(-1)+AU_PIBAR-au_piss_au-AU_PITAR_DEV` (joint :3035): accumulated
perceived trend inflation less the target. `AU_P_IB_L = AU_PITAR_DEV+au_piss_au+AU_P_IB_L(-1)+AU_PI_IB-AU_PIBAR` (:2978). Their sum
accumulates `AU_PI_IB` alone: 100 times the log of the investment deflator. `AU_P_QNM_L = 100*diff(log(AU_PQ_NM))+AU_P_QNM_L(-1)`
(:3080) is 100 times the log value-added price. So `AU_RP_K` (:2864) is 100 times the log relative price less a launch constant,
and it is flat when the two deflators grow at one rate. The reviewer's reading of the equation is correct and the equation is right.

**Detail.** The term subtracted in :3035 is `AU_PITAR_DEV`, the target's deviation itself, not the smoothed `AU_PITAR_EFF` that
the Fisher leg of :2750 uses. "Effective target" in the reviewer's sentence is not what the code subtracts.

---

## 67. Stock-gap calibration and its effect on investment

**Verdict: TEST-NEEDED** (two runs). The value is ruled: R448, R452 to R454, and R499 on 2026-12-01 ("`au_binv_k` STAYS"). Importance medium.

**What the model does** [stated]. `au_binv_k = 0.75` (joint :2441): "CALIBRATED ... the data's point 0.36, s.e. 0.46: not
identified; forward walls W2 and W3e fail at that point". The estimate is `inv_stock_t0.txt` row Q2, ex 2020-21: implied target
loading +0.361 (s.e. 0.455).

**The two walls are named** [stated, disclosure 83(a)]: "wall W2 fails on the price expectation and W3e on the consumption host".
The paper omits the names.

**The decomposition the reviewer asks for has been read** [stated, register 1.-1233 item D; `XM_sweep.out` variants 12 and 13;
Tier D on RFL1]. Business-investment trough:

| | eps_tp R0 | eps_tp MCE | eps_i R0 | eps_i MCE | eps_g R0, largest move |
|---|---|---|---|---|---|
| record, 0.75 | -1.664 | -1.460 | -1.348 | -1.184 | -0.889 at Q23 |
| 0.36 | -1.132 | -1.111 | -1.041 | -0.969 | +0.836 at Q3 |
| stock term off | -0.617 | -0.764 | -0.763 | -0.757 | +0.836 at Q3 |

About 63 % of the R0 term-premium response and 43 % of the R0 policy-rate response come through the stock gap; the rest is the
direct user-cost leg and demand. At the data's point the R0 government-spending cell is the early rise, inside its band (0.58..1.32);
at 0.75 it is the later fall, outside. Both regimes were read on RFL1, not on the record, and neither is in the paper.

**Not read: the window.** `DEV_MCE=1 DEV_SWEEP="au_binv_k=0.71;au_binv_k=0.83" zsh auspac/run_dev.sh RF67`. The term is in gap form
(`X_AU_QREF`), so the no-shock path does not move, and the loading is outside the minted expectation. Prediction [inferred,
straight line through the two reads above]: eps_tp R0 -1.61 at 0.71 and -1.77 at 0.83 (MCE -1.42, -1.53); eps_i R0 -1.32 and
-1.41 (MCE -1.16, -1.23). Inside the window the response moves about 5 % either way; the choice that matters is 0.75 against 0.36
(a third smaller).

**Independence.** The reviewer is right that the walls that chose the value cannot also validate it. What is independent
[stated, disclosure 83(d)]: the R0 long-run rows at 100 years (every temporary-shock row inside 0.001 %), and the derivation under
331 that the long-run capital elasticity does not depend on the loading.

---

## 64. The user-cost companion matches only part of the live law

**Verdict: DESIGN-CHOICE-RULED** (R435, R436; disclosures 71(a) and 73(d)). Importance low. One stale literal, inside its stated tolerance.

**What the model does** [stated].
- Companion law, `auspac/blocks/business_inv.mod:248`: `AU_RKB_GAP = au_rkb_ar_L1*AU_RKB_GAP(-1) + au_rkb_i_belief*AU_I_GAP(-1) + res`,
  with the persistence the live law's own (`business_inv.m:268-284`, row CO3) and `au_rkb_i_belief` the literal 0.0442
  (`business_inv.m:56`). No term-premium state. Disclosure 73(d): "A term-premium term in the companion was tested and dropped
  (it overshot MCE)".
- HY keeps R0's `pe_ibhat` to the letter (HY file :2626), while its ten-year yield is the 40-quarter forward average plus the term
  premium (HY file :2648). The R0 reduced form therefore is not HY's.
- Gains: the live law's unit long-run gain is on the blend. On the ten-year yield alone it is `1-au_rkb_wcash` = 0.75. A
  term-premium shock moves only the yield. The term premium's own persistence is `au_rho_tp` 0.8807; the user cost it drives keeps
  building for some quarters (Q8 on the build of disclosure 43) while the companion forecasts a decay at 0.8907 from wherever the realised gap stands.

Every factual point in the comment holds. The three regimes' similar troughs after a term-premium shock (-1.66 / -1.46 / -1.64,
`auspac/probes/class_table_report.txt:576`) are an outcome, not evidence that R0 and HY foresee the path. The paper's wording
should be narrowed.

**Stale literal** [stated]. The belief loading is "checked against the built model at every build" to within 10 %
(`apply_review_rows.m:171-176`, again :949-952 after row MC5). Row MC5 re-dated the expected-rate sum, so the weight of the
policy-rate gap in the expected long rate is now 0.03 + 0.97*0.206162 = 0.2300 (joint :2873) and the reduced form is
0.109259*(0.25+0.75*0.2300) = 0.04616. The shipped 0.0442 is 4.2 % low. The code says "NOT RE-DERIVED" (`apply_review_rows.m:941`).
Inside the tolerance, so not a defect; the paper should say "to within 10 %", or the literal should be re-derived at the next
landing that re-mints (0.0462; a pilot, not Tier D).

---

## 272. Transmission: the capital-goods price in the user cost

**Verdict: PAPER-ONLY.** Importance low.

[stated] The level of the relative price of capital goods enters the user cost separately from the expected capital gain: joint
:2750, `+au_rkb_rpk*AU_RP_K/100` (long-run gain `uc_k_ss`: a 1 % dearer capital good raises the user cost 1 %) and
`-au_rkb_cgk*AU_CG_K`. Register 1.-1188 measured the reviewer's mechanism (the capital shortfall after a home-only supply rise is
the relative price under a weaker exchange rate, absent when world demand scales too). The overview's list should name the leg.

---

## 335. Stock-gap half-life ignores trend growth

**Verdict: PAPER-ONLY.** Importance low.

[stated] `au_delta_h` 0.00718 (joint :2047), `AU_KH = (1-au_delta_h)*AU_KH(-1)+AU_IH+res` (:3467); the target's stock term is
`log(AU_KH(-1))-AU_ELS_L(-1)-X_AU_KHREF` (:2888), relative to trend labour, which grows at `au_g_y` 0.5537 % a quarter (:1974).
[inferred] ln2/0.00718 = 96.5 quarters = 24.1 years is the half-life of a shortfall in units; relative to a path growing at g the
shortfall decays by (1-0.00718)/1.005537 = 0.98735 a quarter: 54.5 quarters = 13.6 years. The reviewer is right; the sentence
should say 14 years, or say "in levels". The model is not affected.

---

## 159. Business investment: evidence for structural rejection

**Verdict: PAPER-ONLY.** Importance low for the model of record.

The passage (`documentation/rdp/main_slim.md:9852-9905`) describes the frozen reference's iterative-OLS runs of July 2026
(`data/pac_blocks/results_business_inv_nm.txt`, generated 10-Jul-2026). Nothing in the dd model reads them: its speeds are ruled on
the evidence under 119. The reviewer is right that -5.03 has no standard error and that no restricted fit on the same sample and
regressors is shown; "rejected" should read "not adopted". No model action.

---

## 234. Business investment: stability of the reported ECM

**Verdict: PAPER-ONLY.** Importance low.

[stated] `data/pac_blocks/results_business_inv_nm.txt`: beta_0 1.6059, beta_1 0.8298, beta_2 0.5614 (the paper omits the second lag).
[inferred, computed] With all three, `x^3-(1-b0+b1)x^2-(b2-b1)x+b2` has roots 0.442 +/- 0.810i (modulus 0.923) and -0.660; with the
two the paper prints the modulus is 0.911, as the reviewer says. Damped oscillation, not explosion. The word is wrong. The file
belongs to the frozen reference.

---

## 161. Unclear coverage of the scored business-investment series

**Verdict: PAPER-ONLY.** Importance low.

[stated] `auspac/parity/shock_legs.m:45-46,73`: `business_investment_pct` is `100*(log(AU_IB shocked) - log(AU_IB no-shock))`, and
"total business investment is AU_IB (mining + non-mining ex-farm + farm). [superseded 2026-11-07] AU_IB_M + AU_IB_NM, which is now
ex-farm". Joint :3215: `AU_IB = AU_IB_M+AU_IB_NM+AU_IB_AG*exp(AU_GSC)`. The section's opening is right; "the sum of mining and
non-mining investment" in Key responses is the wording from before row M2(a). The denominator is the no-shock path of `AU_IB`,
farm included.

---

## Runs proposed, in order of value

Tier D, each against the null control, `DEV_MCE=1` unless noted (about 4 minutes each):

1. `DEV_SWEEP="au_binv_k=0.71;au_binv_k=0.83"` (67).
2. `DEV_SWEEP="au_binv_df=0;au_binv_df=0.39"` (173).
3. `DEV_SET="au_rkb_i10y=0.0676986514847918"` (172, V1). [superseded] (trial settings, or the record before this review, joint 547db798bba7)
4. `DEV_SET="au_rkb_ar_L1=0.929,au_rkb_i10y=0.071,au_rkb_fisher=0.071,au_rkb_rpk=0.175647,au_rkb_cit=0.250925,au_rkb_cgk=0.070049"` (172, V2). [superseded] (trial settings, or the record before this review, joint 547db798bba7)
5. `DEV_SET="h_pac_binv_component2_var_AU_YHAT_NM_lag_1=0"`, R0 only (53).
6. `DEV_SET="au_ih_ygap_sr=0"` (198).

Empirical reads (Tier 0, no re-estimation of a shipped coefficient):

- E1 (126): the user-cost proxy on the joint's blend, its lag and a tied Fisher leg, the three Jorgenson terms at zero; Wald test of a unit gain.
- E2 (119, 124): the PAC-consistent (EC, L1) grid on the current block: L1 free and at 0.33, with and without the q gap as a regressor.
- E3 (119): the same host form on a native quarterly aggregate (total private business investment) and on the annual non-mining series, to test R240's interpolation reason.
