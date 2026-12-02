<!-- model-sha1: 547db798bba715a568f42edc3f393555f5fa09b0 | repo-head: 39a2efe | flags:  | written: 2026-12-02 -->

# External review of the RDP (2026-12-02): rulings memo for the principal

Model of record: the dd-form model, compiled joint **547db798bba7** (`auspac/model/consumption_joint.mod`; the MCE and HY files are
generated from it). Nothing under `auspac/`, `archive/`, `documentation/` or `data/` was edited by this workflow, the register was not
touched, and no git command was run. Every model claim below is marked **[stated]** (read in code, a report or a run log) or
**[inferred]**. File references without a path are to `auspac/model/consumption_joint.mod` (`:NNNN`); `MCE:` is
`consumption_joint_mce.mod`. Evidence paths are relative to `research/audits_reviews/rdp_feedback_2026-12-02/`.

How to read the test numbers. Every run here is a **Tier D read** (`auspac/run_dev.sh`): T = 200, no pilot, no recalibration, no
re-estimation, **no re-mint of any PAC expectation**, and **no forward walls** (W1, W2, W3e). R0 runs carry the long-run (LR) probe arms
named in each item; MCE runs were made on two fixed shock sets (G1: eps_i, eps_s, eps_tot_perm, eps_tp, eps_pibar_au; G2: eps_i,
eps_eff_bar, eps_pop_bar, eps_ustar). Every run was compared with a null control on the same record: R0 null 0 of 195 cells moved and
LR 358 PASS / 15 FAIL over 18 arms (`evidence/cand/RVC0N2.out`, `RVC0N2_lr_report.txt`); MCE nulls 0 of 155 cells each (R0 + MCE cells of
the shock set; `RVCG1R.out`, `RVCG2R.out`); in-run sensitivity null 0 of 195 (`evidence/sens/RFS1.out`) [stated]. Where an MCE run's cell
count is given below it is the MCE cells alone unless stated. A cell is the leg's largest-absolute deviation
over T = 200 with its quarter. "Move" means more than 10 %. Class bands are **comparators, not walls** (ruling 2026-08-18); where a
cell's band position is given it is information only, and nothing below recommends a value because it lands in a band.

Shock glossary: eps_i = +100 bp one-quarter policy-rate innovation; eps_g = public spending; eps_s = 10 % real appreciation shock;
eps_tot_perm = +10 % permanent commodity price (trend and observed level together); eps_wdr = world demand; eps_eff_bar,
eps_pop_bar, eps_ustar = permanent efficiency, population and NAIRU steps; eps_c = consumption demand; eps_tp = term premium;
eps_pibar_au = inflation-target shift. "R0" = backward expectations, "MCE" = full model-consistent, "HY" = hybrid (financial markets
forward).

---

## 1. In ten lines

1. The reviewer read the abridged paper only, so each equation comment was checked against the compiled model: 232 of the 358
   comments were read (223 Substance or Evidence, 9 Presentation); 126 were left for the paper pass (89 Presentation and 37 Substance
   or Evidence that the triage put in the paper or forecasting pass, four of which touch the model and are owed a check: section 5.7)
   [stated, `evidence/comment_index.json`].
2. Verdicts on the 232: 13 defects (9 in model equations, 4 in certification instruments or the provenance generator), 43 ruled design
   choices, 35 tests needed, 23 empirical checks needed, 117 paper-only and 1 reviewer misreading; 17 are of high importance for the
   model (table in section 6) [stated, counted from that table]. One more instrument defect was found by this workflow (D22).
3. **True of the model, and material:** the equilibrium exchange rate prices commodity moves at 0.214 on history and 0.40 on the
   projection (85); the household illiquid and housing stocks, revalued in real terms, are diluted at nominal growth (105);
   `au_theta_feer` is derived from the frozen reference's trade elasticities, not the live ones (145); the MCE consumption
   growth-neutrality term leaves the host's growth terms supplying 0.82 of the target's trend growth on the no-shock path, so the
   error-correction term must close a standing target gap (30) [stated for the coefficients; the gap's size is not measured].
4. **True of the model, and small or latent:** rent counted again through core CPI (203); four fiscal property-income series missing a
   /100 (41, nothing reads them); the supply scale factor omits the NAIRU margin (101); the R0/MCE dating of expected inflation (116,
   measured at most 0.005); two hidden /100 bridges (307) [stated].
5. **True of the certification instruments, not the model:** R0 scored on its Q200 level where MCE and HY are scored on peaks (215);
   unemployment counted twice in D2 (185); two monetary class bands taken from a digitisation the later overlay contradicts (274);
   the provenance table misclassifies (10); and, found here, `run_dev.sh` runs the null silently on a misspelled `DEV_SET` [stated].
6. **What was tested:** 24 Tier D runs (8 sensitivity RFS1 to RFS8; 12 candidate runs and 4 null controls, RVC*) and 6 empirical reads
   in the blocks' own frame, each run against its null and each read with a self-check that reproduces the shipped coefficient or
   series to machine precision [stated, `evidence/sens/`, `evidence/cand/`, `evidence/emp/emp_reads.txt`].
7. **Largest sensitivities:** the price-demand slope moves the R0 monetary CPI trough from -0.111 to -0.351 (record -0.196); policy
   smoothing at the block's estimates deepens every R0 monetary extremum, by 9 to 21 % at 0.9435 and by 17 to 43 % at 0.9600 (GDP,
   consumption, business investment, CPI, unemployment, RER); doubling the household stock propensities deepens the consumption trough
   by 33 % [stated, RFS1, RFS2, RFS8].
8. **The industry split matters for a sign:** without mining investment's response, the permanent commodity gain is contractionary in
   R0 (GDP -0.359 at Q10 and still -0.116 at Q80, against the record's +0.508 at Q80) [stated, RFS4].
9. **Three of the reviewer's switch-offs are material but argue for structural forms, not for switching off:** capital deepening in the
   market price target (47), public hiring in market potential (255), and the fuel price's tie to the bulk commodity index (98).
10. **Not done:** the full battery on 547db (the paper's long-run table is UFF1), the forward horizon check, every re-mint (speeds),
    and the forward walls for any candidate; section 5 lists them.

---

## 2. Decisions for the principal

Ordered by importance. Each item: what the model does; the test and its numbers; options; recommendation; rulings touched.

### D1. The price-demand slope: 0.09 on the sector gap or on its contribution (comments 26, 14)

**What the model does** [stated]. `au_pq_ygap_sr` = 0.1543739 (`:1799`), set as `0.09 / pprod('w_qn_nm')` (`auspac/blocks/prices.m:62`),
multiplies `AU_YHAT_NM_DEM` in the market VA price host (`:2951`), and `AU_YHAT_NM_DEM = au_w_qn_nm*(log(AU_Q_NM) - AU_QN_NM_L - AU_QADJ_NM)`
(`:3695`) with `au_w_qn_nm` 0.583. So the loading on the unweighted non-mining market gap is exactly FR-BDF's 0.09. FR-BDF's regressor is
the whole-economy gap (wp736, Table 4.4.1 "ŷ Output gap"; the market-branch gap is a separate symbol) [stated, `evidence/verify_prices.md`
§26]. Dividing by 0.583 is like for like only if the other 41.7 % of the economy moves one for one with the market sector [inferred].
It is a short-run term: no minted loading depends on it [stated].

**Test** (RFS1, R0; `evidence/sens/RFS1.out`, `SENSITIVITY.md` §1) [stated]:

| `au_pq_ygap_sr` | eps_i CPI y/y trough | eps_i GDP | eps_i consumption | eps_i unemployment | eps_g CPI y/y peak |
|---|---|---|---|---|---|
| 0.1544 (record) | -0.196 @Q11 | -0.324 @Q10 | -0.268 @Q13 | +0.116 @Q10 | +0.521 @Q6 |
| 0.09 (undivided) | -0.126 @Q11 | -0.333 @Q10 | -0.298 @Q14 | +0.118 @Q10 | +0.320 @Q7 |
| 0.0772 (half) | -0.111 @Q11 | -0.336 @Q11 | -0.304 @Q14 | +0.118 @Q10 | +0.282 @Q7 |
| 0.3087 (double) | -0.351 @Q10 | -0.302 @Q9 | -0.215 @Q11 | +0.110 @Q10 | +0.991 @Q6 |

Panel-wide 55, 63 and 71 of 195 cells move by more than 10 % at 0.09, half and double. The three "sign" flags at 0.09 are lobe switches
(eps_g business investment; eps_tot_perm CPI, whose +0.15 impact lobe becomes the extremum; eps_wdr policy rate, a cell of about 0.014
whose late negative lobe overtakes the Q10 one). On eps_i, output and unemployment move by at most 7 %.
This is the one calibration that moves the headline monetary CPI cell a great deal [stated]. Not run: the MCE and HY cells at 0.09, and
the read that decides the question (below).

**Options.** (a) Keep 0.09 / 0.583 and state the assumption that the rest of the economy's gap moves with the market sector. (b) 0.09 on
the contribution (no division). (c) Decide after the read: on the record's eps_i and eps_g paths, `AU_Y_GAP` beside
`AU_YHAT_NM_DEM / 0.583`. If they move together, (a) is like for like; if the sector gap runs about 1.7 times the aggregate gap, (b) is.

**Recommendation.** (c): run the read (a path dump from the existing record, minutes) and choose the regressor on it, with the MCE and
HY cells at the chosen value (`DEV_MCE=1 DEV_SET="au_pq_ygap_sr=0.09"`). These are Tier D reads to choose the design; if (b) is
chosen, the change still goes through the screen and the landing battery before it is the record. The choice should rest on which
regressor matches FR-BDF's, not on where the CPI cell lands relative to the class band, though if (b) is chosen the paper must say that
the R0 trough moves from outside to inside it.
Comment 14's attribution sentence ("what explains the larger CPI responses") should be written from this table.

**Rulings touched.** Disclosure 3; register §1.-673 (row DH4.3, 2026-09-28), which took the division on the share argument and did not
test the comparability of the regressor. The reviewer's argument is new to the record. R423 / R494 (no wage-side level correction) are not
touched: the test is a read.

### D2. The equilibrium exchange rate: 0.214 on history, 0.40 on the projection (comment 85, with 111 and 180)

**What the model does** [stated]. `AU_S_BAR` (`:2774`) carries `-100*au_theta_rer_com*(AU_PCOM_BAR-au_pcom_norm)` (0.214) and
`-100*au_pcib_theta*AU_PCIB_L` (0.185552), where `AU_PCIB_L` (`:2801`) smooths the trend's change since launch and is zero on history.
History builds `AU_S_BAR = -0.214*100*(AU_PCOM_BAR - mean)` (`auspac/blocks/financial_anchors.m:28-31`) with `AU_PCOM_BAR = AU_PCOM_L`.
So a pre-launch commodity move is priced at 0.214 for ever, a post-launch one at 0.40. The premium `AU_S_PREM` (`:2744`) and its AR(1)
`au_sp_rho` 0.4598 are estimated on the history gap built that way.

**Tests** [stated].
- Empirical (E3, `evidence/emp/emp_reads.txt`): on the record's history gap the ADF test does not reject a unit root (ADF(1) -2.35,
  ADF(4) -1.48, 5 % critical -2.87 / -2.85). Built with the projection's full loading 0.3996 on the level, ADF(1) is -3.56 (rejects at
  5 %) but ADF(4) is -2.35 (still does not reject); the launch gap is -15.32 % against the record's -18.64 %, and the premium's AR(1) is
  0.389 against 0.460. The self-check reproduces `au_sp_rho` to 6e-17. The 0.3996 build applies the long-run loading at once; the
  model's own two-part law (0.214 on the level plus 0.1856 on a 0.944 smooth of the change) would give a history between the 0.214 and
  0.3996 builds, so these numbers bound option (a) rather than measure it [inferred].
- Tier D for the IRF part (RVC85R, R0, all shocks; RVC85M, R0 + MCE on G1; `DEV_SET au_sp_rho=0.389`). Only eps_s moves: [superseded] (trial settings, or the record before this review, joint 547db798bba7)

| eps_s | R0 record | R0 variant | MCE record | MCE variant |
|---|---|---|---|---|
| RER peak | -12.28 @Q2 | -11.57 @Q2 | -12.20 @Q2 | -11.49 @Q2 |
| GDP | -1.323 @Q6 | -1.193 @Q5 | -1.323 @Q5 | -1.209 @Q5 |
| CPI y/y | -0.937 @Q4 | -0.865 @Q4 | -1.090 @Q4 | -0.998 @Q4 |
| policy rate | -0.750 @Q11 | -0.670 @Q11 | -0.933 @Q9 | -0.829 @Q9 |

  Long run (4 arms; R0): 89 PASS / 3 FAIL against the null's 87 / 5 on the same arms (PASS counts include CONVERGING, as the probe's
  headline does); eps_s `AU_HH_COR` -0.0106 FAIL to -0.0093 PASS and `AU_RW_L` 0.0112 FAIL to 0.0098
  PASS; eps_s NFA/GDP at Q200 -3.81 to -3.36, still FAIL. The two heals are scaling, not structure [inferred]. The MCE eps_s policy-rate
  cell, the one R483 recorded as D2' NOT MET (one of the seven cells it pinned open, `EDGE2X` in `auspac/aux/three_regime_pin.txt`), stays
  far outside (-0.829).
- Not testable at Tier D: the launch gap (-18.6 against -15.3), which is the larger part of the defect.

**Options.** (a) Rebuild the history equilibrium with the model's own two-part law (0.214 on the level plus 0.1856 on a 0.944 smooth),
re-estimate `au_sp_rho`, one pilot and a light battery. (b) Keep the stated limit of R470 and disclose it with the numbers above.

**Recommendation.** (a), as a row in the next batch. At the full projection loading the history gap's launch value moves by about 3
points and the ADF(1) test rejects a unit root where the record's gap does not (ADF(4) rejects in neither); the IRF cost is modest (about
6 % on the RER peak, 8 to 11 % on spill-overs). The re-estimate of `au_sp_rho` changes the persistence R483 accepted and disclosed (and
the seven cells it pinned open); it is a re-estimate on a corrected history, not a tune toward the band, and the pins are re-cut on the
landing record. Disclose with it that the interest leg's imposed
unit loading is rejected on history (level-form beta -0.320, s.e. 0.623, t against 1 -2.12; E3): it is a theory target under R478, kept
by the coefficient policy, and the data do not support it (comment 111). Comment 180's one-sided history trend belongs in the same
rebuild, if at all.

**Rulings touched.** R470 (§1.-1205: "History keeps the ported 0.214 alone", recorded as a limit). Row SDL1 (immediate 0.40 on the
projection) was a D3 kill (§1.-1221); that was a change to the projection law, not to the history, so it does not bear on (a). R477 to
R482 (row UF gap form) and R478 (FR-BDF's (1-rho) loading) are not re-opened; R483 (the shock's estimated persistence accepted, seven
cells pinned open) is touched by (a) through the re-estimate, as stated above.

### D3. Household stocks revalued in real terms but diluted at nominal growth (comment 105)

**What the model does** [stated]. `AU_HH_IFA = AU_HH_IFA(-1)/(1+au_hh_g)+...` (`:3431`) and
`AU_HH_HA = AU_HH_HA(-1)*(1-au_hh_dep)/(1+au_hh_g)+...` (`:3434`), with `au_hh_g` 0.013 (trend **nominal** income growth); the two
revaluation brackets are real (real house-price change; yield changes net of income growth). The real trend is `au_g_y` 0.5537 % a
quarter.

**Test** (RVC105R, R0 all shocks and all 18 LR arms; RVC105M, R0 + MCE on G1; patch `patches/cand_105_real_dilution.py`, gap form at
`:3431` and `:3434`) [stated, `evidence/CANDIDATES.md` §105]:
- Cells: R0 0 sign, 0 move, 3 peak-quarter; MCE (G1) 0 sign, 1 move (eps_tot_perm ten-year yield +0.044 to +0.038). Consumption peaks: eps_i -0.2680 to -0.2723 (R0), -0.2530 to -0.2565 (MCE); eps_tot_perm
  +1.0147 to +0.9876 (R0), +0.9597 to +0.9375 (MCE); eps_eff_bar +0.9776 to +0.9454 (R0).
- Long run: 356 PASS / 17 FAIL against the null's 358 / 15. New, marginal FAILs: eps_eff_bar `AU_IB` 1.0482 to 1.0517 and eps_pop_bar_B
  `AU_IB` 1.0459 to 1.0503 (tolerance 0.05); eps_s `AU_M` -0.0097 to -0.0102 (tolerance 0.01). eps_eff_wdr / eps_pop_wdr consumption at
  Q200 0.995 / 0.999 to 0.981 / 0.982 (still PASS). eps_g real wage MOVING to PASS. No row became MOVING.
- Not measured: W3e (a forward wall; Tier D has none). The no-shock stock level also changes, because the references come from a second
  pass with the household stock terms off; responses are unaffected because the laws are linear [inferred].

**Options.** (a) Correct to real dilution and accept the slower settling of the permanent arms. (b) Keep the nominal factor and disclose
it as a damping device.

**Recommendation.** (a), but through the screen first, because only the forward walls can tell whether the correct convention costs W3e.
If W3e holds, land it with the batch and disclose the three marginal LR rows. If W3e fails, (b) with the disclosure, since the defect's
class-panel cost is about 0.01 or less on temporary arms (largest: R0 eps_g consumption, 0.011).

**Rulings touched.** R458 confirmed by R460 (§1.-1194, §1.-1196); disclosure 87 gives 1.3 % as calibrated; the comment in
`apply_review_rows.m:488` ("the inflation asymmetry ... is intended and kept") covers the revaluation bracket, not the carry-over. The
reviewer's argument is new.

### D4. `au_theta_feer` is derived from the frozen reference's trade elasticities (comment 145)

**What the model does** [stated]. `auspac/blocks/feer_theta.m:14-16` computes theta from `pprod` (the frozen reference's object), called
at `auspac/blocks/financial.m:752`; compiled 0.5894640. Re-derived on the live elasticities (import gammas -0.79352 / -0.01499; live
export elasticity 0.53574 x (1 - 0.515788 - 0.0405)) it is **0.6748** with farm exports not credited with world demand, 0.7363 if they
are [stated arithmetic, `evidence/CANDIDATES.md` §145]. `au_feer_qm` (0.186) was calibrated at 0.589 (disclosure 85).

**Test** (RVC145R, R0 all shocks; LR on the default four arms plus the three world-demand arms; `DEV_SET au_theta_feer=0.6748`; mining [superseded] (trial settings, or the record before this review, joint 547db798bba7)
expectation not re-minted, `au_feer_qm` not moved) [stated]:
- Cells: 3 sign (lobe switches), 7 move. RER eps_wdr -0.573 to -0.645; eps_eff_bar +0.587 to +0.659. eps_wdr GDP extremum +0.039 @Q4
  becomes -0.046 @Q86 (the late lobe deepens by about 0.013).
- Long run at Q200: eps_wdr_perm NFA/GDP +1.41 to +0.25, unemployment gap +0.0048 to +0.0084; eps_eff_bar NFA/GDP -1.57 to -0.41. New
  FAILs: eps_eff_bar real wage 0.973 to 0.940 and `AU_RW_L` -0.036 to -0.068; eps_pop_bar_B real wage -0.030 to -0.063 and `AU_RW_L`
  -0.039 to -0.070 (tolerance 0.05 on all four). The two global supply arms (eps_pop_wdr, eps_eff_wdr) unchanged within 0.001; the
  permanent world-demand arm eps_wdr_perm moves as above.

**Options.** (a) Re-point `feer_theta` at the live elasticities, re-calibrate `au_feer_qm` at the new theta, re-mint (screen). (b) Record
0.589 as a calibration and drop "derived" from the paper.

**Recommendation.** (a), taken to the screen with `au_feer_qm` re-calibrated, because the ruling that created the term says "derived from
the twin's own trade elasticities" (§1.-518) and the code does not do that (its own header says "production's"; in September the two
sets may have coincided [inferred]). The measured price is four supply-arm real-wage rows that each move about 0.03 and end 0.010 to
0.020 beyond their 0.05 tolerance, against a 74 to 82 % smaller external-balance residual at Q200. If the screen's walls or the re-calibrated `au_feer_qm` make (a)
worse on balance, (b), with the paper's "derived" removed either way.

**Rulings touched.** §1.-518 (row N4.2); disclosure 85 (`au_feer_qm`); R491 (judge closures on the commodity, world-demand and supply arms
and the walls; the supply arms are where (a) costs).

### D5. MCE consumption growth-neutrality term (comment 30)

**What the model does** [stated]. `MCE:2509` `au_gn_mce_hh_cor = 1 - au_hh_cor_pac_L1 - b0/(1 - 0.98(1 - b0)) - alpha_c_wb*au_cwg_on`
= 1 - 0.01 - 0.8721 - 0.18 = -0.0621 (generator `build_joint_mce.m:206`). The host's labour leg reads
`au_cwg_on*(diff(AU_ELS_L(-1)) - X_AU_DELSREF)`, zero on the no-shock path, so with the target growing at g the host's lag, forward
(b0 = `au_ecm_pac_consumption` 0.12) and growth-neutrality terms supply 0.01 + 0.8721 - 0.0621 = 0.82 g, and the remaining 0.18 g has to
come from a standing gap through the error-correction term [the sum stated; the standing gap inferred].

**Test** (RVC30M, R0 + MCE on G2; patch `patches/cand_030_mce_gn_cons.py` drops the subtraction in the workspace generator; R0 cells
identical to 1e-6) [stated]. MCE: 1 sign, 4 move. Consumption on the trend steps jumps at Q3 by +0.135 (eps_eff_bar, eps_pop_bar) and
+0.140 (eps_ustar) and decays (+0.048 at Q12). CPI y/y eps_pop_bar -0.181 to -0.157, eps_ustar -0.240 to -0.216; eps_eff_bar policy
rate -0.095 to -0.080; eps_eff_bar quarterly CPI lobe switch. eps_i consumption -0.0039. Not measured: the baseline target-gap level
(Tier D publishes deviations only).

**Reading.** The subtraction is right on trend steps (the labour leg already adds 0.18 of the step against its fixed reference) and wrong
on the no-shock baseline; neither coefficient serves both [inferred from the test].

**Options.** (a) Keep row MC7's form and disclose the baseline shortfall. (b) Drop the subtraction (tested above: trend-step spikes).
(c) Keep the subtraction and let the MCE labour leg read growth with no reference (drop `-X_AU_DELSREF` from the MCE host and its
declaration together), so both the baseline and the trend steps are consistent.

**Recommendation.** (c), tested next: a generator edit at Tier D with `DEV_MCE=1`, plus `pf_gn_wedge_probe.m` re-pointed to read the MCE
no-shock target gap before and after, then the screen. Keep (a) until it passes.

**Rulings touched.** Row MC7 (§1.-1223 to §1.-1225; the principal left `AU_L_MKT` out, 2026-11-30), which records the subtraction with no
baseline argument. The closed item "hand-rolled m=1 MCE recursion" is not touched: this is a coefficient inside it, not the recursion.

### D6. Total capital, including mining and dwellings, deepens the market price target (comment 47)

**What the model does** [stated]. `AU_K = AU_KB + AU_KH` (`:3470`); aggregate potential is one CES pair on `AU_K` (`:3479`); the market
VA price target reads `-au_kd_on*AU_KDEEP(-1)` (`:2954`) with `AU_KDEEP = AU_YSTAR_L - AU_ELS_L - X_AU_KDREF` (`:2957`), `au_kd_on` 1.

**Test** (RVC47R, R0 all shocks, LR on six arms; RVC47M, R0 + MCE on G1; `DEV_SET au_kd_on=0`) [stated]: [superseded] (trial settings, or the record before this review, joint 547db798bba7)
- R0: 1 sign, 16 move. eps_tot_perm consumption +1.015 to +0.769 (-24 %), GDP +0.514 to +0.447; trend-arm CPI deeper (eps_eff_bar
  -0.182 to -0.235).
- R0 long run: eps_tot_perm at Q200 unemployment gap +0.0002 to +0.0153 and rising, real wage +0.190 to +0.017, consumption 0.891 to
  0.669. New FAILs: `AU_IB` on the efficiency and population arms (1.053, 1.050), eps_s `AU_M` -0.0135 and real wage +0.0146.
- MCE (G1): 5 sign, 19 move (6 / 23 with the R0 cells of G1); temporary arms move too (eps_i consumption -0.253 to -0.224; eps_pibar_au +0.253 to +0.144).
- Of `AU_K`'s +0.89 % on eps_tot_perm, `AU_KB_NM` is only +0.34 %: most of the deepening the market price sees is mining and dwelling
  capital [stated, LR REPORT rows].

**Options.** (a) Keep. (b) Switch off (tested: breaks internal balance on the commodity arm). (c) Market-sector deepening in
`AU_KDEEP` (`AU_QN_NM_L` less labour), with the reference in `auspac/parity/auspac_baseline.m:1186` changed with it: a clone row.

**Recommendation.** (c) as a design row in a clone, after this ruling; keep (a) until then and disclose the share above.

**Rulings touched.** Row KD (§1.-1173; disclosures 72(e) and 60), listed in the register as "open, not sized"; this is the sizing. No
ruling on the CES pair over total capital.

### D7. Cyclical public hiring lowers market potential (comment 255)

**What the model does** [stated]. Market potential reads `au_gm_on*(AU_NSTAR_MKT_L(-1) - AU_NSTAR_L(-1) - X_AU_NMSREF)` (`:3509`) and
`AU_NSTAR_MKT_L = log(exp(AU_NSTAR_L) - AU_N_M - AU_N_NMK - AU_N_AG)` (`:3845`) nets **actual** heads of the other sectors. The market
hours target reads the same object (`:2924`, `:3833`) with no switch.

**Test** (RVC255R, R0 all shocks, LR on five arms; `DEV_SET au_gm_on=0`) [stated]. 6 sign, 33 move. eps_g CPI y/y +0.521 to +0.411 [superseded] (trial settings, or the record before this review, joint 547db798bba7)
(-21 %), policy rate +0.427 to +0.320 (-25 %), unemployment trough -0.427 to -0.367 with a later overshoot of +0.11 at Q12 to Q16,
consumption -0.677 to -0.563, RER -0.562 to -0.401. Trend-arm CPI troughs shallower (eps_pop_bar -0.250 to -0.174). Long run: eps_g
`AU_HH_COR` 0.0096 to 0.0176 (new FAIL, tolerance 0.01); eps_g NFA/GDP at Q200 +0.86 to +2.04; eps_s `AU_HH_COR` heals.

**Options.** (a) Keep row GM. (b) Switch off (tested: breaks the eps_g consumption row). (c) Slack-dependent form: net only other-sector
heads above their own trend, in both the potential law and the hours trend; a patch with a new reference, so a clone row.

**Recommendation.** (c) as a design row; (a) until then, with the disclosure that row GM carries about a fifth of the eps_g CPI peak and a
quarter of its policy-rate peak, and that the paper's "unemployment little changed" is not so (14 %).

**Rulings touched.** Row GM, R435 (the principal, 2026-11-12), register §1.-1170, disclosure 69(b). Rulings are soft barriers (principal
2026-11-12); this re-opens GM's form, not its existence.

### D8. Oil and fuel follow the bulk commodity index one for one (comment 98)

**What the model does** [stated]. `AU_P_OIL_USD_L` moves with `100*ΔAU_PCOM_L` (literal 1, `:2690`) and `AU_P_FUEL_USD_L` with
`au_beta_fp` 0.9253 of it (`:2693`, ported). Only fuel reaches the CPI (`:3092`, `:3107`, then the energy component); oil is zero-loaded
(`au_food_omega` 0, `:3134`). On history both are data (mining.m:288-300); the tie binds on the projection.

**Tests** [stated]. R0 (RFS5, patch decoupling both from the permanent step) and MCE (RVC98M, `DEV_SET au_beta_fp=0`; its R0 cells match RFS5 [superseded] (trial settings, or the record before this review, joint 547db798bba7)
within 0.0001, so oil carries nothing; `au_beta_fp=0` cuts fuel from every commodity change, equivalent on this arm because trend and [superseded] (trial settings, or the record before this review, joint 547db798bba7)
level step together):

| eps_tot_perm | R0 record | R0 variant | MCE record | MCE variant |
|---|---|---|---|---|
| CPI q/q Q1 | +0.142 | -0.070 | +0.141 | -0.070 |
| CPI y/y extremum | -0.208 @Q11 | -0.213 @Q11 | +0.154 @Q2 | -0.133 @Q4 |
| consumption | +1.015 @Q117 | +1.224 @Q119 | +0.960 @Q80 | +1.140 @Q80 |
| GDP | +0.514 @Q90 | +0.568 @Q92 | +0.488 @Q76 | +0.522 @Q79 |

The fuel tie is the whole positive CPI impact (+0.21 pp at Q1, +0.26 pp year-ended at Q4); after the first year the year-ended paths
coincide within 0.006 (R0). In MCE it decides the sign of the arm's CPI cell. It also carries about a fifth of the consumption response. Found on the way:
`au_beta_pcmf_com` (the foreign-manufactures link) is **inert** on every panel cell, because `AU_PCM_F_L` cancels out of `AU_PCM_AUD_L`
(`:3086`, `:3089`; RFS5 variant 8b byte-identical to 8a).

**Options.** (a) Keep and disclose the size. (b) A design row: should a permanent bulk-commodity trend step move the fuel price at all,
or should fuel follow its own oil process? (c) Drop the inert manufactures link or make it reach import prices.

**Recommendation.** (a) now; (b) as an open design question for you. The tie is not rejected by the data the verifier read (elasticities
1.015 and 1.045, low R-squared) and the RBA index includes energy, so it is not a defect by the numbers. For (c), remove the paper's
description of a manufactures channel, or the link; it changes nothing measured.

**Rulings touched.** Disclosure 66 (programme XD, review row 1.1, R434, §1.-1166/-1167); R140 (`au_food_omega` 0).

### D9. The household stock propensities: basis and sensitivity (comments 108, 270)

**What the model does** [stated]. `au_hh_gn = au_hh_gi = au_hh_gh = 0.0095` in gap form (`:2525`), beside `au_c_w` 0.1 on the wealth gap.
Stock ratios over annual non-property income -1.072 / 5.006 / 8.654. The landing's stated basis is "the wealth sensitivity the model had
before the row" (disclosure 87). It does not reproduce: a 1 % house-price rise moved the old term 0.069 % and moves the stock term 0.082 %;
a uniform 1 % rise gives 0.0095 x 12.588 = 0.1196 against 0.1; the exact match is 0.1 / 12.588 = 0.0079 [stated arithmetic,
`evidence/verify_households.md` §108]. 0.0095 matches the superseded `au_c_w` 0.1193 (0.1193 / 12.588 = 0.00948) [inferred; no
derivation is recorded]. Separately, the landed stock ratios are 1.292 times the spec's on all three (over non-property rather than
disposable income [inferred from the exact common factor]), which bears on the RBA panel values tested against W3e, not on 0.0079.

**Test** (RFS2, R0, all three doubled to 0.019) [stated]. eps_i consumption trough -0.268 to -0.357 (-33 %), GDP -0.324 to -0.357, CPI
-0.196 to -0.214, unemployment +0.116 to +0.127; investment and RER unchanged; 16 cells move. Not run: 0.0079, the MCE cells, the LR arms
and W3e.

**Options.** (a) Keep 0.0095 and restate its basis (about 0.12 on log net worth; 0.082 per 1 % house price). (b) Move to 0.0079 to
honour the stated basis.

**Recommendation.** (a), with a Tier D read of 0.0079 (R0, all 18 LR arms, then `DEV_MCE=1`) published as sensitivity. The value is a
calibration of an unidentified term; changing a landed row for an arithmetic restatement costs a battery. If you prefer the stated basis,
(b) goes with the batch through the screen. Separately, re-read the W3e evidence at the like-for-like RBA panel values before the paper
says those values fail the wall, since the landed ratios made the "panel" values about 1.3 times the panel's own housing elasticity.

**Rulings touched.** R458 and R460 (§1.-1194, §1.-1196); disclosure 87. The factor 1.292 is new to the record.

### D10. Policy smoothing 0.92 (comment 19, with 222)

**What the model does** [stated]. `AU_I_GAP = 0.92*AU_I_GAP(-1) + 0.0815412*AU_PI_GAP_TAR(-1) - 0.0273056*AU_U_GAP(-1) + res` (`:2585`,
`:1467-1469`); long-run gains 1.0193 and -0.3413. The block's estimates: full sample 0.960038 (t 59.38), without the floor quarters
0.9435 (s.e. 0.0200, t against 0.92 +1.17) (`auspac/blocks/policy_block_report.txt:40,52`). The paper's 0.9615 is the earlier fit on
the belief gap (R384); both 0.9600 and 0.9615 were run.

**Test** (RFS2, RFS8; R0, eps_i; long-run gains kept unless stated) [stated]:

| rho | GDP | consumption | business inv. | CPI y/y | unemployment | RER | rate Q8 / Q16 |
|---|---|---|---|---|---|---|---|
| 0.92 (record) | -0.324 @Q10 | -0.268 @Q13 | -1.345 @Q15 | -0.196 @Q11 | +0.116 @Q10 | -0.866 @Q6 | 0.48 / 0.10 |
| 0.9435 | -0.367 @Q12 | -0.317 @Q15 | -1.627 @Q17 | -0.220 @Q11 | +0.127 @Q10 | -0.948 @Q6 | 0.61 / 0.25 |
| 0.9600 | -0.414 @Q14 | -0.371 @Q18 | -1.925 @Q19 | -0.243 @Q12 | +0.137 @Q11 | -1.021 @Q7 | 0.71 / 0.40 |
| 0.9615 | -0.419 @Q14 | -0.377 @Q19 | -1.959 @Q20 | -0.245 @Q12 | +0.138 @Q11 | -1.029 @Q7 | 0.72 / 0.41 |
| 0.9600 as estimated (u gain doubled) | -0.405 @Q13 | -0.357 @Q17 | -1.847 @Q18 | -0.240 @Q12 | +0.136 @Q11 | -1.015 @Q7 | 0.69 / 0.34 |

The responses deepen with the persistence of the rate path itself (the impulse is +1.000 at Q1 in every variant). Tier D does not re-mint,
so any part of the R0 loadings that embeds the rule keeps 0.92 [inferred].

**Options.** (a) Keep 0.92 and publish this table. (b) Move to 0.9435.

**Recommendation.** (a). The estimate without the floor quarters does not differ from 0.92 at 5 % (t +1.17), so the ruling is not
against a significant estimate on that sample. The full-sample estimate 0.960 (s.e. 0.0176, so about 2.3 s.e. above 0.92) does differ:
R384 overrode it at the principal's instruction after R376's W3e kill, and row 5.1 kept 0.92 because the estimate made the consumption
trough later and deeper (register §1.-1084, §1.-1173) [stated]. Publish the table
as the sensitivity the reviewer asked for, and say that 0.9615 and 0.9600 are two fits on two gap definitions.

**Rulings touched.** R384 (§1.-1084); review row 5.1 (§1.-1173); disclosure 33. The review adds no new argument; the sensitivity is new.

### D11. Imports: sample and intercept (comments 206, 254)

**What the model does** [stated]. Import ECM fitted 1995Q1 to 2026Q2 with no dummies and no intercept (`auspac/blocks/imports.m:209-213`);
target `AU_M_O` (`:3227`) with imposed or derived slopes and one estimated constant; host `:3224` carries `au_g_m/100` as its drift (and
nets it from the lagged growth term) and subtracts `AU_G_IAD`.

**Test** (E2, block frame; self-check reproduces `au_ecm_pac_m` 0.1515 and `au_m_pac_L1` 0.1455 to 3e-17) [stated]. Target gap ADF(1) /
ADF(4): full sample -2.52 / -2.27, to 2019Q4 -3.34 / -2.93 (critical -2.86 / -2.85). The non-stationarity comes from 2022-26, not 2020-21.
Speed 0.1464 excluding 2020-21 (pandemic quarters do not decide it); to 2019Q4 0.3278 (t 6.08) with lag 0.0971 (t 1.25); with an intercept
the intercept is 0.00631 (t 2.94) and the lag falls to 0.0981 (t 1.49). Mean import growth 0.01461 a quarter against `au_g_m/100`
0.00554. Not run: the Tier D proxy.

**Options.** (a) Keep and disclose. (b) Estimate to 2019Q4. (c) A share term or intercept in the target.

**Recommendation.** (a) now, plus the Tier D proxy `DEV_SET="au_ecm_pac_m=0.3278,au_m_pac_L1=0.0971"` against the null to size (b) on [superseded] (trial settings, or the record before this review, joint 547db798bba7)
the class panel; rule between (b) and (c) on that read, and take the chosen form through the screen (re-mint) and the landing battery.
At 0.0971 (t 1.25) the lag fails the |t| >= 1.96 adoption rule, so a re-fit to 2019Q4 under R89 would keep the lag's ported value; the
proxy sizes the speed, not a shippable pair [inferred from `imports.m:207-208`]. The adoption of the lag (t 2.21 against zero in the shipped
fit, `imports_block_report.txt:17`) should be stated as conditional on the no-intercept form.

**Rulings touched.** R127 (the imports launch gap). No ruling on the sample.

### D12. Calibrated PAC speeds faster than the native fits (comments 140, 99)

**What the model does** [stated]. `au_ecm_pac_pq` 0.05 imposed (R425) against a native 0.0251 (s.e. 0.0101, t against 0.05 -2.46;
`prices_block_report.txt:250-254`); `au_ecm_pac_binv` 0.07 and `au_ecm_pac_mining` 0.03 calibrated. The speeds set the minted loadings
and growth-neutrality terms.

**Test** (RFS2, R0, `au_ecm_pac_pq=0.025`) [stated]. eps_i CPI -0.196 to -0.219 (-12 %); every other eps_i cell within 3 % (consumption [superseded] (trial settings, or the record before this review, joint 547db798bba7)
-2.2 %, imports and public spending -3 %); 33 cells move panel-wide. The read is **not clean**: `au_pq_rer` is a fixed number 0.0013
(`:1796`; in `prices.m:64` it is derived as theta_rer x the speed / b0_pQ, but Tier D does not re-run the block), so the host's implied
long-run RER loading (`au_pq_rer` / speed) doubles from 0.026 to 0.052, and `pe_pq_o` / `pe_pq_hat` keep their speed-0.05 loadings.

**Options.** (a) Keep R425 and disclose the unclean read. (b) Screen at the native speeds with re-mint and a re-derived `au_pq_rer`, all
three regimes.

**Recommendation.** (b), as the one screen run that answers comments 99 and 140 together, before the paper quotes any speed sensitivity.
No change to the speeds is recommended before it. Note for the ruling: R425 imposes a value against a significant estimate, which the
project's own rule says not to do without a ruling; the ruling exists, so this is a disclosure, not a defect.

**Rulings touched.** R425 (§1.-1155), disclosures 30 and 60; R250 and R254 (business-investment speed); review row 1.5 (mining, R434,
disclosure 68).

### D13. Rent counted again through core CPI (comment 203)

**What the model does** [stated]. `AU_PI_AU` (`:3149`) weights rent 0.065 and core 0.695; core (`:3146`) is the consumption deflator's
inflation less food and energy; the deflator's error-correction target loads the dwelling VA price level `AU_P_QDW_LEVEL` at `au_pc_wdw`
0.17655 (`:3143`). Weights sum to one. In the long run, through that target, the CPI's exposure to rent and the dwelling price is
0.065 + 0.695 x 0.17655 = 0.188 [inferred: it treats the dwelling VA price as the rent price and holds only once the deflator's
error correction has closed; the short-run exposure is smaller].

**Test.** None run; the arithmetic is exact, the reading above is not measured. **Options.** (a) Disclose that core is the consumption deflator and carries its dwelling
content. (b) Re-fit the core law without the dwelling price (not a one-equation fix). **Recommendation.** (a). **Rulings touched.** None on
the dwelling content of core; R392 and disclosure 48 rule the rent leg's unit loading.

### D14. The supply scale factor omits the NAIRU margin (comment 101)

**What the model does** [stated]. `AU_GSC = au_gsc_on*(AU_EFF_L + AU_LSUP_L - X_AU_GSCREF)` (`:3908`) against
`AU_ELS_L = log(1 - AU_UBAR_EFF/100) + AU_EFF_L + AU_LSUP_L` (`:3476`); it scales farm investment, residual demand and farm inventories,
while farm output scales with `AU_ELS_L` (`:3704`). **Test.** None run. **Options.** (a) Correct the paper to "efficiency and trend labour
supply" and disclose. (b) Let the factor read `AU_ELS_L`, with its reference built the same way, in the next batch. **Recommendation.**
(a); (b) only if a batch touching `auspac_baseline.m` runs anyway (it moves only the NAIRU arm [inferred]). **Rulings touched.** Row XN,
R486 to R488, §1.-1214, disclosure 97 (silent on the margin).

### D15. Fiscal property income missing /100 (comment 41)

**What the model does** [stated]. `AU_YF_H`, `AU_YF_F`, `AU_YF_G`, `AU_YF_N` (`:3347-3356`) multiply percent rate gaps by stock weights
with no /100, while `AU_B_F/H/N` divide the same terms by 100. Nothing reads the four series (R367). **Recommendation.** Add the /100 in
`auspac/blocks/fiscal.mod:757-772` and `fiscal.m:431-434` at the next landing (control: 0 cells move), or delete the series.

### D16. R0 expected inflation is dated a quarter earlier than MCE's (comment 116)

**What the model does** [stated]. The R0/HY consumption target reads `AU_BS_PI_GAP + X_AU_PIWEDGE` (same quarter, `:2525`); MCE reads
`AU_PI_GAP(+1)`. **Test** (RVC116A target only; RVC116B target plus the same leg in `pe_pi_gap` `:2504`; R0, all 18 LR arms) [stated]:
0 sign, 0 move, 0 peak-quarter on 195 cells in both; largest move eps_s consumption -0.3111 to -0.3062 (A); in (B) at most 0.001 (eps_tot_perm
consumption +1.0147 to +1.0157); LR 358 / 15 in both, the null's. **Recommendation.** No model change; the paper states the two datings. The dwelling leg, which carries
more weight, was not read. **Rulings touched.** Row 4.1 (§1.-1173), R370 (§1.-1059), row DW2 / R454 (§1.-1190).

### D17. Scoreboard instrument: R0 scored on its Q200 level (comment 215)

**What the instrument does** [stated]. `auspac/probes/class_table_probe.m:247-256` (the ph_un rule) scores R0 at its Q200 level when the
certificate's peak is late; MCE and HY are scored on peaks. Consequences on this record (IHEL1's `auspac/probes/class_table_report.txt`,
2026-12-01): the pinned `D3_OPEN | R0 | eps_wdr | gdp_pct` (`auspac/aux/three_regime_pin.txt:69`) is an artefact of the rule (R0 scored
-0.0238 @Q200, its own peak +0.0390 @Q4, the same sign as MCE +0.0436 @Q4 and HY +0.0386 @Q4; the pin's D3_VAL rows, +0.0438 / +0.0402,
are from an earlier record); a real disagreement is hidden (R0 eps_tot_perm policy rate scored -0.0012 @Q200, pinned +0.0014, own
extremum -0.1689 @Q18, against MCE -0.0914 and HY -0.1638, both pinned D3_OPEN); the R0 eps_tot_perm GDP cell is +0.4619 (Q200 level)
against its own +0.5135 @Q90. **Recommendation.** Score R0 on its own argmax, keep the Q200 level as a separate long-run read, re-pin D3 at
the phase close. No model change.

### D18. Scoreboard instrument: unemployment counted twice (comment 185)

`auspac/parity/class_bands.txt` bands both `unemployment_rate_pp` and `unemployment_gap_pp` for eps_i and eps_g; neither shock moves
`AU_UBAR`, so D2 counts one object twice [stated]. **Recommendation.** Score one row of each pair (or keep the gap row sign-only).

### D19. Monetary class bands from a superseded digitisation (comment 274)

**What the artefact does** [stated]. The scored generic rows, eps_i CPI y/y -0.157..-0.054 and consumption -0.30..-0.12
(`class_bands.txt:85, :78`), come from the 2026-09-02 reads (ECB-(RE)BASE CPI -0.15 / -0.13 / about -0.10); the 2026-09-29 overlay of the
same figures reads -0.10 / -0.17 / -0.17 / -0.18 / -0.22 and consumption down to -0.36 (`SUMMARY_peaks.md`). The per-regime `#REGIME` rows
are parsed but never scored by D2 (`check_three_regime.py:404, 411`). Cells: R0 -0.196, MCE -0.250, HY -0.210, all outside the generic CPI
row. A -0.22 generic edge would bring R0 and HY inside; a per-regime rebuild would bring only HY inside. **Recommendation.** Decide first
which band object D2 scores (generic or per-regime), then rebuild from one digitisation and re-pin D2. This is an artefact repair, not a
reason to change any coefficient.

### D20. The provenance table's classifier (comment 10)

`research/model_build/programmes/deployment_blockers_workflow_2026-10-07/tools/make_provenance_table.py` labels any value changed since
the October object ESTIMATED-AU (line 71; 33 of 95 such labels), its tag regex (line 34) misses parenthetical and non-leading tags, and it
reads neither the joint's `// CALIBRATED` comments nor `auspac/aux/provenance_pin.txt` [stated]. So `au_ecm_pac_binv` prints ESTIMATED-AU
and `au_pq_ygap_sr` UNCLASSIFIED. **Recommendation.** Fix the classifier as the verifier lists (vintage-diff a flag, not a class; read the
inline tags and the pin; add RESTRICTION and DERIVED-FROM-ESTIMATE), then regenerate. Never run it without `--check` (it rewrites the pin).

### D21. Two hidden unit bridges (comment 307)

`AU_IH_HAT` (log) reads percent rate gaps at `au_ih_hat_i` = (4/100) x b_uc x (1 - rho) (`:2891`); the price host reads
`au_pq_uck_sr*diff(AU_RKB_GAP)` with `au_pq_uck_sr` = gamma/100 (`:2951`) [stated]. Behaviour-neutral. **Recommendation.** Refactor to
visible bridges at the next landing that re-mints (dwelling.m and prices.m together); low priority.

### D22. `run_dev.sh` runs the null silently on a failed `DEV_SET` (found by this workflow)

`auspac/run_dev.sh:37` pipes the `DEV_SET` block through `| tee -a $OUT || return 1` with no `pipestatus` check, so a failed assertion
does not stop the run; a misspelled parameter reports 0 cells moved [stated; runs RVCG1R and RVCG2R did exactly this and became the MCE
nulls]. The `DEV_PATCH` branch (`:48`) checks `${pipestatus[1]}`. **Recommendation.** The same one-line check after the `DEV_SET` block.
Every run in this memo shows its `DEV_SET <name>: old -> new` line, so none is affected.

---

## 3. Sensitivity table for the paper (current build 547db798bba7), as measured

All Tier D, R0 unless marked, T = 200, no re-mint, no forward walls. Sources: `evidence/SENSITIVITY.md` (runs RFS1 to RFS8),
`evidence/CANDIDATES.md` (RVC runs) [stated].

### 3.1 Monetary policy shock (eps_i, +100 bp one-quarter innovation), R0 extrema

| variant | GDP | consumption | business inv. | CPI y/y | unemployment | RER | source |
|---|---|---|---|---|---|---|---|
| record | -0.324 @Q10 | -0.268 @Q13 | -1.345 @Q15 | -0.196 @Q11 | +0.116 @Q10 | -0.866 @Q6 | RFS1 |
| price-demand slope x0.5 (0.0772) | -0.336 | -0.304 | -1.383 | -0.111 | +0.118 | -0.871 | RFS1 |
| price-demand slope 0.09 undivided | -0.333 | -0.298 | -1.376 | -0.126 | +0.118 | -0.870 | RFS1 |
| price-demand slope x2 (0.3087) | -0.302 | -0.215 | -1.277 | -0.351 | +0.110 | -0.862 | RFS1 |
| smoothing 0.9435 | -0.367 | -0.317 | -1.627 | -0.220 | +0.127 | -0.948 | RFS2 |
| smoothing 0.9600 | -0.414 | -0.371 | -1.925 | -0.243 | +0.137 | -1.021 | RFS8 |
| smoothing 0.9615 | -0.419 | -0.377 | -1.959 | -0.245 | +0.138 | -1.029 | RFS2 |
| smoothing 0.9600 as estimated | -0.405 | -0.357 | -1.847 | -0.240 | +0.136 | -1.015 | RFS8 |
| VA price speed 0.025 (not clean, D12) | -0.322 | -0.262 | -1.337 | -0.219 | +0.115 | -0.866 | RFS2 |
| stock-gap loading 0.36 (data point) | -0.301 | -0.260 | -1.039 | -0.187 | +0.110 | -0.867 | RFS3 |
| stock-gap loading 0.71 | -0.321 | -0.267 | -1.313 | -0.195 | +0.115 | -0.866 | RFS3 |
| stock-gap loading 0.83 | -0.328 | -0.270 | -1.407 | -0.198 | +0.117 | -0.866 | RFS3 |
| household stock propensities x2 | -0.357 | -0.357 | -1.358 | -0.214 | +0.127 | -0.866 | RFS2 |
| demand accelerator halved | -0.319 | -0.266 | -1.323 | -0.194 | +0.114 | -0.867 | RFS2 |
| real dilution of household stocks (105) | -0.325 | -0.272 | -1.346 | -0.197 | +0.116 | -0.866 | RVC105R |
| no capital deepening in price target (47) | -0.323 | -0.267 | -1.343 | -0.200 | +0.116 | -0.866 | RVC47R |
| MCE, record / no capital deepening (47) | -- | -0.253 / -0.224 | -- | -- | -- | -- | RVC47M |

Reading [stated]. The price-demand slope moves CPI and little else; smoothing scales every leg through the rate path; the stock-gap
loading is flat across the walls' window 0.71 to 0.83 (0 cells move panel-wide); the accelerator does not matter for this shock (on
eps_c it halves business investment's impact lobe). The two business-investment walls that exclude 0.36 (W2, W3e) are invisible here.

### 3.2 Permanent commodity price (eps_tot_perm, +10 %), R0: what carries GDP

GDP %, record and one-at-a-time contributions (record minus variant), from the path dumps (RFS1, RFS3, RFS4, RFS6, RFS7) [stated]:

| GDP % | Q8 | Q20 | Q40 | Q80 |
|---|---|---|---|---|
| record | -0.230 | -0.043 | +0.257 | +0.508 |
| mining investment's response | +0.117 | +0.243 | +0.470 | +0.624 |
| equilibrium exchange rate, slow commodity part | -0.073 | -0.161 | -0.234 | -0.287 |
| equilibrium exchange rate, immediate commodity part | -0.311 | -0.250 | -0.268 | -0.255 |
| equilibrium exchange rate, both parts | -0.384 | -0.411 | -0.504 | -0.547 |
| remainder (not a channel) | +0.037 | +0.125 | +0.291 | +0.431 |

Without mining investment's response GDP is -0.359 at its Q10 trough and -0.116 at Q80; exports -0.79 at Q80; business investment +0.63
at its extremum against +2.42 (RFS4) [stated]. The immediate part sets the impact appreciation (RER -2.25 at Q1 in the record, -0.10
without it); with both parts off the RER reaches -0.58 by Q80 against -3.97 and R0 does not return to internal balance (unemployment
-0.157 at Q80 and falling), so the exchange-rate rows are contribution reads, not alternative equilibria [stated / inferred]. The two
parts add up within 0.005. Contributions are one at a time; interactions were not measured.

CPI on the same arm, with and without the fuel price's tie to the commodity index (RFS5) [stated]:

| CPI pp | Q1 q/q | Q4 y/y | Q8 y/y | Q12 y/y | Q20 y/y |
|---|---|---|---|---|---|
| record | +0.142 | +0.110 | -0.177 | -0.206 | -0.101 |
| fuel untied | -0.070 | -0.150 | -0.182 | -0.210 | -0.100 |

Other switches on this arm: no capital deepening (47) consumption +1.015 to +0.769, GDP +0.514 to +0.447; fuel untied consumption to
+1.224 (R0), +1.140 (MCE); real household dilution (105) consumption +1.015 to +0.988 [stated].

### 3.3 Other arms

| switch | shock, regime | cell: record to variant | source |
|---|---|---|---|
| public hiring off in market potential (255) | eps_g, R0 | CPI y/y +0.521 to +0.411; policy rate +0.427 to +0.320; unemployment -0.427 to -0.367; consumption -0.677 to -0.563 | RVC255R |
| price-demand slope 0.09 undivided (26) | eps_g, R0 | CPI y/y +0.521 to +0.320 | RFS1 |
| premium persistence 0.389 (85) | eps_s, R0 / MCE | RER peak -12.28 to -11.57 / -12.20 to -11.49; GDP -1.323 to -1.193 / -1.209 | RVC85R/M |
| theta_feer 0.6748 (145) | eps_wdr, R0 | RER -0.573 to -0.645; NFA/GDP at Q200 +1.41 to +0.25 | RVC145R |
| MCE consumption GN term without the labour subtraction (30) | eps_eff_bar / eps_pop_bar / eps_ustar, MCE | consumption +0.135 / +0.135 / +0.140 at Q3 | RVC30M |

### 3.4 Not measured on this build, and needed before the paper quotes them

MCE and HY cells for every R0-only row above; the speeds with re-mint (D12); the long-run arms for the RFS runs (`DEV_SKIP_LR=1`); the
forward walls for every candidate; the three-regime long-run table (the paper's is UFF1, 662c5b76bc38).

---

## 4. Confirmed design choices the review questions

"New?" says whether the review adds an argument or test the ruling did not have.

| comment | choice | ruling | new? |
|---|---|---|---|
| 26 | price-demand slope divided by the market share | §1.-673, disclosure 3 | **yes**: FR-BDF's regressor is the aggregate gap (D1) |
| 108 | household stock propensities 0.0095 | R458, R460, disclosure 87 | **yes**: denominator factor 1.292 (D9) |
| 191 | linearised mining capital law, history-mean constant | R495, R349 | yes, measured small (about 1 of the 14-point standing gap is launch-set); folded into 242's test |
| 284 | house-price speed fitted with trends the projection drops | R467, row PHT | yes: the verifier finds the reviewer's test bites; a Tier D read is owed with a ruling question |
| 214 | NFA linearised, fixed return on the deviation | R110, R111 | yes, the return leg; Tier D only if NFA rows after rate shocks are quoted |
| 300 | NFA gap and household stocks both in the consumption target | disclosure 93(b), R489 | an overlap argument, no test; one read of the term's share is cheap |
| 158 | world-demand capacity leg moves on history, not on shocks | row N4.2, R80 | an asymmetry argument; one-equation read owed |
| 97 | dwelling speed 0.15 from the with-trend profile | R466, disclosure 90(iv) | sharper wording only |
| 140 | VA price speed imposed at 0.05 | R425 | no; the read is now measured (D12) |
| 42, 204, 134 | deflator and public-investment speeds fitted with trends | R465, R466 | the simulation ask (42) is new; Tier D owed |
| 19 | smoothing 0.92 | R384, row 5.1 | no; sensitivity now measured (D10) |
| 57 | MCE hours host with no growth-neutrality term | disclosure 100(b), §1.-1223 to -1225 | gives the size only |
| 68, 100, 16, 53, 224 | belief companions follow other laws than the live ones (hours, policy rule, market gap, business investment, exchange rate) | insulated belief VAR (closed list), R335, R448/R452/R454, disclosure 8 | no new test; paper claims to narrow |
| 64 | user-cost companion matches part of the live law | R435, R436 | one stale literal (0.0442 against 0.0462) to re-derive at the next re-mint |
| 6 | MCE forecasts target legs the backward hosts do not | closed: hand-rolled m=1 MCE recursion | no |
| 43 | forward regimes certified for existence, not determinacy | §1.-86, R6 | no; an optional W1 test on a shocked path |
| 127 | government interest with no private counterparty | R443, disclosures 74, 78 | no; optional re-read of row GI |
| 143 | exchange-rate persistence 0.775 ported | R273, R409, R478 | no; the free estimate 0.939 should be stated |
| 66 | mining short-run legs below the adoption threshold | review row 1.5, R434, disclosure 68 | no |
| 302, 208 | mining utilisation reads only the US gap; farm stock run-down | feature-reference port; row CO7, R436 | no |
| 195, 137, 168, 176, 106, 4 | adoption rule applied unevenly (hours, wages, cash-flow legs, consumption speed, dwelling calibrations) | R379, R276, CF0, R457, R223, R444, R445, R89 as amended | no: the policy statement must list the five routes actually used (comment 4) |
| 183, 268, 310 | anchor in energy and food legs; government-deflator productivity offset; full GST pass-through | disclosure 26, R402/R403; R461; row GST | 268 adds a fiscal quantification only |
| 253 | export short-run legs zeroed | row XT rule, R434 | no |
| 27, 200 | balanced growth at the reference drift; capital-scaling benchmark | MC15 rule; R430, R496 | no |
| 17, 171, 251 | D3 ratchet; biphasic band rule | clause 3', R50 and others; R483 | no (lobe-to-lobe scoring is optional) |
| 197, 164 | gap-form terms zero on history; series carried flat past their data | R458/R460; R293 | no |

---

## 5. Runs owed that this workflow did not do

### 5.1 The full battery on the published build (comments 1, 7, 28, 117, 93, 192)

The paper's long-run table is UFF1 (662c5b76bc38; `auspac/probes/lr_neutrality_report.txt`), its balanced-growth figures are
2026-11-27, and its sensitivity exhibit is UFF1, R0 only. On 547db only the R0 long-run read exists, labelled not scoreable (358 PASS /
15 FAIL / 30 CONVERGING, `IHEL1_lr_R0_report.txt`); the forward walls W1, W2, W3e did pass on 547db (`pf_gates_auspac_report.txt`,
2026-12-01 20:46) [stated]. Owed, after the rulings and the batch they produce (the phase close): a new baseline pass at T = 800, then the
pilot, `run_unconditional.sh` and Check RC PASS, then `zsh auspac/run_step_fast.sh <unused TAG>`; read every D-row and the PF gates
report line by line. Regenerate in the same pass: `bgp_coherence_probe` (117), the calibrated-leg exhibit with the active legs plus
`au_taylor_rho` and the corrected "capital-gain smoother" label (93), the comparator, then the paper's tables from those runs only.

### 5.2 Probes to re-run on 547db

- `pf_terminal_window_probe.m`: the **forward horizon check** (comment 9) on the permanent commodity-trend arm and the population and
  efficiency arms, MCE and HY, max |diff| over Q1-160 and at Q200, then decide whether long-run rows are scored inside the window.
- `auspac/probes/mce_wedge_probe.m` (comment 11; disclosure 9's wedge sentence predates row MC7).
- `pf_gn_wedge_probe.m`, re-pointed at the consumption host (comment 30, D5).
- `run_b1b_partner_probe.m` (comment 62: the belief partner's share of the monetary responses).
- The four A3F4 strips of the non-mining capital shortfall (comment 213).
- W3e's Aitken limit N2 against the R492 floor for the market price and mining hosts (comment 151).

### 5.3 Reads at Tier D not yet run (each against its null)

- D1's read (`AU_Y_GAP` beside `AU_YHAT_NM_DEM/0.583` on eps_i and eps_g) and the MCE/HY cells at 0.09.
- D5's consistent form (MCE labour leg without the reference), with `DEV_MCE=1`.
- D9: 0.0079 with all 18 LR arms and MCE; D11: the pre-2020 import fit.
- 252 (potential in the income anchor on the commodity arm), 293 (two reads of the income-forecast correction), 107 (two reads after the
  posted-rate re-fit), 173 (accelerator at 0; 0.3881 done), 198 (dwelling accelerator), 172 (two user-cost variants with `DEV_MCE=1`),
  42 (deflator speeds), 201 (public-spending persistence bracket), 223 (transfer channel on the commodity arm), 242 (exact mining capital
  law), 158 (world-demand capacity leg), 284 (house-price speed), 330 (hours and heads paths at Q1 to Q8), 121 (MCE unemployment
  accounting split and counterfactual), 14 (the closure read and MCE cells), 15 (NFA decomposition on the commodity arm), 72 and 169
  (MCE and eps_g path decompositions), 314 (mining investment on eps_i in all three regimes), 94 (no-shock launch gap of the VA target),
  300 (share of the NFA term), 116's dwelling leg, 16 (bound on the companion law), 53 (one strip).
- Optional: 134, 135, 137, 3 (MCE with and without the 'ref' calibration pair), 43 (W1 on a shocked path), 127 (row GI re-read).

### 5.4 Screen runs (re-mint or forward walls needed)

- The speeds at their native fits with re-mint and a re-derived `au_pq_rer`, three regimes (99, 140; D12).
- D3 (105) and D4 (145, with `au_feer_qm` re-calibrated): the forward walls.
- D9 like-for-like W3e evidence; comment 174's wall-window variants (`au_binv_k`, `au_pcib_rho`, the propensities).
- 97 (dwelling speed 0.07 without trend); 64 (re-derive the belief literal 0.0462 at the next re-mint).

### 5.5 Clone rows (new references in `auspac_baseline.m`)

- D2's history rebuild of the equilibrium exchange rate and re-estimate of `au_sp_rho` (one pilot, one light battery).
- D6's market-sector capital deepening; D7's slack-dependent public-hiring term.

### 5.6 Empirical checks not done

From `evidence/EMPIRICAL.md` "Not done" [stated]: **181 (high)**, the prices block's PAC NLS on annual-only and pre-M6 deflator data (the
verifier's indicator read already shows the VA price lag is not identified apart from the indicator: AR(1) of quarterly VA inflation runs
from -0.14 to +0.91 across indicators that meet the same annual totals); 119 and 124 (the business-investment (EC, L1) grid and a
native-aggregate fit, with the q-gap arm); 126 (the user-cost OLS with the Fisher term tied); 58 and 221(b) (the mining speed profile
with the grid extended to 0.0005); 107 (posted-rate law re-fit); 29 (chain-volume non-additivity on the raw ABS 5206 table); 75
(belief-law RMSE and coefficient-equality tests); 110 (consumption speed with and without the realised trading gain); 141 and 45
(one-sided HP and real-time gaps); 211, 239, 193 (data and provenance reads); 115 (optional bootstrap). Done here: 175, 206/254, 111/85,
264, 70, 221(a) (E1 to E6).

### 5.7 Comments not read by this workflow

126 comments were not read: 89 presentation, and 37 marked Substance or Evidence that the triage put in the paper or forecasting pass
(2, 22, 31, 33, 35, 39, 50, 89, 102, 118, 149, 152, 154, 178, 186, 199, 218, 225, 227, 233, 243, 271, 275, 282, 291, 304, 320, 322, 323,
343, 351, 352, 353, 355, 356, 357, 358) [stated, `evidence/comment_index.json`]. Four of these touch the model and should be verified
before the paper pass: 233 (the cost-push response and the dwelling real-rate channel), 271 (the slack re-expression matches one partial
derivative of the reference), 304 (resource-export pass-through and measurement simultaneity) and 320 (the spending term is real, not
nominal). Three are Major: 5 and 52 (presentation) and 357 (a citation).

### 5.8 Record corrections owed (outside this workflow's write scope)

`auspac/run_dev.sh:37` (D22); `mining.mod:298` and the mining block report (drift text belongs to the superseded nominal series; E6:
t 0.59); the `financial.m` report label (256); the `wages.m` print (184); disclosure 13 (46), disclosure 98(e),(g) and its register line
(83), disclosure 1 (246: the "lower bound" basis is stale; on 547db R0 / MCE / HY unemployment are +0.1156 / +0.1950 / +0.1228), disclosure
33 (54), disclosure 60's native numbers and its -2.48 (264, 296), disclosure 9's wedge sentence (11); an assert in `apply_review_rows.m`
that the belief rows behind the `AU_PV_FRB` literals are those they were minted on (104); the R69 assert extended to `au_g_g` (202).

---

## 6. All comments read (232)

Verdicts: **DEFECT** = model, instrument or generator defect; **RULED** = design choice with a ruling; **TEST** = a model test is
needed; **EMP** = an empirical check is needed; **PAPER** = paper-only; **MISREAD** = the reviewer misread. Importance is for the model.
For paper-only rows the action column gives the one-line fact for the later paper pass. "Dn" refers to section 2.

### Households, consumption, dwellings

| n | verdict | imp | action, or fact for the paper |
|---|---|---|---|
| 38 | PAPER | low | `AU_HH_COR` is total consumption including rent (build_dbase.m:134); trend rent is carved out where needed; "excluding rent" is wrong |
| 203 | DEFECT | low | D13: core CPI carries 0.123 of rent through the deflator; disclose |
| 321 | PAPER | low | the dwelling surplus includes imputed rent; the offset is the total-consumption spending term at 1.083 |
| 105 | DEFECT | medium | D3: real-revalued stocks diluted at nominal growth; correct through the screen |
| 108 | RULED | medium | D9: 0.0095 gives 0.12 on log net worth, not 0.1; restate or move to 0.0079 |
| 252 | TEST | medium | R0 decomposition of potential in the income anchor (41 % transitional weight, half-life 13.5 q) owed |
| 270 | TEST | medium | doubling: consumption -33 % on eps_i (RFS2); MCE and like-for-like reads owed (D9) |
| 300 | RULED | low | disclosure 93(b); one read of the NFA term's share; disclose the overlap |
| 293 | TEST | medium | two Tier D reads; R0 takes up 8 % of a permanent income change after a year |
| 210 | PAPER | low | the backward income forecast is outside the belief VAR by design (R435) |
| 30 | DEFECT | medium | D5: on the MCE no-shock path the host's growth terms supply 0.82 of the target's growth g; test the consistent labour leg |
| 97 | RULED | low | R466: the likelihood ratio rejects 0.05 inside the trend specification |
| 107 | EMP | medium | posted mortgage rate law (rho 0.79, ported) re-fit owed; mortgage pass-through 22 % by Q4; the Introduction's "rapid pass-through" is not this model |
| 197 | RULED | low | gap-form terms are calibrated and not validated by the historical fit |
| 110 | EMP | low | trading-gain term reads its reference in simulation; speed profile with and without it owed |
| 340 | PAPER | low | potential cancels from the income target only after the slow average settles |

### Business investment

| n | verdict | imp | action, or fact for the paper |
|---|---|---|---|
| 53 | RULED | low | the expectation's input is aligned with the live gap, its law is the belief IS law; one R0 strip, narrow the claim |
| 119 | EMP | medium | (EC, L1) grid with L1 free on the current block owed (R240, R250, R254 stand) |
| 124 | EMP | medium | on history the target is the flow target; add a q-gap arm to 119's grid |
| 126 | EMP | medium | one OLS of the user cost on the joint's own blend with the Fisher term tied owed |
| 172 | TEST | medium | two user-cost variants with `DEV_MCE=1` owed |
| 173 | TEST | medium | halved: eps_i within 2 %, eps_c impact lobe halves (RFS2); 0 and simultaneity disclosure owed |
| 198 | TEST | low | dwelling accelerator 0.2179 Tier D read owed (R261) |
| 235 | PAPER | low | the four long-run gains are one ported specification |
| 331 | PAPER | low | consistent: sigma on K/Y in the companion, sigma/(1-alpha) on K/L in the q gap |
| 188 | PAPER | low | `AU_RP_K` is 100 x the log relative price of capital goods less a launch constant; equation correct |
| 67 | TEST | medium | 0.71 / 0.83 within 5 %, 0.36 business investment +23 % (RFS3); state the decomposition and the two walls |
| 64 | RULED | low | gain on the ten-year yield alone is 0.75; re-derive the 0.0462 literal at the next re-mint |
| 272 | PAPER | low | the relative price of capital goods enters the user cost separately |
| 335 | PAPER | low | the dwelling stock gap is measured against trend labour growing at 0.5537 % a quarter |
| 159 | PAPER | low | the evidence is the frozen reference's July 2026 runs |
| 234 | PAPER | low | frozen-reference ECM; the paper omits its second lag |
| 161 | PAPER | low | the scored series includes farm investment |

### Mining, commodities, farm

| n | verdict | imp | action, or fact for the paper |
|---|---|---|---|
| 58 | EMP | medium | profile LR at 0.03 and at the NLS point with the grid to 0.0005 owed; say "not identified below 0.05" |
| 66 | RULED | low | conditional NLS legs shipped with t 0.90 / 1.49 / 0.75: an exception (disclosure 68) |
| 98 | TEST | high | D8: fuel tie is the whole positive CPI impact; disclose; design question open |
| 103 | PAPER | low | the wage spill-over subtracts trend growth once (`AU_DLN_KM` is de-drifted) |
| 109 | PAPER | low | the arm fires the trend and the observed level together |
| 114 | PAPER | low | the gap between target and shipments is the mining buffer, booked in inventories |
| 179 | PAPER | low | mining VA price long-run elasticity 1.2882 imposed (row CO5) |
| 191 | RULED | low | about 1 of the 14 standing points is launch-set; covered by 242 |
| 242 | TEST | medium | history uses the exact capital law, projection the linear one; Tier D edit owed |
| 194 | PAPER | low | the live target reads the A$ price; fix the generated synopsis's source text |
| 208 | RULED | low | two deductions from the farm stock, as described (row CO7) |
| 221 | EMP | medium | (a) done: real drift t 0.59 (E6), correct the stale text; (b) mining profile on a smoothed trend owed |
| 277 | PAPER | low | 1.9898 x 0.5 = 0.9949 is the reference's theta_ibm; China loading 1.0014 |
| 302 | RULED | low | mining utilisation reads the US gap only; a limitation to state |
| 303 | PAPER | low | mining output reaches GDP through the residual identity and the buffer |
| 265 | PAPER | low | a lagged chain and an immediate domestic-use channel exist |
| 295 | PAPER | low | R0 mining reads the full target through the stock-gap and short-run legs; "ignore" overstates |
| 314 | TEST | low | policy reaches mining only through the exchange rate; read `AU_IB_M` on eps_i in all regimes |

### Labour, supply, sector accounts

| n | verdict | imp | action, or fact for the paper |
|---|---|---|---|
| 47 | TEST | high | D6: deepening term carries a quarter of the commodity arm's consumption; structural variant |
| 57 | RULED | medium | MCE hours host has no growth-neutrality term (disclosure 100(b)); state the size |
| 68 | RULED | medium | live hours hat is the current gap over 0.583; companion is partial adjustment on the unemployment gap |
| 101 | DEFECT | low | D14: supply scale factor omits the NAIRU margin |
| 60 | PAPER | low | gamma = Y/K at the base quarter plus efficiency as the CES residual make K equal effective labour there |
| 91 | PAPER | low | `AU_UBAR` is held at launch on the projection; reported NAIRU is read by nothing |
| 165 | PAPER | low | the unemployment gap is exact (`:3488`) |
| 219 | PAPER | low | the NAIRU is the HP trend; describe the degeneracy as the outcome of what was tried |
| 255 | TEST | high | D7: row GM carries a fifth of eps_g CPI and a quarter of its rate peak; slack-dependent form |
| 135 | PAPER | low | the smoother is zero on history; the grid used the uncentred smoother |
| 312 | PAPER | low | non-market sector is industries O + P + Q, private providers included |
| 317 | PAPER | low | relative hours enter the target at t-2 and the actual at t-1 |
| 330 | TEST | medium | heads and hours paths at Q1 to Q8 on eps_i, eps_c, eps_g owed; disclosure 2 may need correcting |
| 121 | TEST | medium | MCE unemployment peak: accounting split and counterfactual owed |
| 195 | RULED | low | a significant estimate is necessary, not sufficient, for adoption |
| 150 | PAPER | low | world demand reaches potential only indirectly (capital, heads) |
| 158 | RULED | medium | capacity leg smooths actual world demand on history, held on shocks; one-equation read owed |
| 63 | PAPER | low | the reference term is the no-shock path, a quarter earlier |
| 269 | PAPER | low | household potential income has no government term |
| 333 | PAPER | low | statistical discrepancy is history only, zero on the projection |
| 29 | EMP | medium | market VA is a residual that absorbs chain-volume non-additivity; size it on the raw table |
| 120 | PAPER | low | sector nominal VA matches ABS financial-year totals; quarters Denton-interpolated, last four extrapolated |

### Prices and wages

| n | verdict | imp | action, or fact for the paper |
|---|---|---|---|
| 26 | RULED | high | D1: FR-BDF's regressor is the aggregate gap; slope moves the CPI trough -0.111 to -0.351 |
| 14 | TEST | high | slope read done (D1); closure read and MCE cells owed before the attribution sentence |
| 140 | RULED | medium | D12: native speed read changes eps_i CPI -12 %, not clean; screen owed |
| 181 | EMP | high | VA price lag not identified apart from the quarterly indicator; block NLS on annual data owed |
| 42 | TEST | medium | deflator speeds fitted with trends the projection drops; Tier D and unit-root statistics owed |
| 204 | RULED | low | the launch add-factor holds the launch relative price; covered by 42 |
| 306 | PAPER | low | quote the with-trend fit (0.05 to 0.08, t 1.5 to 1.8), calibrated at 0.07 |
| 70 | EMP | medium | done (E5): electricity and gas are seasonal, headline and food not; `au_pc_en` moves 2 %; disclose |
| 94 | TEST | medium | the launch gap of the VA target is not offset; a forecast-property read owed |
| 183 | RULED | low | target reproduction needs the perceived anchor equal to the target |
| 264 | EMP | low | done (E4): mixed, lag 4 at the border; replace disclosure 60's -2.48; R423 stands |
| 268 | RULED | low | add the fiscal size of the productivity offset (R461) |
| 310 | RULED | low | GST pass-through imposed at one; the free point is 0.76 |
| 20 | PAPER | low | wage equation reads the official target at 0.72; the anchor keeps 30 % of a constant CPI gap |
| 244 | PAPER | low | the dwelling deflator's wage loading is zero (R420) |
| 245 | PAPER | low | the dropped Phillips-row leg is -0.0002; drop the data reason |
| 129 | PAPER | low | the target is the markup over trend unit labour cost net of lagged capital deepening |
| 156 | PAPER | low | the price host reads the composite user cost |
| 196 | PAPER | low | the margin is a separate object from the pass-through figures |
| 236 | PAPER | low | state the Denton-Cholette method |
| 345 | PAPER | low | energy-import identity imposed at one; free slope 1.014 |
| 112 | PAPER | low | the host carries own-price momentum 0.5847 |
| 262 | PAPER | low | `AU_RW_L` is target less price; the labour leg is zero |
| 90 | PAPER | low | the launch add-factor is constant for the whole projection |

### Trade, exchange rate, external accounts

| n | verdict | imp | action, or fact for the paper |
|---|---|---|---|
| 15 | TEST | medium | the commodity terms of the trade balance cancel; R0 decomposition of the NFA response owed; ruling owed (§1.-1205) |
| 61 | PAPER | low | FEER loads the mining-output trend at +0.186 net; investment-built capacity is not in it |
| 77 | PAPER | low | income accrues on the stock deviation at a fixed 0.675 % a quarter |
| 84 | PAPER | low | a higher expected real spread appreciates |
| 85 | DEFECT | high | D2: rebuild the history equilibrium with the two-part law |
| 111 | EMP | medium | done (E3): the unit interest loading is rejected on history (t -2.1); disclose beside `au_sp_rho` |
| 143 | RULED | medium | 0.775 ported and held; state the free estimate 0.939 |
| 145 | DEFECT | medium | D4: theta derived from the reference's elasticities; live value 0.6748 |
| 180 | EMP | low | trend equals price on history; only with 85's rebuild |
| 205 | PAPER | low | NFA reaches only consumption; give sizes |
| 214 | RULED | low | fixed return on the deviation; Tier D only if quoted |
| 224 | RULED | low | the belief partner is the AR(1) part only; one clause |
| 258 | PAPER | low | 0.775 x 10 + 0.46 x 10 = 12.35 at Q2 before feedback |
| 279 | PAPER | low | cointegration at 5 % on the residual test only; benchmarks on a different regressor |
| 37 | PAPER | low | the two Q200 NFA figures come from two builds |
| 46 | PAPER | medium | "inside tolerance by Q400" is false of the record; state CONVERGING and correct disclosure 13 |
| 83 | PAPER | medium | the "250 years" values are from a T = 200 report; correct paper, disclosure 98 and register line |
| 175 | EMP | medium | done (E1): cointegrated at 5 % with pandemic levels excluded (-4.46), borderline with them; disclose |
| 206 | EMP | medium | D11 |
| 254 | EMP | medium | D11: the pandemic quarters do not decide the coefficients |
| 253 | RULED | low | give 0.022 and 0.10 and state the rule |
| 301 | PAPER | low | resource exports follow mining output; explain and disclose the band miss |
| 348 | PAPER | low | export weights are share times import content |
| 95 | PAPER | low | `AU_G_IAD` is a fraction a quarter; units right |
| 48 | PAPER | low | world demand grows at the balanced rate on the projection, not its history drift |
| 72 | TEST | low | one MCE read of eps_pQ_nm and eps_tp owed |
| 189 | PAPER | low | the trial closure is not in the model of record; state its four facts |

### Fiscal and monetary

| n | verdict | imp | action, or fact for the paper |
|---|---|---|---|
| 19 | RULED | medium | D10: publish the smoothing table |
| 100 | RULED | medium | a side-by-side table of the perceived and live rules |
| 104 | PAPER | low | name the generator, discount, companion and controls; add the guard (5.8) |
| 127 | RULED | medium | replace the "slow rate" argument with row GI's measurement |
| 134 | RULED | low | the speed is conditional on the trend; no-trend 0.072 |
| 141 | EMP | low | one-sided HP robustness in the block frame owed |
| 201 | TEST | medium | public spending EC 0.05 rejected (t -3.81); persistence bracket owed |
| 202 | PAPER | low | the three rates are one (R69) |
| 216 | PAPER | low | print the gap with pi_ss and the target deviation |
| 222 | PAPER | low | 0.9600 and 0.9615 are two fits; measured within 2 % of each other (RFS8) |
| 41 | DEFECT | low | D15 |
| 32 | PAPER | low | the nominal accounts use `AU_EN_*`; the anchor-net series are reporting only |
| 54 | PAPER | low | R0 present values read the realised rule gap with belief-minted loadings; fix disclosure 33 |
| 76 | PAPER | low | cite convergence and walls, not timing, as stability evidence |
| 92 | PAPER | low | give the dated formula and kappa 0.97 |
| 256 | PAPER | low | the ten-year loading is 1 - persistence; fix the report label |
| 316 | PAPER | low | one object up to a launch constant; on history about 11 pp cumulated residual |
| 349 | PAPER | low | no direct cyclical leg; G follows potential |
| 315 | PAPER | low | show the sector-balance equation |
| 169 | TEST | low | eps_g path decomposition of the rate overshoot owed |
| 211 | EMP | low | nominal GDP is not benchmarked to the ABS aggregate; disclose the size |
| 240 | PAPER | low | the fuel price is in real US$ |
| 284 | RULED | medium | rejection is conditional on the kink; ruling question with a Tier D read |
| 239 | EMP | low | report the splice comparison |

### Expectations and regimes

| n | verdict | imp | action, or fact for the paper |
|---|---|---|---|
| 3 | PAPER | medium | MCE uses the 'ref' calibration pair; list what MCE retains; call the spread sensitivity |
| 6 | RULED | medium | table the EC-target legs against the forecast components per host and regime |
| 9 | TEST | high | the forward horizon check owed (5.2) |
| 11 | TEST | medium | re-run the MCE wedge probe; on-path diagnostics only |
| 16 | RULED | medium | slot table: minting law against actual lagged input |
| 25 | PAPER | low | loadings are Dynare's native PAC; the displayed resolvent is the reference's |
| 36 | PAPER | low | state lag and discount conventions; MCE uses the no-lag recursion |
| 73 | PAPER | low | the MCE recursion differences the full target |
| 75 | EMP | medium | belief-law fit tests on current inputs owed |
| 115 | EMP | low | t-statistics condition on the companion; optional bootstrap |
| 116 | DEFECT | medium | D16: measured immaterial (at most 0.005) |
| 144 | PAPER | low | the GN correction also feeds adjustment where the trend component responds |
| 157 | PAPER | low | GN = 1 - sum of lags - PV weight in R0; drop b0 |
| 177 | PAPER | low | the one-lead recursion is MCE only |
| 289 | PAPER | low | own-loadings are negative for these companions |
| 332 | PAPER | low | the equation is the solved decision rule, not the first-order condition |
| 62 | TEST | medium | partner probe re-run owed |
| 170 | PAPER | low | three live inputs enter the shadow laws |
| 250 | PAPER | low | deviations remove levels, not the dependence on baseline composition |
| 44 | PAPER | low | label the archived table's vintage or drop it |
| 326 | PAPER | low | archived kappa form only |
| 79 | PAPER | low | archived reference only |
| 43 | RULED | medium | keep the disclaimer; optional W1 on a shocked path |
| 65 | PAPER | low | list what the 'rebase' carry does |
| 248 | PAPER | low | "keeps the belief architecture", with the listed differences |

### Certification, comparisons, sensitivity

| n | verdict | imp | action, or fact for the paper |
|---|---|---|---|
| 1 | TEST | high | full battery on 547db (5.1) |
| 7 | TEST | high | same, plus BGP and sensitivity reports |
| 8 | PAPER | medium | R0 diagnostics are tolerance evidence on the tested paths |
| 24 | PAPER | low | print the per-arm requirement table |
| 27 | RULED | medium | growth neutrality holds at the reference drift via the expectation constants |
| 28 | PAPER | medium | give build and regime for each figure |
| 117 | TEST | low | `bgp_coherence_probe` re-run on 547db |
| 151 | TEST | medium | test whether the PQ_NM and IB_M deviations go to zero, or wall N2 |
| 185 | DEFECT | low | D18 |
| 215 | DEFECT | medium | D17 |
| 12 | PAPER | high | R0 settles at about 0.46 (Q200 +0.4396, Q400 +0.4361 per log 1.1); peaks 0.49 to 0.53 at Q75 to Q90 |
| 18 | TEST | high | the comparators are temporary shocks; R0's temporary example peaks +0.27 @Q32; peer-matched arm owed |
| 56 | PAPER | high | label each RER figure (Q200 -3.81, Q400 -3.80, peak, impact -2.248) |
| 59 | PAPER | high | the R0 GDP cell is a Q200 level, peak +0.5135 @Q90; consumption at Q20 +0.086 |
| 74 | PAPER | high | eps_i is a one-quarter rule innovation (rate +1.00 at Q1, +0.764 at Q4); state sizes and horizons |
| 131 | PAPER | high | the appreciation exercises differ across models; quote the matched FR-BDF arm |
| 132 | PAPER | medium | label horizons; the long-run unemployment gap is below 0.003 pp |
| 171 | RULED | low | biphasic rule; R0 early lobe +0.835 @Q3 is inside, scored late lobe -0.873 |
| 217 | PAPER | low | quote R0's early peak +0.0390 @Q4 |
| 223 | TEST | medium | R0 consumption at Q20 +0.086 against 0.24; transfer-channel read owed |
| 231 | PAPER | medium | state each source's CPI convention; the band edge mixes them |
| 251 | RULED | low | as 171 |
| 274 | DEFECT | medium | D19 |
| 276 | PAPER | low | the overlay's investment is `AU_IB_M + AU_IB_NM` (-1.3929), not the class table's aggregate |
| 17 | RULED | medium | state D3 and D2' as coded; list the 21 standing pairs |
| 122 | PAPER | medium | fiscal GDP is at the top of its band; CPI and the rate are outside theirs |
| 167 | PAPER | low | name the three recalibrated scalars (YUP, NADD, MUP) and their sizes |
| 93 | TEST | medium | regenerate the exhibit on 547db with active legs and smoothing; fix the label |
| 174 | TEST | medium | wall-window variants at the screen |
| 99 | TEST | high | D12: native speeds with re-mint at the screen |
| 192 | PAPER | low | narrow "no response number typed" to the generated tables |
| 305 | PAPER | low | divide the W3e elasticity by the A$ price change |
| 200 | RULED | medium | report home-only failures beside the world-demand passes |
| 213 | TEST | low | re-run the four strips on 547db |
| 113 | TEST | medium | done (RFS4, RFS6, RFS7): without mining investment's response the commodity gain is contractionary (section 3.2) |
| 246 | PAPER | low | unemployment now inside its band in all regimes; drop "lower bound" |
| 263 | PAPER | low | troughs at Q8 to Q10 |
| 319 | PAPER | low | R0 trough at Q10 |

### Provenance, data, generated descriptions

| n | verdict | imp | action, or fact for the paper |
|---|---|---|---|
| 10 | DEFECT | medium | D20: fix the classifier, then regenerate |
| 4 | RULED | low | the coefficient policy is applied by five routes; R89's "never overridden" superseded by cited rulings |
| 23 | PAPER | low | separate adopted fits, ported core, imposed CES values, calibrated speeds and computed loadings |
| 137 | RULED | medium | wage indexation falls back to 0.14 at t 1.90 (R276); optional Tier D |
| 168 | RULED | low | the cash-flow legs are a theory-sign zero (row CF0) |
| 176 | RULED | low | consumption speed is R223 at FR-BDF's value |
| 261 | MISREAD | low | the native fits re-mint at every evaluation |
| 296 | PAPER | low | limit the sentence to the imposed specification |
| 337 | PAPER | low | "within 0.006", name the blocks and the frozen-chi caveat |
| 346 | PAPER | low | house-price speed 0.1129 is an adopted estimate (t 4.41) |
| 106 | RULED | low | dwelling calibrations are Australian point values when not identified (R444, R445) |
| 146 | PAPER | low | the user-cost sample is 1995Q1 to 2026Q2 |
| 164 | RULED | low | list the series carried flat and from which quarter |
| 193 | EMP | low | trace ported parameters to flagged inputs; flag h is stale |
| 45 | EMP | low | qualify the HP end-point claim; real-time revisions |
| 341 | PAPER | low | pre-2003 house prices are the BIS back-chain |
| 350 | PAPER | low | 471 declared equations, 570 after preprocessing |
| 307 | DEFECT | low | D21 |
| 82 | PAPER | low | rewrite the GENERATED synopsis line and regenerate |
| 147 | PAPER | low | rewrite the employment synopsis |
| 184 | PAPER | low | rewrite the wages synopsis |
