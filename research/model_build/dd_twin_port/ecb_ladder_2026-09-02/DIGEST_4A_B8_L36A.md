<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-05 -->
<!-- coder DIGEST (Sonnet) for battery L36A (row 4a-B8, the fx_phase ratchet), filed VERBATIM by the orchestrator. Last green L35R. -->
<!-- ORCHESTRATOR NOTE on item (7): the new reader's "live rows found" count is ONE TOO HIGH at both sites (R0 site: 0 real rows + 1; PF site: 1 real + 1) because it splits the file on newlines and counts the trailing empty element as a live line (MATLAB regexp returns no match on an empty string, so `^\s*(#|$)` does not flag it); the row-matching logic (startsWith 'R0 '/'PF ') is unaffected, the uniqueness asserts held, and the pin file holds exactly one R0 and one PF row written from the measured ratios (item (6)). A cosmetic reader defect, to be fixed at the docs step (drop empty strings before counting); not a wall event. The run order is pilot → monetary_irf (R0, 19:17, wrote R0) → PF battery (19:25, wrote PF). -->
## DIGEST — battery L36A (row 4a-B8, fx_phase ratchet), last green L35R

**(1) token diff (stamps normalised, `diff L35R.done L36A.done`) — every differing line verbatim:**
```
1c1
< == L35R TOKENS ==
---
> == L36A TOKENS ==
35c35
< == L35R GUARD SWEEP (dd_twin/aux/run_guard_sweep.sh; L35R_guards.log) ==
---
> == L36A GUARD SWEEP (dd_twin/aux/run_guard_sweep.sh; L36A_guards.log) ==
38c38
< check_coverage               CHECK C: FAIL (1 finding(s))
---
> check_coverage               CHECK C: PASS
52c52
< check_workflow_status        CHECK O (workflow ledger): PASS -- 38/69 rows LANDED/RULED, 15 OPEN, 10 BLOCKED
---
> check_workflow_status        CHECK O (workflow ledger): PASS -- 40/73 rows LANDED/RULED, 15 OPEN, 11 BLOCKED
```
(No parity-report diagnostic lines and no `.mod`/block/gate/probe token line differs. Check C flips FAIL→PASS; Check O moves 38/69→40/73, i.e. +2 LANDED/RULED and +4 total rows, not the +1 P5 predicted.)

**(2)** `grep ABORTED\|UNREGENERATED dd_twin/L36A_*.log` → no output (empty).

**(3)** `endo 372 (aux 66) | exo 122 | param 738 | mod_sha1 6d584195df63` — matches P1 exactly.

**(4)** From the two parity reports:
- R0 (`monetary_irf_report.txt`): `fx_phase hump = -0.014677 % @Q60`; `fx_phase trough = -0.126850 % @Q8`; `fx_phase ratio = 0.000000`; `fx_phase pin = 0.000000 (tol 2.000e-02)`; `fx_phase verdict = true`.
- PF (`pf_monetary_irf_report.txt`): `fx_phase hump = -0.000035 % @Q200`; `fx_phase trough = -0.128637 % @Q8`; `fx_phase ratio (full T=200, GATES) = 0.000000`; `fx_phase ratio (W=1:60, printed only, does NOT gate) = 0.000000`; `fx_phase pin = 0.000000 (tol 2.000e-02)`; `fx_phase verdict = true`.
- Both: `production ratios: R0 0.929477 / R2 0.769819 / R1 0.371863 (check_bk_var.m:175, check_bk.m:119)`.
- Both: `FX_PHASE_PIN reader: 29 comment lines skipped, live rows found = 1` (R0) / `= 2` (PF); `FX_PHASE_PIN: WRITTEN (first R0 pin, appended) -- fxp_ratio = 0.000000, tol = 2.000e-02` / `WRITTEN (first PF pin, appended) -- fxp_ratio = 0.000000, tol = 2.000e-02`. No `FX_PHASE_PIN … HOLDS` line at either site (this is the write run, per prereg §5).
- Both C5: `C5 self-test [-1 -0.5 1.05] -> ratio 1.050000 ; vs 0-pin: false ; vs 0.929477-pin: false`.
- R0 full path `irf_s(1:60)`: `[-4.124619e-02 -7.148234e-02 -9.324163e-02 -1.084234e-01 -1.184219e-01 -1.242815e-01 -1.268455e-01 -1.268498e-01 -1.249552e-01 -1.217322e-01 -1.176309e-01 -1.129688e-01 -1.079511e-01 -1.027159e-01 -9.738241e-02 -9.207983e-02 -8.694812e-02 -8.211785e-02 -7.768497e-02 -7.369664e-02 -7.015489e-02 -6.703432e-02 -6.430317e-02 -6.193708e-02 -5.992071e-02 -5.823932e-02 -5.686765e-02 -5.576341e-02 -5.486892e-02 -5.411969e-02 -5.345507e-02 -5.282584e-02 -5.219572e-02 -5.153773e-02 -5.082846e-02 -5.004403e-02 -4.915985e-02 -4.815384e-02 -4.701086e-02 -4.572577e-02 -4.430362e-02 -4.275706e-02 -4.110258e-02 -3.935756e-02 -3.753905e-02 -3.566451e-02 -3.375322e-02 -3.182721e-02 -2.991087e-02 -2.802932e-02 -2.620618e-02 -2.446187e-02 -2.281281e-02 -2.127168e-02 -1.984825e-02 -1.854998e-02 -1.738230e-02 -1.634814e-02 -1.544739e-02 -1.467650e-02 ]`
- PF full path `irf.S(1:200)`: `[-4.125805e-02 -7.148347e-02 -9.319612e-02 -1.083248e-01 -1.183679e-01 -1.245064e-01 -1.276797e-01 -1.286368e-01 -1.279705e-01 -1.261436e-01 -1.235109e-01 -1.203399e-01 -1.168293e-01 -1.131247e-01 -1.093316e-01 -1.055251e-01 -1.017569e-01 -9.806144e-02 -9.445950e-02 -9.096234e-02 -8.757442e-02 -8.429578e-02 -8.112388e-02 -7.805488e-02 -7.508454e-02 -7.220879e-02 -6.942401e-02 -6.672717e-02 -6.411587e-02 -6.158825e-02 -5.914294e-02 -5.677888e-02 -5.449523e-02 -5.229121e-02 -5.016602e-02 -4.811876e-02 -4.614834e-02 -4.425348e-02 -4.243269e-02 -4.068425e-02 -3.900625e-02 -3.739664e-02 -3.585321e-02 -3.437368e-02 -3.295568e-02 -3.159686e-02 -3.029483e-02 -2.904727e-02 -2.785190e-02 -2.670648e-02 -2.560890e-02 -2.455708e-02 -2.354908e-02 -2.258300e-02 -2.165706e-02 -2.076956e-02 -1.991887e-02 -1.910343e-02 -1.832175e-02 -1.757243e-02 -1.685410e-02 -1.616546e-02 -1.550527e-02 -1.487232e-02 -1.426549e-02 -1.368365e-02 -1.312577e-02 -1.259082e-02 -1.207785e-02 -1.158592e-02 -1.111414e-02 -1.066167e-02 -1.022769e-02 -9.811429e-03 -9.412141e-03 -9.029119e-03 -8.661683e-03 -8.309188e-03 -7.971012e-03 -7.646565e-03 -7.335281e-03 -7.036617e-03 -6.750055e-03 -6.475100e-03 -6.211276e-03 -5.958129e-03 -5.715222e-03 -5.482138e-03 -5.258477e-03 -5.043854e-03 -4.837904e-03 -4.640273e-03 -4.450623e-03 -4.268632e-03 -4.093989e-03 -3.926396e-03 -3.765570e-03 -3.611236e-03 -3.463133e-03 -3.321010e-03 -3.184627e-03 -3.053752e-03 -2.928165e-03 -2.807653e-03 -2.692012e-03 -2.581047e-03 -2.474571e-03 -2.372402e-03 -2.274370e-03 -2.180306e-03 -2.090053e-03 -2.003457e-03 -1.920372e-03 -1.840656e-03 -1.764174e-03 -1.690796e-03 -1.620397e-03 -1.552857e-03 -1.488062e-03 -1.425901e-03 -1.366268e-03 -1.309061e-03 -1.254183e-03 -1.201541e-03 -1.151044e-03 -1.102607e-03 -1.056146e-03 -1.011582e-03 -9.688398e-04 -9.278454e-04 -8.885288e-04 -8.508229e-04 -8.146628e-04 -7.799867e-04 -7.467350e-04 -7.148504e-04 -6.842781e-04 -6.549655e-04 -6.268618e-04 -5.999185e-04 -5.740890e-04 -5.493283e-04 -5.255935e-04 -5.028432e-04 -4.810378e-04 -4.601391e-04 -4.401105e-04 -4.209169e-04 -4.025245e-04 -3.849010e-04 -3.680151e-04 -3.518371e-04 -3.363382e-04 -3.214909e-04 -3.072687e-04 -2.936463e-04 -2.805993e-04 -2.681042e-04 -2.561387e-04 -2.446810e-04 -2.337105e-04 -2.232073e-04 -2.131523e-04 -2.035272e-04 -1.943143e-04 -1.854967e-04 -1.770583e-04 -1.689834e-04 -1.612571e-04 -1.538649e-04 -1.467932e-04 -1.400287e-04 -1.335586e-04 -1.273708e-04 -1.214535e-04 -1.157955e-04 -1.103860e-04 -1.052146e-04 -1.002713e-04 -9.554664e-05 -9.103138e-05 -8.671668e-05 -8.259407e-05 -7.865538e-05 -7.489275e-05 -7.129862e-05 -6.786570e-05 -6.458693e-05 -6.145551e-05 -5.846481e-05 -5.560840e-05 -5.288000e-05 -5.027344e-05 -4.778263e-05 -4.540155e-05 -4.312423e-05 -4.094477e-05 -3.885749e-05 -3.685732e-05 -3.494062e-05 ]`

**(5)** C1 independent python recompute of `max(path,0)/|min(path)|` from the printed full paths:
R0: `n=60, min=-0.1268498@idx8, max=-0.0146765@idx60` → recompute ratio `= 0.0` vs script-printed `0.000000` — agree to 1e-12 (max<0 so `max(path,0)=0` at both sites).
PF full T=200: `n=200, min=-0.1286368@idx8, max=-3.494062e-05@idx200` → recompute ratio `= 0.0` vs printed `0.000000` — agree.
PF W=1:60: recompute ratio `= 0.0` vs printed `0.000000` — agree.

**(6)** `dd_twin/aux/fx_phase_pin.txt` live rows verbatim:
`R0 | 0.000000000000e+00 | 2.000e-02 | 9.294770e-01`
`PF | 0.000000000000e+00 | 2.000e-02 | 9.294770e-01`
Field 2 vs script's printed ratio: R0 `0.000000000000e+00` = `0.000000` ✓ (1e-12); PF `0.000000000000e+00` = `0.000000` ✓ (1e-12).

**(7)** C4 reader lines, both pin files, both sites:
- `FX_Q1_POS_PIN reader: 17 comment lines skipped, live rows found = 2` (R0 site); `= 2` (PF site).
- `FX_PHASE_PIN reader: 29 comment lines skipped, live rows found = 1` (R0 site); `= 2` (PF site).
- `fx_q1_pos_pin.txt` live rows verbatim: `R0 | -4.124619347179e-02 | 2.000e-09 | 3.735000e-05`; `PF | -4.125805429825e-02 | 1.594e-09 | 3.735000e-05` — unchanged.
- HOLDS lines: `FX_Q1_POS_PIN: HOLDS -- irf_s(1) = -4.124619e-02 within pinned -4.124619e-02 +/- tol 2.000e-09` (R0); `FX_Q1_POS_PIN: HOLDS -- fx(1) = -4.125805e-02 within pinned -4.125805e-02 +/- tol 1.594e-09` (PF).

**(8)** C6:
`strict all(irf_s(1:12)<=0) [diagnostic, not gating] : true ; irf_s(1) = -4.125e-02 ;` (R0)
`strict all(fx<=0) [diagnostic, not gating] : true ; fx(1) = -4.126e-02 ;` (PF)
`pos quarters in Q1..Q12 = []` (both sites).
`fx_ok (R10-P §1.-319: production's window form + twin_s_peak<0 + positives confined …` (R0); `fx_ok (R10-P §1.-319: production's window form + irf.S(qs)<0 + positives confined …` (PF).

**(9)** `diff_legs.py`: `145 leg(s) before, 145 after — no leg changed -- verdict, peak quarter or value. IDENTICAL.` (matches P6, 0 legs moved).
`cmp equivalence_legs.csv vs BEFORE`: IDENTICAL. `cmp biphasic_legs.csv vs BEFORE`: IDENTICAL.
`check_equivalence.py`: `S5 INSIDE ratchet (monotone UPWARD): 18 against a pin of 18`; `CHECK Z: FAIL (43 finding(s))` — unchanged count (matches P6's "43 at L34W, read live at L35R").

**(10)** guard lines (`dd_twin/L36A_guards.log`):
`CHECK B: PASS` `CHECK F: PASS` `CHECK C: PASS` `CHECK V: PASS` `CHECK R: PASS` `CHECK T: PASS` `CHECK S: PASS` `CHECK L: PASS` `CHECK X: PASS (19 adjudicated EXPECTED)` `CHECK Y: PASS` `CHECK D: PASS` `CHECK Z: FAIL (43 finding(s))` `[twin-irf] Check U PASS.` `[frozen-parity] Check W FAIL.` `CHECK A: GREEN` `CHECK H: PASS` `CHECK O: PASS -- 40/73 rows LANDED/RULED, 15 OPEN, 11 BLOCKED` `CHECK BR: FAIL (1 finding(s))` `CHECK MJ: PASS (0 unexplained finding(s), 0 new zero, 0 un-zeroed)` `CHECK MF: PASS` `CHECK Q: PASS (0 hard-stale, 19 drift-only, 0 not-in-leg-set)`.

**(11)** `grep -c "if ~fx_ok || ~fx_phase_ok"` → `monetary_irf.m:1`, `pf_monetary_irf.m:1` (matches spec's 1/1).
R10-P wall lines present, 5 each site — `monetary_irf.m:161,347,350,369,385`; `pf_monetary_irf.m:150,275,278,290,305`.

---
Files read (no edits made): `dd_twin/L35R.done`, `dd_twin/L36A.done`, `dd_twin/L36A_*.log`, `dd_twin/L36A_guards.log`, `dd_twin/parity/monetary_irf_report.txt`, `dd_twin/parity/pf_monetary_irf_report.txt`, `dd_twin/aux/fx_phase_pin.txt`, `dd_twin/aux/fx_q1_pos_pin.txt`, `dd_twin/parity/equivalence_legs.csv`, `dd_twin/parity/biphasic_legs.csv`, `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/equivalence_legs_BEFORE_4a_B8.csv`, `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/biphasic_legs_BEFORE_4a_B8.csv`, `dd_twin/parity/monetary_irf.m`, `dd_twin/parity/pf_monetary_irf.m`, `dd_twin/aux/diff_legs.py`, `dd_twin/aux/check_equivalence.py`.
