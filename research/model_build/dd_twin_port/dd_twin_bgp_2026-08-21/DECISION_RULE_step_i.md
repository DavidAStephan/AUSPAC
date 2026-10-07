# PRE-REGISTERED DECISION RULE — step (i): what the twin's trend growth rates are

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: a1f9f31c | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-21 -->

**Written before `trend_probe` was run.** Continues `DECISION_RULE.md` beside it, whose verdict D
("the twin has no common `g_y`") forbade a single-block fix and scoped the common-trend job. This
is its step (i). Not edited after the run; the outcome goes in `FINDINGS.md`.

## What production has, read not assumed

`model_facts.py`, from the compiled model:

| | value (%/q) | assigned |
|---|---|---|
| `g_pop` | 0.35 | `au_pac.mod:1192`, calibrated |
| `g_prod` | 0.40 | implied by the next line |
| `g_y` | **0.75** | `:1194`, `g_y = g_prod + g_pop` |
| `g_ib` | **0.75** | `:1196`, `g_ib = g_y;  // business investment drift = BGP` |

So production **imposes two theory relations** — `g_y = g_prod + g_pop` (accounting) and
`g_ib = g_y` (the BGP restriction) — and calibrates only the two levels underneath them.

## ⚠⚠⚠ C1 — the claim that has to be tested first, because it would move the whole diagnosis

`auspac/parity/auspac_baseline.m` builds the forward baseline as
`X0 = repmat(Xterm(last).data, T, 1)` — **every exogenous variable held at its last historical
value** — and its own header says so ("the exogenous LEVEL variables are held at their terminal
values"). The twin's trend labour inputs `AU_NSUP_L`, `AU_LSUP_L`, `AU_EFF_L`, `AU_UBAR` are
exogenous (`consumption_joint.mod:413–417`), as are `AU_WDR_L` and `AU_PCOM_L`.

**Prediction, stated before the run:** measured log-growth of all six on the projection is
**exactly 0.000e+00**.

* **If confirmed** — the twin's projection carries **no trend growth in any exogenous driver**: no
  population, no efficiency, no world demand, no commodity price. Then "the twin has no BGP" is
  **upstream of every block**: it is not that the blocks drift apart, it is that *nothing pulls
  them along a common trend*, and whatever growth the baseline shows is coming only from
  block-internal constants, the PAC growth-neutrality terms and capital accumulation. Step (i)
  becomes "give the projection its trends", not merely "declare three parameters".
* **If refuted** (any one nonzero) — the twin does carry trends, and the §1.-81 ITEM 3 diagnosis
  must be re-made before anything is built.

This is a prediction that can be seen failing, and it is the reason the probe runs before the fix.

## C2 — the data trends

Historical mean log-growth of each trend driver and of GDP over the twin's own sample, **and over
each half**, so instability is visible rather than averaged away. These are the candidates for the
twin's `g_pop` / `g_prod` / `g_y` / `g_ib`.

## C3 — the two theory relations, tested against the twin's own data

* `g_y − (g_prod + g_pop)` — an accounting identity up to measurement; a large gap means the
  twin's labour and output data are not mutually consistent and that is a finding.
* `g_ib − g_y` — a BGP *restriction*, which need not hold in a finite sample. Reported, not
  required.

## The decision, committed in advance

1. **The two relations are IMPOSED, not estimated** — `g_y = g_prod + g_pop` and `g_ib = g_y`.
   That is the coefficient policy ("impose theory targets, estimate speeds, calibrate where
   unidentified"), and it is production's own choice at `:1194`/`:1196`. They are imposed **even
   if the data disagrees**; the disagreement is disclosed, never fitted away.
2. **The two levels underneath are CALIBRATED**, and the rule for choosing them, fixed now:
   * if the twin's measured value is within **0.05 %/q** (0.2 %/yr) of production's, **adopt
     production's** — the difference is not identified and comparability is worth more;
   * if it differs by **more than 0.15 %/q** (0.6 %/yr), that is a **disclosed disagreement**,
     flagged for the principal, and nothing is adopted silently in either direction;
   * between the two, adopt the **twin's own measured value** and disclose the gap.
   The thresholds are stated before the numbers are seen, and are the whole point of writing this
   down.
3. ⚠ **Nothing inert ships.** A parameter declared into the compiled model and read by no equation
   is the Check-J / zero-loaded failure mode this repo has hit three times. The constants live in
   the derivation layer with a report until step (ii) wires them, and the register says so.

## Negative control

`AU_UBAR` is a *rate* (pp), not a log level, and is trend-stationary by construction — its
historical growth should be ~0 while `AU_NSUP_L` and `AU_EFF_L` are clearly positive. If `AU_UBAR`
comes out with a large drift, the growth measurement is picking up something other than a trend and
the rest of the table may not be read.
