<!-- model-sha1: b7e77fdc54fb9b326ed715d153d72bcaef8b8f2a (record, RDRL1) | written: 2026-12-04 | programme OB (register §1.-1238), WF-2, row OE1 -->
# OE1 ADJUDICATION: imports, the sample and a level step in the import target

The record is b7e77fdc54fb. Paths are relative to `research/model_build/programmes/open_economy_beliefs_2026-12-03/` (EV = `evidence/`).
Every number below is copied from the file:line given. Numbers marked [computed] are plain arithmetic on cited numbers. A number that
could not be found is marked [not found]. No MATLAB was run, and nothing outside `adjudication/` was edited.

**Verdict in one line.** Form (c), the import-target step from 2022Q1, goes to the principal (FOR THE PRINCIPAL). Every correctness wall
and adoption clause that was measured passes. The pre-registered rule still cannot adopt it: K1 puts it between 5 % and 10 %, and rules A
and B disagree at 5 %. K2 fails because the test has no power here. K10 fires, and it fires even on the dates outside the launch window.
(b2) is for the principal only (K3). (b1) is not offered. The record stays until the principal rules.

## 1 Digest

### 1a Estimation probe (B7, `EV/OE1_probe.txt`; reused by F1 under `OE1_REUSE_P1=1`, `EV/OE1_queue.out:3`)

| item | value | file:line |
|---|---|---|
| self-check | SC0 to SC7, then `SELF-CHECK: PASS` | OE1_probe.txt:9-17 |
| (a) shipped gap, ADF(AIC p=1) | -2.52 against 5 % -2.98 and 10 % -2.64: FAIL at 10 % | OE1_probe.txt:26 |
| (b1)/(b2) gap to 2019Q4, ADF(AIC p=1) | -3.34 against 5 % -2.99: PASS at 5 % | OE1_probe.txt:27-28 |
| (c) rule A, 2022Q1, ADF(AIC p=1) | -4.00 against rule A's 5 % -4.09 and 10 % -3.80: between 5 % and 10 % | OE1_probe.txt:29, :32 |
| (c) rule B, 2023Q2, ADF(AIC p=2) | -5.02 against rule B's own 5 % -4.47: PASS at 5 % | OE1_probe.txt:30, :33 |
| simulated critical values | 20,000 draws, seed 20261203 | OE1_probe.txt:20, :23-24 |
| rule B's date sits on the search boundary | 2023Q2 = row T-12 | OE1_probe.txt:153 |
| K9, date stability when the last four quarters are dropped | 2022Q1 both ways, moved 0 quarters: PASS | OE1_probe.txt:129, :198 |
| (a) pair (R89) | speed 0.1515060431 (t 3.59), lag 0.1454836544 (t 2.21) | OE1_probe.txt:132-134 |
| (b1) pair (R89) | speed 0.3319393190 (t 6.63; t against 0.1515 +3.60), lag HELD 0.0804 (t 1.25) | OE1_probe.txt:135-137 |
| (b2) pair (R89) | speed 0.2985638302 (t 5.18; t against 0.1515 +2.55), lag 0.1544015135 (t 1.97; t against 0.1455 +0.11) | OE1_probe.txt:138-140 |
| (c) rule A pair (R89) | speed 0.3037049988 (t 5.52; t against 0.1515 +2.76; t against ported 0.048 +4.64), lag HELD 0.0804 (joint t 1.68) | OE1_probe.txt:141-143 |
| (c) rule B pair (R89) | speed 0.2296737139 (t 4.63; t against 0.1515 +1.57), lag 0.1368581833 (t 2.14; t against 0.1455 -0.14) | OE1_probe.txt:144-146 |
| S3 at rule A's date | t -0.04 (pass); on the shipped target -4.74 | OE1_probe.txt:149 |
| S2d date set (2021Q3 to 2023Q4) | speed range 0.2167..0.3343; lag held at 2021Q3, 2021Q4, 2022Q1 and adopted at the seven later dates; S3 t +0.08, +1.67, -0.04, -0.73, **-1.97**, -1.78, **-2.48**, **-2.69**, **-3.10**, **-2.89** | OE1_probe.txt:154-163 |
| K10 | `FIRES s3_fail=2022Q3,2023Q1,2023Q2,2023Q3,2023Q4 ... inwin=2023Q3,2023Q4` | OE1_probe.txt:164 |
| K10 on the 8 dates outside the window (a report) | would FIRE: s3_fail=2022Q3,2023Q1,2023Q2, r89_form_differs=1, speed 0.2297..0.3343 | OE1_probe.txt:165 |
| S4, the step | rule A +0.1044 (NW(8) s.e. 0.0098, a scale only), constant -0.523947; rule B +0.0997 | OE1_probe.txt:168 |
| host intercept (S5, decides nothing) | (a) +0.00631 (t 2.94); (b2) +0.00672 (t 3.04); (c)A +0.00674 (t 3.35); (c)B +0.00649 (t 3.13) | OE1_probe.txt:171-175 |
| ECM without 2020-21 (S5) | (a) speed 0.1464 (t 3.40), lag 0.1992 (t 2.62); (c)A speed 0.2893 (t 4.97), lag 0.1474 (t 2.00) | OE1_probe.txt:178, :180 |
| launch gaps, 2026Q2 | raw (a) -0.1184, (b2) -0.1317, (c) -0.0291; re-based gap -0.0271 in every form | OE1_probe.txt:184-187 |
| (b2) constant | -0.5221710905 (shipped -0.5089133768) | OE1_probe.txt:188 |
| placebo, 2012Q1 | ADF -3.02 against fixed-date 5 % -3.56; S3 t -3.05; CONTROL HOLDS | OE1_probe.txt:191 |
| planted step (K2's power) | dated within 4 q 0.817; rule A below 5 % 0.414; both 0.333 against a bar of 0.80: NO POWER HERE. The innovation s.d. 0.02225 was the probe's choice, disclosed | OE1_probe.txt:192-193 |
| K-lines | K1 FOR_THE_PRINCIPAL; K2 FAILS; K9 PASS; K3 (b2) passes, so (b1) is not offered | OE1_probe.txt:196-199 |
| token | `form=c verdict=FOR_THE_PRINCIPAL dateA=2022Q1 pairA=0.3037049988,0.0804000000 dateB=2023Q2 pairB=0.2296737139,0.1368581833 pairB2=0.2985638302,0.1544015135 k10=FIRES inwin=2023Q3,2023Q4` | OE1_probe.txt:202; OB_session_1.log:129 |

### 1b Tier D (F1, `EV/OE1_queue.out`)

| item | value | file:line |
|---|---|---|
| T0 null against the record | `DEV PANEL DIFF: 0 sign, 0 move`; 361 PASS, 12 FAIL, 36 ABSENT over 18 arms x 3 regimes | OE1_queue.out:17 |
| T1a (rule-A pair) | 8 sign, 42 move, 10 peak-quarter; LR 361/12/36 over 18 arms | OE1_queue.out:18 |
| T1b (rule-B pair) | 6 sign, 28 move, 8 peak-quarter; LR 361/12/36 | OE1_queue.out:19 |
| T1c ((b2) pair) | 8 sign, 42 move, 10 peak-quarter; LR 361/12/36 | OE1_queue.out:20 |
| T1d (planted RVT6 pair, control) | 8 sign, 44 move, 10 peak-quarter | OE1_queue.out:21 |
| T2null / T2a / T2b (Q400) | 367 PASS, 6 FAIL, 36 ABSENT each | OE1_queue.out:22-24 |
| clause 4, Q200 (against T0) | T1a, T1b, T1c: not passing 37 (base) -> 37 (new) | OE1_queue.out:25-27; OE1_T1{a,b,c}_lr_diff.txt:1 |
| clause 4, Q400 (against T2null) | T2a, T2b: not passing 13 -> 13 | OE1_queue.out:28-29; OE1_T2{a,b}_lr_diff.txt:1 |
| T2null against RDRL1's Q400 report (sanity) | 13 -> 13 | OE1_queue.out:30 |
| section 9 assertions | all 37 lines PASS (one panel per paths file, 18 arms, ABSENT 36 = T0's, DEV_SET pairs, T 400) | OE1_asserts.txt:1-37 |
| K7 | T1a, T1b, T1c PASS, kills=0, cells=30; T1d PASS (control) | OE1_K7.txt:35, :69, :103, :137 |
| K7's nearest cell, R0 eps_i imports C8 | T1a -0.0520 -> +0.0022; T1c -0.0520 -> +0.0008 (opposite sign, under the 0.02 floor); T1b -0.0520 -> -0.0192 (same sign) | OE1_K7.txt:6, :40, :74 |
| RVT6 positive control | R0 eps_s imports +2.1011 -> +3.4802 (x 1.656, band 1.4..1.7); GDP -1.1661 -> -1.6009 (x 1.373, band 1.25..1.5): PASS | OE1_K7.txt:139; OE1_queue.out:37 |

### 1c Workspace pilot W1, form (c) rule A (F2, `EV/OE1_W1.out`)

| item | value | file:line |
|---|---|---|
| record YUP / NADD / MUP, read before the edit | -0.0122036666777 / -0.000448717841888 / -0.0031250088393 | OE1_W1.out:1 |
| apply | imports.mod 4 edits, imports.m 4 edits, step from 2022Q1 | OE1_W1.out:4 |
| pilot | PASS; au_ecm_pac_m 0.3037049987822274, au_imp_tar_const -0.5239472263471677, au_imp_tar_shift 0.104401732823588, au_m_pac_L1 0.0804 | OE1_W1.out:5 |
| pilot gate | `PILOT GATE: ALL PASS` (after `=== PILOT step 8: gates` at :9717) | OE1_W1_pilot.log:9916 |
| imports.m in the pilot (K4) | speed 0.3037049988 ESTIMATED (t 5.52); lag 0.0804 ported (joint 0.1059, t 1.68 < 1.96); step +0.1044017328 (classical s.e. 0.0094, a scale) | OE1_W1_imports_block_report.txt:14, :17, :88 |
| parameters the pilot moved outside the imports block | none | OE1_W1.out:8; OE1_W1_joint_other_params.txt:1 |
| joint diff | 11 changed lines: the four parameters, `AU_M_SHIFT`, the target line | OE1_W1.out:7; OE1_W1_joint_diff.txt:1-21 |
| post-check | `OE1c POST: PASS -- AU_M_SHIFT exogenous; AU_M_O carries au_imp_tar_shift*AU_M_SHIFT` | OE1_W1_post.txt:1; OE1_W1.out:9 |
| AU_M_SHIFT in the K8 run | `projection all 1 1 (min 1 max 1 over 200 quarters); history a single 0 -> 1 step 1` | OE1_W1_identity.log:73 |
| K8 identity (before recalibration) | daf -0.089367883297 = expected -(-0.015033849527 + 0.104401732824), diff 1.11e-16; other rows max 0.00e+00; launch gap -0.027115851309 in both; `OE1 IDENTITY: PASS ... fail=none` | OE1_W1_identity.log:82-83; OE1_W1.out:10 |
| Check RC after recalibration | PASS; YUP -0.0122910137841, NADD -0.000448952499695; terminal AU_Y_GAP +0.001091 %, AU_U_GAP +0.000804 pp | OE1_W1_rc.txt:1 |
| K5 (no-shock R0 to Q40, recalibrated against the record) | largest GDP difference +0.2085 % at Q15 (bar 0.5); largest imports difference -0.7379 % at Q15 | OE1_K5.txt:17-18 |
| K5 path | GDP +0.1288 (Q1), +0.1913 (Q2), +0.2047 (Q16), +0.1634 (Q20), +0.0163 (Q40); TB gap +0.2140 pp at Q16 | OE1_K5.txt:4-16 |
| W1 panel against the record | 8 sign, 42 move, 10 peak-quarter (the same as T1a); K7 W1 PASS (a report) | OE1_W1.out:13-14; OE1_W1_panel_diff.txt:46 |
| WALL W1 | true (A-vs-B deviation 5.427e-13 against a wall of 1e-8) | OE1_W1_pf_gates.txt:19, :21 |
| WALL W2 | true (largest ratio 2.031e-03 against 1e-2, PE_MCE_AU_L_MKT) | OE1_W1_pf_gates.txt:31, :34 |
| WALL W3e (R492 floor 9.531e-06) | true; SMALL hosts AU_HH_COR E(L2) 1.327e-06 and AU_PQ_NM E(L2) 8.420e-06; negative controls FIRE | OE1_W1_pf_gates.txt:176-177, :187, :190, :198; :200-203 |
| record W3e for comparison (RDRL1) | AU_PQ_NM E(L2) 8.209e-06; AU_HH_COR 1.318e-06 | rdp_review_rows_2026-12-02/evidence/RDRL1_pf_gates.txt:187, :177 |
| PF gates | `ALL WALLS PASS` | OE1_W1_pf_gates.txt:206 |

### 1d Panel cells used in section 2 (`EV/OE1_<run>_panel.csv`; each line number is the same in every file)

| regime, shock, leg | T0 null | T1a (c)A | T1b (c)B | T1c (b2) | T1d RVT6 | line |
|---|---|---|---|---|---|---|
| R0 eps_s imports peak | +2.10106 @5 | +3.26098 @4 | +2.83109 @5 | +3.40327 @4 | +3.48019 @4 | 24 |
| R0 eps_s GDP trough | -1.16605 @5 | -1.54997 @5 | -1.4284 @5 | -1.60048 @5 | -1.60091 @4 | 17 |
| R0 eps_s unemployment | +0.511912 | +0.65486 | +0.611399 | +0.669997 | +0.679687 | 25 |
| R0 eps_s consumption | -0.336769 | -0.419979 | -0.397681 | -0.430105 | -0.432585 | 18 |
| R0 eps_s CPI y/y | -0.712716 | -0.786031 | -0.753247 | -0.786938 | -0.797425 | 28 |
| MCE eps_s imports | +1.98408 | +3.11285 | +2.67574 | +3.24771 | +3.32354 | 220 |
| MCE eps_s GDP | -1.1942 | -1.57811 | -1.45702 | -1.62599 | -1.64395 | 213 |
| MCE eps_s unemployment | +0.845474 | +1.07627 | +0.998863 | +1.09533 | +1.10488 | 221 |
| MCE eps_s consumption | -0.375234 | -0.484124 | -0.448287 | -0.49571 | -0.497552 | 214 |
| MCE eps_s CPI y/y | -0.844418 | -0.919432 | -0.886973 | -0.920243 | -0.930483 | 224 |
| R0 eps_wdr imports @160 | +0.285065 | +0.284856 | +0.284913 | +0.284847 | +0.284838 | 99 |
| R0 eps_i imports trough | -0.398464 | -0.434477 | -0.424321 | -0.435794 | -0.437337 | 114 |
| R0 eps_i GDP trough | -0.33651 | -0.338687 | -0.339032 | -0.336165 | -0.337073 | 107 |
| MCE eps_i imports | -0.311162 | -0.34657 | -0.33458 | -0.34805 | -0.350216 | 316 |
| MCE eps_i GDP | -0.332627 | -0.346637 | -0.343513 | -0.345144 | -0.347135 | 309 |
| R0 eps_g imports; GDP | +1.01189; +1.23347 | +1.1581; +1.23998 | +1.1101; +1.23358 | +1.18286; +1.23048 | — | 129; 122 |
| MCE eps_g imports; GDP | +0.744624; +1.17811 | +0.885989; +1.18307 | +0.831939; +1.17751 | +0.906757; +1.17416 | — | 332; 325 |
| R0 / MCE eps_tot_perm unemployment | +0.0998256 / +0.0714071 | +0.123716 / +0.124367 | +0.117728 / +0.106809 | +0.128076 / +0.133776 | — | 145 / 349 |
| R0 / MCE eps_pQ_nm imports | -0.22516 / -0.149558 | -0.247672 / -0.121348 | -0.240688 / -0.130585 | -0.248192 / -0.124137 | — | 174 / 380 |
| R0 / MCE eps_pQ_nm policy rate | +0.307785 / +0.277374 | +0.3069 / +0.275462 | +0.307319 / +0.276339 | +0.306958 / +0.275707 | — | 179 / 385 |
| R0 / MCE eps_eff_bar policy rate | -0.108742 / -0.0736498 | -0.101829 / -0.0646019 | -0.105054 / -0.0687073 | -0.102377 / -0.0658296 | — | 194 / 401 |
| R0 / MCE eps_pop_bar CPI y/y (peak statistic) | -0.140933 @5 / -0.0973013 @5 | -0.13301 @5 / **+0.0935053 @11** | -0.136815 / +0.0918409 @11 | -0.133669 / +0.0920652 @11 | — | 88 / 288 |

## 2 Clause by clause

### 2a The six adoption clauses (DESIGN.md:71-78), for form (c) at rule A (2022Q1), the only form taken through W1

| clause | verdict | measurement |
|---|---|---|
| 1. The estimate is in the block's own frame, significant against zero, and its t against the replaced value is reported | **PASS** | speed 0.3037049988, t 5.52, t against 0.1515 +2.76 (OE1_probe.txt:142); re-estimated in the pilot by imports.m (OE1_W1_imports_block_report.txt:14). The lag goes back to the ported 0.0804 by R89 (t 1.68 in this form, :17). The step is a levels coefficient, +0.1044 with s.e. 0.0098 as a scale only (OE1_probe.txt:168): its "significance" is not a test, and its case rests on S1 (clause K1). |
| 2. The pilot gate passes; Check RC passes after recalibration | **PASS** | OE1_W1_pilot.log:9916; OE1_W1_rc.txt:1 |
| 3. Converges in R0, MCE and HY; W1, W2 and W3e TRUE | **PASS on R0, MCE and the three walls; HY NOT MEASURED** | W1, W2 and W3e true (OE1_W1_pf_gates.txt:21, :34, :198). The R0 and MCE panels finished (OE1_W1_panel_diff.txt:46). HY was never run; the spec leaves it to the landing battery (OE1_SPEC.md:269; build/OE1/RUNLIST.md, "Not run here"). |
| 4. No R0 long-run row among the 18 arms newly FAILS at Q200; Q400 does not newly drift | **PASS at Tier D; NOT MEASURED on the recalibrated W1 model** | Q200: not passing base 37 -> 37, no row newly not passing (OE1_T1a_lr_diff.txt:1). Q400: 13 -> 13 (OE1_T2a_lr_diff.txt:1). The K8 identity (OE1_W1_identity.log:82-83) makes the Tier D speeds read a full read of (c) before recalibration. The 18-arm read after recalibration is the landing battery's (RUNLIST, "Not run here"). |
| 5. Sign legs on +100 bp: the exchange rate appreciates, unemployment rises, GDP, consumption and CPI fall | **PASS in R0 and MCE; HY NOT MEASURED** | W1 panel, R0: RER -0.867875, unemployment +0.126529, GDP -0.338673, consumption -0.302557, CPI y/y -0.13437 (OE1_W1_panel.csv:121, :115, :107, :108, :118). MCE: -0.869415, +0.222807, -0.346621, -0.31956, -0.203504 (:323, :317, :309, :310, :320). The null has the same signs (OE1_T0_panel.csv:107-121, :309-323). Reading a negative `real_exchange_rate_pct` as an appreciation is [inferred]: the panel leg is 100*s_gap + s_bar (`auspac/probes/m4_prod_sgap_legs_probe.m:271`), and s_gap < 0 is an appreciation (CLAUDE.md). |
| 6. The tests of the rulings it reopens pass | **PASS** | R89/K4: the pilot printed the probe's pair (OE1_W1_imports_block_report.txt:14, :17). R127/K5: +0.2085 % against a bar of 0.5 (OE1_K5.txt:18). R272: no history series is replaced; the step is a dummy in the specification (OE1_SPEC.md:347-349). §1.-1236 D11: "(b) against (c) is the principal's" (OE1_SPEC.md:353-354). That ruling is a reason for FOR THE PRINCIPAL, not a test that fails. |

The same clauses for the alternatives:
- **(c) rule B and (b2).** Clause 1 passes. Rule B's speed is not significant against the value it replaces (+1.57, OE1_probe.txt:145); clause 1 asks only that this t be reported. Clauses 2 and 3 are NOT MEASURED: no W1 read was made, and the cap is spent (6 of 6, OB_session_6.log:30). Clause 4 at Q200 passes (37 -> 37; OE1_T1b_lr_diff.txt:1, OE1_T1c_lr_diff.txt:1). At Q400 it passes for rule B (OE1_T2b_lr_diff.txt:1) and is NOT MEASURED for (b2), because T2 ran only on T2a and T2b (OE1_queue.out:22-24).
- **Clause 5 for rule B and (b2)** is NOT MEASURED on a pilot. The Tier D panels keep the R0 and MCE signs of eps_i GDP and imports (section 1d).

### 2b The spec's own clauses (OE1_SPEC.md section 7)

| clause | verdict | measurement |
|---|---|---|
| K1, S1 on rule A against rule A's own values | **FOR THE PRINCIPAL** | -4.00 lies between 5 % (-4.09) and 10 % (-3.80). Rule B passes at 5 % against its own value (-5.02 against -4.47), so the two rules disagree at 5 %, and that also sends (c) to the principal (OE1_probe.txt:196). |
| K2, S3 at rule A and the planted-step control at 80 % | **FAIL** | S3 passes at -0.04. Power is 0.333 against the bar of 0.80 (OE1_probe.txt:193, :197). The test has little power at this sample and this noise scale, so K1's "between 5 % and 10 %" is weak evidence either way. The noise scale (s.d. 0.02225) was the probe's choice, because the spec did not fix it, and it is disclosed (:192). |
| K3, (b) is a fallback, for the principal only | **APPLIED** | (b2) passes S1 (-3.34 against -2.99), so (b1) is not offered (OE1_probe.txt:199). |
| K4, R89 as coded | **PASS** | No pair was typed by hand: T1a to T1c read the token (OE1_asserts.txt:9, :15, :21), and the pilot re-estimated the same pair (OE1_W1.out:5-6). |
| K5, R127's no-shock GDP bar of 0.5 % to Q40 | **PASS** | +0.2085 % at Q15 (OE1_K5.txt:17-18). Reported with it: imports -0.7379 % at Q15 (OE1_K5.txt:17), TB gap +0.2140 pp at Q16 (OE1_K5.txt:12). The spec's inferred shape ("about +0.15 % of GDP ... gone by Q20", OE1_SPEC.md:176-177) is not what was measured: the difference is still +0.1634 % at Q20 and +0.0163 % at Q40 (OE1_K5.txt:13, :16). The likely cause is the recalibrated YUP ([inferred]). |
| K6, no host intercept and no trend | **PASS** | Neither is in the joint diff (OE1_W1_joint_diff.txt:1-21). The intercept stays at +0.00674 (t 3.35) under (c) (OE1_probe.txt:174), reported and not acted on. |
| K7, a sign change on a path (30 cells, R0 and MCE) | **PASS** for T1a, T1b and T1c | kills=0 (OE1_K7.txt:35, :69, :103). The nearest cell is R0 eps_i imports C8 -0.0520 -> +0.0022 (T1a, :6), which sits inside the spec's predicted -0.01..+0.015 (OE1_SPEC.md:260-261). |
| K8, the identity before recalibration | **PASS** | daf -0.089367883297 against expected -0.089367883297, diff 1.11e-16; others max 0.00e+00; launch gap unchanged; fail=none (OE1_W1_identity.log:82-83) |
| K9, the break date with the last 4 quarters dropped | **PASS** | It moved 0 quarters (OE1_probe.txt:198). |
| K10, the date set | **FIRES** | S3 fails at 2022Q3, 2023Q1, 2023Q2, 2023Q3 and 2023Q4. The R89 form flips: the lag is held at three dates and adopted at seven. Two dates fall in the launch window (OE1_probe.txt:164). It would still FIRE on the 8 dates outside the window (:165), so amendment 11.1 does not decide the verdict. |
| Control: the null | **PASS** | 0 sign, 0 move, 18 arms, ABSENT 36 (OE1_asserts.txt:3-5) |
| Control: the planted RVT6 pair | **PASS** | x 1.656 and x 1.373, inside 1.4..1.7 and 1.25..1.5 (OE1_K7.txt:139). The bands of section 5 therefore stand. |
| Control: the placebo | **HOLDS** | OE1_probe.txt:191 |
| Control: the self-check | **PASS** | OE1_probe.txt:17 |

### 2c Section 5 predictions against the rule-A pair (T1a); the (b2) pair is in section 1d

In band:
- **R0 eps_s:** imports +3.26098 (predicted +2.9..+3.5); GDP -1.54997 (predicted -1.45..-1.70); unemployment +0.65486 (+0.62..+0.72); consumption -0.419979 (-0.40..-0.48).
- **R0 NFA at Q200:** eps_s -2.114370 (predicted -1.95..-2.35; OE1_T1a_lr_report.txt:517); eps_i +0.476498 (predicted +0.40..+0.55; :427).
- **MCE eps_s:** imports +3.11285 (+2.8..+3.3); GDP -1.57811 (-1.50..-1.75); unemployment +1.07627 (+0.98..+1.15); consumption -0.484124 (-0.48..-0.58).
- **eps_wdr:** GDP at Q4 is R0 +0.0334 and MCE +0.0379 (OE1_K7.txt:15, :30; predicted +0.032..+0.040 and +0.036..+0.045). R0 imports at Q160 +0.284856 (+0.27..+0.30). eps_wdr_perm NFA at Q200 goes +1.604374 -> +1.582728, inside the predicted 0.15 of the null (OE1_T0_lr_report.txt:793, OE1_T1a_lr_report.txt:793).
- **eps_i:** imports R0 -0.434477 and MCE -0.34657; GDP R0 -0.338687 and MCE -0.346637. All are in band.
- **eps_g:** imports R0 +1.1581 and MCE +0.885989; GDP R0 +1.23998 and MCE +1.18307. All are in band.
- **eps_tot_perm unemployment:** R0 +23.9 % (band 20..35 %), MCE +74.2 % (band 50..80 %) [computed].
- **eps_pQ_nm imports:** R0 +10.0 % larger (band 5..20 %), MCE -18.9 % (band 15..30 % smaller) [computed]. Policy rate is within 15 % in both regimes.
- **eps_eff_bar:** MCE policy rate -12.3 % (band 5..20 % smaller) [computed]. The other cells are within 15 %.
- **eps_pop_bar:** R0 cells within 15 %.

Outside band (reported, not a kill):
- R0 eps_s CPI y/y -0.786031 against the predicted -0.80..-0.88.
- MCE eps_s CPI y/y -0.919432 against -0.95..-1.02.
- MCE eps_pop_bar CPI y/y. Its peak statistic flips from -0.0973 @Q5 to +0.0935 @Q11 (OE1_T1a_panel.csv:288). On the path, the early trough shrinks (Q4 -0.0902 -> -0.0824, -8.6 % [computed], inside the 5..18 % band), and the later positive hump, already present in the null (Q12 +0.0869), becomes the peak (OE1_T0_paths.txt:287, OE1_T1a_paths.txt:287).
- "No cell flagged" for eps_c and eps_ustar was wrong. MCE eps_c government consumption flips sign at ±0.0060 (OE1_T1a.out:8). MCE eps_ustar/A CPI y/y moves -0.1349 -> -0.1211 and its i10y flips sign (OE1_T1a.out:29-30).
- MCE eps_wdr imports at Q160: NOT MEASURED, because MCE runs at T=100.

Peak-statistic flips. All 8 SIGN flags in T1a are of this kind (OE1_T1a.out:8, 13, 14, 23, 30, 46, 50, 51), and K7 passes:
- Predicted and seen: MCE eps_tot_perm CPI y/y.
- Predicted and not seen: MCE eps_wdr CPI and R0 eps_wdr policy rate.
- Not predicted: R0 eps_tot_perm CPI y/y; R0 eps_wdr dwellings; MCE eps_pop_bar CPI and i10y; MCE eps_ustar/A i10y; MCE eps_c government consumption.
- **R0 eps_wdr GDP: +0.0397 @Q4 -> -0.0360 @Q90.** The null already has a negative long tail (Q80 -0.0356, OE1_T0_paths.txt:91). The candidate's early peak shrinks (Q4 +0.0334, OE1_T1a_paths.txt:91) below that tail, so the flip is a peak-statistic flip and the path does not change sign.

### 2d Comparison ranges (warnings; disclosed, not tuned; OE2 reads the price elasticity that produces them)

| cell | range (OE1_SPEC.md) | null | (c)A | (c)B | (b2) |
|---|---|---|---|---|---|
| R0 eps_s imports peak % | at most 1.2 (:235) | +2.10106 (already outside) | +3.26098 (2.06 over [computed]) | +2.83109 | +3.40327 |
| R0 eps_s GDP trough % | -1.42..-0.3 (:236) | -1.16605 (inside) | -1.54997 (**leaves**, 0.13 beyond [computed]) | -1.4284 (leaves, 0.0084 beyond [computed]) | -1.60048 (leaves, 0.18 beyond [computed]) |
| R0 eps_wdr GDP at Q4 % | from 0.105 (:240) | +0.0397 | +0.0334 | +0.0358 | +0.0323 |

(Q4 values: OE1_K7.txt:15, :83, :49.) The mechanism is the import price elasticity, -0.79 (au_gamma_m_ne_w -0.7935240865, OE1_probe.txt:4), meeting an EC speed about twice as fast.

### 2e The amendments made during the run (QUEUE.md section 8) and before it

- **R1-1 to R1-8** (QUEUE.md:515-522) touch no OE1 tool and no OE1 read. R1-6 fixed a false stop in OE2's FRESH grep only. None of them changes what an OE1 read can show.
- **Spec 11.1** (S2d report mode, and an in-window date makes K10 fire). It was made before P1 ran. It does not decide the verdict, because K10 fires on the outside-window dates alone (OE1_probe.txt:165).
- **Spec 11.2** (the temp-file location) has no effect on any number.
- **The coder's reading "K2 fail downgrades a CANDIDATE to FOR_THE_PRINCIPAL"** (build/OE1/RUNLIST.md:104). The spec says only that (c) "also needs" K2 (OE1_SPEC.md:303). Read strictly, K2's failure makes (c) ineligible as a provisional candidate. That changes nothing here, because K10 already forbids provisional adoption.
- No OE1 file was moved to `evidence/superseded/` (checked with `find`).

## 3 Verdict per candidate

| candidate | verdict | deciding line |
|---|---|---|
| (c) rule A: step from 2022Q1 (+0.1044), speed 0.3037, lag 0.0804 | **FOR THE PRINCIPAL** | `K10: FIRES s3_fail=2022Q3,2023Q1,2023Q2,2023Q3,2023Q4 ...` (OE1_probe.txt:164), with K1 between 5 % and 10 % (:196) and K2 FAIL (:197). Every wall and every measured adoption clause passes (section 2a). |
| (c) rule B: step from 2023Q2 (+0.0997), speed 0.2297, lag 0.1369 | **FOR THE PRINCIPAL** (one of K10's side-by-side options; its walls are NOT MEASURED) | S3 t -2.69 at its own date, and the date sits on the search boundary (OE1_probe.txt:161, :153). No W1 read was made, and the cap is spent (OB_session_6.log:30). |
| (b2): constant and ECM to 2019Q4, speed 0.2986, lag 0.1544 | **FOR THE PRINCIPAL** (K3; the register reads the sample cut as conflicting with R272) | `K3: (b2) ... pass; (b) is a fallback, FOR THE PRINCIPAL only` (OE1_probe.txt:199). Walls NOT MEASURED. |
| (b1): constant on the full sample, ECM to 2019Q4 | **NOT ADOPTED** (not offered) | `(b1) is not offered if (b2) passes` (OE1_probe.txt:199) |
| (a) keep the record: 0.1515, 0.1455, no step | **FOR THE PRINCIPAL** (the default while no form is ruled) | The shipped gap fails S1 even at 10 % (-2.52 against -2.64, OE1_probe.txt:26), and S3 on the shipped target gives -4.74 (:149). |
| host intercept, linear trend in the target, free index elasticity | **NOT ADOPTED** | K6 (OE1_SPEC.md:310). The unit elasticity is the principal's ruling of 2026-08-20 and was read only (OE1_probe.txt:181, :183). |
| the RVT6 pair (0.3278, 0.0971) | **NOT ADOPTED** (a control, not a candidate) | `K7 T1d: PASS ... (CONTROL: not scored)` (OE1_K7.txt:137) |

**The principal's choice.** Section 7 K1/K10, §1.-1236 D11 and QUEUE.md:18-20 all name it. Each option with what it measures:

1. **(c) rule A, step from 2022Q1. The only form with walls.**
   - Data:
     - gap ADF -4.00, between rule A's 5 % (-4.09) and 10 % (-3.80);
     - the test's power here is 0.333;
     - speed 0.3037 (t 5.52; +2.76 against 0.1515);
     - S3 -0.04 at its date;
     - K9 stable;
     - raw launch gap -0.0291 against -0.1184.
   - Fragility (K10):
     - speed 0.2167 to 0.3343 across 2021Q3..2023Q4;
     - the lag is held at 0.0804 up to 2022Q1 and adopted (0.1252 to 0.1412) from 2022Q2 (OE1_probe.txt:154-164);
     - S3 fails from 2022Q3 on.
   - Model, Tier D:
     - R0 eps_s imports +3.26 and GDP -1.55, which leaves the GDP comparison range;
     - K7 0 kills;
     - Q200 37 -> 37, Q400 13 -> 13.
   - W1:
     - pilot PASS, K8 PASS, Check RC PASS;
     - K5 +0.2085 %;
     - W1, W2 and W3e true;
     - AU_PQ_NM's W3e headroom falls from 1.322e-06 to 1.111e-06 [computed from 9.531e-06 less 8.209e-06 and 8.420e-06].
2. **(c) rule B, step from 2023Q2.**
   - Data: ADF -5.02 passes its own 5 %, but the date is the last one the search allows, and S3 fails at -2.69.
   - Pair: speed 0.2297 (+1.57 against 0.1515, not significant against the value it replaces); lag 0.1369.
   - Tier D:
     - R0 eps_s imports +2.83 and GDP -1.43, just outside the GDP range;
     - K7 0 kills;
     - Q200 37 -> 37, Q400 13 -> 13.
   - **No walls.** Landing it would need a W1 read in a new programme or at LAND.
3. **(b2), sample cut at 2019Q4.**
   - Data: gap ADF -3.34 passes at 5 % to 2019Q4; speed 0.2986 (+2.55); lag 0.1544 (t 1.97, on the line).
   - Raw launch gap -0.1317, and the intercept stays at +0.00672.
   - Tier D:
     - R0 eps_s imports +3.40 and GDP -1.60, furthest outside;
     - K7 0 kills;
     - Q200 37 -> 37; **Q400 NOT MEASURED**.
   - **No walls.** The register reads it as conflicting with R272.
4. **Keep the record (a).**
   - The gap is not stationary at 10 % on the full sample, and there is no error correction left after 2019 (S3 -4.74).
   - Cells as the null: R0 eps_s imports +2.10, GDP -1.17.
   - Walls as RDRL1.

## 4 What LAND must carry

**Under the present verdict: nothing for OE1.** Form (c) is FOR THE PRINCIPAL and is not landed provisionally (QUEUE.md:18-20, :448), so the
imports block stays as it is (0.1515060431, 0.1454836544, constant -0.5089133768).

**If the principal rules (c) rule A:**
- Run `python3 build/OE1/apply_OE1c.py <live root> --date 2022Q1` (QUEUE.md:448; RUNLIST.md:226). The date is P1's dateA (OE1_probe.txt:202), never typed. Then run the pilot, which re-fits the speeds by R89. Then `apply_OE1c.py <live root> --post`.
- The pilot must reproduce the W1 values to the printed digits, read from imports.m's report and not typed (K4):
  - au_ecm_pac_m 0.3037049987822274
  - au_m_pac_L1 0.0804
  - au_imp_tar_const -0.5239472263471677
  - au_imp_tar_shift 0.104401732823588 (OE1_W1.out:5)
- Before recalibration, re-run `oe1_identity.m` (K8) on the live tree. Then run `run_unconditional.sh` and Check RC.
- The landing battery owes:
  - HY;
  - the 18-arm read on the recalibrated model;
  - the examples;
  - Check I counts;
  - `param_shadow_pin.txt` and `coverage_map_pin.txt` (a new exogenous `AU_M_SHIFT` and a new parameter `au_imp_tar_shift`);
  - the provenance tag for `au_imp_tar_shift` (Check V);
  - `make_provenance_table.py` with `--check` only (RUNLIST "Not run here"; memory 11-06).
- OE2.M becomes live and goes to its own adjudication (section 5).

**If the principal rules (c) rule B or (b2):**
- Run `apply_OE1c.py <root> --date 2023Q2`, or `build/OE1/apply_OE1b.py <root>` (OE1_SPEC.md:405).
- Neither has a W1 read. A workspace pilot with walls, K8 or its (b) analogue, Check RC and K5 is owed before any landing. (b2) also needs a Q400 read.

**Disclosures owed in every case:**
- The shipped import gap is not stationary on the full sample (ADF -2.52 against 10 % -2.64), and the speed is unstable after 2019 (S3 -4.74).
- The host intercept, +0.00631 (t 2.94), is reported and not acted on. Of it, 0.00196 [computed: +0.00631 less +0.00435] is the AU_G_IAD/au_g_m seam (seam read +0.00435, t 2.03; OE1_probe.txt:171, :176). OE2 owns the short-run relative-price remedy.
- K2: the stationarity test has 0.333 power here, at a noise scale the probe chose.
- Rule B's minimum sits on the search boundary, 2023Q2 (QUEUE.md:196).
- Two dates of the set lie inside the window, 2023Q3 and 2023Q4.
- T1b's pair is rule B's (0.2297, 0.1369), not the spec's 2022Q3 pair (0.2566, 0.1311). The section-5 scaling for rule B is void (OE1_SPEC.md:458-460).
- The rule-B pair was not taken through W1 (RUNLIST.md, "The rule-B pair is not taken through W1").
- If (c) lands, also disclose:
  - the comparison-range exits of section 2d with their mechanism;
  - the K5 shape (still +0.16 % of GDP at Q20);
  - the narrower AU_PQ_NM W3e headroom.

## 5 Dependencies on other rows

- **I-1, BV lands first** (QUEUE.md:360-367). Every OE1 Tier D and W1 number is on b7e77fdc54fb. If BV is adopted, the cells, K7 and the section-5 bands are on a superseded record, and batch OE's light battery is the only read on the BV record. The imports block reads no belief state (QUEUE.md:403-404), so OE1's estimates (the probe and the pairs) do not move with BV. Its cells do.
- **I-6, OE2.M is CONDITIONAL_OE1.**
  - It is FOR THE PRINCIPAL with (c) (OB_session_1.log:249-250; OB_session_4.log:47-48).
  - OE2's D2A used OE1's rule-A pair (OB_session_4.log:47, :55).
  - D2B, with OE2.M's slopes on that pair, moved Q200 not passing from 37 to 40 (OB_session_4.log:65). That is OE2's read to adjudicate.
  - OE2-W1 ran rows T on the record imports form, with no OE1 edit (OB_session_5.log:13; no "OE1" in `OE2W1_w1.log`). So (c) together with OE2.T is unread.
  - OE1's date assert holds at OE2.M's slopes (OB_session_1.log:248).
- **I-7, the W3e margin.** Under (c), AU_PQ_NM's E(L2) is 8.420e-06 against the floor 9.531e-06 (OE1_W1_pf_gates.txt:187). BV3-W2, OE2.P and BV's re-mint all share that headroom. Changes that pass alone are not shown to pass together.
- **I-10, the nulls.** OE1-T0 and OE1-T2null are also OE2's D0 and Q4N (OB_session_4.log:51, :60). T0 passed its control (OE1_asserts.txt:3), so OE2's D1 control is not voided by OE1.
- **I-5.** OE1 does not touch `au_theta_feer` or `au_em_a`. No dependency.

## 6 What I could not determine

- HY convergence and HY sign legs for any OE1 form: never run (clause 3 and clause 5, HY part).
- The 18-arm long-run read and Q400 read on the recalibrated W1 model. Only the Tier D reads before recalibration exist; recalibration moved YUP from -0.0122036666777 to -0.0122910137841 (OE1_W1.out:1; OE1_W1_rc.txt:1).
- The walls, K8, Check RC and K5 for rule B and for (b2). The (b2) Q400 read.
- The MCE eps_wdr imports cell at Q160 [not found: MCE runs at T=100].
- Whether K2's power would reach 0.80 at a different, defensible noise scale. Only the probe's scale, the rule-A gap's own at 0.83, was run.
- What caused the 2022 level shift in imports (OE1_SPEC.md:418). It bears on whether a permanent step is the right object.
- The record's class-table cells (OE1_SPEC.md section 5's "record" column) were not re-read. Every comparison here is against the T0 null, which matches the record panel exactly (0 sign, 0 move; OE1_queue.out:17).

## Revision (2026-12-04, after the verifier's STOP)

Each failure was checked against the evidence. All five were correct, and every fix is made in place.
- **Section 1c, K8 row.** The identity numbers are at OE1_W1_identity.log:82 (the (i)/(ii)/(iii) line) and :83 (`OE1 IDENTITY: PASS ... fail=none`), and also at OE1_W1.out:10. Lines 19-20 are the AU_M and AU_G add-factor lines. The citation now reads :82-83 and OE1_W1.out:10.
- **Section 2b, K8.** `fail=none` is at OE1_W1_identity.log:83, not :20. The citation is now :82-83, and the row now carries the identity numbers.
- **Section 2a, clause 4.** The K8 citation is now OE1_W1_identity.log:82-83.
- **Section 1c, post-check.** Line 10 is a Java warning. The 200-quarter statement is at OE1_W1_identity.log:73, and OE1_W1_post.txt:1 does not state it. The post-check row now quotes only what OE1_W1_post.txt:1 and OE1_W1.out:9 say. A separate row cites :73 for AU_M_SHIFT being 1 on all 200 projection quarters.
- **Header contract.** The seam share in section 4 is now 0.00196, marked [computed: +0.00631 less +0.00435]. The earlier "0.0020" was rounded and unmarked, and the only 0.0020 in the probe (OE1_probe.txt:186) is a different quantity, the 12-quarter mean of the gap. In section 2d, the (c)B 0.0084 and (b2) 0.18 distances beyond -1.42 (OE1_SPEC.md:236) are now marked [computed].
- **Found during the re-check, not flagged by the verifier.** Section 3 gave the adopted lag across the date set as "about 0.13 to 0.14". OE1_probe.txt:157-163 gives 0.1252 to 0.1412, so the text now quotes those values with their citation.

Rejected: nothing. No verdict changes. As the verifier also found, every verdict follows from DESIGN.md:71-77 and OE1_SPEC.md section 7.
