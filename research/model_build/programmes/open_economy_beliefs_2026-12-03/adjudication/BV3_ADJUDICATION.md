<!-- record model-sha1: b7e77fdc54fb9b326ed715d153d72bcaef8b8f2a (light RDRL1) | read base: BV2 (row BV, set A) workspace joint 0fec66756a3e | written: 2026-12-04 | programme OB (register §1.-1238), WF-2 -->
# BV3 adjudication: native PAC speeds, host by host, read on the BV2 base (set A)

Row spec: `specs/BV3_SPEC.md`. Run queue: `runs/QUEUE.md`. Every path below without a folder is in `evidence/`. Numbers are copied from
the file and line cited. Where I did arithmetic on copied numbers, the text says so (`[my arithmetic]`). Files in `evidence/superseded/`
are not used as measurements.

**Headline.**
- **Business investment** at 0.08 (form K): **ADOPT**, PROVISIONAL. It is conditional on row BV (set A) being adopted, and it leaves HY,
  Check RC and recalibration to the landing.
- **Price** at 0.023786: **NOT ADOPTED**. WALL W3e is false, and nine Q200 rows newly FAIL.
- **Consumption** at 0.05: **NOT READ**. The read was owed but dropped by the cap, so 0.12 stays.
- **Hours** form K: **FOR THE PRINCIPAL**. The two samples' 95 % sets do not overlap.
- **Hours** form S, **dwellings** and **mining**: **NOT ADOPTED**. No read was owed, and the carried values stay.

## 1 Digest

### 1.1 Base and controls

| item | value | source |
|---|---|---|
| BV3 base chosen | `bv2 A` | `OB_bv3_base.txt:1` |
| BV base check, set A | `BV BASE CHECK A: ELIGIBLE` | `OB_session_3.log:84` |
| N2: B0's pilot returns BV's R7 joint | 0fec66756a3e byte for byte: PASS | `BV3_B0_n2.txt:1`; `BV3_base_joint_hash.txt:1` = `BV_A_ws_joint.sha:1` |
| B0 against the record | 222 changed lines; panel 0 sign, 1 move | `OB_session_3.log:115-116` |
| Base walls | W1 true, W2 true, W3e true | `BV3_base_pf_gates.txt:21`, `:34`, `:198` |
| Base W3e `AU_PQ_NM` | ec 0.0500, rho1 1.00000, E(L2) 8.146e-06, SMALL | `BV3_base_pf_gates.txt:187` |
| Base W3e `AU_IB_NM` | ec 0.0700, rho1 0.96354, E(L2) 1.161e-06, PASS | `BV3_base_pf_gates.txt:181` |
| Base Q200 not passing (lr_diff convention) | 37 | `BV3_W1_digest.txt:35` |
| Workspace-pilot cap | 6 of 6 used: BV_A, OE1_W1, OE2W1, BV3_B0, BV3_W1, BV3_W2 | `OB_session_6.log:30` |
| W3 consumption | `DROPPED by the cap: 6 of 6 used` | `OB_session_6.log:31` |

### 1.2 P2 profiles on the BV2 base (form K)

The adoption statistic is the DUMMIES fit. The FULL fit is printed beside it.

| host | DUMMIES: opt, 95 % set | LR(0.002) | LR(carried) | t-equiv | FULL: opt, 95 % set | source |
|---|---|---|---|---|---|---|
| consumption | 0.050, 0.020..0.070 | 13.84 | 26.45 (0.12) | -5.14 | 0.120, 0.070..0.190 | `BV3_P2_bv2_consumption.txt:63`, `:56` |
| consumption, 2008Q4 step (sensitivity) | 0.090, 0.070..0.120 | 34.55 | 3.73 | -1.93 | 0.160, 0.090..0.230 | `BV3_P2_bv2_consumption.txt:65`, `:58` |
| business investment | 0.080, 0.020..0.150 | 4.77 | 0.13 (0.07) | +0.36 | 0.090, 0.020..0.160 (LR0 6.88) | `BV3_P2_bv2_binv.txt:65`, `:61` |
| price | 0.020, 0.010..0.040 | 20.31 | 6.23 (0.05) | -2.50 | 0.030, 0.020..0.040 | `BV3_P2_bv2_price.txt:30`, `:26` |
| dwellings, const + trend | 0.140, 0.080..0.210; trend t -4.00 | 14.51 | 0.01 (0.15) | -0.08 | 0.140, 0.080..0.210; trend t -4.37 | `BV3_P2_bv2_dwelling.txt:66-67`, `:59-60` |
| hours | 0.120, 0.010..0.220 | 7.86 | 12.12 (0.30) | -3.48 | **0.400, 0.250..0.500** (LR0 32.69, LR(0.30) 1.53, t-equiv +1.24) | `BV3_P2_bv2_hours.txt:28`, `:24` |
| mining | 0.020, 0.002..0.050 (grid edge) | 1.40 | 0.22 (0.03) | -0.47 | 0.020, 0.002..0.050 | `BV3_P2_bv2_mining.txt:63`, `:59` |

### 1.3 P2 form S and block NLS on the BV2 base

| host | member | FULL value (t) | ex-2020-21 value (t) | source |
|---|---|---|---|---|
| hours | speed | +0.162844 (t +1.5758) | +0.063896 (t +1.8039) | `BV3_P2_bv2_hours.txt:5`, `:10` |
| hours | L1 | +0.309410 (t +2.3919) | +0.270774 (t +2.4571) | `BV3_P2_bv2_hours.txt:7`, `:11` |
| hours | dy | +1.830207 (t +3.0514) | +0.474989 (t +2.8189) | `BV3_P2_bv2_hours.txt:9`, `:12` |
| business investment | speed, L1, df | +0.051964 (t +1.9227); -0.176944 (t -2.0697); +0.788483 (t +3.3114) | — | `BV3_P2_bv2_binv.txt:5`, `:7`, `:9` |
| price | speed, L1, ULC | +0.023786 (t +2.7221); +0.624425 (t +11.0770); +0.012984 (t +0.6574) | — | `BV3_P2_bv2_price.txt:7`, `:9`, `:11` |
| dwellings | speed, L1 | +0.064726 (t +1.5832); +0.220883 (t +3.1571) | — | `BV3_P2_bv2_dwelling.txt:5`, `:7` |
| mining | speed, L1 | +0.000000 (t +0.0000); +0.071145 (t +0.9886) | — | `BV3_P2_bv2_mining.txt:5`, `:7` |
| block NLS speed, t vs compiled | binv -0.67; price -3.00; hours -1.33; dwellings -2.09 | | | `BV3_P1P2_bv2.txt:5`, `:17`, `:14`, `:8` |

### 1.4 Self-checks and candidate assertions

| item | value | source |
|---|---|---|
| P2 self-checks (C-N, C-MC, C-H, C-R, C-V, C-P) | PASS for all six hosts | `OB_session_3.log:89-94`; e.g. `BV3_P2_bv2_price.txt:15` (C-P) |
| P2 token | `BV3 P2: DONE (6 hosts ...)` | `OB_session_3.log:95` |
| MC14 at binv 0.08 | ratio 0.6047 in (0.4, 1), OK | `BV3_P2_bv2_binv.txt:22` |
| MC14 at binv 0.002 and 0.005 | -0.1845 FAIL; 0.3014 FAIL. At 0.010: 0.4633 OK | `BV3_P2_bv2_binv.txt:13-15` |
| MC14 at consumption 0.05 | 0.8133, OK | `BV3_P2_bv2_consumption.txt:14` |
| K3 at the binv candidate | 0.812903r, 0.646428r, 0.209331r-: PASS | `BV3_candidates_bv2.txt:2` |
| K3 at the price candidate | 0.934671r, 0.635905r: PASS | `BV3_candidates_bv2.txt:3` |
| K3 at the consumption candidate | 0.949468r, 0.010532r: PASS | `BV3_candidates_bv2.txt:1` |
| K3 hours at the compiled values | 0.660253c x2, 0.214728c x2; self-check PASS | `BV3_P1P2_bv2.txt:33`, `:38` |

### 1.5 W1 and W2 reads

| item | W1 business investment (0.07 → 0.08) | W2 price (0.05 → 0.023786) |
|---|---|---|
| edit | `BV3_W1_n1.txt:2` | `BV3_W2_n1.txt:2-5`: au_pq_pac_L1 0.5943619034 → 0.5810245297; au_pq_pitar 0.3752315826 → 0.3298224277; au_pq_rer 0.001299961195 → 0.0006184175398 |
| GN correction | 0.08783032192 → 0.07558847844 (`BV3_W1_n1.txt:3`) | 0.0314698 → 0.08964250849 (`BV3_W2_n1.txt:6`) |
| N1 | 21 lines changed, 0 not allowed: PASS (`BV3_W1_digest.txt:8-9`) | 24 lines changed, 0 not allowed: PASS (`BV3_W2_digest.txt:8-9`; allow-list amended by R1-8) |
| C-V | max \|Δh\| 6.620e-03: PASS (`BV3_W1_digest.txt:10-11`) | 2.496e-02: PASS (`BV3_W2_digest.txt:10-11`) |
| pilot | no `PILOT: ABORTED`; `PILOT GATE: ALL PASS` (`BV3_W1_digest.txt:7`; `BV3_W1_pilot_gate.txt:195`) | the same (`BV3_W2_digest.txt:7`; `BV3_W2_pilot_gate.txt:195`) |
| panel | 403 cells, 0 not ok (`BV3_W1_digest.txt:13`); `DEV PANEL: DONE` (`BV3_W1_panel.log:13292`) | 403, 0 not ok (`BV3_W2_digest.txt:13`); `DEV PANEL: DONE` (`BV3_W2_panel.log:19763`) |
| panel diff vs base | 1 sign, 3 move, 3 peak-quarter (`BV3_W1_panel_diff.txt:7`) | 8 sign, 59 move, 34 peak-quarter (`BV3_W2_panel_diff.txt:80`) |
| WALL W1 | true (`BV3_W1_pf_gates.txt:21`) | true (`BV3_W2_pf_gates.txt:21`) |
| WALL W2 | true (`BV3_W1_pf_gates.txt:34`) | true (`BV3_W2_pf_gates.txt:34`) |
| WALL W3e | **true** (`BV3_W1_pf_gates.txt:198`) | **false** (`BV3_W2_pf_gates.txt:198`) |
| W3e `AU_PQ_NM` | ec 0.0500, rho1 1.00000, E(L2) 8.177e-06, SMALL (`BV3_W1_pf_gates.txt:187`) | ec 0.0238, rho1 1.00000, E(L2) **1.352e-05, FAIL** (`BV3_W2_pf_gates.txt:187`) |
| W3e `AU_IB_NM` | ec 0.0800, rho1 0.96423, E(L2) 1.194e-06, PASS (`BV3_W1_pf_gates.txt:181`) | ec 0.0700, E(L2) 2.354e-06, PASS (`BV3_W2_pf_gates.txt:181`) |
| W3e `AU_HH_COR` | E(L2) 1.350e-06, SMALL (`BV3_W1_digest.txt:18`) | E(L2) 8.089e-07, WARN (`BV3_W2_digest.txt:25`) |
| W3e planted controls | WITNESS-NEG, NC4, NC-R all FIRE (`BV3_W1_digest.txt:24-26`) | all FIRE (`BV3_W2_digest.txt:31-33`) |
| Q200 not passing, base → read | **37 → 36**; NEWLY FAIL 0; newly not passing 0 (`BV3_W1_digest.txt:35`) | **37 → 64**; NEWLY FAIL 9; newly not passing 28 (`BV3_W2_digest.txt:42`) |
| Q400 | NEWLY MOVING 0 (`BV3_W1_digest.txt:36`); not passing 13 → 13 [my count, lr_diff convention, over `BV3_base_q400_R0_report.txt` and `BV3_W1_q400_R0_report.txt`] | NEWLY MOVING 0 (`BV3_W2_digest.txt:71`); not passing 13 → 12 [my count] |
| K1 (R378) | does not fire. R0 largest +0.1111 @Q12; min Q1..Q40 -0.0127 against base -0.0112. MCE +0.2080 @Q6; min -0.0104 against base -0.0099 (`BV3_W1_digest.txt:65`, `:68-69`) | does not fire. R0 +0.1090 @Q12; min -0.0171. MCE +0.2037 @Q6; min -0.0174 (`BV3_W2_digest.txt:100`, `:103-104`) |
| clause 5 sign legs, R0 | RER -0.8539, u +0.1111, GDP -0.3289, C -0.2927, CPI y/y -0.1239 (`BV3_W1_digest.txt:70`) | -0.8544, +0.1090, -0.3198, -0.2876, -0.1378 (`BV3_W2_digest.txt:105`) |
| clause 5 sign legs, MCE | -0.8657, +0.2080, -0.3394, -0.3128, -0.1915: PASS (`BV3_W1_digest.txt:71-72`) | -0.8873, +0.2037, -0.3309, -0.2904, -0.1600: PASS (`BV3_W2_digest.txt:106-107`) |
| K6 `AU_PQ_NM` eps_g / eps_c | base +0.500886 / +0.250534; read +0.500147 / +0.250013 (`BV3_W1_digest.txt:51`, `:54`) | read +0.420562 / +0.186067: same sign, ≤ 2x (`BV3_W2_digest.txt:86`, `:89`) |
| K6 `AU_HH_COR` eps_g | +0.001848, PASS HDEP (`BV3_W1_digest.txt:53`) | **+0.013520, FAIL MOVING HDEP** (`BV3_W2_digest.txt:88`) |
| K7 `AU_U_GAP` / `AU_Y_GAP` / `AU_YHAT_NM_DEM` | -0.000175 / +0.000088 / +0.000052, all < 0.010 (`BV3_W1_digest.txt:58-60`) | +0.000467 / +0.000084 / +0.000038, all < 0.010 (`BV3_W2_digest.txt:93-95`) |
| calibration | base and read both STALE on every leg (`BV3_W1_digest.txt:39-48`) | the same (`BV3_W2_digest.txt:74-83`) |

### 1.6 The W1 row that heals, and the panel cells

- The one Q200 row W1 heals is LR3 eps_pQ_nm `AU_KB_NM`: CONVERGING HDEP (+0.000742) → PASS HDEP (+0.000518)
  (`BV3_base_lr_R0_report.txt:680`, `BV3_W1_lr_R0_report.txt:680`; found by my comparison of the two reports).
- Business investment panel, base → W1:

  | arm | R0 | MCE |
  |---|---|---|
  | eps_i | -1.30596 @Q15 → -1.38866 @Q14 | -1.16214 → -1.24502 |
  | eps_tp | -1.67807 @Q17 → -1.79349 @Q16 | -1.44252 → -1.56974 |
  | eps_g | +0.83693 @Q3 → +0.828594 @Q3 | — |

  Sources: `BV3_base_panel.csv:109`, `:154`, `:124`, `:311`, `:359`; `BV3_W1_panel.csv:109`, `:154`, `:124`, `:311`, `:359`.
- W1's one sign cell, MCE eps_c `govt_consumption_pct`, reads +0.0060 @Q15 → -0.0058 @Q51 (`BV3_W1_panel_diff.txt:2`). The base's grid
  path shows a positive lobe of +0.0060 at Q16 and a negative lobe of -0.0051 at Q60 (`BV3_base_paths.txt:200`).

## 2 Clause by clause

### 2.1 Adoption rule (DESIGN.md:71-78)

| clause | W1 business investment 0.08 | W2 price 0.023786 |
|---|---|---|
| 1. Estimate in the block frame, significant against zero; t against the replaced value reported | **PASS.** LR(0.002) 4.77 > 3.84 (`BV3_P2_bv2_binv.txt:65`). Against 0.07: LR 0.13, t-equiv +0.36, so 0.07 is **not rejected** (disclosed). The joint NLS native is +0.051953, t +1.92 in the block report (`BV3_P1P2_bv2.txt:5`; the P2 driver's re-fit prints +0.051964, t +1.9227, `BV3_P2_bv2_binv.txt:5`), so form S fails, but form K is the statistic for a lone speed (spec §2). | **PASS.** LR(0.002) 20.31; LR(0.05) 6.23, t-equiv -2.50 (`BV3_P2_bv2_price.txt:30`). Block NLS t 2.72, t vs compiled -3.00 (`BV3_P1P2_bv2.txt:17`). |
| 2. Pilot gate; Check RC after recalibration | Pilot gate **PASS** (`BV3_W1_pilot_gate.txt:195`; no `PILOT: ABORTED`). Check RC **NOT MEASURED**: a landing test (spec §7.2), and the reads do not recalibrate (QUEUE I-12). | Pilot gate PASS (`BV3_W2_pilot_gate.txt:195`). Check RC NOT MEASURED. |
| 3. Converges R0, MCE, HY; W1, W2, W3e true | R0 and MCE **PASS** (403 cells ok). W1, W2 and W3e **true** (`BV3_W1_pf_gates.txt:21`, `:34`, `:198`). HY **NOT MEASURED** (left to the landing's light battery, spec §7.3). | **FAIL.** `WALL W3e : false` (`BV3_W2_pf_gates.txt:198`), with `AU_PQ_NM` E(L2) 1.352e-05 against the floor 9.531e-06 (`:187`). |
| 4. No R0 long-run row newly FAILS at Q200; Q400 does not newly drift | **PASS.** Q200 not passing 37 → 36, NEWLY FAIL 0, none newly not passing in any form. Q400 NEWLY MOVING 0. | **FAIL.** Q200 not passing 37 → 64, NEWLY FAIL 9 (`BV3_W2_digest.txt:42`, listed in section 2.3 below). Q400 NEWLY MOVING 0. |
| 5. Sign legs on +100 bp in all three regimes | R0 and MCE **PASS**. HY **NOT MEASURED** (landing). | R0 and MCE PASS. HY NOT MEASURED. |
| 6. Tests of reopened rulings | **PASS.** R250: the interval was re-derived as 0.020..0.150 and contains 0.08 (`BV3_candidates_bv2.txt:2`). R499 is a warning, not a test (section 4). | **FAIL.** R425's standing test is W3e (spec §8, K4), and it fails. |

### 2.2 The row's own kill clauses and controls (spec §6, §7)

| clause / control | W1 | W2 | other hosts |
|---|---|---|---|
| N1 (null) | PASS | PASS, after R1-8 (section 2.4) | — |
| N2 (null pilot) | PASS, B0 = R7 joint 0fec66756a3e (`BV3_B0_n2.txt:1`) | (same base) | — |
| C-V (reach) | PASS 6.620e-03 | PASS 2.496e-02 | — |
| PL1 / PL1b (power of the K1 reader) | NOT MEASURED. Both run inside BV3-D0 (`build/BV3/tools/bv3_d0.sh:26`, `:28`), which "runs in stage E's record branch only" (QUEUE :113; also :175 and spec :230 "Record base only"). No `BV3_D0_*` file is in `evidence/`. This conflicts with spec :174, which says PL1b (no MATLAB) is "run always", with STOP if it does not fire: on the BV2 base it did not run (see §6) | NOT MEASURED | — |
| W3e planted controls | FIRE | FIRE | — |
| K1 (R378, relative to base) | PASS (does not fire) | PASS (does not fire) | hours: no read, NOT MEASURED |
| K2 (set coherence) | PASS: form K, lags held | **Deviation.** The pilot re-fit L1 to 0.5810 rather than holding 0.5944 (R1-8). The verdict does not depend on it (section 2.4). | — |
| K3 (host roots) | PASS | PASS | consumption PASS at 0.05 (`BV3_candidates_bv2.txt:1`); hours at 0.12 [not found] |
| K4 (W3e margin, `AU_PQ_NM` and `AU_HH_COR` E(L2) < 9.531e-06) | PASS: 8.177e-06 and 1.350e-06 | **FAIL**: `AU_PQ_NM` 1.352e-05 | — |
| K5 (a sign cell needs a named lobe) | PASS. The one sign cell (govt consumption, MCE eps_c) has two base lobes on the grid, +0.0060 and -0.0051: within 30 % [my arithmetic: 0.0051/0.0060 = 0.85]. It is a lobe swap of a cell of size 0.006 %. | 8 sign cells, not adjudicated: moot after the wall failure | — |
| K6 (level legs) | The legs for price, hours and consumption do not apply to a binv-only read. All printed values pass. | `AU_PQ_NM` legs PASS. The `AU_HH_COR` eps_g leg would FAIL (+0.013520), but it applies to consumption or joint reads only. Clause 4 records it anyway. | — |
| K7 (balanced path) | PASS | PASS | — |
| K8 (joint) | Only one host survives alone, so W1 is the joint read and W5 is not owed (spec §9: "If only one host survives, its solo read is the joint read") | — | — |

### 2.3 W2's Q200 rows

The nine NEWLY FAIL rows (`BV3_W2_digest.txt:42`), with values at T:

| arm, object | base | read | source |
|---|---|---|---|
| eps_g `AU_HH_COR` | +0.001840 | +0.013520 | `:43` |
| eps_g `AU_IB` | -0.004136 | -0.012945 | `:44` |
| eps_pQ_nm `AU_HH_COR` | +0.006818 | +0.011331 | `:52` |
| eps_pQ_nm `AU_RW_L` | -0.001746 | -0.010362 | `:58` |
| eps_pQ_nm real_wage | -0.001804 | -0.012224 | `:59` |
| eps_pibar_au `AU_M` | +0.001684 | +0.012792 | `:62` |
| eps_s `AU_HH_COR` | -0.009821 | -0.011580 | `:64` |
| eps_s `AU_RW_L` | +0.005495 | +0.010992 | `:65` |
| eps_s real_wage | +0.008343 | +0.013224 | `:66` |

Every row newly not passing in any form (28) is in `BV3_W2_digest.txt:43-70`. The 19 that are not in the table above are newly MOVING or
CONVERGING, not FAIL:

| arm | objects |
|---|---|
| eps_g | `AU_IH`, `AU_K`, `AU_RW_L`, real_wage |
| eps_i | `AU_IB`, `AU_K`, real_wage |
| eps_pQ_nm | `AU_IB`, `AU_IH`, `AU_K`, `AU_M`, `AU_Q_NMK_L` |
| eps_pibar_au | `AU_HH_COR`, `AU_IH`, `AU_YER` |
| eps_tp | `AU_G`, `AU_HH_COR`, `AU_Q_NMK_L`, real_wage |

The real-wage rows (eps_pQ_nm and eps_s) are the risk spec §5.2 named for this host.

### 2.4 The rows that were not read, the predictions, and the run-time amendments

**Hosts with no read**, judged by the candidate rule (spec §2):

| host | rule | measurement | verdict |
|---|---|---|---|
| consumption | read owed iff significant AND LR(0.12) > 3.84 | LR0 13.84, LR(0.12) 26.45. OWED | **NOT MEASURED**: dropped by the cap (`OB_session_6.log:31`) |
| dwellings | read owed iff significant AND LR(0.15) > 3.84 AND trend \|t\| ≥ 1.96 | LR0 14.51, **LR(0.15) 0.01**, trend t -4.00 | the condition fails, so no read (`BV3_candidates_bv2.txt:4`) |
| dwellings, C-D | expected: optimum within 0.01 of 0.15, and 0.15 inside the set | 0.140; set 0.080..0.210 | met |
| hours, form K | read owed iff significant AND LR(0.30) > 3.84 on the DUMMIES fit, unless the two sets do not overlap | DUMMIES: LR0 7.86, LR(0.30) 12.12. FULL set 0.250..0.500 and DUMMIES set 0.010..0.220 do not overlap | **FOR THE PRINCIPAL** by spec §4: "If the two 95 % sets do not overlap the host is FOR THE PRINCIPAL, not a candidate" |
| hours, form S | every \|t\| ≥ 1.96 and speed > 0 | speed t +1.5758 (FULL), +1.8039 (ex 2020-21) | **FAILS** (`BV3_candidates_bv2.txt:6`) |
| mining, C-D | 0.03 inside the set; FOR THE PRINCIPAL only if significant AND LR(0.03) > 3.84 | LR0 1.40 (not significant), LR(0.03) 0.22, set 0.002..0.050 | met; not FOR THE PRINCIPAL |

**Predictions against measurement.** Spec §5.5 voids every number band on a re-minted base; only the directions carry over.

| prediction | measurement | judgement |
|---|---|---|
| Business investment's form K value about 0.04 to 0.05 (§5.1, record) | 0.080 | a miss, but void as a number by §5.5. The speed rose, so the carried direction ("slower = smaller, later") applies in reverse. |
| The reverse direction for business investment: faster = larger, earlier | eps_i R0 -1.306 @Q15 → -1.389 @Q14; eps_tp R0 -1.678 @Q17 → -1.793 @Q16 | consistent |
| W3e `AU_IB_NM` stays PASS | PASS | hit |
| W3e FAIL for price (§5.2; band 1.25e-5..1.50e-5 on the record, void here) | 1.352e-05 | hit, and inside the void band |
| Price: a larger cost-push consumption trough (§5.5) | eps_pQ_nm consumption R0 -0.2744 → -0.4750; MCE -0.3403 → -0.5221 (`BV3_W2_panel_diff.txt:51`, `:16`) | consistent |

**Run-time amendments (QUEUE.md §8) and what each can change.**
- **R1-4** makes P2 re-evaluate `pe_eval_names()` and `AU_HH_TARGET` on the data base, as `auspac_baseline.m:114` does. It was made
  before the P2 run whose numbers are used: the earlier P2 logs are in `superseded/`. The profile now reads the target the model simulates,
  and C-R reproduces the baseline's own inverted residual to about 1e-17 on every host. Every profile carries it ("max change 2.500e-02 at
  2022Q2", e.g. `BV3_P2_bv2_binv.txt:53`).
  - It changes what P2 can show only in that the profiles are on the model's target, not on `dbase_updated.mat`'s. That is the frame the
    pilot builds.
  - It cannot favour a verdict: it was fixed on a C-R STOP, before any profile was read.
  - The finding is owed as a disclosure (section 4).
- **R1-5** replays the pilot prefix for the price host. C-P PASS (`BV3_P2_bv2_price.txt:15`). It changes nothing.
- **R1-8** puts `au_pq_pac_L1` on W2's N1 allow-list. The stopped run is in `superseded/20261204_R1-8_W2/`, and W2 was re-run whole.
  - It changes the OBJECT read. Spec K2 allowed 0.023786 only "with the shipped lag". The pilot re-fits L1 conditional on the speed
    (0.5944 → 0.5810), so W2 measured (0.023786, L1 0.5810).
  - That is the model the landing would build (`apply_BV3.py` edits only the speed, and the pilot re-fits the lag), so it is the right object
    for adoption.
  - A held-lag variant was not measured. The W3e failure is in the direction the spec predicted and matches D12's on the record. The verdict
    does not rest on the 0.013 lag move [inferred].
- R1-1, R1-2, R1-3, R1-6 and R1-7 do not touch BV3's reads.

## 3 Verdict per candidate

| candidate | verdict | deciding line |
|---|---|---|
| binv W1, `au_ecm_pac_binv` 0.07 → 0.08 | **ADOPT** (PROVISIONAL; conditional on BV set A adopted; HY, Check RC and recalibration at the landing) | `BV3_W1_digest.txt:17` "W1 true, W2 true, W3e true" and `:35` "NEWLY FAIL 0"; clause 1 `BV3_P2_bv2_binv.txt:65` LR0 4.77 |
| price W2, `au_ecm_pac_pq` 0.05 → 0.023786 | **NOT ADOPTED** | `BV3_W2_pf_gates.txt:198` "WALL W3e : false" (`:187` E(L2) 1.352e-05 FAIL); also `BV3_W2_digest.txt:42` NEWLY FAIL 9 |
| consumption W3, `au_ecm_pac_consumption` 0.12 → 0.05 | **NOT READ** (0.12 stays) | `OB_session_6.log:31` "W3 SKIPPED BY RULE: DROPPED by the cap: 6 of 6 used" |
| dwellings W6 | **NOT ADOPTED** (no read owed; 0.15 confirmed) | `BV3_candidates_bv2.txt:4` "LR(0.15) 0.01 ... the condition fails" |
| hours form K, W4K | **FOR THE PRINCIPAL** | `BV3_candidates_bv2.txt:5` "the FULL and DUMMIES 95 % sets do not overlap" (`BV3_P2_bv2_hours.txt:24`, `:28`) |
| hours form S, W4 | **NOT ADOPTED** | `BV3_candidates_bv2.txt:6` "EC +0.0639 (t +1.80) ... the set rule fails" |
| mining | **NOT ADOPTED** (not significant; 0.03 stays) | `BV3_candidates_bv2.txt:7` "LR0 1.40, LR(0.03) 0.22" |

**Consumption under QUEUE.md §3.** The read was OWED, but the cap had no room: six slots fixed before any result, priority 9 behind W2 at 7
(QUEUE :309-322). QUEUE :335-336 says what follows: "No consumption native can be adopted in this programme; 0.12 stays and is recorded as
'not read (cap)'."
- The form K estimate (0.05, set 0.020..0.070, with 0.12 rejected at LR 26.45) is recorded as evidence only.
- Its walls, R378-type level integration (K6 `AU_HH_COR`) and R219 lobe swap (K5) were never measured.
- Under the 2008Q4-step sensitivity, 0.12 is not rejected (LR 3.73; `BV3_P2_bv2_consumption.txt:65`).
- Granting a seventh slot would be a new decision, outside the pre-registered cap. This adjudication does not take it.

**Hours, for the principal.** The two samples give 95 % sets that do not overlap (`BV3_P2_bv2_hours.txt:24`, `:28`):

| option | sample | profile numbers | what it means |
|---|---|---|---|
| (a) keep **0.30** | FULL, no dummies | opt **0.400**, set **0.250..0.500**, LR0 32.69, LR(0.30) 1.53, t-equiv +1.24 | 0.30 is inside the set. No change, no read needed, and R378 and R379 stay as they are. |
| (b) move toward **0.12** | one dummy per quarter 2020Q1-2021Q4 (the spec's adoption statistic) | opt **0.120**, set **0.010..0.220**, LR0 7.86, LR(0.30) 12.12, t-equiv -3.48 | 0.30 is rejected. A W4K read at 0.12 has never been run. It would carry K1 (R378: unemployment must rise after a tightening) and K3 (R379's root pair). |

- There is no cap slot left for option (b) in this programme (`OB_session_6.log:30`).
- For context, from the spec and not measured here: a re-minted read at 0.20 on an older record did not turn the unemployment sign
  (spec :161, §1.-1169). R378 killed a set near 0.05.
- Form S fails on both samples whatever the principal chooses.

## 4 What LAND must carry

Batch BV, DESIGN stage 5. All of it holds only if WF-2 adopts row BV with set A (`OB_bv3_base.txt:1`).

**Apply.** Only W1:

```
python3 build/BV3/tools/apply_BV3.py --live evidence/BV3_candidates_bv2.txt W1
```

- It writes `au_ecm_pac_binv = 0.08`, read from `BV3_candidates_bv2.txt:2`, into `auspac/blocks/business_inv.m`. Both anchors are asserted
  once each: `set_param_value('au_ecm_pac_binv', 0.07);` and the `port_ok` line (spec §10).
- With `--live` it first rehearses the edits on a temporary copy under `build/BV3/tmp/` and removes it, then applies to the tree
  (`build/BV3/tools/apply_BV3.py:66-82`, which prints `APPLY BV3: rehearsal on a temporary copy` at `:77`; QUEUE :453-454). Its token
  `APPLY BV3: DONE` is printed at `apply_BV3.py:84` (named in the docstring at `:13`).
- Do **not** pass W2 or W3. Both are marked OWED in the candidates file, but W2 is NOT ADOPTED and W3 was NOT READ.

**What follows from the speed.** Nothing else is typed by hand. The pilot re-mints:
- the 38 `h_pac_binv_*`;
- the growth-neutrality correction (0.07558847844 in the read, `BV3_W1_n1.txt:3`);
- the MC14 derived constant (`BV3_P2_bv2_binv.txt:22`, derived +0.00266712126448).

**The landing battery** is owed in full, because the read left these items:
- pilot;
- `run_unconditional.sh` and Check RC (the reads were STALE and did not recalibrate);
- `run_light.sh`, with HY convergence and the HY sign legs;
- the forward walls, read line by line;
- the 18 R0 arms at Q200 and the Q400 read, against the BV landing's own base;
- class diff, scoreboard, null control and the tail.

**Disclosures owed**, all by hand; `apply_BV3.py` writes none:

1. **Disclosure 30** (`auspac/scenario/DISCLOSURES.txt:33`) and KNOWN_LIMITATIONS "The behavioural speeds are the class's" are rewritten from
   `BV3_P1P2_bv2.txt`:
   - business investment's speed is now the form K estimate 0.08 (LR against zero 4.77, set 0.020..0.150) given the held lags 0.33 and 0.11;
   - the joint native of that host stays not significant: block report +0.051953, s.e. 0.027029, t +1.92 (`BV3_P1P2_bv2.txt:5`; `:42`
     prints "+0.0520 t +1.92 -> not significant"), so form S was not adopted. The P2 driver's re-fit of the same native prints +0.051964
     (t +1.9227) (`BV3_P2_bv2_binv.txt:5`), and C-N checks it against the report value (`BV3_P2_bv2_binv.txt:4`, PASS). Quote the report
     value, as the rest of disclosure 30 is drawn from `BV3_P1P2_bv2.txt`.
2. **R250 superseded.** The calibrated top-of-interval 0.07 is replaced by the estimate 0.08. The re-derived interval is 0.020..0.150, and
   0.07 is not rejected (LR 0.13, t-equiv +0.36). The adoption rests on R89 ("a significant estimate is never overridden") and the
   pre-registered candidate rule, not on rejecting 0.07.
3. **Marginal significance.** LR(0.002) 4.77 is evaluated at a speed where ROW MC14's assert fails (ratio -0.1845; it fails at 0.005 too).
   At 0.010, the lowest grid speed whose pilot would build, LR is 3.89 (`BV3_P2_bv2_binv.txt:66`, `:15`).
4. **R499 warning.** The faster investment speed enlarges the term-premium response that R499 already discloses as above FR-BDF:
   - eps_tp business investment R0 -1.67807 → -1.79349;
   - eps_tp business investment MCE -1.44252 → -1.56974.

   Disclosed, not tuned. It is a consequence of the adoption, not a reason for it.
5. **K5 lobe swap.** MCE eps_c government consumption +0.0060 @Q15 → -0.0058 @Q51 (`BV3_W1_panel_diff.txt:2`). A swap of two near-equal base
   lobes of about 0.006 %.
6. **Long run.** The business capital stock's scale rows already FAIL on the BV2 base and stay FAIL in the read: LR1 eps_pop_bar_B
   `AU_KB_NM` +0.915264 → +0.913801 against 1 ± 0.05 (`BV3_base_lr_R0_report.txt:42`, `BV3_W1_lr_R0_report.txt:42`; likewise `:88`, `:134`,
   `:180`).
   - They are pre-existing on the base, not new.
   - One row heals: LR3 eps_pQ_nm `AU_KB_NM`, `:680`.
7. **Price (R425 stands).** The price native 0.023786 (t 2.72; form K LR0 20.31, with 0.05 rejected at LR 6.23) is significant. It is
   overridden by a correctness wall, not by preference, on the BV2 base:
   - W3e `AU_PQ_NM` E(L2) 1.352e-05 against the floor 9.531e-06;
   - nine new Q200 FAILs, among them the real wage on eps_pQ_nm and eps_s.

   This is the R89 exception the spec named (§8), and R425's standing test.
8. **Consumption.** Recorded as "not read (cap)". The form K estimate 0.05 (set 0.020..0.070; 0.12 rejected at LR 26.45 on the dummies fit,
   not rejected at LR 3.73 with a 2008Q4 target step) is disclosed as unread evidence.
9. **Hours.** The sample dependence is disclosed: FULL 0.250..0.500 against DUMMIES 0.010..0.220. 0.30 stays pending the principal.
10. **Data finding R1-4.** `dbase_updated.mat`'s `AU_HH_TARGET` differs from the joint's own target equation by up to 2.5 % (2022Q2), in the
    record too. The blocks estimate on a different target history from the one the model simulates (QUEUE.md:518).
11. Every BV3 number is on the BV2 base, joint 0fec66756a3e. None is on the record b7e77fdc54fb.

## 5 Dependencies on other rows

- **Row BV (set A), interaction I-1.** Every BV3 read here is on the BV2 base (`OB_bv3_base.txt:1`).
  - The W1 adoption is **conditional on BV being adopted** with set A, and WF-2's BV verdict must match `OB_bv3_base.txt` (QUEUE :368-369).
  - If BV is NOT ADOPTED, every number in this memo is void (spec §5.5). BV3 must then be re-read on the record base before LAND: D0, P2
    (record) and W1 with N2. None of those ran.
  - Those re-reads need new labels and cap slots, and the six-slot cap is exhausted (`OB_session_6.log:30`).
- **I-9, business investment.** W1 reads the speed on top of BV's new `AU_PV_I` weight. K-RKBB A read PASS, not REDERIVE
  (`OB_session_3.log:5`), so the 0.0442 user-cost literal was not re-derived. R499's `au_binv_k` is untouched.
- **I-8, the MC14 constant.** On the BV2 base the business-investment ratio is 0.6018 at 0.07 and 0.6047 at 0.08
  (`BV3_P2_bv2_binv.txt:21-22`): room inside (0.4, 1).
- **I-7, the W3e headroom on `AU_PQ_NM`.** BV3's K4, OE2.P (`au_pmne_w`) and OE3-W K4 share it.
  - The BV2 base has E(L2) 8.146e-06, and W1 moves it to 8.177e-06; the floor is 9.531e-06.
  - The OE rows read it on the record (8.209e-06, QUEUE :408).
  - Batch OE lands on the BV + BV3 record, so its own light battery is the only read of that headroom with all changes in.
- **I-12, calibration.** The W-reads and B0 were all STALE. The landing recalibrates, so the landed long-run rows can differ from W1's.
- **K8, joint.** W1 is the joint read (one survivor). No interaction with OE1, OE2 or OE3 was read: they are on the record and land in
  batch OE afterwards (DESIGN stage 5).

## 6 What I could not determine

- **HY** convergence and sign legs for W1: NOT MEASURED (left to the landing's light battery).
- **Check RC** for W1: NOT MEASURED (a landing test).
- **The K1 reader's power on this base** (PL1, PL1b): NOT MEASURED. D0 runs on the record base only (QUEUE :113), and no plant was read on
  the BV2 base. K1's "does not fire" therefore rests on a reader whose power was not shown in this programme.
  - **Spec/QUEUE conflict.** Spec :174 says PL1b (no MATLAB) is "run always" and that the row STOPs if it does not fire. Spec :230 and
    QUEUE :113 put D0, which is where PL1b is implemented (`bv3_d0.sh:28`), on the record base only. As run, PL1b's "run always" was not
    met on the BV2 base. Whether that should have stopped the row is a question for the principal or the programme owner. It does not change
    a verdict here: K1 is a kill clause, it did not fire, and no PASS above rests on PL1b. PL1b needs no MATLAB, so it could be run on
    `BV3_base_paths.txt` without a cap slot (`bv3_usign.py --plant`), but I am not permitted to run it.
- **W2 with the lag held at 0.5944**: not measured (see R1-8). The W3e failure is the pilot-built model's.
- **Hours host roots (K3) at 0.12**: [not found]. No candidate value was set, so `BV3_candidates_bv2.txt:5` prints none.
- **The base's true negative-lobe peak** for K5's government-consumption cell. Only the grid value -0.0051 @Q60 is on disk; the panel CSV
  keeps one peak per cell (`BV3_base_panel.csv:201`, +0.00600429 @Q15).
- **The 2008Q4-step sensitivity's effect on the consumption read**: never read.
- **Whether the landed W1 model matches the read byte for byte.** `apply_BV3.py` uses the same edit library as the read (its docstring
  says so, `build/BV3/tools/apply_BV3.py:2-3`). I did not dry-run it, since that is not permitted here.

## Revision (2026-12-04, after the verifier's STOP)

What changed:
1. **LAND disclosure 1 (§4).** The joint native for business investment is now the block report's +0.051953, s.e. 0.027029, t +1.92
   (`BV3_P1P2_bv2.txt:5`, `:42`). The earlier text quoted 0.051964 and said it came from `BV3_P1P2_bv2.txt`, but 0.051964 is the P2 driver's
   re-fit (`BV3_P2_bv2_binv.txt:5`). The verifier was right. Both values are now given, each with its own file, and C-N's agreement check
   between them is cited (`BV3_P2_bv2_binv.txt:4`). Clause 1 in §2.1 got the same fix.
2. **The `apply_BV3.py` citation (§4).** The rehearsal now cites `apply_BV3.py:66-82` (`:77` prints the rehearsal line). The token cites
   `:84`, where it is printed, and the docstring `:13`. The verifier was right that `:2-13` did not show the rehearsal. One small
   correction to the verifier: the token is printed at `:84`, not only named at `:13`.
3. **PL1/PL1b (§2.2, §6).** The citation is now QUEUE :113 ("BV3-D0 ... runs in stage E's record branch only"). QUEUE :180 is removed: it
   drops BV3-B0, P1b and P2b, where P1b means the natives stage, not PL1b. The verifier was right. The conflict with spec :174 ("PL1b ... run
   always", STOP if it does not fire) is now stated. I checked that no PL1b output exists in `evidence/`: there is no `BV3_D0_*` file.

Rejected: nothing. All three failures hold against the files. No verdict changes.
