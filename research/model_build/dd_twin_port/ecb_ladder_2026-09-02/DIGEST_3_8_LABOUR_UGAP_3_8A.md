<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-06 -->
<!-- numbers only, per report:line. No verdict. Prereg: none written -- spec §2 stands as the prereg (as for M6). -->

## (1) Tokens / C9 / C11, both arms

ARM P `p38_prod_ugap_report_3_8A.txt:210` — `P38a: MEASURED -- eps_ustar u_gap@Q6=+2.367055e-03 u_gap@Q8=+1.305705e-03 | eps_pop_bar u_gap@Q6=-1.391644e-04 u_gap@Q8=+6.776048e-04 | trend-netting const=0.090006 | all identities PASS both shocks`. Stamp `:3` `2026-09-06 17:59:41`; sha `:5` `model-sha1=81152876c356c591092d579de017fe671ace2b20 | repo-head=b254e42`. ARM P carries no C9/C11 block (dynare/ read-only, one compile; C8 `:9` `endo=430 exo=92 param=735`).

ARM T run of record `p38_twin_ugap_report_3_8A.txt:436` — `P38b: MEASURED -- eps_ustar AU_U_GAP@Q1=+1.026320e+00 AU_U_GAP@Q6=-3.115859e-01 | eps_pop_bar AU_U_GAP@Q1=+9.898515e-01 AU_U_GAP@Q6=-3.164968e-01 | all identities PASS both shocks, C9/C11 stable`. Stamp `:2` `2026-09-06 18:04:17`.
- C9 START `:13-21`: `hash-object consumption_joint.mod = 737d70bf9331ce2db74b1ced8e85d0b3292debca`; `twin_model_object.json: generated=2026-09-06T17:16:40 mod_sha1=737d70bf9331ce2db74b1ced8e85d0b3292debca (== hash-object: 1)`; `no dd_twin/model/*.mod newer than the stamp (no battery in flight): 1 -- NEWER mtime but HEAD-identical content (a restore, not a battery): consumption_joint_mce.mod`; `git status --porcelain: 49 non-empty line(s), 4 non-`??`` (4 lines listed `:17-20`, all `M`); `C9 (at START) PASS=1`.
- C9 END `:420-423`: `C9 (at END) overall PASS=1`.
- C11 START `:26` `CHECK Z: FAIL (41 finding(s))`; END `:428` `CHECK Z: FAIL (41 finding(s))` — unchanged. Two named findings printed `:24-25` (`eps_tot_perm/policy_rate_ann_pp`, `eps_tot_perm/policy_rate_qtr_pp`, S3 OPEN DEFECT, "ratchet is at ZERO").
- Four sha1s, START `:28-31` == END `:430-433`: `equivalence_pin.txt=c8f48c4dc845e15cebbd7ab2aa82cc23819294ee`; `equivalence_legs.csv=319c5cfb0abbe0a0c903a2a9fb74f4b87521fd78`; `biphasic_legs.csv=9b9bf611584b2a528d5d01b9d0c94c17c932d966`; `identity_history_pin.txt=13adc70e3aa9c2615e2a949ba2e4ae682bd3bd63`. All flagged `(== START: 1)`.

ARM T run 1 (archived) `p38_twin_ugap_report_3_8A_run1_C9.txt` — stamp `:2` `2026-09-06 17:58:58`; C9 `:15` `no dd_twin/model/*.mod newer than the stamp (no battery in flight): 0 -- NEWER: consumption_joint_mce.mod` (no "HEAD-identical" qualifier printed in run 1); `:17` `porcelain: 43 non-empty line(s), 4 non-`??``; `:20` `C9 (at START) PASS=0`; final token (tail) `P38b: FAIL -- C9 FAIL at START;`. Independently: `git hash-object dd_twin/model/consumption_joint_mce.mod` = `5ca057b445a41b1825cda95c959b5844ae069d52` == `git rev-parse HEAD:dd_twin/model/consumption_joint_mce.mod` = same, confirmed byte-identical to HEAD.

## (2) ARM P

- P-L1 `:37-38`: `u_gap` identity `K=2.500000 -> floor=5.000e-09 ; max|resid|=2.819e-18 -- PASS=1` (eps_ustar); `7.589e-19` (eps_pop_bar, `:125`). `lfp_gap` identity `K=2.0 -> floor=4.000e-09 ; max|resid|=1.084e-19` (`:38`) / `2.168e-19` (`:126`).
- P-L2 `:40` `K=2.0 -> floor=4.000e-09 ; max|resid|=2.602e-18 -- PASS=1` (eps_ustar); `1.952e-18` (`:128`, eps_pop_bar).
- P-L3a `:64` `K=2.767400 -> floor=5.535e-09 ; max|resid|=2.060e-18` (eps_ustar); `2.168e-18` (`:152`, eps_pop_bar). P-L3b `:65` `K=3.015900 -> floor=6.032e-09 ; max|resid|=4.337e-19` (both, `:65,153`).
- P-L4: arrival profile printed `:88-106` (eps_ustar) and `:176-194` (eps_pop_bar) — no identity residual attached (P-L4 is a print-only control per §1.2).
- C5 `:108`: `max|diff| = 4.787e-07 (tol 1e-5) -- PASS=1` (eps_ustar `csv/eps_ustar.csv` Q1–Q12, all 12 rows print `measured == cert` to 6dp `:109-120`). `:196`: `max|diff| = 4.968e-07 (tol 1e-5) -- PASS=1` (eps_pop_bar, `:197-208`).
- Trend-netting constant `:19`: `share_n_m*n_q_m + share_n_nmk*n_q_nmk + share_n_ag*n_q_ag = 0.090006`.
- a_n_pop share of `|n_hat forcing|`, eps_pop_bar `:174`: `Q2/Q3/Q4 = 86.1 / 39.1 / 24.8 %`. (eps_ustar: N/A, `:86` `0.0 / 0.0 / 0.0 %` — shock does not touch `dln_pop_bar`.)
- P3 MET `:62` `27.8 % (predicted 25-45%) -- MET=1` (eps_ustar); `:150` `122.6 % (predicted >= 90%) -- MET=1` (eps_pop_bar).
- P4 MET `:86` `N/A ... 0.0/0.0/0.0%` (no MET flag printed, eps_ustar); `:174` `86.1 / 39.1 / 24.8 % (predicted >= 60%) -- MET=0` (eps_pop_bar).

## (3) ARM T

- T-L1 identity `:125` `max|resid|=2.429e-16 (floor 5.000e-09) PASS=1` (eps_ustar); `:275` `2.706e-16` (eps_pop_bar).
- T-L2 identity `:147` `max|resid|=7.840e-11 (floor 4.000e-09) PASS=1` (eps_ustar); `:297` `0.000e+00` (eps_pop_bar).
- T-L3 identity `:170` `max|resid|=3.973e-16 (floor 4.000e-09) PASS=1` (eps_ustar); `:320` `4.129e-16` (eps_pop_bar).
- T-L4 identity `:194` `max|resid|=2.168e-18 (floor 6.000e-09) PASS=1` (eps_ustar); `:344` `1.409e-18` (eps_pop_bar).
- T-L5 identity `:215` `max|resid|=9.259e-08 (floor 4.040e-07) PASS=1` (eps_ustar); `:365` `9.266e-08` (eps_pop_bar). Sub-identities `:216-217` `AU_PQ_TARGET` `8.034e-16 (floor 4.020e-09)`, `AU_PQ_O` `8.882e-16 (floor 6.000e-09)` (eps_ustar); `:366-367` `8.474e-16`, `8.882e-16` (eps_pop_bar). K-values `:114` `K_piwgap=202.0000->4.040e-07 | K_pqtarget=2.0100->4.020e-09 | K_pqo=3.0000->6.000e-09`.
- SELF-TESTS `:4-7`: `SELF-TEST 1 max|err|=5.000e+01 -- PASS=1`; `SELF-TEST 1 (H=50) max|err|=4.441e-16 -- PASS=1`; `SELF-TEST 2 max|err|=0.000e+00 -- PASS=1`; `SELF-TEST 3 max|err|=0.000e+00 -- PASS=1`.
- C4 `:120`: `AU_DPOP_BAR@Q1=1.000000e-03 (expect ~1e-3) ; AU_N_HAT@Q2=1.000000e-03 vs au_n_hat_pop*AU_DPOP_BAR@Q1=1.000000e-03 -- PASS=1` (printed once, separate simulation, not per-shock).
- C5 `:241` `AU_U_GAP@Q1=1.026320213128296 vs 1.026320213128300 (|diff|=4.441e-15) -- PASS=1`; `:242` `AU_U_GAP@Q6=-3.115859e-01 vs -3.115859e-01 (|diff|=1.215e-08) -- PASS=1`; `:243`(sic, actual `:242` cont.) `AU_PIW_GAP@Q6=5.205384e-02 vs 5.205384e-02 (|diff|=2.244e-09) -- PASS=1`; `:389` eps_pop_bar `AU_U_GAP@Q1=0.989851526634844 vs 0.989851526634844 (|diff|=0.000e+00) -- PASS=1`.
- C6 `:56-96` 13 equations printed VERBATIM: `AU_U_GAP, AU_N_LEVEL, AU_LFP_GAP, AU_NSTAR_L, AU_N, AU_N_O, AU_N_TARGET, AU_N_HAT, AU_DPOP_BAR, AU_PV_U, AU_PIW_GAP, AU_PQ_O, AU_PQ_TARGET`; `:97` `C6b: AU_POP_L occurs 0 time(s) in AU_DPOP_BAR's own law (expect 0) -- PASS=1`.
- C7 `:99`: `exactly-ONE '100*' in AU_U_GAP (1) ; exactly-ONE '/100' in AU_LFP_GAP (1) -- PASS=1`.
- C8 `:32-41`: 10 series, tail gaps 0 or 1 q (`AU_N`,`AU_W`,`AU_PIW_GAP` = 0q; the other 7 = 1q, last non-NaN 2025Q4); `C8 PASS`.
- Q1 decomposition, eps_ustar `:127,149`: participation leg `100*phi_lfp*AU_LFP_GAP@Q1 = +0.000e+00`; trend leg `100*D(AU_NSTAR_L)=+1.038719 pp`; employment leg `-100*Dlog(AU_N)=-0.012399 pp`. eps_pop_bar `:277,299`: participation `+0.000e+00`; trend `+1.000000 pp`; employment `-0.010148 pp`.
- Q6 decomposition `:245` eps_ustar: `participation leg=-0.079091 pp ; employment leg=-1.271215 pp ; AU_U_GAP=-0.311586` — MET=1. `:393` eps_pop_bar: `participation leg=-0.072533 pp ; employment leg=-1.243964 pp ; AU_U_GAP=-0.316497` — MET=1.
- T-L5 `|dv(AU_PQ_O)|` vs `|0.01·dv(AU_PQ_HAT)|`: eps_ustar Q6 `:220` `5.900e-03` vs `4.783e-04`; Q8 `:222` `4.793e-03` vs `3.224e-04`. eps_pop_bar Q6 `:370` `5.548e-03` vs `4.284e-04`; Q8 `:372` `4.371e-03` vs `3.443e-04`. P7 token `:243,391`: `LEVEL>FLOW @Q6=1 @Q8=1 ; direct u-leg negligible (max|.|<=1e-5)=1 -- MET=1`.
- Direct `au_pq_hat_u` leg: no per-quarter numeric printed for this leg by name; report carries only the aggregate P7 pass flag above (`max|.|<=1e-5)=1`).

## (4) T-L6 sensitivity arms vs primary vs certificate

`eps_ustar` ARM B (decay 0.97) `:252-269`, primary (ARM A step) values at `:125-146`/`:241-242`, cert `csv/eps_ustar.csv:2-13` (via `:113-114`):
| q | cert | primary(A) | ARM B decay |
|---|---|---|---|
|1|+0.076196|+1.026320e+00|+1.026320e+00|
|6|+0.236705|-3.115859e-01|-3.648357e-01|
|8|+0.130570|(not tabled above Q6)|+7.200554e-02|
(full ARM B Q1–Q200 table at `:253-269`; primary's Q2–Q5,Q7,Q9-12,16-200 not individually re-quoted here — see `:127-146` T-L2/T-L1 and `:436`.)

`eps_pop_bar` RAMP arm `:401-419`, cert `csv/eps_pop_bar.csv:2-13`:
| q | cert | primary(B, step) | RAMP arm |
|---|---|---|---|
|1|+0.032514|+9.898515e-01|+4.376070e-01|
|6|-0.013916|-3.164968e-01|-1.327986e-01|
|8|+0.067760|(not tabled above Q6)|-2.897278e-02|
(full RAMP Q1–Q200 table `:402-419`.)

## (5) Predictions P1–P9 (MET flags left blank per instruction where printed as such; report's own MET printed where it exists)

| # | predicted | measured (report:line) |
|---|---|---|
| P1 | +1.047±0.02 pp (eps_ustar), +1.000±0.005 pp (eps_pop_bar) trend @Q1; \|employment leg\|≤0.05pp; participation=0 | eps_ustar `:149` trend +1.038719 pp, employment -0.012399 pp, `:127` participation +0.000e+00 — `MET=1`; eps_pop_bar `:299` trend +1.000000 pp, employment -0.010148 pp, `:277` participation +0.000e+00 — `MET=1` |
| P2 | AU_DPOP_BAR ≡ 0, max\|dv\|≤nfloor | `:195` eps_ustar `max|dv| = 0.000000e+00` — `MET=1`; `:345` eps_pop_bar `max|dv| = 0.000000e+00` — `MET=1` |
| P3 | trend-netting 0.090±0.015, explains 25-45% eps_ustar peak, ~whole (≥90%) eps_pop_bar Q10 plateau | `:19` const=0.090006; `:62` `27.8% (predicted 25-45%) -- MET=1`; `:150` `122.6% (predicted >=90%) -- MET=1` |
| P4 | eps_pop_bar a_n_pop leg ≥60% of n_hat forcing @Q2-Q4 | `:174` `86.1 / 39.1 / 24.8 % (predicted >= 60%) -- MET=0` |
| P5 | ratio 11±3×, ≥60% of twin-vs-cert Q1 gap on eps_pop_bar | ratio not printed as a single MET token in either report (P-L2/T-L2 numbers above supply the two sides: production 0.090006 `:19`, twin unit-weight seam `:45` of spec, not re-derived numerically in-report); RAMP arm (T-L6) is the control per spec, table in §(4) above — no explicit P5 MET line found in either report |
| P6 | Q6 reversal is employment not participation; participation in [-0.40,-0.05] pp, <100% of total | `:245` eps_ustar `participation=-0.079091 pp ... employment=-1.271215 pp ; AU_U_GAP=-0.311586 -- MET=1`; `:393` eps_pop_bar `participation=-0.072533 pp ... employment=-1.243964 pp ; AU_U_GAP=-0.316497 -- MET=1` |
| P7 | \|dv(AU_PQ_O)\|>\|0.01dv(AU_PQ_HAT)\| @Q6,Q8; direct u-leg ≤1e-5pp; AU_PIW_GAP@Q6=+5.205384e-02 to 1e-6 | `:243` `LEVEL>FLOW @Q6=1 @Q8=1 ; direct u-leg negligible=1 -- MET=1`; `:242` `AU_PIW_GAP@Q6=5.205384e-02 vs 5.205384e-02 (|diff|=2.244e-09) -- PASS=1`; `:391` eps_pop_bar `LEVEL>FLOW @Q6=1 @Q8=1 ; ... -- MET=1` |
| P8 | twin too HIGH ~0.95pp @Q1, too LOW ~0.55pp @Q6; AU_PIW_GAP moves +0.17pp@Q1, -0.10pp@Q6 on repair | `:247` `AU_U_GAP @Q1 twin=+1.026320 cert=+1.026320 (twin-cert=-0.000000 pp) ; ... AU_PIW_GAP moves by -0.000000 pp`; `:395` eps_pop_bar `twin=+0.989852 cert=+0.989852 (twin-cert=+0.000000 pp) ; ... moves by +0.000000 pp` — the printed "cert" values equal the printed twin values in both lines |
| P9 | mod_sha1 identical START/END; porcelain identical set, 0 non-`??`; pins/legs byte-identical; checkZ unchanged; 0 of 145 legs move | `:633`(source, per grep of probe .m)/`:420-423` C9 END overall PASS=1; porcelain non-`??` count is **4**, not 0, both START (`:17`) and END (unchanged per C9 PASS); checkZ `:26` and `:428` both `FAIL (41 finding(s))` — unchanged; four sha1s `:28-31`==`:430-433`; no "0 of 145 legs" line found in either ARM T report |

## (6) git status / .done

`git status --short dd_twin/ research/model_build/dd_twin_port/ecb_ladder_2026-09-02/` (full run, current tree): 5 modified (`dd_twin/gates/pf_gates_twin.m`, `dd_twin/model/build_joint_mce.m`, `dd_twin/model/consumption_joint.mod`, `dd_twin/model/pf_solve_twin.m`, `dd_twin/model/pf_termpe.m`) + many untracked (`?? `), including all four p38 files under `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/` (`p38_prod_ugap_report_3_8A.txt`, `p38_twin_ugap_3_8A_run2.log`, `p38_twin_ugap_report_3_8A.txt`, `p38_twin_ugap_report_3_8A_run1_C9.txt`) plus unrelated untracked files from other in-flight rows (4b-M6, wagepv probes). `dd_twin/model/consumption_joint_mce.mod` shows **no entry** in `git status --short` (clean vs HEAD) despite its mtime (18:08:18) postdating both p38 runs — confirms the C9 "restore, not a battery" reading. `dd_twin/3_8A.done`: **absent** (`ls`: No such file or directory) — matches spec §5 "must NOT be minted."
