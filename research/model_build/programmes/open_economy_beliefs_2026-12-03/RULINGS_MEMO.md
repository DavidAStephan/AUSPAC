<!-- model-sha1: b7e77fdc54fb9b326ed715d153d72bcaef8b8f2a | repo-head: bf1ff92 | flags:  | written: 2026-12-04 | programme OB (register §1.-1238), WF-2 rulings memo -->
# Programme OB: rulings memo (WF-2, 2026-12-04)

For the principal. This memo collects the five row adjudications and their independent verification. Paths are relative to this
programme folder. `EV/` is `evidence/`. `BV_ADJ`, `BV3_ADJ`, `OE1_ADJ`, `OE2_ADJ` and `OE3_ADJ` are the files in `adjudication/`, and
`BV_ADJ:279` means line 279 of that file. `RD/` is `research/model_build/programmes/rdp_review_rows_2026-12-02/evidence/`. Every number is
copied from the evidence line the adjudication cites. A number marked [computed] is arithmetic on cited numbers. Nothing was run for this
memo: no MATLAB and no battery. The only commands were greps and `sed` reads of evidence files, used to check the verifier's open findings
(§6). Only this file was written.

Under DESIGN.md:103-104 the verdicts below become **PROVISIONAL rulings under the standing delegation** unless you ask to read the memo
first. A correctness wall that fails at LAND is always a stop. LAND runs two batches, each with one light battery on an unused tag: batch BV
(BV1 to BV3), then batch OE (OE1 to OE3) on the new record (DESIGN.md:105-109).

## 1 Summary

Three changes are adopted. (1) The **re-estimated belief core, set A**: 10 coefficients in 9 rows, with every adoption clause, every wall
and the long-run read passing (`EV/OB_bv_base_check_A.txt:19`). (2) The **business-investment PAC speed, 0.07 -> 0.08** (form K). This is
conditional on set A, and HY and Check RC are left to the landing battery. (3) Two **label and classification changes** in the equilibrium
exchange rate: the commodity loading stays CALIBRATED and cites its DOLS estimate, and `au_s_tot` is classed PORTED. OE2.R's composition
reads become disclosure text. **Not adopted:**
- the belief rows IS (R502 keeps sigma_q at +0.0042) and PIM, and the fiscal belief pair;
- the price speed, on WALL W3e false and nine new long-run FAILs;
- dwellings, mining and hours form S;
- `au_theta_feer` at the live elasticities (OE2.T). The pre-registered K4 leg 2 fires on one MOVING row;
- the import elasticities (OE2.M), the export elasticity (OE2.X) and the pass-through (OE2.P);
- the split and speed of the equilibrium exchange rate (E3, E4);
- the integral-only closure IO, which fails both of OE3's kill clauses and long-run clause 4.

The consumption speed was owed a read and was **not read**: the six-slot cap was spent, so 0.12 stays. **Waiting for you:**
- the imports form (OE1): four options, and the record stays until you rule;
- whether the landing checker's R96 should override OE2's K4 leg 2. The rule as written says no;
- the hours speed (BV3): two samples whose 95 % sets do not overlap;
- four BV items the spec names as yours, none of which blocks set A;
- one BV3 procedural point (PL1b).

Each adjudication was revised once after a verifier STOP. Each was then STOPped again by its re-verification on citation, count or wording
errors. None of those errors changes a verdict, and §6 gives the correction for each.

## 2 Verdicts

Verification: every row is **STOP after revision**. The re-verification found the errors listed in §6, and none of them affects a verdict.
Numbers checked by the verifiers: BV 265, BV3 262, OE1 260, OE2 215, OE3 235.

| row | candidate | verdict | deciding measured line |
|---|---|---|---|
| BV | Set A (rows QM, PI, U, I, US, S, DW, NMK, DPCOM; 10 coefficients) | **ADOPT** (provisional) | `EV/OB_bv_base_check_A.txt:19` ELIGIBLE. Q200 not passing 37 -> 37 (`EV/BV_A_lr_diff.txt:1`), Q400 13 -> 13 (`EV/BV_A_q400_diff.txt:1`). W1, W2 and W3e true (`EV/BV_A_pf_gates.txt:21`, `:34`, `:198`). SIGN LEGS: PASS (`EV/BV_A_signs.txt:7`) (BV_ADJ:279) |
| BV | Set B (rows U, US, S) | NOT READ | Not owed, because A failed no clause (QUEUE.md:123). Session 2 did not run (`EV/OB_session_1.log:489`) |
| BV | Row IS (lambda_q, sigma_q, delta) | NOT ADOPTED | sigma_q -0.0024103, t0 -2.04, the wrong sign (`EV/BV_est.txt:66`). R502 keeps +0.0042, and a row is adopted whole (BV_SPEC:336) |
| BV | Row PIM (rho_pm, b_pm_s_belief) | NOT ADOPTED | No coefficient is significant: rho_pm t0 +1.79 (`EV/BV_est.txt:95`, `:186`) |
| BV | phi_g, rho_g (G-FREE arm) | NOT ADOPTED | The AU_G_GAP frozen-state verdict holds. phi_g is also insignificant, t0 -0.68 (`EV/BV_est.txt:135`) |
| BV | G-FREE bc_delta shift > 1 se | FOR THE PRINCIPAL (§3, D5) | +0.030096 -> +0.072279, a shift of +0.0422 (1.04 se) (`EV/BV_est.txt:138`). It does not block set A |
| BV | Read (i), a1_i free | FOR THE PRINCIPAL (§3, D6) | a1_i +0.95374 (se 0.0204), t against 0.93 +1.16 (`EV/BV_est.txt:141`) |
| BV | Read (ii), the believed rule set to the live rule | FOR THE PRINCIPAL (§3, D7) | Companion only: w 0.208089, spectral radius 0.945000 (`EV/BV_companion.txt:345-346`) |
| BV | Monotone believed-rate retention filter | FOR THE PRINCIPAL (§3, D4) | Monotone NO on set A and on the ported core (`EV/BV_companion.txt:72`, `:9`). Reverting row U restores it (`:75`) |
| BV3 | Business investment W1, `au_ecm_pac_binv` 0.07 -> 0.08 (form K) | **ADOPT** (provisional; conditional on BV set A; HY, Check RC and recalibration at the landing) | W1, W2 and W3e true (`EV/BV3_W1_pf_gates.txt:21`, `:34`, `:198`). Q200 not passing 37 -> 36, NEWLY FAIL 0 (`EV/BV3_W1_digest.txt:35`). LR against zero 4.77 (`EV/BV3_P2_bv2_binv.txt:65`) |
| BV3 | Price W2, `au_ecm_pac_pq` 0.05 -> 0.023786 | NOT ADOPTED | `WALL W3e : false` (`EV/BV3_W2_pf_gates.txt:198`). AU_PQ_NM E(L2) 1.352e-05 against the floor 9.531e-06 (`:187`). Q200 not passing 37 -> 64, NEWLY FAIL 9 (`EV/BV3_W2_digest.txt:42`) |
| BV3 | Consumption W3, `au_ecm_pac_consumption` 0.12 -> 0.05 | NOT READ (cap) | `DROPPED by the cap: 6 of 6 used` (`EV/OB_session_6.log:31`). Under QUEUE.md:335-336, 0.12 stays |
| BV3 | Dwellings W6 | NOT ADOPTED | LR(0.15) 0.01, so the read condition fails and 0.15 stays (`EV/BV3_candidates_bv2.txt:4`) |
| BV3 | Hours form K, W4K | FOR THE PRINCIPAL (§3, D3) | The two 95 % sets do not overlap: FULL 0.250..0.500 against DUMMIES 0.010..0.220 (`EV/BV3_P2_bv2_hours.txt:24`, `:28`; `EV/BV3_candidates_bv2.txt:5`) |
| BV3 | Hours form S, W4 | NOT ADOPTED | Speed t +1.58 (FULL) and +1.80 (ex 2020-21), so the set rule fails (`EV/BV3_candidates_bv2.txt:6`) |
| BV3 | Mining | NOT ADOPTED | LR against zero 1.40 (not significant), LR(0.03) 0.22, so 0.03 stays (`EV/BV3_candidates_bv2.txt:7`) |
| OE1 | (c) rule A: step from 2022Q1 (+0.1044), speed 0.3037, lag 0.0804 | FOR THE PRINCIPAL (§3, D1) | `K10: FIRES` (`EV/OE1_probe.txt:164`), and it also fires outside the window (`:165`). K1 lies between 5 % and 10 % (`:196`). K2 FAILS, power 0.333 (`:197`). Every measured wall passes (`EV/OE1_W1_pf_gates.txt:206`) |
| OE1 | (c) rule B: step from 2023Q2 (+0.0997), speed 0.2297, lag 0.1369 | FOR THE PRINCIPAL (D1) | S3 t -2.69 at its own date, which sits on the search boundary (`EV/OE1_probe.txt:161`, `:153`). No W1 read, so its walls are NOT MEASURED |
| OE1 | (b2): constant and ECM to 2019Q4, speed 0.2986, lag 0.1544 | FOR THE PRINCIPAL (D1) | K3: (b) is a fallback and goes to the principal only (`EV/OE1_probe.txt:199`). Walls and Q400 NOT MEASURED |
| OE1 | (b1): constant on the full sample, ECM to 2019Q4 | NOT ADOPTED | Not offered, because (b2) passes (`EV/OE1_probe.txt:199`) |
| OE1 | (a) keep the record: 0.1515, 0.1455, no step | FOR THE PRINCIPAL (D1); the default until you rule | The shipped gap fails ADF even at 10 % (-2.52 against -2.64, `EV/OE1_probe.txt:26`). S3 on the shipped target -4.74 (`:149`) |
| OE1 | Host intercept, target trend, free index elasticity | NOT ADOPTED | K6 (OE1_SPEC.md:310). The intercept +0.00674 (t 3.35) is reported only (`EV/OE1_probe.txt:174`) |
| OE1 | RVT6 planted pair | NOT ADOPTED (a control) | `K7 T1d: PASS ... (CONTROL: not scored)` (`EV/OE1_K7.txt:137`) |
| OE2 | OE2.T: `au_theta_feer` 0.6719462411824334, `au_feer_qm` 0.2794 | NOT ADOPTED | The R0 SUMMARY reads 13 FAIL (`EV/OE2D3_lr_report.txt:881`) against the null's 12 (`EV/OE2D0_lr_report.txt:881`), so K4 leg 2 fires (SPEC:322-325, pre-registered to count MOVING). The cause is eps_ustar_B R0 AU_K CONVERGING +0.000763 -> MOVING HDEP -0.000238 (`EV/OE2D3_lr_report.txt:589`) |
| OE2 | OE2.M: import elasticities, form (c) composite | NOT ADOPTED | eps_s AU_HH_COR PASS -> FAIL -0.011198 and eps_s AU_M PASS -> FAIL -0.010572 (`EV/OE2D2B_lr_diff.txt:3`, `:5`). It is also conditional on OE1 (c), and theta fails K7 (t -0.12, `EV/OE2_theta.txt:13`) |
| OE2 | OE2.X: `au_xnr_gamma` by DOLS | NOT ADOPTED (no candidate) | t against 0.5357 is +0.30 < 1.96 (`EV/OE2_P1_estimates.txt:48`) |
| OE2 | OE2.P: `au_pmne_w` | NOT ADOPTED (no candidate) | T4 form (p) ADF -4.09 against the 5 % value -4.31: no rejection (`EV/OE2_P1_estimates.txt:257-261`) |
| OE2 | OE2.R: composition reads | ADOPT (disclosure text only, no model change) | `EV/OE2_P2_comp.txt:4`, `:8-9`, `:90-91` |
| OE3 | E1: cite XE1/DOLS beside `au_pcib_theta` (CALIBRATED, value unchanged) | ADOPT (label only) | DOLS t against the anchor +0.68: PASS (`EV/OE3_P.txt:33`) |
| OE3 | E2: `au_s_tot` classed PORTED | ADOPT (classification only) | Regressor sd 0.0000 over 134 quarters: UNIDENTIFIED (`EV/OE3_P.txt:79`) |
| OE3 | E3: `au_fr_rho`/`au_sp_rho` as one AR(2) | NOT ADOPTED (recorded) | F(2,130) 0.080, p 0.923: the compiled pair is not rejected (`EV/OE3_P.txt:76`) |
| OE3 | E4: split 0.214/0.1856 and speed 0.944 | NOT ADOPTED | `P2 VERDICT: VOID (C4 FAIL)` (`EV/OE3_P.txt:70`). Coverage of rho 0.42 (`:69`) |
| OE3 | IO: integral-only (`au_oe3_k` 0, `au_em_a` 1.0) | NOT ADOPTED | K1 KILL: U gap -0.034030 against the null's +0.007174, bar 0.005 (`EV/OE3_IO_vsN_lr_diff.txt:628`). K2 KILL: \|CPI\| 0.030560 against the bar 0.02 (`:631`). 31 rows newly not passing (`:574`) |
| OE3 | D-C (control: record plus integral) | NOT ADOPTED (a control) | 31 newly not passing, the same list as IO's (`EV/OE3_C_vsN_lr_diff.txt:574`) |
| OE3 | D-A (diagnostic: slower part off, no integral) | NOT ADOPTED (a diagnostic) | K1 KILL -0.086593: it fails R470's test, as expected (`EV/OE3_A_vsN_lr_diff.txt:76`) |

The base check required by QUEUE.md:368-369 passes. BV is ADOPT with set A, and BV3 read on `bv2 A` (`EV/OB_bv3_base.txt:1`). So BV3's
BV2-base reads stand and its record-base reads are not needed (BV_ADJ:393-394).

## 3 Decisions for the principal

These are ordered by consequence. Where the pre-registered rule points one way, I say which way and why. Where it does not, I give no
recommendation.

### D1 (OE1) The imports form

The shipped import-target gap is not stationary on the full sample. The pre-registered rule cannot adopt the step form (c), because three
things block it: the stationarity test lands between 5 % and 10 %, the planted-step power is 0.333, and the date set is fragile (K10). It
sends (b2) to you by construction (K3). **The rule does not point either way.** Until you rule, the record stays and nothing for OE1 lands.

| | (1) (c) rule A, step 2022Q1 | (2) (c) rule B, step 2023Q2 | (3) (b2), sample cut at 2019Q4 | (4) keep the record (a) |
|---|---|---|---|---|
| gap ADF | -4.00, between rule A's 5 % (-4.09) and 10 % (-3.80) (`EV/OE1_probe.txt:29`, `:32`) | -5.02 against its own 5 % of -4.47 (`:30`, `:33`) | -3.34 against 5 % -2.99 (`:27-28`) | -2.52 against 10 % -2.64: fails (`:26`) |
| S3 (error correction after the break) | -0.04 at its date (`:149`) | -2.69 at its date, which is on the search boundary (T-12) (`:161`, `:153`) | — | -4.74 (`:149`) |
| speed (t; t against 0.1515) | 0.3037049988 (5.52; +2.76) (`:141-143`) | 0.2296737139 (4.63; +1.57, not significant) (`:144-146`) | 0.2985638302 (5.18; +2.55) (`:138-140`) | 0.1515060431 (3.59) (`:132-134`) |
| lag | 0.0804 held (joint t 1.68) | 0.1368581833 | 0.1544015135 (t 1.97) | 0.1454836544 |
| fragility | K10 FIRES. Across 2021Q3..2023Q4 the speed is 0.2167..0.3343. The lag is held up to 2022Q1 and adopted (0.1252..0.1412) from 2022Q2. S3 fails from 2022Q3. It fires on the dates outside the window too (`:154-165`) | as (1); the date is the last one the search allows | intercept +0.00672 (`:171-175`); the register reads the sample cut as conflicting with R272 (OE1_ADJ:202) | — |
| Tier D R0 eps_s imports / GDP | +3.26098 / -1.54997 (`EV/OE1_T1a_panel.csv:24`, `:17`) | +2.83109 / -1.4284 (`EV/OE1_T1b_panel.csv:24`, `:17`) | +3.40327 / -1.60048 (`EV/OE1_T1c_panel.csv:24`, `:17`) | +2.10106 / -1.16605 (`EV/OE1_T0_panel.csv:24`, `:17`) |
| GDP comparison range -1.42..-0.3 (warning) | leaves it, 0.13 beyond [computed] | leaves it, 0.0084 beyond [computed] | leaves it, 0.18 beyond [computed] | inside |
| K7 kills | 0 (`EV/OE1_K7.txt:35`) | 0 (`:69`) | 0 (`:103`) | — |
| R0 long run | Q200 37 -> 37, Q400 13 -> 13 (`EV/OE1_T1a_lr_diff.txt:1`, `EV/OE1_T2a_lr_diff.txt:1`) | Q200 37 -> 37, Q400 13 -> 13 (`EV/OE1_T1b_lr_diff.txt:1`, `EV/OE1_T2b_lr_diff.txt:1`) | Q200 37 -> 37 (`EV/OE1_T1c_lr_diff.txt:1`); Q400 NOT MEASURED | RDRL1 |
| workspace pilot (W1) | Pilot gate ALL PASS (`EV/OE1_W1_pilot.log:9916`). K8 identity diff 1.11e-16 (`EV/OE1_W1_identity.log:82-83`). Check RC PASS (`EV/OE1_W1_rc.txt:1`). K5 GDP +0.2085 % at Q15 against a bar of 0.5, still +0.1634 % at Q20 (`EV/OE1_K5.txt:18`, `:13`). W1, W2 and W3e true (`EV/OE1_W1_pf_gates.txt:21`, `:34`, `:198`). AU_PQ_NM E(L2) 8.420e-06 against the floor 9.531e-06 (`:187`). HY NOT MEASURED | none: no walls, K8, RC or K5 | none: no walls, K8, RC, K5 or Q400 | RDRL1 walls |

What follows from each choice:
- **(1)** lands in batch OE (§4.2). The pilot must reproduce the W1 values. The comparison-range exit, the K5 shape and the narrower W3e
  headroom are disclosed.
- **(2) cannot be applied with the named tool as it stands** (verifier finding, §6). `apply_OE1c.py` writes an unconditional assert into
  `imports.m`: the least-squares step date must equal the named date (`build/OE1/apply_OE1c.py:91-106`). The least-squares date is 2022Q1
  (`EV/OE1_probe.txt:202`). With `--date 2023Q2`, the pilot aborts at `imports.m` before it estimates anything. Rule B needs that assert
  amended, or a rule-B variant of the script, and then a workspace pilot with walls, K8, RC and K5 before any landing.
- **(3)** needs `apply_OE1b.py`, a workspace pilot with walls, the (b) analogue of K8, RC, K5 and a Q400 read before landing.
- Under every choice, **OE2.M stays NOT ADOPTED**. With OE1's rule-A pair, OE2.M's slopes newly FAIL two eps_s rows that the pair alone
  keeps PASS (`EV/OE2D2B_lr_diff.txt:3`, `:5`; `EV/OE2D2A_lr_report.txt:501`, `:504`), and its pilot (W1_M) never ran (OE2_ADJ:219-223).
- All OE1 numbers are on the record b7e77fdc54fb. The imports block reads no belief state (QUEUE.md:403-404), so the estimates carry over to
  the BV record. The cells do not: batch OE's light battery is the only read on the new record.

### D2 (OE2) Should the landing checker's R96 override K4 leg 2?

OE2.T moves the equilibrium-RER elasticity to its value at the live trade elasticities. Every wall and every real-wage row passes. One row
changes word: R0 eps_ustar_B AU_K goes from CONVERGING +0.000763 to MOVING HDEP -0.000238, inside its 0.01 tolerance
(`EV/OE2D0_lr_report.txt:589`, `EV/OE2D3_lr_report.txt:589`). The probe counts MOVING as a FAIL, and K4 leg 2 was pre-registered to count
MOVING (SPEC:322-325). The landing checker's R96 rule would treat the same row as a disclosure, not a kill: eps_ustar_B is in `R96_ARMS`, AU_K
is in `R96_OBJS`, and the cap is 3 x tol (`auspac/aux/check_lr_neutrality.py:65-77`, `:101-102`).

| | Option A: the rule as written | Option B: R96 applied |
|---|---|---|
| `au_theta_feer` | 0.5894640047284505 stays (CALIBRATED, RV4/D4) | 0.6719462411824334, re-derived on the landing base |
| `au_feer_qm` | 0.186 stays | 0.2794 on b7e77fdc54fb (`EV/OE2_queue.out:32`, `EV/OE2W1.out:2`), re-run by row FQ's rule on the landing base |
| R0 SUMMARY FAIL | 12 (`EV/OE2D0_lr_report.txt:881`) | 13 (`EV/OE2D3_lr_report.txt:881`) |
| the row | CONVERGING +0.000763 (`:589`) | MOVING -0.000238 (`:589`): inside 0.03 [inferred from the cap] and inside R99's LR_REF 0.006793 (`auspac/aux/lr_pin.txt:335`). The arm is labelled "SENSITIVITY, NOT A WALL" (`EV/OE2D3_lr_report.txt:24`) |
| K7, t against 0.5895 | — | +1.98, on the line. The s.e. comes from gamma_xnr alone (`EV/OE2_theta.txt:8`) |
| walls | RDRL1 | MCE forward walls W1, W2 and W3e true (`EV/OE2W1_pf_gates.txt:21`, `:34`, `:198`); AU_PQ_NM E(L2) 8.162e-06 (`:187`). R0 solved on all 18 arms (`EV/OE2W1_lr_report.txt`). HY NOT MEASURED |
| real-wage long run (K4 leg 1) | — | Nine scored rows PASS. AU_RW_L is -0.026360 on eps_ustar_A and -0.034 to -0.035 on the other four supply arms, against a tolerance of 0.05 (`EV/OE2D3_lr_report.txt:63`, `:109`, `:155`, `:201`, `:247`) |
| Q400 not passing | 13 | 13 -> 12 (`EV/OE2Q4D3_lr_diff.txt:1`) |
| other effects | — | AU_KB_NM about 0.026 further below 1 on five supply arms (`EV/OE2D3_lr_report.txt:42`, `:88`, `:134`, `:180`, `:226`). The eps_wdr R0 GDP peak becomes the late lobe, -0.0514 @Q89 (`EV/OE2W1_panel_diff.txt:21`) |

**The rule points to A.** K4 was written knowing that the counter counts MOVING and names this case. R96 belongs to the landing checker and is
named by neither the spec nor DESIGN. Choosing B is a decision to let R96 govern programme kill clauses. Under B, the landing owes HY, K4 and
K4b on the BV record, and an R96 `--repin` OPEN pin of the row.

### D3 (BV3) The hours speed (form K)

The spec sends hours to you when the two samples' 95 % sets do not overlap (BV3_SPEC §4). They do not overlap here. **The rule does not point
either way.**
- **(a) keep 0.30.** FULL sample: optimum 0.400, set 0.250..0.500, LR against zero 32.69, LR(0.30) 1.53, t-equiv +1.24
  (`EV/BV3_P2_bv2_hours.txt:24`). 0.30 is not rejected. No read is needed, and R378 and R379 stand.
- **(b) move toward 0.12.** One dummy per quarter over 2020Q1-2021Q4, which is the spec's adoption statistic: optimum 0.120, set 0.010..0.220,
  LR against zero 7.86, LR(0.30) 12.12, t-equiv -3.48 (`:28`). 0.30 is rejected. No W4K read at 0.12 was ever run, and the cap has no slot
  left (`EV/OB_session_6.log:30`). A read would carry K1 (R378: unemployment must rise after a tightening) and K3 (R379's root pair). For
  context, R378 killed a set near 0.05 (BV3_ADJ:248-249).
- Form S fails on both samples whatever you choose: speed t +1.58 and +1.80 (`EV/BV3_P2_bv2_hours.txt:5`, `:10`).

### D4 (BV, P1) The monotone believed-rate retention filter

Set A misses the reference's monotone filter, and so does the ported core (`EV/BV_companion.txt:72`, `:9`). The options:
- **(a)** land set A as read: spectral radius 0.953169, monotone NO.
- **(b)** revert row U to rho_u_gap 0.8261, which restores monotone (`:75`). This would override an estimate with t0 +39.69
  (`EV/BV_est.txt:77`), and no workspace read of (b) exists.

**The rule points to (a).** R89 and CLAUDE.md ("never impose a stylised fact against a significant estimate") forbid (b), and the spec makes
the filter a report, never a drop (BV_SPEC:340). Set A lands under (a) provisionally.

### D5 (BV, P2) The G-FREE delta shift

Freeing phi_g moves the IS row's unrestricted delta from +0.030096 to +0.072279, a shift of 1.04 se (`EV/BV_est.txt:138`). lambda_q shifts
0.06 se and sigma_q 0.97 se (`:136-137`). The options:
- **(a)** keep delta at 0.0033 with row IS, and disclose that it is conditional on the imposed phi_g 0.0284;
- **(b)** reopen the AU_G_GAP frozen-state verdict, which is a production ruling outside this programme.

**The rule points to (a).** The primary delta is insignificant, t0 +0.74 (`:67`). Row IS is out whole under R502, and a row is adopted whole
(BV_SPEC:336). So nothing lands from the flag under either option. G-FREE's own t for delta is not on disk [not found].

### D6 (BV, P3) Read (i), a1_i free

Free, a1_i is +0.95374 (se 0.0204), t against the imposed 0.93 +1.16. Conditional on it, alpha_i is +0.052011 (t +3.19) and beta_u is
+0.023139 (t +1.79) (`EV/BV_est.txt:141`). **The rule points to keeping 0.93.** The data do not reject it, freeing it is not adoptable here
(BV_SPEC:139-140), and beta_u would fall below 1.96.

### D7 (BV, P4) Read (ii), the believed rule set to the live rule

This was read on the companion only. Under the live rule, w is 0.208089, the spectral radius 0.945000, and K-RKBB passes
(`EV/BV_companion.txt:345-346`). Set A on the ported rule has 0.190560 and 0.953169 (`:128-129`). No workspace read exists, so **the rule
cannot adopt (ii) here**: what lands is the ported believed rule. Taking (ii) would need its own programme read.

### D8 (BV3) PL1b, the power check on K1's reader

**RESOLVED after the memo (main session, 2026-12-04; QUEUE.md R1-9):** PL1b was run on the BV2 base paths, MATLAB-free: planted, `K1 (R0+MCE): FIRES` (`EV/BV3_PL1b_bv2_plant.txt`); the null against itself, `DOES NOT FIRE` (`EV/BV3_PL1b_bv2.txt`). The reader has power, and the W1 adoption stands. The text below is the memo as written.

BV3_SPEC :174 says PL1b (no MATLAB) is "run always", and that the row STOPs if PL1b does not fire. BV3_SPEC :230 and QUEUE.md:113 put D0,
where PL1b is implemented (`build/BV3/tools/bv3_d0.sh:28`), on the record base only. So PL1b never ran on the BV2 base, and no `BV3_D0_*`
file exists. K1 did not fire for W1. Its "does not fire" therefore rests on a reader whose power was not shown (BV3_ADJ:344-350).

**The spec's letter points to running PL1b before LAND.** It needs no MATLAB and no cap slot: `bv3_usign.py --plant` on
`EV/BV3_base_paths.txt`. If it fires, the W1 adoption stands. If it does not fire, the spec's STOP applies to row BV3, and the business
investment speed would not land in batch BV. The alternative is to rule that the record-base-only placement in QUEUE governs, and to disclose
that K1's power was not shown.

## 4 LAND plan

### 4.1 Batch BV (BV1 to BV3), on the record b7e77fdc54fb

**Values that land.** Each is written by the apply scripts, never typed by hand.

| parameter | record -> landed | source |
|---|---|---|
| bc_alpha_i_belief | 0.0294 -> 0.05040890298536618 | `EV/BV_gen_A.out:5-14` |
| bc_beta_u_belief | 0.048 -> 0.02710449302250936 | same |
| bc_lambda_pi_belief | 0.2578 -> 0.2811250312954653 | same |
| bc_lambda_q_us_belief | 0.8954 -> 0.9531690168784704 (also at the twelve 0.8954 root sites) | same; `EV/BV_literals_A.json:7` |
| bc_rho_dw | 0.945 -> 0.8960836153747483 | same |
| bc_rho_nmk | 0.2134 -> 0.23435128190927645 | same |
| bc_rho_pcom | 0.3839 -> 0.4955302097512829 | same |
| bc_rho_qm_belief | 0.6301 -> 0.6218355014764111 | same |
| bc_rho_s_belief | 0.775 -> 0.9007174256118906 | same |
| bc_rho_u_gap | 0.8261 -> 0.9388498005935549 | same |
| au_ecm_pac_binv | 0.07 -> 0.08 (conditional on set A and on D8) | `EV/BV3_candidates_bv2.txt:2` |

**Derived values the BV apply scripts write.** Each must equal the cited value:
- the four PV literals (`EV/BV_literals_A.json:16-19`);
- AU_PV_I's weight on AU_I_GAP, 0.190559647313 (`EV/BV_companion.txt:123`);
- the ROW UIP constant, 0.29478800786205756 (`EV/BV_literals_A.json:9`);
- the FRB closed form on AU_BS_YHAT_US, -164.783431281871 (`EV/BV_companion.txt:126`).

K-RKBB is PASS, so the 0.0442 user-cost literal at `business_inv.m:56` and `rkbb_ship` is **kept**, not re-derived
(`EV/BV_companion.txt:128`).

**What stays imposed or ported** (`EV/BV_A_apply.log:10-52`):
- sigma_q 0.0042 (R502);
- lambda_q 0.6769 and delta 0.0033 (row IS out whole);
- phi_g 0.0284 and rho_g 0.7399 (frozen state);
- a1_i 0.93 and a2_i 0; psi_qm 0;
- rho_pm 0.223 and b_pm_s_belief 54.9 (row PIM out);
- lambda_pibar 0.93, the weights and the steady-state constants;
- seven insignificant coefficients, kept and disclosed as calibrated: psi_qm_wd_belief 0.0467, kappa_pi_belief 5.1182, beta_pc_m_belief
  0.0193, gamma_oil_belief 0.0048, okun_coeff -0.1143, beta_nmk_xed 0.08 and beta_nmk_c 0.12.

The BV3 price, consumption, dwellings, hours and mining speeds all keep their record values.

**Order.** Run from the live root, under `caffeinate -ims`, on AC power with the lid open, with no MATLAB running. Pass an explicit `--root`
to every apply script (QUEUE.md:446).
1. `python3 build/BV/apply/apply_bv_generator.py --root <live> --set A`. Token: `APPLY apply_bv_generator: DONE`.
2. `AUSPAC_SAT_FILE=<live>/archive/aux/aux_consumption.mod python3 auspac/aux/make_belief_core.py`. The five `.inc` files must `cmp` equal to
   `EV/BV_gen_A/`.
3. `python3 build/BV/apply/apply_bv_blocks.py --root <live> --set A`. Token: `APPLY apply_bv_blocks: DONE`.
4. `python3 build/BV/apply/apply_bv_review_rows.py --root <live> --set A`. Token: `APPLY apply_bv_review_rows: DONE`.
5. K-INS: `auspac/belief_partner.m` must be unchanged. Run checkcode on the eight edited `.m` files.
6. Pilot. **It must return joint 0fec66756a3e**, which two pilots of set A already gave byte for byte (`EV/BV_A_ws_joint.sha:1`,
   `EV/BV3_B0_n2.txt:1`). Stop on any other hash: everything BV3 read rests on that base.
7. (Only if D8 leaves W1 standing.) `python3 build/BV3/tools/apply_BV3.py --live evidence/BV3_candidates_bv2.txt W1`. It rehearses on a copy
   under `build/BV3/tmp/` first (`apply_BV3.py:66-82`). Token: `APPLY BV3: DONE` (`:84`). **Do not pass W2 or W3**: both are marked OWED in
   the candidates file, but W2 is NOT ADOPTED and W3 was NOT READ.
8. Pilot again. It re-mints the 38 `h_pac_binv_*`, the GN correction (0.07558847844 in the read, `EV/BV3_W1_n1.txt:3`) and the MC14 derived
   constant (+0.00266712126448, `EV/BV3_P2_bv2_binv.txt:22`).
9. `run_unconditional.sh`, then Check RC. Both are owed by BV3: its reads were STALE and did not recalibrate (QUEUE.md:436-437).
10. `run_light.sh` on an UNUSED tag (check with `git ls-files auspac/ledger`). This includes HY convergence and the HY +100 bp sign legs,
    owed by BV3 W1.
11. The forward walls, read line by line.
12. The 18 R0 long-run arms at Q200 and at Q400, against RDRL1's reports. Landing recalibrates, so these can differ from the reads (I-12).
13. Class diff, scoreboard and null controls.
14. Landing tail:
    - `python3 build/BV/tools/bv_checkb_repin.py --root $PWD --set A --write`, once. Token: `CHECKB REPIN: DONE`. On `STOP`, restore the pin
      as the message says.
    - By hand: `belief_fidelity_verdicts.txt`; `nc_m3c_control.py` and `nc_m4b_control.py`; the `bc_*` provenance rows; the typed literals in
      `auspac/probes/m1_prestage_probe.m` and `rkb_channel_probe.m`; the comments at `financial.m:195` and `financial.mod:428`.
    - Disclosure 30 and KNOWN_LIMITATIONS "The behavioural speeds are the class's", rewritten.
    - The generated tables and Check I counts, the glance page, the guard sweep and the register.
    - No paper prose (the principal's rule of 11-13).

**What the battery should reproduce, from the reads:**
- W1, W2 and W3e true;
- AU_PQ_NM E(L2) near 8.177e-06 (`EV/BV3_W1_pf_gates.txt:187`; floor 9.531e-06);
- Q200 not passing 37 against RDRL1 (BV alone, `EV/BV_A_lr_diff.txt:1`), with BV3 W1 healing one row: LR3 eps_pQ_nm AU_KB_NM
  (`EV/BV3_W1_lr_R0_report.txt:680`);
- Q400 13;
- R0 +100 bp sign legs: RER -0.8539, U +0.1111, GDP -0.3289, C -0.2927, CPI -0.1239 (`EV/BV3_W1_digest.txt:70`).

A departure from these is the battery's verdict to read, not a reason to tune.

**Disclosures batch BV owes:**
1. **R502.** sigma_q stays imposed at +0.0042. The re-estimate is -0.0024103 (se 0.00118, t0 -2.04, t_anchor -5.59, t_NW -2.76;
   `EV/BV_est.txt:66`). Its arms are at `:100-102`, `:139` and `:159`.
2. **Row IS kept whole.** lambda_q stays 0.6769 although the data give 0.090443 (t_anchor -6.47; `EV/BV_est.txt:65`). delta stays 0.0033,
   conditional on the imposed phi_g. The G-FREE shift of 1.04 se is open with you (D5).
3. **Seven insignificant coefficients kept as calibrated.** For three of them the data reject the ported value: okun_coeff t_anchor +3.64,
   beta_nmk_xed -2.29 and beta_nmk_c -2.25 (`EV/BV_est.txt:78`, `:90`, `:91`).
4. **Classical t against Newey-West t.** Three adopted coefficients have t_NW below 1.96: lambda_pi 1.81, beta_u 1.53 and rho_nmk 1.33
   (`EV/BV_est.txt:72`, `:81`, `:89`). Row I has DW 0.84 (`:82`) and row DW 0.44 (`:88`).
5. **The monotone believed-rate filter fails** on set A and on the ported core. It is reported, not dropped (D4).
6. **rho_s_belief 0.9007 departs from the live s_gap persistence** (`au_s_rho`/`au_fr_rho` 0.775). The satellite's "= live rho_s" equality no
   longer holds (QUEUE I-3). Batch OE's OE3 disclosure names it too. The live law's own AR(2) does not reject 0.775 (`EV/OE3_P.txt:76`). These
   are two different objects.
7. **The belief US root 0.9532 against the live 0.8057.** The FRB closed form on AU_BS_YHAT_US moves from -115.088559310983 to
   -164.783431281871 (`EV/BV_companion.txt:52`, `:126`).
8. **Row PIM not adopted.** The model's sd of AU_PI_M is 4.0353 against the data's 2.0804 (`EV/BV_companion.txt:100`).
9. **phi_g and rho_g ported.** G-FREE phi_g is -0.010235 (t0 -0.68; `EV/BV_est.txt:135`).
10. **K-RKBB PASS.** 0.0442 is kept. The reduced forms are 0.04293 and 0.04492, and w is 0.190560 (`EV/BV_companion.txt:128`).
11. **The class table shows no sign or verdict change.** The largest move is R0 eps_i government consumption, -0.0852 -> -0.0765
    (`EV/BV_A_panel_diff.txt:2`). eps_i exports stay OUTSIDE their comparator band -0.95..-0.16 in all three regimes (a warning; line 413 of
    both tables).
12. **W3e SMALL hosts.** AU_PQ_NM E(L2) 8.153e-06 against the floor 9.531e-06; AU_HH_COR 1.316e-06 (`EV/BV_A_pf_gates.txt:177`, `:187`).
13. **The pilot re-estimated four host parameters**: au_s_mom, au_pq_pac_L1, au_pq_pitar and the pq GN correction
    (`EV/BV_A_param_diff.txt:17-20`). au_sp_rho is not among them (pilot 0.3544, `EV/BV_A_pilot_rows.txt:27`).
14. **Check B re-pinned** against the new mint (a provisional decision, QUEUE.md:28).
15. **The workspace class table closes FAIL on P5** (`archive/ clean: 0`, `EV/BV_A_class_table.txt:752`). This is a workspace artefact
    [inferred]. The light battery re-reads it in the live tree.
16. **Long run.** Every not-passing row moved in value (37 at Q200, 13 at Q400), and none changed status. eps_g AU_NFA_GDP went from FAIL
    MOVING HDEP to FAIL HDEP (+0.446352 -> +0.417811, `EV/BV_A_lr_R0_report.txt:472`). Four passing rows changed between PASS and PASS HDEP
    (`:421`, `:501`, `:558`, `:559`).
17. **Business investment at 0.08 (form K).** LR against zero is 4.77, and the set is 0.020..0.150 (`EV/BV3_P2_bv2_binv.txt:65`). The joint
    native stays not significant, +0.051953, s.e. 0.027029, t +1.92 (`EV/BV3_P1P2_bv2.txt:5`), so form S is not adopted.
18. **R250 superseded.** 0.07 is not rejected (LR 0.13, t-equiv +0.36). The adoption rests on R89 and the candidate rule.
19. **Marginal significance.** LR 4.77 is evaluated at 0.002, where the MC14 assert fails. At 0.010, the lowest speed whose pilot builds, LR
    is 3.89 (`EV/BV3_P2_bv2_binv.txt:66`, `:15`).
20. **R499.** The faster speed enlarges the term-premium response. eps_tp business investment: R0 -1.67807 -> -1.79349, MCE -1.44252 ->
    -1.56974 (BV3_ADJ:110-114).
21. **K5 lobe swap.** MCE eps_c government consumption +0.0060 @Q15 -> -0.0058 @Q51 (`EV/BV3_W1_panel_diff.txt:2`).
22. **The AU_KB_NM scale rows FAIL already on the base** and stay FAIL (`EV/BV3_W1_lr_R0_report.txt:42`, `:88`, `:134`, `:180`). One row
    heals (`:680`).
23. **Price: R425 stands.** The native 0.023786 is significant (t 2.72; form K LR against zero 20.31). It is overridden by the W3e wall
    (1.352e-05 against 9.531e-06) and by nine new Q200 FAILs, among them the real wage on eps_pQ_nm and eps_s (`EV/BV3_W2_digest.txt:42-66`).
24. **Consumption "not read (cap)".** Form K gives 0.05, set 0.020..0.070. 0.12 is rejected at LR 26.45 on the dummies fit and not rejected,
    LR 3.73, with a 2008Q4 target step (`EV/BV3_P2_bv2_consumption.txt:63`, `:65`).
25. **Hours sample dependence**: FULL 0.250..0.500 against DUMMIES 0.010..0.220. 0.30 stays pending D3.
26. **Data finding R1-4.** `dbase_updated.mat`'s AU_HH_TARGET differs from the joint's own target equation by up to 2.5 % at 2022Q2, in the
    record too. The blocks estimate on a different target history from the one the model simulates (QUEUE.md:518; every BV3 profile prints
    "max change 2.500e-02 at 2022Q2", e.g. `EV/BV3_P2_bv2_binv.txt:53`).
27. **Every BV3 number is on the BV2 base**, joint 0fec66756a3e, not on the record. K1's reader power (PL1, PL1b) was not shown, unless D8
    runs PL1b.

### 4.2 Batch OE (OE1 to OE3), on the batch-BV record

**Unconditional: OE3 row L (labels and classification), no value change.** These stay exactly: `au_theta_rer_com` 0.214, `au_pcib_theta`
0.185552, `au_pcib_rho` 0.944, `au_fr_rho` 0.775, `au_s_tot` 3 (`EV/OE3_P.txt:4`), `au_em_a` 0 (`EV/OE3_S_N.txt:2`), and `au_sp_rho` 0.3544,
which BV's pilot did not move (`EV/BV_A_pilot_rows.txt:27`). The Tier D patch `build/OE3/patches/oe3_pcdv_switch.py` and the `au_oe3_k`
switch must **not** land.
1. `python3 build/OE3/patches/apply_OE3_labels.py --stage labels --root <live repo>`. It makes three edits:
   - `au_pcib_theta` keeps CALIBRATED (R479) and cites levels 0.4037 (s.e. 0.0389), DOLS 0.4238, t against the anchor +0.68
     (`EV/OE3_P.txt:28`);
   - the `au_fr_rho` comment goes from ESTIMATED to PORTED;
   - one PORTED `au_s_tot` line goes into `auspac/aux/provenance_pin.txt`.
2. `python3 build/OE3/patches/apply_OE3_labels.py --stage pin --root <live repo>`, with a FRESH model object. It changes UNCLASSIFIED 35 ->
   34 in `auspac/aux/provenance_table_pin.txt` only if `make_provenance_table.py --check` reports 34. Never run that tool without `--check`.
3. The comment edits change the joint hash, so they ride batch OE's light battery.

**Unconditional: OE2.** No parameter lands. `apply_OE2.py` is not run with any `--rows`. `au_theta_feer` stays 0.5894640047284505 and
`au_feer_qm` stays 0.186 (`EV/OE2D3.out:4-5`, the old side).

**Unconditional: OE1.** Nothing lands while D1 is unruled. The imports block stays at 0.1515060431 / 0.1454836544, constant -0.5089133768.

**Conditional on D1:**
- **Rule A:**
  - Run `python3 build/OE1/apply_OE1c.py <live root> --date 2022Q1`. Read the date from P1's token (`EV/OE1_probe.txt:202`), never type it.
  - Run the pilot, then `apply_OE1c.py <live root> --post`.
  - The pilot must reproduce, from `imports.m`'s report: au_ecm_pac_m 0.3037049987822274, au_m_pac_L1 0.0804, au_imp_tar_const
    -0.5239472263471677, au_imp_tar_shift 0.104401732823588 (`EV/OE1_W1.out:5`).
  - Re-run `oe1_identity.m` (K8) before recalibration, then `run_unconditional.sh` and Check RC.
  - The battery additionally owes HY, the 18-arm read on the recalibrated model, the examples, Check I counts, `param_shadow_pin.txt` and
    `coverage_map_pin.txt` (the new exogenous AU_M_SHIFT and the new parameter `au_imp_tar_shift`), the Check V provenance tag, and
    `make_provenance_table.py --check`.
- **Rule B:** first amend the date assert in `apply_OE1c.py` (§6, OE1). Then a workspace pilot with walls, K8, RC and K5 is owed before
  landing.
- **(b2):** `build/OE1/apply_OE1b.py <root>`, with the same pilot reads plus Q400.

**Conditional on D2 option B:**
- Run `python3 build/OE2/tools/apply_OE2.py <live root> --rows T --feer-qm __FQ_WEIGHT__` through `oe2_w1.sh`'s FQ step, which re-derives
  theta and the FQ weight on the landing base. It edits only `auspac/model/apply_review_rows.m`. Do not pass `--rows M` or `--rows P`.
- The battery then owes HY, K4 and K4b on the BV record, and the R96 `--repin` OPEN pin of eps_ustar_B AU_K if it is still MOVING.
- If D1 also lands (c), OE1 (c) together with OE2.T is unread (OE1_ADJ:299). Batch OE's battery is then their only joint read.

**Battery (one light battery, unused tag):** pilot; `run_unconditional.sh` and Check RC; `run_light.sh`; the forward walls line by line; the
18 R0 arms at Q200 and Q400; class diff; scoreboard; null control; the tail (example scenarios, disclosures, generated records, glance page,
guard sweep, register). Re-read OE3's disclosure Check DN pointers (eps_tot_perm policy rate and real rate) on the class table landed here.
They were measured on the record.

**The W3e AU_PQ_NM headroom** is shared by every change, and no two changes were read together (I-7). The floor is 9.531e-06.

| state | E(L2) | source |
|---|---|---|
| record RDRL1 | 8.209e-06 | `RD/RDRL1_pf_gates.txt:187` |
| BV set A | 8.153e-06 | `EV/BV_A_pf_gates.txt:187` |
| BV set A + binv 0.08 | 8.177e-06 | `EV/BV3_W1_pf_gates.txt:187` |
| OE1 (c) rule A, on the record | 8.420e-06 | `EV/OE1_W1_pf_gates.txt:187` |
| OE2.T, on the record | 8.162e-06 | `EV/OE2W1_pf_gates.txt:187` |
| price W2 (not adopted), for scale | 1.352e-05, FAIL | `EV/BV3_W2_pf_gates.txt:187` |

**Disclosures batch OE owes:**

*OE1, in every case (even if nothing lands):*
1. The shipped import gap is not stationary on the full sample: ADF -2.52 against 10 % -2.64 (`EV/OE1_probe.txt:26`).
2. The speed is unstable after 2019: S3 -4.74 (`:149`).
3. The host intercept +0.00631 (t 2.94) is reported, not acted on. 0.00196 [computed: +0.00631 less +0.00435] of it is the AU_G_IAD/au_g_m
   seam (`:171`, `:176`).
4. K2 power is 0.333 at the noise scale the probe chose (`:192-193`).
5. Rule B's date sits on the search boundary, and 2023Q3 and 2023Q4 lie in the launch window (`:153`, `:164`).
6. T1b used rule B's pair, not the spec's 2022Q3 pair. Rule B has no W1 read.

*OE1, additionally if (c) lands:*
- the GDP comparison-range exit (-1.54997 against -1.42) and its mechanism, the import price elasticity -0.79 meeting a faster EC speed;
- the K5 shape (+0.1634 % of GDP still at Q20, `EV/OE1_K5.txt:13`);
- the narrower AU_PQ_NM headroom (8.420e-06).

*OE2* (OE2_ADJ:251-283, with the verifier's correction to item 2):
1. OE2.T NOT ADOPTED on `EV/OE2D3_lr_report.txt:881` (12 -> 13), from `:589`. The derived live theta is 0.6719462412, t +1.98 against
   0.5895, with the s.e. from gamma_xnr alone. Live minus the RVT4 formula is -0.002819 (`EV/OE2_theta.txt:3`). The R96 reading is D2.
2. The candidate's real-wage long run: all nine scored rows pass. AU_RW_L is -0.026360 on eps_ustar_A and about -0.034 to -0.035 on the four
   other supply arms, against 0.05. eps_hours_bar real_wage is REPORT in both runs (+0.992550 -> +0.971437, `:154`). The slope is about -0.23
   per unit of theta against the predicted -0.37.
3. AU_KB_NM about 0.026 further below 1 on five supply arms. The world-demand GDP cell is outside its comparator 0.105..0.21 in R0 (late lobe
   -0.0514 @Q89) and MCE (+0.0446872 @Q4), as before (a warning). RER on eps_wdr -0.641 / -0.624.
4. The unpredicted sign changes (`EV/OE2W1_panel_diff.txt:3`, `:4`, `:6`, `:8`, `:20`). At Q400, eps_ustar_B AU_NFA_GDP goes -0.069860 ->
   -0.038888 (`EV/OE2Q4D3_lr_diff.txt:2`).
5. OE2.R composition text. Shares 0.4108 / 0.5422 / 0.0471. eps_s at Q4: AU_X -0.9619, AU_X_NR -2.6166. FR-BDF's held shape at Q8: -1.5121 /
   -3.9831. Held-shock miss 0.00017 pp (`EV/OE2_P2_comp.txt:4`, `:8-9`, `:85`, `:90-91`).
6. The reads that changed nothing, recorded so they are not re-chased:
   - E2: 0.7221, t against 1 -1.69;
   - E3: 0.6179, t +1.51, residual -3.89 against -3.91, not rejecting;
   - T2: b 0.5791, t against 0.56 +0.38, not cointegrated in form (p);
   - the energy slope is positive in every import form;
   - the shipped import gap: ADF -2.12, ADF(1) -2.52.

*OE3* (fill `build/OE3/OE3_DISCLOSURE_DRAFT.txt`, copy it to `evidence/`, and append one line to `auspac/scenario/DISCLOSURES.txt`):
- **(a)** The inflation leg's share of the R0 policy-rate trough is 57 % (`EV/OE3_R.txt:10`). D-A, both halves: without the slower part the
  R0 rate still eases to -0.0652 @Q16 and then rises to +0.2143 @Q157, and MCE never eases (peak +0.3596 @Q80) (`EV/OE3_R_A.txt:3`, `:8`,
  `:13`; `EV/OE3_A_vsN_panel_diff.txt:25`).
- **(b)** Rewrite this item. The measured terms-of-trade loadings sit **below** the RBA comparator 0.63-0.98 (a warning): the model's 0.40 is
  0.587 on the terms of trade, and the direct DOLS gives 0.551 (s.e. 0.068) (`EV/OE3_P.txt:36`, `:39`). From 2000Q1 the Engle-Granger t
  -3.37 does not reach -3.376 (`:30`). With both regressors, the terms of trade carries more of the fit (t +3.39 against +2.02, `:40`).
- **(c)** `au_s_tot`: sd 0.0000 on history. The non-binding proxy has t against -3 of +2.27 and sets nothing (R272) (`EV/OE3_P.txt:79-80`).
- **(d)** IO was re-read and killed:
  - K1 -0.034030 and K2 0.030560 (`EV/OE3_IO_vsN_lr_diff.txt:628`, `:631`);
  - 31 rows newly not passing, the same 31 under D-C;
  - the record's closure (row SD, R493) stands;
  - the MCE eps_tp real-rate peak moves against the prediction (+0.1061 @Q15 -> -0.2252 @Q55, `EV/OE3_IO_vsN_panel_diff.txt:59`). Its
    spread-path re-read is NOT MEASURED;
  - the MCE eps_tot_perm unemployment gap flips at its peak (+0.0714 @Q6 -> -0.0891 @Q30, `:53-54`). This is the panel face of K1.
- **P3 and P2 record sentences.** P3: the live gap law's AR(2) does not reject (0.775, 0.3544), F p 0.923, with larger root 0.8088 at t
  +0.44 (`EV/OE3_P.txt:75-76`). P2: the split and the speed stay CALIBRATED because P2 is VOID (coverage 0.42, `:69-70`).
- **I-3.** rho_s_belief 0.9007 against the live `au_fr_rho` 0.775. OE3's PORTED label stays correct.

*Register for batch OE:* the verdicts; the prediction misses, recorded and not tuned (P1(c), P2, P3, D-A, and the MCE eps_tp real-rate
peak); and **R1-7's finding** (QUEUE.md:521). The record's all-terms-off reference pass is the all-on no-shock path only approximately. On
the record joint, 25 of the 33 reference-pass gates, each switched off alone, move the no-shock AU_I_SYS by 1e-6 to 4.9e-3 %/q (largest
au_ibr_on 4.9e-3, au_cty_on 4.8e-3, au_hy_on 4.0e-3, au_gm_on 3.7e-3). The record's `X_AU_SPREF` fill leaves a no-shock AU_SPR of 4.291e-03
%/q (`EV/OE3_S_N.txt:3`). This is harmless at `au_em_a` 0, where nothing integrates it (every arm 0.0e+00, `EV/OE3_S_N.txt` ARM lines). Any
future landing with `au_em_a` > 0 must fill `X_AU_SPREF` exactly, by a pass with only the EM gates off. It changes no verdict here: K1's
excess is more than ten times the measured reference dependence of 1.6e-03 (`EV/OE3_S_IO.txt:139`) (OE3_ADJ:292-320).

## 5 What was not read, and what that loses

The six-slot workspace-pilot cap was fixed before any result (QUEUE.md:309-322) and was spent as BV_A, OE1_W1, OE2W1, BV3_B0, BV3_W1 and
BV3_W2 (`EV/OB_session_6.log:30`).

| not read | why | what is lost |
|---|---|---|
| BV3-W3, consumption 0.12 -> 0.05 | owed, but dropped by the cap (`EV/OB_session_6.log:31`) | No consumption native can be adopted in this programme, though the data reject 0.12 on the dummies fit (LR 26.45). Its walls, the R378-type level integration (K6 AU_HH_COR) and the lobe swap (K5) are unmeasured. A seventh slot would be a new decision outside the pre-registered cap |
| BV3-W4K, hours at 0.12 | not owed: the sets do not overlap, so the host is FOR THE PRINCIPAL (`EV/OB_session_6.log:33`) | D3 option (b) has no walls, no K1 and no K3 read |
| BV3-W5, joint speeds | not owed: one host survives alone (`EV/OB_session_6.log:29`) | nothing. W1 is the joint read |
| BV3-W2 with the lag held at 0.5944 | the pilot re-fits the lag (R1-8, QUEUE.md:522) | Nothing for the verdict. W2 measured the model a landing would build |
| BV set B | not owed: set A passed (QUEUE.md:123) | nothing |
| BV Read (ii) in a workspace | companion-only by spec | D7 cannot be adopted here |
| BV MCE patch hygiene (record panel with 0 edited lines) | the record panel came from cache (`EV/BV_A_lit.out:2`) | one control is NOT MEASURED |
| BV scoreboard D0 | NOT MEASURED in the workspace (`EV/BV_A_scoreboard.txt:156`) | the D3 count gap against RDRL1 (20 standing / 0 regained against 21 / 5) is not attributed between instrument and model (BV_ADJ:447-450) |
| BV3 PL1 / PL1b | D0 runs on the record base only (QUEUE.md:113) | K1's power on the BV2 base was not shown (D8) |
| HY convergence and HY sign legs | left to the landing battery by the specs | Unmeasured for BV3 W1, OE1 (every form), OE2.T and OE3 IO. Batch BV's battery reads it for BV3 W1. OE1 (c) and OE2.T get it only if D1 or D2 lands them |
| OE1 rule B and (b2) walls, K8, RC, K5; the (b2) Q400 | the cap was spent | D1 options 2 and 3 cannot land without a further pilot |
| OE1's 18-arm and Q400 reads on the recalibrated W1 model | left to the landing (OE1 RUNLIST) | only the Tier D reads before recalibration exist |
| OE2 W1_M (OE2.M in a pilot) and W1NP / G3 (attribution repeat) | W1_M was printed for the principal only (`EV/OE2_queue.out:48`); W1NP was not run (`EV/OB_session_6.log:1`, `W1NP=no`) | Whether the pilot's re-fitted constants would heal D2B's two eps_s rows (0.0012 and 0.0006 outside 0.01) is unknown |
| OE3-W (H6), IO's forward walls | skipped by the session's K3 flag (`EV/OB_session_5.log:20`); not owed once K1 and K2 fail (spec :231) [inferred] | nothing for the verdict |
| OE3 MCE eps_tp spread-path re-read | OE3-S is R0 only (spec :271) | the MCE real-rate miss under IO is unexplained (a comparator only) |
| Joint reads: BV + IO, OE1 (c) + OE2.T, every OE change on the BV record | each change was read alone on its own base | Batch OE's light battery is the only read of OE changes on the BV record. Two changes that pass alone are not shown to pass together, which matters most for the W3e headroom (§4.2) |

## 6 Verifier findings still unresolved

Every adjudication was revised once after a first verifier STOP, and the revision sections record those fixes. The re-verification then
STOPped each adjudication again on the findings below. These have not been fixed in the adjudication files, which this memo may not edit. I
checked the starred items against the evidence with read-only greps [stated]. **None changes a verdict.** This memo already uses the
corrected statements.

**BV (BV_ADJ):**
1. **The leg count (:142).** The adjudication says "194 legs each ... agrees with `BV_A_diff3.txt:1`". Both tables carry 208 leg rows. That is
   624 cells / 3, which matches `EV/BV_A_diff3.txt:1` ("624 cells compared")*. The parser skipped the 14 `@Q160 BOUNDARY` rows. The verifier
   re-ran the comparison over all rows: no verdict or sign changes, and the per-arm maxima hold.
2. **A cited line (:108).** The W1 A-vs-B deviation 1.179e-12 is at `EV/BV_A_pf_gates.txt:19`*, not `:17`.
3. **A cited line (:400).** "OE3's IO must be re-read on the BV record" is at `specs/OE3_SPEC.md:277`*, not `:274`. It is moot, because IO is
   NOT ADOPTED.
4. **A band (:258).** The null-patch prediction's band is "0.005 (the known Tier D null inexactness)" (`specs/BV_SPEC.md:291`)*, not "byte
   identity". Byte identity is the §6 revision-1 control (`:315-317`). The measured `cmp` identity satisfies both, so the PASS stands.

**BV3 (BV3_ADJ:208):**
5. **The R1-4 premise.** The adjudication says R1-4 "cannot favour a verdict: it was fixed on a C-R STOP, before any profile was read". The
   first E1 run, before R1-4, printed the DUMMIES profiles of business investment, hours, dwellings and mining before it stopped on
   consumption (`EV/superseded/20261204_134731_S3_E1/bv3_p2_bv2.log:3-10`). The correct statement: R1-4 was fixed on a C-R STOP before the
   consumption profile it changes was produced, and the four profiles printed before the fix are unchanged after it
   (`EV/BV3_P2_bv2_binv.txt:65`, `EV/BV3_P2_bv2_hours.txt:28`, `EV/BV3_P2_bv2_dwelling.txt:66`, `EV/BV3_P2_bv2_mining.txt:63`). No verdict
   rests on the consumption profile.

**OE1 (OE1_ADJ:276-277):**
6. **The rule-B LAND path cannot run as written.** `apply_OE1c.py` writes into `imports.m` an unconditional assert that the least-squares step
   date equals the named date (`build/OE1/apply_OE1c.py:91-106`)*. The least-squares date is 2022Q1 (`EV/OE1_probe.txt:202`), so with
   `--date 2023Q2` the pilot aborts. Rule B needs that assert amended, or a rule-B variant of the script, before its pilot. This is carried
   into D1 and §4.2. It is the one unresolved finding with practical weight, and it matters only if you choose rule B.

**OE2 (OE2_ADJ):**
7. **The AU_RW_L range (:258).** "about -0.034 to -0.035" covers four of the five rows. On eps_ustar_A, AU_RW_L is -0.026360
   (`EV/OE2D3_lr_report.txt:201`)*. Corrected in §4.2.
8. **Option B's walls (:313).** The PF gate file covers the forward model only. The walls are true in MCE, and R0 solved on all 18 arms
   (`EV/OE2W1_lr_report.txt`). It is not "W1, W2, W3e true in R0 and MCE". Corrected in D2.
9. **A missing citation (:97).** OE2.P's K2 t of 11.57 is at `EV/OE2_P1_estimates.txt:229` (`T2_b_t0 = 11.5743795108`)*, not at the P13
   lines cited.

**OE3 (OE3_ADJ:190):**
10. **A count.** The adjudication says "the five banded lines above". The list names six SIGN lines (`:51`, `:112`, `:72`, `:8`, `:80`, `:56`
    of `EV/OE3_IO_vsN_panel_diff.txt`), and 6 + 3 + 16 = 25 matches `grep -c SIGN` = 25*. K3 PASS stands.

Open points the adjudications record as undetermined, not verifier failures. None bears on a verdict:
- BV: the D3 count gap against RDRL1 (BV_ADJ:447-450); whether the mining minted vector loads a belief state (:452-453).
- BV3: K3 roots for hours at 0.12 [not found] (BV3_ADJ:352).
- OE3: why IO's and C's corrected no-shock nominal-income paths differ from N's (OE3_ADJ:407-408); R475's referent for "1.0" (:419-420).
