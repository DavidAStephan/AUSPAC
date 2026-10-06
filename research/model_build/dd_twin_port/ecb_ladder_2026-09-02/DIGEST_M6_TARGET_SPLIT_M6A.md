<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-06 -->
<!-- numbers only; report = research/model_build/dd_twin_port/ecb_ladder_2026-09-02/m6_twin_target_split_report_M6A.txt (run 3, run of record); log = m6_twin_target_split_M6A.log -->

## 0. Two instrument aborts preceding the run of record
- **Run 1** (`m6_twin_target_split_report_M6A_run1_aborted.txt`, log `_run1.log`): C-N10 FAIL at report:27-30 — `pe_pq_o MISSING`, `pe_pq_hat MISSING`, `res_AU_PQ_O MISSING`, `res_b_pqhat MISSING`; token report:47 `M6: FAIL -- C-N10 dbase truncated (missing=pe_pq_o,pe_pq_hat,res_AU_PQ_O,res_b_pqhat)`. Cause: the first sentinel draft listed 4 names the pilot dbase does not store — `pe_pq_o`/`pe_pq_hat` are endogenous (`consumption_joint.mod:2254 ff.`), `res_AU_PQ_O`/`res_b_pqhat` are 2 of the 71 varexo the 369-column dbase does not carry. Instrument error, not truncation. Orchestrator reduced the sentinel list to the 11 stored series (run-of-record C-N10 list, report:16-26).
- **Run 2** (`m6_twin_target_split_report_M6A_run2_aborted.txt` line 128-129, log `_run2.log`): `Undefined function 'cq_run_norm_arm' for input arguments of type 'dseries'` in `m6_twin_target_split_probe.m:340`; token line 143 `M6: FAIL --`. Cause: the M5 template's LOCAL function `cq_run_norm_arm` was called but never defined in this probe file. Orchestrator appended it verbatim from `m5_twin_cpi_perm_probe.m:562-607`.

## 1. Token + compile triple / hash
- Token: report:415 `M6: MEASURED`.
- Hash: report:11 START `737d70bf9331ce2db74b1ced8e85d0b3292debca` (expect match: 1); report:410 END same, `== START: 1`.
- reachable-path git status: report:12 START `0 non-empty line(s)`; report:411 END `START 0, END 0; set-equal: 1`.
- `dd_twin/M6A.done`: report:13 ABSENT at START (1); report:412 ABSENT at END (1). C-N8 overall PASS=1 (report:413).
- Recompile: report:8 `endo 373 | exo 122 | param 738`.

## 2. Controls C-N0..C-N13
- **C-N0** (labelled "normalisation" in report, not a literal `C-N0` string): report:125-126 eps_ustar pass2 scale −1→achieved −1, err 0.000%, K3 wall true; report:267-268 eps_pop_bar pass2 scale +0.01→achieved +0.01, err 0.000%, K3 wall true.
- **C-N1a**: report:212 eps_ustar @Q5 dv=−0.085423566507068 vs csv=−0.085423566507092, |diff|=2.401e-14, PASS=1; report:354 eps_pop_bar @Q5 dv=−0.080569453206980 vs csv=−0.080569453206980, |diff|=4.857e-16, PASS=1.
- **C-N1b**: report:119-121 lines found=2 (expect 2); report:210 eps_ustar @Q6 TARGET −1.896177e-01 vs M5 −1.896e-01 (diff 1.774e-05), ULC +7.445636e-02 vs M5 +7.446e-02 (diff 3.637e-06), PASS=1; report:352 eps_pop_bar @Q6 TARGET −1.800129e-01 vs M5 −1.800e-01 (diff 1.285e-05), ULC +7.315072e-02 vs M5 +7.315e-02 (diff 7.198e-07), PASS=1.
- **C-N2** (5 identities, max over Q1..Q200): 2b report:128 eps_ustar 8.033e-16 (floor 4.020e-09) PASS=1, report:270 eps_pop_bar 8.472e-16 PASS=1; 2c report:150 8.882e-16 (floor 6.000e-09) PASS=1, report:292 8.882e-16 PASS=1; 2d report:170 9.761e-10 (floor 2.066e-09) PASS=1, report:312 9.740e-10 PASS=1; LEVEL-4 report:214 4.163e-17 (floor 3.784e-09) PASS=1, report:356 5.551e-17 PASS=1; PV_U report:235 8.540e-10 (floor 2.045e-09) PASS=1, report:377 8.540e-10 PASS=1.
- **C-N3** (2 superpositions): LEVEL-4 superposition report:214 4.163e-17 (floor 5.681e-09) PASS=1, report:356 4.857e-17 PASS=1; LEVEL-2e report:190 2.861e-16 (floor 3.840e-09) PASS=1, report:332 3.040e-16 PASS=1.
- **C-N4**: report:78 LEVEL-4 legs found=7 (expect 7), AU_U_GAP bridge present (expect 1), all others absent, PASS=1; report:94 AU_PV_U legs found=13 (expect 13) PASS=1.
- **C-N5**: report:97-111 seven `au_pq_hat_*` names, each "no collision", pval resolved by exact strcmp; report:111 known case `au_pq_ulc` (1.000000) ⊂ `au_pq_ulc_sr` (0.348800), resolve to different values by exact strcmp: 1.
- **C-N7**: 9/9 names found=1 (report:32,36,40,44,48,52,56,60,64: AU_PQ_NM, AU_PQ_O, AU_PQ_TARGET, AU_PQ_HAT, AU_PIW_GAP, AU_W, AU_PV_U, pe_pq_o, pe_pq_hat).
- **C-N9**: report:7 post-compile triple `dynatol.f=1.000e-09 dynatol.x=1.000e-12 simul.maxit=200`; report:29 post-`twin_baseline` PASS.
- **C-N10**: report:15-27, 11 sentinels, all tail gap ≤1q, "C-N10 PASS" (report:27).
- **C-N11**: DECIDABLE=0 rows at Q1 only, report:129,151,271,293 (denominator-guard triggered at the zero-shock quarter); DECIDABLE=1 elsewhere.
- **C-N12**: report:5 `max|err|=4.441e-16 -- PASS=1`.
- **C-N13**: report:123 `CHECK Z: FAIL (41 finding(s)) -- PASS=1`, read from `dd_twin/L38D.done` (confirmed: `dd_twin/L38D.done:48` = `check_equivalence CHECK Z: FAIL (41 finding(s))`). **Amendment (orchestrator, corrected): spec §288 names L37D.done; BOTH dd_twin/L37D.done and dd_twin/L38D.done exist on disk and are tracked (the digest's first draft wrongly said L37D.done was absent); the orchestrator pointed C-N13 at L38D.done as the post-§1.-333 battery of record; same mod_sha1 `737d70bf9331`, same Check Z count (41).**

## 3. Per-shock LEVEL-4 / TARGET-split / PV_U (eps_ustar, eps_pop_bar)
eps_ustar LEVEL-4 (report:215-223), leg shares of Σ|y_j|:
- Q4: AU_PIW_GAP 98.8% | AU_I_GAP 0.8% | AU_PI_GAP 0.2% | AU_U_GAP 0.1% | AU_YHAT_NM 0.1% | AU_TAU_GST_GAP 0.0%
- Q8: AU_PIW_GAP 92.9% | AU_I_GAP 4.0% | AU_PI_GAP 1.9% | AU_U_GAP 0.2% | AU_YHAT_NM 0.7% | AU_TAU_GST_GAP 0.3%
- Q12: AU_PIW_GAP 47.0% | AU_I_GAP 38.6% | AU_PI_GAP 1.1% | AU_U_GAP 0.5% | AU_YHAT_NM 8.1% | AU_TAU_GST_GAP 4.7%
(AR-carry printed separately, not a %-share leg: Q4 −3.274e-02, Q8 +2.338e-03, Q12 −3.903e-04.)

eps_pop_bar LEVEL-4 (report:357-365): Q4 AU_PIW_GAP 98.8%/I_GAP 0.8%/PI_GAP 0.2%/U_GAP 0.1%/YHAT_NM 0.1%/TAU_GST 0.0%; Q8 PIW_GAP 93.8%/I_GAP 3.5%/PI_GAP 1.7%/U_GAP 0.2%/YHAT_NM 0.7%/TAU_GST 0.2%; Q12 PIW_GAP 65.3%/I_GAP 24.7%/PI_GAP 1.1%/U_GAP 0.4%/YHAT_NM 5.5%/TAU_GST 3.0%.

TARGET split (AU_PQ_O vs 0.01·AU_PQ_HAT), share_O of pic2_TARGET (LEVEL-2b, report:130-146 eps_ustar / 272-288 eps_pop_bar):
- eps_ustar Q4 71.511% | Q8 107.212% | Q12 99.967%.
- eps_pop_bar Q4 71.502% | Q8 108.549% | Q12 99.560%.
Sec0.6 OUTCOME datum @Q6: eps_ustar share_O=92.50% (report:148), eps_pop_bar share_O=92.83% (report:290).

AU_PV_U 13-leg recovery, K_pvu=1.022532 (report:235,377): top legs by |contribution| at Q6, eps_ustar (report:236-250): AU_U_GAP 57.83%, AU_I_GAP 21.32%, AU_YHAT_NM 18.32%, AU_PI_GAP 2.45%, rest <0.1%; at Q8 (report:251-265): AU_YHAT_NM 32.71%, AU_U_GAP 41.32%, AU_I_GAP 22.97%, AU_PI_GAP 2.61%. eps_pop_bar Q6 (report:378-392): AU_U_GAP 59.80%, AU_I_GAP 20.24%, AU_YHAT_NM 17.56%, AU_PI_GAP 2.32%; Q8 (report:393-407): AU_YHAT_NM 33.00%, AU_U_GAP 43.33%, AU_I_GAP 20.97%, AU_PI_GAP 2.37%.

## 4. Predictions P1-P8
- **P1** (share_O(Q6) ≥60%, central 85-105%): predicted 85-105% | eps_ustar measured 92.50% (report:148) | eps_pop_bar measured 92.83% (report:290).
- **P2** (|0.01·dv HAT|/|dv O| ≤0.50 Q4-Q12; 0.25-0.90 Q2-Q3): predicted per-quarter bands above | measured: not printed as an explicit ratio line in report; derivable from LEVEL-2b HAT(scaled)/O columns report:130-146 (eps_ustar), report:272-288 (eps_pop_bar).
- **P3** (sign(pic2_TARGET_O(6))=sign(pic2_TARGET(6)), |O| larger): predicted per spec text | eps_ustar Q6 report:196 pic2_TARGET −1.896177e-01, O-part −1.572e-01, HAT-part −3.238e-02 (signs match, |O|>|HAT|); eps_pop_bar Q6 report:338 pic2_TARGET −1.800129e-01, O-part −1.494e-01, HAT-part −3.061e-02 (signs match, |O|>|HAT|).
- **P4** (AU_PIW_GAP leg#1 ≥70% Q4-Q12 band 70-99%; AU_U_GAP ≤1% band 0-3%; AU_TAU_GST_GAP ≤5%): predicted bands above | measured per-quarter report:225-233 (eps_ustar) and report:367-375 (eps_pop_bar) — includes Q7 (69.35%/78.63%), Q11 (58.00%/63.90%), Q12 (47.01%/65.26%) below the 70% floor.
- **P5** (AU_YHAT_NM leg ≤25% at Q6): predicted ≤25% | eps_ustar Q6=0.17% (report:227); eps_pop_bar Q6=0.17% (report:369).
- **P6** (AU_S_GAP(-1)/100 term <0.5% at Q6,Q8; AU_U_GAP+AU_YHAT_NM ≥80%; onward contribution +3e-4..+9e-4): predicted bands above | eps_ustar Q6: AU_S_GAP 0.0007% (report:238), U_GAP+YHAT_NM=57.8304%+18.3187%=76.15% (report:246,240), onward +5.285241e-04 (report:250); Q8: AU_S_GAP 0.0013% (report:253), sum=41.3201%+32.7148%=74.03% (report:261,255), onward +1.625025e-04 (report:265). eps_pop_bar Q6: AU_S_GAP 0.0007% (report:380), sum=59.7994%+17.5638%=77.36% (report:388,382), onward +5.424167e-04 (report:392); Q8: AU_S_GAP 0.0012% (report:395), sum=43.3299%+32.9989%=76.33% (report:403,397), onward +1.627422e-04 (report:407).
- **P7** (all 5 C-N2 + 2 C-N3 residuals below floors, max Q1..Q200): predicted PASS | measured: 7/7 PASS=1 both shocks (§2 above, all report:128-377 lines).
- **P8** (stamps only, hash/status unchanged, M6A.done not minted): predicted unchanged | measured report:409-413, all match; §5 git status below shows the additional pre-existing untracked/modified files, none new from this run beyond the 3 report/log triples.

## 5. git status --short dd_twin/ research/model_build/dd_twin_port/ecb_ladder_2026-09-02/
5 modified (`dd_twin/gates/pf_gates_twin.m`, `dd_twin/model/build_joint_mce.m`, `dd_twin/model/consumption_joint_mce.mod`, `dd_twin/model/pf_solve_twin.m`, `dd_twin/model/pf_termpe.m`) — the 4b-M6 stage's 4b-M6 in-flight edits (per brief, "four modified .m files" — 4 of the 5 listed are .m, 1 is .mod).
Untracked, all pre-existing/expected: aborted tokens `L35A.done L37A.done L37B.done L38A.done L38B.done`; probes `hybrid_exhibit_report.txt m6_twin_target_split_probe.m mce_native_xcheck_report.txt p38_prod_ugap_probe.m p38_twin_ugap_probe.m run_m6_twin_target_split_probe.m run_p38_prod_ugap_probe.m run_p38_twin_ugap_probe.m run_wagepv_probe.m wagepv_probe.m wagepv_probe_report.txt` (wagepv_probe = row 4b-M6, RUNNING); research files `PREREG_4B_M6_PV_U_MCE.md STAGE_SPEC_3_8_LABOUR_UGAP.md STAGE_SPEC_M6_TARGET_SPLIT.md apply_4b_m6.py biphasic_legs_BEFORE_4b_M6.csv equivalence_legs_BEFORE_4b_M6.csv hyb_monetary_irf_report_BEFORE_4b_M6.txt p38_prod_ugap_report_3_8A.txt pf_gates_twin_report_BEFORE_4b_M6.txt pf_monetary_irf_report_BEFORE_4b_M6.txt pf_phase2_report_BEFORE_4b_M6.txt snapshot_pre_4b_M6/`; this stage's own 6 files: `m6_twin_target_split_M6A.log m6_twin_target_split_M6A_run1.log m6_twin_target_split_M6A_run2.log m6_twin_target_split_report_M6A.txt m6_twin_target_split_report_M6A_run1_aborted.txt m6_twin_target_split_report_M6A_run2_aborted.txt`. Nothing outside this set.
`dd_twin/L38D.done` mod_sha1: not printed as a separate line in L38D.done; report's C-N8 hash `737d70bf9331ce2db74b1ced8e85d0b3292debca` matches STAGE_SPEC_M6_TARGET_SPLIT.md:3 header comment ("post-L37C/L37D, 373 endo/122 exo/738 param") and `dd_twin/L38D.done:48` Check Z line "FAIL (41 finding(s))" matches report:123 exactly.
