# FINDINGS F — §1.-106: the residual convention DELIVERS the level and CANNOT SHIP. Killed on the PF seed, by a clause fixed before the run

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b8ffc92c | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register **§1.-106**. Rules `DECISION_RULE_J.md` (PASS 1) and `DECISION_RULE_K.md` (PASS 2), both
pre-registered, neither edited after its run. Under the principal's *"commit, push then keep
implementing"* delegation, which delegates the ruling rule H clause 1 reserved. Production
untouched. **The shipped default is back to `res_carry = 'none'` — by a KILL, not by a preference.**

## PASS 1 (rule J) — landed. Nothing went green by redefinition.

`tot_parking` gains **T7-D**, a diagnostic with **no flag**: the same statistic under the carried
convention, plus the launch-disequilibrium ledger. **WALL T7 itself was not touched** — statistic,
0.01 threshold, `'none'` baseline, failing verdict, token, all unchanged. Verified by diff: the
only lines that moved in the whole report were the run stamp and the added block. All three
predictions held (T7 `+0.06330 false`; T7-D reproduced `−0.00749` from `tot_parking`'s own call
site; every other wall bit-identical).

## PASS 2 (rule K) — the flip was executed, and it delivered

First, the weakness rule H disclosed and did not pay: *a terminal residual is one draw*.
`twin_baseline` gained `opts.res_window` (trailing-mean carry), and the window was chosen by a rule
fixed **before** the run — **the largest window that passes T7, never the smallest |mean|**, because
minimising the statistic would be tuning the convention to the wall.

| `res_window` | mean `Y_GAP` | `U_GAP` pp | `I_GAP` %/q | `PI_GAP` | max &#124;carried&#124; | T7 |
|---|---|---|---|---|---|---|
| 1 | −0.00749 | +0.573 | −0.343 | −0.018 | 4.97e-02 | pass |
| 4 | −0.01174 | +0.901 | −0.218 | +0.229 | 3.43e-02 | fail |
| 8 | −0.00653 | +0.511 | −0.191 | +0.110 | 3.48e-02 | pass |
| **12** | **−0.00507** | **+0.380** | **−0.068** | **+0.121** | 2.52e-02 | **pass** |

⚠ **The mapping is not monotone** (4 fails between two passes), so 12 is the largest *tested*
passing window, not the largest passing window. The tested set {1, 4, 8, 12} was fixed before the
run and extending it afterwards would have been post-hoc.

**With `'hosts'` / window 12 as the default:**

* **WALL T7 `−0.00507` — PASSES.** The first time the twin's no-shock projection has satisfied a
  level wall. `Q21-40` mean **+0.00043**: the hump the §1.-103 boom was made of is simply gone.
* **`PARITY 2 (permanent ToT parking): ALL WALLS PASS`** — the token that has read `WALL FAILURE`
  since §1.-104.
* **`CUTOVER PACKAGE: ALL WALLS PASS`**, **`PILOT GATE: ALL PASS`**.
* **No parity-1 sign wall moved** (P1, P4, P6, P8, P12, P13, P15 `fx_ok`, P17 all still `true`) —
  P-K3 held. `T_valid` 520 ≥ `T_ec` 346 — P-K6 held.
* Most relative misses **improved**: P5 0.9355 → 0.9259, P7 0.6853 → 0.6791, P2 0.1522 → 0.1521;
  P9 0.5627 → 0.5770 and P18 0.2019 → 0.2192 worsened slightly. Direction is *toward* production.

`FINDINGS_E` priced adoption as a "re-pinning pass" off business investment's 23.3 % peak shift.
That was **conservative and I corrected it in rule K before the run**: every relative-miss wall was
already `false` under the standing `WALLS MISS — EXPECTED AT THIS STAGE` token, so there was no
passing magnitude wall for the convention to break, and window 12 carries less than window 1 so the
shift was smaller than measured at window 1 anyway.

## ⛔ AND IT WAS KILLED — clause 5, and clause 2 with it

**`pf_phase2_probe`'s HISTORICAL SEED SOLVE DIVERGES under the carried residuals.** The perfect-
foresight Newton runs to `maxit` at `err = NaN` and the probe asserts out with
`the HISTORICAL seed solve missed the RELATIVE wall (relres Inf)` — against **1.177e-04** today.
Rule K's kill clauses fire twice over:

> 2. **PF phase 2 LEG C leaves 1e-3** … 5. any battery item **fails to solve** where it solves today.
> **KILL and revert the default to `'none'`.**

So the default is back to `'none'`, `res_window` back to 1, `tot_parking` restored (verified: the
monetary IRF, govt shock and cutover package reports are **byte-identical** to their pre-flip state
apart from run stamps), and the pilot gate reads `ALL PASS` again.

**The finding is not killed with the convention.** The level *is* the residual convention — that
stands on `baseline_residual_probe`, `res_window_probe` and now on a full battery that went green
everywhere except the PF seed. What is killed is *shipping it as the global default*.

## What the kill actually points at, and why it is NOT done here

The PF seed and the backward baseline are **different objects with different requirements**: the
backward baseline wants to be faithful to where the data left each block; a PF seed wants a
**solvable trajectory** for a Newton over the whole horizon. Carrying ten persistent residuals for
400 quarters is exactly the kind of forcing a PF terminal condition cannot absorb — and §1.-101
already killed R-B3(a) on a *drifting policy gap meeting a constant terminal continuation*, which is
the same class of failure.

So the obvious narrower design is: **carry the residuals in the backward baseline, seed the PF
exhibits from `'none'`.** ⚠ **It is not taken in this pass.** Rules are not edited after their run,
and a convention that is one object in one exercise and another object in another is exactly the
kind of split that needs its own pre-registration, its own control, and an explicit answer to
*"which of these two baselines is the twin's baseline?"* — a question the ruling should answer
before the code does. It is written up as **PASS 3** in the driver.

## What is left in the tree

* `twin_baseline.m`: `opts.res_carry` {`none`|`targets`|`hosts`|`all`} + `opts.res_decay` +
  `opts.res_window`, **all defaulting to the shipped behaviour**, with the kill recorded at the
  default's own site so nobody re-flips it without reading why it came back.
* `tot_parking.m`: **T7-D**, which now carries both numbers *and* the kill — so the report says
  what T7 measures, what the convention would give, and why the convention is not shipped.
* `probes/res_window_probe.m` + report.
* Every battery token back to where it was: `PILOT GATE: ALL PASS` · `PARITY 1 … WALLS MISS —
  EXPECTED AT THIS STAGE` · `PARITY 2 … WALL FAILURE — T7 LEVEL WALL` · `CUTOVER PACKAGE: ALL WALLS
  PASS`.

## The method note

This is the second pre-registered clause in two sessions to fire against the outcome I wanted, and
the second time the discipline was worth its cost. Rule K was written when I already believed the
convention was right; clause 5 was in it anyway, and it caught a failure — a PF seed that will not
solve — that no amount of level evidence would have surfaced. **A kill clause you would not have
written after seeing the result is the only kind worth having.**
