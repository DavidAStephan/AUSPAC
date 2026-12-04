<!-- model-sha1: b7e77fdc54fb9b326ed715d153d72bcaef8b8f2a (record, RDRL1) | written: 2026-12-04 | programme OB (register §1.-1238), WF-2, row OE3 -->
# OE3 ADJUDICATION: the equilibrium real exchange rate inside R489 to R493

Spec: `specs/OE3_SPEC.md`. Rule: `DESIGN.md:71-80`. Queue: `runs/QUEUE.md` (stage H, sections 5 and 8). All paths below are relative to
the programme folder; `ev/` = `evidence/`. Every number is copied from the cited line. A number I counted from listed lines (not printed
by a tool) is marked **[counted]** with the lines it was counted from. Superseded files were not used as measurements.

**Verdict in one paragraph.** The data-only reads (OE3-P) support the record. The DOLS commodity loading 0.4238 does not reject the shipped
total 0.399552 (t +0.68), so **E1 is ADOPTED as a label change only**, with no value change. **E2 is ADOPTED**: `au_s_tot` is classed PORTED
because its regressor is identically zero on history. **E3 records P3 and changes no value**: the AR(2) does not reject the compiled pair.
**E4 is NOT ADOPTED** because P2 is VOID: C4, the planted control, failed. **IO, the integral-only variant, is NOT ADOPTED.** It fails both
of the row's own kill clauses: K1 (the unemployment gap stands at -0.034030 pp at Q200 after the commodity arm) and K2 (CPI inflation stands
at 0.030560 pp a year). It also fails adoption clause 4: 31 R0 long-run rows newly not passing. The control D-C shows that these 31 rows
come from re-adding the integral, not from removing the slower part. QUEUE R1-7 changes no verdict (section 2.6). Nothing goes to the
principal: K5 was never reached, and E1's t is under 1.96.

## 1 Digest

### 1.1 OE3-P, the record-only data probe (`ev/OE3_P.txt`; token `OE3 PROBE: DONE` :83, `PROBE OE3-P: DONE` :84; session `ev/OB_session_1.log:76`)

| read | number | line |
|---|---|---|
| compiled values | au_theta_rer_com 0.214, au_pcib_theta 0.185552, au_pcib_rho 0.944, au_fr_rho 0.775, au_sp_rho 0.3544026773, au_s_tot 3 | `OE3_P.txt:4` |
| anchor (the long-run total) | 0.399552 | `OE3_P.txt:5` |
| S1 | XE1 (A0) 0.4037 (s.e. 0.0389, n 134); (C) 0.4238 (s.e. 0.0357, n 129): PASS | `OE3_P.txt:23` |
| S2 | RX-C1 max 1.8e-15; sbar_two_part reproduces AU_S_BAR (max 0.0e+00): PASS | `OE3_P.txt:24` |
| S3 | au_sp_rho 0.3544026773 on 132 pairs, \|d\| 0.0e+00: PASS | `OE3_P.txt:25` |
| P1(a) full sample, DOLS (the inference statistic) | +0.4238 (NW s.e. 0.0357; t vs 0 +11.86, **t vs anchor +0.68**), n 129 | `OE3_P.txt:28` |
| P1(a) full sample, levels OLS (reproduction) | +0.4037 (NW s.e. 0.0389; t vs 0 +10.37, t vs anchor +0.11), n 134 | `OE3_P.txt:28` |
| P1(a) Engle-Granger, full sample | ADF(1) t -3.60 against simulated 5 % cv -3.350 (MacKinnon -3.382) | `OE3_P.txt:28` |
| P1(a) to 2019Q4 | DOLS +0.4439 (t vs anchor +1.23); EG t -3.74 against cv -3.366 | `OE3_P.txt:29` |
| P1(a) from 2000Q1 | DOLS +0.3875 (t vs anchor -0.24); EG t **-3.37 against cv -3.376** (MacKinnon -3.394) | `OE3_P.txt:30` |
| E1 clause (1) | "DOLS t against the anchor +0.68 -> PASS" | `OE3_P.txt:33` |
| P1(b) terms-of-trade loading, full | b_tot DOLS +0.551 (NW s.e. 0.068; t vs 0.63 -1.16, vs 0.98 -6.33); levels +0.544 (0.062) | `OE3_P.txt:36` |
| P1(b) to 2019Q4 / from 2000Q1 | DOLS +0.685 (t vs 0.63 +1.07, vs 0.98 -5.72) / +0.556 (t vs 0.63 -0.67, vs 0.98 -3.84) | `OE3_P.txt:37-38` |
| P1(c) eta | +0.688 (NW s.e. 0.066); 0.404/eta 0.587; DOLS 0.4238/eta 0.616 | `OE3_P.txt:39` |
| P1(d) both regressors | pcom +0.159 (t +2.02), tot +0.356 (t +3.39), R2 0.806 | `OE3_P.txt:40` |
| P2 at rho 0.944 | th1 +0.2638 (t vs 0.214 +1.06); th2 +0.2433 (t vs 0 +2.85, vs 0.185552 +0.68); sum +0.5072 (s.e. 0.0612) | `OE3_P.txt:64` |
| P2 at rho-hat 0.92 | th1 +0.2285; th2 +0.2590 (t vs 0 +2.91); sum +0.4875 (s.e. 0.0539); interval [0.88, 0.95] | `OE3_P.txt:65-66` |
| P2 identification rule | IDENTIFIED: YES | `OE3_P.txt:67` |
| C4 planted (replication 1) | rho-hat 0.97, interval [0.80, 0.99], th2 +0.0356 -> true values inside: NO (C4 FAIL) | `OE3_P.txt:68` |
| C4 over 500 replications | coverage rho 0.42, th1 0.73, th2 0.69 (nominal 0.95); "identified" in 0.35 | `OE3_P.txt:69` |
| P2 verdict | VOID (C4 FAIL): the split and the speed stay CALIBRATED | `OE3_P.txt:70` |
| P3 compiled pair | a1 1.12940, a2 -0.27466 (roots 0.7750, 0.3544) | `OE3_P.txt:73` |
| P3 estimate | a1 +1.12064 (s.e. 0.08503), a2 -0.25223 (s.e. 0.08490), n 132 | `OE3_P.txt:74` |
| P3 roots | larger 0.8088 (s.e. 0.0775; t vs 0.775 +0.44), smaller 0.3119 | `OE3_P.txt:75` |
| P3 F test against the compiled pair | F(2,130) 0.080, p 0.923 | `OE3_P.txt:76` |
| P4 au_s_tot regressor on history | sd 0.0000 over 134 quarters -> UNIDENTIFIED | `OE3_P.txt:79` |
| P4 proxy (non-binding, R272) | slope +1.793 (NW s.e. 2.115; t vs 0 +0.85, **t vs -3 +2.27**) | `OE3_P.txt:80` |

### 1.2 Tier D runs and controls (Stage C2, H1-H5, H7)

| read | number | line |
|---|---|---|
| N (null patch) against the record | 0 sign, 0 move, 0 peak-quarter; joint ad05a86dce86 (3 lines) | `ev/oe3_dev_N.log:5`; `ev/OB_session_1.log:259` |
| H7: OE1-T0 null against OE3-N null | 0 sign, 0 move, 0 peak-quarter, 403 cells | `ev/OB_null_T0_vs_OE3N.txt:3` |
| A, IO, C joints (lines edited) | A 471865b93b7e (3), IO 3a36c742a954 (4), C 428e4807824c (4) | `ev/OE3_X_controls.txt:1`; `ev/oe3_dev_{A,IO,C}.log:5` |
| IO against the record (panel) | 25 sign, 101 move, 81 peak-quarter | `ev/oe3_dev_IO.log:5` |
| LR summary, N / A / IO / C | 361 PASS 12 FAIL / 361 PASS 12 FAIL / 342 PASS 31 FAIL / 342 PASS 31 FAIL (wall rows) | `ev/OE3_{N,A,IO,C}_lr_report.txt:881` |
| LR arms solved | R0 only (MCE and HY arm-regimes ABSENT, 36) | `ev/OE3_N_lr_report.txt:895` |
| C3 (planted, D-A) | R0 real rate at Q4 -2.1811 % against -2.1400 % (\|d\| 0.0411); MCE -2.1928 (\|d\| 0.0528); 0 cells outside eps_tot_perm; C3: PASS | `ev/OE3_R_A.txt:25-29` |
| C5 (IO = C off the commodity arm) | LR: 35 rows differ, 0 outside eps_tot_perm: PASS; panel: 0 of 372 cells outside eps_tot_perm differ: PASS | `ev/OE3_C5_lr_pair.txt:39`, `:60` |
| C5 by dev_panel_diff (IO against C) | 7 sign, 19 move, 15 peak-quarter, every line eps_tot_perm | `ev/OE3_C5_panel_diff.txt:2-26` |
| C2 on the RAW reference (the record's fill), N | max \|AU_SPR\| 4.291e-03 | `ev/OE3_S_N.txt:3`; `ev/OB_session_4.log:88` |
| C2 on the RAW reference, IO and C | max \|AU_SPR\| 2.344e-03; raw max \|AU_SEI_L\| 8.512e-02 | `ev/OE3_S_IO.txt:3`; `ev/OE3_S_C.txt:3` |
| C2 amended (corrected reference), N / IO / C | every leg 0.000e+00 PASS | `ev/OE3_S_N.txt:5-8`; `ev/OE3_S_IO.txt:5-9`; `ev/OE3_S_C.txt:5-9` |
| R1-7 sensitivity: max \|dev corrected - dev raw\|, IO | eps_tot_perm 1.6e-03; eps_ustar A 5.5e-04; eps_pop_bar B 9.5e-05; eps_eff_bar 8.9e-05; eps_pibar_au 6.5e-05; eps_pQ_nm 2.4e-05; eps_i 2.3e-05; eps_c 5.8e-06 | `ev/OE3_S_IO.txt:139`, `:55`, `:83`, `:181`, `:41`, `:167`, `:111`, `:13` |
| R1-7 sensitivity, C, eps_tot_perm | 1.3e-03 | `ev/OE3_S_C.txt:139` |
| R1-7 sensitivity, N | 0.0e+00 on every arm | `ev/OE3_S_N.txt:12-180` (ARM lines) |

### 1.3 IO's kill clauses and the long run (`ev/OE3_IO_vsN_lr_diff.txt`, unless named)

| read | N | IO | line |
|---|---|---|---|
| K1 eps_tot_perm, AU_U_GAP at Q200 | +0.007174 | -0.034030, further from zero by +0.026856 pp (bar 0.005): **KILL** | `:628` |
| K1 eps_wdr_perm | +0.005782 | +0.002271: PASS | `:629` |
| K1 eps_eff_bar | -0.004097 | -0.002096: PASS | `:630` |
| K2 eps_tot_perm, \|CPI\| at Q200 | -0.007554 | 0.030560 pp a year (bar 0.02): **KILL** | `:631` |
| real rate at Q200, eps_tot_perm | -3.782801 | -3.173620 | `:621` |
| policy rate at Q200, eps_tot_perm | -0.016538 | +0.078082 | `:624` |
| NFA at Q200, eps_tot_perm | -17.342773 | -7.943242 | `:625` |
| rows NEWLY not passing at Q200 (lr_diff.py convention) | — | **31** | `:574` |
| verdict-word changes among rows not passing in both | — | 12 | `:606` |
| not passing at Q200, base -> read | **37 -> 63** [counted: the R0 `LRROW` lines of `OE3_N_lr_report.txt` and `OE3_IO_lr_report.txt` whose verdict is not PASS, PASS HDEP, REPORT or ABSENT; tallies N: 25 CONVERGING HDEP, 4 FAIL, 1 FAIL HDEP, 6 FAIL MOVING HDEP, 1 MOVING HDEP; IO: 32 CONVERGING HDEP, 9 FAIL HDEP, 2 FAIL MOVING, 8 FAIL MOVING HDEP, 1 MOVING, 11 MOVING HDEP]. 37 + 31 new - 5 healed = 63 | — |
| D-C (control), K1 / K2 | — | U gap +0.003104 PASS; \|CPI\| 0.004027 PASS; real rate -3.730809; newly not passing 31 | `ev/OE3_C_vsN_lr_diff.txt:628`, `:631`, `:621`, `:574` |
| D-A (diagnostic), K1 / K2 | — | U gap -0.086593 KILL; \|CPI\| 0.081220 KILL; real rate -2.353911; newly not passing 0 | `ev/OE3_A_vsN_lr_diff.txt:76`, `ev/oe3_dev_X.log:7`, `ev/OE3_A_vsN_lr_diff.txt:69`, `:65` |
| IO and C newly-not-passing lists | identical (lines 574-618 of the two files compared with `diff`, no difference) | — | `ev/OE3_IO_vsN_lr_diff.txt:574-618`; `ev/OE3_C_vsN_lr_diff.txt:574-618` |

### 1.4 Sign legs on +100 bp, and the rule's decomposition

| read | number | line |
|---|---|---|
| IO, sign legs | 12 of 12 hold; K3 exchange-rate leg PASS | `ev/oe3_dev_X.log:21`; `ev/OE3_IO_signlegs.txt:25-37` |
| IO, R0 eps_i real rate | peak -0.8560 @Q5, largest opposite lobe +0.3424 | `ev/OE3_IO_signlegs.txt:25` |
| IO, MCE eps_i real rate | peak -0.8240 @Q5, opposite lobe +0.3657 | `ev/OE3_IO_signlegs.txt:31` |
| N, R0 / MCE eps_i real rate | peak -0.8699 @Q6 / -0.8737 @Q5, opposite lobe +0.0000 both | `ev/OE3_N_signlegs.txt:24`, `:30` |
| C, sign legs | 12 of 12 hold; K3 exchange-rate leg PASS | `ev/oe3_dev_X.log:22` |
| N rule decomposition, R0 eps_tot_perm | trough -0.1464 pp a year @Q20; inflation leg 57 %, unemployment 43 %; both legs negative from Q8; closure error 2.4 %; Q2 lead +0.0468 = L_pi +0.0462 + L_u +0.0007 | `ev/OE3_R.txt:3`, `:10`, `:11` |
| N rule decomposition, MCE | trough -0.0772 @Q16; inflation leg 66 % | `ev/OE3_R.txt:12`, `:20` |
| D-A, R0 policy rate after eps_tot_perm | trough -0.0652 @Q16; largest \|deviation\| +0.1648 @Q80 (grid); panel peak +0.2143 @Q157 | `ev/OE3_R_A.txt:3`; `ev/OE3_A_vsN_panel_diff.txt:25` |
| D-A, MCE policy rate | never negative on the grid; largest +0.3596 @Q80 | `ev/OE3_R_A.txt:13` (largest), `:15-20` (grid) |

## 2 Clause by clause

### 2.1 E1: cite the estimate beside the calibrated loading; value and class unchanged

| clause | verdict | number |
|---|---|---|
| Adoption (1): estimate in the block frame, significant, t against the replaced value | **PASS** | DOLS +0.4238, t vs 0 +11.86, t vs anchor +0.68 (`OE3_P.txt:28`, `:33`); frame: `dbase_updated.mat` as `financial.m:11` (`OE3_P.txt:3`) |
| Spec kill (section 7): \|DOLS t vs 0.399552\| >= 1.96 sends the value to the principal | **not triggered** | +0.68 (`OE3_P.txt:33`) |
| Adoption (2) to (5) | NOT APPLICABLE | No value changes. The comment edit changes the joint hash, so it rides batch OE's landing battery (spec section 10; `build/OE3/RUNLIST.md:257`) |
| Adoption (6): R479's test (the value moves only with a ruling) | PASS | value 0.185552 unchanged (`OE3_P.txt:4`) |
| S1 to S3 self-checks | PASS | `OE3_P.txt:23-25` |
| Spec prediction P1(a): levels 0.404 ± 0.001; DOLS 0.424 ± 0.001; t vs anchor +0.5 to +0.9 | met | 0.4037; 0.4238; +0.68 (`OE3_P.txt:28`) |
| Spec prediction P1(b): b_tot 0.55 to 1.00 | met at the edge (DOLS); the levels value is below the band | DOLS +0.551, levels +0.544 (`OE3_P.txt:36`) |
| Spec prediction P1(c): eta 0.40 to 0.65; 0.404/eta 0.62 to 1.0 | **missed** (both) | eta 0.688; 0.587 (`OE3_P.txt:39`) |
| Robustness the spec did not predict | disclosed | From 2000Q1 the Engle-Granger t -3.37 does not reach the simulated 5 % value -3.376 (`OE3_P.txt:30`). On that subsample, no cointegration is not rejected at 5 %; the full sample (-3.60 against -3.350) and the sample to 2019Q4 (-3.74 against -3.366) reject it (`:28-29`). With both regressors, the terms of trade carries more of the fit: tot t +3.39 against pcom t +2.02 (`:40`) |
| Comparator (a warning, not a gate): RBA 0.63 to 0.98 | **outside, disclosed** | The model's 0.40 is 0.587 on the terms of trade (0.616 from DOLS). The direct terms-of-trade DOLS gives 0.551: t vs 0.63 -1.16 (not rejected), vs 0.98 -6.33 (rejected) (`OE3_P.txt:36`, `:39`). Both sit below the lower edge 0.63. Nothing is tuned |

### 2.2 E2: classify `au_s_tot`

| clause | verdict | number |
|---|---|---|
| Identification on history | UNIDENTIFIED | sd 0.0000, max 0.00e+00 over 134 quarters (`OE3_P.txt:79`) |
| Prediction P4: sd 0.0000, proxy insignificant | met against 0 | The proxy's t vs 0 is +0.85, but its t vs -3 is +2.27 (`OE3_P.txt:80`). The non-binding proxy is inconsistent with the model's -3 at 5 %. It sets nothing (R272) and is disclosed |
| Closed list `beta_s_tot = 0.0003` | not re-litigated | value 3 unchanged (`OE3_P.txt:4`) |
| Adoption (2) to (5) | NOT APPLICABLE | classification only (a provenance pin line) |

### 2.3 E3 (record only) and E4 (record only)

| clause | verdict | number |
|---|---|---|
| E3, P3: larger root 0.82 to 0.92 with t vs 0.775 +1 to +3 (prediction) | **missed** | 0.8088, t +0.44 (`OE3_P.txt:75`) |
| E3, smaller root 0.15 to 0.40 (prediction) | met | 0.3119 (`OE3_P.txt:75`) |
| E3, compiled pair against the data | not rejected | F 0.080, p 0.923 (`OE3_P.txt:76`) |
| E3, R273 (0.775 kept) | not reopened; the data do not contradict it | as above |
| E4, P2 prediction: sum 0.36 to 0.45; NOT identified | **missed** (both) | sum +0.5072 at 0.944, +0.4875 at rho-hat; the rule printed IDENTIFIED: YES (`OE3_P.txt:64-67`) |
| E4, C4 (planted control) | **FAIL** | the planted run misses a true value; coverage rho 0.42 against nominal 0.95 (`OE3_P.txt:68-69`) |
| E4 adoption gate (spec section 7: identified AND C4 passes) | FAIL | P2 VOID (`OE3_P.txt:70`) |

The IDENTIFIED: YES at `OE3_P.txt:67` is not evidence. The method's own coverage is 0.42 (`:69`), so the iid-error interval is too
narrow, which the probe itself notes at `:66`. Its sum, +0.5072 at the shipped speed, is recorded and not used.

### 2.4 IO: the integral-only variant

| clause | verdict | number |
|---|---|---|
| Adoption (1): estimate in the block frame | NOT MEASURED | No coefficient is estimated: `au_em_a` 1.0 is the integral's input restored to its value before row SD (spec :256-257; the IO run carries `au_em_a 1`, `OE3_S_IO.txt:2`), and `au_oe3_k` 0 is a switch. Whether R475's "1. use 1.0" names this parameter was not determined (spec :257, :325). The spec specifies no estimator |
| Adoption (2): pilot gate and Check RC | NOT MEASURED | no pilot by design (spec K5) |
| Adoption (3): converges in R0, MCE and HY; W1, W2, W3e | R0 and MCE converged at Tier D; **HY, W1, W2, W3e NOT MEASURED** | panel 403 cells MCE+R0 (`oe3_dev_IO.log:5`). H6 (OE3-W) did not run: the log's reason is "OB_OE3_K3=skip (K3 not adjudicated PASS)" (`OB_session_5.log:20`), i.e. the session's K3 flag, set before this adjudication. Under the spec K4 is owed "only if K1 to K3 pass" (spec :231); K1 and K2 fail here, so K4 is not owed whatever K3's verdict [inferred from spec :231, not from the log] |
| Adoption (4): no R0 long-run row newly not passing at Q200 | **FAIL** | NEWLY FAILING 31 (`OE3_IO_vsN_lr_diff.txt:574`); base -> read 37 -> 63 [counted, section 1.3]. Q400: NOT MEASURED |
| Adoption (5): sign legs on +100 bp | R0 and MCE PASS; HY NOT MEASURED | 12 of 12 (`oe3_dev_X.log:21`) |
| Adoption (6): tests of the rulings it reopens | **FAIL** (R491) | R491's internal-balance test on the commodity arm is K1, which fails. R475's test (the exchange-rate sign leg on eps_i) PASSES. R489 holds by construction: no NFA term and no learning r*. R492/R493 (K4) NOT MEASURED |
| **K1** internal balance (`eps_tot_perm`, `eps_wdr_perm`, `eps_eff_bar`) | **KILL** | eps_tot_perm -0.034030 against null +0.007174, further from zero by +0.026856 pp, bar 0.005 (`OE3_IO_vsN_lr_diff.txt:628`). The other two arms PASS (`:629-630`) |
| **K2** standing inflation | **KILL** | 0.030560 pp a year, bar 0.02 (`OE3_IO_vsN_lr_diff.txt:631`) |
| K3 D3-class sign change on a banded cell, or a sign leg lost on eps_i | PASS (my lead-lobe reading below) | sign legs 12 of 12; exchange-rate leg PASS (`OE3_IO_signlegs.txt:25-37`) |
| K4 forward walls | NOT MEASURED. Not owed, because K1 and K2 fail and K4 runs "only if K1 to K3 pass" (spec :231) [inferred] | The log skipped H6 on a different ground, the K3 flag: "OB_OE3_K3=skip (K3 not adjudicated PASS)" (`OB_session_5.log:20`). That flag predates this adjudication's K3 PASS; it does not change K4, which K1/K2 already bar |
| K5 the principal's choice | not reached | — |
| Spec predictions for IO on eps_tot_perm | all four met, on the killing side of K1 and K2 | real rate at Q200 -3.173620 (band -2.8 to -3.5); U gap -0.034030 (band -0.012 to -0.045); CPI +0.030560 (band +0.02 to +0.08); policy rate +0.078082 (band 0.04 to 0.14) (`OE3_IO_vsN_lr_diff.txt:621-624`) |

**K3, the D3-class read, done by hand as the spec asks (section 7).** Of IO's 25 SIGN lines against N (`OE3_IO_vsN_panel_diff.txt`),
these fall on cells `auspac/parity/class_bands.txt` bands or signs:
- MCE `eps_tot_perm policy_rate_ann_pp`, -0.0784 -> +0.1637 (`:51`), and R0, -0.1463 -> +0.1028 (`:112`). The band is AGREE+ (class_bands.txt:111).
  These move **into** agreement.
- MCE `eps_wdr policy_rate_ann_pp`, -0.0212 -> +0.0151 (`:72`). The band is AGREE+ (:116). This moves into agreement.
- `eps_g business_investment_pct`, MCE -0.7708 -> +0.7451 (`:8`) and R0 +0.8363 -> -0.9926 (`:80`). The band is SPLIT (:90), so this is
  reported only. The R0 lead lobe is still positive at Q3, +0.8341 (`OE3_IO_paths.txt:123`).
- MCE `eps_tp cpi_inflation_yy_pp`, -0.0489 -> +0.0445 (`:56`). This is a #SIGN AGREE- cell (:144). Its peak flips because the late lobe
  grew. The lead lobe stays negative: -0.0389 at Q8 in IO against -0.0458 at Q8 in N (`OE3_IO_paths.txt:367`; `OE3_N_paths.txt:367`).
  On D3's lead-lobe reading this is **not** a new violation. Disclosed.

Three SIGN lines are on cells with no band or sign row, but each is disclosed because it bears on the row:
- MCE `eps_tot_perm unemployment_gap_pp` and `unemployment_rate_pp`, +0.0714 @Q6 -> -0.0891 @Q30 (`OE3_IO_vsN_panel_diff.txt:53-54`).
  `unemployment_rate_pp` on this arm is #NOBAND (class_bands.txt:226, "none published"); `unemployment_gap_pp` on eps_tot_perm has no row
  at all [counted: no `eps_tot_perm | unemployment_gap_pp` line in class_bands.txt], and the two series are identical on this arm in both
  runs (`OE3_N_paths.txt:348-349`; `OE3_IO_paths.txt:348-349`). Not a K3 kill. **What it shows:** the lead lobe stays positive but halves
  (N +0.0714 @Q6, IO +0.0389 @Q6, `:349` of each paths file), and under IO the MCE unemployment gap turns negative from Q12 (-0.0432) and
  stays negative to Q80 (-0.0580) (`OE3_IO_paths.txt:349`), where N's is -0.0083 at Q80 (`OE3_N_paths.txt:349`). In R0 the peak keeps
  its sign (no SIGN line), but IO's gap also turns negative from Q20 (-0.0315) to Q80 (-0.0485) (`OE3_IO_paths.txt:145`) while N's stays
  positive to Q80 (+0.0096, `OE3_N_paths.txt:145`). After a permanent commodity rise, IO leaves unemployment below its NAIRU in both
  regimes: this is K1's failure seen on the panel, the same mechanism, not a separate finding.
- MCE `eps_tp cpi_inflation_qtr_pp`, -0.0128 @Q8 -> +0.0112 @Q24 (`OE3_IO_vsN_panel_diff.txt:55`). No class_bands row for this leg
  [counted: no `cpi_inflation_qtr_pp` line in class_bands.txt; the eps_tp CPI sign row is `cpi_inflation_yy_pp`, :144]. It is the
  quarterly twin of the yy cell above, flipping for the same reason: the lead lobe stays negative (IO -0.0108 @Q8 against N -0.0128 @Q8,
  `OE3_IO_paths.txt:366`; `OE3_N_paths.txt:366`) and a late positive lobe (+0.0112 @Q24) takes the peak. Disclosed with the yy cell.

The remaining SIGN lines are on a #NOBAND arm (eps_pibar_au :30, :33-34; eps_pop_bar :36-38; eps_ustar :60-61; class_bands.txt:221-223),
a #SIGN NA cell (eps_tp real rate :59, class_bands.txt:139), a SPLIT cell (eps_tp exports :57, class_bands.txt:145) or an unbanded leg
(i10y on eps_c :3 and eps_tot_perm :49; govt consumption on eps_s :40; `policy_rate_qtr_pp` :52, :73, :113). With the five banded lines
above and these three, all 25 are mapped [counted: `grep -c SIGN OE3_IO_vsN_panel_diff.txt` = 25].

New on eps_i, disclosed: IO opens a depreciation lobe after the appreciation, +0.3424 in R0 and +0.3657 in MCE
(`OE3_IO_signlegs.txt:25`, `:31`). N has none, +0.0000 (`OE3_N_signlegs.txt:24`, `:30`). It is smaller than the peak, so the leg holds.

**The 31 rows NEWLY not passing at Q200 (IO; C's list is identical).** All are at `OE3_IO_vsN_lr_diff.txt:575-605`, tolerance 0.010000.
Twenty of them are **re-verdicts whose dev@T stays inside the tolerance**: they were re-judged on settling or horizon dependence
(MOVING or CONVERGING), not on size [counted from those lines]:
- eps_c AU_X (+0.009425, :575);
- eps_g AU_G (+0.005551, :577), AU_IG (+0.001558, :579), AU_K (+0.003185, :580), AU_M (-0.002429, :581), AU_YER (+0.003101, :583),
  AU_YSTAR_L (+0.001163, :584), K_over_YSTAR (+0.002022, :585), RER (+0.004640, :586);
- eps_i AU_G (-0.003785, :587), AU_K (-0.002069, :589), AU_X (-0.002221, :590), K_over_YSTAR (-0.001313, :591), RER (+0.000668, :592);
- eps_pQ_nm AU_IB (-0.005524, :593);
- eps_pibar_au AU_X (-0.001306, :597), AU_YER (+0.001856, :598);
- eps_s AU_IB (+0.005313, :600);
- eps_tp AU_G (-0.002136, :601), AU_X (+0.003641, :602).

Eleven sit **outside** the tolerance at Q200:
- eps_c RER +0.010331 (:576);
- eps_g AU_IB -0.024757 FAIL HDEP (:578), AU_X +0.013001 FAIL MOVING (:582);
- eps_i AU_IB +0.011342 FAIL MOVING (:588);
- eps_pQ_nm AU_K -0.012146 FAIL HDEP (:594), AU_X -0.013753 FAIL MOVING HDEP (:595), RER -0.016514 FAIL HDEP (:596);
- eps_pibar_au RER -0.010011 FAIL MOVING HDEP (:599);
- eps_ustar_B AU_KB_NM +0.010519 (:603), AU_X -0.015365 FAIL MOVING HDEP (:604), RER -0.018156 (:605).

Three of the 31 (:603-605) are on `eps_ustar_B`, which its arm definition calls "SENSITIVITY, NOT A WALL"
(`OE3_N_lr_report.txt`, LRARMDEF eps_ustar_B). Without them the count is 28, and clause 4 still fails.

The 12 verdict-word changes among rows not passing in both are at `:607-618`:
- **worse:** eps_pQ_nm AU_KB_NM CONVERGING -> FAIL (:610); eps_pibar_au AU_IB CONVERGING -> FAIL MOVING (:611); eps_tp AU_IB
  CONVERGING -> FAIL MOVING (:613); eps_tp AU_K and AU_KB_NM CONVERGING -> MOVING (:614-615); eps_ustar_B AU_IB CONVERGING -> MOVING
  (:617); eps_ustar_B AU_NFA_GDP CONVERGING -> FAIL MOVING (:618);
- **better:** NFA on eps_g, eps_i, eps_pibar_au and eps_tp moves from FAIL MOVING to CONVERGING (:608, :609, :612, :616); eps_g AU_KB_NM
  MOVING -> CONVERGING (:607).

Five rows heal to PASS HDEP [counted, comparing the two LR reports' R0 rows]: eps_s AU_K and AU_KB_NM, eps_pibar_au AU_RW_L, and eps_ustar_B
AU_K and AU_HH_COR.

### 2.5 Controls and diagnostics

| control | verdict | number |
|---|---|---|
| C1 null patch, against the record | PASS | 0 sign, 0 move (`oe3_dev_N.log:5`) |
| C1 strengthened by H7, null against null | PASS | 0 sign, 0 move (`OB_null_T0_vs_OE3N.txt:3`) |
| C2 no-shock identity, as the spec wrote it (raw reference, "by construction") | **FAIL in the record itself** | N: max \|AU_SPR\| 4.291e-03 (`OE3_S_N.txt:3`) |
| C2 as amended by R1-7 (corrected reference) | PASS (N, IO, C) | `OE3_S_{N,IO,C}.txt:5-9`. Caveat: after the fixed-point solve, the AU_SPR and AU_SEI_L legs hold by construction. Only the AU_PCOM_BAR leg and the AU_S_BAR-against-N leg still carry information. The informative replacement is the raw-dependence bound (2.6) |
| C3 planted (D-A) | PASS | `OE3_R_A.txt:25-29` |
| C4 planted (P2) | FAIL -> P2 VOID | `OE3_P.txt:68-70` |
| C5 IO = C off the commodity arm | PASS | `OE3_C5_lr_pair.txt:39`, `:60` |
| D-C, sign leg 5 under the integral alone | holds; 12 of 12 | `oe3_dev_X.log:22` |
| D-A (diagnostic): real rate at Q20 -2.0 to -2.4 % | met | R0 -2.0581, MCE -2.2566 (`OE3_A_paths.txt:150`, `:354`) |
| D-A: policy rate turns positive, +0.03 to +0.25 pp, in R0 and MCE | **partly** | R0 still dips to -0.0652 @Q16, then peaks at +0.2143 @Q157 (`OE3_R_A.txt:8`; `OE3_A_vsN_panel_diff.txt:25`). MCE never falls; it peaks at +0.3596 @Q80, above the band (`OE3_R_A.txt:13`, grid `:15-20`) |
| D-A: unemployment-gap peak under +0.03 pp or negative | **missed** | early lobe +0.0640 at Q8 (`OE3_A_paths.txt:145`) |
| D-A: R0 U gap at Q200 -0.02 to -0.06 pp | **missed** (more negative) | -0.086593 (`OE3_A_vsN_lr_diff.txt:70`) |
| D-A against R470's test (standing U gap after a permanent commodity rise; expected to FAIL) | FAILS, as expected | K1 KILL -0.086593 (`OE3_A_vsN_lr_diff.txt:76`). This confirms what R470's slower part cured |
| Item 3: on the record (N), the inflation leg carries 55 to 85 % at the R0 trough | met | 57 % at Q20, closure error 2.4 % (`OE3_R.txt:10`) |
| Item 3: both legs negative from about Q6; the Q2 lead +0.047 from the inflation leg | met; the legs turn negative at Q8, not Q6 | `OE3_R.txt:10-11` |

What D-A says about item 3, to be stated exactly in the disclosure: removing the slower part halves the early R0 easing and turns the
dominant sign of the policy response positive in both regimes. In R0 the rate still eases for a time (trough -0.0652 @Q16, `OE3_R_A.txt:3`).
The slower part is the main cause of the record's easing, not the whole cause.

**Section 5b's per-arm real-rate predictions (IO against N), R0 and MCE.** The spec calls these warnings (spec :189-190). Each pair below
is N's peak then IO's (`OE3_IO_vsN_panel_diff.txt`), checked against the spec's bands (spec :177-187) [the change is my subtraction of the
two printed values].

R0: every arm's change falls inside its band:
- eps_c -0.2819 -> -0.6979 (:78);
- eps_g -0.4672 -> -1.2500 (:83);
- eps_pQ_nm -0.3275 -> -0.7318 (:92);
- eps_pibar_au -0.1603 -> -0.4573 (:96);
- eps_tp +0.0944 -> +0.2563 (:118);
- eps_ustar A +0.8300 -> +1.4665 (:125);
- eps_ustar B +0.7117 -> +1.2353 (:129);
- eps_pop_bar B +0.7626 -> +1.3175 (:103);
- eps_eff_bar +0.5923 @Q84 -> +0.7126 @Q13 (:79);
- eps_wdr -0.5724 -> -0.5490 (:134);
- eps_s at Q2 -11.2277 -> -11.2008 (`OE3_N_paths.txt:30`; `OE3_IO_paths.txt:30`);
- eps_i, shallower: -0.8699 -> -0.8560 (`OE3_N_signlegs.txt:24`; `OE3_IO_signlegs.txt:25`).

MCE: every arm but one falls inside its band:
- eps_c -0.3069 -> -0.6688 (:4); eps_g -0.4094 -> -0.9611 (:12); eps_pQ_nm -0.5212 -> -0.8097 (:26);
- eps_pibar_au late lobe +0.1733 @Q57 -> +0.3972 @Q63 (:35);
- eps_ustar A +0.5983 -> +0.8081 (:62); eps_ustar B +0.4982 -> +0.7650 (:66);
- eps_eff_bar +0.5622 -> +0.5500 (:7); eps_wdr -0.5620 -> -0.5527 (:74);
- eps_s at Q2 -11.0925 -> -11.0446 (`OE3_N_paths.txt:226`; `OE3_IO_paths.txt:226`);
- eps_i, shallower: -0.8737 -> -0.8240 (`OE3_N_signlegs.txt:30`; `OE3_IO_signlegs.txt:31`);
- eps_pop_bar B +0.5720 @Q80 -> +0.6979 @Q9 (:39): the spec gives no MCE band, only "a Q flag is expected, not a sign"; the line carries
  MOVE, Q and no SIGN, as predicted.
- **eps_tp: MISSED, the other way.** Predicted +0.07 to +0.21 % (more depreciation; spec :183). Measured +0.1061 @Q15 -> **-0.2252 @Q55**,
  flagged SIGN (`OE3_IO_vsN_panel_diff.txt:59`). The early depreciation lobe does grow by about the predicted amount (+0.1050 -> +0.2191 at
  Q16; `OE3_N_paths.txt:370`; `OE3_IO_paths.txt:370`), but IO opens a late appreciation lobe (-0.2213 at Q60 on the grid, `OE3_IO_paths.txt:370`)
  larger than the early lobe, so the peak changes sign. The spec says such a row "is re-read on OE3-S's spread path before any verdict"
  (spec :189). OE3-S is R0 only (spec :271; `OE3_S_N.txt:1`), so that MCE re-read is **NOT MEASURED**. It is a comparator (the eps_tp
  real-rate cell is #SIGN NA, class_bands.txt:139) and touches no verdict: IO is killed by K1 and K2. It is disclosed and recorded.

**The NFA rows at Q200** (`OE3_C5_lr_pair.txt:42-59`):
- eps_i +0.681892 CONVERGING: the verdict matches the prediction, but the value is outside the predicted 0 to +0.6;
- eps_wdr_perm +2.181921 against N +1.604589: outside "within 0.5";
- eps_ustar_B moves from CONVERGING to FAIL MOVING: the prediction said "verdict kept", so this is a miss;
- all the others are as predicted.

### 2.6 QUEUE R1-7 (the spread-probe amendment): does it change a verdict? **No.**

What R1-7 established:
- The spec's C2 "holds BY CONSTRUCTION" is false in the record. The record's `X_AU_SPREF` fill, made from the all-terms-off pass, leaves a
  no-shock AU_SPR of 4.291e-03 %/q (`OE3_S_N.txt:3`; `QUEUE.md:521`).
- At `au_em_a` 0 (the record and N) nothing integrates it: raw max \|AU_SEI_L\| 0.000e+00 (`OE3_S_N.txt:3`), and every arm reads
  dev corrected - dev raw 0.0e+00 (`OE3_S_N.txt` ARM lines). **The null, and so every comparison base, is untouched.**
- At `au_em_a` 1 (IO and C) the raw reference lets the no-shock spread integrate, up to 8.512e-02 in AU_SEI_L (`OE3_S_IO.txt:3`). The Tier D
  runs H2 and H3 used that raw reference. They finished at 16:33 and 16:40 (`OB_session_4.log:80`, `:84`), before the amendment, and the
  amendment changed only `oe3_spread_probe.m`.

Why the verdicts stand:
1. **K1 and K2 come from the LR mini, not from the probe.** The probe measured how far the deviations depend on the reference: at most 1.6e-03
   on IO's eps_tot_perm arm, over AU_I_SYS, AU_SEI_L, AU_S_BAR, AU_S_GAP, AU_I_GAP, AU_PI_GAP_TAR (%/q) and AU_U_GAP (pp)
   (`OE3_S_IO.txt:139`; series list `build/OE3/tools/oe3_spread_probe.m:110-111`).
   - K1's excess over its bar (0.026856 against 0.005, `OE3_IO_vsN_lr_diff.txt:628`) is more than ten times that bound.
   - K2's excess (0.030560 against 0.02, `:631`) is in pp a year. Annualising the %/q bound four times still leaves it under the excess
     [inferred].
2. **Clause 4 survives the bound on the rows the bound covers.** eps_pQ_nm RER sits outside tolerance at -0.016514 (`:596`) with a bound of
   2.4e-05 (`OE3_S_IO.txt:167`). eps_c RER sits at +0.010331 (`:576`) with a bound of 5.8e-06 (`OE3_S_IO.txt:13`). One row is **not** robust:
   eps_pibar_au RER (-0.010011, `:599`) is 1.1e-05 past its tolerance [inferred], and its bound is 6.5e-05 (`OE3_S_IO.txt:41`). The AU_IB, AU_X
   and AU_K rows are outside the bound's series set, so their robustness is NOT MEASURED. Clause 4 fails either way.
3. **Holding the spec to its letter does not rescue IO either.** On the raw reference C2 fails, and "a failure voids the R0 reads of that run"
   (spec section 6). IO's R0 reads would then be VOID, which makes IO NOT MEASURED. A NOT MEASURED variant cannot be adopted, and an IO pass
   was in any case FOR THE PRINCIPAL, never a landing (K5).

So R1-7 changes no verdict. It changes what C2 can show: it is no longer a falsifiable control on SPR and SEI (2.5). Its real yield is a
record finding for the register: **any future landing that sets `au_em_a` > 0 must fill `X_AU_SPREF` exactly** (a pass with only the EM gates
off), not from the all-off pass (`QUEUE.md:521`). This is not owed at this LAND, because no integral lands.

## 3 Verdict per candidate

| candidate | verdict | deciding line |
|---|---|---|
| E1 (cite XE1/DOLS beside `au_pcib_theta`; CALIBRATED, value unchanged) | **ADOPT** (label only) | `OE3_P.txt:33`: "DOLS t against the anchor +0.68 -> PASS" |
| E2 (`au_s_tot` classed PORTED, unidentified on history) | **ADOPT** (classification only) | `OE3_P.txt:79`: "sd ... 0.0000 over 134 quarters ... -> UNIDENTIFIED" |
| E3 (`au_fr_rho`/`au_sp_rho` as one AR(2); record) | **NOT ADOPTED** (no value proposed; recorded). The `au_fr_rho` ESTIMATED -> PORTED label fix rides row L | `OE3_P.txt:76`: "F(2, 130) = 0.080, p = 0.923" |
| E4 (the split 0.214/0.1856 and the speed 0.944; record) | **NOT ADOPTED** | `OE3_P.txt:70`: "P2 VERDICT: VOID (C4 FAIL ...)" |
| IO (integral-only: `au_oe3_k` 0, `au_em_a` 1.0) | **NOT ADOPTED** | `OE3_IO_vsN_lr_diff.txt:628` K1 KILL (-0.034030), `:631` K2 KILL (0.030560), `:574` 31 newly not passing |
| D-C (control: record + integral) | NOT ADOPTED (a control, not a candidate). Re-adding the integral alone gives 31 newly not passing rows | `OE3_C_vsN_lr_diff.txt:574` |
| D-A (diagnostic: slower part off, no integral) | NOT ADOPTED (a diagnostic). It fails R470's test, as expected | `OE3_A_vsN_lr_diff.txt:76` K1 KILL (-0.086593) |

## 4 What LAND must carry (batch OE)

**Parameter values: none change.** The following stay exactly at their compiled values: `au_theta_rer_com` 0.214,
`au_pcib_theta` 0.185552, `au_pcib_rho` 0.944, `au_fr_rho` 0.775, `au_s_tot` 3 (`OE3_P.txt:4`), and `au_em_a` 0 (`OE3_S_N.txt:2`, the null
run on the record's value; also spec :70). `au_sp_rho` 0.3544026773 (`OE3_P.txt:4`) also stays, unless
batch BV's pilot re-estimates it (QUEUE I-2). The Tier D patch `build/OE3/patches/oe3_pcdv_switch.py` and the `au_oe3_k` switch must
**not** land.

**Apply scripts (row L, main session, `build/OE3/RUNLIST.md:239-259`; `QUEUE.md:451-452`):**
1. `python3 build/OE3/patches/apply_OE3_labels.py --stage labels --root <live repo>`. Pass `--root` explicitly. The script refuses unless
   `OE3_P.txt` carries the token and E1 clause (1) reads PASS, which it does (`OE3_P.txt:33`). It makes three edits:
   - `au_pcib_theta`'s comment in `auspac/model/apply_review_rows.m` (ROW UF sprintf) keeps CALIBRATED (R479) and gains the citation. Its
     numbers come from `OE3_P.txt:28` and `:83`: levels 0.4037 (s.e. 0.0389), DOLS 0.4238, t +0.68;
   - `au_fr_rho`'s comment goes from "ESTIMATED persistence" to "PORTED persistence";
   - one `PORTED   au_s_tot   # ...` line goes into `auspac/aux/provenance_pin.txt`.
2. `python3 build/OE3/patches/apply_OE3_labels.py --stage pin --root <live repo>`, with a FRESH model object (before the landing pilot or after
   its export leg). It changes `UNCLASSIFIED = 35` to `34` in `auspac/aux/provenance_table_pin.txt` only if `make_provenance_table.py --check`
   reports 34. ⚠ Never run `make_provenance_table.py` without `--check`.
3. The comment edits change the joint, so they ride batch OE's light battery (spec section 10). They need no battery of their own.

**Disclosures owed.** Fill `build/OE3/OE3_DISCLOSURE_DRAFT.txt`, copy it to `evidence/`, and append it as one line of
`auspac/scenario/DISCLOSURES.txt`. Re-read its Check DN pointers on the landed class table. The draft needs these changes:
- **(a) Policy rate.** Fill the share with the inflation leg's 57 % (`OE3_R.txt:10`). The D-A clause must say both halves of the measurement:
  without the slower part the R0 rate still eases to -0.0652 @Q16 and then rises to +0.2143 @Q157, and MCE never eases (peak +0.3596 @Q80)
  (`OE3_R_A.txt:3`, `:8`, `:13`; `OE3_A_vsN_panel_diff.txt:25`). The slower part is the main cause, not the only one. Fill P1(a): levels
  0.4037 (s.e. 0.0389), DOLS 0.4238, t against 0.40 +0.68 (`OE3_P.txt:28`).
- **(b) Rewrite, do not keep as drafted.** The measured terms-of-trade loadings sit **below** the RBA 0.63 to 0.98, not inside it:
  - the model's 0.40 is 0.587 on the terms of trade (eta 0.688);
  - the direct DOLS is 0.551 (s.e. 0.068), with t vs 0.63 -1.16 and vs 0.98 -6.33 (`OE3_P.txt:36`, `:39`);
  - the unit-mismatch point about the class band still stands;
  - add that on the post-2000 sample the Engle-Granger test does not reject no cointegration at 5 % (-3.37 against -3.376, `OE3_P.txt:30`),
    and that with both regressors the terms of trade carries more of the fit (t +3.39 against +2.02, `:40`).
- **(c)** `au_s_tot`: sd 0.0000 (`OE3_P.txt:79`). The proxy slope is +1.793, with t against -3 of +2.27 (`:80`): the non-binding proxy is
  inconsistent with the model's value at 5 % and sets nothing (R272).
- **(d)** IO was re-read and killed:
  - K1: unemployment gap -0.034030 pp at Q200 against the null's +0.007174 (`OE3_IO_vsN_lr_diff.txt:628`);
  - K2: CPI 0.030560 pp a year (`:631`);
  - 31 R0 long-run rows newly not passing, the same 31 under the integral with the slower part kept (`OE3_C_vsN_lr_diff.txt:574`);
  - the record's closure (row SD, R493) stands;
  - two panel findings on IO, recorded and not tuned: the MCE eps_tp real-rate peak moves the other way from section 5b's prediction
    (+0.1061 @Q15 -> -0.2252 @Q55, `OE3_IO_vsN_panel_diff.txt:59`; its MCE spread-path re-read NOT MEASURED, OE3-S being R0 only), and the
    MCE eps_tot_perm unemployment gap flips sign at its peak (+0.0714 @Q6 -> -0.0891 @Q30, `:53-54`), the panel face of K1.
- Add one record sentence for P3 and P2. P3: the live gap law's AR(2) does not reject (0.775, 0.3544), with F p 0.923 and larger root 0.8088,
  t +0.44 (`OE3_P.txt:75-76`). P2: the split and the speed stay CALIBRATED because P2 is VOID, coverage 0.42 (`:69-70`). The profile's sum
  +0.5072 at the shipped speed (`:64`) is not evidence.

**Register entry.** Record:
- the verdicts above;
- R1-7's finding (the record's reference fill leaves a no-shock AU_SPR of 4.291e-03 %/q, harmless at `au_em_a` 0; an integral that returns
  must fill `X_AU_SPREF` exactly);
- that the spec's prediction misses (P1(c), P2, P3, D-A, and section 5b's MCE eps_tp real-rate peak under IO) are recorded, not tuned.

## 5 Dependencies on other rows

- **I-2, OE3-P is record-only.** Its S3 reproduces the record's `au_sp_rho`. Batch BV's pilot re-estimates `au_sp_rho`, so S3 would compare
  against a different value on the BV record. The numbers the labels cite (P1) and E2 (P4) are data-only and do not move with BV. Re-run the
  probe only if a later reader needs S3 on the BV record.
- **I-3, the s_gap persistence pair.** BV's set A (base `bv2 A`, `OB_bv3_base.txt:1`) carries row S with `bc_rho_s_belief` +0.90072
  (t vs the anchor +3.20; `BV_est.txt:85`, IN set A at `BV_est.txt:182`). If BV is adopted, the belief law's persistence leaves the live
  `au_fr_rho` 0.775. OE3's PORTED label for `au_fr_rho` stays correct, but the satellite's "= live rho_s" equality fails, and both memos must
  name this. P3's AR(2) on the live gap does not reject 0.775 (`OE3_P.txt:76`). These are two different objects, and neither memo should
  read one as contradicting the other.
- **I-4 and I-5.** IO is not adopted, so no BV + IO joint sign read is owed, and OE2's FQ weight, computed at `au_em_a` 0, is not voided by OE3.
- **I-10.** OE3's long-run base is its own Tier D null N, not RDRL1. H7 shows N equal to OE1-T0 (`OB_null_T0_vs_OE3N.txt:3`).
- **Landing order.** The labels ride batch OE's light battery. If batch BV lands first, that battery runs on the BV record, and the
  disclosure's Check DN numbers (eps_tot_perm policy rate and real rate) must be re-read from the class table landed there.

## 6 What I could not determine

- **The base and read not-passing counts (37 -> 63), the 20/11 inside/outside split and the five healed rows** were counted by me from the
  listed lines. No tool printed them. The reproduction: count the R0 `LRROW` lines whose verdict is not PASS\*, REPORT or ABSENT.
- **Robustness of the AU_IB, AU_X and AU_K newly-failing rows to R1-7's raw reference:** NOT MEASURED. The probe's bound covers seven
  series only. The probe simulates with `auspac_simul_bw`. I did not verify that the LR mini uses the same solver path.
- **Why IO's and C's corrected no-shock paths differ from N's** in nominal-income series (AU_GDPI_N 1.25e+00, `OE3_S_IO.txt:4`) while every
  C2 leg reads 0. The unit and the cause were not determined. Deviations are taken against each run's own no-shock path.
- **The label text "native fit 0.866"** (`apply_OE3_labels.py`, from `financial_block_report.txt:62` per the spec) was not checked against
  any evidence in this programme. P3's AR(2) larger root is 0.8088 (`OE3_P.txt:75`). Whether the label should also cite P3 is a LAND
  wording choice.
- **Whether clause 4 counts `eps_ustar_B` rows.** That arm is a sensitivity, not a wall. Clause 4 fails without them (28 rows).
- **Whether D3's own scorer reads MCE `eps_tp cpi_inflation_yy_pp` by peak or by lead lobe.** I read the lead lobe, as the spec instructs
  (K3).
- **IO's HY, W1, W2, W3e and Q400 reads:** NOT MEASURED, and not owed after the kill. The MCE half of C2 rests on construction only
  (spec section 6).
- **The MCE eps_tp real-rate miss on OE3-S's spread path** (spec :189 asks for that re-read): NOT MEASURED, because OE3-S is R0 only
  (spec :271). Why IO's late MCE appreciation lobe on eps_tp appears was not determined.
- The register entries R273, R272 and R475 were not re-read beyond what the spec quotes. In particular, whether R475's "1.0" is `au_em_a`
  is open (spec :257, :325); this adjudication says only that IO restores `au_em_a` to its pre-SD value 1.0.

## Revision (2026-12-04, after the verifier's STOP)

All five failures were checked against the evidence; all five stand, and each is fixed in place:
1. **LAND citation for `au_em_a` 0.** `OE3_P.txt:4` does not list `au_em_a`. Section 4 now cites `OE3_S_N.txt:2` (and spec :70) for it,
   and keeps `OE3_P.txt:4` for the other values.
2. **K4 and adoption clause 3.** `OB_session_5.log:20` gives the K3 flag ("OB_OE3_K3=skip (K3 not adjudicated PASS)"), not K1/K2, as the
   skip reason. Both rows now quote the log's own reason and mark the K1/K2 ground as [inferred] from spec :231. No verdict changes: K4 is
   NOT MEASURED either way.
3. **K3 mapping.** Three of the 25 SIGN lines were missing (`OE3_IO_vsN_panel_diff.txt:53-55`). They are now mapped: :53-54 are #NOBAND /
   unbanded (class_bands.txt:226) and :55 is unbanded. The K3 PASS stands. The unemployment-gap sign flip after a commodity rise is now
   stated, with its R0 and MCE paths, as the panel face of K1.
4. **R475.** The claim that `au_em_a` 1.0 "is R475's value" is dropped; the row now says what the spec states (its pre-SD value, spec
   :256-257) and that R475's referent is undetermined (spec :257, :325).
5. **Section 5b.** The read now covers MCE as well as R0. The MCE eps_tp arm misses the other way (`OE3_IO_vsN_panel_diff.txt:59`); its
   spread-path re-read is NOT MEASURED (OE3-S is R0 only). Recorded in sections 2.5, 4 (disclosure (d) and the register line) and 6.
   While extending the read I also added the eps_s arm (R0 and MCE), which the earlier list had left out; it is inside its band.

Rejected: nothing. No verdict in section 3 changes.
