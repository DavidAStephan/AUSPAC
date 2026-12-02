<!-- model-sha1: 547db798bba715a568f42edc3f393555f5fa09b0 | repo-head: bf1ff92 | flags:  | written: 2026-12-02 -->

# Verification of the external review against the model: prices and deflators

Read-only. No MATLAB was run. Model of record: `auspac/model/consumption_joint.mod`, joint 547db798bba7 (`model_facts.py --check`: FRESH).
Line numbers `:NNNN` are lines of that file unless another file is named. `[stated]` = read in code, a block report, a disclosure or a
run log; `[inferred]` = my arithmetic or reasoning from stated numbers. Two data reads were made in Python on files under `data/`
(marked "my read"); they are not AUSPAC artefacts and should be repeated in the block's own frame before they are quoted.
Tier D numbers are from the sensitivity runner's logs `evidence/sens/RFS1.out` and `RFS2.out` (R0 only, T=200, no re-mint, not scoreable).

Comments covered: 26, 42, 140, 181, 204, 244, 245, 306, 129, 156, 183, 196, 236, 268, 310, 345, 94, 70, 112, 262, 264, 14, 20, 90.

## Summary

| n | title | verdict | importance for the model |
|---|---|---|---|
| 26 | FR-BDF slack coefficient needs a comparable regressor | DESIGN-CHOICE-RULED (new argument; the R0 test is run) | high |
| 14 | What explains the larger CPI responses | TEST-NEEDED (half run) | high |
| 140 | VA-price speed overrides a native estimate | DESIGN-CHOICE-RULED (R425; Tier D read run, re-mint not) | medium |
| 181 | Constructed quarterly VA deflator | EMPIRICAL-CHECK-NEEDED | high |
| 42 | Deflator speeds depend on trends the projection drops | TEST-NEEDED | medium |
| 204 | Fitted trends and projected speeds | DESIGN-CHOICE-RULED (R465, R466) | low |
| 306 | Dwelling deflator speed: no-trend fit | PAPER-ONLY (the with-trend fit exists and supports 0.07) | low |
| 70 | Seasonality of the quarterly CPI inputs | EMPIRICAL-CHECK-NEEDED | medium |
| 94 | Inflation effect of the unrebased VA target | TEST-NEEDED (a read, no edit) | medium |
| 183 | Energy and food legs read the perceived anchor | DESIGN-CHOICE-RULED (disclosure 26, §1.-1112) | low |
| 264 | Cointegration evidence, wage and price sides | EMPIRICAL-CHECK-NEEDED (the ruling stands) | low |
| 268 | Government deflator's productivity offset | DESIGN-CHOICE-RULED (R461) | low |
| 310 | Full GST pass-through | DESIGN-CHOICE-RULED (row GST) | low |
| 20 | Inflation reversion and the anchor | PAPER-ONLY | low |
| 244 | Dwelling VA deflator's wage leg | PAPER-ONLY (the loading is 0, R420) | low |
| 245 | Phillips-row leg dropped | PAPER-ONLY (the dropped loading is -0.0002) | low |
| 129 | Description of the price target | PAPER-ONLY | low |
| 156 | The price host reads the composite user cost | PAPER-ONLY | low |
| 196 | GDP-deflator pass-through and the margin | PAPER-ONLY | low |
| 236 | Quarterly benchmark method | PAPER-ONLY | low |
| 345 | Energy-import identity, slope 1.014 | PAPER-ONLY | low |
| 112 | Real-wage persistence omits momentum | PAPER-ONLY | low |
| 262 | Sign convention of the markup gap | PAPER-ONLY | low |
| 90 | Deflator rebasing after launch | PAPER-ONLY | low |

No comment in this area is a MODEL-DEFECT: I found no double count, wrong unit bridge or broken identity in the price block.
Three things matter for the model: (a) the 1/0.583 bridge on the demand leg (26, 14) is what puts the monetary CPI trough past the
class band; (b) the price host's momentum lag depends on the within-year indicator of a constructed series (181); (c) the launch
markup gap is not re-based and no add-factor offsets it (94).

---

## 26. The FR-BDF slack coefficient needs a comparable regressor — DESIGN-CHOICE-RULED, new argument (high)

**What the model does** [stated]. `au_pq_ygap_sr = 0.1543739279588336` (`:1799`), set in `auspac/blocks/prices.m:62` as [superseded] (trial settings, or the record before this review, joint 547db798bba7)
`0.09 / pprod('w_qn_nm')`, with `au_w_qn_nm = 0.583`. The leg is `au_pq_ygap_sr*AU_YHAT_NM_DEM` in the price host (`:2951`), and
`AU_YHAT_NM_DEM = au_w_qn_nm*(log(AU_Q_NM) - AU_QN_NM_L - AU_QADJ_NM)` (`:3695`). So the loading on the UNWEIGHTED non-mining market
gap is exactly 0.09. The reviewer's reading of the arithmetic is right.

**The ruling.** Disclosure 3; register §1.-673 (row DH4.3, 2026-09-28): "FR-BDF's aggregate-gap 0.09 maps to 0.09/w_qn_nm" because
`AU_YHAT_NM_DEM` is share-weighted.

**What the reviewer adds, and what I found.** FR-BDF's regressor is the whole-economy gap [stated, wp736: "The French output gap is
calculated as a difference between actual and long run value added"; its Table 4.4.1 lists "ŷ Output gap" and the labour section
separately lists "q̂ Market branches output gap"]. `AU_YHAT_NM_DEM` is the non-mining market sector's CONTRIBUTION to the aggregate
gap. Dividing by 0.583 is like for like only if the other 41.7 % of the economy moves one for one with the non-mining market sector.
If instead the other sectors' gaps are small after a demand shock, the like-for-like loading on the contribution is 0.09, with no
division [inferred]. The register's step assumed the first case and did not test it.

**Test, run** (`evidence/sens/RFS1.out`, R0, year-ended CPI per +100 bp; class band edge -0.157):

| `au_pq_ygap_sr` | eps_i CPI trough | eps_g CPI peak |
|---|---|---|
| 0.1544 (record) | -0.1961 @Q11 | +0.5211 @Q6 |
| 0.09 (no division) | -0.1259 @Q11 | +0.3204 @Q7 |
| 0.0772 (half) | -0.1115 @Q11 | +0.2818 @Q7 |
| 0.3087 (double) | -0.3511 @Q10 | +0.9906 @Q6 |

At the undivided 0.09 the R0 monetary trough is inside the class band. Two cells change sign at 0.09 by a switch of which extreme is
larger: eps_g business investment (-0.879 @Q23 to +0.839 @Q3) and eps_tot_perm year-ended CPI (-0.208 @Q11 to +0.155 @Q2).

**Action.** A ruling question for the principal: keep 0.09 on the sector gap, or 0.09 on the contribution. It should carry one read
that is not yet run: on the record's eps_i and eps_g paths, `AU_Y_GAP` beside `AU_YHAT_NM_DEM/0.583` (if they move together the
division is like for like; if the sector gap is about 1.7 times the aggregate gap it is not). MCE and HY at 0.09 are not run.

**Tier D.** `DEV_MCE=1 DEV_SET="au_pq_ygap_sr=0.09" zsh auspac/run_dev.sh RFV26` for the MCE cell (R0 is done).

---

## 14. What explains the larger CPI responses — TEST-NEEDED, half run (high)

**The demand leg** [stated, RFS1]: the R0 trough moves from -0.196 to -0.112 when the leg is halved and to -0.351 when doubled, with the
real responses nearly unchanged (eps_i GDP did not print as a moved cell at half). So on this build the demand leg carries most of the
monetary CPI response in R0, and the 1/0.583 bridge alone accounts for the excess over the class band (comment 26). The paper's
attribution of the depth of the trough to price-level drift is not supported by this: the reviewer is right that drift sets
cumulative inflation, not the four-quarter extreme.

**The speed** [stated, RFS2 variant 3]: `au_ecm_pac_pq = 0.025` gives -0.2191 @Q12 (record -0.1961 @Q11). Slower correction deepens the [superseded] (trial settings, or the record before this review, joint 547db798bba7)
trough by 0.023. This run does not re-mint the expectation or re-derive `au_pq_pitar` (see 140).

**The closure** is not separated by any run. The wage equation still carries the switched-off terms
`-au_w_rw_gap*diff(AU_RW_L(-1))-AU_RW_L(-1)*au_ecm_pac_w` (`:3161`, both 0), so a read needs no edit.

**Action / Tier D.** `DEV_MCE=1 DEV_SET="au_ecm_pac_w=0.055" zsh auspac/run_dev.sh RFV14` (0.055 is the closed `lambda_rw_lvl`; the [superseded] (trial settings, or the record before this review, joint 547db798bba7)
free estimate was 0.125). A READ for the paper's decomposition, not a re-opening of R423 / R494. I make no prediction of the sign on
the monetary trough from one equation; the cost-push arm eps_pQ_nm should show a smaller wage-price pass-back. Compare with the
null control, and check the no-shock path first (a level term on a host with no rebase can move the baseline).

---

## 140. VA-price speed overrides a significant native estimate — DESIGN-CHOICE-RULED (medium)

**What the model does** [stated]. `au_ecm_pac_pq = 0.05` (`:1754`), IMPOSED by R425 (FR-BDF 2026). Native fit
(`auspac/blocks/prices_block_report.txt:250-254`): 0.0251, s.e. 0.0101, t against 0.05 = -2.46, "DIFFERS from the anchor at 5 %".
The paper's "0.025" is right; disclosure 60 still quotes an older 0.029 (t -1.6) and the report's line 85 an older 0.0216.
The single-equation screen gives 0.0227 (t 0.9) with no trend
(`research/model_build/programmes/close_out_2026-11-13/evidence/a3/pg/ecm_trend_screen.txt`).

**Sensitivity, run** [stated, RFS2 variant 3, R0]: at 0.025, eps_i CPI -0.196 to -0.219; eps_pQ_nm (cost push) consumption -0.249 @Q16
to -0.395 @Q32 and GDP -0.150 to -0.189; eps_s consumption changes sign of its larger extreme (-0.311 @Q8 to +0.406 @Q50);
eps_g consumption -0.677 to -0.830. So the headline monetary CPI is not very sensitive, the cost-push and exchange-rate consumption
cells are.

**Limit of that run** [inferred]. Tier D changes one number. The minted expectation weights (`pe_pq_o`, `pe_pq_hat`) and the derived
anchor coefficient `au_pq_pitar = 1 - L1 - GN - h(...)` (disclosure 60) depend on the speed and were not re-derived, so the variant is [superseded] (trial settings, or the record before this review, joint 547db798bba7)
not exactly homogeneous in the target and its target arms are not valid. A proper read is a screen in a clone (`AUSPAC`'s speed hold
in `prices.m` set to 0.025, pilot, then the panel).

**Action.** No model change proposed. If the principal wants the number for the paper, one screen run.

---

## 181. Sensitivity to the constructed quarterly VA deflator — EMPIRICAL-CHECK-NEEDED (high)

**What the model does** [stated, `data/build_industry_deflators_q.py`]. Market-sector nominal VA = Denton-Cholette proportional
first difference of (market chain volume x the domestic-final-demand deflator), benchmarked to the financial-year current-price totals
(all industries less mining, agriculture, non-market, dwellings). The four quarters after the last published year (2025Q3..2026Q2)
keep the pre-M6 record's values, which were extrapolated on the GDP deflator with the benchmark ratio held (row M6(a), R418; the
builder's comment: "M6's G3 kill: 2026Q2 +0.78 %").

**My read** (`tools/verify_prices_181_indicator_read.py`, output `evidence/verify_prices_181_indicator_read.txt`; the builder re-run
to a scratch file with three other indicators, 1992Q3..2026Q2):

| within-year indicator | sd of q/q inflation | first-order autocorrelation | 2026Q2 level against live |
|---|---|---|---|
| live: DFD deflator, last 4 quarters from the record | 0.545 | 0.435 | 0 |
| DFD deflator throughout | 0.538 | 0.441 | +0.78 % |
| GDP-deflator residual (the series before row M6) | 0.929 | -0.139 | 0 |
| none (volume only, pure Denton smoothing) | 0.454 | 0.912 | -2.65 % |

**What follows** [inferred]. (i) The autocorrelation of quarterly VA inflation runs from -0.14 to +0.91 across indicators that all
meet the same annual totals. The host's momentum lag `au_pq_pac_L1 = 0.5847` (t 7.3) is fitted to that autocorrelation, so the [superseded] (trial settings, or the record before this review, joint 547db798bba7)
reviewer is right that it is not identified independently of the indicator: a good part of it is the persistence of the DFD deflator
plus Denton smoothing. The lag sets the conditional roots (0.83, 0.70; comment 112) and the derived anchor coefficient.
(ii) The launch level differs by 0.78 % between the two ways of extending the series. With the speed 0.05 that is 0.04 % a quarter of
VA inflation at the launch (0.16 pp annualised), and the live series carries a jump of 1.52 % in 2025Q3 at the splice against 0.95
with one indicator throughout.

**Action.** In the prices block's own frame: re-estimate the conditional NLS of `au_pq_pac_L1` and the native speed (a) on annual-only
information (financial-year averages), (b) with the pre-M6 series. If the lag falls well below 0.58 on (a), it is a calibration and
should be labelled so. No model edit before that.

**Tier D (after the estimate).** `DEV_SET="au_pq_pac_L1=<the annual-consistent value>"`; note `au_pq_pitar` must be re-derived
(1 - L1 - GN - h), so a screen is the valid run.

---

## 42. Deflator speeds depend on trends omitted from simulation — TEST-NEEDED (medium)

**What the model does** [stated]. `au_b_ecm_pib = 0.1910` (`:1743`; NW t 4.29) and `au_pmne_ecm = 0.1567` (`:1781`; t 3.66), both
estimated with a linear trend and a trend that stops at 2011Q3 in the target gap of the fit; without them 0.0119 (t 3.30) and 0.0182
(t 2.33) (`prices_block_report.txt:7-8, 27-29`). Rulings R465 and R466; disclosure 90, which already prints the kink-date range
(import prices 0.12 to 0.18 for kinks 2010 to 2017, 0.087 at 2008Q3, 0.008 with a linear trend alone).

**What the reviewer adds.** (i) No cointegration evidence: correct, and the screen has it: Dickey-Fuller on the import-price gap is
-2.5 raw, -0.7 less a linear trend, -2.1 less linear plus a 2008Q3 kink; on the business-investment deflator gap -1.8, -1.4, -3.0
(`ecm_trend_screen.txt:60-74`). The import target is not shown stationary under any of them. (ii) The simulation sensitivity: not run.

**Tier D.** `DEV_SET="au_b_ecm_pib=0.0119,au_pmne_ecm=0.0182" zsh auspac/run_dev.sh RFV42`. Read eps_s (import prices, CPI, the [superseded] (trial settings, or the record before this review, joint 547db798bba7)
relative price of capital goods `AU_RP_K`, business investment), eps_i and eps_tot_perm. Predicted [inferred]: the first-quarter
pass-through does not move (`au_pmne_sr` is estimated directly); the import-price level reaches its target far more slowly, so the
year-ended CPI trough after an appreciation is smaller after the first year and the consumption-deflator level correction is drawn out;
`AU_RP_K` moves less and later, so the user-cost leg of business investment is weaker. The launch add-factors are `-speed x gap`
(below, comment 90) and scale with the variant, so the no-shock path should not move.

---

## 204. Fitted trends and projected adjustment speeds — DESIGN-CHOICE-RULED (low)

Same facts as 42 for the two deflators; for the dwelling-investment host disclosure 90 (iv) gives the profile optimum 0.15 with a
linear trend and 0.07 without. The reviewer's sentence "launch rebasing can absorb a level difference, not a continuing slope" is
correct of the model [stated]: the add-factor is a constant (`auspac/parity/auspac_baseline.m:485-510`), so the projection holds each
relative price at its launch level and the historical slope stops. That is the stated design (disclosure 90: "the projection holds
each target's trend at zero from the launch"). No new test beyond 42's.

---

## 306. Dwelling deflator speed: no-trend fit — PAPER-ONLY (low)

**What the model does** [stated]. `au_b_ecm_pih = 0.07` (`:1744`), CALIBRATED. The fit behind "-0.0052, t -0.71" has NO trend:
`prices.m:2502`, regressors own lag, VA inflation, import inflation, the gap, a constant. The code's own comment two lines down calls
the gap "trending".

**The fit the reviewer asks for exists** [stated, `ecm_trend_screen.txt:64-66`]: the gap trends -1.24 % a year (t -20.1); the speed is
-0.0052 (t -0.7) with no trend, +0.0518 (t 1.5) with a linear trend, +0.0703 (t 1.6) with a 2011Q3 kink, +0.0762 (t 1.8) at the best
kink. So the reviewer's suspicion is right, and the with-trend point estimate is the calibrated value. The model needs no change; the
paper should quote the with-trend fit ("0.05 to 0.08, t 1.5 to 1.8, not significant; calibrated at 0.07") instead of the no-trend one.

---

## 70. Seasonal treatment of quarterly CPI inputs — EMPIRICAL-CHECK-NEEDED (medium)

**What the model does** [stated]. CPI all groups, food, electricity, automotive fuel and gas are ABS 6401 ORIGINAL series
(`data/build_cpi_components_q.py`, `TSEST 10`), log-differenced quarter on quarter; `auspac/blocks/prices.m` has no seasonal step
(no occurrence of "season").

**My read** (quarter dummies on 100*dlog, 1994Q1 on, 130 quarters, `data/abs_cpi_components_q.csv`, `data/abs_cpi_rents_q.csv`):

| series | F(3,126) for quarter effects | share of variance | quarter means less the mean, Q1..Q4 |
|---|---|---|---|
| headline CPI | 1.62 | 3.7 % | +0.02, -0.06, +0.17, -0.13 |
| food | 0.91 | 2.1 % | +0.17, -0.22, -0.03, +0.09 |
| electricity | 4.86 | 10.4 % | +1.46, -1.43, +1.23, -1.27 |
| gas | 18.40 | 30.5 % | +1.03, -1.14, +2.00, -1.88 |
| automotive fuel | 1.28 (2.46 ex 2000-01, 2020-21) | 3.0 % | -0.35, +1.50, +0.02, -1.22 |
| rents | 0.53 | 1.3 % | flat |

(5 % critical value about 2.68.) Headline and food show no significant quarter effect; electricity and gas do, with a Q1/Q3 high and
a Q2/Q4 low of more than a percentage point.

**What follows** [inferred]. The headline input to the rule, the anchor and wage indexation is not materially seasonal. The energy
component is: its law's persistence and the launch residual (the launch quarter, 2026Q2, is a seasonal low for electricity and gas)
are affected, and the consumption deflator's energy leg (0.046) is fitted on a seasonally adjusted deflator against an unadjusted
regressor. Energy is 7 % of CPI (`au_cpi_w_en = 0.07`), so the effect on headline is at most about 0.1 pp in a quarter.

**Action.** In the block's frame: add quarter dummies to the energy law's fit and to the energy leg of the consumption-deflator fit;
report whether `au_en_rho`, `au_en_ecm` and `au_pc_en` move. No Tier D.

---

## 94. Inflation effect of the unrebased VA target — TEST-NEEDED, a read (medium)

**What the model does** [stated]. The host corrects to `AU_PQ_TARGET = AU_PQ_O + AU_PQ_HAT*au_pq_hat_tw` (`:2960`) at 0.05 (`:2951`).
The launch re-bases of the markup gap were deleted and their absence is asserted (`auspac_baseline.m:476-479`, row CO-RB). In the
default baseline mode `'rebase'` the residual-carry block is skipped (`auspac_baseline.m:562`: `if ~strcmp(res_carry,'none') &&
~strcmp(res_carry,'rebase')`), so `res_AU_PQ_NM` is NOT carried. The offset the reviewer allows for does not exist: the whole launch
gap pulls VA inflation at 0.05 a quarter, through roots 0.83 and 0.70.

**Size** [inferred]. The gap's historical sd is 2.2 log points (`ecm_trend_screen.txt`, market VA price). One sd at launch is 0.11 %
a quarter of VA inflation in the first quarter; the consumption deflator takes 0.318 of it on impact. The launch level itself moves by
0.78 % with the extension method (comment 181). I could not read the launch gap without MATLAB.

**Action.** One read, no edit: print `AU_PQ_TARGET - log(AU_PQ_NM)` at the launch quarter from the baseline, and the no-shock path of
quarterly VA and CPI inflation for eight quarters with and without a constant `-0.05 x gap` on `res_AU_PQ_NM`. A forecasting property;
the shock responses do not depend on it.

---

## 183. Energy and food legs read the perceived anchor — DESIGN-CHOICE-RULED (low)

**What the model does** [stated]. `AU_PI_C` (`:3143`): the intercept reads the official target,
`(au_piss_au+AU_PITAR_DEV)*(1-au_pc_rho-au_pc_alpha-au_pc_sm)`, and the two legs read the perceived one,
`(AU_PI_AU_EN-AU_PIBAR)*au_pc_en+(AU_PI_AU_FOOD-AU_PIBAR)*au_pc_food`, with 0.0465 + 0.0949 = 0.1414. The reviewer's -0.141 is exact.
Core CPI nets the same two terms (`:3146`). The energy and food laws are themselves written around `AU_PIBAR` (`:3128`, `:3137`) and
are homogeneous: with all inputs at a common rate their inflation equals that rate whatever `AU_PIBAR` is.

**The ruling.** Disclosure 26 (register §1.-1112, row DV): "Most of what remains on the belief arm is the consumption deflator's
energy and food gap terms; moving those takes that arm to 0.01 % but the target arm back up to 0.21 %, ... so neither was done."
The alternative the reviewer implies was measured and not taken. The reviewer adds the clean statement that the target-reproduction
property needs `AU_PIBAR` equal to the target; that is a paper sentence.

**Tier D (only if re-read on this build).** One-equation edit, anchor text `(AU_PI_AU_EN-AU_PIBAR)*au_pc_en+(AU_PI_AU_FOOD-AU_PIBAR)*au_pc_food`
in `AU_PI_C` and the matching two terms in `AU_PI_AU_CORE`: `AU_PIBAR` to `(au_piss_au+AU_PITAR_DEV)`. Read eps_pibar_au and the
target arm; predicted from §1.-1112: the belief arm's margin falls, the target arm's rises.

---

## 264. Cointegration evidence for the wage and price sides — EMPIRICAL-CHECK-NEEDED, the ruling stands (low)

**What the model does** [stated]. `AU_RW_L = AU_PQ_O-log(AU_PQ_NM)` (`:3164`), one gap. `au_ecm_pac_w = 0` and `au_w_rw_gap = 0`
(R423, confirmed R494 and by the principal on 2026-11-30); the price host corrects it at 0.05.

**The evidence, same gap on both sides** [stated]. Level coefficient in the wage equation: 0.125, t -3.4 (WP1, disclosure 60); screen
+0.135 (t 4.0). Level coefficient in the price equation: +0.0227 (t 0.9). Unit-root tests on the gap: disclosure 60 quotes augmented
Dickey-Fuller -2.48 / -2.88 on the row WP3 definitions; the 2026-11-21 screen, on the gap as it is now (net of capital deepening,
row KD), prints an unaugmented Dickey-Fuller t of -3.7 (price side) and -3.4 (wage side) (`ecm_trend_screen.txt`, market VA price and
wages).

**What follows** [inferred]. There is no contradiction in the model: the data say the gap closes through wages, not prices, and the
ruling puts the correction on prices anyway, disclosed. But the paper's "not cointegrated" rests on a test of an older target; on the
current target the simple statistic rejects a unit root. The answer to the reviewer is: the wage-side evidence is a level coefficient
conditional on the imposed unit vector, not a cointegration test.

**Action.** Re-run the augmented test on the current `AU_RW_L` history (same lag rule as WP1) and quote that. No model change, no
re-opening.

---

## 268. Government deflator: productivity offset — DESIGN-CHOICE-RULED (low)

**What the model does** [stated]. `AU_PI_G = au_rho_pg*AU_PI_G(-1)+au_alpha_pg*(AU_PI_W_NMK-au_prod_pub-diff(AU_PROD_LAB)*100*au_pg_eff_on)
+diff(log(AU_PQ_NM))*100*(1-au_rho_pg-au_alpha_pg)+res_AU_PI_G` (`:3062`), with `au_rho_pg = 0`, `au_alpha_pg = 0.8312`,
`au_prod_pub = 0`, `au_pg_eff_on = 1`. The wage input is `AU_PI_W_NMK`, a smoothing of the market wage (`:3059`), as the reviewer says.
Residual mean on history +0.208 % a quarter (naive t 2.28); -0.025 with no offset (`prices_block_report.txt:11`).

**The ruling.** R461 (the principal, 2026-11-21: no deflator may grow at other than the target in the long run), disclosure 89, which
gives the cost of the alternative: without the offset public consumption rose from 0.234 to 0.324 of nominal GDP over 100 years.

**What the reviewer adds** [inferred]. The near-term cost of the choice: a forecast under-predicts the public deflator by about 0.8 %
a year against its history; on public demand of roughly a quarter of GDP that is about 0.2 % of GDP of nominal public spending per
year of horizon, cumulating. A forecasting disclosure (one sentence), not a properties issue.

---

## 310. Full GST pass-through — DESIGN-CHOICE-RULED (low)

`au_gstpt_lr = 1` IMPOSED, `au_gstpt_sr = 0.3994` estimated (t 3.58) (`:1762-1763`; `prices.m:2438-2452`). The block prints the free
long-run point, 0.759 (`prices_block_report.txt:13`), with no standard error. The reviewer is right that the budget's booking does not
identify pricing; the defensible statement is "imposed at one; the free point is 0.76". `AU_TAU_GST_GAP` moves only on its own shock
(`au_tau_gst_y = 0`), so no standard response depends on it. Action: print the standard error of the ratio in the block report at the
next pilot.

---

## 20. Inflation reversion is not established by the anchor alone — PAPER-ONLY (low)

The reviewer's account of where the target enters is correct of the model [stated]:
- the wage equation reads the official target, `au_w_anchor*(au_pi_ss+AU_PITAR_DEV)/100` with 0.72, plus 0.14 on lagged CPI inflation
  and 0.14 on its own lag (`:3161`);
- every deflator law's intercept reads `au_piss_au+AU_PITAR_DEV` (for example `:2975`, `:3098`, `:3143`);
- the VA host's homogeneity term reads `AU_PITAR_DEV*au_pq_pitar/100` (`:2951`);
- the perceived anchor is `AU_PIBAR = 0.93*AU_PIBAR(-1)+0.07*(0.7*(target)+0.3*lagged CPI inflation)` (`:2591`), so at a constant CPI
  inflation gap it keeps 30 % of the gap, as the reviewer says. It enters through the expectation weights, the user cost (`:2750`),
  the level representation `AU_P_STAR_L` (`:3035`) and the energy and food terms.

So reversion is a property of the whole system, verified on the arms the long-run probe runs, not a consequence of the anchor.
Standing inflation gaps after permanent demand shifts are disclosed (7, 98). No model action; an optional read is the rule-off run on
the permanent-demand arms.

---

## 244. Dwelling VA deflator's wage leg — PAPER-ONLY (low)

`au_phi_w_pdw = 0` (`:1636`), IMPOSED by R420 (register §1.-1149; `dwelling_block_report.txt:242`: the free estimate -0.0421, t -0.89,
wrong-signed), ratcheted EXPECTED in `auspac/aux/auspac_structure_pin.txt:185`. The term in B60 (`:2909`) is written out and inert.
With it at zero the law is an AR(1) in the inflation differential with no other input, so after any shock other than its own residual
the dwelling-to-market price ratio returns exactly (disclosure 60: "the dwelling relative price returns exactly on every arm and
regime"). The paper should say the loading is zero.

---

## 245. Phillips-row leg dropped — PAPER-ONLY (low)

`AU_BS_PI_GAP` (`:2576`) is the reference's belief Phillips row less one leg. The dropped leg's coefficient is `alpha_pc_belief =
-0.0002` (`model_facts.py --prod`; `auspac/blocks/belief_state_eqns.inc:14-15, 61-62`: "piQ's alpha_pc leg (-0.0002) is DROPPED
(DATA-blocked)"). The data reason is stale, as the reviewer suspects: the model now carries the series (`AU_PQ_NM`). The effect is
nil: -0.0002 on a gap of a few tenths of a per cent a quarter. The paper should give the size and drop the data reason.

---

## 129. Description of the price target — PAPER-ONLY (low)

The reviewer is right on both points [stated]. `AU_PQ_O = res_AU_PQ_O+log(AU_W)+au_pq_c0-AU_PROD_LAB-au_kd_on*AU_KDEEP(-1)` (`:2954`):
the markup over trend unit labour cost, net of lagged capital deepening. `AU_PQ_NM_CYC` (`:3077`) is a separate accumulator of VA
inflation less the official target, read by the relative-price objects. `au_pq_ulc_sr = 0` (`:1798`, R423), so the wage-inflation gap
has no direct short-run loading; it enters through `AU_PQ_HAT` (`au_pq_hat_w = 0.4367`, `:2966`) and the minted weights of `pe_pq_o`.

---

## 156. The price host reads the composite user cost — PAPER-ONLY (low)

The regressor is `au_pq_uck_sr*diff(AU_RKB_GAP)` (`:2951`), `au_pq_uck_sr = 0.001878` (the ported 0.1878 with a visible /100 at
`prices.m:63`). `AU_RKB_GAP` (`:2750`) blends the cash-rate and ten-year gaps, an autoregressive term, the perceived-inflation term,
the relative price of capital goods, expected capital gains and the company-tax gap. Not the real long-rate gap. The reviewer's
description is right, including the feedback of the VA price through `AU_RP_K`.

---

## 196. GDP-deflator pass-through and the margin — PAPER-ONLY (low)

`AU_MARGIN_NM = 100*(AU_VN_NM/AU_VN_NM_H - 1)` (`:3722`): residual nominal market VA against output valued at the host price. It is
measured separately from the pass-through numbers: disclosure 26 gives its root-mean-square over 40 quarters (0.03 to 0.05 % of market
VA on demand shocks, 0.38 % on the exchange-rate shock, 0.26 % on the terms of trade, 0.10 % on the belief shock, 0.12 % on a
permanent target rise). "The rest" in the paper is loose, as the reviewer says. Those figures date from row DV and have not been
re-read on 547db798bba7 [inferred from the disclosure's text].

---

## 236. Quarterly benchmark for the VA price observable — PAPER-ONLY (low)

The method is exact in the builder [stated, `data/build_industry_deflators_q.py:102-108, 127-136`]: Denton-Cholette proportional first
difference; the ratio r = benchmarked nominal / (volume x indicator) minimises the sum of squared quarterly changes of r subject to
the four quarters of each financial year summing to the 5204 current-price total; market's benchmark is all industries less the four
other groups; quarters after the last published year hold r. The paper should say this. What it does to the estimates is comment 181.

---

## 345. Energy-import identity — PAPER-ONLY (low)

`AU_PI_M_E = AU_PITAR_DEV+au_piss_au+AU_P_FUEL_AUD_L-AU_P_FUEL_AUD_L(-1)+res_AU_PI_M_E` (`:3107`), an identity by design. On history
the slope is 1.0140, t 177.3, residual sd 0.581 % a quarter (`prices_block_report.txt:9`). The reviewer's arithmetic is right: the
standard error is 0.0057 and the t against one is 2.45 [inferred]. The two histories are therefore not the same series (the residual
sd alone shows it). The paper should say "imposed at one; the free slope is 1.014" and drop "the same ABS index".

---

## 112. Real-wage persistence omits price momentum — PAPER-ONLY (low)

The host carries `au_pq_pac_L1 = 0.5847` (`:1794`, `:2951`). With the target fixed the gap follows [superseded] (trial settings, or the record before this review, joint 547db798bba7)
r^2 - (1 - 0.05 + 0.5847) r + 0.5847 = 0, roots 0.832 and 0.703 [inferred, my arithmetic; the reviewer's 0.83 and 0.70]. Disclosure 60
itself says "the wage and price hosts' own roots are now 1.00 and 0.83". The paper's "AR(1) with root 0.95" is wrong; the disclosure
is right.

---

## 262. Sign convention for the real-wage measure — PAPER-ONLY (low)

`AU_RW_L = AU_PQ_O-log(AU_PQ_NM)` (`:3164`), target less price. The price host's correction is `au_ecm_pac_pq*(AU_PQ_TARGET(-1)-log(AU_PQ_NM(-1)))`,
positive when the price is below target. The model's own comment at `:2398` calls `AU_RW_L` "minus the MARKUP gap". The labour leg
`au_n_rw = 0` (`:2398`, R434), so the sign of that leg is moot in the model. One label in the paper has to change.

---

## 90. Deflator rebasing after launch — PAPER-ONLY (low)

[stated, `auspac/parity/auspac_baseline.m:485-510`] For non-fuel imports, business and dwelling investment, the three export types
and food, the baseline adds `-speed x G` to the law's residual in EVERY projection quarter (`X0(:, j) = X0(:, j) + af`), with G the
law's own error-correction gap in the launch quarter (target less `w x AU_P_STAR_L` less the price, read from the data). It is a
constant, not a decaying, add-factor (`res_decay` defaults to 1). A constant `-speed x G` is the same as moving the target by `-G` for
good: each deflator corrects to its launch relative price, and the original benchmark never reasserts itself. The fitted trend
coefficients do not enter the offset; G is the data gap, whatever trend produced it. Fuel is deliberately not re-based (its launch
quarter carries a spike the correction should revert). The separate nominal valuation add-factors (`AU_PADJ_*`) are a different
object. The paper should state "constant, held for the whole projection".
