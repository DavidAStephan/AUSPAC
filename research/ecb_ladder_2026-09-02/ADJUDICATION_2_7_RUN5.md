<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 5ae77150+ | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-04 -->
# ADJUDICATION — ladder row 2.7 (T19 probe), run 5 (within-clone, floored shares; run 6 = the same measurement with C10 re-specified) — analyst (Opus); orchestrator-checked
<!-- reports: t19_prod_loop_probe_report_RUN5_C10.txt (309 ln), t19_identity_test_report_RUN3.txt (95 ln); code dd_twin/probes/t19_prod_loop_probe.m; twin state L31R = row 2.4c's model, measured against the RESTORED model -->

**A2's premise RETRACTED:** the "compile-to-compile floor" was a tolerance-reset artefact (`dynare()` resets `options_` to 1e-5/1e-5/50); with `twin_baseline.m:70-72`'s triple re-asserted on both sides, I-A = 0.000e+00 (bit-identical), I-B 3.882e-13, I-C (dynatol.f 1e-9 vs 5e-10) 7.306e-06 rel / 2.011e-05 abs on `AU_E_L`@Q200. The parity instrument is reproducible. A2's within-clone measurement design stands on its own merits; every graded number below is from ONE compile (C9 NULL-CUT = 0.000e+00 over all names, 200 q).

## §5 OUTCOME (A1.4-amended predictions)
| # | predicted | measured | verdict |
|---|---|---|---|
| P1 | arm A `100·dPROD_TR(Q20) ∈ [0.001, 0.015] %`; arms B/C sign < 0 | A +0.001739 %; B −1.8597e-03; C −1.7134e-03 | HIT |
| P2 | on `AU_RW_L`, `\|dev(Q200)\|/peak ≤ 0.20` | A 0.0011, B 0.0175, C 0.0014 (nominal `logW−PROD_TR` dev disclosed beside it: not neutral under a permanent shock, as expected) | HIT |
| P3 | arm A CPI loop SHARE 0.3–5 % | NOT JUDGEABLE as a share: arm A's `cpi_inflation_qtr_pp` base peak 0.001596 pp is 6.3× BELOW `NEGL = 1e-2`; in UNITS: gap 0.000091 pp (cpi_yy 0.000301 pp) | NOT JUDGEABLE (units reported; arm A never decides) |
| P4 | arm B CPI share ≥ arm A's and ∈ [1 %, 15 %] | arm B 0.3042 % (cpi_qtr) / 0.2969 % (cpi_yy), both CERT-NEGL legs | MISS — 3.3× below the band's floor, scored honestly |
| P5 | quantity legs < 0.5 %, both arms | B: gdp 0.108 / cons 0.266 / dwell 0.044 / imports 0.210; C: gdp 0.050 / cons 0.081 / dwell 0.042 / imports 0.050 | HIT on the deciding arms; arm A cons 0.76 % / gdp 0.45 % disclosed (denominators 4× the floor, a small-denominator artefact; arm A never decides) |
| P6 | `dq = 0` everywhere | 0 on every leg of A/B/C NARROW and B/C WIDE (arm A WIDE dq = 11 on two BELOW-FLOOR govt legs — non-deciding) | HIT |
| P7 (demoted) | WIDE ≥ NARROW | 0 violations | HIT as a reported prediction |

## CONTROLS (run 5, SS4 verbatim): C0 true | C2b true | C3/N1 true | C5 true | C6a' true | C6b true | C7' true | C8a true | C8b true | C9 true | C10 FALSE | fixed points true.
- C9 = 0.000e+00: the two measurement code paths on the clone (0,0) are bit-identical — every measurement row is deterministic within one compile; run 6 can change only C10's flag.
- C6a': zeroing `au_pq_ulc_sr` moves the arm-A CPI peak 0.063598 pp = 3984 % of itself against an E5 floor of 4.663e-11 at the read quarter — the instrument is NOT blind to CPI.
- C6b: analytic `s_K·(KH/K)·1 % = 0.126635 %` vs measured 0.126257 % (ratio 0.9970) — the cut is calibrated against closed form.
- C5: N5 (the cut bites) 3.06e-05 / 1.10e-03 / 1.34e-04 > 1e-9; N6 (`AU_HD_GAP` alive) 1.77e-04 / 9.89e-03 / 2.50e-04 > 1e-8 — §0 fact 2's contamination excluded by measurement.
- C1/C4/C2 DISCLOSED: q1-4 1.800e-14, all-200q 9.163e-13 on `AU_E_L`; C2 worst legs reproduce the csv to 1.16e-12 (B) / 2.64e-13 (C).
- **C10 failed on its own retracted premise, not on the model:** its "monotone after burn-in" and "exceeds 1e-3·NEGL before Q100" expectations were written when the floor was believed O(1e-1); measured noise max < 3.877e-06 on every leg (min 1.417e-07) — false by construction. Re-specified (curve finite; QSTAR ≥ 8 where the noise ever matters; mono/fires printed only) for run 6.

## The `QSTAR = 0` legs
`QSTAR = max(bad−1, 0)`, `bad = first q with noise ≥ 1 % of |base(q)|`: QSTAR = 0 means the leg's Q1 LEVEL is near zero (IB peaks @Q13/Q10; govt legs @Q200/Q51; arm-B policy pair @Q4), so the windowed `GAP_PEAK` is the Q1 gap alone — **those legs' shares are UNREAD, not 0.** Disclosed full-horizon upper bounds (`GAP_FULL/BASE_PEAK`): IB arm B 0.11 %, arm C 0.05 %; govt legs ≤ 0.03 %; policy pair arm B 0.071 %. Every unread leg's upper bound is below 1 %.

## A1.6 DECISION — RULE 1: DISCLOSED-CLOSE
Max floor-passing NARROW share on the certified arms **0.3042 %** (`cpi_inflation_qtr_pp`/eps_pop_bar B, a CERT-NEGL leg); **0.2701 %** on a battery-scored leg (cpi_qtr/eps_i; next cpi_yy/C 0.2462, consumption/B 0.2662, imports/B 0.2096). verdict-moves 0; dq 0 on every floor-passing leg. WIDE (arm B gdp 7.72 %, cons 10.39 %, imports 12.17 %) is the disclosed upper bound on the WHOLE housing→potential substitution (seven other `AU_YSTAR_L` readers) — 30–50× T19's own loop; by A1.6(4) it decides nothing.

**Mechanism.** The housing stock is 38 % of capital (`KH0/K0 = 0.379919`), the CES capital elasticity at the base is 0.33332, so +1 % of `KH` buys +0.1266 % of `PROD_TR` — and `KH` moves glacially (`au_delta_h 0.00718`, `I_H/K_H ≈ 0.0147/q`), so even the permanent arm B accumulates only ~1.9e-03 of `dPROD_TR` by Q20; what arrives is long-run NEUTRAL (`au_w_prod_tr = 1`, `au_pq_ulc = 1` on `log W − PROD_TR`), leaving only the transition wedge between `au_ecm_pac_pq 0.2577` and `au_ecm_pac_w 0.055` — three tenths of one percent of a CPI leg's peak.

## Pins: NONE. Model: nothing proposed (L3/L4/L5 covered by `supply.mod:499-501` and §1.-200(5)). T19's A1.2 line: OPEN → MEASURED (size ≤ 0.31 %).

## VERDICT: LANDED — DISCLOSED-CLOSE, conditional on run 6's C10 PASS with every measurement row unchanged (C9 guarantees it); otherwise INVALID and no share is quoted.
