<!-- model-sha1: b7e77fdc54fb9b326ed715d153d72bcaef8b8f2a | repo-head: bf1ff92 | flags:  | written: 2026-12-04, revised 2026-12-04 after verifier STOP | WF-2 adjudication, programme OB (register §1.-1238), row BV (BV1 + BV2) -->
# BV adjudication: the belief core re-estimated in the dd frame (BV1) and adopted with a re-mint (BV2)

Record: joint b7e77fdc54fb (light RDRL1). Workspace joint of set A: 0fec66756a3e (`evidence/BV_A_ws_joint.sha:1`).
Paths are relative to `research/model_build/programmes/open_economy_beliefs_2026-12-03/` unless they start with `auspac/` or `research/`.
`RD/` is `research/model_build/programmes/rdp_review_rows_2026-12-02/evidence/`. Every number is copied from the cited line. A
percentage marked "[arithmetic]" is computed from two cited cells and nothing else. Nothing was run for this adjudication: no MATLAB, no
battery. The only commands were greps, the read-only `model_facts.py --stamp`, and a Python comparison of two class tables that are on disk.

**Verdict: set A is ADOPTED (provisional, under the standing delegation, DESIGN.md stage 4).** It lands 10 estimated coefficients in 9
rows. Row IS stays fully ported under R502. Row PIM stays ported because no coefficient in it is significant. Set B was not read: it was
not owed. Four items go to the principal (§3, §6), each because the spec names it as the principal's: (1) the reference's
monotone-rate retention filter, which set A misses as the ported core does (BV_SPEC:340); (2) the G-FREE bc_delta shift of 1.04 se
(BV_SPEC:162-163, `evidence/BV_est.txt:138`); (3) Read (i), a1_i free, and (4) Read (ii), the believed rule set to the live rule
(BV_SPEC:139-140). None blocks the landing. None is a kill clause or a wall. Items 2 to 4 concern coefficients that set A does not
contain and that stay ported or imposed whichever way the principal decides under the rule. The only remedy for item 1 would override a
significant estimate.

## 1 Digest

### 1.1 Estimates (BV-P1, mint frame `dbase.mat` + `belief_core_dbase`, 1993Q1..2026Q2, `evidence/BV_est.txt:4`)

| row | coefficient | ported | estimate | se | t0 | t_anchor | t_NW | status | source |
|---|---|---|---|---|---|---|---|---|---|
| IS | bc_lambda_q | +0.6769 | (primary: 0.090443 unrestricted) | 0.0906 | +1.00 | -6.47 | +1.25 | KEPT (row out) | `evidence/BV_est.txt:65`, `:68` |
| IS | bc_sigma_q | +0.0042 | -0.0024103 | 0.00118 | -2.04 | -5.59 | -2.76 | row out: a significant wrong sign, FOR THE PRINCIPAL, settled by R502 | `evidence/BV_est.txt:66`, `:68` |
| IS | bc_delta | +0.0033 | (unrestricted 0.030096) | 0.0408 | +0.74 | +0.66 | +0.68 | KEPT (row out) | `evidence/BV_est.txt:67` |
| QM | bc_rho_qm_belief | +0.6301 | +0.62184 | 0.0707 | +8.80 | -0.12 | +9.18 | ESTIMATED | `evidence/BV_est.txt:69` |
| QM | bc_psi_qm_wd_belief | +0.0467 | kept | 0.0995 | +0.81 | +0.34 | +0.83 | KEPT | `evidence/BV_est.txt:70` |
| PI | bc_lambda_pi_belief | +0.2578 | +0.28113 | 0.0857 | +3.28 | +0.27 | +1.81 | ESTIMATED | `evidence/BV_est.txt:72` |
| PI | bc_kappa_pi_belief | +5.1182 | kept | 8.4 | -0.66 | -1.27 | -0.70 | KEPT | `evidence/BV_est.txt:73` |
| PI | bc_beta_pc_m_belief | +0.0193 | kept | 0.0229 | +0.59 | -0.26 | +1.07 | KEPT | `evidence/BV_est.txt:74` |
| PI | bc_gamma_oil_belief | +0.0048 | kept | 0.00832 | +0.69 | +0.11 | +0.85 | KEPT | `evidence/BV_est.txt:75` |
| U | bc_rho_u_gap | +0.8261 | +0.93885 | 0.0237 | +39.69 | +4.77 | +27.34 | ESTIMATED | `evidence/BV_est.txt:77` |
| U | bc_okun_coeff | -0.1143 | kept | 0.0247 | -0.99 | +3.64 | -0.77 | KEPT | `evidence/BV_est.txt:78` |
| I | bc_alpha_i_belief | +0.0294 | +0.050409 | 0.0163 | +3.10 | +1.29 | +2.47 | ESTIMATED | `evidence/BV_est.txt:80` |
| I | bc_beta_u_belief | +0.048 | +0.027104 | 0.0125 | +2.17 | -1.67 | +1.53 | ESTIMATED | `evidence/BV_est.txt:81` |
| US | bc_lambda_q_us_belief | +0.8954 | +0.95317 | 0.0259 | +36.75 | +2.23 | +36.19 | ESTIMATED | `evidence/BV_est.txt:83` |
| S | bc_rho_s_belief | +0.775 | +0.90072 | 0.0393 | +22.92 | +3.20 | +21.10 | ESTIMATED | `evidence/BV_est.txt:85` |
| DW | bc_rho_dw | +0.945 | +0.89608 | 0.0396 | +22.61 | -1.23 | +23.97 | ESTIMATED | `evidence/BV_est.txt:87` |
| NMK | bc_rho_nmk | +0.2134 | +0.23435 | 0.0922 | +2.54 | +0.23 | +1.33 | ESTIMATED | `evidence/BV_est.txt:89` |
| NMK | bc_beta_nmk_xed | +0.08 | kept | 0.0422 | -0.40 | -2.29 | -0.38 | KEPT | `evidence/BV_est.txt:90` |
| NMK | bc_beta_nmk_c | +0.12 | kept | 0.0945 | -0.98 | -2.25 | -0.73 | KEPT | `evidence/BV_est.txt:91` |
| DPCOM | bc_rho_pcom | +0.3839 | +0.49553 | 0.0789 | +6.28 | +1.41 | +6.56 | ESTIMATED | `evidence/BV_est.txt:93` |
| PIM | bc_rho_pm | +0.223 | kept | 0.147 | +1.79 | +0.28 | +1.80 | KEPT (row out) | `evidence/BV_est.txt:95` |
| PIM | bc_b_pm_s_belief | +54.9 | kept | 11 | +0.01 | -4.99 | +0.01 | KEPT (row out) | `evidence/BV_est.txt:96` |

- Set membership: A has 10 ESTIMATED coefficients and B has 3 (`evidence/BV_est.txt:187-188`, `evidence/OB_session_1.log:60`). The rows of
  each set are at `evidence/BV_est.txt:176-186`.
- Durbin-Watson on row I: 0.84 (`evidence/BV_est.txt:82`). On row DW: 0.44 (`:88`).
- G-FREE arm: phi_g -0.010235, se 0.015, t0 -0.68, t_anchor -2.57 (`evidence/BV_est.txt:135`). The bc_delta shift between the primary
  and G-FREE fits is +0.0422 (1.04 se), flagged FOR THE PRINCIPAL (`:138`).
- Read (i), a1_i free: +0.95374 (se 0.0204, t against 0.93 +1.16) (`evidence/BV_est.txt:141`).
- The full-precision values applied are at `evidence/BV_gen_A.out:5-14` and `evidence/BV_A_apply.log:15-49`.

### 1.2 Companion and literals (BV-P2)

| item | value | source |
|---|---|---|
| K-PV | PASS | `evidence/BV_companion.txt:349` |
| companion control, set A | PASS | `evidence/BV_companion.txt:71` |
| planted scale control (beta_u_belief x2) | residual +4.44e-16 (0.00 %), PASS | `evidence/OB_session_1.log:113` |
| spectral radius: ported / set A | 0.945000 / 0.953169 | `evidence/BV_companion.txt:9`, `:72` |
| SPECTRAL WALL A | PASS | `evidence/BV_companion.txt:129` |
| retention filters, ported | < 0.99 yes, kappa_pi >= 0 yes, monotone believed-rate response NO | `evidence/BV_companion.txt:9` |
| retention filters, set A | < 0.99 yes, kappa_pi >= 0 yes, monotone believed-rate response NO | `evidence/BV_companion.txt:72` |
| monotone restored by reverting row U alone | NO -> yes | `evidence/BV_companion.txt:75` |
| row that moves the spectral radius most | US (-0.014100 on reversion) | `evidence/BV_companion.txt:83` |
| K-RKBB A | PASS: w 0.190560; ROW 2.2 0.04293, ROW MC5 0.04492; ships 0.0442 | `evidence/BV_companion.txt:128` |
| AU_PV_I weight on AU_I_GAP: record / set A | 0.206162049959 / 0.190559647313 | `evidence/BV_companion.txt:49`, `:123` |
| AU_PV_FRB loading on AU_I_GAP: record / set A | 6.240296825252 / 6.219814409647 | `evidence/BV_companion.txt:52`, `:126` |
| FRB closed form on AU_BS_YHAT_US: record / set A | -115.088559310983 / -164.783431281871 | `evidence/BV_companion.txt:52`, `:126` |
| ROW UIP constant, set A | 0.29478800786205756 | `evidence/BV_literals_A.json:9` |
| AU_PV_I loading on AU_BS_G_GAP, set A (sign; nit BV-n6) | +0.22142803922607071 (positive, so no MC5 print-form risk) | `evidence/BV_literals_A.json:16` |
| unconditional sd, model / data | AU_YHAT_NM 0.014667 / 0.010814; AU_U_GAP 0.86668 / 0.80955; AU_G_GAP 0.023679 / 0.054743; AU_PI_M 4.0353 / 2.0804 | `evidence/BV_companion.txt:86`, `:90`, `:96`, `:100` |

### 1.3 Static, planted and Tier D controls

| item | value | source |
|---|---|---|
| BV STATIC S1 to S6 | all PASS; S6: 57 numbers, 66 hit lines, 0 unowned | `evidence/BV_static.txt:6`, `:39`, `:41`, `:44`, `:45`, `:112`, `:115` |
| K-INS A (scratch generator) | PASS | `evidence/BV_gen_A.out:4` |
| SC1 plants (bridge, lag) | 2.88e-02 and 1.50e-02, both FAIL as required | `evidence/BV_est.txt:56-57` |
| SC1 and SC2, every estimable row | PASS (max residual 3.55e-15, on PIM) | `evidence/BV_est.txt:25-55` |
| PLANT I10Y (a1_i 0.85) | measured +0.1439 against predicted +0.1442 (band +-0.002); PASS | `evidence/BV_plant_i10y.txt:1-2` |
| D2 Tier D, set A literals on the old h | DEV PANEL DIFF: 0 sign, 0 move | `evidence/BV_A_lit.out:10` |

### 1.4 Workspace read R7 (D3) and R7b (D4)

| item | value | source |
|---|---|---|
| W2 apply, K-INS on belief_partner.m | K-INS A: PASS | `evidence/BV_A_ws.out:2` |
| checkcode of the edited .m files | CHECKCODE DONE bad=0 | `evidence/BV_A_checkcode.log:5` |
| pilot gate | PILOT GATE: ALL PASS | `evidence/BV_A_ws_pilot.log:9927` |
| RV104 pin | PIN RECUT: NOT NEEDED (the ten predicted laws are the ones the pilot printed) | `evidence/BV_A_pin_check.txt:1` |
| ROW C5 (re-pointed) | 14 coefficients match belief_literals.json to 0.000e+00 | `evidence/BV_A_pilot_rows.txt:34` |
| ROW 2.2 reduced form | 0.0429; business_inv.m ships 0.0442 | `evidence/BV_A_pilot_rows.txt:21` |
| ROW MC15 (mining constant) | -0.007939280 -> -0.004981641, no abort | `evidence/BV_A_pilot_rows.txt:25` |
| au_sp_rho re-estimated in the pilot | 0.3544 (se 0.0819) | `evidence/BV_A_pilot_rows.txt:27` |
| Check RC | PASS (model md5 0065688528b4 = mod_sha1 0fec66756a3e) | `evidence/BV_A_rc.txt:2` |
| K-ZERO | PASS: 122 exactly-zero minted loadings in the record and in the workspace | `evidence/BV_A_param_diff.txt:21` |
| K-GN | PASS; 1 scalar changed, traced (pac_pq_component1 GN 0.031473955464159 -> 0.0314698000022889) | `evidence/BV_A_param_diff.txt:30`, `:44` |
| K-GN (b), six gap constants | each moved; workspace identity residuals 1.5e-21, 0.0e+00, -2.2e-19, 0.0e+00, 1.1e-22, -2.7e-20 (binv2, c2, c3, ih2, l2, pq2); the largest, consumption component 3 at -2.2e-19, equals the record's -2.2e-19; all far inside the 1e-12 tolerance | `evidence/BV_A_param_diff.txt:32`, `:34`, `:35`, `:38`, `:40`, `:43` |
| other parameters moved (four, the listing's header at `:16`) | au_pq_pac_L1, au_pq_pitar, au_s_mom 0.237198023293306 -> 0.237145646593821, pac_pq_component1 GN correction | `evidence/BV_A_param_diff.txt:17-20` |
| K-LIT | PASS (4 literals to 4.97e-13 or better; 0.0442 exempt inside walls 0.0398..0.0486) | `evidence/BV_A_param_diff.txt:45-50` |
| Check B | CHECK B: PASS; dry re-pin: 4 of 6 rows would change, 3 of them by the adoption | `evidence/BV_A_ws.out:10`, `evidence/BV_A_checkb_repin_dry.txt:19` |
| panel diff against the record | 0 sign, 1 move (R0 eps_i govt consumption -0.0852 -> -0.0765) | `evidence/BV_A_panel_diff.txt:2-3` |
| WALL W1 | true (rel resid 7.98e-15; A-vs-B 1.179e-12 against the wall 1e-8) | `evidence/BV_A_pf_gates.txt:17`, `:21` |
| WALL W2 | true (largest ratio 2.267e-03, PE_MCE_AU_L_MKT, wall 1e-2) | `evidence/BV_A_pf_gates.txt:31`, `:34` |
| WALL W3e | true; AU_PQ_NM rho1 1.00000, E(L2) 8.153e-06 < floor 9.531e-06 (SMALL); AU_HH_COR E(L2) 1.316e-06 (SMALL) | `evidence/BV_A_pf_gates.txt:176-177`, `:187`, `:198` |
| record W3e AU_PQ_NM | E(L2) 8.209e-06 SMALL | `RD/RDRL1_pf_gates.txt:187` |
| PF GATES | ALL WALLS PASS | `evidence/BV_A_pf_gates.txt:206` |
| R0 long run Q200 | 361 PASS, 12 FAIL, 36 ABSENT; not passing 37 (record) -> 37 (new), no row listed | `evidence/BV_A_ws.out:18`, `evidence/BV_A_lr_diff.txt:1` |
| R0 long run Q400 | not passing 13 (record) -> 13 (new), no row listed | `evidence/BV_A_q400_diff.txt:1` |
| K-LAUNCH | PASS (WALL W1 true) | `evidence/OB_session_1.log:457` |
| scoreboard D1 (every standard shock solves, R0 MCE HY) | PASS | `evidence/BV_A_hy.out:4`, `evidence/BV_A_scoreboard.txt:41` |
| scoreboard D2', D3, D5 | PASS; D3 20 standing, 0 regained; D5 PASS | `evidence/BV_A_scoreboard.txt:69`, `:97`, `:136` |
| scoreboard D0 | NOT MEASURED | `evidence/BV_A_scoreboard.txt:156` |
| INSIDE counts R0 / MCE / HY | 22 / 38, 19 / 38, 21 / 38 | `evidence/BV_A_scoreboard.txt:48`, `:52`, `:56` |
| sign legs on +100 bp (R0 / MCE / HY) | GDP -0.3291 / -0.3326 / -0.3515; consumption -0.2950 / -0.3162 / -0.3134; unemployment +0.1204 / +0.2049 / +0.1279; CPI y/y -0.1243 / -0.1928 / -0.1354; RER -0.8561 / -0.8737 / -0.9484; SIGN LEGS: PASS | `evidence/BV_A_signs.txt:2-7` |
| CLASS DIFF3 | 0 sign, 0 move, 0 lost, 0 gained, 624 cells | `evidence/BV_A_diff3.txt:1` |
| class table completion | CLASS TABLE PROBE ...: FAIL -- P5=FAIL (P5: archive/ clean: 0; mod_sha1 entry = exit = 0fec66756a3e) | `evidence/BV_A_class_table.txt:742-745`, `:752` |
| base check | BV BASE CHECK A: ELIGIBLE | `evidence/OB_bv_base_check_A.txt:19` |
| BV3 base chosen | bv2 A | `evidence/OB_bv3_base.txt:1` |
| B0's second pilot of set A | returns 0fec66756a3e byte for byte: PASS | `evidence/BV3_B0_n2.txt:1` |

### 1.5 The eps_i cells, record (live `auspac/probes/class_table_report.txt`, stamp 2026-12-02 22:57:23) against set A (`evidence/BV_A_class_table.txt`); the same line numbers in both files

| leg | record R0 / MCE / HY | set A R0 / MCE / HY | line |
|---|---|---|---|
| gdp_pct | -0.3365 / -0.3326 / -0.3510 | -0.3291 / -0.3326 / -0.3515 | 401 |
| consumption_pct | -0.3030 / -0.3163 / -0.3117 | -0.2950 / -0.3162 / -0.3134 | 403 |
| business_investment_pct | -1.3773 / -1.1622 / -1.4136 | -1.3059 / -1.1621 / -1.4095 | 405 |
| dwelling_investment_pct | -0.9293 / -0.8889 / -0.9306 | -0.9347 / -0.8889 / -0.9372 | 407 |
| govt_consumption_pct | -0.0852 / -0.0754 / -0.0935 | -0.0765 / -0.0753 / -0.0929 | 409 |
| exports_pct | -0.0958 / -0.0958 / -0.1093 (OUTSIDE -0.95..-0.16) | -0.0920 / -0.0958 / -0.1089 (OUTSIDE) | 413 |
| unemployment_rate_pp | +0.1192 / +0.2049 / +0.1243 | +0.1204 / +0.2049 / +0.1279 | 423 |
| cpi_inflation_yy_pp | -0.1280 / -0.1929 / -0.1352 | -0.1243 / -0.1928 / -0.1354 | 429 |
| real_exchange_rate_pct | -0.8699 / -0.8737 / -0.9501 | -0.8561 / -0.8737 / -0.9484 | 436 |
| i10y_ann_pp | +0.2296 / +0.2040 / +0.2239 | +0.2142 / +0.2040 / +0.2225 | 438 |

The two tables carry 194 legs each. Read cell by cell, no verdict (INSIDE / OUTSIDE) changes and no sign changes [arithmetic, the same
parser over both files; it agrees with `evidence/BV_A_diff3.txt:1`]. The largest relative move per arm, over cells with |record| >= 0.01
[arithmetic]:
- R0: eps_i govt_consumption_pct, +10.2 % (line 409). eps_s i10y +8.1 % (line 135). Every other arm within 6.0 %.
- MCE: 0.5 % at most (eps_pibar_au policy_rate_qtr_pp, line 167).
- HY: 5.8 % at most (eps_s govt_consumption_pct, line 96).

`RD/RDRL1_class_table.txt` (stamp 2026-12-02 20:57:39, `:6`) predates the live report and carries other bands (consumption -0.3..-0.12
at `:403`). It is not the comparison basis. The live report is the record `class_table_diff3.py` reads in the workspace read
(`build/BV/tools/bv_ws.sh:159`: `class_table_diff3.py auspac/probes/class_table_report.txt $EV/${TAG}_class_table.txt`), and the record
`bv_signs.py i10y` reads in the planted control (`runs/QUEUE.md:119`, step D1). `bv_signs.py signs` reads only the set's own table
(`build/BV/tools/bv_ws.sh:157`).

## 2 Clause by clause

### 2.1 The six adoption clauses (DESIGN.md:71-78)

| # | clause | verdict | number |
|---|---|---|---|
| 1 | estimate in the block's own frame, significant against zero, t against the anchor reported | PASS for the 10 coefficients of set A | Smallest classical \|t0\| among them: beta_u_belief 2.17 (`evidence/BV_est.txt:81`). Every row prints t_anchor (`:65-97`). Frame: the mint frame, every adopted regressand from `dbase.mat` (`:7-19`). |
| 2 | the pilot gate passes; Check RC passes after recalibration | PASS | `evidence/BV_A_ws_pilot.log:9927`; `evidence/BV_A_rc.txt:2` |
| 3 | converges in R0, MCE and HY; W1, W2, W3e TRUE (W3e with the R492 floor) | PASS | D1 PASS (`evidence/BV_A_hy.out:4`). W1 `evidence/BV_A_pf_gates.txt:21`, W2 `:34`, W3e `:198`. The floor rows: AU_PQ_NM E(L2) 8.153e-06 against 9.531e-06 (`:187`, `:176`). |
| 4 | no R0 long-run row among the 18 arms newly FAILS at Q200; Q400 does not newly drift | PASS | Q200 not passing base -> read: 37 -> 37, no row NEWLY not passing (`evidence/BV_A_lr_diff.txt:1`; lr_diff.py prints every flipped row, and none is printed). Q400: 13 -> 13, none newly not passing (`evidence/BV_A_q400_diff.txt:1`). |
| 5 | +100 bp in all three regimes: the RER appreciates, U rises, GDP, consumption and CPI fall | PASS | `evidence/BV_A_signs.txt:2-7` |
| 6 | the tests of the rulings it touches pass | PASS | §2.3 |

A not-passing row whose verdict word changed, reported and not hidden: R0 eps_g AU_NFA_GDP at Q200 went from `FAIL MOVING HDEP`
(+0.446352) to `FAIL HDEP` (+0.417811), tolerance 0.05 (`RD/RDRL1_lr_R0_report.txt:472`, `evidence/BV_A_lr_R0_report.txt:472`). It
stays not passing. No row moved between passing and not passing, and no not-passing row came back inside its tolerance.

**Every not-passing row moved in value; none changed status** [arithmetic: a row-by-row comparison of the two reports, which carry the
same rows on the same lines; files `RD/RDRL1_lr_R0_report.txt` against `evidence/BV_A_lr_R0_report.txt` for Q200,
`RD/RDRL1_q400_R0_report.txt` against `evidence/BV_A_q400_R0_report.txt` for Q400]. The not-passing set is 37 rows at Q200 (12 FAIL-class,
of which 4 `FAIL`, 1 `FAIL HDEP`, 6 `FAIL MOVING HDEP`, 1 `MOVING HDEP`, plus 25 `CONVERGING HDEP`) and 13 at Q400 (6 `FAIL HDEP`, 7
`CONVERGING HDEP`), the same in both files, matching `evidence/BV_A_lr_diff.txt:1` and `evidence/BV_A_q400_diff.txt:1`. All 37 and all 13
carry different values in the two files. The FAIL-class rows, dev@T record -> set A (the same line in both files):

| horizon | line | arm | object | required, tol | record -> set A | verdict record -> set A |
|---|---|---|---|---|---|---|
| Q200 | 42 | eps_pop_bar_B | AU_KB_NM | +1, 0.05 | +0.915356 -> +0.915271 | FAIL -> FAIL |
| Q200 | 88 | eps_part_bar | AU_KB_NM | +1, 0.05 | +0.914317 -> +0.914232 | FAIL -> FAIL |
| Q200 | 134 | eps_hours_bar | AU_KB_NM | +1, 0.05 | +0.914353 -> +0.914271 | FAIL -> FAIL |
| Q200 | 180 | eps_ustar_A | AU_KB_NM | +1.038283, 0.05 | +0.965864 -> +0.965703 | FAIL -> FAIL |
| Q200 | 226 | eps_eff_bar | AU_KB_NM | +1, 0.05 | +0.913816 -> +0.913788 | FAIL HDEP -> FAIL HDEP |
| Q200 | 427 | eps_i | AU_NFA_GDP | 0, 0.05 | +0.470397 -> +0.506434 | FAIL MOVING HDEP -> same |
| Q200 | 455 | eps_g | AU_KB_NM | 0, 0.01 | +0.009011 -> +0.009032 (inside its tolerance at T in both; not passing because unsettled, R70) | MOVING HDEP -> same |
| Q200 | 472 | eps_g | AU_NFA_GDP | 0, 0.05 | +0.446352 -> +0.417811 | FAIL MOVING HDEP -> FAIL HDEP |
| Q200 | 517 | eps_s | AU_NFA_GDP | 0, 0.05 | -2.152814 -> -2.078551 | FAIL MOVING HDEP -> same |
| Q200 | 562 | eps_pibar_au | AU_NFA_GDP | 0, 0.05 | -2.021389 -> -1.998709 | FAIL MOVING HDEP -> same |
| Q200 | 652 | eps_tp | AU_NFA_GDP | 0, 0.05 | +0.694708 -> +0.680345 | FAIL MOVING HDEP -> same |
| Q200 | 697 | eps_pQ_nm | AU_NFA_GDP | 0, 0.05 | +1.669232 -> +1.693296 | FAIL MOVING HDEP -> same |
| Q400 | 42 | eps_pop_bar_B | AU_KB_NM | +1, 0.05 | +0.903228 -> +0.903374 | FAIL HDEP -> same |
| Q400 | 88 | eps_part_bar | AU_KB_NM | +1, 0.05 | +0.903067 -> +0.903214 | FAIL HDEP -> same |
| Q400 | 134 | eps_hours_bar | AU_KB_NM | +1, 0.05 | +0.903081 -> +0.903228 | FAIL HDEP -> same |
| Q400 | 180 | eps_ustar_A | AU_KB_NM | +1.038283, 0.05 | +0.956729 -> +0.956836 | FAIL HDEP -> same |
| Q400 | 226 | eps_eff_bar | AU_KB_NM | +1, 0.05 | +0.903372 -> +0.903530 | FAIL HDEP -> same |
| Q400 | 607 | eps_ustar_B | AU_NFA_GDP | 0, 0.05 | -0.069860 -> -0.074944 | FAIL HDEP -> same |

The `CONVERGING HDEP` rows also all moved, with no verdict change: at Q200 lines 382, 410, 499, 500, 541, 544, 545, 547, 550, 551, 552,
553, 554, 557, 589, 591, 592, 593, 595, 597, 607, 634, 635, 637 and 680; at Q400 lines 382, 427, 472, 517, 562, 652 and 697.

Passing rows whose verdict word changed, all still passing (Q200, the same line in both files): eps_i AU_X `PASS HDEP` -> `PASS` (:421,
dev@T +0.000039 -> -0.000067, tolerance 0.01); eps_s AU_HH_COR `PASS` -> `PASS HDEP` (:501, -0.009895 -> -0.009820, tolerance 0.01);
eps_pibar_au AU_U_GAP and AU_U `PASS` -> `PASS HDEP` (:558, :559, +0.000276 -> +0.000294, tolerance 0.01). The three that gained HDEP
did so because their dev@T/2 crossed the 0.01 tolerance: -0.009831 -> -0.010494 (:501) and +0.009929 -> +0.010279 (:558, :559). At Q400 no
verdict word changed.

### 2.2 The spec's kill clauses and controls (BV_SPEC §6, §7)

| clause / control | verdict | number |
|---|---|---|
| Per coefficient (R89): significant -> taken; insignificant -> kept and the row re-fitted; a wrong-signed significant estimate -> FOR THE PRINCIPAL | PASS, applied as written | 10 taken (`evidence/BV_est.txt:187`). Kept: psi_qm_wd, kappa_pi, beta_pc_m, gamma_oil, okun_coeff, beta_nmk_xed, beta_nmk_c (`:70`, `:73-75`, `:78`, `:90-91`). The wrong-signed sigma_q went FOR THE PRINCIPAL (`:68`) and is settled by R502. |
| Per equation: a row is adopted whole; a law-generated regressand, or an SC1 or SC2 failure, is not adopted | PASS | Row IS out whole (`evidence/BV_est.txt:176`). Row PIM out, no significant coefficient (`:186`). Every SC1 and SC2 PASS (`:25-55`). |
| System: spectral radius < 1 (the only automatic wall) | PASS | 0.953169 (`evidence/BV_companion.txt:129`) |
| Retention filters (reported, FOR THE PRINCIPAL, never a drop) | FILTER MISS reported: monotone NO | Set A NO, and the ported core also NO (`evidence/BV_companion.txt:72`, `:9`). Reverting row U restores it (`:75`). Goes to the principal (§6). |
| IS fiscal leg: a significant G-FREE phi_g -> FOR THE PRINCIPAL (BV_SPEC:126-128) | NOT TRIGGERED | phi_g -0.010235, t0 -0.68 (`evidence/BV_est.txt:135`) |
| IS fiscal leg: a shift of lambda_q, sigma_q or delta by more than one se between the primary and G-FREE -> flagged FOR THE PRINCIPAL (BV_SPEC:162-163) | FLAGGED on delta; goes to the principal (§6) | delta +0.0422 (1.04 se) (`evidence/BV_est.txt:138`); lambda_q -0.00503 (0.06 se) (`:136`); sigma_q +0.001 (0.97 se) (`:137`). A flag, not a kill clause: it does not touch set A. |
| K-PV | PASS | `evidence/BV_companion.txt:349` |
| K-ZERO | PASS | 122 -> 122 (`evidence/BV_A_param_diff.txt:21`) |
| K-INS | PASS | `evidence/BV_gen_A.out:4`; `evidence/BV_A_ws.out:2` |
| K-GN (a), (b), (c) | PASS | (a) 1 changed, TRACED (`evidence/BV_A_param_diff.txt:30`); (b) 6 of 6 identities hold, largest workspace \|residual\| 2.2e-19 (consumption component 3, `:35`, the same -2.2e-19 as the record), the others 2.7e-20 or below, against the 1e-12 tolerance (`:32`, `:34`, `:35`, `:38`, `:40`, `:43`; `:44` 0 fail); (c) reported, MC14 and MC15 did not abort (`evidence/BV_A_pilot_rows.txt:22-25`) |
| K-RKBB | PASS (not REDERIVE) | w 0.190560 inside [0.1521, 0.2371]; 0.04293 and 0.04492 (`evidence/BV_companion.txt:128`) |
| K-LIT | PASS | `evidence/BV_A_param_diff.txt:50` |
| K-LAUNCH | PASS | `evidence/OB_session_1.log:457` |
| K-HY (HY no-shock converges, D1, sign legs in every regime) | PASS | `evidence/BV_A_hy.out:4`, `:26` |
| Set order (A first; B only if A fails a clause other than K-PV/K-INS) | A passed; B not owed | `evidence/OB_session_1.log:488-492`; session 2 did not run |
| Null (generator), byte-identical | PASS | `evidence/BV_static.txt:40` |
| Null (Tier D patch writer), `cmp` | PASS | `evidence/BV_static.txt:44` |
| Planted estimator (SC1 bridge, lag) | PASS (both fail as required) | `evidence/BV_est.txt:56-57` |
| Planted satellite (companion control; beta_u x2) | PASS | `evidence/BV_companion.txt:71`; `evidence/OB_session_1.log:113` |
| Planted model (a1_i 0.85): 10-year at Q1 = 0.03 + 0.97·h_i within +-0.002, and it falls | PASS | +0.1439 against +0.1442; record 0.2296 (`evidence/BV_plant_i10y.txt:1-2`) |
| MCE patch hygiene (record panel shows 0 edited lines) | NOT MEASURED | The record panel was CACHED (`evidence/BV_A_lit.out:2`), so no record-panel log was written in this run. The 13 changed lines at `:7` are the variant's. |
| Insulation (numbers masked, equation files equal; belief_partner.m untouched) | PASS | `evidence/BV_gen_A.out:4`; `evidence/BV_A_ws.out:2` |
| Literal-site ownership | PASS | 0 unowned (`evidence/BV_static.txt:112`) |

### 2.3 Rulings touched (BV_SPEC §8) and their tests

| ruling | test | verdict |
|---|---|---|
| The insulated belief VAR (closed list) | K-INS | PASS: the design is kept and only coefficients move (`evidence/BV_A_ws.out:2`) |
| §4 4.9 (adjacent, not discharged) | none owed | NOT APPLICABLE |
| R89 | per-coefficient rule; no automatic system drop | PASS (§2.2) |
| CLAUDE.md "never impose a stylised fact against a significant estimate" | filters report, do not drop | PASS: the monotone miss is reported, not dropped (`evidence/BV_companion.txt:83`) |
| R272 (history is actual data) | SC2; no law-generated regressand | PASS: SC2 PASS on every row (`evidence/BV_est.txt:27-55`); each adopted regressand is from dbase.mat (`:7-15`, `:18-19`) |
| R351 / R352 | histories unchanged; fiscal coefficients ported | PASS: SC2 isequaln; phi_g and rho_g PORTED (`evidence/BV_A_apply.log:13-14`) |
| The AU_G_GAP frozen-state verdict | phi_g, rho_g not adopted | PASS: G-FREE phi_g insignificant (t0 -0.68, `evidence/BV_est.txt:135`), so phi_g itself is not FOR THE PRINCIPAL. The separate delta-shift flag (`:138`) is (§2.2, §6 P2) |
| R132 / B1b (partnered beliefs) | belief_partner.m unchanged | PASS (`evidence/BV_A_ws.out:2`) |
| RV104 | re-mint and re-cut the pin; the pin equals the joint | PASS (`evidence/BV_A_pin_check.txt:1`) |
| Rows 2.2 and MC5 | K-RKBB | PASS (`evidence/BV_companion.txt:128`; `evidence/BV_A_pilot_rows.txt:21`) |
| Pinning doctrine | moments reported, nothing pinned to a live moment | PASS: the moments are printed (`evidence/BV_companion.txt:85-121`). No normalisation constant moved (`evidence/BV_A_param_diff.txt:17-20` lists the only four non-h moves, under the header at `:16`). |
| R502 (2026-12-04) | sigma_q stays +0.0042 | Respected: row IS outside set A (`evidence/BV_est.txt:176`); applied value PORTED 0.0042 (`evidence/BV_A_apply.log:11`) |

### 2.4 The spec's predictions (BV_SPEC §5) against the measurement

| prediction | band | measured | verdict |
|---|---|---|---|
| Null patch, no cell moves | byte identity | `cmp` identical (`evidence/BV_static.txt:44`) | PASS |
| R0 eps_i 10-year at Q1 = 0.03 + 0.97·0.190560 = 0.2148 (`evidence/BV_predict_A.txt:1`) | +-0.002 | +0.2142 (`evidence/BV_A_class_table.txt:438`) | PASS |
| R0 eps_i RER peak scales with 6.219814 / 6.240297 = 0.9967, giving -0.8670 (`evidence/BV_predict_A.txt:2`) | +-15 % of the ratio | -0.8561 (`evidence/BV_A_class_table.txt:436`) | PASS (inside the band) |
| R0 and HY eps_i GDP, consumption, investment, unemployment, CPI: signs kept, within +-25 % | +-25 % | §1.5. Largest of these legs: R0 business investment -1.3773 -> -1.3059 [arithmetic: -5.2 %] | PASS |
| MCE, every arm: cells not driven by the 10-year rate unchanged | +-5 % | at most 0.5 % [arithmetic] | PASS |
| eps_s moves with rho_s_belief (adopted 0.9007) | +-15 % | largest R0 eps_s move 8.1 % [arithmetic] | PASS |
| eps_tot_perm, eps_pQ_nm, eps_pibar_au | +-25 % | at most 6.0 % [arithmetic] | PASS |
| eps_c, eps_g, eps_ustar, eps_pop_bar, eps_wdr, eps_tp, eps_eff_bar | +-15 % | at most 4.8 % [arithmetic] | PASS |
| HY no-shock and every standard shock converge | wall | D1 PASS | PASS |
| No long-run level changes (18 R0 arms, Q200 and Q400) | no new FAIL, no new drift | 37 -> 37, 13 -> 13 | PASS |
| The zero set of minted loadings unchanged | exact | 122 -> 122 | PASS |
| Gap constants MOVE and satisfy the identity | 1e-12 | all 6 moved; largest \|residual\| 2.2e-19 (consumption component 3, record and workspace alike), the other five 2.7e-20 or below (`evidence/BV_A_param_diff.txt:32-43`) | PASS |

Unpredicted, reported: the trending components and the mining vector did not move (`h_pac_*_component1`, consumption component 4,
`h_pac_mining` 0 of 6; `evidence/BV_A_param_diff.txt:3-13`). The spec predicted this for the trending components [inferred there] and was
silent on mining.

## 3 Verdict per candidate

| candidate | verdict | deciding line |
|---|---|---|
| Set A (rows QM, PI, U, I, US, S, DW, NMK, DPCOM; 10 coefficients) | **ADOPT** (provisional) | `evidence/OB_bv_base_check_A.txt:19` ELIGIBLE, with every clause read line by line above. Q200 37 -> 37 (`evidence/BV_A_lr_diff.txt:1`); W1, W2, W3e true (`evidence/BV_A_pf_gates.txt:21`, `:34`, `:198`); SIGN LEGS: PASS (`evidence/BV_A_signs.txt:7`) |
| Set B (rows U, US, S) | NOT READ | not owed: A failed no clause (QUEUE.md:123); `evidence/OB_session_1.log:489` admitted B, and session 2 did not run |
| Row IS (lambda_q, sigma_q, delta) | NOT ADOPTED | sigma_q -0.0024103, t0 -2.04, wrong sign (`evidence/BV_est.txt:66`, `:68`); R502 keeps +0.0042 |
| Row PIM (rho_pm, b_pm_s_belief) | NOT ADOPTED | no coefficient significant: rho_pm t0 +1.79 (`evidence/BV_est.txt:95`, `:186`) |
| phi_g, rho_g (G-FREE arm) | NOT ADOPTED | frozen-state verdict; phi_g insignificant, t0 -0.68 (`evidence/BV_est.txt:135`) |
| The G-FREE bc_delta shift > 1 se flag | FOR THE PRINCIPAL (named by BV_SPEC:162-163; it does not block set A) | `evidence/BV_est.txt:138`: imposed-phi_g +0.030096, G-FREE +0.072279, shift +0.0422 (1.04 se), `** SHIFT > 1 SE: FOR THE PRINCIPAL`. Nothing lands from it: delta stays 0.0033 (§6). |
| Read (i), a1_i free | FOR THE PRINCIPAL (a read the spec names; nothing to land) | +0.95374, t against 0.93 +1.16 (`evidence/BV_est.txt:141`) |
| Read (ii), the believed rule set to the live rule | FOR THE PRINCIPAL (a read the spec names; nothing to land) | companion only: w 0.208089, spectral radius 0.945000 (`evidence/BV_companion.txt:345-346`) |
| The monotone believed-rate filter miss | FOR THE PRINCIPAL (named by the spec; it does not block set A) | `evidence/BV_companion.txt:72`, `:75`, `:9` |

## 4 What LAND must carry (batch BV, DESIGN.md stage 5)

**Coefficients applied (dd units, full precision from `evidence/BV_gen_A.out:5-14`):**

| name | ported -> applied |
|---|---|
| bc_alpha_i_belief | 0.0294 -> 0.05040890298536618 |
| bc_beta_u_belief | 0.048 -> 0.02710449302250936 (the satellite types it x100: 2.71044930225094, `evidence/BV_companion.txt:61`) |
| bc_lambda_pi_belief | 0.2578 -> 0.2811250312954653 |
| bc_lambda_q_us_belief | 0.8954 -> 0.9531690168784704 |
| bc_rho_dw | 0.945 -> 0.8960836153747483 |
| bc_rho_nmk | 0.2134 -> 0.23435128190927645 |
| bc_rho_pcom | 0.3839 -> 0.4955302097512829 |
| bc_rho_qm_belief | 0.6301 -> 0.6218355014764111 |
| bc_rho_s_belief | 0.775 -> 0.9007174256118906 |
| bc_rho_u_gap | 0.8261 -> 0.9388498005935549 |

**Staying imposed or ported** (`evidence/BV_A_apply.log:10-52`):
- sigma_q 0.0042 (R502), lambda_q 0.6769 and delta 0.0033 (row IS out whole);
- phi_g_belief 0.0284 and rho_g_belief 0.7399 (frozen state);
- a1_i 0.93 and a2_i 0 (imposed); psi_qm 0;
- psi_qm_wd_belief 0.0467, kappa_pi_belief 5.1182, beta_pc_m_belief 0.0193, gamma_oil_belief 0.0048, okun_coeff -0.1143,
  beta_nmk_xed 0.08 and beta_nmk_c 0.12: insignificant, so kept and disclosed as calibrated;
- rho_pm 0.223 and b_pm_s_belief 54.9 (row PIM out);
- the Okun and sector weights; lambda_pibar 0.93; the steady-state constants.

**Derived values the apply scripts write.** They are not typed by hand. Each must equal the cited value:
- the four literals as `evidence/BV_literals_A.json:16-19`;
- AU_PV_I's weight on AU_I_GAP 0.190559647313;
- the ROW UIP constant 0.29478800786205756 (`:9`);
- the belief US root 0.9531690168784704 at the twelve 0.8954 sites (`:7`);
- the FRB closed form -164.783431281871 (`evidence/BV_companion.txt:126`).

K-RKBB is PASS, so `business_inv.m:56` and `rkbb_ship` keep **0.0442**. They are not re-derived.

**Apply order (BV RUNLIST; `build/BV/tools/bv_ws.sh:61-67`), each with an explicit `--root` to the live tree (nit BV-n7(3)):**
1. `python3 build/BV/apply/apply_bv_generator.py --root <live> --set A`. Token: `APPLY apply_bv_generator: DONE`.
2. `AUSPAC_SAT_FILE=<live>/archive/aux/aux_consumption.mod python3 auspac/aux/make_belief_core.py`, run from the live root. The five
   `.inc` files must `cmp` equal to `evidence/BV_gen_A/`.
3. `python3 build/BV/apply/apply_bv_blocks.py --root <live> --set A`. Token: `APPLY apply_bv_blocks: DONE`. It writes 7 files and creates
   `belief_core_source.m` and `belief_literals.json` (`evidence/BV_A_apply.log:62-71`).
4. `python3 build/BV/apply/apply_bv_review_rows.py --root <live> --set A`. Token: `APPLY apply_bv_review_rows: DONE`. It writes
   `apply_review_rows.m` and `uf_belief_rows_pin.txt` (`:72-75`).
5. Check that `auspac/belief_partner.m` is unchanged (K-INS). Run checkcode on the eight edited `.m` files.
6. Pilot. **Check before any BV3 edit is applied:** the pilot of BV alone returns joint 0fec66756a3e. Two pilots of set A already gave it
   byte for byte (`evidence/BV_A_ws_joint.sha:1`, `evidence/BV3_B0_n2.txt:1`). Then `run_unconditional.sh` and Check RC, `run_light.sh` on
   an UNUSED tag, the forward walls line by line, the 18 R0 long-run arms at Q200 and Q400, the class diff, the scoreboard and the null
   controls.

**Landing tail (QUEUE.md §6; BV RUNLIST:261-280):**
- `python3 build/BV/tools/bv_checkb_repin.py --root $PWD --set A --write`. Token: `CHECKB REPIN: DONE`. On `STOP`, restore the pin (nit
  BV-n7(4)). It is a self-consistency re-pin and is disclosed in the pin file. Three rows move with the adoption (c, ih, pQ_nm); n_nm is
  pre-existing slack (`evidence/BV_A_checkb_repin_dry.txt:3`, `:12`, `:15`, `:18`).
- Not built, owed by hand:
  - `belief_fidelity_verdicts.txt`, `nc_m3c_control.py`, `nc_m4b_control.py`;
  - the `bc_*` provenance rows;
  - the typed literals in `auspac/probes/m1_prestage_probe.m` and `rkb_channel_probe.m`;
  - the comments at `financial.m:195` and `financial.mod:428`.
- No paper prose (the principal's rule of 11-13). Generated tables and Check I counts are refreshed.

**Disclosures owed:**
1. **R502.** sigma_q stays imposed at +0.0042. The re-estimate is -0.0024103 (se 0.00118, t0 -2.04, t_anchor -5.59, t_NW -2.76;
   `evidence/BV_est.txt:66`). Its arms: six dummies -0.0029971 (t -2.84), no dummies -0.0021249 (t -1.64), to 2019Q4 -0.0037491 (t -2.73)
   (`:100-102`); G-OMIT -0.0019994 (t -1.99) (`:139`); the reference window -0.0017953 (t -1.54) (`:159`).
2. **Row IS kept whole.** lambda_q stays 0.6769, although the data put it at 0.090443 (t0 +1.00, t_anchor -6.47; `evidence/BV_est.txt:65`,
   `:68`). delta stays 0.0033.
3. **Calibrated coefficients inside adopted rows.** Seven are kept as calibrated (§4 list). Three of them have a t_anchor beyond 1.96
   while insignificant against zero, so the data reject the ported value but cannot sign the coefficient:
   - okun_coeff, t_anchor +3.64 (`evidence/BV_est.txt:78`);
   - beta_nmk_xed, -2.29 (`:90`);
   - beta_nmk_c, -2.25 (`:91`).
4. **Statistic choice.** The pre-registered rule uses the classical t. The Newey-West t is below 1.96 for three adopted coefficients:
   lambda_pi 1.81, beta_u_belief 1.53, rho_nmk 1.33 (`evidence/BV_est.txt:72`, `:81`, `:89`). Row I has DW 0.84 (`:82`).
5. **The monotone believed-rate filter fails** on set A, as it already does on the ported core (`evidence/BV_companion.txt:72`, `:9`).
   It is reported, not dropped (R89).
6. **rho_s_belief 0.9007 departs from the live au_s_rho 0.775.** The satellite's "= live rho_s" equality no longer holds (QUEUE I-3).
   The OE3 memo must name it too.
7. **The belief US root 0.9532 against the live au_lambda_q_us 0.8057** (BV_SPEC:88). The FRB closed form on AU_BS_YHAT_US moves from
   -115.088559310983 to -164.783431281871 (`evidence/BV_companion.txt:52`, `:126`).
8. **Row PIM not adopted** (rho_pm t0 +1.79), with AU_PI_M read under the FRAME-EXCEPTION (`evidence/BV_est.txt:4`). The model's
   unconditional sd of AU_PI_M is 4.0353 against the data's 2.0804 (`evidence/BV_companion.txt:100`).
9. **phi_g and rho_g ported** (frozen state). G-FREE phi_g is -0.010235 (t0 -0.68, t_anchor -2.57). Freeing phi_g shifts bc_delta by
   +0.0422 (1.04 se), flagged FOR THE PRINCIPAL by the probe and the spec (`evidence/BV_est.txt:135-138`; BV_SPEC:162-163). It is open
   with the principal (§6) and changes nothing that lands. delta stays 0.0033.
10. **K-RKBB PASS.** The 0.0442 user-cost literal is kept inside the house tolerance (reduced forms 0.04293 and 0.04492; w 0.190560).
11. **Moves on the record's class table.** No sign or verdict changes. The largest move is R0 eps_i government consumption, -0.0852 ->
    -0.0765 (`evidence/BV_A_panel_diff.txt:2`). Comparator: eps_i exports stay OUTSIDE their band (-0.95..-0.16) in all three regimes, as on
    the record (line 413 in both files).
12. **W3e SMALL hosts.** AU_PQ_NM E(L2) is 8.153e-06 against the floor 9.531e-06 (record 8.209e-06). AU_HH_COR is 1.316e-06
    (`evidence/BV_A_pf_gates.txt:177`, `:187`).
13. **Host parameters re-estimated by the pilot on the new core:**
    - au_s_mom 0.237198023293306 -> 0.237145646593821;
    - au_pq_pac_L1 0.594347602372302 -> 0.594361903384294;
    - au_pq_pitar 0.375238221907779 -> 0.375231582622872;
    - the pq growth-neutrality correction (`evidence/BV_A_param_diff.txt:17-20`).
    au_sp_rho does not appear among the moved parameters (`:16-20`; pilot 0.3544, `evidence/BV_A_pilot_rows.txt:27`).
14. **Check B re-pinned** against the new mint (provisional decision), item above.
15. **The workspace class table closes `FAIL` on P5** (`evidence/BV_A_class_table.txt:752`). The probe's model invariant holds (entry =
    exit 0fec66756a3e, `:742`). The failing leg is `archive/ clean: 0` (`:745`); the record prints 1. `~/AUSPAC_devws` has no `.git` and the
    live `archive/` is clean (`git status --porcelain archive/` gives 0 lines), so this is a workspace artefact [inferred]. The light battery
    in the live tree re-reads it.

## 5 Dependencies on other rows

- **BV3 (QUEUE I-1).** BV3's base is `bv2 A` (`evidence/OB_bv3_base.txt:1`), and this verdict is ADOPT. The two agree, so BV3's
  BV2-base reads stand and its record-base reads are not needed. B0 reproduced set A's joint (`evidence/BV3_B0_n2.txt:1`).
- **I-9.** On the BV2 base, BV3-W1 reads the investment speed on the new weight w 0.190560 with the **old** literal 0.0442: K-RKBB PASS,
  no re-derivation.
- **BV3 and I-8.** The MC14 component-1 constants did not move (`evidence/BV_A_param_diff.txt:31`, `:33`, `:37`, `:39`), except pq's,
  0.00234435667091663 -> 0.00234429324888987 (`:42`).
- **OE1, OE2, OE3 (I-1).** Every Tier D number of theirs is on b7e77fdc54fb. Batch OE lands on the BV record, and its light battery is
  then the only read of the OE changes on that record. OE3's IO must be re-read on the BV record (OE3_SPEC:274).
- **OE3 (I-2).** au_sp_rho is not among the parameters the BV pilot moved (`evidence/BV_A_param_diff.txt:16-20`), so OE3-P's S3 value
  0.3544026772756249 stays valid on the BV record [inferred from the diff listing every moved parameter].
- **OE3 (I-3).** rho_s_belief adopted at 0.9007: the belief and live s_gap laws part company. Both memos name it.
- **OE3 (I-4).** BV weakens the R0 eps_i appreciation from -0.8699 to -0.8561 (line 436 in both class tables). BV plus IO has not been
  read jointly.
- **I-7.** The W3e AU_PQ_NM headroom on the BV base is 9.531e-06 minus 8.153e-06 [arithmetic: 1.378e-06], against 1.3e-06 on the record
  (QUEUE.md:408). BV3-W2, OE2.P and OE3-W share it.
- **R502** settles the IS row. Session 1's sets already assumed it, and nothing re-runs (register §1.-1239).

## 6 What I could not determine

The four items for the principal come first. The spec names each as the principal's. None is a kill clause or a wall, so the provisional
ADOPT of set A does not wait on them.

- **(P1) The monotone believed-rate filter.** The reference's monotone believed-rate retention filter fails on set A and on the ported
  core alike (`evidence/BV_companion.txt:9`, `:72`; BV_SPEC:338-341). The choice:
  - (a) land set A as read: radius 0.953169, monotone NO, every wall and long-run clause passed (§2);
  - (b) revert row U to rho_u_gap 0.8261, which restores monotone (`:75`) but overrides an estimate with t0 +39.69 (`evidence/BV_est.txt:77`).
    R89 forbids that, and no workspace read of (b) exists.

  This adjudication takes (a) provisionally.
- **(P2) The G-FREE bc_delta shift** (BV_SPEC:162-163). Freeing phi_g moves the IS row's unrestricted delta from +0.030096 to +0.072279,
  a shift of +0.0422 or 1.04 se (`evidence/BV_est.txt:138`). The other two IS coefficients shift by less than one se: lambda_q 0.06 se,
  sigma_q 0.97 se (`:136-137`). Under the pre-registered rule nothing lands from this flag. Row IS is out whole because its sigma_q is not
  adopted (R502, register §1.-1239), and a row is adopted whole (BV_SPEC:336). Even taken alone, the primary delta is insignificant,
  t0 +0.74 (`evidence/BV_est.txt:67`), so R89 would keep the ported value. The G-FREE delta frees phi_g, which the AU_G_GAP frozen-state
  verdict keeps ported until there is a ruling about production (BV_SPEC:122-128). G-FREE's own t for delta is [not found]: the probe
  prints only the shift. R502 rules on sigma_q alone, so it does not settle this flag. The choice:
  - (a) note the flag and keep delta at 0.0033 with the row, as applied (`evidence/BV_A_apply.log:10-52`). The disclosure says the IS row's
    delta is conditional on the imposed phi_g 0.0284;
  - (b) treat the shift as a reason to reopen the AU_G_GAP frozen-state verdict, which is a production ruling outside this row. Set A
    stays as read because its rows are fitted one equation at a time, by OLS. The SUR is a read only (`evidence/BV_est.txt:143`).

  This adjudication lands under (a) provisionally.
- **(P3) Read (i), a1_i free** (BV_SPEC:139-140). a1_i +0.95374 (se 0.0204), t against the imposed 0.93 +1.16. Conditional on it,
  alpha_i_belief +0.052011 (t +3.19) and beta_u_belief +0.023139 (t +1.79) (`evidence/BV_est.txt:141`). The choice: keep a1_i 0.93 imposed
  (what lands, with alpha_i 0.05040890298536618 and beta_u 0.02710449302250936), or free it. Freeing it is not adoptable here
  (`au_pac.mod:1121-1130`, quoted at `:141`), and beta_u would then fall below 1.96.
- **(P4) Read (ii), the believed rule set to the live rule** (BV_SPEC:139-140). Companion only: K-RKBB PASS with w 0.208089 and reduced
  forms 0.04437 / 0.04631 against 0.0442, and spectral radius 0.945000 (`evidence/BV_companion.txt:345-346`). Against these, set A on the
  ported rule has w 0.190560 and spectral radius 0.953169 (`:128-129`). No workspace read of (ii) exists. The choice: keep the ported
  believed rule (what lands), or set it to the live rule, which would need its own read.

The things I could not determine:
- **The scoreboard's D0 is NOT MEASURED** in the workspace (`evidence/BV_A_scoreboard.txt:156`). Only D1 to D3 of that scoreboard are
  the set's own (nit BV-n4).
- **D3 shows 20 standing and 0 regained** (`evidence/BV_A_scoreboard.txt:97`), against RDRL1's marker of 21 standing and 5 regained
  (`auspac/ledger/RDRL1.done:13`). The INSIDE counts also differ (22/19/21 against 21/17/20, `:9-11` there). Instrument changes D17 and D19
  followed RDRL1 (register CURRENT STATE), and the cell-by-cell read against the live record table shows no verdict change. I could not
  attribute the count differences between the instrument and the model from the files on disk.
- **The MCE patch-hygiene control** (record panel with 0 edited lines) is NOT MEASURED: the record panel came from cache.
- **The mining minted vector.** I could not establish whether its 6 entries load any belief-core state; they did not move
  (`evidence/BV_A_param_diff.txt:13`).
- **Whether `consumption.m`'s C-T16b and `belief_core_dbase.m`'s `pprod('rho_nmk')` and `pprod('rho_dw')` branches stay harmless.** The
  build flags them [inferred harmless] (BV RUNLIST:282-284). The provenance print shows both series from dbase.mat
  (`evidence/BV_est.txt:13-14`), so those branches did not run in this read.
- **The run-time amendments that touch BV, R1-2 and R1-3** (QUEUE.md:516-517), do not change what a read can show:
  - R1-2: the first B3 run crashed in `local_cond` (`evidence/superseded/20261204_110210_S1_B3/BV_est.log`, errors at lines 94-100) and
    wrote no JSON. Its partial E1 table is identical to the measured one.
  - R1-3: the first D4 run left a class table without its token and is superseded
    (`evidence/superseded/20261204_125403_S1_D4/BV_A_hy.out:2`). The re-run used the same workspace joint 0fec66756a3e
    (`evidence/BV_A_hy.out:1`).

## Revision (2026-12-04, after the verifier's STOP)

The verdict is unchanged: set A ADOPT (provisional), with the same ten coefficients and the same imposed list. I checked each of the
verifier's findings against the files.

**Accepted and fixed:**
1. **K-GN (b) residual bound.** The verifier is right. `evidence/BV_A_param_diff.txt:35` prints -2.2e-19 for consumption component 3 in
   both the record and the workspace, not "at or below 2.7e-20". I corrected §1.4, §2.2 and §2.4 to give each residual and the largest,
   2.2e-19. The PASS against 1e-12 stands (`:44`).
2. **Moved not-passing long-run rows.** The verifier is right that the three-row list was incomplete. It understated the movement too:
   it counted 17 FAIL rows (11 at Q200, 6 at Q400). A row-by-row comparison gives 12 FAIL-class rows at Q200, not 11. The twelfth is the
   `MOVING HDEP` row eps_g AU_KB_NM at `:455` (+0.009011 -> +0.009032), which R70 classes as a FAIL. Every one of the 37 Q200 and 13 Q400
   not-passing rows moved in value, the `CONVERGING HDEP` rows included. §2.1 now tables all 18 FAIL-class rows and lists the lines of the
   32 converging ones. It also reports four passing rows whose verdict word changed between `PASS` and `PASS HDEP` (`:421`, `:501`, `:558`,
   `:559`), which the earlier text did not mention. None of this changes clause 4: no row moved between passing and not passing.
3. **The G-FREE bc_delta flag.** The verifier is right. BV_SPEC:162-163 names a shift above one se as FOR THE PRINCIPAL, the probe prints
   it so (`evidence/BV_est.txt:138`), and R502 (register §1.-1239) rules on sigma_q alone. "NOT ADOPTED (moot)" had no authority. It is
   now FOR THE PRINCIPAL in §3, a FLAGGED row in §2.2, item P2 in §6 with both options and their numbers, and disclosure 9 is reworded. It
   does not block set A: it is a flag, not a kill clause, and delta stays 0.0033 under either option.
4. **The opening paragraph contradicted §3.** It now names all four items FOR THE PRINCIPAL: P1 the monotone filter, P2 the delta flag,
   P3 Read (i), P4 Read (ii). §6 gives each with its numbers.
5. **Off-by-one on `BV_A_param_diff.txt`.** In §1.4 ("other parameters moved") and in §2.3 (pinning doctrine) the four moved parameters
   are now cited at `:17-20`, under the header at `:16`. §1.4 now names the fourth parameter, the pq GN correction.

**Partly rejected:**
6. **§1.5's "QUEUE.md D1" citation.** The verifier is right that `class_table_diff3.py`'s reading of the live record is supported by
   `build/BV/tools/bv_ws.sh:159` and not by QUEUE D1, and the citation is corrected. It is wrong that QUEUE D1 does not say this for
   `bv_signs.py`. `runs/QUEUE.md:119` (step D1) runs `bv_signs.py i10y ... auspac/probes/class_table_report.txt`, so the live report is the
   record that the planted-control read uses. §1.5 now cites both, and notes that `bv_signs.py signs` reads only the set's own table
   (`bv_ws.sh:157`).
