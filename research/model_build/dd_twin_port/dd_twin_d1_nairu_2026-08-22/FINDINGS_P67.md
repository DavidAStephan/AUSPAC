# FINDINGS — §1.-109 (PASSES 6 and 7): it is CONDITIONING, not normalisation; it is NOT D3; and it is localised in the WAGE–PRICE block at the TERMINAL BOUNDARY

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: a43c62c0 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register **§1.-109**. Rules `DECISION_RULE_P6.md` and `DECISION_RULE_P7.md`, both pre-registered,
neither edited after its run. Probe `dd_twin/probes/pf_fixedpoint_probe.m`. Production untouched;
`res_carry` default `'none'`; nothing shipped.

## Both of my hypotheses were refuted, and the second one within the same run

| | `none` (control) | `hosts`/12 | `hosts_real`/12 |
|---|---|---|---|
| fixed-point `relres` | **6.621e-16** | **6.945e-11** | **2.204e-10** |
| `absres` | 1.164e-10 | 8.923e-10 | 2.123e-09 |
| worst-relative equation | `AU_HH_TARGET` @Q400 | **`AU_W_O` @Q400** | **`eq#113{AU_W}` @Q399** |
| scale `S` there | 8.049 | 4.224 | **0.1178** |
| \|R\| there | 5.329e-15 | 2.934e-10 | 2.596e-11 |
| equation-periods above the 1e-10 wall | 0 | 0 | **39** |
| **WALL T7** | +0.06330 | **−0.00507** | **−0.00611** |

**PASS 6 — P-R4 refuted, and not narrowly.** I predicted a **normalisation artefact**: that
`pf_resid_twin`'s per-equation scale collapses where the convention pushes gaps toward zero. At the
worst point the scale falls **1.91×** while the residual itself rises **5.5 × 10⁴×**. It is real
conditioning. Clause 2.

**PASS 7 — P-S1 refuted.** From PASS 6's own table I inferred **D3, the disclosed nominal-level unit
root**: the worst rows were `AU_W_O` @Q397–400 and `AU_PQ_O` @Q400 — the wage–price loop, which has
no nominal anchor — and `res_AU_W`/`res_AU_PQ` are in the carried set, so carrying them forever
injects a permanent drift into a system that cannot pin the nominal level. Dropping that pair
(`hosts_real`) gives **2.204e-10 — worse than the full carry**, with **39** equation-periods over
the wall instead of 0. **The D3 inference is refuted.** Clause 3.

## What the data does say — `[stated]` from the top-5 tables, and it is what PASS 8 must test

Two things survive both refutations:

1. **The degradation is localised at the TERMINAL BOUNDARY.** Under `hosts` the five worst
   equation-periods are **Q400, 399, 398, 397** and Q400; under `hosts_real` they are **Q399, 398,
   397, 396, 395** — a monotone ramp into the truncation point of a 400-quarter horizon. Under the
   **control** they are scattered (Q400, 248, 330, 67, 299) at 1e-16. A carried residual is a
   **permanent** forcing, and a terminal condition that holds led variables flat beyond T+1 cannot
   be consistent with one.
2. **It is the WAGE–PRICE block in every variant** — `AU_W_O`/`AU_PQ_O` under `hosts`, the wage
   host's PE auxiliary under `hosts_real`. Excluding the nominal *residuals* moved the offender
   inside the same block rather than out of it, which is why "drop the nominal pair" was the wrong
   surgery even though the block was the right diagnosis.

⚠ And `hosts_real`'s offender is instructive about *why* P-S1 failed: |R| there is **11× smaller**
than under `hosts` (2.6e-11 vs 2.9e-10) but its scale is **36× smaller** (0.118 vs 4.22), because a
PE auxiliary is a naturally small object. The ratio worsens on a **smaller** residual. So the two
variants fail for different reasons and neither is the clean experiment.

## What is now settled about the convention

* **The level result is robust to the carry variant**: T7 reads −0.00507 under `hosts` and −0.00611
  under `hosts_real`, against +0.06330 shipped. The "+6 % boom" being a baseline convention does not
  depend on which host set is carried.
* **The cost is real conditioning**, not a measurement artefact — my preferred explanation is dead.
* **It is not the nominal unit root**, at least not in the form "stop carrying the nominal
  residuals" — my second explanation is dead too.
* **It is localised**, in one block and at one end of the horizon, which is a far more tractable
  object than "the convention breaks PF".

## ⛔ PASS 8 — the test the data points at, pre-registered before it is run

**Split the residual field by horizon**: report the worst relative residual over the **interior**
(Q1…T−20) separately from the **terminal band** (T−19…T), under all three conventions. If the
interior sits at the control's 1e-15/1e-16 while only the terminal band breaches, the fixed point's
`relres` is a **truncation** statistic and the question becomes the terminal condition's consistency
with a permanent forcing — not the solve's accuracy. ⚠ That would **not** dismiss it: LEG C reads
the **first 100 quarters** and still degraded 8× (§1.-108), so terminal error propagates backward
through the forward-looking block, and how far it reaches is exactly what the split would measure.

Candidate remedies, none to be built before that measurement: a longer horizon with the same report
window; a terminal condition that admits a constant forcing; or carrying the residuals with a decay
short enough to die before T (⚠ §1.-107 measured decay costs the level fast — 0.99 → +0.043 — so
that one is probably already refuted).

## The method note

Two hypotheses, both mine, both stated in advance, both refuted by their own pre-registered
predictions inside two runs. Neither refutation cost anything except the run, because both were
written as **falsifiable numbers with thresholds** rather than as readings of a table. The
alternative — inferring "it's the nominal unit root" from PASS 6's worst-equation column and
writing it up — was available and would have been wrong.
