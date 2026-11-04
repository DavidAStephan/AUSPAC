<!-- model-sha1: 668810a0e826f43a5692582a437a73ab352459af | flags:  | written: 2026-11-04 -->
# W3e diagnosis and ruling R407 (register §1.-1129)

The principal, 2026-11-04: "Ok, do that", on the recommendation to (1) find what drives the consumption host's W3e failure before changing anything,
and (2) re-take R394's tightening of the wall's control. The 0.99288 bar (R109) is not touched. The model is unchanged: record 668810a0e826.

## R407: the control restored
`tools/apply_R407.py` sets the W3E-R witness and planted-control bar from 1e-2 to 3e-3 in `auspac/gates/pf_gates_auspac.m`. This is R394's change (§1.-1098), which lapsed with BC2.U (R396).
- **Live gate re-run** (`auspac/probes/run_pf_gates_only.m`, stamp 2026-11-04 18:26:41). The planted terminal wedge reads 9.64e-03 against 3e-3 and FIRES. The witness reads 1.91e-03 (bar 3e-3) and is INVARIANT. The token is `WALLS MISS — MEASURED, ATTRIBUTED`, no longer VOID.
- **W3e stays false.** It is pinned OPEN, and the scoreboard reads only the `WALL W3e` line.
- **The report is otherwise identical.** Four non-stamp lines differ from FWVL1's: the two bar texts and the token (`evidence/check_W_drift_before_refreeze.txt`). No number moved.
- **The witness margin is thin:** consumption's witness clears 3e-3 by 1.6×.

## The diagnosis (MCE, the gate's own solves)
`tools/make_w3e_dump.py` copies the live gate (report to `evidence/`) and dumps every variable's permanent-minus-control deviation for the T* = 320 pair and the witness T* + 60 = 380 pair. The shock is +10 % on the commodity trend. Controls:
- The copy reproduces the gate's AU_HH_COR line exactly (rho1 0.99978, rho2 0.99394, E(M) 5.303e-06).
- The target's legs sum to its deviation to 2.6e-15.
- The wealth gap's five inputs sum to it to 1.5e-15.

**1. Inside the wall's windows (Q96–Q205) the failure is cancellation, not a slow root** (`evidence/legs.txt`, `evidence/cancel_check.txt`). Every leg of AU_HH_TARGET decays inside the bar:

| leg | growth gap at Q96 | rho1 | rho2 |
|---|---|---|---|
| income PV | +1.66e-05 | 0.974 | 0.964 |
| potential income | −1.88e-05 | 0.987 | 0.985 |
| wealth × 0.1 | +1.47e-06 | 0.988 | 0.984 |
| i-gap | | 0.979 | 0.978 |
| tax | | 0.979 | 0.980 |

The wealth gap's own inputs decay at 0.971–0.980. The two largest legs have opposite signs, so their difference grows as the faster one dies: from −2.7e-06 at Q96 to a peak at Q137.

A synthetic pair with the measured Q96 values and rates reproduces the gate's numbers: 0.99987 / 0.99376 FAIL, peak Q140, against measured 0.99978 / 0.99394, peak Q137. Either leg alone passes (0.98706), and so does the same pair with the same sign (0.982 / 0.984).

**2. Past the windows there is a real slow mode: household property income** (`evidence/late_check.txt`, `evidence/income_trace.txt`).
- **What Q320 cannot show.** That solve's late values are terminal-sensitive: the target differs from the Q380 witness by 11–62 % from Q280 on. The income PV, a forward sum at 0.95, is the most sensitive.
- **What the witness shows.** Real disposable income's growth gap changes sign at Q233 and is still growing at Q340 (rates 1.023 and 1.006). The target decays at 0.9920 over Q196–246, 0.9934 over Q246–296 and 0.9940 over Q296–340, against the 0.99288 bar.
- **Where it comes from.** Split by component (control 3.4e-05 against a peak of 5.5e-03), it is property income:
  - its growth term at income share 0.109 is −1.06e-06 at Q296 against a total of −1.07e-06;
  - wages, transfers and tax have died out by then;
  - AU_PROP_H_REAL_GAP falls from +2.52 % (Q96) to +2.34 % (Q340), with growth decaying at 0.9963–0.9968 per quarter, a half-life of about 200 q.
- **It is not the terminal.** The two solves agree on property income to within 1 % through Q316.
- **What it is not.** The NFA ratio and the exchange rate decay at about 0.98, and real non-mining capital and potential at about 0.985.

**3. The trail, as far as it was run** (`evidence/vn_nm_trace.txt`). Property income is the distributed profit share times distributed nominal value added:
- **The profit share** falls in log deviation from 1.056 % (Q96) to 0.938 % (Q320).
- **The value-added base:** non-mining nominal value added falls at about 4e-06 a quarter with no visible decay over Q146–Q316, the same in both solves.
- **Non-mining nominal value added** is row IOC2's residual: nominal expenditure GDP × (1 − discrepancy share) less mining, non-market, dwelling and farm value added and net taxes.
- **What the log deviations show:** nominal GDP's deviation falls slowly after Q196 (+2.000 % → +1.948 % by Q316) while mining value added's holds (+12.80 %).
- **Not established.** An exact $bn split of the residual did not close (its control missed by 47 of 67 $bn), so which term drives the drift is not shown. Why nominal GDP drifts was not run.

**Reading [inferred].** W3e's verdict is right that the consumption target has a mode slower than the bar, but the windows score the wrong thing. They see a cancellation hump that every leg passes, while the slow mode, property income through IOC2's non-mining residual, shows only after Q205.

That the failure began at row CT (the target reading actual income, property income included) fits this. It was not re-run on the pre-CT record.

## Not done
- The cause of nominal GDP's late drift. The next step is the nominal expenditure components on the witness dump, Python only, no MATLAB.
- Any change to the model, to the 0.99288 bar or to the wall's windows.
- **A battery is owed under R97.** The identity key moved with the gate file; the next battery measures it.

Raw dumps (`evidence/w3e_*.csv`, about 11 MB) are not tracked; `tools/run_w3e_dump.m` regenerates them (run `tools/make_w3e_dump.py` first; one MATLAB, about 15 min).
