# DECISION RULE H — step 3a (fourth pass): OPTION B-f, the projection's RESIDUAL CONVENTION

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 7ea7f757 (WORKING TREE DIRTY) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register §1.-105. Successor to `DECISION_RULE_G.md`. Probe `dd_twin/probes/baseline_residual_probe.m`.
**Report-only.** `twin_baseline` gains `opts.res_carry` / `opts.res_decay`, **default `'none'`,
which leaves the shipped baseline bit-identical**; only this probe passes anything else.

## What rule G measured, and the option it forced into view

Rule G's ledger read each block's error-correction gap **at the launch quarter** and they are not
small: **mining +0.7108** (its target sits at 2.04× actual mining investment), imports −0.2439,
`ib_nm` −0.2293, government −0.1949, dwelling +0.1336, exports +0.1242, consumption +0.0370.
Shifting all seven target constants by minus those gaps took mean `Y_GAP` from **+0.06330 to
+0.01235** — **about four fifths of the "+6 % boom" is LAUNCH DISEQUILIBRIUM**, not model dynamics.

`twin_baseline` zeroes every residual from Q1. That does not hold the economy where the data left
it: it **teleports each target to its fitted value** and the projection is then the model walking
to its own internal fixed point. The walk *is* the boom.

**That is a baseline-construction choice, and it overrides no estimate** — which is exactly what
separates it from `FINDINGS_D`'s B-a. It is named here **option B-f** and it is the first candidate
in this whole chain that does not require moving a number the twin ported, imposed or estimated.

## The distinction the probe must settle, and it is not cosmetic

Each O-target series on the database is the **fitted value of its own target regression**, so
`calibrateresiduals` should return `res_*_O ≈ 0` and carrying it should buy nothing. The launch
disequilibrium is absorbed in **history** by the **host** residual — a target above actual shows up
as a persistently negative `res_AU_*` in the PAC host. So the prediction is that `'targets'` is
inert and `'hosts'` is the mode that works. **That is measured, not assumed**, and the terminal
residual magnitudes are printed so a reader can see why.

## The legs

| leg | `res_carry` | `res_decay` |
|---|---|---|
| **H0** | `'none'` (SHIPPED control) | — |
| **H1** | `'targets'` | 1.00 |
| **H2** | `'hosts'` | 1.00 |
| **H3** | `'all'` | 1.00 |
| **H4** | `'hosts'` | 0.99 |
| **H5** | `'hosts'` | 0.95 |
| **H6** | `'all'` | 0.99 |

Statistic is WALL T7's throughout (`mean AU_Y_GAP`, Q41..200, trend-ON, wall 0.01), with `U_GAP`,
`I_GAP`, `PI_GAP` beside it.

## Predictions — stated before the run, not edited after

* **P-H0** (control) H0 reproduces +0.06330 ± 1e-5. Otherwise VOID.
* **P-H1** H1 (`'targets'`) moves mean `Y_GAP` by **less than 0.5 lp** — the O-target residuals are
  ≈ 0 and carrying them buys nothing.
* **P-H2** H2 (`'hosts'`) closes **more than 4 lp**.
* **P-H3** at least one leg **passes T7** (`|mean| < 0.01`).
* **P-H4** the decay legs are **monotone**: `|H5| > |H4| > |H2|` — less carry, less closure.

## The rule

1. **P-H3 holds** → **option B-f is LIVE** and is the recommendation for step 3b: change the
   projection's residual convention, then run the **full battery** (parity 1 and 2, the pilot gate,
   PF phase 2, Check T, Check V) because the level is not the only thing a baseline convention
   touches. *Which* mode and decay ship is a **design ruling** and is put to the principal with the
   table, not chosen inside this pass.
2. **P-H3 fails but P-H2 holds** → B-f is the dominant carrier and is still the recommendation; the
   residue is measured and disclosed rather than closed.
3. **P-H2 fails** → the launch-disequilibrium reading is refuted by its own mechanism. Report it,
   and option C (disclose) is drafted with rules E/F/G/H all behind it.
4. **P-H0 fails** → VOID.

A leg that does not solve is reported NON-SOLVING and is read as neither a pass nor a failure.

## The cost, disclosed before the measurement

A carried residual **hard-codes a fitted mis-specification into every forward exercise**. It is
inert for anything that differences two simulations (parity 1, the shock IRFs — the residual
cancels) and decisive only for the LEVEL, which is the one thing WALL T7 reads. ⚠ **A change in T7
under this option is not a change in the model**, and that must be said wherever the number is
quoted. It is also the reason a decay leg is in the table at all: `res_decay < 1` reads the launch
disequilibrium as something the economy closes rather than something it keeps forever, and the
choice between them is an economic judgement, not a fit statistic.

## Hard rules carried in

Production untouched. Nothing committed. `opts.res_carry` defaults to `'none'` so no shipped path
changes. Judged by the report token. `check_twin_claims.py` / `check_provenance.py` after the prose.
