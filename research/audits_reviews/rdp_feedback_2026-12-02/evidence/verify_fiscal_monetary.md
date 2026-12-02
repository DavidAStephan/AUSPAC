<!-- model-sha1: 547db798bba715a568f42edc3f393555f5fa09b0 | repo-head: bf1ff92 | flags:  | written: 2026-12-02 -->

# Verification of the external review against the model: fiscal accounts and closure, the policy rule, the term structure and financial present values, house prices

Read-only. No MATLAB was run. Model of record: `auspac/model/consumption_joint.mod`, joint 547db798bba7 (`model_facts.py --check`: FRESH).
A line number `:NNNN` is a line of that file unless another file is named. `[stated]` means read in code, a block report, a register entry or a run log.
`[inferred]` means my own arithmetic or reasoning from stated numbers.

"My read" means Python on `auspac/data/dbase_updated.mat` (`tools/fiscal_monetary_reads.py`; output in `evidence/verify_fiscal_monetary_reads.txt`).
My reads are not AUSPAC artefacts, so repeat one in the block's own frame before quoting it. Where a read reproduces a block number, I say so; where it does not, I say that too.

Tier D results quoted below come from the sensitivity runner's runs in `evidence/sens/` (RFS2 and others). Those are R0 only.

Comments covered: 19, 100, 104, 127, 134, 141, 201, 202, 216, 222, 41, 32, 54, 76, 92, 256, 316, 349, 315, 169, 211, 240, 284, 239.

## Summary

| n | title | verdict | importance for the model |
|---|---|---|---|
| 19 | Smoothing 0.92 an exception to the calibration rule | DESIGN-CHOICE-RULED (R384; review row 5.1) | medium |
| 100 | Perceived and live rules differ beyond persistence | DESIGN-CHOICE-RULED (insulated belief VAR, closed; disclosure 8) | medium |
| 104 | PV_FRB loadings are hard-coded literals | PAPER-ONLY (derivation exists; a guard is missing) | low-medium |
| 127 | Government interest has no private counterparty | DESIGN-CHOICE-RULED (R443; row GI closed by measurement, disclosure 78) | medium |
| 134 | Public-investment speed rests on a dropped trend | DESIGN-CHOICE-RULED (R466, row IGT) | low |
| 141 | Rule estimated on a two-sided HP gap | EMPIRICAL-CHECK-NEEDED (my read: the result holds on a one-sided gap) | low |
| 201 | Fiscal shock persistence set by a data-rejected speed | TEST-NEEDED | medium |
| 202 | Three trend-growth constants in the public-capital chain | PAPER-ONLY (equal by construction, asserted) | low |
| 216 | Live rule's inflation gap omits pi_ss | PAPER-ONLY | low |
| 222 | 0.9600 versus 0.9615 | PAPER-ONLY (two fits) | low |
| 41 | Missing /100 in fiscal property income | MODEL-DEFECT (reporting-only series; nothing reads them) | low |
| 32 | Anchor drift in nominal valuation | PAPER-ONLY | low |
| 54 | Backward forecasts do not follow the live rule | PAPER-ONLY (disclosure 33's clause carries the same over-claim) | low |
| 76 | Belief insulation and lagged policy feedback | PAPER-ONLY | low |
| 92 | R0 ten-year yield not reproducible | PAPER-ONLY (plus a cross-regime construction note) | low |
| 256 | Mislabelled loading on the ten-year yield | PAPER-ONLY | low |
| 316 | Nominal-rate residual qualifies the real-rate identity | PAPER-ONLY (history wedge measured) | low |
| 349 | Government consumption responds indirectly to the cycle | PAPER-ONLY | low |
| 315 | Zero steady-state net worth and a zero balance | PAPER-ONLY | low |
| 169 | Attribution of the fiscal policy-rate overshoot | TEST-NEEDED | low-medium |
| 211 | Nominal GDP imputes prices for omitted expenditure | EMPIRICAL-CHECK-NEEDED (my read: measured) | low |
| 240 | Fuel and nominal conversions, de-drifting conventions | PAPER-ONLY | low |
| 284 | House-price speed identified off dropped trends | DESIGN-CHOICE-RULED (R467, row PHT); the reviewer's test bites | medium |
| 239 | Sensitivity to the post-2021 house-price splice | EMPIRICAL-CHECK-NEEDED (my read: measured) | low |

**One model defect, and it is reporting-only (41).** `AU_YF_H` (`:3353`) adds a fraction-class tax gap to a percent-class interest term. Nothing in the model reads `AU_YF_*`.

**Two reviewer points bite harder than the paper concedes.**

- **284.** The rejection of the reference's house-price speed 0.184 depends on dating the kink at the 2003Q3 splice. The ruling's own grid shows this. On the ABS-only sample the speed is 0.168, and 0.184 is not rejected.
- **127.** The paper argues the unmatched government interest is small "because the rate is slow". The evidence that it is small is a different thing: row GI's measurement, on an older build.

**Three empirical reads were made.**

- **141.** On a one-sided gap the ported unemployment weight is still not rejected, and it becomes significant.
- **211.** Model nominal GDP differs from ABS current-price GDP by up to 5.3 % in the 1990s. The gap is −0.17 % at the launch.
- **239.** The post-2021 splice barely moves the fitted dynamics. It moves the launch gap by 1 pp and the launch momentum by 0.6 pp.

---

## 19. Policy-rate smoothing is an exception to the calibration rule — DESIGN-CHOICE-RULED (medium)

**What the model does [stated].**

- `AU_I_GAP = au_taylor_rho*AU_I_GAP(-1)+au_taylor_pi_r*AU_PI_GAP_TAR(-1)+au_taylor_u_r*AU_U_GAP(-1)+res_AU_I_GAP` (`:2585`).
- Parameter values: `au_taylor_rho` 0.92, `au_taylor_pi_r` 0.0815412, `au_taylor_u_r` −0.0273056 (`:1467-1469`).
- `auspac/blocks/policy_block_report.txt` gives the provenance:
  - the conditional OLS (u-weight held) is rho 0.960038 (t 59.38) and pi_r 0.040731 (t 3.07), T 126;
  - rho is "CALIBRATED 0.92 (R384, §1.-1084)";
  - pi_r is "RE-DERIVED ... the long-run inflation response 1.0193 held";
  - u_r is "unchanged";
  - the ex-floor estimate is 0.9435 (s.e. 0.0200, T 117, t against 0.92 +1.17).
- The code is `policy.m:126-129` (R384) and `:136-160` (review row 5.1).

**Evidence.**

- The calibration is a ruling: R384 (register §1.-1084, the principal: "Faster rule, Taylor principle held"). Disclosure 33 states that it overrides the estimate.
- The reviewer's arithmetic is right [inferred]:
  - the cumulative own-lag multiplier is 1/(1−0.92) = 12.5 against 1/(1−0.96) = 25;
  - holding u_r while lowering rho halves the long-run unemployment gain, from −0.0273/0.04 = −0.68 to −0.34.
- Disclosure 33 already says the second point: "−0.34 pp per pp (−0.71 with the estimated smoothing)".
- The reviewer adds a test the ruling did not report: the troughs and class bands at 0.9435. Tier D run RFS2 variant 1 has it, in R0 only. That run set `au_taylor_rho=0.9435`, with pi_r and u_r both scaled so that both long-run gains are held (`evidence/sens/RFS2.out`). Against the record: [superseded] (trial settings, or the record before this review, joint 547db798bba7)
  - **+100 bp, R0:**
    - GDP −0.324 % @Q10 → −0.367 % @Q12; the R0 class band is −0.68..−0.147, so both are inside.
    - Consumption −0.268 % @Q13 → −0.317 % @Q15; the R0 band is −0.30..−0.152 (`class_bands.txt:173`). The record is inside; the variant is outside by 0.017.
    - CPI year-ended −0.196 → −0.221 pp. The class band is −0.157..−0.054, so both are outside: the record by 0.039 and the variant by 0.064. The RBA band is −0.25..−0.10, so both are inside.
  - **Government spending:** the policy rate peaks at +0.427 → +0.337 pp annualised. The band is 0.22..0.28, so both are outside, the variant by 0.057.
- MCE and HY were not read at 0.9435.
- The R384-consistent ex-floor variant was not run either. That variant is what `AUSPAC_RULE=exfloor` ships: u_r unchanged and pi_r re-derived.

**Action.**

- Paper: present 0.92 as a ruled calibration and an exception. Give the two fits and the simulated-timing reason separately, and state that u_r's long-run gain is not held.
- Model: none owed.
- If the principal wants the comparison, read MCE: `DEV_MCE=1 DEV_SET="au_taylor_rho=0.9435,au_taylor_pi_r=0.05758847591038826,au_taylor_u_r=-0.01928458"`. Also read the R384-form variant, `DEV_SET="au_taylor_rho=0.9435,au_taylor_pi_r=0.05758847591038826"`. [superseded] (trial settings, or the record before this review, joint 547db798bba7)
- Prediction [inferred]: deeper and later troughs. Consumption in R0 moves outside its band, and the fiscal policy-rate peak moves toward the band.

## 100. Perceived and live policy rules differ beyond persistence — DESIGN-CHOICE-RULED (medium)

**What the model does [stated].**

- The perceived rule is `AU_BS_I_GAP = AU_BS_I_GAP(-1)*0.93+AU_BS_PI_GAP(-1)*0.0294-0.048*AU_BS_U_GAP+res_bs_i_gap` (`:2570`). It uses the belief inflation gap and **current** belief unemployment.
- This is the frozen reference companion's row: `archive/aux/aux_consumption.mod:52-53,184` (a1_i 0.93, alpha_i 0.0294, beta_u_belief 4.80 on a fraction gap = 0.048 per pp).
- The live rule (`:2585`) uses `AU_PI_GAP_TAR` (`:2597`), measured against the target path, and **lagged** unemployment.

**Evidence [inferred, from the stated coefficients].** The reviewer's long-run gains are exact:

| | perceived | live |
|---|---|---|
| inflation gain | 0.0294/0.07 = 0.42 | 0.0815/0.08 = 1.02 |
| unemployment gain | −0.048/0.07 = −0.69 | −0.0273/0.08 = −0.34 |

The two inflation gaps are different objects: the belief gap against the belief anchor, the live one against the target path.

The split is deliberate:

- It is the insulated belief VAR, a closed item in CLAUDE.md's list, and disclosure 8.
- The policy block report says: "the perceived/realized wedge is production's own configuration ... disclosed rather than repaired".
- §1.-1072 and §1.-1073 record that R376 and R384 did not touch the belief rate law.

The reviewer's new point is that the R0/HY/MCE comparison does not isolate this wedge. That is true [inferred]:

- MCE replaces the PAC expectations by the model-consistent recursion, so it removes the belief rule as well as the backward forecast.
- HY keeps the belief PAC expectations (memory: HY keeps belief expectations).

**Action.**

- Paper: a side-by-side table of the two rules, with gap definitions, timing and long-run gains. Qualify "estimated on Australian data" as calibrated persistence, a re-derived inflation weight and a ported slack weight. Say that the perceived rule's 0.42 is not a Taylor-principle test.
- Model: none. A Tier D decomposition is not clean. Editing `:2570` changes the belief state path, but the PAC h-vectors and the R0 present-value literals were minted on the 0.93 law. A real isolation needs a re-mint at the screen.

## 104. Financial present values use hard-coded literals — PAPER-ONLY, with a guard recommendation (low-medium)

**What the model does [stated].** The R0 present value is `AU_PV_FRB = 2.0945*AU_BS_G_GAP ... +6.240296825252*AU_I_GAP ... -(AU_I_US-AU_IBAR_US)` (`:2741`).

The literals are written by `auspac/model/apply_review_rows.m:745-768` from its table `uf_t`:

- Twelve entries are typed numbers, minted by `research/model_build/programmes/exchange_rate_closure_2026-11-24/tools/gen_uf_pv.m`.
- That tool builds the expected real short-rate spread, discounted at 0.92, as a loading row from the frozen reference companion `archive/aux/aux_consumption.mod`. It uses `build_pv_var.m`'s construction with the three anchors removed.
- It has two controls. It reproduces the stored `AU_PV_I_UIP` and `AU_PV_PID` literals to 1e-9, and reproduces stage S9's undiscounted row at beta = 1 to 1e-8.
- The two US entries are re-derived at every build from the live US laws, with a brute-force control (`apply_review_rows.m:725-741`: rows MC2 and MC9).

**Evidence.**

- The derivation exists and is controlled.
- The inputs of the twelve typed entries are the frozen reference companion, held byte-identical by Check FZ. The dd belief core matches it on the row checked: `:2570` is aux_consumption's i_gap row in percent units.
- Nothing re-mints the twelve if the belief core or the 0.92 discount changes. The only build-time assert is on the US belief law (`apply_review_rows.m:731`).
- No literal is stale today [stated for the rate row; inferred for the rest from the freeze].

**Action.**

- Paper: name the generator, the discount, the companion and the controls.
- Model hygiene, no IRF change: add an assert in `apply_review_rows.m` beside MC2's that the belief rows the literal reads (`AU_BS_I_GAP`, `AU_BS_PI_GAP`, `AU_BS_U_GAP` and others) are byte-identical to the rows the literal was minted on. This is the self-asserting pattern CLAUDE.md asks for when an artefact can go stale.

## 127. Government interest has no private counterparty — DESIGN-CHOICE-RULED (medium)

**What the model does [stated].**

- `AU_B_G` (`:3299`) books interest as `(AU_I_G_GAP+au_i_ss+au_tp_ss+AU_PITAR_DEV)/100*(AU_W_G_GAP(-1)+au_w_G_ss)*AU_YEN(-1)/AU_YEN` less its steady-state counterpart.
- With the rate gap at zero, the deviation is (1.0491+0.3)/100 = 1.349 % a quarter on `AU_W_G_GAP(-1)`, scaled by YEN(-1)/YEN. The reviewer's 1.35 % is exact.
- The household balance `AU_B_H` (`:3302`) receives only `AU_I_H_GAP/100*(-(w_G_ss+w_F_ss+w_N_ss))`. That is the rate gap on the steady-state stocks, not interest on `AU_W_G_GAP`.
- `AU_B_ROW = -(B_N+B_H+B_G+B_F)` (`:3332`) is the residual, and nothing reads it.
- Household property income `AU_PROPN` (`:3899`) is the distributable surplus net of company tax and royalties. It contains no government interest.
- The interest does reach households, but only as a **cost**: `AU_B_G` → `AU_TAU_G_GAP` (`:3293`, the stabiliser) → `AU_TR_H_FISC` and `AU_TR_H_REAL_GAP` (`:3329`, `:3386`, pass-through 0.743) → household income (`:3395`).

**Evidence.** The paper's reason ("the government's rate is a slow average of the ten-year gap, so the omission is small") is not the evidence.

The evidence is row GI. Disclosure 78 says: "ROW GI IS NOT LANDED AND IS CLOSED BY MEASUREMENT ... It moved 2 cells of 403 by 0.02 or more ... So line 74's 'government interest is paid to no private account' STANDS as a disclosed property". The ruling is R443 (§1.-1181).

That measurement was made on CITL1 (2026-11-16). Since then the transfer chain, the consumption target (HH3) and the exchange-rate closure have changed.

The reviewer is right that the late consumption trough after a spending shock reads the debt and transfer path. That trough is R0 −0.677 % @Q45 on this build (`evidence/sens/RFS2.out`, record column).

**Action.**

- Paper: replace the "slow rate" argument with row GI's measurement and its build.
- If re-read: re-apply row GI in a dev workspace on 547db798bba7 (`research/model_build/programmes/close_out_2026-11-13/tools/apply_FI.py --rows GI`). It needs the baseline's reference fill `X_AU_PINTREF`, so it is not a plain Tier D `DEV_SET`. Read the eps_g consumption trough, its quarter and the class band in R0 and MCE.
- Prediction [inferred]: the late consumption trough gets shallower, because households receive the interest the stabiliser makes them pay for. The change should be small, consistent with GI's 2 of 403 cells.

## 134. Fast public-investment speed rests on a trend the model drops — DESIGN-CHOICE-RULED (low)

**What the model does [stated].**

- The law is `diff(log(AU_IG)) = au_g_g/100+au_rho_ig*(...)+au_b_ig*(AU_QN_G_TARGET(-1)+au_ig_tar_const-log(AU_IG(-1)))+res_AU_IG` (`:3254`), with `au_b_ig` 0.4348 and `au_rho_ig` −0.1368.
- `fiscal_block_report.txt:20-23`: "ROW IGT (R466): a linear target trend in the fit, OUT of the law (t +4.53 ...); the fit with no trend: momentum −0.3152, error correction +0.0722".

**Evidence.** Ruling R466 (§1.-1202) adopted the trend-in-the-fit method across four ECMs. Its Tier 0 for public investment had the evidence the reviewer asks about:

- the speed is 0.448 on the sample to 2019Q4;
- kinks add nothing;
- the de-trended gap's Dickey-Fuller t is −6.5.

The reviewer adds no new test. Their concern is the transfer of a trend-conditional speed to a law with no trend, and R466 ruled that method knowingly.

**Action.**

- Paper: say the speed is conditional on the trend and give the no-trend value.
- Optional read: `DEV_SET="au_b_ig=0.0722,au_rho_ig=-0.3152"`. The law is a simple ECM with no minted PAC expectation, so Tier D is valid. [superseded] (trial settings, or the record before this review, joint 547db798bba7)
- Prediction [inferred]: public investment converges more slowly to its target after any shock that moves potential, such as eps_eff_bar or eps_pop_bar. Spending-shock GDP is barely moved.

## 141. Policy rule estimated on an ex-post two-sided HP gap — EMPIRICAL-CHECK-NEEDED; read made (low)

**What the model does [stated].** `AU_UBAR = hp_trend(Ul, 1e5)` (`auspac/data/build_dbase.m:500`) is two-sided over the whole raw sample. The gap history is the ABS rate less that trend (`:619`, row SP.M9, R308).

**Evidence (my read; `evidence/verify_fiscal_monetary_reads.txt`).** Two controls hold:

- The conditional fit is reproduced to 8 digits: rho 0.960038, pi_r 0.040731.
- The u-free fit on the 1996Q1-onward sample is 0.9600 / 0.0420 / −0.0218. That matches the block's printed native 0.960045 / 0.041934 / −0.021843, which suggests dyn_ols's sample starts there.

I then built a one-sided HP(1e5) gap from the dbase's observed rate (`AU_U_OBS`). Each quarter's trend is the end-point of an HP filter run on data up to that quarter. On 1996Q1..2026Q2:

| fit | rho | u_r | t of u_r against −0.0273 |
|---|---|---|---|
| record gap, u_r free | 0.9600 | −0.0218 (s.e. 0.0146) | +0.38 |
| one-sided gap, u_r free | 0.9733 | −0.0297 (s.e. 0.0105) | −0.23 |
| one-sided gap, u_r free, ex-floor | 0.9523 | −0.0334 (s.e. 0.0112) | −0.54 |

The one-sided gap also makes u_r significant against zero (t −2.8). Conditional on the ported weight, rho moves from 0.9565 to 0.9734 on the same sample.

So the non-rejection of the carried weight survives a real-time-style gap, and the gap makes the slack weight better identified. Smoothing rises by about one standard error. That is in the direction that makes the calibrated 0.92 a larger departure.

Caveats [inferred]:

- My one-sided filter starts in 1993, so the early trend is noisy. The one-sided gap is +0.37 pp higher on average.
- The dbase starts in 1993, so my two-sided HP differs from `AU_UBAR` by up to 1.3 pp. `AU_UBAR` is filtered on the longer raw series.

**Action.**

- Paper: add the one-sided robustness, repeated in the block's frame.
- Model: none.

## 201. Fiscal shock persistence set by a data-rejected speed — TEST-NEEDED (medium)

**What the model does [stated].**

- The law is `diff(log(AU_G)) = au_g_g/100+au_ecm_pac_g*(AU_G_O(-1)-log(AU_G(-1)))+au_g_pac_L1*(...)+res_AU_G` (`:3245`), with `au_ecm_pac_g` 0.05 ported from FR-BDF's b0_g and `au_g_pac_L1` 0.
- The class arm is a one-quarter `res_AU_G` pulse of 0.0438 (`auspac/probes/io_account_probe.m:18`).
- The half-life is ln 0.5 / ln 0.95 = 13.5 quarters, as the reviewer says [inferred].
- `fiscal_block_report.txt:27-29`: native EC −0.0013 (s.e. 0.0135); "ANCHOR TEST ... t vs anchor −3.81 ... DIFFERS".

**Evidence.** The data reject 0.05 **toward zero**. A native error correction of zero means the data make G *more* persistent than the model, not less [inferred].

`au_ecm_pac_g` appears only at `:1966` and `:3245`, so Tier D is valid.

The class band mixes persistences: FR-BDF's arm is "transitory" and ECB-(RE)BASE's "sustained" (`class_bands.txt:88`). The reviewer's point stands: the peak normalisation does not equalise the spending paths. I found no ruling on b0_g beyond the port (P66).

**Tier D.**

- `DEV_MCE=1 DEV_SET="au_ecm_pac_g=0.10"` (half-life 6.6 q), and `DEV_SET="au_ecm_pac_g=0.025"` (half-life 27 q).
- Read eps_g: GDP peak, policy-rate peak, CPI year-ended peak, the late consumption trough and unemployment.
- Prediction [inferred]:
  - the impact GDP multiplier barely moves, since the pulse peaks at Q1 in every variant;
  - at 0.10 the policy-rate and CPI peaks fall and the late consumption trough shallows and comes earlier;
  - at 0.025 the reverse.
- The result gives the comparison a persistence bracket.

## 202. Three trend-growth constants in the public-capital chain — PAPER-ONLY (low)

**What the model does [stated].**

- `au_g_g` and `au_g_y` are both 0.5536810775594332 (model_facts), set from `auspac_bgp_rate` (`fiscal.m:1170`, `exports.m:264`).
- On the projection `AU_G_QNM = 100*(g_EFF+g_LSUP)` (`auspac/parity/auspac_baseline.m:994`).
- The R69 guard asserts that rate equals `auspac_bgp_rate` to 1e-12 and equals the compiled `au_g_y` to 1e-10 (`auspac_baseline.m:933-947`).

**Evidence [inferred from `:3257-3266`].**

- `AU_K_G_G` is capital growth relative to `AU_G_QNM`. On a balanced path it equals (g_g − g_qn)/100, and `AU_K_G_L` then grows at g_g whatever g_qn is.
- `AU_YSTAR_NMK_G` adds κ·`AU_K_G_G`. So non-market potential growth would carry κ(g_g − g_qn) if the rates differed.
- The rates do not differ: g_g = g_y = g_qn on the projection, by construction and by assert. `au_g_g` itself is not asserted against the projection; it is equal by value.

**Action.**

- Paper: state that the three rates are one rate on the projection and cite the guard.
- Optional model hygiene: extend the R69 assert to `au_g_g`.

## 216. Live rule's inflation gap omits the steady-state target — PAPER-ONLY (low)

**What the model does [stated].** The live rule's gap is `AU_PI_GAP_TAR = 100*diff(log(AU_PQ))-au_pi_ss-AU_PITAR_DEV` (`:2597`), with `au_pi_ss` 0.625.

**Evidence.** The model is centred correctly. Only the paper's display (§3) drops pi_ss.

**Action.** Paper: print (π − π^ss − π^tar).

## 222. Smoothing estimate 0.960 here, 0.9615 elsewhere — PAPER-ONLY (low)

**What the model does [stated].** There are two fits.

- **0.9615 (0.961496)** is the SP.M9 estimate on the **belief** inflation gap (`AU_PI_GAP`). R384 (§1.-1084) re-derived pi_r from it: pi_r = 0.041623 × 0.08/0.038504 = 0.086481, long run 1.081. Its rate path (+0.27 pp at Q32) motivated R376 and R384 (§1.-1072).
- **0.9600 (0.960038)** is the estimate on the **target-path** gap after row WT (R401). It is the fit the shipped pi_r 0.0815 is re-derived from (`policy_block_report.txt`; disclosure 33).

**Evidence.** The reviewer's long-run gains (1.06 and 1.02) are right [inferred]. The simulation that motivated the calibration used 0.9615 under the belief-gap rule. It was not re-run at 0.9600 on the target gap; R0 at 0.9615 on this build is RFS2 variant 2.

**Action.** Paper: name both fits and say which one the motivating simulation used.

## 41. Missing unit conversions in fiscal property income — MODEL-DEFECT, reporting-only (low)

**What the model does [stated].**

- `AU_YF_F = AU_I_F_GAP*au_w_F_ss-AU_TAU_F_GAP` (`:3347`)
- `AU_YF_G = AU_I_G_GAP*au_w_G_ss` (`:3350`)
- `AU_YF_H = AU_TAU_G_GAP+AU_TAU_N_GAP+AU_TAU_F_GAP+AU_I_H_GAP*(-(w_G+w_F+w_N))` (`:3353`)
- `AU_YF_N = AU_I_N_GAP*au_w_N_ss-AU_TAU_N_GAP` (`:3356`)

The balance equations divide the same interest terms by 100: `AU_B_F` (`:3296`), `AU_B_H` (`:3302`) and `AU_B_N` (`:3305`).

The `AU_I_*_GAP` series are percent a quarter (`:3275-3284`, from `AU_I10Y_GAP`). The `AU_TAU_*_GAP` series are fractions of GDP (they enter `AU_B_G` beside `AU_REV_RES_GAP/100`).

**Evidence.**

- In practice only `AU_YF_H` mixes units. `AU_TAU_F_GAP` and `AU_TAU_N_GAP` are identically zero: `:3287` and `:3290` have no shock, and `fiscal.m:485` asserts them zero on history. `AU_YF_F` and `AU_YF_G` are therefore single-term percent-class series, and `AU_YF_N` is zero (w_N_ss = 0).
- `AU_YF_H` adds the fraction-class `AU_TAU_G_GAP` to a percent-class interest term.
- No equation of the joint reads any `AU_YF_*`: grep shows only their definitions, and `auspac/blocks/fiscal.mod:756-772` says "REPORTING-ONLY ... (R367)". The error changes no simulated variable. It is a ported reporting identity (production's form, `fiscal.mod:749-751`).

**Action.**

- Fix in `auspac/blocks/fiscal.mod:757-772` and its history builder `fiscal.m:431-434`: put `/100` on each `AU_I_*_GAP*w` term, as in `AU_B_*`.
- Prediction: 0 cells move. That is the control that the series are read by nothing.
- Alternatively, delete the four series.
- Tier D is not needed.

## 32. Anchor drift in nominal expenditure valuation — PAPER-ONLY (low)

**What the model does [stated].**

- `AU_MN_L = log(AU_M)+AU_P_M_L/100` (`:3038`), and the same for `AU_IBN_L`, `AU_XN_L`, `AU_CN_L`, `AU_IHN_L` (`:3041-3050`) and `AU_GN_L` (`:3068`). These are anchor-net and read by nothing.
- The valuations nominal GDP uses restore both the anchor and the add-factor: `AU_EN_C = AU_HH_COR*exp((AU_P_C_L + AU_P_STAR_L + AU_PADJ_C)/100)` (`:3755`), likewise `AU_EN_IB`, `AU_EN_IH`, `AU_EN_G`, `AU_EN_IG`, `AU_EN_X_*` and `AU_EN_M` (`:3758-3785`).
- `AU_YEN` (`:3788`), the expenditure shares (`:3809`, `:3812`) and the trade balance in the NFA law read the `AU_EN_*`.

**Evidence.** The reviewer read the displayed reporting series as the valuation. The model values at P + P* + PADJ throughout the nominal accounts.

**Action.** Paper: display `AU_EN_*` as the valuation, and label `AU_*N_L` as anchor-net reporting series.

## 54. Backward forecasts do not follow the live policy rule — PAPER-ONLY (low)

**What the model does [stated].**

- In R0 the ten-year present value is `AU_PV_I = 0.03*AU_I_GAP+0.97*(... +0.2062*AU_I_GAP ...)+ (AU_IBAR-au_iss_dom)` (`:2873`).
- The exchange rate's present value is `AU_PV_FRB = ... +6.2403*AU_I_GAP ...` (`:2741`).
- Both read the **current realised** live rate gap. The loadings project it under the belief companion's laws (0.93, perceived feedback), not under the live rule.
- The +100 bp arm fires both `res_AU_I_GAP` and `res_bs_i_gap` (`auspac/parity/shock_defs.m:65`, `monetary_irf.m:168`).
- In HY and MCE the yield is `(1/40)*sum AU_I_GAP(+k)` (`consumption_joint_mce.mod:2673`), and `AU_PV_FRB` is the model-consistent recursion (`:2677`).

**Evidence.** The reviewer is right on both passages. The same over-claim is in disclosure 33's superseding clause: "they read the live policy-rate gap, so they follow the rule's path" (review row 2.1, §1.-1168).

**Action.** Paper, and disclosure 33's clause: the shared surprise and the realised input are one thing, the projection under the perceived law another.

## 76. Belief insulation and lagged policy feedback — PAPER-ONLY (low)

**What the model does [stated].** Same as 54. `AU_I_GAP` reads lagged gaps (`:2585`), so it is predetermined within the quarter.

**Evidence.** The timing explains why the belief VAR stays untouched. It does not establish stability. Stability evidence is the battery: the model converges in R0, MCE and HY on IHEL1 (register §1.-1234), and the forward walls hold.

**Action.** Paper: cite the walls and convergence, not the timing, as the stability evidence.

## 92. The backward ten-year yield is not reproducible — PAPER-ONLY, with a construction note (low)

**What the model does [stated].**

- `AU_I10Y_GAP = AU_PV_I+AU_TP_GAP+res_AU_I10Y` (`:2735`), with `AU_PV_I` as in 54 (`:2873`).
- The construction is the reference's `build_pv_var.m` (`archive/aux/build_pv_var.m:28,41`): pv_i(t) = (1−κ)·E_t Σ_j κ^j i(t+j) with κ = 0.97, and the anchors pass through one for one. The reference's literal is `archive/au_pac.mod:2825`, on last quarter's states.
- The dd form is the recursion pv(t) = 0.03·i(t) + 0.97·E_t pv(t+1), with the inner literal applied to this quarter's states. The inner `AU_I_GAP` loading 0.2062 is (1−κ)·e_i'(I−κΦ)⁻¹Φ on the companion [inferred from the construction].
- The total direct loading on `AU_I_GAP` is 0.03 + 0.97 × 0.2062 = 0.230 [inferred].
- The two realised price series are `(AU_PI_M-au_pi_ss)` and `100*AU_DPCOM`.
- The reference's third realised term, `piQ` (loading −0.0000213), is not carried. The belief inflation row reads `(AU_PI_M-AU_PIBAR)` (`:2576`), while the yield reads `(AU_PI_M-au_pi_ss)`.

**Evidence.**

- Everything the reviewer asks for exists in code. The paper does not state it.
- A cross-regime point the reviewer touches [inferred]: R0's yield has geometric weights 0.03·0.97^j over an infinite horizon, and 0.97^40 = 0.30 of the weight lies beyond 40 quarters. HY and MCE use a flat 40-quarter average (build_joint_mce.m "Form A", R-B3(a), register §1.-89). For a rate path with persistence 0.92 the impact loadings are close: 0.03/(1−0.97·0.92) = 0.28 against (1−0.92^40)/(40·0.08) = 0.30. So the regime comparison of the yield is roughly like for like on a transitory shock, less so on persistent ones.

**Action.** Paper: give the dated formula, κ = 0.97, the two price inputs, and the different forward construction.

## 256. Mislabelled loading on the ten-year yield — PAPER-ONLY (low)

**What the model does [stated].**

- `AU_RKB_GAP = (au_rkb_wcash*AU_I_GAP+(1-au_rkb_wcash)*AU_I10Y_GAP)*au_rkb_i10y+au_rkb_ar_L1*AU_RKB_GAP(-1)...` (`:2750`).
- `au_rkb_i10y` is 0.1092588194, which is exactly 1 − `au_rkb_ar_L1` (0.8907411806), so the long-run pass-through from the blend is one.
- `au_rkb_wcash` is 0.25, "CALIBRATED, the archived reference's cash-rate share" (`:2408`).
- The impact loading on the yield is 0.1093 × 0.75 = 0.082 [inferred], as the reviewer says.

**Evidence.**

- The reviewer is right. The calibrated objects are `au_rkb_ar_L1` (row SP.H2aR4, R326) and `au_rkb_wcash`. `au_rkb_i10y` follows from `au_rkb_ar_L1`.
- One labelling inconsistency in the block report: `financial_block_report.txt:255-257` lists both under "estimated (dyn_ols):", then `:259-261` lists them under "IMPOSED (calibrated, ROW SP.H2aR4, R326 ...)". This belongs with TRIAGE item H, the provenance labels.

**Action.**

- Paper: correct the attribution and separate transmission from size.
- Report label: fix in `financial.m`.

## 316. The nominal-rate residual qualifies the real-rate identity — PAPER-ONLY (low)

**What the model does [stated].**

- `AU_E_L = AU_E_L(-1)+res_AU_E_L+ΔAU_S_GAP+ΔAU_S_BAR+ΔAU_PQ_NM_CYC-ΔAU_PCM_F_L` (`:3086`).
- `AU_PCM_AUD_L = AU_E_L+AU_PCM_F_L` (`:3089`).
- `AU_RER_PQ_GAP = (AU_PCM_AUD_L-AU_PQ_NM_CYC)/100` (`:3155`).
- So 100·rer^pq − (S_GAP + S_BAR) = Σ res_AU_E_L + const.
- On the projection `res_AU_E_L` is zero unless shocked, so the identity holds up to the launch constant.

**Evidence (my read).**

- On history, E + PCM_F − PQ_NM_CYC − (S_GAP + S_BAR) runs from −16.1 (1993) to −5.2 (launch), with sd 2.8 pp.
- `res_AU_E_L` is non-zero in 133 of 134 quarters, mean +0.08 and sd 0.59.
- So the two real-rate measures drift apart by about 11 pp over the sample.
- This matters for estimation [inferred]. The import-price law reads `AU_PCM_AUD_L` (`:3095`, `:3098`), the price-deflated measure, while the exchange-rate law is estimated on `AU_S_GAP`. On history they are not one object. The overlap with the trade and exchange-rate reviewer's comments should be checked there.

**Action.** Paper: "one object up to a launch constant on the projection; on history the difference is the cumulated residual (about 11 pp over 1993–2026)".

## 349. Government consumption can respond indirectly to the cycle — PAPER-ONLY (low)

**What the model does [stated].**

- `AU_G_O = res+au_fisc_tar_const+au_g_share*AU_QN_GC_TARGET` (`:3248`).
- `AU_QN_GC_TARGET`'s growth (`:3272`) nets to `diff(AU_YSTAR_L)+X_AU_GKREF` [inferred algebra, `au_chi_gnmk` = `au_gk_on` = 1]. That is aggregate potential growth plus a reference fixed on the no-shock path.
- `AU_YSTAR_L` reads the actual capital stock `log(AU_K)` (`:3479`).

**Evidence.** In the record panel (`evidence/sens/record_547db798bba7_R200_M100_R0_all.csv`), government consumption moves on shocks that have no direct G leg:

| shock | G response |
|---|---|
| +100 bp | −0.084 % @Q55 |
| term premium | −0.090 % @Q58 |
| consumption | −0.015 % @Q54 |
| inflation-anchor shock | +0.195 % @Q63 |

The reviewer is right. G responds slowly to anything that moves capital.

**Action.** Paper: "no direct cyclical leg; G follows potential, which moves with the capital stock".

## 315. Zero steady-state net worth does not imply a zero sector balance — PAPER-ONLY (low)

**What the model does [stated].**

- `AU_B_N = au_w_N_ss*AU_I_N_GAP/100` (`:3305`), with no other term, and `au_w_N_ss` is 0.
- `AU_W_N_GAP = AU_B_N+0.98*AU_W_N_GAP(-1)` (`:3317`).
- `fiscal.m:485-490` asserts B_N and W_N_GAP zero on history.

**Evidence.** The fourth sector's flow equation has no flow other than interest on its steady-state stock. That missing flow is the restriction the reviewer asks for.

**Action.** Paper: show B218 and say it carries only that term.

## 169. Attribution of the fiscal policy-rate overshoot — TEST-NEEDED (low-medium)

**What the model does [stated].** The rule is linear (`:2585`). So I_GAP_t = Σ_{j≥0} 0.92^j [0.0815·PIGAP_TAR_{t−1−j} − 0.0273·UGAP_{t−1−j}] + shocks, and an exact path decomposition exists.

**Evidence.** No artefact holds the eps_g quarterly paths of `AU_PI_GAP_TAR` and `AU_U_GAP`; the class table keeps extrema only.

A rough split [inferred, unverified] suggests the two inputs contribute comparably at the Q10 rate peak (+0.107 %/q in R0):

- unemployment is about −0.45 pp early and then near zero;
- year-ended CPI is +0.52 pp, about +0.13 pp a quarter.

So neither paper sentence is established.

**Tier D.**

- Dump `AU_I_GAP`, `AU_PI_GAP_TAR` and `AU_U_GAP` on the eps_g arm (R0, MCE, HY) and apply the sum above. This is a read, not a model change.
- A counterfactual, not a decomposition: `DEV_SET="au_taylor_u_r=0"`, read eps_g policy_rate_ann_pp. Prediction [inferred]: the peak falls by roughly half.

## 211. Nominal GDP imputes prices for omitted expenditure — EMPIRICAL-CHECK-NEEDED; read made (low)

**What the model does [stated].**

- `AU_YEN = (ΣEN_i − EN_M)*AU_YER/(ΣX_i − M)` (`:3788`).
- The history is built the same way (`auspac/data/build_sector_layer.m:163-164`).
- Real GDP less the included basket is valued at the basket's implicit deflator: inventories, `AU_REST_DEM`, the rent correction and the discrepancy. Nothing benchmarks `AU_YEN` to the ABS current-price aggregate.

**Evidence (my read, against `data/rba_h1_gdp_2026q1.csv`, ABS current-price GDP, 132 quarters).**

- 100·log(AU_YEN/ABS) has mean +1.23 and sd 1.56; its range is −0.87 to +5.29.
- By date: +4.0 in 1995Q2, +1.5 in 2000, +0.6 in 2010, 0.0 in 2015 to 2024, −0.17 at the launch.
- Quarterly growth differences have sd 0.41 pp.
- The pattern [inferred] is chain-volume non-additivity plus the imputed components, both growing with distance from the reference year.

On the projection, deviations are unaffected. On history, every ratio to `AU_YEN` carries the wedge: fiscal ratios, shares, NFA/GDP, and the history of `AU_REV_RES_GAP`.

**Action.**

- Paper: disclose that `AU_YEN` is not the ABS aggregate and give the size of the gap.
- Possible model row: benchmark with an add-factor as the PADJ series do. That matters only where a ratio to nominal GDP is estimated on pre-2010 data.

## 240. Nominal and fuel conversions rely on unstated de-drifting conventions — PAPER-ONLY (low)

**What the model does [stated].**

- `AU_P_FUEL_AUD_L = AU_PQ_NM_CYC+100*AU_XUSD_W+AU_S_BAR+AU_S_GAP+AU_P_FUEL_USD_L+au_m9b_lvl` (`:3092`, oil `:3122`). The nominal rate `AU_E_L` is not read.
- `AU_P_FUEL_USD_L` is the 6457 fuel import price in **real US$** (`auspac/blocks/mining.m:288-299`). Its law moves only with the real commodity index and its own residual (`:2693`).
- `AU_PQ_NM_CYC` removes domestic target inflation (`:3077`), so `AU_E_L` (`:3086`) is the nominal rate net of the inflation-differential drift at target.

**Evidence.** Fuel is invariant to a foreign price-level shock by construction, because the USD fuel price is real and does not read `AU_PCM_F_L`. Under a change in the inflation target, `AU_E_L` does not show the nominal depreciation the higher target implies. A nominal path needs cumulated `AU_PITAR_DEV` added back.

**Action.** Paper: state that p^{fuel,usd} is real and how a nominal path is recovered.

## 284. House-price speed identified off trends absent from the simulated law — DESIGN-CHOICE-RULED; the reviewer's test bites (medium)

**What the model does [stated].**

- `AU_DLN_PH = 0.5050*AU_DLN_PH(-1)+... -0.1129*(AU_PH_GAP(-1)-AU_PH_EQ(-1))+0.5246*AU_HD_GAP(-1)+res` (`:2903`).
- `AU_PH_EQ = -4*AU_UC_TREND(-1)-2*AU_TAU_STAMP_GAP(-1)` (`:2900`): the ported user cost and stamp duty.
- The fit is in `auspac/blocks/dwelling.m:299-313`: a constant, a linear trend and a trend stopping at 2003Q3 as regressors of the fit only.
- The ruling is row PHT under R467 (§1.-1203).

**Evidence.** The ruling's own kink grid (`research/model_build/programmes/close_out_2026-11-13/evidence/a3/rv/pht_kink_t0.txt`) shows where the rejection of 0.184 holds:

- **Rejected (t ≤ −1.96)** for kinks 1999Q1–2004Q3 and 2009Q1 on. At 2003Q3 the speed is 0.113 (t −2.78) and the SSR is the minimum.
- **Not rejected** for kinks 2005Q1–2008Q3: speed 0.125–0.136, t −1.44 to −1.91.

My read adds two samples:

- **ABS index only, 2003Q4 on, constant and linear trend:** speed 0.168 (t 3.90), t against 0.184 only −0.38.
- **To 2021Q4, without the 6432 extension:** speed 0.097.

My read of the record fit gives 0.1090 / 0.4979, against the block's 0.1129 / 0.5050. The dbase has moved since the 11-22 grid, so my numbers are pointers.

So "the reference's speed is rejected (t = −2.78)" holds only at the best-fitting kink, which sits on the BIS–ABS splice.

The simulated law keeps the ported equilibrium (θ_uc 4, θ_stamp 2) that the fit also uses. The fit and the law share the equilibrium; only the trends are dropped.

**Tier D.**

- `DEV_SET="au_lambda_ph=0.168,au_alpha_ph_hd=0.7804"`. The hd loading is scaled to hold the long run, 0.8547 × 0.168/0.184, as `dwelling.m:320` does. The rate loading −0.47 is unchanged. [superseded] (trial settings, or the record before this review, joint 547db798bba7)
- House prices are not inside a minted PAC companion (`:2903` and `:2906`'s readers are `AU_MAPI_HAT` at `:3368` and `AU_WEALTH_GAP` at `:3410`), so Tier D is valid.
- Read eps_i dwelling investment and consumption, and eps_s, in R0 and MCE.
- Prediction [inferred]: house prices correct faster, so the wealth and dwelling responses are smaller and earlier.

**Action.**

- Paper: state that the rejection is conditional on the splice-dated kink, with the grid and the ABS-only estimate.
- Model: a ruling question for the principal, carrying this test.

## 239. Sensitivity to the post-2021 house-price splice — EMPIRICAL-CHECK-NEEDED; read made (low)

**What the model does [stated].**

- `data/build_house_price_q.py`: ABS 6416 RPPI to 2021Q4, extended on ABS 6432 mean-price growth (`house_price_spliced_ext.csv`), and back-chained on BIS before 2003Q3.
- The gap is CPI-deflated and linearly de-trended over the window (`dwelling.m:247-273`).

**Evidence (my read).** I replaced the post-2021Q4 growth with the BIS Australian index (Q:AU:N:628, `data/abs_rba/bis_spp_au_q.csv`). The BIS series' own post-2021 source is not documented in the repo.

| | ABS 6432 extension (record) | BIS extension |
|---|---|---|
| speed (fit) | 0.1090 | 0.1109 |
| persistence (fit) | 0.4979 | 0.5464 |
| launch PH_GAP | −0.109 | −0.099 |
| launch DLN_PH | −2.24 % | −1.63 % |
| DLN_PH the quarter before | −0.87 % | +0.08 % |
| real growth 2021Q4→2026Q2 | 2.0 % | 3.3 % |

The law is linear and its deviations from the no-shock path do not depend on launch values, so the IRFs are unaffected [inferred]. The no-shock path and the forecast are affected through the launch gap and momentum.

**Action.**

- Paper: report the comparison.
- Data: a mix-adjusted post-2021 source would remove the doubt.
- Model: none for properties.
