# Open item "runs": R1 sensitivities, R2 clean-copy reproduction, R3 order-m MCE solve (programme RW, 2026-12-08)

Model of record: `auspac/model/consumption_joint.mod`, git hash-object **f6c35d675e6f** (HEAD 19f333774). No tracked file under `auspac/`
was edited. After all runs the live joint still hashes to f6c35d675e6f, and `git status auspac/` shows only the four tooling files that
were already modified before this item started. Every MATLAB run was one process at a time under `caffeinate -dims`. Each run is judged by
the token it prints (`DEV ... DONE`, `DEV PANEL: DONE`, `PILOT GATE`, and `PILOT: ABORTED` in the pilot log). MATLAB R2026a segfaulted at
teardown after several successful runs, after the token was printed.

Every number below is a **Tier D** number. Tier D is NOT SCOREABLE. It has no recalibration, no PF walls and no HY. Its R0 panel is
T = 200 against the record's class table. Its MCE panel is T = 100 with no 2T ramp, compared with the record's own dev panel at the same
settings. Peaks are the extremum over the panel window, with the quarter shown as @Q.

**Deviations from the task's rules, stated:**
- One `checkcode` call used the literal MATLAB path in a foreground command.
- The clone pilot used the pipeline's own `run('auspac/run_pilot.m')` form, from the clone root.
- MATLAB never ran in the live `auspac/`. Tier D writes to `~/AUSPAC_devws`, which is outside the repo.

## Null controls

- **R0 null** (`OIR1_NULL`, no DEV_SET): 0 sign, 0 band, 0 move over 208 cells. LR mini: 89 PASS, 3 FAIL, the record's own three (AU_KB_NM
  under eps_eff_bar and eps_pop_bar_B, and AU_NFA_GDP under eps_s).
- **MCE null** (DEV_MCE variant 1, `au_s_rho=0.775`, its own value): 0 sign, 0 move, 0 peak-quarter over 403 cells. The record's MCE dev
  panel reproduces the class table's MCE column: eps_i GDP -0.3533 @Q8, U +0.2261 @Q5, CPI y/y -0.2049 @Q9.

## R1. Tier D sensitivities: DONE (a, b, c; a twice, with fixed and with re-minted weights)

All the tables (GDP, unemployment, year-ended CPI, real exchange rate, plus business investment, for eps_i, eps_s and eps_tot_perm,
R0 and MCE) are in `R1_tables.md`, produced by `python3 r1_tabulate.py`. Headline cells:

### (b) Exchange-rate gap persistence `au_s_rho` 0.775 -> 0.87 (DEV_SET)

| cell | R0 record -> variant | MCE record -> variant |
|---|---|---|
| eps_i GDP % | -0.3400 @Q9 -> -0.3193 @Q9 (+6.1 %) | -0.3533 @Q8 -> -0.3202 @Q8 (+9.4 %) |
| eps_i U pp | +0.1300 @Q10 -> +0.1155 @Q10 (-11.2 %) | +0.2261 @Q5 -> +0.1963 @Q6 (-13.2 %) |
| eps_i CPI y/y pp | -0.1331 @Q7 -> -0.1245 @Q7 (+6.5 %) | -0.2049 @Q9 -> -0.1893 @Q9 (+7.6 %) |
| eps_i RER % | -0.8552 @Q8 -> -0.6571 @Q8 (-23 % in size) | -0.8678 @Q5 -> -0.6716 @Q7 (-23 %) |
| eps_s GDP % | -1.5528 @Q4 -> -1.8715 @Q4 (+20.5 % in size) | -1.5776 @Q5 -> -1.9187 @Q5 (+21.6 %) |
| eps_s U pp | +0.6709 @Q6 -> +0.8368 @Q6 (+24.7 %) | +1.0763 @Q4 -> +1.3532 @Q4 (+25.7 %) |
| eps_s CPI y/y pp | -0.7866 @Q3 -> -0.9193 @Q3 (+16.9 %; leaves its band, BAND in->OUT) | -0.9197 @Q4 -> -1.1528 @Q4 (+25.4 %) |
| eps_s RER % | -11.2309 @Q1 -> -12.2093 @Q1 | -11.0921 @Q2 -> -12.1050 @Q2 |
| eps_tot_perm | every cell within 1.4 % | every cell within 1.4 % |

- The eps_s arm keeps its normalised impulse (the record's ARM impulse), so a more persistent gap makes a larger, longer appreciation.
- In R0 the LR mini moves from 3 to 7 FAILs: eps_s AU_HH_COR -0.0168, AU_M -0.0158, real_wage +0.0126, and AU_NFA_GDP Q(T) -3.67
  against -2.04.

### (c) The user cost (`AU_RKB_GAP`, consumption_joint.mod:2753)

The referee item (referee_findings.json index 62; D05b_pac.tex:76-81) names $\rho_r$ = `au_rkb_ar_L1` = 0.8907 and
$a_i$ = `au_rkb_i10y` = 0.1093 = $1-\rho_r$. The funding rate's long-run effect on the user cost is `au_rkb_i10y/(1-au_rkb_ar_L1)` = 1.

- **(c1) That long-run effect halved:** `au_rkb_i10y` = 0.0546294097 (half), persistence fixed.
  - eps_i: R0 GDP -0.3400 -> -0.3073 (+9.6 %), U +0.1300 -> +0.1218, CPI -0.1331 -> -0.1251, business investment -1.3806 -> -0.9130
    (-34 %).
  - eps_i: MCE GDP -0.3533 -> -0.3245 @Q7 (+8.2 %), U +0.2261 -> +0.2116, CPI -0.2049 -> -0.1987, business investment
    -1.2427 -> -0.8257 (-33.6 %).
  - eps_s and eps_tot_perm move by at most 3 % in R0. In MCE, eps_s business investment is -12.5 % and eps_tot_perm GDP -1.7 %.
  - Side effects: eps_tp business investment is roughly halved (R0 -1.79 -> -0.91). There are sign changes in small cells (R0
    govt_investment under eps_c and eps_pQ_nm; govt_consumption under eps_s). In MCE, **eps_g business investment changes sign
    (-0.7876 @Q20 -> +0.7709 @Q3)**. LR mini: 6 FAILs; the new ones are AU_IB at 1.056 under eps_eff_bar and eps_pop_bar_B, and eps_s AU_HH_COR.
- **(c2) Persistence at the current-data estimate:** $\rho_r$ = 0.929, with all five loadings scaled by (1-0.929)/(1-0.8907) so the long-run
  effects stay one (au_rkb_i10y = au_rkb_fisher = 0.071, au_rkb_rpk 0.17565, au_rkb_cgk 0.07005, au_rkb_cit 0.25092). [superseded] (trial values set for this sensitivity run, not the model's)
  - eps_i R0: GDP -0.3209 (+5.6 %), U +0.1250, CPI -0.1278, business investment -1.1506 (-17 %).
  - eps_i MCE: GDP -0.3417 (+3.3 %), U +0.2204, CPI -0.2023, business investment -1.0947 (-11.9 %).
  - eps_s and eps_tot_perm are essentially unmoved (< 1 % R0, < 4 % MCE).
  - LR mini: the record's 3 FAILs, nothing new.

### (a) Price-equation adjustment speed `au_ecm_pac_pq` 0.05 -> 0.024

The native estimate is 0.0237855 (s.e. 0.0087; prices_block_report.txt:250-254).

**How Tier D handles a speed change.** DEV_SET only rewrites the parameter line. The R0 expectation `pe_pq_o`/`pe_pq_hat`
(consumption_joint.mod:2948-2951) uses minted h-vector parameters that depend on the speed. The block also derives `au_pq_rer`
(= theta_rer x speed / b0_pQ) and the growth-neutrality constant from it. **Tier D cannot re-mint.** Three runs were therefore made:

- **(a-fixed)** DEV_SET `au_ecm_pac_pq=0.024, au_pq_rer=0.000623981` (the block's own rule). The h-vectors are fixed. A variant [superseded] (trial values set for this sensitivity run, not the model's)
  `au_ecm_pac_pq=0.024` alone was also run. [superseded] (trial values set for this sensitivity run, not the model's)
- **(a-remint)** In the scratch clone, prices.m was given speed 0.024. Two literal controls tied to 0.05 were relaxed: the AU2.B1-C1
  `0.0013` assert and prices.mod's `au_pq_rer` placeholder (`patch_pq_speed_clone.py`). The full pilot was then re-run.
  - The first attempt aborted on the placeholder (`logs/R1A_remint_pilot.log`, `PILOT: ABORTED`).
  - The second attempt printed PILOT GATE ALL PASS and built joint 46eecc843973 (`joint_pq024.mod`; 24 lines differ,
    `R1A_remint_joint_diff.txt`):
    - au_pq_pac_L1 was re-estimated, 0.59436 -> 0.58077;
    - au_pq_pitar 0.37523 -> 0.33075;
    - au_pq_rer 0.0013 -> 0.000624;
    - every h_pac_pq_* was re-minted;
    - the GN correction moved 0.03147 -> 0.08897.
  - This joint was run through Tier D as a DEV_PATCH (`devpatch_use_remint_joint.py`).
  - This is a pilot without the battery's recalibration (`run_unconditional`), so the no-shock launch levels are not re-closed. The
    differenced panels do not depend on that.
- **MCE.** The MCE recursion `PE_MCE_AU_PQ_NM` and its WP3 term `au_pq_pitar_mce` are written in terms of `au_ecm_pac_pq`, so the MCE
  regime is consistent at the new speed even under DEV_SET. In MCE, a-fixed differs from a-remint only through au_pq_pac_L1 and the
  h-vectors that HY/R0 use.

| cell | record | R0 a-fixed | R0 a-remint | MCE record | MCE a-fixed | MCE a-remint |
|---|---|---|---|---|---|---|
| eps_i GDP % | -0.3400 @Q9 | -0.3400 | -0.3400 | -0.3533 @Q8 | -0.3523 | -0.3530 |
| eps_i U pp | +0.1300 @Q10 | +0.1300 | +0.1300 | +0.2261 @Q5 | +0.2246 | +0.2249 |
| eps_i CPI y/y pp | -0.1331 @Q7 | -0.1426 (-7.1 % more) | -0.1458 @Q7 (-9.5 % more) | -0.2049 @Q9 | -0.1846 @Q10 (9.9 % less) | -0.1808 @Q9 (11.8 % less) |
| eps_i RER % | -0.8552 | -0.8553 | -0.8554 | -0.8678 | -0.8840 | -0.8820 |
| eps_s GDP % | -1.5528 | -1.5544 | -1.5541 | -1.5776 | -1.5711 | -1.5719 |
| eps_s U pp | +0.6709 | +0.6715 | +0.6713 | +1.0763 | +1.0725 | +1.0732 |
| eps_s CPI y/y pp | -0.7866 @Q3 | -0.7713 (1.9 % less) | -0.7741 (1.6 % less) | -0.9197 @Q4 | -0.8305 (9.7 % less) | -0.8275 (10.0 % less) |
| eps_tot_perm CPI y/y pp | -0.1663 @Q2 | -0.1842 (+10.7 %) | -0.1883 (+13.2 %) | -0.1628 @Q8 | -0.1568 | -0.1548 (-4.9 %) |
| eps_tot_perm GDP % | +0.4785 @Q96 | +0.4793 @Q90 | +0.4832 @Q89 | +0.4940 @Q76 | +0.4861 | +0.4856 |
| eps_tot_perm RER % | -3.9759 | -3.9752 | -3.9792 | -4.0150 | -3.9957 | -3.9951 |

- The slower speed touches inflation only. Real activity and the RER move by less than 2 % in every regime.
- In R0 the monetary CPI response gets **larger**: the R0 PAC expectation responds through the h-vectors and the lagged-inflation leg.
  In MCE it gets **smaller**: slower model-consistent pass-through.
- Re-minting changes the R0 answer by at most 2.5 pp of the record cell relative to fixed weights (eps_i CPI -0.1426 against -0.1458).
  The conclusion is the same.
- Side effects of the re-mint:
  - R0: 3 sign changes, among them **eps_g business investment +0.8298 @Q3 -> -0.8324 @Q23** (BAND in->OUT); the other two are
    eps_wdr GDP and dwellings, cells of size 0.01-0.04.
  - MCE: 9 sign changes, among them the CPI y/y response to the permanent supply shocks (eps_eff_bar +0.0942 -> -0.0723;
    eps_pop_bar/B +0.0940 -> -0.1002) and eps_tp RER.
  - The a-fixed R0 runs have 2 sign changes (eps_wdr cells only).

Files:
- runner `r1_chain.sh`, logs `logs/OIR1_*.out`, `logs/DEV_OIR1_*`, `logs/OIR1_*_r0_screen.txt`;
- the MCE record cache `logs/record_f6c35d675e6f_R200_M100_R0MCE_all.csv`;
- the re-mint chain `r1a_remint_chain.sh` and `logs/DEV_OIR1_A_REMINT*`;
- pilot logs `logs/R1A_remint_pilot*.log`.

## R2. Clean-copy reproduction: DONE (same machine, not a second machine)

**Method.**
1. `git clone` of the local repository at HEAD 19f333774 into `runs/clone`.
2. Copied in the 63 gitignored inputs listed in `r2_copied_inputs.txt` with SHA-1s in `r2_copied_inputs_sha1.txt`. These are all
   **outside git**:
   - 59 files under `data/`: the raw RBA/FRED downloads, `data/pac_blocks/results_*.mat`, `extended_data.mat`, `trend_series.mat`,
     `trend_efficiency.mat`, `trade_price_data.mat`, `l2_data_layer_v2.mat`;
   - `archive/estimation_data.mat`, `estimation_data_scaled.mat`, `estimation_meta.mat` and `nairu_bar.mat`. CLAUDE.md says these four
     cannot be recovered from git.
3. Copied **none** of the gitignored `auspac/` artefacts (dbase.mat, dbase_updated.mat, supply_calib.mat, the Design II mints, Dynare
   build folders). The pipeline rebuilt them.
4. Ran the pipeline's own pilot (`run_pilot.m`: bridge -> mints -> 12 blocks -> aggregate/`build_joint` -> pilot gate -> parity), CWD
   = clone root, in about 6 minutes. Token: **PILOT GATE: ALL PASS**.

**Joint model.** The clone's rebuilt `auspac/model/consumption_joint.mod` has git hash-object
**f6c35d675e6fd0d808635965351f474a02b0323e**. That is byte-identical to the live file (same hash), and its mtime shows the pilot
rewrote it.

**Tracked reports the pilot regenerated** (diff in `R2_pilot_report_diff.patch`; 27 files):
- Every block report and mint report is numerically identical; the only differences are stamps.
- One label line differs: business_inv_block_report's au_ecm_pac_binv label. The committed report carries the pre-BV3 label
  "ROW SP.K6b ... R250" and the regenerated one says "ESTIMATED since ROW BV3". The value is 0.08 in both. The committed report is a
  label vintage behind its code.
- Four parity reports differ in the 5th-6th decimal: monetary_irf max abs 8e-6, cutover_package 2e-3, tot_parking 2e-4, govt_shock 2e-5.
  These are consistent with the tracked parity reports having been written in a different session or calibration state. They do not
  feed the joint.

**IRFs in the clone.** Tier D's R0 panel was run inside the clone (`run_dev.sh` with AUSPAC_ROOT = the clone and a workspace under
`runs/`).
- Result: 0 sign, 0 band, 0 move over 208 cells against the clone's (= the record's) `class_table_report.txt`. LR mini: the record's
  89 PASS / 3 FAIL.
- All 208 R0SCREEN rows are byte-identical to the live tree's Tier D null.
- Against the record report's printed R0 column (4 decimals) the maximum difference is 5.0e-05, which is equality at print precision
  (`python3 r2_compare.py`). Headline cells:
  - eps_i: GDP -0.340004 @Q9, U +0.129969 @Q10, CPI y/y -0.133139 @Q7, RER -0.855166 @Q8;
  - eps_s: GDP -1.552762 @Q4, U +0.670852 @Q6, CPI -0.786581 @Q3, RER -11.230859 @Q1;
  - eps_tot_perm: GDP +0.478485 @Q96, U +0.126559 @Q11, CPI -0.166335 @Q2, RER -3.975923 @Q147.
- The MCE column was reproduced too: the R3 one-lead run in the clone gives eps_i -0.3533 @Q8 / +0.2261 @Q5 / -0.2049 @Q9, the record's
  values.

**Limits.**
- This is the same machine, with the same MATLAB R2026a, Dynare 7.0 and OS. It is a clean-copy reproduction, not an independent one.
- The 63 copied inputs are the reproduction's trust boundary. They are not in git, and the four archive .mat files cannot be rebuilt
  from git.
- The recalibration (`run_unconditional`) and the HY regime were not re-run.

## R3. Order-m model-consistent solve: DONE (diagnostic, in the clone; about 75 minutes of the 90-minute box)

**Builder option.** `patch_orderm_clone.py` adds the switch `AUSPAC_REF_ORDERM=1` to the clone's `build_joint_mce.m` and `pf_termpe.m`;
the diff is in `clone_code_patches.diff`. With the switch set, each of the six PAC hosts' one-lead recursion is replaced by Dynare 7.0's
order-m forward expectation (write_pac_mce_expectations.m's differenced form, the form `mce_wedge_probe.m`'s `bwdDDm` evaluates):

    PE_t = -sum_{i=1..m} alpha_i beta^i PE_{t+i} + ec*( DT_t - sum_{k=1..m-1} w_k DT_{t+k} ),   DT_t = TARGET_t - TARGET_{t-1}

- Here m = own lags + 1, alpha = a2alpha([ec; lags]), w_k = sum_{j>k} alpha_j beta^j and beta = 0.98.
- It is applied to the same live target the record's recursion forecasts. So **only the order of the recursion changes**. The
  mint-composite question (mce_wedge_probe's S3) is not part of this measurement.
- With m = 1 the form is exactly the shipped recursion.
- The MCE growth-neutrality constants (row MC7's `au_gn_mce_*`, row WP3's `au_pq_pitar_mce`) and the terminal PE* take the order-m
  long-run gain ec(1-Σw)/(1+Σα_iβ^i) in place of ec/(1-β(1-ec)).

| host | m | gain order-m | gain m=1 |
|---|---|---|---|
| consumption | 2 | 0.8649 | 0.8721 |
| mining | 2 | 0.5342 | 0.6073 |
| business investment | 3 | 0.5181 | 0.8130 |
| dwellings | 2 | 0.7431 | 0.8982 |
| market hours | 4 | 0.5909 | 0.9554 |
| prices | 2 | 0.3742 | 0.7246 |

**Controls and one fix.**
- With the switch unset, the clone's generated `consumption_joint_mce.mod` is **identical** to the tracked file (`git diff --quiet`).
  The one-lead panel reproduces the class table's MCE peaks.
- First order-m attempt: every solve failed with NaN residuals. Cause: `pf_map_auspac`'s auxiliary-series call failed, because the new
  lead auxiliaries read the MCE-only PE_/DT_ states, which the R0 history does not carry. Without that call auxinit is lost.
- A clone-only fix (also switch-guarded) pads those states with zeros for that call. A debug print guarded by `R3_DEBUG` was also added
  to the clone's `pf_solve_auspac.m`.
- After the fix, `pf_uref`, the T and 2T seeds (relres 1.5e-14 and 1.9e-14) and the terminal fixed point converged. Every no-shock and
  shocked solve passed dev_panel's 1e-10 acceptance (no REFUSED rows). The run took 918 s; the terminal fixed-point loop ran many more
  passes than the one-lead build.

**Result.** dev_panel, MCE, T = 100, record impulses. Files: `logs/R3_M1REC.csv`, `logs/R3_ORDERM.csv`, paths in `logs/R3_*_paths.txt`,
generated files `logs/R3_mce_m1.mod` and `logs/R3_mce_orderm.mod`.

| shock / leg | one-lead (model of record) | order-m | order-m minus one-lead |
|---|---|---|---|
| eps_i GDP % | -0.3533 @Q8 | **-0.3783 @Q8** | -0.0249 (7.1 % deeper) |
| eps_i unemployment pp | +0.2261 @Q5 | **+0.2542 @Q6** | +0.0280 (+12.4 %, one quarter later) |
| eps_i CPI y/y pp | -0.2049 @Q9 | **-0.2220 @Q9** | -0.0171 (8.4 % deeper) |
| eps_i RER % | -0.8678 @Q5 | -0.8616 @Q5 | +0.0062 |
| eps_i business investment % | -1.2427 @Q12 | -1.3657 @Q12 | -0.1230 |
| eps_s GDP % | -1.5776 @Q5 | -1.6093 @Q5 | -0.0317 |
| eps_s unemployment pp | +1.0763 @Q4 | +1.3341 @Q4 | +0.2578 (+23.9 %) |
| eps_s CPI y/y pp | -0.9197 @Q4 | -0.9681 @Q4 | -0.0485 |

eps_i paths (Q1/Q2/Q4/Q8/Q12):
- U, one-lead: +0.047/+0.110/+0.208/+0.171/+0.054;
- U, order-m: +0.038/+0.097/+0.214/+0.212/+0.076;
- CPI y/y, one-lead: -0.018/-0.045/-0.121/-0.204/-0.159;
- CPI y/y, order-m: -0.017/-0.043/-0.119/-0.218/-0.181.

The order-m form starts slightly weaker and ends larger and more persistent. That is the shape the earlier fixed-point experiment found
(referee M3), but smaller:
- M3 gave U +0.2502 @Q6 and CPI -0.2955 @Q8. M3 also changed the target object to the mint's composite components (source S3).
- Here only the order changes. So of M3's -0.091 pp CPI difference, about -0.017 is the order of the recursion and the rest is the
  composite-target term and the native GN form. That split is [inferred] from the two runs, not measured within one run.

**Limits.**
- This is a diagnostic build in a scratch clone. It ran no PF walls (W1-W3e, LEG C), no 2T horizon check and no HY, and has not been
  checked against a longer T.
- The lead-auxiliary terminal is the solver's generic flat fixed point, not PE*.
- The native form's GN term (Dynare's cc on the dd component) is not used; the MCE build's own MC7/WP3 terms are kept, re-derived at
  the order-m gain.
- "The hand-rolled m=1 MCE recursion" is on CLAUDE.md's closed list. This measures it and changes nothing.
- What remains for a production option: port `patch_orderm_clone.py`'s three branches (builder, `pf_termpe`, `pf_map_auspac`) under a
  build flag, run the PF wall set and a T = 200 / 2T class table, and decide whether the composite-target form (S3) should be built too.

## Housekeeping

- The 2.5 GB scratch clone (`runs/clone`, a nested git repository) and its Tier D workspace (`runs/devws_clone`) were **deleted** after
  their outputs were saved, so that `git add` cannot pick up an embedded repository. To recreate them: `git clone` the repo, copy the
  inputs in `r2_copied_inputs.txt`, apply `clone_code_patches.diff`, then `zsh run_clone.sh pilot <log>` /
  `zsh run_clone.sh panel <tag> <0|1>`.
- The live Tier D workspace `~/AUSPAC_devws` holds the last variant joint, as after any Tier D run. The next run_dev re-syncs it.
- Nothing was committed or staged.
