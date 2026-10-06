# NEXT SESSION — dd-twin step (ii) proper: the common trend, after the §1.-83 attribution

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: a1f9f31c (WORKING TREE DIRTY — §1.-81/§1.-82/§1.-83 all uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-21 -->

**Read first, in order:** register §1.-82 and §1.-83; `dd_twin/README.md` (the two new §1.-82/§1.-83
bullets and every measured trap above them); the memos and pre-registered rules under
`research/model_build/dd_twin_port/dd_twin_commodity_drift_2026-08-21/` — `FINDINGS.md` then `FINDINGS_step_ii.md`.
Memory: `project_dd_twin_commodity_drift_2026_08_21`, `project_dd_twin_pf_horizon_2026_08_21`.

⚠ The tree is DIRTY across three uncommitted sessions. Leave it dirty; the human commits.

## Where things stand

* §1.-82: the commodity drift is gone; trend-OFF the twin is STATIONARY (differentials
  ≤0.0012 %/q, solves Q520); `tot_parking` ALL WALLS PASS for the first time. T6's pass does
  NOT pay the NAIRU debt.
* §1.-83 (delegated): `opts.eff_regime` defaults to `'terminal'` (0.144188 %/q, derived).
  `opts.trend` remains default-FALSE — do not flip while the trend-ON nominal side spirals.
* The step (ii) attribution is MEASURED (`probes/trade_drift_probe.m`): the pathological
  trade-pair drift is a NOMINAL SPIRAL — Y_GAP(+0.118/q) → U_GAP → wage Phillips →
  accelerating inflation (4.2→4.6 %/q late-window) → Taylor → I10Y → S_GAP (−19.8 %/q, chain
  ratio 1.002). Import-block suspects (constant / rel-price / GN term) are ACQUITTED; exports
  are their own economics. **Two thirds of the potential/actual wedge is the WDR window**
  (d(Y_GAP) +0.118 → +0.040 at the second-half drift); the last third is structural.

## THE PRINCIPAL DECISION THIS SESSION NEEDS FIRST

⚠ **The WDR window** (`AU_WDR_L` extrapolation). No break structure → no derivable terminal
segment → naked calibration, NOT covered by the standing delegation. Options measured in
`trade_drift_probe_report.txt` STAGE 3: full-window 1.092 %/q (shipped) vs second-half
0.758 %/q. The window is the single largest lever on trend-ON usability found so far. If the
principal rules a window, wire it the way `eff_regime` was wired (derived in
`twin_baseline`, option preserved, cost disclosed) and re-run the probe battery.

## THEN the structural residual, in dependency order

1. **The remaining +0.040 %/q Y_GAP drift**: targets do not inherit a common trend. The
   derivable common rate now exists: `g_y* = g_EFF(terminal) + g_LSUP ≈ 0.524 %/q`. The job
   is per-block (consumption's permanent income, fiscal's GDP key are self-referential and
   follow; the ELS-keyed targets already grow at potential; the wedge enters through income
   from the world-demand side). One block at a time, measured, pre-registered.
2. **The I/K closure** (ITEM 3 item 3; production's `au_pac.mod:2364` form) — its `g` exists
   now. ⚠ Do not replace the twin's EXACT PIM identities with production's log-linearised
   form without measuring what that changes (§1.-77's half-port lesson).
3. **Re-derive `T_valid` on the finer partition** and re-read every long-run wall, staged,
   before/after published (ITEM 3 item 3 of §1.-82's numbering).
4. **Only then re-run `pf_phase2_probe`** (LEG C) — the PF ladder's drift problem is exactly
   what steps 1–2 address.

## Standing traps (beyond the README's list)

* The Phillips wage leg reads a NON-mean-reverting slack gap on trend-ON projections — the
  §1.-76 NAIRU debt is what converts a real wedge into the nominal spiral. Any step that
  makes Y_GAP mean-zero on the projection defuses it; do not "fix" the wage leg itself.
* A GDP-tracking index share is BENIGN — attribute drifts on the EXCESS-over-GDP, not the
  total (part a's B signature was a rule defect; do not copy it).
* Windows: derive from the history `twin_baseline` itself uses (`init`'s per-series slice is
  NOT the same window — two mismatches caught by the probe's control, §1.-83).
* Probe battery + tokens to re-verify before reading baselines: `PILOT GATE: ALL PASS`,
  `PARITY 2: ALL WALLS PASS` (green since §1.-82 — the run_pilot header documents why),
  `TRADE DRIFT PROBE: MEASURED`, `EFF REGIME PROBE: MEASURED`, `BGP PROBE: MEASURED`.

## Hard rules — unchanged

Production untouched; R6 holds. NEVER commit/push/branch/stash. One change at a time,
measured, decision rule pre-registered in `research/<topic>_<date>/` before the run. Every
new wall needs a visible-failing negative control. Register entry per session, memory
updated, claims marked `[stated]`/`[inferred]`/`[assumed-absent]`.
