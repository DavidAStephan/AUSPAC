# ROW RW1 — the real-wage level anchor joins the launch rebase (the principal's ruling (1), register §1.-557)
<!-- written 2026-09-24 BEFORE the build. Model: the CPI1b build (a1b94456aad2), battery L126A pending. -->

**Written for:** the session that builds it and the principal reading the result.

## Why (measured)
**The launch disequilibrium.** `AU_RW_L = log W − log P_Q_NM − AU_PROD_LAB − au_wage_tar_const` sits +4.6 % (12-quarter mean) and +6.0 %
(last quarter) above its full-sample zero at launch. The wage equation closes it (`−au_ecm_pac_w·AU_RW_L(−1)`) within a year, through a
PRICE burst: no-shock inflation runs at 5.4 / 6.2 / 5.6 % annualised in Q1/Q2/Q4 against a 2.5 % target. Business investment then
falls 8.6 % against potential by Q8 (the user cost's capital-gains leg, `[inferred]`), the output gap dips to −1.4 %, and the no-shock
u-gap rises +1.45 pp.

**The data check the ruling asked for** (ABS COE per employed person, the twin's `AU_PROD_LAB`, each series de-meaned over 1993–2025):

| real product wage, deflated by | launch-window mean | last quarter | 2019Q4 | sd |
|---|---|---|---|---|
| domestic-final-demand deflator (the ruled stand-in for `P_Q_NM`) | **+5.42 %** | +6.83 % | +4.80 % | 5.37 |
| GDP deflator | **−1.58 %** | +0.32 % | +0.99 % | 4.32 |

The DFD-deflated real wage has DRIFTED up since before 2019. The terms of trade raised producer prices relative to absorption prices, so
most of the "+6 % gap" is the stand-in deflator's drift. It is not an excess of labour cost that the projection should correct in a year.
⇒ The ruling's permanent launch rebase is the right form.

## The change
- **`wages.mod`:** `AU_RW_L = log(AU_W) − log(AU_PQ_NM) − AU_PROD_LAB − au_wage_tar_const − AU_RW_REB`. `AU_RW_REB` is a new exogenous,
  **0 on history**, so history, the estimation and every residual are byte-identical.
- **`twin_baseline.m` (rebase mode):** `AU_RW_REB` = the launch-window (the rebase window, 12 q) mean of the history `AU_RW_L`, held on the
  projection. Every reader sees the re-based gap with no string changes: the wage ECM, the employment target's CES leg, and MCE's
  referenced leg (its reference path is built on the same baseline). It is R74(a)'s doctrine, now covering the wage level anchor too.
- The calibration (YUP, NADD, MUP) re-closes.

## Predictions — WHAT to measure (pre-registered bars, from the ruling)
- **P1:** pilot ALL PASS; history unchanged.
- **P2:** no-shock, R0 — year-one inflation within ±0.5 pp of the 2.5 % target in every quarter Q1–Q4.
- **P3:** no-shock business-investment dip against potential under 2 % (record −8.6 % @Q8).
- **P4:** no-shock u-gap peak (Q1–Q40) under 0.3 pp (record +1.46 @Q5).
- **P5:** the calibration closes; the mini holds its walls.
- **Measured and reported, not a bar:** the no-shock output-gap path.

## Kill clauses
Pilot FAIL; any of P2–P4 missed; a mini FAIL/MOVING row other than a pinned one; a D0 new failure or D3 lost sign on the landing battery;
a guard failing for a reason not named here.

## ⛔ RW1 as specified: KILLED on its own P2–P4 (Tier 0, R0, re-calibrated, 2026-09-24)
With `AU_RW_REB` in place, `AU_RW_L` starts at −0.18 % (was +6.0 %), but the burst gets WORSE.

| quarter | inflation (annualised) | business investment vs potential |
|---|---|---|
| Q2 | 6.44 % | |
| Q4 | 6.14 % | |
| Q8 | | −9.8 % |

The u-gap swings +0.67 → −0.47 pp, and the real wage falls to −3 % as prices surge.

**Cause (measured on the model path):** the PRICE host's target sits +6.3 % above `log AU_PQ_NM` at launch (`AU_PQ_NM_CYC` −5.9, the markup
gap, the mirror of the real-wage gap). On history a host residual offsets it (−1.6 %/q). The projection zeroes that residual, so the ECM
term alone adds +1.6 %/q of inflation at Q0: the burst is the price-level anchor's launch distance, and the wage side is not the source.

## ROW RW1b — the wage AND the price level anchors join the launch rebase (pre-registered before measuring; same bars P2–P4)
- **Keep:** `AU_RW_REB` (the wage side).
- **Add, in `twin_baseline.m`:** `res_AU_PQ_O += D_p`, with D_p = the launch-window mean of `log AU_PQ_NM − AU_PQ_TARGET` (history −0.0716).
  So the price target starts where prices are, which is R74(a)'s doctrine for the price-level anchor.
  - It is applied OUTSIDE the demand rebase loop, because that loop adds YUP, a real-demand scalar that must not shift a price target.
- **Bars P2–P4 unchanged.**

## ⛔ RW1b: KILLED on its own bars (Tier 0, R0, 2026-09-24) — REVERTED; the diagnosis is the result
Built as specified, plus the price target's LAUNCH STATE shifted by the same distance (the `nmshift` pattern), because the host reads
`AU_PQ_TARGET(−1)` at Q1.

| bar | record | RW1b | verdict |
|---|---|---|---|
| P2: year-one inflation (annualised, Q1–Q4) within 2.5 ± 0.5 % | 5.44 / 6.44 / 6.54 / 6.14 | 3.10 / 2.42 / 2.02 / 1.84 | missed at Q1 by 0.10 and at Q4 by 0.16 |
| P3: business-investment launch dip (Q1–Q12) under 2 % | −8.6 % | −1.4 % | holds |
| P4: no-shock u-gap peak under 0.3 pp | +1.46 | +1.30 @Q8 | missed |

**What was learned:**
- **(i) The price-level anchor's launch distance causes the inflation burst and the investment dip** (measured: the price host launched
  6.3 % below its target, and the history residual that offset it is zeroed at launch).
- **(ii) With that gone, the u-gap hump has a DIFFERENT cause.** Wage inflation keeps its launch momentum while prices do not, so the
  rebased real wage rises +2.5 % over Q2–Q8, and the CES employment leg cuts labour demand while the output gap sits near −0.3 %.
- **(iii) P2's Q1 bar was mis-set.** The launch data itself has 3.75 % annualised inflation, so a bar the control cannot pass measures
  nothing (the feedback memory's lesson). P2 should have been set on Q4–Q8.

**For the principal:** a launch-consistent baseline needs the PRICE-level rebase (RW1b's core) AND a treatment of the wage-price launch
momentum (the wage host's own dynamics at launch). That is a baseline-construction design (R74(a)'s doctrine extended to the wage-price
block), not a one-anchor fix. The patch is in `evidence/rw1b_reverted_T0/`.

## ⚖ ROW RW1c — the principal's option (a), 2026-09-24 ("Ok, do option A"): PRE-REGISTERED BEFORE ANY MEASUREMENT
**Design.**
- **Stage 1: both wage-price level anchors rebased at the LAUNCH-QUARTER distance.** `AU_RW_REB` = `AU_RW_L`(launch); the price target
  gets `res_AU_PQ_O += log AU_PQ_NM(launch) − AU_PQ_TARGET(launch)`, plus the same shift on its launch state.
  - **Why the launch quarter and not the 12-quarter window (RW1b):** these are LEVEL anchors whose launch distance is a measurement
    artefact (the DFD stand-in's drift), so the projection must start with NO pull. The window mean started the price target 0.9 % below
    prices, and that pull alone drove inflation to 1.8 % at Q4. Demand targets keep the window, which averages a cycle in composition.
- **Stage 2, only if P4 fails after Stage 1: the wage host's launch momentum is carried like a host add-factor.** The wage host's
  residual is carried at its launch-window mean, decaying at the wage equation's own persistence `au_w_pac_L1` (READ), so it fades as
  the equation's own lag would.
  - Stage 2 is added, measured once and kept or dropped on the SAME bars. There is no Stage 3.

**Bars (the principal's, P2 re-set on Q4–Q8 per §1.-559's finding that the Q1 bar could not be met by the launch data):**
- **P2:** no-shock inflation, annualised, within 2.5 ± 0.5 % in every quarter Q4–Q8.
- **P3:** no-shock business-investment dip against potential under 2 % over Q1–Q12.
- **P4:** no-shock u-gap peak (Q1–Q40) under 0.3 pp.
- **P5:** the calibration closes; the mini holds its walls (R82's cells excepted); the landing battery shows no new D0 failure and no
  lost D3 sign.

**Reported, not barred:** the Q1–Q3 inflation path and the output-gap path.

### RW1c measured (Tier 0, R0, re-calibrated, 2026-09-24)
| no-shock | record | Stage 1 (launch-quarter anchors) | Stage 1 + 2 (wage momentum) |
|---|---|---|---|
| inflation Q1/Q2/Q4/Q5/Q6/Q8 (annualised %) | 5.44/6.44/6.14/5.55/4.96/4.09 | 3.39/2.97/**2.53/2.43/2.39/2.43** | 3.49/3.14/2.69/2.52/2.39/2.31 |
| business investment vs potential, worst over Q1–Q12 | −8.6 % | **−2.03 %** (@Q12) | −2.16 % |
| u-gap peak Q1–Q40 | +1.46 | **+0.85 @Q4** | +0.87 |
| real wage (rebased), peak | +2.5 % (RW1b) | +0.76 % | +1.16 % |

- **P2 HOLDS** on Stage 1. **P3 MISSES by 0.03.** **P4 MISSES** (+0.85 against 0.3).
- **Stage 2 DROPPED as pre-registered:** the wage residual's launch-window mean is positive (+0.0037), so carrying it made both worse.
- **The remaining u-gap rise lands at Q2** (+0.08 → +0.68 while the output gap is −0.15 %). `[inferred]` This is the employment host's own
  launch distance: its target sits ~1 % below launch employment, with NADD the terminal scalar. Not acted on: the pre-registration said
  no Stage 3.
- **Verdict under the kill clauses:** RW1c as a whole misses P3 and P4. Stage 1 strictly improves every no-shock measure, so its landing
  battery (L127A) was run, to put the full evidence to the principal (register §1.-560).

### LANDED on L127A (2026-09-24, register §1.-561): the principal ("Land it"), Stage 1 only, P3/P4 misses disclosed.
