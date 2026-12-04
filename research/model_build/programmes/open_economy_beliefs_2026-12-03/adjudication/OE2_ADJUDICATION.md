<!-- model-sha1: b7e77fdc54fb9b326ed715d153d72bcaef8b8f2a | repo-head: bf1ff92 | flags:  | written: 2026-12-04 -->
# OE2 adjudication: trade elasticities, `au_theta_feer` and row FQ (programme OB, register §1.-1238, WF-2)

Paths: `EV` = `research/model_build/programmes/open_economy_beliefs_2026-12-03/evidence/`, `SPEC` = `specs/OE2_SPEC.md`, `QUEUE` =
`runs/QUEUE.md`, `DESIGN` = `DESIGN.md` (all in the programme folder). Every number below is copied from the cited line. Lines marked
[inferred] are my arithmetic on cited numbers; they decide nothing on their own.
Record: joint b7e77fdc54fb (light RDRL1). Every OE2 read ran on that record. The W1 workspace joint differs from it in the two OE2.T lines
only (`EV/OE2W1_ws_joint_diff.txt:1-8`).

**Run-time amendments that touch OE2 (QUEUE section 8).** R1-1 (B8) and R1-6 (G1) were false stops: an ANSI-coloured `FRESH` token
failed a grep. For B8 the superseded files are complete probe outputs (`superseded/20261204_110414_S1_B8/OE2_P1_estimates.txt`,
12683 bytes, and `OE2_P1.log`, 12808 bytes, the same sizes as the live files). `diff` against `EV/OE2_P1_estimates.txt` differs at
line 1 only (run 11:03:39 against 11:04:19), and the two logs differ at line 5 only, the same time stamp. For G1 the superseded
`superseded/20261204_154415_S4_G1/OE2_queue.out` holds three lines, and `:3` is the STOP. Neither amendment changes what a read can
show. R1-2 to R1-5, R1-7 and R1-8 touch BV, BV3 and OE3 only. No superseded file is used below.

**Nulls.** D0 and Q4N are OE1-T0 and OE1-T2null (QUEUE Q-b). `cmp` shows them byte-identical (`OE2D0_lr_report.txt` =
`OE1_T0_lr_report.txt`; `OE2Q4N_lr_report.txt` = `OE1_T2null_lr_report.txt`). T0 is a clean null: `EV/OE1_T0.out:4` "(0 line(s)
changed)", `:7` "DEV PANEL DIFF: 0 sign, 0 move", and `:2` record panel CACHED. The gate is `EV/OE2_queue.out:21`, `:35`, LRCHECK PASS.

## 1 Digest

| # | quantity | value | source |
|---|---|---|---|
| P1 | self-checks E1, I1, OE1_date, T1 | PASS ×4 | `EV/OE2_P1_estimates.txt:11, :71, :86, :216` |
| P2 | E1 gamma (shipped), NW t | 0.535739208131, 5.81845955683 | `OE2_P1_estimates.txt:13, :15` |
| P3 | E4 DOLS gamma; t against 0; t against 0.5357 | 0.566263629496; 5.55092554494; 0.299222449532 | `:45, :47, :48` |
| P4 | E5 ADF on E1 residual; 5 % cv | -4.33426831513; -4.04559481928 (rejects) | `:56, :58, :60` |
| P5 | E2 free world-demand elasticity; t against 1 | 0.722083443232; -1.69148639461 | `:28, :30` |
| P6 | E3 gamma to 2019Q4; t vs record; E5_E3 ADF / cv5 | 0.61790527961; 1.5138086224; -3.886772576 / -3.90741020284 (does NOT reject) | `:34, :37, :62, :64, :66` |
| P7 | I2(s) non-energy, energy slopes (t) | -0.758313426064 (t -15.72), +0.0726206444956 (t 2.67) | `:101, :103, :105, :107` |
| P8 | I2(c) non-energy, energy slopes (t) | -0.751441345572 (t -16.54), +0.0463556483665 (t 1.70) | `:138, :140, :142, :144` |
| P9 | I3(s) composite slope; I4s3 ADF / cv5 | -1.00435149311 (t -15.52); -2.32275023885 / -3.51062468859 (does NOT reject) | `:125, :127, :131, :133, :135` |
| P10 | I3(c) composite slope; t vs ref -0.8615; I4c3 ADF / cv5 | -0.952382854104 (t -17.63); -1.68252220206; -4.06774571562 / -3.94779673679 (REJECTS) | `:166, :168, :169, :172, :174, :176` |
| P11 | I4s, I4c (two-slope forms) ADF / cv5 | -2.514208681 / -4.01179901456; -3.73457586267 / -4.39377132327 (neither rejects) | `:112, :114, :153, :155` |
| P12 | shipped import gap ADF (control) | -2.12318524312; ADF(1) -2.52480173223 | `:193, :199` |
| P13 | T2 pass-through b; t vs 0.56; b without trends | 0.579140329724; 0.382528083113; 1.44099370325 | `:227, :230, :234` |
| P14 | T4 form (p) ADF / cv5; form (n) ADF / cv5 | -4.08559791166 / -4.31145744507 (does NOT reject); -2.40759968943 / -3.34800469897 | `:257, :259, :261, :251, :253` |
| P15 | T4h control (homogeneity at 0.56) ADF; ADF(1) | -2.64668125106; -2.391232802 | `:265, :271` |
| P16 | devset decisions | OE2.X CANDIDATE: NO; OE2.M CANDIDATE: CONDITIONAL_OE1, ADOPTION FOR_THE_PRINCIPAL; OE2.P CANDIDATE: NO | `EV/OE2_devset.txt:8, :21, :22, :26` |
| P17 | OE1's token (the input to rule M3) | form=c verdict=FOR_THE_PRINCIPAL dateA=2022Q1 pairA=0.3037049988,0.0804000000 k10=FIRES | `EV/OB_session_1.log:129` |
| T1 | theta: reference / RVT4 control / live | 0.5894640047 / 0.6747650521 / 0.6719462412 (live - rvt4 = -0.002819) | `EV/OE2_theta.txt:1-3` |
| T2 | SET none (the D3 set): theta, denominator, s.e., t vs 0.5895, K8 | 0.671946, 0.165081, 0.0416, +1.98, PASS | `OE2_theta.txt:8` |
| T3 | K7 t as the devset carried it | THETA_T='1.9840', K7='PASS' | `EV/OE2_devset.env:8-9` |
| T4 | SET M (form c, composite), the D2B theta | 0.584746, t -0.12 (K7 FAIL) | `OE2_theta.txt:13`; `OE2_devset.txt:31` |
| F1 | row FQ's rule at the live theta: `au_feer_qm`; control NFA at Q200 | 0.2794; -0.00248 | `EV/OE2_queue.out:32`; `EV/OE2_FQ_w0.2794.txt:41` |
| F2 | the same in W1 (workspace) | 0.2794; NFA Q200 -0.00293 | `EV/OE2W1.out:2`; `EV/OE2W1_qm_trend.txt:40` |
| C1 | D1 planted control: eps_s exports; null vs record | -1.8972 (band -2.2..-1.6) PASS; -0.9666 vs -0.9666 PASS | `EV/OE2_D1_control.txt:1-2` |
| D3a | D3 edit | au_theta_feer 0.5894640047284505 -> 0.6719462411824334; au_feer_qm 0.186 -> 0.2794 | `EV/OE2D3.out:4-5` |
| D3b | D3 Q200, not passing null -> D3 | 37 -> 37 | `EV/OE2D3_lr_diff.txt:1` |
| D3c | the one re-verdict | eps_ustar_B AU_K tol 0.01: CONVERGING HDEP +0.000763 -> MOVING HDEP -0.000238 | `OE2D3_lr_diff.txt:2` |
| D3d | that row in full (dev@T/2, dev@T-40, dev@T): null / D3 | +0.140863, +0.011819, +0.000763 / +0.138559, +0.009841, -0.000238 | `EV/OE2D0_lr_report.txt:589`; `EV/OE2D3_lr_report.txt:589` |
| D3e | R0 SUMMARY FAIL count: null / D3 / W1 | 12 / 13 / 13 | `OE2D0_lr_report.txt:881`; `OE2D3_lr_report.txt:881`; `EV/OE2W1_lr_report.txt:881` |
| D3i | the report's own definition | "MOVING = inside the band but still travelling through it -- a FAIL (R70)" | `OE2D3_lr_report.txt:5-6` (the same at `OE2D0_lr_report.txt:5-6`) |
| D3j | the same row in W1 | +0.138565, +0.009842, -0.000239 MOVING HDEP | `OE2W1_lr_report.txt:589` |
| K4s | the spec's K4 leg 2, pre-registered | "the R0 FAIL count on the report's SUMMARY line does not rise above the D0 null's ... the counter counts MOVING, so the same counter is read on both runs" | `SPEC:322-325` |
| R96 | the landing checker's slow-mode rule: arm, object, cap, this row's reference | eps_ustar_B in R96_ARMS; AU_K in R96_OBJS; R96_CAP 3.0 (so 0.03 here [inferred]); LR_REF 0.006793 | `auspac/aux/check_lr_neutrality.py:71, :75-77, :101-102`; `auspac/aux/lr_pin.txt:335` |
| D3f | Q400 not passing null -> D3; the one change | 13 -> 12; eps_ustar_B AU_NFA_GDP FAIL -0.069860 -> PASS -0.038888 | `EV/OE2Q4D3_lr_diff.txt:1-2` |
| D3g | Q400 SUMMARY FAIL null / D3; AU_K at Q400 null / D3 | 6 / 5; PASS -0.000484 / PASS -0.000544 | `EV/OE2Q4N_lr_report.txt:881, :589`; `EV/OE2Q4D3_lr_report.txt:881, :589` |
| D3h | D3 panel diff | 6 sign, 18 move, 13 peak-quarter | `OE2D3.out:31` |
| K4 | AU_RW_L Q200, null -> D3: eps_pop_bar_B, eps_part_bar, eps_hours_bar, eps_ustar_A, eps_eff_bar | -0.015358 -> -0.034355; -0.016293 -> -0.035291; -0.016247 -> -0.035245; -0.006707 -> -0.026360; -0.015172 -> -0.034174; all PASS (tol 0.05) | `OE2D0_lr_report.txt:63, :109, :155, :201, :247`; `OE2D3_lr_report.txt` same lines |
| K4r | real_wage Q200, null -> D3: eps_pop_bar_B, eps_part_bar, eps_ustar_A, eps_eff_bar (required +1) | -0.006320 -> -0.027432; -0.007505 -> -0.028618; -0.001380 -> -0.023281; +0.993620 -> +0.972501; all PASS | `OE2D0_lr_report.txt:62, :108, :200, :246`; `OE2D3_lr_report.txt` same lines |
| K4h | real_wage Q200 on eps_hours_bar (required +1), null -> D3: REPORT in both runs, not scored | +0.992550 REPORT -> +0.971437 REPORT | `OE2D0_lr_report.txt:154`; `OE2D3_lr_report.txt:154` |
| K4u | AU_U_GAP Q200 (pp), null -> D3: eps_pop_bar_B, eps_part_bar, eps_hours_bar, eps_ustar_A, eps_eff_bar, eps_pop_wdr, eps_eff_wdr | -0.004175 -> -0.008436; -0.004333 -> -0.008594; -0.004324 -> -0.008586; -0.000167 -> -0.004637; -0.004095 -> -0.008357; +0.001797 -> +0.001797; +0.001878 -> +0.001877; all PASS | `OE2D0_lr_report.txt:51, :97, :143, :190, :235, :282, :328`; `OE2D3_lr_report.txt` same lines |
| K5 | AU_KB_NM Q200 (already FAIL), null -> D3: eps_pop_bar_B, eps_part_bar, eps_hours_bar, eps_ustar_A (req 1.038283), eps_eff_bar | 0.915356 -> 0.889778; 0.914317 -> 0.888738; 0.914353 -> 0.888775; 0.965864 -> 0.939080; 0.913816 -> 0.888229 | `OE2D0_lr_report.txt:42, :88, :134, :180, :226`; `OE2D3_lr_report.txt` same lines |
| W1a | W1 apply, checkcode, pilot gate | APPLY OE2: DONE rows=T; CHECKCODE DONE bad=0; PILOT GATE: ALL PASS | `EV/OE2W1_apply.log:2`; `EV/OE2W1_checkcode.log:5`; `EV/OE2W1_pilot_gate.txt:195` |
| W1b | Check RC | PASS (YUP -0.0122795745093, NADD -0.000448767781354; terminal AU_Y_GAP +0.001088 %, AU_U_GAP +0.000801 pp) | `EV/OE2W1_checkRC.txt:1` |
| W1c | walls | WALL W1 : true; WALL W2 : true; WALL W3e : true; PF GATES: ALL WALLS PASS | `EV/OE2W1_pf_gates.txt:21, :34, :198, :206` |
| W1d | W3e R492 floor; AU_PQ_NM E(L2) | floor 9.531e-06; 8.162e-06 (SMALL, disclosed) | `OE2W1_pf_gates.txt:176, :187, :190` |
| W1e | W1 Q200 against D0 | 37 -> 37; the same eps_ustar_B AU_K row MOVING -0.000239 | `EV/OE2W1_lr_diff.txt:1-2` |
| W1f | W1 panel diff | 6 sign, 18 move, 13 peak-quarter | `EV/OE2W1_panel_diff.txt:25` |
| S1 | +100 bp, W1, R0: GDP, consumption, unemployment, CPI y/y, RER | -0.336499, -0.303031, +0.119203, -0.128014, -0.869854 | `EV/OE2W1_panel.csv:107, :108, :115, :118, :121` |
| S2 | +100 bp, W1, MCE: same legs | -0.332619, -0.316209, +0.204918, -0.192855, -0.873744 | `OE2W1_panel.csv:309, :310, :317, :320, :323` |
| X1 | exports: eps_s R0/MCE; eps_wdr R0/MCE (W1) | -0.966587 / -0.942569; +0.265322 / +0.257048 | `OE2W1_panel.csv:23, :219, :98, :299` |
| X2 | the same in the null | -0.966611 / -0.942587; +0.276326 / +0.268459 | `EV/OE1_T0_panel.csv:23, :219, :98, :299` |
| X3 | RER on eps_wdr R0/MCE: null -> W1 | -0.572439 -> -0.641195; -0.562009 -> -0.623967 | `OE1_T0_panel.csv:106, :307`; `OE2W1_panel.csv:106, :307` |
| X4 | RER on eps_eff_bar R0/MCE: null -> W1 | +0.592333 -> +0.660579; +0.562207 -> +0.614157 | `OE1_T0_panel.csv:196, :403`; `OE2W1_panel.csv:196, :403` |
| X5 | GDP on eps_wdr: R0 record -> W1; MCE W1 | +0.0397 @Q4 -> -0.0514 @Q89 (SIGN); +0.0446872 @Q4 | `OE2W1_panel_diff.txt:21`; `OE2W1_panel.csv:293` |
| X6 | the other sign changes in W1 | MCE eps_pop_bar/B CPI y/y -0.0973 -> +0.0936; MCE eps_pop_bar/B i10y -0.0147 -> +0.0233; MCE eps_ustar/A i10y -0.0187 -> +0.0281; MCE eps_wdr business investment -0.0866 -> +0.0986; R0 eps_wdr dwellings -0.0171 -> +0.0218 | `OE2W1_panel_diff.txt:3, :4, :6, :8, :20` |
| M1 | D2A (OE1 pair alone) Q200; SUMMARY | 37 -> 37; 12 FAIL | `EV/OE2D2A_lr_diff.txt:1`; `EV/OE2D2A_lr_report.txt:881` |
| M2 | D2B (OE1 pair + OE2.M) Q200; SUMMARY | 37 -> 40; 13 FAIL | `EV/OE2D2B_lr_diff.txt:1`; `EV/OE2D2B_lr_report.txt:881` |
| M3 | D2B's newly not-passing rows | eps_s AU_HH_COR PASS -0.009895 -> FAIL -0.011198; eps_s AU_M PASS -0.009189 -> FAIL -0.010572; eps_s AU_IB PASS +0.000164 -> CONVERGING +0.000395; (eps_i AU_NFA_GDP FAIL MOVING +0.470397 -> CONVERGING +0.403840) | `OE2D2B_lr_diff.txt:2-5` |
| M4 | D2A, the same eps_s rows | AU_HH_COR -0.009702 PASS; AU_M -0.008981 PASS | `OE2D2A_lr_report.txt:501, :504` |
| M5 | D2 Q400 (D2B set) | 13 -> 13; SUMMARY 6 FAIL | `EV/OE2Q4D2_lr_diff.txt:1`; `EV/OE2Q4D2_lr_report.txt:881` |
| R1 | OE2.R launch export shares (non-resource, resource, farm) | 0.4108, 0.5422, 0.0471 | `EV/OE2_P2_comp.txt:4` |
| R2 | OE2.R eps_s at Q4: AU_X, AU_X_NR; held FR-BDF shape at Q8: AU_X, AU_X_NR | -0.9619, -2.6166; -1.5121, -3.9831 | `OE2_P2_comp.txt:8-9, :90-91` |
| R3 | held-shock solve miss, pass 2 | 0.00017 pp of AU_S_GAP | `OE2_P2_comp.txt:85` |
| CAP | workspace-pilot slots used at the end of RUN-1 | 6 of 6 (W3 DROPPED by the cap) | `EV/OB_session_6.log:30-31` |

## 2 Clause by clause

### 2.1 The candidates that never formed

- **OE2.X** (the export elasticity). K1 PASS (E1, P1). K2: gamma_DOLS 0.5663, t 5.55, has the theory sign (P3). The spec's entry
  condition, "only if it differs from 0.5357 at 1.96" (`SPEC:113`), fails: t +0.30 (P3; `OE2_devset.txt:7`). K3 E5 PASS (P4).
  **No candidate.** 0.5357 is not rejected.
- **OE2.P** (the pass-through). K2 PASS: b 0.5791, t 11.57 (P13). **K3 FAIL**: T4 form (p), the form that decides (`SPEC:240`), gives
  ADF -4.09 against -4.31 and does not reject (P14). **No candidate** (`OE2_devset.txt:25-26`), as the spec expected (`SPEC:239`).
  The R427 control reproduces: form (n) -2.41 against the register's "EG ADF -2.4"; homogeneity ADF(1) -2.39 (P14, P15). `au_pmne_w`
  stays PORTED 0.44. Theta keeps `pt_ne` 0.56 (K3).
- **OE2.M** (the import elasticities, rule M).
  - M1 PASS. The energy slope is positive in both forms (P7, P8), so the composite slope is read (I3), and it is negative and
    significant in both forms (P9, P10). The note at `OE2_devset.txt:14` is disclosed: the raw energy slope is significant in (s) and
    not in (c).
  - M2/M3:
    - form (s) does not reject in either sub-form (P9, P11). The shipped gap does not reject either (P12, the DESIGN control).
    - form (c) composite rejects (P10).
    - So OE2.M is **CONDITIONAL on OE1 (c)** (`OE2_devset.txt:16, :22`).
  - OE1's token reads verdict=FOR_THE_PRINCIPAL with k10=FIRES (P17). By QUEUE provisional decision S2d, OE2.M is therefore FOR THE
    PRINCIPAL and is kept out of D3, FQ and the provisional W1 set (`OE2_devset.txt:21, :34`).
  - The D2 reads still ran. See 2.3.

### 2.2 OE2.T: `au_theta_feer` at the live elasticities, with `au_feer_qm` by row FQ's rule (D3, Q4D3, W1)

The set: au_theta_feer 0.6719462411824334, au_feer_qm 0.2794, nothing else (D3a, F1). No elasticity moved, so this is SET none (T2).

| clause | verdict | number |
|---|---|---|
| Adoption 1: an estimate in the block's frame, significant, with its t against the value replaced | PASS | Theta is derived. Its one estimated input is gamma_xnr (E1, t 5.82, P2). Its t against 0.5895 is +1.98 (T2, T3) |
| Adoption 2: pilot gate, then Check RC after recalibration | PASS | W1a, W1b |
| Adoption 3: converges in R0, MCE, HY; W1, W2, W3e TRUE | **PASS for R0 and MCE. HY NOT MEASURED** | W1c; W3e inside the R492 floor (W1d). HY is not read before the landing battery (`SPEC:250`). The OE2 runs printed no HY artefact |
| Adoption 4, Q200: no R0 row among the 18 arms newly FAILS | **FAIL** | Not passing 37 -> 37, so no row is newly NOT PASSING (D3b). But one row newly FAILS: eps_ustar_B R0 AU_K goes CONVERGING (accepted) -> MOVING, which the report defines as a FAIL (D3c, D3i), and SUMMARY goes 12 -> 13 (D3e). Its terminal value, -0.000238, is inside its 0.01 tolerance (D3d). See 2.2.1 |
| Adoption 4, Q400: no new drift | PASS | 13 -> 12 not passing. The only change is an improvement (D3f). SUMMARY 6 -> 5 (D3g) |
| Adoption 5: sign legs on +100 bp in all three regimes | **PASS for R0 and MCE. HY NOT MEASURED** | RER appreciates, U rises, GDP, C and CPI fall (S1, S2). No eps_i cell is in either panel diff (W1f, D3h) |
| Adoption 6: tests of the reopened rulings | **FAIL** (RV4/D4's test) | RV4/D4 (1.-1236): its test is K4 below ("D4's closing test", `SPEC:322`), and K4 leg 2 fails. The other rulings' tests pass: 1.-518: the world-demand arms' gaps hold (K4u: eps_pop_wdr, eps_eff_wdr unchanged). 1.-1161: the supply arms' long run holds (K4, K4r) and the global twins' AU_KB_NM PASS (`OE2D3_lr_report.txt:272, :318`). R491: judged on the permanent arms and the walls |
| K1, K2, K3 | NOT APPLICABLE | No elasticity changes in this set |
| K4 leg 1: the ten real-wage and AU_RW_L rows | **PASS** (no row newly FAILS) | Nine rows are scored and all nine PASS at Q200 in both runs (K4, K4r). The tenth, real_wage on eps_hours_bar, is REPORT (not scored) in both runs, +0.992550 -> +0.971437 (K4h). The largest scored value is AU_RW_L on eps_part_bar, -0.035291 against 0.05. The nine failures of 12-02 do not recur on RDRL1 |
| K4 leg 2: R0 SUMMARY FAIL count no higher than the null's | **FAIL: the kill fires** | 12 -> 13 (D3e). The only contributor is eps_ustar_B AU_K, CONVERGING -> MOVING (D3c). The spec pre-registered that this counter counts MOVING (K4s). See 2.2.1 |
| K4 leg 3: unemployment gaps on the supply and world-demand arms | PASS | All inside 0.05 pp. The largest move is 0.00447 pp, eps_ustar_A -0.000167 -> -0.004637 (K4u; `OE2D0_lr_report.txt:190`, `OE2D3_lr_report.txt:190`) [inferred difference], under the 0.01 pp disclosure line |
| K4b: no Q400 PASS row becomes FAIL or MOVING | PASS | D3f |
| K5: AU_KB_NM rows moving more than 0.01 further from 1 | DISCLOSED (not a kill) | All five move about 0.026 further (K5) |
| K6: all-or-nothing theta at energy pass-through 1 | PASS | Theta is computed from every live input with pt_e = 1 (T1 line 3). No subset was chosen |
| K7: t against 0.5895 of at least 1.96 | PASS, on the line | +1.98, or 1.9840 to four places (T2, T3). The s.e. comes from gamma_xnr alone: the import elasticities, `pt_ne` and the weights are ported and carry no s.e. (spec §3, an assumption that is disclosed) |
| K8: denominator > 0, theta in (0.1, 3) | PASS | 0.165081; 0.671946 (T2) |
| K9: exports fall on the appreciation and rise on world demand in every regime read | PASS for R0 and MCE. HY NOT MEASURED | X1 |
| K10: values only from the named statistics | PASS | Theta from `oe2_theta.py` (T1), the weight from row FQ's rule (F1, F2) |
| Control: null D0 | PASS | Clean (header note) |
| Control: planted D1 | PASS | C1 |
| Control: arithmetic, three theta lines | PASS | T1 reproduces SPEC §3: 0.5894640047, 0.67477, 0.67195 |
| Control: spelling (one DEV_SET line per parameter) | PASS | `OE2D3.out:4-5` |

#### 2.2.1 The one re-verdict (eps_ustar_B, R0, AU_K, tolerance 0.01), against its tolerance and the rule's wording

- **Against its tolerance.**
  - The terminal value is inside the band in both runs.
  - It is closer to zero in the candidate than in the null: +0.000763 -> -0.000238 (D3d).
  - The settling distance |dev@T - dev@T-40| also shrinks: in the null it is |0.000763 - 0.011819|, in the candidate
    |-0.000238 - 0.009841|. Both are just over 0.01, so the row is unsettled in both runs [inferred from D3d].
  - It is not a new departure from the band.
- **Why the word changed.**
  - The probe accepts R75's CONVERGING only when the path keeps one sign, d(T) times d(T/2) > 0 (`auspac/probes/lr_probe.m:418`).
  - The candidate's path crosses zero by -0.000238. So an unsettled row inside the band is printed MOVING, which the probe counts as a
    FAIL (`lr_probe.m:420-421`, counted at `:426`; report header `OE2D3_lr_report.txt:5-6`, "MOVING ... a FAIL (R70)").
  - The SUMMARY counter therefore rises from 12 to 13 (D3e).
  - The same row PASSES at Q400 in both runs (D3g).
- **The rule's wording.**
  - Adoption clause 4 (`DESIGN.md:75`) says "newly FAILS". The report defines MOVING as "a FAIL (R70)" (D3i), and the probe counts it
    in `nfail` (`lr_probe.m:426`). So the row newly FAILS.
  - K4's second leg (`SPEC:322-325`) says "the R0 FAIL count on the report's SUMMARY line does not rise above the D0 null's ... the
    counter counts MOVING, so the same counter is read on both runs" (K4s). It rises 12 -> 13 (D3e). The spec named this exact case
    (a MOVING row) in advance, so the rule settles it: the kill fires.
  - `DESIGN.md:80`: "A candidate that fails is recorded with its failing line and not landed."
  - The tolerance does not rescue it. K4 leg 2 counts verdicts, not distances: a MOVING row inside its band was pre-registered as
    counted.
- **What the rule does not name (R96).**
  - The row belongs to the landing checker's R96 slow-mode family: arm eps_ustar_B is in `R96_ARMS` and AU_K is in `R96_OBJS`
    (`auspac/aux/check_lr_neutrality.py:71`, `:75`, `:101-102`). For that family R96 (§1.-591) says a new failure "is DISCLOSED with
    its numbers and pinned OPEN by the next --repin ..., NOT a kill" when |dev@T - req| <= 3 x tol (`check_lr_neutrality.py:65-69`,
    cap `:77`, the checker's line `:320`). Here 0.000238 <= 0.03 [inferred from D3d and the cap]. R99's reference for this row is
    0.006793 (`auspac/aux/lr_pin.txt:335`). The arm is also labelled "SENSITIVITY, NOT A WALL" (`OE2D3_lr_report.txt:24`).
  - Those facts hold, but R96 is a rule of the landing checker. Neither this spec's K4 nor DESIGN's adoption rule names it, and K4 was
    written knowing that the counter counts MOVING. Applying R96 here would change the pre-registered verdict, not read it. My first
    draft did that. I have withdrawn it.
  - Whether R96 should govern a programme kill clause is a question for the principal, not something this adjudication can settle.
    It is principal question 1, with the numbers for both options.
- **Verdict on this clause.** K4 leg 2 FAILS on `OE2D3_lr_report.txt:881` (13 FAIL against `OE2D0_lr_report.txt:881`, 12), from
  `OE2D3_lr_report.txt:589`. OE2.T is NOT ADOPTED. au_theta_feer stays 0.5894640047284505 and au_feer_qm stays 0.186 (`OE2D3.out:4-5`,
  the old side of each DEV_SET line).

#### 2.2.2 Predictions (SPEC section 5) against measurement, OE2.T (d = theta_new - 0.5895 = +0.0825 [inferred from T1])

| shock / cell | prediction | measured | verdict |
|---|---|---|---|
| eps_s, eps_i, eps_tot_perm, eps_g trade cells (k_x = k_m = 1) | unchanged | eps_s exports -0.966611 -> -0.966587 R0 (X2, X1); no eps_s, eps_i, eps_g or eps_tot_perm cell in the W1 panel diff (W1f) | MET |
| eps_wdr exports | change -0.44 x gamma x d, under 0.03 | R0 +0.276326 -> +0.265322; MCE +0.268459 -> +0.257048 (X2, X1): about -0.011 [inferred] | MET |
| eps_wdr RER | record x theta_new/0.5895, within 10 % | R0 -0.572439 -> -0.641195; MCE -0.562009 -> -0.623967 (X3). The ratios 1.120 and 1.110 against 1.140 [inferred] | MET |
| eps_wdr GDP | for d > 0.04 the late negative lobe can become the largest (RVT4 -0.046 @Q86) | R0 +0.0397 @Q4 -> -0.0514 @Q89 (X5); MCE stays +0.0446872 @Q4 | MET (as predicted). Comparator 0.105..0.21: outside in both regimes, and was before. DISCLOSED |
| eps_eff_bar RER | record x theta_new/0.5895 | R0 +0.592333 -> +0.660579; MCE +0.562207 -> +0.614157 (X4): ratios 1.115 and 1.092 against 1.140 [inferred] | MET within 5 % (no band given) |
| AU_RW_L long run, four supply arms | change -0.37 x d (about -0.031), within 30 % | about -0.0190 on each (K4) [inferred] | **MISSED on the favourable side**: the slope is about -0.23 per unit of theta, not -0.37. DISCLOSED |
| AU_RW_L on eps_ustar_A | -0.39 x d (about -0.032), within 30 % | -0.006707 -> -0.026360 (K4), about -0.0197 [inferred] | **MISSED, favourable**. DISCLOSED |
| real_wage on eps_eff_bar | change -0.39 x d | +0.993620 -> +0.972501 (K4r), about -0.021 [inferred] | smaller than predicted. DISCLOSED |
| U gap on eps_eff_bar | about -0.0077 | -0.008357 (K4u) | MET |
| eps_tp, eps_pQ_nm, eps_pibar_au | no sign change | none of these arms is in the panel diff (W1f) | MET |
| not predicted | — | MCE eps_pop_bar/B CPI y/y and i10y, MCE eps_ustar/A i10y, MCE eps_wdr business investment, R0 eps_wdr dwellings change sign (X6). Each is under 0.1 in size. The panel is a report, not a wall, and clause 5 reads eps_i only | DISCLOSED |

### 2.3 OE2.M with OE1's (c) pair (D2A / D2B; W1_M never ran)

| clause | verdict | number |
|---|---|---|
| Rule M (K2, K3) | PASS in form (c) composite only | P10. M3 makes the candidate conditional on OE1 (c), whose verdict is FOR_THE_PRINCIPAL (P17) |
| K7 for the D2 set | FAIL (gates theta, not the read) | Theta 0.584746, t -0.12 (T4). So theta would stay 0.5895 with this set (K6), and D2B ran there |
| Adoption 4 / K4, Q200 | **FAIL** | D2B gives 37 -> 40 not passing and SUMMARY 12 -> 13 (M2). The newly not-passing rows are eps_s AU_HH_COR (PASS -> FAIL, -0.011198 against 0.01) and eps_s AU_M (PASS -> FAIL, -0.010572), plus eps_s AU_IB (PASS -> CONVERGING, +0.000395, accepted by R75 and inside tolerance) (M3). eps_s is not an R96 arm (`check_lr_neutrality.py:71`), so R96 does not reach them. D2A, OE1's pair alone, keeps both rows PASS (M4), so the failures belong to OE2.M's slopes |
| Adoption 4, Q400 | PASS | 13 -> 13 (M5) |
| Adoption 2, 3, 5 (pilot, walls, HY) | NOT MEASURED | W1_M was printed for the principal and never run (`OE2_queue.out:48`). The cap is now full (CAP) |

## 3 Verdict per candidate

- **OE2.T (`au_theta_feer` = 0.6719462411824334, `au_feer_qm` = 0.2794): NOT ADOPTED.** The deciding line is
  `OE2D3_lr_report.txt:881` ("13 FAIL", against 12 at `OE2D0_lr_report.txt:881`): K4 leg 2, pre-registered to count MOVING
  (`SPEC:322-325`), fires. The one contributor is `OE2D3_lr_report.txt:589`, eps_ustar_B R0 AU_K CONVERGING +0.000763 -> MOVING
  -0.000238, inside its 0.01 tolerance. The same line fails adoption clause 4 (`DESIGN.md:75`) and clause 6 (K4 is RV4/D4's test).
  W1 repeats it (`OE2W1_lr_report.txt:589, :881`). The rest of the candidate passed:
  - K4 leg 1, the nine scored rows (`OE2D3_lr_report.txt:62-63, :108-109, :155, :200-201, :246-247`), with the tenth (`:154`) REPORT
    in both runs;
  - K7 t +1.98 (`OE2_theta.txt:8`);
  - W1, W2, W3e true (`OE2W1_pf_gates.txt:21, :34, :198`);
  - Q400 13 -> 12 (`OE2Q4D3_lr_diff.txt:1`).
  - Whether R96 should turn this kill into a disclosure is principal question 1. It is not the pre-registered rule.
- **OE2.M (import elasticities, form (c) composite, -0.8772359075130426 / -0.0751469465909575): NOT ADOPTED.** The deciding lines are
  `OE2D2B_lr_diff.txt:3` (eps_s AU_HH_COR PASS -> FAIL -0.011198) and `:5` (eps_s AU_M PASS -> FAIL -0.010572), which are new R0 Q200
  FAILs outside R96's family that OE1's pair alone does not produce (`OE2D2A_lr_report.txt:501, :504`). The candidate also depends on
  OE1 (c), which is FOR THE PRINCIPAL (rule M3), and its theta fails K7 (`OE2_theta.txt:13`). The principal's decision on OE1 (c) does
  not revive it on this evidence.
- **OE2.X (`au_xnr_gamma` by DOLS): NOT ADOPTED (no candidate).** `OE2_P1_estimates.txt:48`: t against 0.5357 is +0.30, under 1.96, so
  0.5357 (ESTIMATED, row XT) is not rejected.
- **OE2.P (`au_pmne_w`): NOT ADOPTED (no candidate).** `OE2_P1_estimates.txt:257-261`: T4 form (p) ADF -4.09 against -4.31 does not
  reject (K3). 0.44 stays PORTED.
- **OE2.R (reads only): ADOPT as disclosure text only (K11; no model change).** `OE2_P2_comp.txt:4, :8-9, :90-91`.

## 4 What LAND must carry

**Parameters: none from OE2.** No OE2 candidate is adopted. `au_theta_feer` stays 0.5894640047284505 (CALIBRATED, RV4/D4) and
`au_feer_qm` stays 0.186 (`OE2D3.out:4-5`, the old side of each line). `au_xnr_gamma`, `au_gamma_m_ne_w`, `au_gamma_m_e_w`,
`au_imp_tar_const` and `au_pmne_w` keep their record values. `apply_OE2.py` is not run, with any `--rows`.

**Only if the principal rules on question 1 that R96 governs K4 leg 2** (not otherwise). Then LAND would carry, in batch OE after batch BV
(DESIGN stage 5):
- `au_theta_feer` = 0.6719462411824334, DERIVED (Marshall-Lerner at internal balance on the live elasticities, energy pass-through 1).
  `apply_review_rows.m` recomputes it from the joint's own values (SPEC §10), so it is re-derived on the landing base. On the BV record
  it should reproduce 0.6719462 unless BV moves a trade input [inferred].
- `au_feer_qm` by row FQ's rule at that theta: 0.2794 on b7e77fdc54fb (`OE2_queue.out:32`, `OE2W1.out:2`). Because I-1 and I-5 apply, it is
  re-run on the landing base, not copied.
- Apply: `python3 build/OE2/tools/apply_OE2.py <live root> --rows T --feer-qm __FQ_WEIGHT__` (the W1 form: `OE2_devset.env:15`,
  `OE2W1.out:1`), run through `oe2_w1.sh`'s FQ step. It edits only `auspac/model/apply_review_rows.m`. Its effect on the joint is the two
  lines in `OE2W1_ws_joint_diff.txt:4, :8`. `feer_theta.m` is not edited (SPEC §10). `--rows M` and `--rows P` are not passed. Do not run
  `make_provenance_table.py` without `--check`.
- The landing battery would then owe: HY convergence and the HY sign legs (clauses 3 and 5, NOT MEASURED here); K4 and K4b on the BV
  record (QUEUE I-1); the W3e AU_PQ_NM headroom with everything in batch OE together (W1d; QUEUE I-7); and the eps_ustar_B R0 AU_K row,
  pinned OPEN by `--repin` under R96 with its numbers if it is still MOVING.

**Disclosures owed** (register and KNOWN_LIMITATIONS; these record measurements of a candidate that did not land):
1. OE2.T, NOT ADOPTED on `OE2D3_lr_report.txt:881` (K4 leg 2, 12 -> 13), from `:589` (eps_ustar_B R0 AU_K CONVERGING +0.000763 ->
   MOVING -0.000238, inside its 0.01 tolerance). RV4/D4's calibrated 0.5894640047 stays. The derived live value is 0.6719462412. Its t
   against the calibration is +1.98, on the 1.96 line, so K7 passed. That s.e. comes from gamma_xnr alone (the import elasticities,
   `pt_ne`, `w_x`, `w_m` and the shares are PORTED, without s.e.). The live value is -0.002819 against RVT4's formula (`OE2_theta.txt:3`).
   The R96 reading is open with the principal (question 1).
2. Real-wage long run on RDRL1, the candidate's read:
   - all nine scored K4 rows pass, with AU_RW_L about -0.034 to -0.035 against 0.05. real_wage on eps_hours_bar is REPORT in both
     runs (+0.992550 -> +0.971437, K4h);
   - the measured slope is about -0.23 per unit of theta, against the -0.37 that was carried over from the old record (prediction
     missed on the favourable side).
3. AU_KB_NM on the five supply arms would sit about 0.026 further below 1 (K5).
4. World demand under the candidate:
   - the R0 GDP cell's largest move becomes the late negative lobe, -0.0514 @Q89 (it was +0.0397 @Q4);
   - MCE stays +0.0446872 @Q4;
   - both sit outside the comparator 0.105..0.21, as before (comparator, a warning);
   - the RER on eps_wdr deepens to -0.641 / -0.624 (R0 / MCE).
5. The unpredicted sign changes under the candidate (X6), with their sizes.
6. The eps_ustar_B R0 AU_K re-verdict (2.2.1) and, at Q400, eps_ustar_B AU_NFA_GDP's improvement, -0.069860 -> -0.038888.
7. OE2.R's composition text:
   - the launch shares are 0.4108 / 0.5422 / 0.0471;
   - non-resource exports fall -2.6166 % at Q4 on the class appreciation (inside the comparator range for all exports), while total
     exports fall -0.9619 %;
   - under FR-BDF's held shape total exports reach -1.5121 % at Q8 (non-resource -3.9831 %), held-shock miss 0.00017 pp.
8. The reads that changed nothing, recorded so they are not re-chased:
   - E2: the free world-demand elasticity 0.7221, t against 1 -1.69, not rejected;
   - E3: gamma to 2019Q4 0.6179, t against the record +1.51. Its residual does not reject at 5 % (-3.89 against -3.91), which is
     disclosed;
   - T2: pass-through b 0.5791, t against 0.56 +0.38, not cointegrated in form (p);
   - the I2/I3 import slopes, and the energy slope's wrong (positive) sign in every form;
   - the shipped import gap does not reject (-2.12; ADF(1) -2.52).
9. The KNOWN_LIMITATIONS and register entries for OE2. Paper prose is not touched (the principal's rule of 11-13); generated tables
   and Check I counts follow the landing.

## 5 Dependencies on other rows

- **OE1 (I-6).**
  - OE2.M's rule M3 reads OE1's form and verdict, and D2A and D2B carry OE1-P1's pairA, 0.3037049988 / 0.0804 (`OE2_devset.env:4-5`).
  - OE1's verdict is FOR_THE_PRINCIPAL (P17).
  - D0 and Q4N are OE1-T0 and OE1-T2null, byte-identical (header note). OE2.T does not depend on OE1's verdict.
- **BV (I-1).**
  - Every OE2 number is on b7e77fdc54fb.
  - BV set A was ELIGIBLE and BV3 took the BV2 base (`EV/OB_bv3_base.txt:1`; `EV/OB_bv_base_check_A.txt`, last line).
  - If BV lands first, K4, K4b and the FQ weight must be re-read on the BV record, and batch OE's light battery is the read of record.
- **OE3 (I-5).**
  - The FQ weight is computed with `au_em_a` = 0. If OE3-IO goes forward, the weight is void and is recomputed with IO in place.
  - OE3-W (H6) was skipped (`EV/OB_session_5.log:20`), and IO is FOR THE PRINCIPAL by OE3's K5.
  - `au_theta_feer` also sits in the mining expectation slot that OE3's edits net out.
- **BV3 and the price host (I-7).**
  - The W3e AU_PQ_NM E(L2) in W1 is 8.162e-06 against the floor 9.531e-06 (W1d). `QUEUE.md:408` gives the record's value as 8.209e-06.
  - OE2.T alone passes. Its joint read with BV3-W2 and BV's re-mint is unread.
- **The cap.** 6 of 6 slots are used (CAP). W1_M and W1NP cannot run inside this programme.

## 6 What I could not determine

- **HY.** Convergence and the +100 bp sign legs for OE2.T in HY were not read. `OE2W1_lr_report.txt:34` prints "HY solved" while every
  arm reads "regime not selected" (`:81`), and I do not count that line as a convergence read.
- **K4 leg 2 against R96 (principal question 1).** The pre-registered rule gives NOT ADOPTED, and I record that. Whether the landing
  checker's R96 should reach a programme kill clause is the principal's question. Option A, the rule as written: au_theta_feer
  0.5894640047284505 and au_feer_qm 0.186 stay; the R0 SUMMARY stays 12 FAIL (`OE2D0_lr_report.txt:881`), with the row CONVERGING
  +0.000763 (`:589`). Option B, R96 applied: au_theta_feer 0.6719462411824334 and au_feer_qm 0.2794 land; SUMMARY 13 FAIL
  (`OE2D3_lr_report.txt:881`), with the row MOVING -0.000238 (`:589`), inside 3 x tol (0.03) and R99's 0.006793 (`lr_pin.txt:335`);
  K7 t +1.98 (`OE2_theta.txt:8`); W1, W2, W3e true in R0 and MCE (`OE2W1_pf_gates.txt:21, :34, :198`); Q400 not passing 13 -> 12
  (`OE2Q4D3_lr_diff.txt:1`); HY NOT MEASURED.
- **OE2.M in a pilot.** Whether the pilot's re-fitted speeds and constants (W1_M) would heal D2B's two eps_s rows, which sit 0.0012 and
  0.0006 outside 0.01. Tier D uses the launch-neutral constant and the record's speeds plus OE1's pair. W1_M never ran.
- **Q400 in W1.** W1 ran no Q400. Q4D3 at Tier D is the clause 4 Q400 read for the same two parameters.
- **The joint batch.** OE2.T's long-run rows with OE1, OE3 or BV in place were not read.
- **The slope.** Why the real-wage slope in theta is about -0.23 on RDRL1 against -0.37 on 547db798bba7. Rows RV2 and RV3 changed between
  the two records, and no decomposition was run.

## Revision (2026-12-04, after the verifier's STOP)

What changed, each failure checked against the evidence:
1. **OE2.T's verdict: ADOPT (provisional) -> NOT ADOPTED.** Upheld. `OE2D3_lr_report.txt:881` reads 13 FAIL against 12 at
   `OE2D0_lr_report.txt:881`. The row at `:589` goes CONVERGING -> MOVING. The report defines MOVING as a FAIL (`:5-6`), and
   `lr_probe.m:426` counts it in `nfail`. K4 leg 2 (`SPEC:322-325`) counts MOVING by name, and `DESIGN.md:75` and `:80` give the
   consequence. R96 (`check_lr_neutrality.py:65-77, :101-102`) belongs to the landing checker and is named by neither the spec nor DESIGN,
   so applying it changed the verdict instead of reading the rule. I have withdrawn that. The R96 facts the first draft cited do hold, and
   they now appear only in principal question 1, with both options' numbers (sections 2.2.1, 3 and 6). Adoption clauses 4 and 6 are now
   FAIL (clause 6 because K4 is RV4/D4's test). Section 4 lands nothing from OE2. The OE2.T parameter block is kept, marked as
   conditional on the principal's answer.
2. **K4 leg 1: "all ten PASS" -> nine scored rows PASS, one REPORT.** Upheld. `OE2D3_lr_report.txt:154` (eps_hours_bar real_wage) is
   REPORT, and it is REPORT in the null too (`OE2D0_lr_report.txt:154`). The new digest row K4h records it. The leg-1 verdict is
   unchanged: no row newly FAILS.
3. **K4 leg 3: largest move 0.0047 -> 0.00447 pp.** Upheld. -0.000167 (`OE2D0_lr_report.txt:190`) -> -0.004637 (`OE2D3_lr_report.txt:190`).
   It is still the largest of the five supply-arm moves and is under 0.01 pp.
4. **The superseded-file sentence.** Upheld. The B8 files in `superseded/20261204_110414_S1_B8/` are complete (12683 and 12808 bytes) and
   differ from the live files only in the run-time stamp (estimates line 1, log line 5). Only the G1 file (`OE2_queue.out:3`) is a STOP.
   No superseded file is used as a measurement.

What I rejected or corrected in the verifier's report:
- The verifier cites `DESIGN.md:79` for "A candidate that fails is recorded with its failing line and not landed". That sentence is at
  `DESIGN.md:80`. Line 79 is the comparison-ranges sentence. This does not change the substance.
- I chose NOT ADOPTED over FOR THE PRINCIPAL. The verifier allowed either. The spec pre-registered this exact case (a MOVING row counted
  on the SUMMARY line), so the rule decides it, and there is no tie for FOR THE PRINCIPAL to settle. The R96 question goes to the
  principal as a question about the rule, not as the row's verdict.
- Also corrected: `SPEC:320` -> `SPEC:322` for K4's heading.
