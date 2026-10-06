# DECISION RULE — step (ii) proper: the WDR window ruling, wired (written BEFORE the run)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: a1f9f31c (WORKING TREE DIRTY — §1.-81/§1.-82/§1.-83 uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-21 -->

Session prompt: `research/sessions_archive/NEXT_SESSION_dd_twin_step_ii_common_trend.md`. Principal
instruction this session: **"read and implement"** on a prompt whose first section is
the WDR-window ruling — read as the same delegation §1.-83 ran under ("implement what
you recommend and keep working on implementation"). The ruling below is therefore
**delegated-implemented, disclosed as such**, and is one line to flip
(`twin_baseline.m`, the `wdrwin` default) if the principal rules the other way.

## The ruling (delegated): `opts.wdr_window` defaults to `'half2'`

`twin_baseline` extrapolates `AU_WDR_L` at the mean drift of the **trailing half of its
own per-series history** (derived inside the function from the same history the
inversion uses — never typed, never read from production). `'full'` is kept for
sensitivity only.

**Why the trailing half.** The full-window drift 1.092 %/q averages across a world-trade
regime change the halves measure at ~2× (ratio 0.694, `trade_drift_probe` STAGE 3):
the pre-GFC half carries China's WTO accession and the trade-intensity boom, the
trailing half the post-GFC slowdown. Extrapolating the full-sample average forever
asserts the boom half recurs; the trailing half is the regime the projection launches
from. **Cost disclosed:** unlike `AU_EFF_L` there is NO declared break structure, so no
terminal segment is derivable and this window is a **naked calibration** — the halves
split point is a choice, not a derivation. Also disclosed: trend-ON GDP growth falls to
~0.564 %/q, further below production's g_y = 0.75 (a comparator, never a wall).

**Leverage (the evidence for ruling at all, STAGE 3 measured 2026-08-21):** at the
second-half drift, d(AU_Y_GAP) +0.118 → +0.040 (−66%) and d(AU_S_GAP) −19.8 → −7.2
(−64%) — the single largest lever on trend-ON usability found so far, and the nominal
spiral (accelerating inflation → Taylor → I10Y → S_GAP) is two-thirds this window.

## Predictions, written before the run

* **P1 (inertness — the control that can visibly fail):** with `opts.trend` false,
  `innov0` under `'full'` vs `'half2'` must differ by EXACTLY 0. Consequence: every
  gate and parity token is unchanged — `PILOT GATE: ALL PASS`,
  `PARITY 2 ... ALL WALLS PASS`, cutover `ALL WALLS PASS`, parity 1/3 miss-attributed
  as before (46/56).
* **P2 (the derived rate):** the in-function half-window drift lands near the probe's
  0.758 %/q but NOT bit-identical — the probe formed it as full × an init-window ratio
  with a DISCLOSED 2.775e-04/q window impurity; `twin_baseline` derives it directly
  from its own per-series window, which removes the impurity. Band: |g − 0.758| ≤ 0.05 %/q.
* **P3 (the effect, shipped defaults):** re-run `trade_drift_probe` on the new shipped
  defaults; late-window d(AU_Y_GAP) in (0.0, +0.08) %/q and |d(AU_S_GAP)| < 12 %/q
  (STAGE 3's +0.040 / −7.19 with headroom for the window-impurity difference). If
  d(AU_Y_GAP) lands OUTSIDE that band the STAGE 3 sensitivity was not a faithful
  preview of the wired option — attribute before proceeding; step 1 may not start.
* **P4 (sensitivity preserved):** the probe's STAGE 3 becomes shipped-vs-`'full'`
  through the option itself (no in-probe path surgery, so no window impurity at all),
  and the `'full'` column must reproduce the old shipped numbers (d(Y_GAP) ≈ +0.118,
  d(S_GAP) ≈ −19.8, factor-1.2 band — same model, same history, only the derivation
  route changed).

## What FAILURE means

P1 failing = the wiring touched the trend-OFF path — revert, nothing else may run.
P2/P4 failing = a window mismatch of exactly the class the probe's control caught twice
(§1.-83, seventh instance) — attribute the mismatch, do not re-derive the band.
P3 failing = the ruling does not deliver the usability it was ruled for — record, and
hand BACK to the principal rather than trying a third window (rule: one ruling per
delegation; window-shopping is what pre-registration exists to prevent).

## Explicitly NOT in scope for this change

One change at a time: nothing else in `twin_baseline` moves; no block equation moves;
`opts.trend` stays default-FALSE (§1.-83 recommendation stands until step (ii)'s
structural residual is closed). The structural +0.040 (targets inheriting a common
trend), the I/K closure, `T_valid` re-partition and the PF probes are SEPARATE staged
changes with their own rules, in the prompt's dependency order.
