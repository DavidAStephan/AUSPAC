<!-- model-sha1: b7e77fdc54fb9b326ed715d153d72bcaef8b8f2a | repo-head: bf1ff92 | flags:  | written: 2026-12-03 -->
# OE3 STAGE SPEC: the equilibrium real exchange rate inside rulings R489 to R493 (programme OB, row OE3)

Record: joint b7e77fdc54fb (light RDRL1). `J` = `auspac/model/consumption_joint.mod`; `A` = `auspac/model/apply_review_rows.m`;
`REG` = `research/open project issues.md`. Values are from `model_facts.py` on 2026-12-03 (FRESH).
Marks: [stated] = read in code or an artefact at the cited place; [inferred] = my arithmetic or reasoning. Forecast skill is not a criterion.

**Headline of the design read (before any run).**
1. **The integral-only variant is not untested.** REG §1.-1215 lists it as open ("untested"); §1.-1216 then read it (XS4: forward wall
   W3e FALSE, horizon witness 7.05e-03, not invariant), and §1.-1219 calls it "a real defect" (late envelope 1.1e-04, eleven times
   R492's floor) [stated]. Section 3d shows why by algebra: a leaky integral holds an appreciation only against a standing interest
   spread, so it cannot restore internal balance. This spec re-reads it once on the present record with a pre-registered kill; my prior is NOT ADOPTED.
2. **Re-adding the integral reverses the principal's own choice** of candidate b ("apply the floor to the witness and land b", R493,
   five days old). An IO result that passed everything would be FOR THE PRINCIPAL, never a provisional landing.
3. **The policy rate eases after a permanent commodity rise because of the closure's slower commodity part, not the rule.** Row AB's
   landing entry records the flip: before it (appreciation 2.36 %) the rate rose and unemployment fell; after it (4.25 %) "unemployment
   RISES first ... the policy rate falls (... it rose)" (REG §1.-1205) [stated]. The rule's two inputs both changed sign; the rule did not change.
   The long-run loading that produces it (0.40) is what the levels regression gives (XE1), so it is disclosed, not tuned (CLAUDE.md, bands are warnings).
4. **`au_s_tot` cannot be estimated in the block frame**: its regressor `AU_PCOM_L - AU_PCOM_BAR` is identically zero on history
   (the pilot prints sd 0.0000, REG §1.-1229) [stated]. It is a bridged port of a value on CLAUDE.md's closed list (`beta_s_tot` 0.0003).
5. Expected outcome: **no coefficient value changes**; two comments change (`au_pcib_theta` stays CALIBRATED and gains the estimate's citation;
   `au_fr_rho` is labelled PORTED), `au_s_tot` gains the class PORTED, and one disclosure is added.
6. **The integral works AGAINST the +100 bp appreciation** (its input is the rule's systematic rate, which falls after a tightening): sections 1h, 5b, K3.

## 1 Object (leg by leg)
Units [stated from the equations]: `AU_S_GAP`, `AU_S_BAR`, `AU_S_PREM`, `AU_SEI_L`, `AU_E_L` are PERCENT (+ = depreciation);
`AU_PCOM_L`, `AU_PCOM_BAR`, `AU_PCDV_L`, `AU_PCIB_L`, `AU_FEER_L` are FRACTION (log); `AU_I_GAP`, `AU_I_SYS`, `AU_SPR`, `AU_PV_FRB` are %/q.

**1a Equilibrium rate** `J:2774` [stated]:
`AU_S_BAR = 100*(-au_theta_rer_com)*(AU_PCOM_BAR-au_pcom_norm) - 100*au_theta_feer*AU_FEER_L - au_ga_on*100*au_ga_theta*AU_ABS_L
 - 100*au_pcib_theta*AU_PCIB_L + au_em_on*AU_SEI_L - au_pd_on*100*au_pd_theta*AU_PDS + au_wd_on*100*au_wd_theta*AU_FEERW_L`.
Live legs on the record: the commodity trend (immediate), the trade term, the slower commodity part. Off: `au_ga_on` 0 and `au_pd_on` 0
(row LG, R490); `au_wd_on` 0 (row SD); the integral has `au_em_on` 1 but no input (`au_em_a` 0, row SD), so `AU_SEI_L` stays at zero.

**1b Slower commodity part** `J:2801`, `J:2804` [stated]: `AU_PCIB_L = au_pcib_rho*AU_PCIB_L(-1) + (1-au_pcib_rho)*AU_PCDV_L`;
`AU_PCDV_L = AU_PCDV_L(-1) + AU_PCOM_BAR - AU_PCOM_BAR(-1) + res_AU_PCDV_L`. History: `auspac/blocks/sbar_two_part.m:17-27` (row RV2):
`AU_PCDV_L = AU_PCOM_BAR - norm - c`, `AU_PCIB_L` its smooth from the first finite quarter less the same `c`, so **both states are
non-zero at the launch** and `AU_PCIB_L` keeps moving on the no-shock path. The file hard-codes `K.theta` 0.185552 and `K.rho` 0.944
(`sbar_two_part.m:16`); `A` asserts the joint carries the same two literals.

**1c Gap law, active branch** (`au_frb_on` 1) `J:2738` [stated]:
`AU_S_GAP = au_fr_rho*AU_S_GAP(-1) - (1-au_fr_rho)*au_frs_on*(AU_PV_FRB - X_AU_FRBREF) - au_stc_on*au_s_tot*(AU_PCOM_L-AU_PCOM_BAR) + AU_S_PREM`.
The `(1-au_frb_on)` branch has zero weight: `au_s_mom` 0.2372, `au_s_uip` 0.0185, `au_s_pi` 0, `au_s_nfa` 0 and `au_ru_on` are **inert
in the gap law** (named here by the branch-switch rule of 2026-11-30).
**1d** `AU_S_PREM = au_frb_on*au_sp_rho*AU_S_PREM(-1) + res_AU_S_GAP` (`J:2744`). **1e** `AU_PV_FRB` (`J:2741`): fourteen minted
literals on belief states less `(AU_I_US - AU_IBAR_US)`; row BV2 re-derives them, not this row.
**1f Commodity price** `J:2624-2636`: `AU_PCOM_BAR = AU_PCOM_BAR(-1) + res_AU_PCOM_BAR`;
`AU_PCOM_L = AU_DPCOM + AU_PCOM_L(-1) - au_lambda_pcom*(AU_PCOM_L(-1)-AU_PCOM_BAR(-1)) + res_AU_PCOM_STEP`. The class and long-run arm
`eps_tot_perm` shocks both residuals (`auspac/probes/class_table_report.txt:29`), so trend and level jump together and leg 1c's commodity gap stays shut.
**1g Nominal rate** `J:3086`: `AU_E_L` moves one for one with `AU_S_GAP + AU_S_BAR` (plus price terms). **1h Integral (dormant)** `J:2795`:
`AU_SEI_L = au_em_lk*AU_SEI_L(-1) - au_em_a*AU_SPR - au_em_b*(AU_SPR-AU_SPR(-1))`; `AU_SPR = au_em_s*AU_I_SYS + (1-au_em_s)*AU_I_GAP - (AU_I_US-AU_IBAR_US) - X_AU_SPREF` (`J:2783`);
`AU_I_SYS = au_taylor_rho*AU_I_SYS(-1) + au_taylor_pi_r*AU_PI_GAP_TAR(-1) + au_taylor_u_r*AU_U_GAP(-1)`, the rule WITHOUT its residual (`J:2786`).
`au_em_s` 1 and `au_em_b` 0 (model_facts), so the integral's input is the SYSTEMATIC spread only: a policy-rate residual (`eps_i`) reaches it only through the
inflation and unemployment gaps it causes, which is why row EU moved the integral off the realised rate (REG §1.-1208: the realised-rate form "forced a
policy shock to be repaid by an equal cumulated easing") [stated]. Signs [inferred from J:2774, J:2783, J:2786, J:2795]: a systematic spread above zero makes
`AU_SEI_L` fall and `AU_S_BAR` fall (APPRECIATION); a spread below zero makes it DEPRECIATE. After +100 bp inflation falls and unemployment rises, so the
systematic spread is NEGATIVE and the integral works AGAINST the appreciation (section 5). **1i Rule** `J:2585`: `AU_I_GAP = au_taylor_rho*AU_I_GAP(-1) + au_taylor_pi_r*AU_PI_GAP_TAR(-1) + au_taylor_u_r*AU_U_GAP(-1) + res`.
**1j Mining expectation slot** `J:2603` reads `(AU_S_GAP(-1)+AU_S_BAR(-1))/100 + au_theta_feer*AU_FEER_L(-1) - au_em_on*AU_SEI_L(-1)/100 + au_pcib_theta*AU_PCIB_L(-1)`:
it nets the legs back out, so any edit to 1a must keep the slot consistent (the candidates below do, by construction).

| parameter | compiled | class today | source [stated] |
|---|---|---|---|
| `au_theta_rer_com` | 0.214 | PORTED (`theta_rer_com`) | `financial.m:720`; `financial_block_report.txt:112` |
| `au_pcib_theta` | 0.185552 | CALIBRATED (R479, agent, PROVISIONAL: R0 internal balance) | `J:2416`; `A:807`, `A:929-933` |
| `au_pcib_rho` | 0.944 | CALIBRATED (three-year half-life; "at seven years W3e fails on the price host", REG §1.-1205) | `J:2417` |
| `au_fr_rho` | 0.775 | PORTED: aliased to `au_s_rho` = the reference's `rho_s`; native AR(1) 0.866 | `J:2486`; `financial_block_report.txt:38`, `:62` |
| `au_sp_rho` | 0.3544026773 | ESTIMATED (OLS through the origin on the premium's history) | `J:2487`; `A:1246-1247` |
| `au_s_tot` | 3 | **UNCLASSIFIED** in the provenance table; = `beta_s_tot` 0.0003 x 100 x 100 | `financial.m:1203`; `financial_block_report.txt:47` |
| `au_theta_feer` | 0.5894640047 | CALIBRATED (row RV4); row OE2's object | `J:1612` |
| `au_em_a` / `au_em_lk` / `au_em_s` | 0 / 0.98 / 1 | RESTRICTION (row SD) / CALIBRATED / switch | `J:2475`, `:2485`, `:2479` |
| `au_lambda_pcom` | 0.1 | PORTED | `J:1485` |
| `au_taylor_rho`, `_pi_r`, `_u_r` | 0.92, 0.0815412, -0.0273056 | not this row's | `J:1467-1469` |

A label defect [stated]: the joint's comment on `au_fr_rho` says "the gap law's ESTIMATED persistence" (`J:2486`); the value is the ported 0.775, not the native 0.866.

## 2 Candidates
- **E1 (recommended): cite the estimate beside the calibrated loading, value and class unchanged.** Long-run loading 0.214 + 0.185552 = 0.399552;
  XE1 gives levels OLS 0.404 (Newey-West s.e. 0.039; t against 0.40 +0.10) and dynamic OLS (2 leads and lags) 0.424 (NW s.e. 0.036; t against 0.40 +0.67)
  [stated, `export_level_nfa_2026-11-27/evidence/XE1.txt`, full sample (A0) and (C)]. Re-run in this programme (P1), the label of `au_pcib_theta` stays
  **CALIBRATED (R479, agent, PROVISIONAL)** and gains: "the total long-run loading 0.3996 is not rejected by the levels estimate 0.404 (DOLS 0.424, t against
  the anchor from DOLS)". It is NOT relabelled ESTIMATED: the shipped value is the calibration, the estimate would imply 0.404 - 0.214 = 0.190 [inferred],
  and P2 predicts the split is not identified, so only the TOTAL is supported by the data. The t that carries inference is the DOLS one: a Newey-West t
  on a static levels regression between I(1) series is not standard normal [inferred, standard cointegration theory]; the levels OLS is the reproduction check.
- **E2: classify `au_s_tot`** as PORTED (bridged, closed value), unidentified on history by construction, disclosed. No value change.
- **E3 (record only): `au_fr_rho` and `au_sp_rho` as one AR(2)** for `AU_S_GAP` on history (P3). No value change proposed in this stage:
  0.775 is the principal's R273 ("au_s_rho 0.775 kept", heading only read; the test it carries was NOT determined) and `financial.m:1254` asserts it.
- **E4 (record only): the split 0.214 / 0.1856 and the speed 0.944** by a profile regression (P2). Adopt nothing unless identified (section 4).
- **IO: the integral-only variant** (XS4's form on the present record): the slower commodity part stops answering a NEW trend change and the
  integral gets its input back (`au_em_a` 1.0); the trade term stays; `au_wd_on` stays 0. Built so the no-shock path is untouched (section 3c).
- **D-A (diagnostic, not a candidate):** the slower part's response off and no integral: the pre-row-AB commodity closure, to measure item 3.
- **D-C (control):** the record plus the integral (`au_em_a` 1.0 alone), to separate what the integral adds from what the removal costs.
- **Not candidates (ruled out):** any net-foreign-asset term or learning neutral rate (R489); the two demand legs (R490); any calibration on a
  permanent demand residual (R491); moving the whole loading onto `au_theta_rer_com` by a parameter switch (it shifts the launch level, REG §1.-1220);
  making the slower part immediate (SDL1: D3 KILL, REG §1.-1221); XS6c/XS6d's forms without the trade term (candidate d lost supply neutrality: 17 long-run rows, REG §1.-1220).

## 3 Algebra
**3a Long run, commodity +10 % (log 0.0953102).** `dAU_S_BAR = -100*(0.214+0.185552)*0.0953102 = -3.808 %`; immediate part
`-100*0.214*0.0953102 = -2.040 %` at Q1; the rest (-1.768 %) arrives at `1-0.944` a quarter (half-life `ln 0.5/ln 0.944` = 12.0 quarters) [inferred].
The record's R0 real rate at Q200 is -3.783 % (`rdp_review_rows_2026-12-02/evidence/RDRL1_lr_R0_report.txt`, row RER) [stated]. Bridges: the `100*` is visible on every leg of 1a; the slot 1j divides by 100.
**3b Rule in the long run.** `AU_I_SYS* = (0.0815412*pi* - 0.0273056*u*)/(1-0.92) = 1.0193*pi* - 0.3413*u*` (%/q; pi in %/q, u in pp) [inferred].
**3c Why IO needs a patch, not `DEV_SET au_pcib_theta=0`.** Since row RV2 `AU_PCIB_L` is non-zero at the launch, so zeroing its loading moves the
level of `AU_S_BAR` at the launch by `100*0.185552*AU_PCIB_L(launch)` and distorts the no-shock path (the re-based-host trap). The clean form: one new
switch in 1b, `AU_PCDV_L = AU_PCDV_L(-1) + au_oe3_k*(AU_PCOM_BAR - AU_PCOM_BAR(-1)) + res_AU_PCDV_L`. On the no-shock path the trend does not change
after the launch (`res_AU_PCOM_BAR` 0), so `au_oe3_k` multiplies zero there and the path is the record's for any value; with `au_oe3_k` 0 a new
trend change reaches only the immediate part. The slot 1j stays consistent because it reads the same state. Growth neutrality: every term is a level
gap that is zero on the balanced path (the commodity trend is a driftless random walk, 1f); no constant moves. The integral's input is in gap form:
`auspac/parity/auspac_baseline.m:1108-1177` fills `X_AU_SPREF` from an all-terms-off no-shock pass, so `AU_SPR` and `AU_SEI_L` are zero on the no-shock
path at any `au_em_a` [inferred from the code; control C2 measures it].
**3d Why a leaky integral cannot close the commodity arm.** In a rest point `AU_SEI_L* = -au_em_a*AU_SPR*/(1-au_em_lk) = -50*AU_SPR*` (percent per %/q).
To supply the missing -1.768 % the spread must stand at `1.768/50 = 0.0354 %/q` (0.14 pp a year) for ever, i.e. by 3b a standing inflation or
unemployment gap. The rest point is partial: XR4 on row LG's joint (integral on, slower part off) left a real appreciation of 3.14 % against 4.00 %
and an unemployment gap of -0.031 pp at Q1000 (REG §1.-1216) [stated]; the 1.1 % beyond the immediate 2.04 % needs a spread near 0.022 %/q, which 3b
splits into about 0.011 from the unemployment gap and the rest from inflation about 0.011 %/q above target [inferred; other legs were on at XR4]. Standing off-target
inflation is a constant target-growth offset in the price host, which is what W3e measures. Without the leak (`au_em_lk` 1) the consumption host
plateaued and W3e failed (R478's steps 7 and 8, REG §1.-1210) [stated]. So IO is bounded on both sides.
**3e Rule decomposition for item 3 (exact, linear).** `AU_I_GAP(t) = sum_{k>=0} 0.92^k*(0.0815412*PIGAP(t-1-k) + (-0.0273056)*UGAP(t-1-k))`
on the deviations from the no-shock path (no residual on this arm). The two sums are the inflation leg and the unemployment leg; they add to the path exactly.
**3f Like-for-like with the literature.** The model's regressor is the real US$ commodity price (sd 0.355 in logs, XE1); the RBA papers' 0.63 to 0.98
are on the goods-and-services terms of trade. If `tot = c + eta*pcom` in logs, a terms-of-trade loading `b_tot` corresponds to a commodity loading
`b_tot*eta`. A like-for-like comparison is therefore either (i) the same levels regression with `log(ipd_x/ipd_m)` as the regressor, set beside
0.63 to 0.98, or (ii) 0.404/eta-hat. Both are in P1. The class band on the real rate (-1.0 to -1.5 % for a 10 % TERMS-OF-TRADE rise,
`auspac/parity/class_bands.txt:109`) has the same unit mismatch against a 10 % commodity-price arm [stated]; disclosed, no band is edited here.

## 4 Estimation probes (one script, `tools/oe3_probe.m`, writes `evidence/OE3_P.txt`, token `OE3 PROBE: DONE`)
**Frame.** The financial block's own: it reads `auspac/data/dbase_updated.mat` (`financial.m:11`) and so did XE1. Series: `rer = -AU_S_REAL_HIST/100`
(log real TWI, RBA F15, + = appreciation), `pcom = AU_PCOM_L` (= `AU_PCOM_BAR` on history), `AU_S_GAP`, `AU_S_BAR`. Sample: every finite quarter (XE1: 1993Q1 to 2026Q2, n 134).
**Self-checks (the probe stops if one fails).** S1: XE1 (A0) reproduced, 0.404 and s.e. 0.039 to three decimals, n 134; and XE1 (C), DOLS 0.424 and s.e. 0.036, n 129. S2: `AU_S_GAP + AU_S_BAR - AU_S_REAL_HIST` is zero to 1e-8
(control RX-C1, `financial_anchors.m:44`) and `sbar_two_part(AU_PCOM_BAR, norm, 0.214)` reproduces `AU_S_BAR` to 1e-8. S3: `au_sp_rho` reproduced to 1e-8
(0.3544026773) by OLS through the origin on `pr = AU_S_GAP - 0.775*AU_S_GAP(-1) + 3*(AU_PCOM_L-AU_PCOM_BAR)` over the pairs `A:1246-1247` uses.
- **P1 commodity loading and the terms-of-trade read.** (a) XE1's four forms, three samples, unchanged. Statistic: the DYNAMIC OLS slope (XE1's form C,
  2 leads and lags) with Newey-West(8) s.e., t against 0 and against the anchor 0.399552: this is the inference statistic; beside it the levels-OLS slope
  with its NW(8) s.e. and the same two t (the reproduction of S1, not used for inference); the Engle-Granger ADF(1) t on the residual beside MacKinnon's 5 % value for two variables with a
  constant (about -3.34, to be computed, not typed). (b) the same with `tot = log(ipd_x/ipd_m)` from `data/abs_expenditure_deflators_q.csv` (ABS;
  actual data): `b_tot`, s.e., t against 0.63 and 0.98. (c) `eta`: levels OLS of `tot` on `pcom`, and `0.404/eta`. (d) both regressors together (a read of which one the rate follows).
- **P2 the split and the speed.** `rer = c + th1*pcom + th2*s(rho)`, `s(rho)` the smooth of `pcom` initialised at its first value (the convention of
  `sbar_two_part.m:22-24`), `rho` on the grid 0.80:0.01:0.99. Statistic: at `rho` 0.944, `th1` and `th2` with Newey-West(8) s.e., t of each against 0 and
  against 0.214 and 0.185552; the sum and its s.e.; the SSR profile over `rho`, `rho-hat` and the 5 % likelihood-ratio interval. **Identified** means:
  `th2` has |t| >= 1.96 against 0 at `rho-hat` AND the interval is strictly inside the grid. Otherwise the split and the speed stay CALIBRATED, with the profile recorded.
- **P3 the gap law's two roots.** On history the law is `(1 - au_fr_rho*L)(1 - au_sp_rho*L) AU_S_GAP = res` (the sum term and the commodity gap are zero there),
  an AR(2) with `a1 = 1.1294`, `a2 = -0.27466` [inferred from the compiled values]. Statistic: unrestricted AR(2) without a constant on the S3 sample; `a1`, `a2`
  with OLS s.e.; the roots; delta-method s.e. of the larger root and its t against 0.775; an F test of the pair against (1.1294, -0.27466). Complex roots are reported as such.
- **P4 `au_s_tot`, a non-binding read.** Print the sd of `AU_PCOM_L - AU_PCOM_BAR` on history (expected 0.0000: UNIDENTIFIED). Then, as a PROXY read that
  can never set a value (R272), regress `pr` (S3, without the commodity term) on `pcom - ewma(pcom; 0.1)` and print the slope and t against 0 and against -3.
  Its only use is the sentence in the disclosure. Earlier evidence: an impact term on the change of the US$ index in the gap law is zero (-0.020, t -0.36; R204, REG §1.-781) [stated].
Not determined: whether `dbase_updated.mat` carries `AU_PV_FRB` (the mask of `A:1246`) and whether `get_series` exposes the two trade deflators. If not, S3
uses the finite span of `AU_S_GAP` and must still match to 1e-8, and P1(b) reads the raw CSV as a READ, disclosed (estimators normally read through `get_series`).

## 5 Predictions
The estimation rows change no model value, so they reach no shock. The bands below are for the Tier D arms against the NULL patch (control C1).
| read | prediction [inferred unless marked] |
|---|---|
| P1(a) | levels 0.404 +/- 0.001 (a reproduction); DOLS 0.424 +/- 0.001, t against 0.399552 between +0.5 and +0.9. P1(b): `b_tot` between 0.55 and 1.00; `eta` between 0.40 and 0.65; `0.404/eta` between 0.62 and 1.0 |
| P2 | `th1 + th2` in 0.36 to 0.45; `th2` not separately significant or the `rho` interval reaching a grid edge: NOT identified |
| P3 | larger root 0.82 to 0.92, t against 0.775 between +1 and +3; smaller root 0.15 to 0.40 |
| P4 | sd 0.0000; proxy slope insignificant |
| D-A, `eps_tot_perm` | real rate at Q20 -2.0 to -2.4 % (record -3.98 peak); policy rate (annual) changes sign to positive, +0.03 to +0.25 pp, in R0 and MCE; unemployment gap peak under +0.03 pp or negative; R0 unemployment gap at Q200 -0.02 to -0.06 pp (record +0.0072) |
| IO, `eps_tot_perm` | real rate at Q200 -2.8 to -3.5 %; R0 unemployment gap at Q200 -0.012 to -0.045 pp; CPI inflation at Q200 +0.02 to +0.08 pp a year (record -0.0076); policy rate at Q200 above the no-shock path by 0.04 to 0.14 pp a year |
| IO, `eps_wdr_perm`, `eps_eff_bar`, the other supply arms | the integral leans against any standing spread: unemployment gap at Q200 within 0.004 pp of the null's (record +0.0058 and -0.0041); the real rate within 0.15 % of the null's |
| D-A alone, every arm except `eps_tot_perm` | NOT REACHED: `au_oe3_k` multiplies the change of the commodity trend, which only `res_AU_PCOM_BAR` moves; 0 cells against the null |
| IO against D-C, every arm except `eps_tot_perm` | IDENTICAL (control C5): the two differ only in `au_oe3_k`, which multiplies zero on every arm that does not move the commodity trend |
| temporary commodity shock | in NO run: no class ARM line, no dev_panel X3 shock and none of the eighteen long-run arms is a temporary commodity shock [stated, `class_table_report.txt:11-29`, `dev_panel.m:31`, `rv_chain.sh:51`]; nothing to score |
| population, participation, hours arms (`eps_pop_bar_B`, `eps_part_bar`, `eps_hours_bar`, `eps_pop_wdr`, `eps_eff_wdr`), long run | reached only through the integral; long-run rows keep the null's verdicts at Q200 (the standing `AU_KB_NM` FAILs stay) |

**5b The integral on the other arms, IO and D-C (identical by C5), by the sign of the systematic spread.** The integral's effect on the real rate has the
opposite sign to the cumulated systematic spread `AU_SPR` (section 1h) [inferred]. The spread's sign below is the EARLY sign, from the arm's own inflation
and unemployment responses on the record and the rule's signs (3b: inflation +, unemployment -) [inferred]; it can reverse later in the cycle, so late-quarter
predictions are given only where a measurement exists. OE3-S (section 9) prints `AU_I_SYS`, `AU_SPR`, `AU_SEI_L` per arm and so measures every sign below.
**The bands are scaled from the one measurement of this switch:** row SD turned the integral's input off (`au_em_a` 1.0 -> 0) TOGETHER with the world-demand
correction (`au_wd_on` 1 -> 0) between LGL1 and SDL2 [stated, REG §1.-1221]; the LGL1-minus-SDL2 change of each real-rate peak is quoted in brackets as
R0 / MCE [stated, `export_level_nfa_2026-11-27/evidence/LGL1_class_table.txt` and `SDL2_class_table.txt`, `real_exchange_rate_pct` rows]. Since `au_wdn_on` is 1,
`AU_FEERW_L` reads domestic states (`J:2780`) and the two switches' shares were not separated, and the model has moved four rows since: each band is that
change x 0.5 to 1.5, sign kept [inferred], except `eps_i` (widened to the upper end the `AU_I_SYS` arithmetic allows: by the peak, Q5 to Q8, a cumulated
spread of about -0.03 to -0.12 puts `AU_SEI_L` at +0.03 to +0.12 % [inferred]), and `eps_wdr`, `eps_eff_bar`, `eps_s`, whose bands are stated directly. Signs: + = more depreciation (or a shallower appreciation), - = more appreciation, as the real-rate peak moves.

| arm | early systematic spread | real-rate peak, D-C and IO against the null (R0 / MCE) | NFA row at Q200, R0 (record value, verdict; LGL1 / SDL2) |
|---|---|---|---|
| `eps_i` (+100 bp) | NEGATIVE: inflation falls (CPI qtr -0.033 pp at Q5), unemployment rises (+0.119 pp at Q11) [stated, `class_table_report.txt` eps_i block]; `AU_I_SYS` trough about -0.02 to -0.05 %/q near Q10 to Q15 [inferred from 3b's coefficients] | SHALLOWER appreciation by +0.005 to +0.10 % R0 and +0.01 to +0.10 % MCE [+0.014 / +0.057]; the peak STAYS NEGATIVE in R0 and MCE (sign leg 5 holds); peak quarter within 4 of the null's. At Q100 (LR report dev@T/2) the real rate between -0.15 and +0.05 % [LGL1 -0.079, SDL2 -0.017] | +0.47 FAIL MOVING -> 0 to +0.6, CONVERGING or PASS [+0.29 CONVERGING / +0.06 FAIL MOVING] |
| `eps_pQ_nm` (cost-push +1 pp) | POSITIVE: the rule's own inflation input `AU_PI_GAP_TAR` reads `AU_PQ` directly (`J:2597`) | MORE appreciation: -0.15 to -0.55 % R0, -0.10 to -0.45 % MCE [-0.37 / -0.28] (record peaks -0.328 / -0.521) | +1.67 FAIL MOVING -> +1.9 to +2.9, stays FAIL MOVING (not new) [+2.06 / +1.16, both FAIL MOVING] |
| `eps_wdr` (class arm; the SAME shock as LR `eps_wdr_perm`: `AU_WDR_L` level +0.01 [stated, `class_table_report.txt:23`; RDRL1 LR `LRARMDEF eps_wdr_perm`]) | small POSITIVE (unemployment gap -0.017 pp at Q19) | within 0.10 % of the null in R0 and MCE [+0.086 / +0.064, but `au_wd_on` acts on this arm directly, so the bracket is not the integral's] | REPORT row +1.60 -> within 0.5 of the null's (no verdict) |
| `eps_c` | POSITIVE (demand) | -0.23 to -0.69 % R0, -0.22 to -0.65 % MCE [-0.46 / -0.44] | -1.04 CONVERGING, stays CONVERGING [-1.13 / -0.66] |
| `eps_g` | POSITIVE | -0.42 to -1.25 % R0, -0.31 to -0.93 % MCE [-0.83 / -0.62] | +0.45 FAIL MOVING -> CONVERGING or PASS, absolute value under 0.45 [-0.03 CONVERGING / +0.95 FAIL MOVING] |
| `eps_pibar_au` | POSITIVE early (believed trend inflation up) | R0 -0.19 to -0.57 % [-0.38]; MCE's peak is a late depreciation lobe near Q57: +0.12 to +0.36 % [+0.24] | -2.02 FAIL MOVING -> CONVERGING, value within 0.6 of the null's [-2.04 CONVERGING / -2.39 FAIL MOVING] |
| `eps_tp` | NEGATIVE | +0.09 to +0.27 % R0, +0.07 to +0.21 % MCE [+0.18 / +0.14] | +0.69 FAIL MOVING -> CONVERGING or PASS [+0.22 CONVERGING / +0.78 FAIL MOVING] |
| `eps_ustar` A / B (NAIRU -1 pp) | NEGATIVE (the gap to the NAIRU opens at about +1 pp) | A: +0.29 to +0.88 % R0, +0.10 to +0.29 % MCE [+0.59 / +0.19]; B: +0.25 to +0.74 % R0, +0.12 to +0.35 % MCE [+0.49 / +0.23] | `eps_ustar_B` LR: verdict kept |
| `eps_pop_bar` B | NEGATIVE | +0.25 to +0.75 % R0 [+0.50]; MCE peak quarter may jump (SDL2 Q133, LGL1 Q8): a Q flag is expected, not a sign | LR rows keep the null's verdicts |
| `eps_eff_bar` | NEGATIVE early (unemployment gap +0.20 pp at Q4) | R0 peak moves EARLY (record Q84 -> Q10 to Q15) and rises by 0 to +0.2 %; MCE within 0.15 % [LGL1 +0.666 @Q12 / SDL2 +0.587 @Q104] | REPORT row; K1 governs its unemployment gap |
| `eps_s` (10 % appreciation) | NEGATIVE | peak at Q1 to Q2 within 0.10 % of the null's (the integral acts after the peak) [+0.03 / +0.06] | -2.15 FAIL MOVING, stays FAIL MOVING, its absolute value falls [-1.85 / -3.98] |
| `eps_pibar_perm` (target +1 pp, LR only) | NEGATIVE early (inflation below the new target) | not in the panel | verdict kept or CONVERGING |
A row that moves the other way from its sign here, or outside its band by more than its own width, is re-read on OE3-S's spread path before any verdict;
the bands are warnings (CLAUDE.md), except where K3 makes a sign a kill.
**Item 3, the decomposition on the record (run N):** at the R0 trough (-0.146 pp a year at Q20) the inflation leg carries 55 to 85 % and the unemployment
leg the rest; both legs are negative from about Q6; the Q2 lead (+0.047) is the inflation leg alone (CPI +0.14 pp at Q1 from fuel).

## 6 Controls
- **C1 the null patch:** the patch with `au_oe3_k` 1 and `au_em_a` 0 must move 0 of the panel's cells in R0 and MCE and give the eighteen-arm long-run
  report that is the reference for every other arm (a null patch is not exact against the record; the patch is compared with its null).
- **C2 no-shock identity.** It holds BY CONSTRUCTION in both solved regimes: R0's `X_AU_SPREF` is filled from the all-terms-off no-shock pass, with `au_em_on`
  among the gates switched off and the spread on the rule's rate at weight `au_em_s` (`auspac/parity/auspac_baseline.m:1108-1171`), and the forward regimes'
  reference is the forward model's own EM-off no-shock path, which "makes AU_SPR = AU_NFD_L = 0 along Y, so AU_SEI_L stays at its launch value 0"
  (`auspac/model/pf_emref_attach.m:9-11`) [stated]; the switch `au_oe3_k` multiplies the change of the commodity trend, zero on the no-shock path unless the
  baseline carries a `res_AU_PCOM_BAR` (the 'rebase' convention "carries NOTHING on the cyclical/nominal hosts", `auspac_baseline.m:289`; whether the trend's
  residual is carried was not read line by line). Neither `run_dev.sh`, `dev_panel.m` (it prints shocked-minus-no-shock deviations, `local_write`) nor the LR
  mini prints a no-shock level, so the identity is MEASURED in R0 by OE3-S (section 10, `tools/oe3_spread_probe.m`) on the N, IO and C joints: on the no-shock
  path, max |`AU_SEI_L`|, max |`AU_SPR`| and max |change of `AU_PCOM_BAR`| over the 200 projected quarters, and max |`AU_S_BAR` (IO or C) - `AU_S_BAR` (N)|, each
  under 1e-8 (percent or %/q; 1e-10 is under `dev_panel`'s own solver tolerance `dynatol.f` 1e-9, `dev_panel.m:41`, so it was not a measurable bar). A failure
  voids the R0 reads of that run and is reported with its number; the MCE half is not measured (by construction only).
- **C5 IO equals D-C off the commodity arm:** every panel cell and every LR row except `eps_tot_perm`'s must agree between runs IO and C to the panel's printed
  precision (dev_panel_diff.py run on the two variant CSVs prints 0 sign, 0 move); a difference means `au_oe3_k` reaches something other than the trend's change.
- **C3 planted control (the read can see what it claims):** in D-A the real rate after `eps_tot_perm` at Q4 must be within 0.15 of -2.04 % x the arm's own
  size ratio, and every other arm must show 0 cells; a D-A that moves another arm means the switch is in the wrong place.
- **C4 probe controls:** S1 to S3 of section 4; and P2 run on a synthetic series built from the model's own law (0.214, 0.185552, 0.944 plus the P3 residual process)
  must return the three values inside its own interval, or P2's "not identified" is the method's, not the data's. S1 to S3 stop the probe; the planted
  P2 replication scopes P2 only: on its failure the probe prints `P2 VERDICT: VOID (C4 FAIL ...)` and E3/E4 adopt nothing (section 7), while P1, P3 and
  P4 stand and the token prints (section 11, fixer pass 3).

## 7 Kill clauses
**DESIGN.md's adoption rule, applied.** (1) estimate in the block frame, significant, t against the replaced value reported: E1 passes only if P1(a) reproduces
and the DOLS |t against 0.399552| < 1.96; if that t is at or over 1.96 the value question goes FOR THE PRINCIPAL (R479 is the agent's, PROVISIONAL, under the
principal's instruction of 2026-11-26, REG §1.-1210 heading; its value moves only with a ruling). (2) to (5) apply to any
arm that changes the model: pilot gate and Check RC; converges in R0, MCE, HY with W1, W2, W3e TRUE under R492's floor; no R0 long-run row among the eighteen arms
newly FAILS at Q200 and no new drift at Q400; sign legs on +100 bp. (6) the tests of reopened rulings (section 8).
**This row's own, for IO (any one kills; the record's value in brackets is the null's, to be re-read from run N):**
- K1 internal balance (R491's arms): R0 unemployment gap at Q200 after `eps_tot_perm`, `eps_wdr_perm` or `eps_eff_bar` further from zero than the null's by more than 0.005 pp.
- K2 standing inflation: |CPI inflation| at Q200 after `eps_tot_perm` over 0.02 pp a year (the null: -0.0076).
- K3 any new D3-class sign change on a banded cell in R0 or MCE, or a sign leg lost on `eps_i`. **Instrument:** `dev_panel_diff.py` flags a change in the
  PEAK's sign only (`auspac/aux/dev_panel_diff.py:19`), not D3's lead-lobe reading. The adjudicator maps every SIGN line to `auspac/parity/class_bands.txt`
  (a banded cell, or a `#SIGN` row) and, for each banded cell, reads its lead lobe from the run's DEV_PATHS grid (Q1 to Q80) against the null's grid.
  **Sign leg 5's exchange-rate leg, explicitly, in R0 and MCE, under IO AND D-C:** the `eps_i` `real_exchange_rate_pct` peak must be NEGATIVE (appreciation)
  and, on the DEV_PATHS grid, the largest positive value must be smaller in size than the peak; the integral works against this leg (section 5b), so a lost
  appreciation kills IO and is reported for D-C. The other four legs (unemployment up; GDP, consumption, CPI down) are read the same way.
- K4 (only if K1 to K3 pass, and C2 on IO, C3 and C5 pass) forward walls on the patched joint: W1 or W2 FALSE, the report's verdict line WALLS MISS, W3e
  FALSE, or the witness not invariant, or `AU_PQ_NM`'s late envelope at or over the floor 9.531e-06 (the record sits at 8.21e-06, SMALL, 14 % under it:
  `RDRL1_pf_gates.txt:190`) [stated]. A VOID report or `PF GATES: ABORTED` gives no K4 verdict (a STOP, read by hand).
- K5 the principal's choice: IO passing K1 to K4 is reported FOR THE PRINCIPAL (it reverses "land b"); it is not landed provisionally. **An IO pass is
  not adoption-complete.** These runs leave unmeasured: adoption item 2 (a pilot and Check RC: none is run, IO changes no estimate); item 3 in HY (no HY solve
  in any run; MCE only via the dev panel's T = 100, no ramp, no fallbacks); item 4's Q400 read (the LR mini is T = 200 only); item 5 in HY; and the landing
  battery's own D-rows. The report to the principal lists them as owed before any landing.
`perm:res_AU_G` may be printed, never a kill; `perm:res_AU_HH_OCOR` is not run (R491).
**For E3/E4:** no value is adopted unless identified as defined in section 4, C4 passes, and the workspace pilot route is then specified in a follow-up row.

## 8 Rulings touched (each read in its register entry)
- **R489** (§1.-1214, the principal): "No, stick to following ecb-base/ausm/emma. Neutral is fixed". Test carried: no net-foreign-asset term, no learning r*
  (B1 failed W3e when on). This row adds neither; the integral reads the rule's rate against a FIXED neutral.
- **R490** (§1.-1215, the principal: "yes, step 1"): `au_ga_on` and `au_pd_on` to 0 in all regimes. Not reopened.
- **R491** (§1.-1216, the principal: "implement this ruling"): candidates "are judged on the well-posed permanent shocks (commodity price, world demand,
  efficiency and the other supply arms) and on the walls"; public spending is reported; the private-demand residual is dropped. Test = K1, K4. Also
  "i would prefer a simpler specification that might fail slightly on some legs": the record (candidate b) is the simpler one; IO adds a state.
- **R492** (§1.-1219): a host at or over 0.999 fails W3e only if E(L2) is at least 1e-4 of the shock a quarter. Test = K4, with the floor as printed by the gate.
- **R493** (§1.-1221, the principal): "yes, apply the floor to the witness and land b". Test = K4's witness line; K5 follows from "land b".
- **R470** (§1.-1205, "land"), **R479** (§1.-1210; agent-recommended and PROVISIONAL under the principal's instruction of 2026-11-26, per the entry's heading;
  `RULINGS_INDEX.tsv:480` records its author as "unstated"): the slower part and its calibrated loading; touched by E1 (label), E4 (read), D-A (diagnostic of what R470 cured:
  its test is the standing unemployment gap after a permanent commodity rise and W3e; D-A is expected to FAIL it and is not a candidate).
- **R478** (§1.-1210, agent, PROVISIONAL): partial adjustment at 0.775 and the leaky integral (steps 7, 8). Touched by E3 (read only) and IO.
- **R475** (§1.-1208, the principal: "1. use 1.0; 2. real spread for a real exchange rate (unless you disagree), 3. ... move onto landing"): row EU, under
  which the integral's spread reads the rule's systematic rate `AU_I_SYS` (the entry's "How it arose": the realised-rate integral "forced a policy shock to be
  repaid by an equal cumulated easing"; "The principal liked the candidate (the level term on the rule's rate)"). IO and D-C restore `au_em_a` to 1.0 (its value
  before row SD, REG §1.-1221; which parameter R475's "1.0" names was not determined) and keep that input unchanged; the test it carries here is K3's exchange-rate sign leg on `eps_i`.
- **R273** (§1.-902, the principal): "au_s_rho 0.775 kept (calibrated against F15's 0.98)". Heading read only. Not reopened; P3 is a record.
- **Closed list** (CLAUDE.md): `beta_s_tot = 0.0003`. E2 classifies its bridged port; the value is not re-litigated. **R204** (§1.-781): an impact commodity term is disclosed, not built.
- **R272** (§1.-900, index line read): history is actual data, never proxies. P4's proxy regression can set nothing; the terms-of-trade series is ABS data.

## 9 Run list (cheapest first; the main session runs them; `caffeinate -ims`; `checkcode` on the `.m` first)
| id | kind | min | what it settles |
|---|---|---|---|
| OE3-P | PROBE | 3 | `tools/oe3_probe.m`: S1 to S3, P1 to P4, C4. E1, E2, E3, E4 |
| OE3-N | TIER_D_MCE | 12 | the null patch, `DEV_MCE=1`, `DEV_LR_ARMS` = the eighteen arms, `DEV_PATHS` on: C1, the reference, and the paths for item 3 |
| OE3-R | PROBE | 1 | `tools/oe3_rule_decomp.py` on OE3-N's paths (no MATLAB): the two legs of 3e |
| OE3-A | TIER_D_MCE | 12 | D-A: item 3's counterfactual and C3 |
| OE3-IO | TIER_D_MCE | 12 | IO with the eighteen arms: K1, K2, K3, C2 |
| OE3-C | TIER_D_MCE | 12 | D-C with the eighteen arms (C5 needs its LR rows): what the integral alone adds; sign leg 5 under D-C |
| OE3-S | PROBE | 6 | `tools/oe3_spread_probe.m`, R0 only, about 2 min on each of the N, IO and C joints: C2 (no-shock identity, measured) and the per-arm paths of `AU_I_SYS`, `AU_SPR`, `AU_SEI_L`, `AU_S_BAR` that section 5b's signs rest on |
| OE3-W | WORKSPACE_PILOT | 25 | ONLY if IO passes K1 to K3: `run_pf_gates_only` on the patched workspace joint (no re-estimation is involved, so no pilot): K4 |
A record dev panel is computed only when the cache file for the record joint is absent (`run_dev.sh` RCSV); if it is, `oe3_dev.sh` first runs one warm-up
(`DEV_MCE=1 DEV_SKIP_LR=1`, no patch, DEV_PATHS UNSET, about 16 min: `run_dev.sh` computes the record panel and a null variant panel) so that no record path is appended to run N's paths file.
Minutes for the eighteen-arm runs are my estimate from the four-arm default (not measured). The eighteen arms: `eps_c, eps_eff_bar, eps_eff_wdr, eps_g, eps_hours_bar,
eps_i, eps_pQ_nm, eps_part_bar, eps_pibar_au, eps_pibar_perm, eps_pop_bar_B, eps_pop_wdr, eps_s, eps_tot_perm, eps_tp, eps_ustar_A, eps_ustar_B, eps_wdr_perm`
(`rdp_review_rows_2026-12-02/tools/rv_chain.sh:51`). Batch BV lands first and re-derives `AU_PV_FRB`: if IO is still alive after OE3-W it is re-read once on the BV record before any landing.

## 10 Files the coder must produce (all under this programme's folder)
- `tools/oe3_probe.m`: section 4. Called by name from the repo root with its folder on the path; writes only `evidence/OE3_P.txt`; no `run()`; stops on a failed self-check with the failing number.
- `patches/oe3_pcdv_switch.py <joint>`: the Tier D patch. `run_dev.sh` applies `DEV_SET` BEFORE `DEV_PATCH` (`auspac/run_dev.sh:38-52`), so the new switch cannot be set by
  `DEV_SET`: the patch reads `OE3_K` (0 or 1, default 1) from the environment. Anchors, each asserted exactly once: (i) the line
  `AU_PCDV_L =  AU_PCDV_L(-1)+AU_PCOM_BAR-AU_PCOM_BAR(-1)+res_AU_PCDV_L;` -> `...+au_oe3_k*(AU_PCOM_BAR-AU_PCOM_BAR(-1))+res_AU_PCDV_L;`; (ii) `^parameters\n` gains `au_oe3_k`;
  (iii) `^model;` is preceded by `au_oe3_k = <OE3_K>;`. It asserts `au_oe3_k` is not a substring of, and has no substring among, the declared names, and that no other equation reads `AU_PCDV_L` but `AU_PCIB_L`'s.
- `tools/oe3_dev.sh`: the four Tier D calls: N (`OE3_K=1`), A (`OE3_K=0`), IO (`OE3_K=0 DEV_SET="au_em_a=1.0"`), C (`OE3_K=1 DEV_SET="au_em_a=1.0"`), each with `DEV_MCE=1`.
  **DEV_PATHS must be ABSOLUTE:** `run_dev.sh`'s PANEL runs `dev_panel` with CWD `$WS/auspac/model` (`auspac/run_dev.sh:74-76`), so a relative path resolves
  into the workspace, where `evidence/` does not exist; `dev_panel` then calls `fopen(pf, 'a')` with no check outside the leg's try (`dev_panel.m:89-91`),
  the first write errors and the variant panel does not finish. So: `EV=$AUSPAC_ROOT/research/model_build/programmes/open_economy_beliefs_2026-12-03/evidence`;
  `mkdir -p $EV`; `DEV_PATHS=$EV/OE3_<id>_paths.txt`; and `rm -f` that file before each call, since `dev_panel` APPENDS. Before run N, the script tests for the
  record cache file `$WS/devcache/record_<REC12>_R200_M100_R0MCE_all.csv` and, if it is absent, runs the warm-up of section 9 with DEV_PATHS unset. After each
  call it asserts the paths file exists and is non-empty and the log carries "DEV PANEL: DONE" for the variant (the line "variant 1 -- the dev panel did not
  finish" is a stop). Stops if a MATLAB is running (the `pgrep -f 'MATLAB_R2026[a]'` form); checks "edited joint" line counts (N, A: 3 lines; IO, C: 4) and the record panel's 0.
  After IO and C it runs `python3 auspac/aux/dev_panel_diff.py <IO csv> <C csv>` for C5. Then OE3-S: for N, IO and C in turn, it re-applies the same edit to the
  workspace joint (copy the live joint, the DEV_SET regex of `run_dev.sh:37-46`, then the patch with the same `OE3_K`), asserts the joint's
  `git hash-object` equals the "edited joint" hash that run's log printed, and calls the probe with CWD `$WS/auspac/model`.
- `tools/oe3_spread_probe.m` (OE3-S): CWD `auspac/model` of the workspace, called BY NAME. Env: `OE3_ID` (N, IO or C), `OE3_EV` (the absolute evidence folder).
  It compiles the joint as `dev_panel.m:40-41` does, builds the no-shock path as `dev_panel.m:43` does (`auspac_baseline(200)`, `auspac_simul_bw(..., [2 9 0])`),
  and builds the class arms with `dev_panel.m`'s own arm code (`:15-36`, copied, cited). It writes `evidence/OE3_S_<id>.txt`: (i) C2's four statistics on the
  no-shock path (section 6), the S_BAR difference read against `evidence/OE3_S_N_noshock.mat`, which the N call writes (all endogenous no-shock series); (ii) per
  arm, the shocked-minus-no-shock paths of `AU_I_SYS`, `AU_SPR`, `AU_SEI_L`, `AU_S_BAR`, `AU_S_GAP` and `AU_I_GAP` at Q1, 2, 3, 4, 6, 8, 12, 16, 20, 24, 32, 40, 60,
  80, 120, 160, 200, and the cumulated `AU_SPR` to the real rate's peak quarter. Token `OE3 SPREAD PROBE: DONE`; it stops with the failing number if the joint
  lacks `AU_I_SYS`, `AU_SPR` or `AU_SEI_L`.
- `tools/oe3_rule_decomp.py`: section 3e from a paths file; prints the two legs at Q2, Q8, Q12, Q20, Q40 and their sum against the policy-rate path. `DEV_PATHS` writes a quarter GRID
  (`auspac/probes/dev_panel.m:91`), not every quarter: the script interpolates linearly and prints the closure error; if that error is over 10 % of the trough the legs are reported as approximate.
  Whether the panel's legs include the rule's own inflation input (`AU_PI_GAP_TAR`) was not determined; `cpi_inflation_qtr_pp` is the same object up to the target.
- `tools/oe3_lr_diff.py`: the eighteen-arm long-run report of each arm against run N's, row by row, with K1 and K2 computed and printed as PASS or KILL;
  with `--pair IO C` it prints every row that differs between IO and C (C5: only `eps_tot_perm` rows may) and the NFA rows of section 5b with both verdicts.
- `tools/oe3_walls.sh` (OE3-W): the P2 pattern of `rdp_review_rows_2026-12-02/tools/rv_post.sh` without the pilot; copies the gate report to `evidence/OE3_IO_pf_gates.txt` and proves it is new by its run stamp.
- `patches/apply_OE3_labels.py` (for the landing, run by the main session, not the coder): anchors asserted once each: the `au_pcib_theta` comment in `A` (row UF's `sprintf` at `A:807`) gains the
  estimate's citation; the `au_fr_rho` comment at `A:840` ("ESTIMATED persistence" -> "PORTED persistence (the reference's rho_s; native 0.866)"); one line `PORTED  au_s_tot  # ...` in
  `auspac/aux/provenance_pin.txt`; `UNCLASSIFIED = 35` -> `34` in `auspac/aux/provenance_table_pin.txt` only after the generator's `--check` reports 34. ⚠ Never run
  `make_provenance_table.py` without `--check`: it rewrites the pin. A comment change alters the joint's hash, so the labels ride batch OE's landing battery.
- `evidence/OE3_DISCLOSURE_DRAFT.txt`: the text for one disclosure line (the policy rate eases after a permanent commodity rise; the real-rate band is on the terms of trade; `au_s_tot` unidentified on history).

## What I could not determine
- The record's own item-3 decomposition: no run exists; section 5's shares are arithmetic.
- R273's and R272's entries beyond their headings; the tests they carry.
- Whether `AU_PV_FRB` and the trade deflators are in `dbase_updated.mat` / `get_series` (section 4).
- The time of an eighteen-arm Tier D run, and whether `run_pf_gates_only` accepts a patched joint without a pilot's side files (the R492 live run did it on the live tree).
- Whether the provenance generator accepts a `PORTED` pin line for a bridged value without a rule change (`make_provenance_table.py` was read only at lines 16, 65-75, 206).
- `research/comparators/closure_ecb_frbdf_2026-11-27/` and `exchange_rate_closure_2026-11-24/` (DESIGN, LOG, stages) were read through their register entries only, not file by file.
- The forward anchor (option 1, REG §1.-1215 item 3; XF1 to XF3 not invariant; the TRYM solve reads of §1.-1217 to -1219) is NOT in this row: it needs an HY build and rulings on W3e's control that are the principal's.
- Whether the R0 baseline carries a `res_AU_PCOM_BAR` on the projection (`auspac_baseline.m` read at :281-296 and :1100-1180 only); OE3-S measures it (C2).
- How the LGL1-to-SDL2 change of each real-rate peak (section 5b's brackets) splits between `au_em_a` and `au_wd_on`, which moved together; run C separates the integral's share.
- Which parameter R475's "1. use 1.0" names (the entry's heading was read, its body only at "How it arose" and "The row").

## 11 Verifier findings not accepted
All seven findings of the 2026-12-03 STOP were checked against the source and accepted; the revisions are in sections 1, 2, 4, 5, 5b, 6, 7, 8, 9 and 10.
Three are accepted with a correction of detail:
- Finding 4 calls the class `eps_wdr` arm "a level arm separate from `eps_wdr_perm`". It is a separate row of the class panel, but the SAME shock:
  `ARM eps_wdr kind=level exo={AU_WDR_L} impulse=0.01` (`auspac/probes/class_table_report.txt:23`) and `LRARMDEF eps_wdr_perm | kind=level | size=0.01 |
  exo={AU_WDR_L}` (`rdp_review_rows_2026-12-02/evidence/RDRL1_lr_R0_report.txt`, arm list) [stated]. Its row in 5b therefore carries the panel prediction,
  and its long-run row is `eps_wdr_perm`'s.
- Finding 1 asks for the `eps_i` band "from the size of AU_I_SYS's response". No artefact prints `AU_I_SYS` (it is in no `shock_legs.m` leg), so the band is
  taken from the one measurement of this switch (LGL1 against SDL2, R0 +0.014, MCE +0.057 [stated]) and widened to the upper end the `AU_I_SYS` arithmetic
  allows [inferred]; OE3-S then measures `AU_I_SYS` itself. Also, the finding's own claim that the integral makes `AU_S_BAR` rise after +100 bp holds for the
  early quarters only: on LGL1, with the integral on, the real rate at Q100 after `eps_i` was -0.079 % against -0.017 on SDL2 [stated, the two LR reports'
  dev@T/2], so the systematic spread changes sign later in the cycle; 5b gives the late quarter its own band.
- Finding 3's 1e-10 bar was the spec's own; it is replaced by 1e-8, since `dev_panel.m:41` solves to `dynatol.f` 1e-9 and a 1e-10 bar would fail on solver noise [inferred].

**Fixer pass 3 (2026-12-04), after the second build STOP.** Every finding was confirmed against the build files; none is rejected. Two touch this spec:
- Finding 1(3): the summary line printed `C4 FAIL` beside the DONE token. Taken in its second form: C4 is a control on P2 alone (sections 6 and 7 already
  tied it to E3/E4), so a C4 failure prints `P2 VERDICT: VOID` in place of IDENTIFIED or NOT IDENTIFIED, and the probe's token certifies S1 to S3, P1, P3 and P4 (section 6, C4).
  The build's mirror gives replication-1 coverage of about 39 %, so a VOID P2 is a likely outcome [inferred], not a defect of the run.
- Nit (c): K4 did not read W1, W2 or the report's verdict line, though clause (2) of the adoption rule names W1 and W2 (and the scoreboard's D5 does not
  read W1). K4 now reads them; a VOID report is a STOP, not a KILL (section 7, K4). OE3-W also refuses unless C2 on IO, C3 and C5 read PASS of IO's joint.
- Nit (e): the warm-up takes about 16 minutes, not 8 (section 9).
