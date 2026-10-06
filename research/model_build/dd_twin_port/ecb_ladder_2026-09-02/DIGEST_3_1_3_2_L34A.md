<!-- repo-head: 83a92299 | battery L34A | written: 2026-09-05 -->
# DIGEST — L34A (JOINT 3.1+3.2+Part D), numbers only (Sonnet)

```
parity/monetary_irf_report.txt   L34W: TIER 1 STRUCTURAL PASS; TIER 2 PHASE MISS; 7 of 7 TIER-3 COMPARATORS OUTSIDE BAND
                                  L34A: TIER 1 STRUCTURAL MISS — a SIGN or DIRECTION leg failed, which is a REGRESSION
parity/pf_monetary_irf_report.txt L34W: TIER-3 COMPARATORS OUTSIDE BAND — MEASURED, ATTRIBUTED, NOT WALLED
                                  L34A: DIRECTION leg failed, which is a REGRESSION (8 of 8 legs also outside the band)
probes/rb3a_probe_report.txt     L34W: RB3A PROBE: PASS through K6 — the financial/FX extension survives the harness; K7/K8 next
                                  L34A: RB3A PROBE: KILL at K0 — option (b) becomes the recorded permanent stance (DECISION_RULE §4)
parity/shock_battery_report.txt  L34W: TIER 1 STRUCTURAL MISS on 15 leg(s); TIER 2 PHASE MISS on 68; 88/92 TIER-3 OUTSIDE BAND; 4 UNATTRIBUTED
                                  L34A: TIER 1 STRUCTURAL MISS on 12 leg(s); TIER 2 PHASE MISS on 69; 88/92 TIER-3 OUTSIDE BAND; 4 UNATTRIBUTED
terminal-condition fixed point:  L34W CORRECTNESS relres = 1.241e-15 (wall 1e-10) : true
                                  L34A CORRECTNESS relres = 1.133e-15 (wall 1e-10) : true
triple:                          L34W endo 372 (aux 66) | exo 122 | param 738 | mod_sha1 6d584195df63
                                  L34A endo 374 (aux 66) | exo 122 | param 736 | mod_sha1 6ef474fb5a70
guard sweep deltas:
  check_coverage    L34W PASS            -> L34A FAIL (1 finding)
  check_twin_claims L34W PASS            -> L34A FAIL
  check_twin_structure L34W PASS(19 adjudicated EXPECTED) -> L34A PASS(18 adjudicated EXPECTED)
  check_equivalence L34W FAIL(43 findings) -> L34A FAIL(51 findings)
  check_twin_irf    L34W PASS            -> L34A FAIL
  check_workflow_status L34W PASS 36/65 LANDED/RULED,14 OPEN,10 BLOCKED -> L34A PASS 37/66 LANDED/RULED,14 OPEN,10 BLOCKED
  check_pin_freshness L34W PASS(0 hard-stale,19 drift-only,0 not-in-leg-set) -> L34A FAIL(22 hard-stale,13 drift-only,0 not-in-leg-set)
```

**(2) ABORT/UNREGENERATED grep, `L34A_*.log`**
Only one hit, in `L34A_pilot.log:3465`: "bracketed two-unary-op regressor remains the preprocessor HARD ABORT (§1.-73)." — this is prose describing a general hazard class, not a fired abort for this battery. No other ABORT/UNREGENERATED hits in any L34A log.

**(3) `endo ` line, `L34A_export.log:21`**
`endo 374 (aux 66) | exo 122 | param 736 | mod_sha1 6ef474fb5a70`

**(4) `pf_termpe:` own-rate lines + `pf_e2_e3` front-loading line (`L34A_pf.log`, first occurrence, ~L524-529)**
```
pf_termpe: AU_IB_NM (AU_IB_NM_TARGET) gObs +5.6622e-03 own +5.5602e-03 [AU_IB_NM_O] -> OWN (gap-drift 0.036 of the wall, spread 0.000/0.30; typed p +0.01633, nearest typed REAL at 0.036 of the wall)
pf_termpe: AU_IH (AU_IH_TARGET) gObs +5.0693e-03 own +5.5602e-03 [AU_IH_O] -> OWN (gap-drift 0.175 of the wall, spread 0.000/0.30; typed p -0.07854, nearest typed REAL at 0.175 of the wall)
pf_termpe: AU_PQ_NM (AU_PQ_TARGET) gObs +1.5853e-02 own +1.5852e-02 [AU_PQ_O] -> OWN (gap-drift 0.000 of the wall, spread 0.042/0.30; typed p +1.64685, nearest typed NOMINAL at 1.437 of the wall)
```
`pf_e2_e3` front-loading line (`L34A_pf.log:8402`, from `pf_e2_e3_report.txt`): "FRONT-LOADING (reported, not walled): 10y TR-leg impact/peak = 0.000 (R0) vs 0.000 (PF). ... only the PF side is form-comparable; a PF ratio near 1 reproduces the forward regimes' front-load." GDP TR share: twin-R0 0.57 vs prod R0 0.57; twin-PF 0.59 vs prod R1 0.53.

**(5) `dd_twin/parity/monetary_irf_report.txt`**
TIER 1 block: "TIER 1 STRUCTURAL (BLOCKS): sign of every peak, fx_ok, the direction legs : false" — SIGN passes on all eight legs individually (consumption, both investment legs, prices, employment, unemployment, term structure, exchange rate); the `false` is driven by the FX_Q1_POS_PIN breach below.
fx_ok block:
- WALL P15 fx_ok — AUD appreciates Q1-Q12 (s_gap ≤0 throughout, peak negative): **true**
- fx_ok (R10-P §1.-319 window form + twin_s_peak<0 + positives confined to Q1): **true**
- strict all(irf_s(1:12)<=0) [diagnostic]: **false**; irf_s(1) = **+2.506e-06**
- production s_gap(Q1) REGIME=0 = +3.735e-05 (M1 run 6)
- pos quarters in Q1..Q12 = [1]
- `FX_Q1_POS_PIN: BREACHED -- irf_s(1) = +2.506459e-06 > pinned -4.124619e-02 + tol 2.000e-09 (fx_ok = false)`
10y line: peak +0.051449 %/q @Q2 = +0.2058 pp annualised, against certified +0.0520 %/q @Q2 (+0.2062 pp ann.); COMPARATOR P14 rel miss 0.0106 (1× the 1e-2 band).
Business-investment line: peak -2.153414% @Q10 against certified ln_IB peak -2.1568% (COMPARATOR P5 rel miss 0.0016, WALL P4 sign true, WALL P5q phase quarter twin Q10 vs certified Q11: false).
`AU_I10Y_GAP(Q1)`/`AU_PV_I_UIP(Q1)` — not printed in this file (P4a not directly reported here).

**(6) `dd_twin/parity/pf_monetary_irf_report.txt`**
DIRECTION leg that failed, quoted: "TIER 1 STRUCTURAL (BLOCKS): sign on all 8 legs, fx_ok, employment falls : false" (all 8 individual sign legs print `true`; the `false` again traces to the FX pin breach below).
fx_ok block:
- WALL fx_ok — AUD appreciates Q1-12 forward regime: **true** [path Q1/Q2/Q4/Q8/Q12 = -0.0015/-0.2121/-0.4795/-0.6424/-0.6084]
- fx_ok (R10-P window form + irf.S(qs)<0 + positives confined to Q1): **true**
- strict all(fx<=0) [diagnostic]: **true**; fx(1) = -1.503e-03
- production s_gap(Q1) REGIME=0 = +3.735e-05
- pos quarters in Q1..Q12 = []
- `FX_Q1_POS_PIN: BREACHED -- fx(1) = -1.503005e-03 > pinned -4.125805e-02 + tol 1.594e-09 (fx_ok = false)`
irf.S(1..4): S(1)=-0.0015, S(2)=-0.2121, S(4)=-0.4795 (Q8=-0.6424, Q12=-0.6084 also printed).

**(7) `dd_twin/probes/rb3a_probe_report.txt` — K0 block (full file, 87 lines)**
- K0a: "consumption_joint_mce.mod byte-identical to the pre-extension tracked file (before/model/): **false**"
- K0b: "ON differs from OFF in exactly ONE line: **true** (1 lines differ; H = 40 READ from the block report)" — the rewritten equation is the 40-term perceived-AR form `AU_I10Y_GAP = (1/40)*(AU_I_GAP+...+AU_I_GAP(+39))+res_AU_I10Y;`; "perceived weights absent from it: **true**"
- K1-K6 all `true` (K2 sub-item "auxiliaries reconstructed 64": **false**, disclosed as expected/correct-to-skip)
- Final line: "RB3A PROBE: KILL at K0 — option (b) becomes the recorded permanent stance (DECISION_RULE §4)"

**(8) `dd_twin/blocks/financial_block_report.txt` — `=== LADDER ROWS 3.1+3.2 ===` block**
- C1 (row 3.1, AU_PV_I): launch 1993Q2; regressors finite through 1993Q1/Q2–2026Q1 (AU_U_GAP/AU_PI_M end 2025Q4)
- C1 (row 3.2, AU_PV_I_UIP): 15 regressors, ranges 1993Q1/Q2–2026Q1 (AU_U_GAP, AU_PI_M end 2025Q4); **AU_I_US carried-forward count = 0**
- C1-C3: sd(AU_PV_I)=0.1301, sd(AU_PV_I_UIP)=0.2535, sd(AU_I10Y_GAP)=0.5173, sd(AU_I_GAP)=0.4537, sd(AU_S_GAP)=11.5516 — all PASS bounds
- C4: no explicit labeled "C4" line found in this report/log for row 3.1/3.2; the `dyn_ols` reproduction (ROW 2.4b pass 0, `au_rkb_i10y +0.7208421546 / au_rkb_ar_L1 +0.2327334602`) is unchanged from the prior export value (+0.6133093029/+0.3209452385, sample-effect delta printed, not a row 3.1/3.2 control)
- C6 (row 3.1, 2026Q1): 14 term contributions printed, e.g. AU_I_GAP -0.0379495536, AU_YHAT_DW_GAP -0.0040705188 (full list in log)
- C6 (row 3.2, 2026Q1): 15 term contributions printed, e.g. (AU_I_US-AU_IBAR_US) -0.0004285940, AU_I_GAP -0.0795719216
- C7: "five bridges visible, none on the other nine" (3.1); "five bridges visible, none on AU_PI_US_GAP or (AU_I_US-AU_IBAR_US)" (3.2)
- C13a: `au_i_ss == au_iss_dom` PASS; C13b: `au_s_uip == alpha_s_uip` PASS
- C14: au_s_uip=+0.0185000000, au_s_pi=+1.0000000000, au_s_rho=+0.7750000000, au_s_tot=+3.0000000000
- C16: au_s_uip / au_s_pi / au_s_rho / au_s_tot each resolve forward to 1 name (itself); 0 other names are its substring
- C-D1 [Part D]: au_s_pi = alpha_s_pi(0.01) × S_BRIDGE(100) = +1.0000000000 == compiled +1.0000000000

**(9) `dd_twin/parity/equivalence_report.txt`**
`EQUIVALENCE (DIAGNOSTIC): INSIDE 18; NEAR 22; ATTRIBUTED-LEDGER 0; ATTRIBUTED-UNPORTED 63 [ib_nm 6, employment 14, housing 3, pQ 3, wages 6, exports 4, imports 3, fiscal 9, financial 6, supply 7, consumption-remainder 2]; NULL 9; DEFECT 44`
No literal "legs compared" field in this file; sum of the token counts = 18+22+0+63+9+44 = **156** (note: 145 shocks×legs in the ladder's own equivalence_legs.csv per item 10 below — the 156 vs 145 discrepancy is unreconciled here, disclosed not interpreted).

**(10) `python3 dd_twin/aux/diff_legs.py research/model_build/dd_twin_port/ecb_ladder_2026-09-02/equivalence_legs_BEFORE_3_1_3_2.csv`**
145 legs before, 145 after. **133 legs changed, 7 SIGN FLIPS**:
```
eps_c/real_exchange_rate_pct        +0.012138 -> -0.087701   @29->5   DEFECT -> ATTRIBUTED(unported:financial)
eps_g/exports_pct                   -0.017324 -> +0.028698   @3->15   DEFECT
eps_g/real_exchange_rate_pct        +0.009407 -> -0.037921   @26->6   DEFECT -> ATTRIBUTED(unported:financial)
eps_s/policy_rate_ann_pp            +0.205976 -> -0.188359   @29->9   DEFECT
eps_s/policy_rate_qtr_pp            +0.051494 -> -0.047090   @29->9   DEFECT
eps_tot_perm/unemployment_gap_pp    +0.033496 -> -0.038917   @21->6   ATTRIBUTED(unported:employment) -> DEFECT
eps_tot_perm/unemployment_rate_pp   +0.033496 -> -0.038917   @21->6   ATTRIBUTED(unported:employment) -> DEFECT
```

**(11) `biphasic_legs.csv` BEFORE vs AFTER**
`t1b_sign_ok` changed on 3 rows:
```
eps_c/real_exchange_rate_pct       1 -> 0   label LOBE-ORDER -> (none)
eps_pibar_au/real_exchange_rate_pct 0 -> 1  label INVERTED -> LOBE-ORDER
eps_g/real_exchange_rate_pct       1 -> 0   label LOBE-ORDER -> (none)
```
R8 leg `eps_pibar_au/real_exchange_rate_pct`:
- BEFORE: twin_hump=0.0022749, twin_hump_q=9, twin_tail=-0.0089670, twin_tail_q=23, twin_lobe_ratio=NaN, twin_at_cert_peak=-0.0041897, t1b_sign_ok=0, label=INVERTED, cert=0.918572@Q16, verdict=DEFECT
- AFTER: twin_hump=0.0815700, twin_hump_q=23, twin_tail=-0.4994373, twin_tail_q=4, twin_lobe_ratio=0.163324, twin_at_cert_peak=0.0515760, t1b_sign_ok=1, label=LOBE-ORDER, cert=0.918572@Q16, verdict=DEFECT

`eps_g/real_exchange_rate_pct`:
- BEFORE: twin_hump=0.0094067@26, twin_tail=-0.0059196@43, twin_lobe_ratio=NaN, twin_at_cert_peak=-0.0006510, t1b_sign_ok=1, label=LOBE-ORDER, cert=-0.127553@Q17, verdict=DEFECT
- AFTER: twin_hump=0.0258922@13, twin_tail=-0.0379208@6, twin_lobe_ratio=0.682796, twin_at_cert_peak=0.0234635, t1b_sign_ok=0, label=(none), cert=-0.127553@Q17, verdict=ATTRIBUTED(unported:financial)

`eps_i/real_exchange_rate_pct`:
- BEFORE: twin_hump=-0.0001144@200, twin_tail=-0.1268498@8, twin_lobe_ratio=NaN, twin_at_cert_peak=-0.1268498, t1b_sign_ok=1, label=(none), cert=-1.320225@Q8, verdict=ATTRIBUTED(unported:financial)
- AFTER: twin_hump=2.5065e-06@1, twin_tail=-0.5968091@8, twin_lobe_ratio=NaN, twin_at_cert_peak=-0.5968091, t1b_sign_ok=1, label=(none), cert=-1.320225@Q8, verdict=ATTRIBUTED(unported:financial)

Row 1.3's five legs BEFORE/AFTER (twin_at_cert_peak / t1b_sign_ok / label):
```
eps_pop_bar/real_exchange_rate_pct  BEFORE 0.0260676 sign_ok=1 label=(none)  -> AFTER 0.0764523 sign_ok=1 label=(none)
eps_ustar/real_exchange_rate_pct    BEFORE 0.0265855 sign_ok=1 label=(none)  -> AFTER 0.0424076 sign_ok=1 label=(none)
eps_s/policy_rate_ann_pp            BEFORE -0.1469547 sign_ok=1 label=LOBE-ORDER lobe_ratio=0.940128 -> AFTER -0.1321930 sign_ok=1 label=(none) lobe_ratio=0.977589
eps_s/policy_rate_qtr_pp            BEFORE -0.0367387 sign_ok=1 label=LOBE-ORDER lobe_ratio=0.940128 -> AFTER -0.0330483 sign_ok=1 label=(none) lobe_ratio=0.977589
eps_g/exports_pct                   BEFORE 0.0042321 sign_ok=0 label=(none)  -> AFTER 0.0190101 sign_ok=0 label=INVERTED
```
`eps_i/business_investment_pct`:
- BEFORE: twin_hump=0.259271@61, twin_tail=-3.615289@10, twin_lobe_ratio=0.071715, twin_at_cert_peak=-3.593174, t1b_sign_ok=1, cert=-2.156765@Q11, verdict=ATTRIBUTED(unported:ib_nm)
- AFTER: twin_hump=0.299099@59, twin_tail=-2.153414@10, twin_lobe_ratio=0.138895, twin_at_cert_peak=-2.123962, t1b_sign_ok=1, cert=-2.156765@Q11, verdict=**INSIDE**

Rows with twin_lobe_ratio ≥ 0.95 AFTER (5 rows):
```
eps_s/policy_rate_ann_pp            0.977589  sign_ok=1  label=(none)
eps_s/policy_rate_qtr_pp            0.977589  sign_ok=1  label=(none)
eps_ustar/consumption_pct           0.960027  sign_ok=1  label=(none)
eps_tot_perm/unemployment_rate_pp   0.996494  sign_ok=0  label=INVERTED
eps_tot_perm/unemployment_gap_pp    0.996494  sign_ok=0  label=INVERTED
```

**(12) Guard sweep finding text (`dd_twin/L34A_guards.log` summary + re-run of the named check scripts against the current on-disk L34A state, tree confirmed dirty/uncommitted)**
- Check C: log says FAIL (1 finding); re-running `check_coverage.py` now now prints **PASS** (COVERAGE 157/377, UNADJUDICATED 0, SUM CONTROL 377/377 True) — disclosed discrepancy between the logged verdict and the current on-disk state, not reconciled here.
- Check T failing claim text: 3 unresolved candidates, all `financial.mod:364` — `AU_CP_GAP [class D] drivers: AU_B_G, AU_W_G_GAP`; `AU_I10Y_GAP [class D] drivers: AU_PV_I, res_AU_I10Y`; `AU_TP_GAP [class D] drivers: AU_USTP_GAP, AU_Y_GAP, res_AU_TP` — each flagged against the comment "STILL NOT WIRED: AU_TP_GAP / AU_CP_GAP into AU_I10Y_GAP (filed; would double-count)".
- Check U failing sentence (S1 STALE, 17 rows), first entries: `README 6.2 business inv peak quoted -1.9874 vs live -0.9546`; `README 6.2 GDP peak quoted -0.3629 vs live -0.3714`; `README parity-1 business inv % quoted 167.62 vs live 99.84`; plus RDP endo/param/parity-tier/pop-multiplier/coherence/RBA-yy claims all quoted-vs-live mismatched.
- Check Q's 22 hard-stale names, first 10: `eps_c/business_investment_pct`, `eps_s/imports_pct`, `eps_wdr/business_investment_pct`, `eps_wdr/policy_rate_ann_pp`, `eps_i/exports_pct`, `eps_g/exports_pct`, `eps_c/real_exchange_rate_pct`, `eps_pibar_au/policy_rate_ann_pp`, `eps_i/imports_pct`, `eps_g/real_exchange_rate_pct`.
- Check Z 43→51: new/notable findings this run — 2 retirement notes (`pinned DEFECT eps_c/real_exchange_rate_pct no longer appears`, `pinned DEFECT eps_g/real_exchange_rate_pct no longer appears`), 3 UNPINNED DEFECT (`eps_i/gdp_pct`, `eps_tot_perm/unemployment_rate_pp`, `eps_tot_perm/unemployment_gap_pp`), 1 new unpinned knife-edge (`eps_ustar/consumption_pct`, ratio 0.960). S4 TOTAL GAP = 107 (pin 107); S5 INSIDE = 18 (pin 18); S6 regression register: 1 standing, `eps_i/consumption_pct` INSIDE→ATTRIBUTED(unported:wages) at M2. A byte-exact list of L34W's original 43 findings was not found on disk to diff against; the 51-line current list was captured in full above/in tool output.
- Check BR's finding: `au_s_pi = 1 vs alpha_s_pi = 0.01 x 100 [...] live ratio 100 : OPEN -- now satisfied: re-adjudicate the row`; the 1 FAIL finding is `✗ S2 OPEN bridge defect au_s_pi (live ratio 100, expected 100): T1: ported RAW at financial.m:131, the leg runs at 1/100 of production's strength (SYNTHESIS §3 T1). ⛔ BUILT, MEASURED,` (registry note not yet updated to match the now-satisfied ratio).

**(13)**
`git hash-object dd_twin/model/consumption_joint.mod` = `6ef474fb5a70` (matches L34A's `mod_sha1`).
`dd_twin/aux/fx_q1_pos_pin.txt` non-comment lines: **none** — every line in the file is `#`-commented (the pre-stage L34W R0/PF rows are commented history; no live R0/PF row has been written despite the battery running, even though `monetary_irf_report.txt`/`pf_monetary_irf_report.txt` both report `FX_Q1_POS_PIN: BREACHED` against the old commented `-4.124619e-02`/`-4.125805e-02` values).
