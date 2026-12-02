<!-- model-sha1: 547db798bba715a568f42edc3f393555f5fa09b0 | repo-head: 39a2efe | flags:  | written: 2026-12-02 -->
# Candidate tests for the 2026-12-02 review (step 3): Tier D reads on joint 547db798bba7

Every number below is a **Tier D read**. Nothing is landed, and no file under `auspac/` was edited. Every run printed
"NOT SCOREABLE": no pilot, no recalibration, no re-estimation, **no re-mint**, no HY, no PF walls (so no W3e, no D3 in the battery's form).
R0 is solved at T = 200 and MCE at T = 100, with no 2T ramp and no fallbacks. A cell is the leg's largest-absolute deviation over the horizon and the quarter it
occurs in. A "SIGN" flag on a cell is often a switch between two lobes of one path, so read the path before calling it a reversal. Class bands are comparators, not walls.

## How it was run

- Wrapper `tools/cand_run.sh <LABEL>`: it checks that no other MATLAB is running (`pgrep -fl 'MATLAB_R20[2]6a'`), that the machine is not on battery below 30 %, and that the label is
  unused. It then runs `caffeinate -ims zsh auspac/run_dev.sh <LABEL>` in the foreground with `DEV_PATHS`, copies the run's logs, and (when LR ran) the full LR report,
  `<LABEL>_lr_report.txt`. Runs were strictly one after another. The machine was on battery throughout, at 100 % → 81 % [stated, `.out` headers].
- Every run is the `DEV_MCE=1` (dev_panel) route. Where only R0 was wanted, `DEV_REGIMES=R0` reused the record's cached R0 panel
  `~/AUSPAC_devws/devcache/record_547db798bba7_R200_M100_R0_all.csv` (copy: `evidence/sens/`).
- A Bash call here is capped at 10 minutes, and an all-shock MCE panel takes about 8 to 11 minutes per side. MCE was therefore run on two fixed shock sets, each with
  its own record cache:
  **G1** = `eps_i,eps_s,eps_tot_perm,eps_tp,eps_pibar_au` (record `cand/record_547db798bba7_R200_M100_R0MCE_eps_i-eps_s-eps_tot_perm-eps_tp-eps_pibar_au.csv`)
  and **G2** = `eps_i,eps_eff_bar,eps_pop_bar,eps_ustar` (record `cand/record_547db798bba7_R200_M100_R0MCE_eps_i-eps_eff_bar-eps_pop_bar-eps_ustar.csv`).
  Both records were computed with "edited joint 547db798bba7 (0 line(s) changed)" [stated, RVCG1R.out, RVCG2R.out], so no patch entered a record panel.
- **Null controls on this record** [stated]:
  - `NULL_dev_IHEL1.out` (phase 1): 0 of 208 cells.
  - RVC0N and RVC0N2 (R0, `au_binv_k=0.75`): `0 sign, 0 move, 0 peak-quarter | 195 cells (R0)`. Their R0 LR mini on **all 18 arms** gives
    `358 PASS, 15 FAIL, 36 ABSENT`, and RVC0N2's full report `cand/RVC0N2_lr_report.txt` is the LR null for every row below.
  - RVCG1R and RVCG2R (R0 + MCE): `0 sign, 0 move, 0 peak-quarter | 155 cells (MCE+R0)` each (see the instrument note at the end).
- Comparison tools (they only read): `tools/cand_cmp.py cells <record.csv> <variant.csv>`, `paths <record_paths> <variant_paths> <regime> <cert> <leg>`
  (record R0 paths: `evidence/sens/RFS1_paths.txt` block 1; MCE record paths: `cand/RVCG1R_paths.txt`, `cand/RVCG2R_paths.txt`) and `lr <null_report> <variant_report>`
  (every LRROW whose verdict changes or whose Q(T) moves by more than a threshold).
- Patches (each asserts every anchor exactly once and refuses any path outside `~/AUSPAC_devws`): `patches/cand_105_real_dilution.py`, `patches/cand_030_mce_gn_cons.py`,
  `patches/cand_116a_onestep_target.py`, `patches/cand_116b_onestep_target_and_pe.py`. Each was dry-run on a scratch copy first: 2 / 0 (+1 generator) / 1 / 2 joint lines changed.

| label | comment | edit | regimes / shocks | LR arms | token |
|---|---|---|---|---|---|
| RVC0N, RVC0N2 | null | `au_binv_k=0.75` (no-op) | R0 all | all 18 | DONE 186 s, 188 s |
| RVCG1R | record G1 + MCE null | none (see the instrument note) | R0+MCE G1 | -- | DONE 524 s |
| RVCG2R | record G2 + MCE null | none | R0+MCE G2 | -- | DONE 530 s |
| RVC85R / RVC85M | 85 | `au_sp_rho=0.389` | R0 all / R0+MCE G1 | default 4 / -- | DONE 135 s / 282 s | [superseded] (trial settings, or the record before this review, joint 547db798bba7)
| RVC105R / RVC105M | 105 | `cand_105_real_dilution.py` | R0 all / R0+MCE G1 | all 18 / -- | DONE 201 s / 264 s |
| RVC30M | 30 | `cand_030_mce_gn_cons.py` (MCE generator only) | R0+MCE G2 | -- | DONE 267 s |
| RVC145R | 145 | `au_theta_feer=0.6748` | R0 all | default 4 + eps_wdr_perm, eps_pop_wdr, eps_eff_wdr | DONE 148 s | [superseded] (trial settings, or the record before this review, joint 547db798bba7)
| RVC116A / RVC116B | 116 | `cand_116a…` / `cand_116b…` | R0 all | all 18 | DONE 190 s / 192 s |
| RVC98M | 98 | `au_beta_fp=0` | R0+MCE G1 | -- | DONE 252 s | [superseded] (trial settings, or the record before this review, joint 547db798bba7)
| RVC47R / RVC47M | 47 | `au_kd_on=0` | R0 all / R0+MCE G1 | default 4 + eps_tot_perm, eps_c | DONE 142 s / 298 s | [superseded] (trial settings, or the record before this review, joint 547db798bba7)
| RVC255R | 255 | `au_gm_on=0` | R0 all | default 4 + eps_g | DONE 137 s | [superseded] (trial settings, or the record before this review, joint 547db798bba7)

Each DEV_SET run printed its own `DEV_SET <name>: <old> -> <new>` line, and each patch printed its PATCH line and `edited joint <hash> (n line(s) changed)` [stated, `.out` files].
Outputs, logs, CSVs, path dumps and LR reports are in `evidence/cand/`.

---

## 85. Equilibrium rate 0.214 on history, 0.40 on the projection: premium persistence at the consistent-history estimate

**Code check** [stated]. The premium is `AU_S_PREM = au_frb_on*au_sp_rho*AU_S_PREM(-1)+res_AU_S_GAP` (`consumption_joint.mod:2744`), with `au_sp_rho` = 0.4598265 (`:2487`, "ESTIMATED,
the risk premium's AR(1) on its history"). The MCE file carries the same parameter (`consumption_joint_mce.mod:2497`). The verifier's edit is correct. As the verifier said, it tests
only the IRF part of the defect, because `au_sp_rho` is what the history construction moves (0.460 → 0.389). The launch gap needs the history rebuild and a pilot, which Tier D cannot do.
No minted loading reads `au_sp_rho`: the belief partner `AU_BS_S_GAP` is 0.775 on itself (`:2555`).

**Run**: RVC85R (R0, all shocks) and RVC85M (R0 + MCE, G1).

**Cells that moved** [stated]. Only the eps_s arm moves. R0: 0 sign, 5 move (>10 %). R0 + MCE on G1: 0 sign, 10 move.

| eps_s (10 % appreciation) | R0 record | R0 variant | MCE record | MCE variant |
|---|---|---|---|---|
| real exchange rate (peak) | -12.28 @Q2 | -11.57 @Q2 (+5.8 %) | -12.20 @Q2 | -11.49 @Q2 (+5.8 %) |
| GDP | -1.323 @Q6 | -1.193 @Q5 (+9.8 %) | -1.323 @Q5 | -1.209 @Q5 (+8.6 %) |
| exports | -1.122 @Q5 | -1.009 @Q5 (+10.1 %) | -1.097 @Q5 | -0.988 @Q4 (+10.0 %) |
| imports | +2.434 @Q6 | +2.196 @Q6 | +2.355 @Q6 | +2.123 @Q6 |
| CPI y/y | -0.937 @Q4 | -0.865 @Q4 (+7.7 %) | -1.090 @Q4 | -0.998 @Q4 (+8.4 %) |
| policy rate (ann.) | -0.750 @Q11 | -0.670 @Q11 (+10.7 %) | **-0.933 @Q9** | **-0.829 @Q9** (+11.2 %) |
| unemployment | +0.577 @Q7 | +0.523 @Q7 | +0.941 @Q5 | +0.856 @Q4 |

The R0 RER path is -10.00, -11.57, -10.39, -8.53 at Q1 to Q4, against the record's -10.00, -12.28, -11.54, -9.80. By Q12 the two are within 0.18 [stated, paths].

**Long-run mini** (default 4 arms, against RVC0N2) [stated]. 89 PASS / 3 FAIL against the null's 87 / 5 on the same arms. Two eps_s rows heal: AU_HH_COR goes from -0.01059 (FAIL, tol 0.01) to
-0.00930 (PASS), and AU_RW_L from +0.01121 (FAIL) to +0.00984 (PASS). NFA/GDP at Q200 goes from -3.81 to -3.36 and is still FAIL MOVING. No row breaks.

**Reading.** The verifier's prediction holds: the Q2 peak goes from 12.28 to 11.57 against the predicted 12.35 → 11.6, and trade and GDP spill-overs are about 10 % smaller [stated].
The two "heals" are scaling, not structure [inferred]. A less persistent premium makes the cumulated appreciation smaller, so the same small residuals land just inside tolerance.
They are not evidence for either value. The MCE eps_s policy-rate cell is the one that is NOT MET under R483 (-0.9331, 3.33x the far edge). It falls to -0.829, which is still far outside.
The IRF consequence of the defect is therefore modest: about 6 % on the exchange-rate peak and about 10 % on its spill-overs. The defect's larger part, the launch gap (-18.6 % against -15.3 %),
cannot be seen at Tier D. The ruling question stands as the verifier framed it: rebuild the history with the two-part law and re-estimate the premium, which takes one pilot.

## 105. Real-revalued household stocks diluted at nominal growth

**Code check** [stated]. `:3431` gives `AU_HH_IFA = AU_HH_IFA(-1)/(1+au_hh_g)+...` and `:3434` gives `AU_HH_HA = AU_HH_HA(-1)*(1-au_hh_dep)/(1+au_hh_g)+...`, with `au_hh_g` = 0.013
(`:2464`, "trend nominal income growth"), `au_g_y` = 0.5536811 (% a quarter, `:1974`) and `au_hh_dep` = 0.002. The two revaluation brackets are real: the real
house-price gap change, and yield changes net of income growth. The claim holds. The verifier's gap-form edit is right as written. The references `X_AU_HHIREF`/`X_AU_HHHREF` are the
no-shock stocks of t-1. They are filled from a second no-shock pass (`auspac/parity/auspac_baseline.m:1277-1278`) with `au_hh3_on` and `au_hh_np` off. In that pass
the added term need not be zero, so **the no-shock LEVEL of the stocks changes**: the verifier's "no-shock path untouched" is not exact. The stock laws are linear,
however, so a deviation is carried over at 1/(1+g_real) whatever the reference level, and the IRFs are what the test needs [inferred].

**Run**: RVC105R (R0, all shocks, all 18 LR arms) and RVC105M (R0 + MCE, G1). MCE was generated from the patched joint, and build_joint_mce raised no assertion.

**Cells** [stated]. R0: 0 sign, 0 move, 3 peak-quarter. R0 + MCE on G1: 1 move (MCE eps_tot_perm 10-year rate +0.0441 → +0.0376).
Consumption peaks: eps_i -0.2680 → -0.2723 (R0) and -0.2530 → -0.2565 (MCE); eps_tp -0.1799 → -0.1874 and -0.1498 → -0.1570; eps_pibar_au +0.2699 → +0.2624 and +0.2530 → +0.2464;
eps_tot_perm +1.0147 → +0.9876 and +0.9597 → +0.9375; eps_eff_bar (R0) +0.9776 → +0.9454; eps_pop_bar +0.9731 → +0.9478.
The R0 consumption paths: eps_i is -0.0103 lower at Q40 and -0.0075 at Q80; eps_tot_perm -0.0072 at Q40 and -0.0223 at Q80; eps_eff_bar -0.026 at Q40 and -0.034 at Q60 and Q80.
MCE eps_tot_perm consumption is -0.0095 at Q40 and -0.0222 at Q80.

**Long-run mini, all 18 arms** [stated, `cand_cmp.py lr`]. 356 PASS / 17 FAIL against the null's 358 / 15.
- New FAILs, all marginal: eps_eff_bar AU_IB +1.0482 → **+1.0517** (tol 0.05); eps_pop_bar_B AU_IB +1.0459 → **+1.0503**; eps_s AU_M -0.00966 → **-0.01016** (tol 0.01).
- Status improvements: eps_g real_wage goes from MOVING to PASS and eps_g AU_K from CONVERGING to PASS.
- Permanent arms settle further from their targets: eps_eff_wdr AU_HH_COR at Q200 goes from +0.9953 to +0.9806 and eps_pop_wdr from +0.9990 to +0.9816, both still PASS. Real wage on the trend arms moves by
  +0.013 to +0.015. The NFA rows change by up to +0.09 (eps_i 0.103 → 0.190; eps_tp 0.745 → 0.807).

**Reading.** The verifier's predictions hold only in part.
- (a) "Consumption peaks move by less than 0.01" holds for the temporary arms (at most 0.0075). It fails on the permanent arms, where the late peaks fall by 0.022 to 0.032.
- (b) Consumption does stay further from zero after Q40 on arms that revalue wealth [stated].
- (c) "More rows MOVING at Q200" does not hold: no row changes to MOVING. Three marginal FAILs appear, and the permanent arms settle about 1.5 % further from neutral at Q200.
- (d) W3e, the forward wall the verifier pointed to, is not measurable at Tier D, so it is **not measured** here.

The evidence fits the verifier's inference that the nominal dilution is part of what lets the long-run rows settle [inferred from (c)]. The correct real convention lengthens the wealth half-life and
pushes three rows just over tolerance. The defect is real and its class-panel cost is small. Its long-run cost is a matter of tolerance, and it needs the forward walls (a screen) before any ruling.
The two options are to correct the dilution and accept the slower settling, or to keep the nominal factor and disclose it as a damping device.

## 30. MCE consumption growth correction falls short on the baseline

**Code check** [stated]. `build_joint_mce.m:206` reads `if strcmp(h.name, 'AU_HH_COR'), ex = ' - alpha_c_wb*au_cwg_on'; end`, and the generated `consumption_joint_mce.mod:2509` reads
`au_gn_mce_hh_cor = 1 - (au_hh_cor_pac_L1) - b0/(1-0.98*(1-b0)) - alpha_c_wb*au_cwg_on`, with `alpha_c_wb` = 0.18 and `au_cwg_on` = 1. The host's labour leg is
`alpha_c_wb*(...+au_cwg_on*(diff(AU_ELS_L(-1))-X_AU_DELSREF))`, and `X_AU_DELSREF` appears twice in the MCE file (declaration and this read). The arithmetic holds: -0.0621
against +0.1179. The verifier's edit is right. The patch edits the **workspace** generator, which `pf_exhibit_setup` runs, and leaves the R0 joint unchanged. After the run, the workspace
`consumption_joint_mce.mod:2509` read `... - au_ecm_pac_consumption/(1 - 0.98*(1 - au_ecm_pac_consumption));` with no alpha term [stated, checked after the run]. The PF setup
cache key hashes the MCE file, so the run was a cache miss, as required.

**Run**: RVC30M (R0 + MCE, G2). The variant's R0 cells are identical to the record's: every R0 cell differs by less than 1e-6 [stated].

**MCE cells that moved** [stated]. 1 sign, 4 move: eps_eff_bar quarterly CPI -0.0387 @Q3 → +0.0359 @Q11 (a lobe switch: the early dip shrinks and the later
bump becomes the extremum), eps_eff_bar policy rate -0.0947 → -0.0796 (+16 %), eps_pop_bar CPI y/y -0.1808 → -0.1572 (+13 %), eps_ustar CPI y/y -0.2403 → -0.2160 (+10 %).
MCE consumption paths on the **trend-step arms**, record → variant [stated]:

| MCE consumption % | Q2 | Q3 | Q4 | Q6 | Q8 | Q12 | Q20 | Q40 |
|---|---|---|---|---|---|---|---|---|
| eps_eff_bar, change | +0.001 | **+0.135** | +0.128 | +0.106 | +0.082 | +0.048 | +0.019 | +0.003 |
| eps_pop_bar, change | +0.001 | **+0.135** | +0.129 | +0.108 | +0.085 | +0.050 | +0.019 | +0.002 |
| eps_ustar (A), change | +0.001 | **+0.140** | +0.133 | +0.110 | +0.086 | +0.050 | +0.020 | +0.003 |

The temporary arm eps_i moves by -0.0039 on consumption.

**Reading.** The predictions hold in sign and timing, and partly in size. Temporary arms move by under 0.01 [stated]. On the trend steps, MCE consumption jumps in Q3 (+0.135 to +0.14 per 1 % step)
and decays over about ten years [stated]. The jump is smaller than the predicted 0.18 x the step. The reason is an inference: the term multiplies diff(AU_HH_OCOR_L), whose step is the target trend's, not 1.
The predicted **0.83 % fall in the MCE no-shock target gap is not measured**: the panel publishes deviations from the no-shock path only.
The read shows **why MC7 subtracted alpha_c_wb**. On a trend step the labour-income leg (alpha_c_wb x ΔELS against the fixed reference) already adds 0.18 x the step. Without the subtraction, the GN term
adds it again, giving a Q3 consumption spike of about 0.14 and CPI cells that move by 10 to 16 %. With the subtraction, the baseline is short by 0.18 g. **Neither form is right on both counts** [inferred].
The consistent alternative is the verifier's second option: keep the subtraction and let the MCE labour leg read growth with no reference. In MCE that means dropping `-X_AU_DELSREF`
from the host and its declaration together, because a declared, unused varexo is a Dynare error. That needs a generator edit plus a check that the MCE no-shock solve still converges, and it was not run.
This is a ruling question with this test attached. The size of the baseline gap still needs a level read of the MCE no-shock path (`pf_gn_wedge_probe.m`, re-pointed), which Tier D does not provide.

## 145. Derivation of `au_theta_feer`

**Code check** [stated]. `auspac/blocks/feer_theta.m` is called on `pprod` at `auspac/blocks/financial.m:752`. Compiled `au_theta_feer` = 0.5894640 (`:1612`). It is read in `AU_S_BAR` (`:2774`) and in the
mining expectation (`:2603`). I re-derived the verifier's 0.6748 [stated arithmetic on the formula]:
- the live import gammas are `au_gamma_m_ne_w` -0.79352 and `au_gamma_m_e_w` -0.01499 (`imports_block_report.txt:94-95`);
- the live export elasticity is `au_xnr_gamma` 0.53574 x (1 - 0.515788 - 0.0405) = 0.2377;
- the reference's w_x 0.25, w_m 0.23, beta0_pm 0.44 and beta0_pm_e 0.8 are kept;
- so den = 0.25 x 0.2377 + 0.23 x (0.7935 x 0.56 + 0.0150 x 0.8) = 0.16440, and theta = 0.25 x 0.443712 / 0.16440 = **0.6748** with farm exports NOT credited with world demand, or 0.7363 if they are.

The verifier's text has the two labels the other way round ("0.675 (0.736 if farm exports are still credited)" is right; its sentence order is not). The edit is right.
The mining expectation's minted loadings are not re-minted, so they keep theta 0.589's projection. `au_feer_qm` (0.186, calibrated at theta 0.589) was not moved.

**Run**: RVC145R (R0, all shocks; LR on the default four arms plus eps_wdr_perm, eps_pop_wdr, eps_eff_wdr).

**Cells** [stated]. 3 sign, 7 move, 5 peak-quarter:
- RER: eps_wdr -0.5729 → -0.6453; eps_eff_bar +0.5870 → +0.6593.
- eps_wdr GDP: the record's extremum +0.0390 @Q4 becomes -0.0457 @Q86. The path is +0.039 → +0.037 at Q4 and -0.033 → -0.046 at Q80, so the late negative lobe deepens by about 0.013
  and overtakes the impact lobe. This is a lobe switch, not a reversal.
- eps_wdr policy rate and dwelling investment are lobe switches on cells of about 0.02.

**Long-run mini** (against RVC0N2) [stated]. 135 PASS / 9 FAIL / 14 ABSENT.

| Q200, R0 | null | variant |
|---|---|---|
| eps_wdr_perm RER | -0.572 | -0.644 |
| eps_wdr_perm NFA/GDP | +1.413 | **+0.249** |
| eps_wdr_perm unemployment gap | +0.0048 | +0.0084 |
| eps_wdr_perm GDP | -0.024 | -0.036 |
| eps_eff_bar RER | +0.573 | +0.645 |
| eps_eff_bar NFA/GDP | -1.566 | **-0.409** |
| eps_eff_bar unemployment gap | -0.0046 | -0.0082 |
| eps_eff_bar real wage (req 1, tol 0.05) | +0.973 PASS | **+0.940 FAIL** |
| eps_eff_bar AU_RW_L (tol 0.05) | -0.036 PASS | **-0.068 FAIL** |
| eps_pop_bar_B real wage (req 0) | -0.030 PASS | **-0.063 FAIL** |
| eps_pop_bar_B AU_RW_L | -0.039 PASS | **-0.070 FAIL** |
| eps_eff_bar / eps_pop_bar_B AU_KB_NM | 0.910 / 0.910 FAIL | 0.886 / 0.886 FAIL |
| eps_pop_wdr, eps_eff_wdr (all rows) | | unchanged within 0.001 |

**Reading.** The predictions hold. The appreciation after world demand goes from 0.57 to 0.64 % (predicted 0.65). NFA after world demand falls from +1.41 to +0.25, and the unemployment gap
widens from 0.0048 to 0.0084. Efficiency is the mirror case [stated]. What the verifier did not predict is that **four new FAIL rows appear on the supply arms** (efficiency and population): real wage and
the real-wage gap fall 0.03 further from neutral. The stronger appreciation lowers the real producer wage relative to the consumption wage [inferred]. The global arms are unchanged because a world-demand
step paired with the same supply step cancels in the FEER leg [inferred from the unchanged rows]. So re-pointing `feer_theta` at the live elasticities brings external
balance close to zero (NFA residuals shrink by 80 %), at a cost to internal balance and the real-wage rows. The choice between re-deriving and recording 0.589 as a calibration therefore has a measured
price on both sides. Either way the paper's "derived" must go, unless the derivation is re-pointed.

## 116. R0 expected inflation is a nowcast

**Code check** [stated]. The R0/HY consumption target reads `(au_cei_on*(AU_BS_PI_GAP+X_AU_PIWEDGE)+(1-au_cei_on)*AU_PI_GAP)*au_c_tw_pi_live` (`:2525`). `AU_BS_PI_GAP` (`:2576`) is
built from t-1 states, and the coefficients in the verifier's replacement are that law's own (0.2578, 5.1182 x (0.118, 0.6043, 0.1849, 0.0928), 0.0193, 0.0048). The patch asserts the law
string before it substitutes. MCE reads `AU_PI_GAP(+1)` (`build_joint_mce.m:359-366`), and the builder asserts the old string, so the run is R0 only, as the verifier said.
**Correction to the edit:** the target leg has a second reader that the verifier did not list. In the R0 expectation term `pe_pi_gap` (`:2504`, row MC11), the slot
`h_pac_consumption_component3_var_AU_PI_GAP_lag_1` multiplies `(au_cei_on*(AU_BS_PI_GAP(-1)+X_AU_PIWEDGE_L)+(1-au_cei_on)*AU_PI_GAP(-1))`, which is the same leg a quarter earlier. I ran
both: (a) the verifier's edit, the target only; and (b) the target plus the same re-dating in `pe_pi_gap`, using the (-1) states. Loadings are not re-minted.

**Run**: RVC116A and RVC116B (R0, all shocks, all 18 LR arms).

**Cells** [stated]. Both variants: 0 sign, 0 move, 0 peak-quarter on 195 cells. The largest movements are in (a): eps_s consumption -0.3111 → -0.3062 (+0.0048) and GDP +0.0039. The cost-push arm moves by
at most 0.0005 and the inflation-target arm by 0.0002. In (b) every one of these is at most 0.0002, apart from eps_tot_perm consumption +0.0010.
**Long-run mini** [stated]. Both 358 PASS / 15 FAIL, the same as the null. The only rows moving by more than 0.002 are eps_g NFA (+0.009) and eps_pibar_au NFA (+0.003).

**Reading.** The dating difference is **immaterial** at this weight (`au_c_tw_pi_live` 0.0115). The verifier predicted "a few hundredths"; the measured effect is at most 0.005, and close to
zero once the expectation term is re-dated consistently. The R0 and MCE dates differ [stated], and the paper should say so. A ruling on alignment can be taken on presentation grounds; the model's
responses do not depend on it. The dwelling leg, which carries more weight, was not part of this read.

## 215. Which response sign the scoreboard tests (instrument, no model edit; no run)

**Check** [stated]. `auspac/probes/class_table_probe.m:247-256` applies the ph_un rule. If the **certificate's** peak quarter is in the last 5 % of its horizon (`cq >= 0.95*HC`), the R0 cell is
AUSPAC's Q200 level `x(end)`; otherwise it is AUSPAC's own argmax. MCE and HY are argmax over their horizons.
- The pin `auspac/aux/three_regime_pin.txt:69` has `D3_OPEN | R0 | eps_wdr | gdp_pct` with `D3_VAL ... -0.0086 | 200` (line 240). The R0 record's own extremum is **+0.0390 @Q4**
  (record csv), the same sign as `D3_VAL MCE +0.0438 @4` and `HY +0.0402 @4` (lines 182, 124).
- `D3_VAL | R0 | eps_tot_perm | policy_rate_ann_pp | 0.0014 | 200` (line 229). The R0 record's own extremum is **-0.1689 @Q18** (both record csvs).
  `D3_OPEN | MCE` and `| HY | eps_tot_perm | policy_rate_ann_pp` are pinned (lines 60, 53). The MCE dev panel at T = 100 has -0.0913 @Q14.
- The R0 eps_tot_perm GDP cell is the Q200 level, +0.4619 in the class table and 0.4999 @200 in the pin. Its own extremum is +0.5135 @Q90.

**Reading.** The verifier's reading is right. It is a certification-instrument inconsistency, not a model defect. Its predicted effect of scoring R0 on its own argmax also holds as stated:
R0 loses the eps_wdr GDP D3_OPEN, gains an eps_tot_perm policy-rate disagreement, and its GDP cell becomes +0.5135 @Q90. Not re-run: the change is to `check_three_regime.py` /
`class_table_probe.m`, which sit outside this step's write limits.
A side note from run 145: at theta 0.6748 the R0 eps_wdr GDP argmax itself switches lobe (+0.039 @Q4 → -0.046 @Q86). The cell is near zero, and its sign is fragile under either rule.

## 274. Class bands against the overlay (certification artefact, no model edit; no run)

**Check** [stated].
- **Generic band.** `auspac/parity/class_bands.txt:85` gives eps_i CPI y/y -0.157..-0.054 (source "ECB -0.10...-0.15, DINGO -0.157"), and `:78` gives consumption -0.30..-0.12. These
  generic rows are the ones the class table scores (`class_table_report.txt:431`: R0 -0.1961, MCE -0.2502, HY -0.2098, all OUTSIDE; consumption -0.2680 / -0.2531 / -0.2770, all INSIDE).
- **The #REGIME rows are never scored.** `:191-193` give R0 -0.15..-0.054, HY -0.13..-0.101 and MCE -0.115..-0.10. They are comment lines to the class table by design (`:168`).
  `check_three_regime.py:404,411` parses and only COUNTS them; no D2 line reads them. The sensitivity report's "R0 #REGIME row" bands (consumption [-0.30, -0.152], CPI [-0.15, -0.054]) are therefore a different
  object from the one D2 scores.
- **Overlay reads.** The 2026-09-29 overlay (`research/comparators/comparator_overlays_2026-09-29/SUMMARY_peaks.md`, rows 4, 5, 11, 12) reads ECB-(RE)BASE CPI as follows: backward -0.10 @10,
  backward with UIP MCE -0.17 @3, backward with financial and UIP -0.17 @3, full MCE -0.18 @3, hybrid MCE **-0.22 @3**; consumption backward **-0.36 @6**, hybrid -0.25 @4, full -0.12 @1.
  The 09-02 reads that the bands came from (`D_cross_model_irf_comparison.md:136-138`) give -0.15, -0.13 and ~-0.10 y/y for the same three ECB-(RE)BASE settings. **The two digitisations disagree** and were never
  reconciled.

**Reading.** The defect holds. On the **generic** row, which is the one scored, a -0.22 lower edge moves R0 (-0.196) and HY (-0.210) inside and leaves MCE (-0.250) outside, as the verifier predicted.
Consumption stays inside.
On a **per-regime** rebuild from the overlay, the picture differs, and the verifier did not say so. The R0 (backward) ECB-(RE)BASE CPI read is -0.10, which is *shallower* than the 09-02 read -0.15. On that rebuild the R0
cell would stay outside; only HY, through the hybrid -0.22, would come inside; and MCE (-0.25 against full MCE -0.18) would stay outside.
The rebuild owes a decision on which band object D2 scores (generic or #REGIME), as well as one digitisation. The consumption overlay -0.36 widens the R0 lower edge but changes no cell.

## 98. Oil and fuel tied to the bulk commodity index

**Code check** [stated]. The verifier's reading is right: `:2690` (oil, literal 1), `:2693` (fuel, `au_beta_fp` 0.9253), `:3092`, `:3107` (fuel into the energy import price), and oil is
zero-loaded (`au_food_omega` = 0 at `:3134`). **Already covered in R0** by the sensitivity runner. Its 8a patch decoupled oil and fuel from the permanent step (RFS5), and its 8b showed that
`au_beta_pcmf_com=0` is **byte-identical** to 8a (`AU_PCM_F_L` cancels at `:3086` / `:3089`). So the verifier's control run **is SKIPPED as already done**. This step ran only what was not
covered: the parameter edit itself, in **MCE**.

**Run**: RVC98M (`au_beta_fp=0`, R0 + MCE, G1). R0 matches the sensitivity runner's 8a to four decimals on every eps_tot_perm cell (consumption +1.2244 against +1.2245, GDP +0.5679 against +0.5679, Q1 CPI [superseded] (trial settings, or the record before this review, joint 547db798bba7)
-0.0695 against -0.0695) [stated]. Oil therefore carries nothing, and the fuel elasticity is the whole channel. The other G1 arms (eps_i, eps_s, eps_tp, eps_pibar_au) move by less than 0.0005 on every cell.

| eps_tot_perm (+10 % permanent) | R0 record | R0 variant | MCE record | MCE variant |
|---|---|---|---|---|
| CPI q/q Q1 | +0.1420 | **-0.0695** | +0.1411 | **-0.0695** |
| CPI y/y (extremum) | -0.2084 @Q11 | -0.2125 @Q11 | +0.1540 @Q2 | **-0.1331 @Q4** |
| CPI y/y Q4 (path) | +0.110 | -0.150 | +0.116 | -0.133 |
| consumption | +1.015 @Q117 | **+1.224** @Q119 (+21 %) | +0.960 @Q80 | **+1.140** @Q80 (+19 %) |
| GDP | +0.514 @Q90 | +0.568 @Q92 (+11 %) | +0.488 @Q76 | +0.522 @Q79 (+7 %) |
| policy rate | -0.169 @Q18 | -0.193 @Q17 | -0.091 @Q14 | -0.102 @Q13 |
| RER | -4.011 | -4.030 | -4.079 | -4.113 |

**Reading.** The fuel tie is the whole positive CPI impact of the commodity arm in **both** regimes. In MCE the arm's CPI cell **changes sign**, from +0.154 to -0.133, because MCE's extremum is the impact lobe [stated].
The predictions partly fail:
- Q1 CPI goes to -0.07, below the predicted -0.03..+0.02.
- **"GDP and consumption move by less than 0.02" does not hold.** Consumption rises by 0.21 (R0) and 0.18 (MCE) at its late peak, and GDP by 0.05 and 0.03. The fuel price is a permanent
  real-income loss for households in the record [inferred], so the tie also carries about a fifth of the arm's consumption response.

Since the RBA index includes energy, and the verifier's elasticities (1.015 and 1.045, low R²) do not reject the tie, this is a disclosure plus a design question: should a permanent bulk-commodity
trend step move the fuel price at all? It is not a defect by the numbers.

## 47. One CES pair on all capital: the capital-deepening term in the market price target

**Code check** [stated]. The model matches the verifier's description: `:3470` `AU_K = AU_KB+AU_KH`; `:3479` `AU_YSTAR_L` on total capital; `:2954` `AU_PQ_O = ...-au_kd_on*AU_KDEEP(-1)`; `:2957`
`AU_KDEEP = AU_YSTAR_L-AU_ELS_L-X_AU_KDREF`; and `au_kd_on` = 1 (`:2424`). The `DEV_SET` is right. It switches off the whole deepening term, not only its non-market-sector capital.
The structural variant (market-sector deepening) needs the reference changed in `auspac_baseline.m:1186`, so it is a clone job, not Tier D. That agrees with the verifier.

**Run**: RVC47R (R0, all shocks; LR on the default four arms plus eps_tot_perm and eps_c) and RVC47M (R0 + MCE, G1).

**R0 cells** [stated]. 1 sign, 16 move, 19 peak-quarter:
- eps_tot_perm: consumption **+1.015 → +0.769** (-24 %); GDP +0.514 → +0.447 (-13 %); CPI y/y trough -0.208 → -0.202; policy rate -0.169 → -0.163. Paths at Q80: consumption -0.187, GDP -0.063.
- Trend-step arms: CPI y/y deeper (eps_eff_bar -0.182 → -0.235, eps_pop_bar -0.250 → -0.303, eps_ustar -0.304 → -0.360); eps_eff_bar consumption +0.978 → +1.085.
- eps_c and eps_s: dwelling and consumption cells within 0.003. eps_i: CPI -0.196 → -0.200; GDP and consumption within 0.0012.

**R0 long run** (against RVC0N2) [stated]. 106 PASS / 9 FAIL on 6 arms.
- New FAILs: eps_eff_bar AU_IB 1.053 (tol 0.05), eps_pop_bar_B AU_IB 1.050, eps_s AU_M -0.0135 and eps_s real_wage +0.0146. Worsened: eps_s AU_HH_COR -0.0106 → -0.0149.
- eps_tot_perm at Q200 (REPORT rows): consumption +0.891 → +0.669; GDP +0.440 → +0.382; **unemployment gap +0.0002 → +0.0153** and still rising; real wage +0.190 → +0.017; CPI -0.002 → -0.016 pp ann.;
  NFA -20.1 → -15.4.

**MCE** (G1) [stated]. 6 sign, 23 move:
- eps_tot_perm consumption +0.960 → +0.747 (-22 %), GDP -3 %.
- Temporary arms move more than in R0: eps_i consumption -0.253 → -0.224 (+12 %), eps_tp consumption -0.150 → -0.121 (+19 %), eps_pibar_au consumption +0.253 → +0.144 (-43 %).
- The eps_pibar_au policy-rate "sign" is a lobe switch: the late negative lobe deepens from -0.080 to -0.108 at Q60. The record's +0.095 @Q15 lobe barely moves.

**Reading.** The verifier's predictions hold for eps_tot_perm: consumption down about 0.2, GDP down about 0.06, CPI y/y slightly higher. In R0 the term carries about a quarter of the commodity arm's consumption response
and almost all of its long-run real-wage gain (+0.19 against +0.02). Without it, R0 does **not** return to internal balance on that arm (the unemployment gap is +0.015 and rising at Q200). Most of AU_K's +0.89 %
is mining and dwelling capital, since AU_KB_NM is only +0.34 % [stated, LR REPORT rows]. So the reviewer's concern is material: non-market capital lowers the non-mining market price target.
Switching the term off is not the fix, because it also takes away the market sector's own deepening and degrades neutrality rows. The fix the read points to is the structural variant, with market-sector capital in
`AU_KDEEP` and the reference changed with it. That is a clone run, after a ruling. The MCE sensitivity of temporary arms (up to 43 % on consumption) is a second finding [stated]: the term matters
for the forward price expectation, which the R0 belief companion does not carry (the register already lists row KD as "Open, not sized" for that reason).

## 255. Cyclical public hiring lowers market potential

**Code check** [stated]. `:3509` market potential reads `au_gm_on*(AU_NSTAR_MKT_L(-1)-AU_NSTAR_L(-1)-X_AU_NMSREF)`, and `:3845` builds `AU_NSTAR_MKT_L` off ACTUAL
non-market, mining and farm heads. The reference `X_AU_NMSREF` comes from the all-terms-off path (`auspac_baseline.m:1257-1259`), so the `DEV_SET` is a clean switch. As the verifier noted, the
market hours target channel (`:2924`, `:3833`) stays on and has no switch.

**Run**: RVC255R (R0, all shocks; LR on the default four arms plus eps_g).

**Cells** [stated]. 6 sign, 33 move, 26 peak-quarter.

| eps_g (R0) | record | variant | verifier's prediction |
|---|---|---|---|
| CPI y/y | +0.521 @Q6 | **+0.411 @Q6** (-21 %) | toward +0.39 |
| policy rate (ann.) | +0.427 @Q10 | **+0.320 @Q9** (-25 %) | toward +0.25 |
| unemployment trough | -0.427 @Q4 | -0.367 @Q3 (+14 %) | little changed |
| GDP | +1.235 @Q2 | +1.235 @Q2 | -- |
| consumption | -0.677 @Q45 | -0.563 @Q45 | -- |
| business investment | -0.879 @Q23 | +0.833 @Q3 (lobe switch: the later -0.63 @Q20 lobe shrinks) | -- |
| RER | -0.562 | -0.401 | -- |

The GDP path after Q8 is higher by 0.03 to 0.14, and unemployment overshoots to +0.11 at Q12 and Q16 (record +0.01 / +0.04).
Trend-step arms: CPI y/y troughs are shallower by 0.02 to 0.08 (eps_pop_bar -0.250 → -0.174, eps_ustar -0.304 → -0.225) and policy-rate troughs by 10 to 15 %. eps_tot_perm GDP +0.514 → +0.570.

**Long run** [stated]. 106 PASS / 9 FAIL on 5 arms.
- New FAIL: eps_g AU_HH_COR +0.0096 → **+0.0176** (tol 0.01). eps_g NFA at Q200 worsens, +0.86 → **+2.04**.
- Heals: eps_s AU_HH_COR -0.0106 → -0.0092 (PASS).
- AU_KB_NM on the supply arms goes 0.910 → 0.896, still FAIL.

**Reading.** Row GM's share on the current build is about a fifth of the eps_g CPI peak and a quarter of the policy-rate peak. CPI comes back almost to the pre-GM level (0.39), while the policy rate goes only
partway (0.32 against 0.25), so rows 1.7b and GN from the same batch carry the rest [inferred]. Unemployment is **not** "little changed": the trough is 14 % shallower and the path
overshoots later. The switch also moves every trend-step arm's CPI, because `AU_NSTAR_MKT_L` reads actual heads there too.
The reviewer's argument concerns hires from the unemployed (point (ii) in the verifier's note). It favours a slack-dependent form, in which only the part of other-sector heads above their trend is subtracted, over switching the term off.
Switching it off breaks the eps_g consumption row and more than doubles the eps_g NFA residual. That form is a design row (a patch with a new reference, so a clone job), and Tier D cannot settle it.

---

## An instrument note: a mistyped DEV_SET runs the null silently

In `auspac/run_dev.sh`, `apply_edits` pipes the DEV_SET Python block through `| tee -a $OUT || return 1`. Without `pipefail`, the status is tee's, so a failed assertion
("has 0 assignment lines") **does not stop the run**. RVCG1R and RVCG2R were meant to stop after caching the record (DEV_SET `au_zz_record_only=1`). Instead they printed
`AssertionError: DEV_SET: au_zz_record_only has 0 assignment lines`, then `edited joint 547db798bba7 (0 line(s) changed)`, and ran a full variant panel on the unedited joint [stated].
So a misspelled parameter reads as "no effect" (0 cells), indistinguishable from a true null except by the `DEV_SET <name>: <old> -> <new>` line. The DEV_PATCH branch checks
`${pipestatus[1]}` and is not affected. Every run in this note shows its `DEV_SET ... ->` line, so none is affected. The two accidental runs serve as the MCE null controls above.
A one-line fix (check `${pipestatus[1]}` after the DEV_SET block, as the DEV_PATCH branch does) is owed in `auspac/`, which this step may not edit.

## What carries to the adjudication

1. **105 and 145 are real, and both corrections trade neutrality rows** (105: three marginal LR FAILs and slower settling of the permanent arms; 145: external balance improves by 80 % while four real-wage rows fail).
   Both need the forward walls, so they go to the screen before any ruling.
2. **30**: the MC7 subtraction is right for trend steps and wrong for the baseline, and no single coefficient serves both. The consistent form (an MCE labour leg with no reference) is untested.
3. **47 and 255**: both switches are material. 47 carries a quarter of the commodity arm's consumption response and its long-run real-wage gain; 255 carries a fifth to a quarter of the eps_g CPI and policy-rate peaks.
   For both, the reviewer's point argues for a structural form (market-sector deepening, slack-dependent heads), not for switching off.
4. **98**: the fuel tie makes the commodity arm's CPI impact positive in both regimes (in MCE it flips the cell's sign), and it carries about a fifth of the consumption response.
5. **85**: the IRF part is modest (6 % on the RER peak, about 10 % on spill-overs). The launch-gap part needs the history rebuild.
6. **116**: immaterial (at most 0.005). **215 and 274** are instrument and artefact fixes. For 274, the band object D2 scores (generic or #REGIME) must be decided before the rebuild.
