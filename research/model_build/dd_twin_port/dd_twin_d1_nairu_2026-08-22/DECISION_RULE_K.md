# DECISION RULE K — PASS 2 of the §1.-105 ruling: ADOPT the residual convention, and pay the ONE-DRAW weakness rule H disclosed

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b8ffc92c | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register §1.-106. Under the principal's delegation *"commit, push then keep implementing"*. PASS 1
(rule J) landed: WALL T7 untouched and still failing, T7-D reproducing −0.00749 from `tot_parking`'s
own call site, **every other line of the report bit-identical**. This is option 1 of the §1.-105
ruling. Targets `auspac/parity/auspac_baseline.m` (the default) + the full battery.

## The risk is smaller than `FINDINGS_E` priced it, and the correction is worth stating

`FINDINGS_E` called adoption a "re-pinning pass" on the strength of business investment's peak
moving 23.3 %. Reading parity 1's actual wall states changes that assessment:

* **Every relative-miss wall is ALREADY `false`** — P2 0.1522, P5 0.9355, P7 0.6853, P9 0.5627,
  P14 1.4756, P16 0.7623, P18 0.2019, all against a 1e-2 wall, under the standing
  `WALLS MISS — EXPECTED AT THIS STAGE, ATTRIBUTED` token. There is no passing magnitude wall for
  the convention to break.
* **Every currently-passing wall is a SIGN wall** (P1, P4, P6, P8, P12, P13, P15, P17), and rule I
  measured that **every sign survives and `fx_ok` holds under both conventions**.
* And the direction is *toward* production, not away: business investment's certified peak is
  **−2.1568 %**; the twin reads −0.13918 under `'none'` (miss 0.9355) and −0.17160 under `'hosts'`
  (miss **0.9204**).

So the honest price is **a re-read, not a re-pin**. That is a correction to my own memo, made
before the run rather than after it.

## ⚠ The weakness rule H disclosed and did not pay: A TERMINAL RESIDUAL IS ONE DRAW

Rule H's stated limits included *"a TERMINAL residual is ONE DRAW; none of these legs uses a
trailing mean, and a reader should not treat the terminal quarter as the block's standing
disequilibrium."* Shipping a default off one quarter's draw is exactly the fragility this repo
calls its dominant failure mode. So PASS 2 pays it: `twin_baseline` gains **`opts.res_window`**
(default **1** = the terminal value, so the option is bit-identical when unused), and the carried
value becomes the **trailing `res_window`-quarter mean** of that residual.

## Step A — choose the convention on a pre-registered criterion, not on which number is smallest

Legs, all `res_carry = 'hosts'`, `res_decay = 1.0`, statistic = WALL T7's:
`res_window` ∈ {**1**, **4**, **8**, **12**}.

**The selection rule, fixed now: ship the LARGEST `res_window` that passes T7** (`|mean| < 0.01`).
Largest, not smallest-|mean| — a longer window is less of a single draw, and picking the window
that minimises the statistic would be tuning the convention to the wall. If no window ≥ 4 passes,
ship `res_window = 1` and **record that the one-draw weakness is unpaid** rather than pretending a
longer window was available.

## Step B — flip the default, then the FULL battery

`twin_baseline`'s `res_carry` default `'none'` → `'hosts'` with the chosen window; **one line**, and
`'none'` stays available as the sensitivity mode exactly as `opts.trend = false` did at §1.-88.
Then re-run and publish before/after: `run_pilot`, `run_parity` (monetary IRF, ToT parking, govt
shock, cutover package), `run_pf_battery` (PF phase 2), `check_twin_claims.py`, `check_provenance.py`.

## Predictions — stated before the run

* **P-K1** `res_window = 1` reproduces T7-D at −0.00749 ± 5e-4 (the option is additive and the
  default path is unchanged).
* **P-K2** at least one window ≥ 4 passes T7.
* **P-K3** no currently-`true` parity-1 wall (P1, P4, P6, P8, P12, P13, P15, P17) turns `false`.
* **P-K4** `tot_parking`'s WALL T7 turns **`true`** and its token becomes `ALL WALLS PASS` — the
  first time the twin's no-shock projection has satisfied a level wall.
* **P-K5** PF phase 2's LEG C stays **< 1e-3** (it reads 1.177e-04 today).
* **P-K6** `T_valid` does not fall below `T_ec` = 346.

## The rule — kill clauses, pre-registered and not editable after

**KILL and revert the default to `'none'` if ANY of:**

1. a parity **sign** wall that reads `true` today reads `false` (P-K3 fails);
2. **PF phase 2 LEG C leaves 1e-3** (P-K5 fails);
3. **`T_valid` falls below `T_ec`** (P-K6 fails);
4. the pilot gate stops reading `ALL PASS`;
5. any battery item **fails to solve** where it solves today.

A kill is a legitimate exit: the option stays in the file, default `'none'`, and the finding stands
that the level is the convention even though the convention cannot be shipped. **If P-K4 fails but
nothing kills**, the convention is adopted and T7 is reported as still failing — the level result
is not contingent on the wall going green, and I will not re-scope T7 to rescue it.

## Hard rules carried in

Production untouched. One change at a time. Before/after published as §1.-88's trend flip was.
Judged by report tokens. `check_twin_claims.py` + `check_provenance.py` after the prose.
