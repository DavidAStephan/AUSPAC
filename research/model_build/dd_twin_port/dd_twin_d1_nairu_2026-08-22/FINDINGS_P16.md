# FINDINGS P16 — the ruled convention flip: **executed, and KILLED at K5.** The kill is located, named, and it is a stopping-rule failure.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: a98d2179 (clean; the flip is REVERTED) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

Rule `DECISION_RULE_P16.md` (pre-registered, **not edited after**). Successor rule
`DECISION_RULE_P17.md`. Probes `auspac/probes/pf_convention_solve_probe.m` (new),
`pf_convention_window_probe.m` (new). **Nothing is committed; nothing is adopted; the two flipped
lines and all eleven battery reports are reverted bit-for-bit.**

## §0 The ruling, and what happened to it

The principal ruled `DECISION_RULE_H.md` clause 1 on 2026-08-23, after ten passes had reserved it:

* **course (a)** — **`hosts`/12 ships**, as a pre-registered re-pinning pass;
* **WALL T7 is NOT re-scoped.**

The pass was pre-registered, the reproduction control ran, the flip went in, the battery ran in
ladder order, **K5 fired**, and the flip was reverted. **The ruling is not overturned — it could not
be executed.** What stands between the ruling and the model is now a *named, measured object* rather
than a diagnosis, which is a different situation from the one the memo described.

## §1 K0 — the reproduction control PASSED, so the diff-read is trustworthy

Before touching a default, the full battery was run **unchanged** on the clean tree at `a98d2179`.

**P-BB1 HOLDS.** All eleven tokens verbatim; `P-LEGC` 1.177e-04; `P-T7` +0.06330; `P-T7D` −0.00507;
`P-TVALID` 520. **Zero non-stamp changed lines across all eleven reports**, with one exception —
`pf_phase0_report.txt`'s `converged = true   wall = 1.6 s → 1.8 s`, a wall-clock timing, not a
result. The committed record is genuine and reproducible, and every post-flip difference below is
therefore attributable to the flip.

## §2 The flip, and the eight clauses

Two behavioural lines in `auspac/parity/auspac_baseline.m` — `res_carry` `'none'`→`'hosts'`,
`res_window` `1`→`12` — and nothing else. Battery run in ladder order through the four runners.

| clause | result |
|---|---|
| **K1** parity sign wall flips | **no** — SIGN passes on all eight legs, `fx_ok` unchanged |
| **K2** LEG C leaves 1e-3 | ⚠ **not as written** — LEG C is **NaN**, which is not a value. See K5. |
| **K3** `T_valid` < `T_ec` | **no** — 520 ≥ 346 |
| **K4** pilot gate ≠ `ALL PASS` | **no** — `ALL PASS`, and **0 non-stamp lines changed** |
| **K5** a battery item fails to solve | ⛔ **FIRES — twice.** `pf_phase2_probe` reads **FAIL**; `rb3a_probe` loses its token entirely, LEG C NaN in both. Items 3–5 never ran (the battery's own guard stopped at `pf_monetary_irf`). |
| **K6** staged rows not bit-identical | **no** — **bit-identical**, LEG C column 9.739/9.739/9.739/9.711/9.840 e-03 |
| **K7** an `ALL PASS` token stops | **no** — #4 UNMEASURED (never ran), #6 and #10 both still `ALL PASS` |
| **K8** a peak changes sign / `fx_ok` fails | **no** — the kill half is clean; the publication half is §4 |
| **K9** LEG B not CONVERGED or ≥ 1e-10 | **no** — **CONVERGED, 4.417e-16**, §1.-114 reproduced exactly inside the live battery path |
| **K10** T7 re-scoped | **no** — untouched |

**⇒ K5. KILL. Reverted bit-for-bit** (§1.-106's discipline), verified by `git status` clean.

## §3 What the flip DID deliver, before it was killed — recorded, because a kill does not erase it

* **P-BB2 HOLDS — the flip took.** `P-T7` and `P-T7D` both read **−0.00507**, identical to all
  printed digits, exactly as the construction requires once T7 takes the default.
* **P-BB3 HOLDS.** `WALL T7 … = -0.00507 (wall |.| < 0.01) : true`, and `PARITY 2` moved from
  `WALL FAILURE — T7 LEVEL WALL` to **`ALL WALLS PASS`** — the first time in this chain.
* **P-BB5 HOLDS** (K6). **And it settles rule P16 §0.2**: the driver memo warned that rule N's
  clause 6 could not be imported because "under a convention change [the staged rows] are not
  invariant". They **are** invariant, because `pf_phase2_probe.m:135` pins `res_carry='none'` on
  that leg — the §1.-107 fix. The memo's caution was §1.-112's *tolerance*-change reasoning
  imported into a place it does not apply. Clause 6 imported as written and held.
* **P-BB8 HOLDS.** `T_valid` = 520.
* The **pilot gate is bit-identical** under the flip — 0 non-stamp lines.
* ⭑ The §1.-112 **disclosed cost is repaid** as a side effect: the `T = 60` ladder rung, dropped at
  §1.-112 for non-convergence, **converges again** under `hosts`, and the ladder criterion moves
  `false → true` (monotone AND geometric, ρ = 0.1672). Report-only, but it is the opposite sign of
  cost from the one §1.-112 disclosed.

## §4 P-BB7 — and rule P16 §0.3 paid for itself

**P-BB7 HOLDS on both scored clauses**: at least one parity-1 magnitude moves > 1e-2 relative, and
business investment is the largest mover — by 7×.

| leg (twin as % of certified) | pre-flip | post-flip | rel \|Δ\| | > 1e-2 |
|---|---|---|---|---|
| **business inv** | 6.45 | **7.41** | **0.1488** | **YES** |
| unemployment | 79.81 | 78.09 | 0.0216 | YES |
| dwelling | 31.47 | 32.09 | 0.0197 | YES |
| exchange rate | 23.77 | 23.73 | 0.0017 | no |
| consumption | 84.78 | 84.79 | 0.0001 | no |
| term structure | 247.56 | 247.56 | 0.0000 | no |

⚠⚠⚠ **The size is 14.9 %, not the 23.3 % the driver memo quotes**, and rule P16 §0.3 predicted
exactly this class of error *before the run*. The memo's 23.3 % comes from
`convention_irf_probe_report.txt`, whose call site passes **no `res_window`** — so it was measured at
**window 1**, where `max|carried|` is 4.967e-02 against window 12's 2.516e-02. Same object, same
T = 60 horizon, **different configuration**, and the quoted figure overstates the shipping one by
**1.6×**. §0.3 therefore predicted *the mover and the direction* and **declined to predict a size**;
had 23.3 % been imported as the prediction it would have been refuted. **This is the §1.-111 pattern
caught BEFORE a run for the first time in the chain**, rather than adjudicated after it.

## §5 ⛔ The kill, located and named — `pf_convention_solve_probe`

`pf_phase2_probe` sets `LEG C = NaN` unless **all four** of its full-configuration solves converge,
and its LEG B block prints `d.ok`/`iter`/`tolf`/`absres`/`relres` for **one of the four**. So the
post-flip report reads *"LEG B … converged = true, relres 4.417e-16 : true"* beside *"LEG C = NaN"*
and names no culprit. A successor probe was written to name it.

**LEG A (`hosts`/12, `tolrel` = 1e-13 — the kill):**

| solve | D-LEGFAIL | ok | iter | tolf | absres | relres | worst |
|---|---|---|---|---|---|---|---|
| T=200 no shock | **CONVERGED** | true | 5 | 2.582e-09 | 3.638e-12 | **4.417e-16** | `AU_PIBAR` @Q164 |
| T=200 **shocked** | **NON-CONVERGED** | false | 201 | 1.526e-09 | 2.047e-09 | 1.346e-11 | `AU_PQ_O` @Q100, **ramp died at rung T = 100** |
| T=400 no shock | **CONVERGED** | true | 4 | 7.363e-09 | 2.512e-11 | 5.641e-13 | `AU_HH_DIR` @Q397 |
| T=400 **shocked** | **NON-CONVERGED** | false | 201 | 1.526e-09 | 2.047e-09 | 1.346e-11 | identical — it shares the ramp's lower rungs |

⚠⚠ **The stall is a STOPPING-RULE failure, not a correctness failure.** `relres` = **1.346e-11** is
comfortably **inside** the 1e-10 correctness wall; what never happens is `absres` 2.047e-09 getting
under `dynatol.f` = 1.526e-09 — a factor of **1.34** — so Newton runs to `maxit` 201 and
`pf_solve_ramp` aborts. That is **§1.-95's own named debt biting for the first time**: the stopping
rule normalises by `max|endo|` (an ∞-norm absolute test) while correctness normalises per equation,
and `options_.dynatol.f` cannot express a per-equation rule. §1.-95 recorded it as *"named, not
fixed"*. It is now the thing in the way.

## §6 ⚠⚠⚠ The two changes DO NOT COMMUTE — and §1.-114's LEG B was never sufficient

The probe crossed convention × stopping rule:

| | `tolrel` 1e-13 (shipped) | `tolrel` 1e-12 (pre-§1.-112) |
|---|---|---|
| **`hosts`/12** | **NON-CONVERGED** at solve 2 | LEG C **7.539e-05** ✅ |
| **`none`** (shipped) | LEG C 1.177e-04 ✅ | LEG C 1.177e-04 ✅ |

**Both prior records reproduce exactly**, which is what makes the reading safe: at 1e-12 the probe
returns **5.153e-10** on `AU_PQ_O @Q172` and LEG C **7.539e-05** — §1.-107 PASS 4 to four digits;
at 1e-13 it returns **4.417e-16** — §1.-114. Neither pass measured wrongly. They measured
**different solves**:

| `tolrel` | LEG B (T=200 **no shock**) | T=200 **shocked** |
|---|---|---|
| 1e-12 | CONVERGED, relres **5.153e-10** ❌ *fails the 1e-10 wall* — §1.-107's kill | CONVERGED, 4.904e-10 |
| 1e-13 | CONVERGED, relres **4.417e-16** ✅ — §1.-114's cure | **NON-CONVERGED** |

**§1.-114's LEG B is `pf_solve_ramp(T, a, fullb)` — the unshocked solve — and all five of its legs
varied tolerance, `PESTAR` and convention on that one solve.** `pf_phase2_probe` needs four.
*"LEG B is VOID"* was true, is still true, and **was never sufficient to license the convention.**

⚠ This is the §1.-111 pattern again, and it is a **new species of it**. The five recorded instances
were *threshold* errors — a number quoted from a configuration where it had not been measured. This
one is a **scope** error: a predicate defined over **one solve** was treated as licensing a
configuration that requires **four**. The standing lesson needs the addition: *state what the
predicate ranges over* has to mean **which objects**, not only which parameter values.

⚠ It also means the memo's §3 table line *"every measured PF objection is accounted for"* was true
of every objection **that had been raised**, and the set of objections was incomplete. Ten passes of
adversarial probing converged on the leg that had failed rather than on the legs that had not been
looked at.

## §7 What is settled, and what the principal now faces

1. **The ruling was executed faithfully and cannot be delivered at the shipped tolerance.** The
   revert is bit-for-bit; `res_carry='none'`, `res_window=1`, `TOL_REL=1e-13` are all as they were.
2. **The level result is real and reproducible**: `hosts`/12 gives `WALL T7` −0.00507 and
   `PARITY 2: ALL WALLS PASS`, with the pilot gate bit-identical and every sign wall intact.
   Nothing about the *economics* killed this.
3. **The blocker is numerical and is now named**: the ∞-norm stopping rule (§1.-95's debt), which
   makes convergence and correctness pull in **opposite directions in `tolrel`** under `hosts`.
4. **Whether they overlap anywhere is the one question left**, and it is pre-registered as
   `DECISION_RULE_P17.md` (D-WINDOW over a six-rung `tolrel` ladder). Its outcome decides whether
   the menu is still (a)/(b)/(c) or becomes *pay §1.-95's debt, or take (c)*.
5. **Adoption remains the principal's**, and nothing here adopts anything.

## §8 Stated limits

* Battery items 3–5 (`pf_monetary_irf`, `pf_e2_e3`, `pf_gates_twin`) **never ran post-flip** — the
  guard at `pf_monetary_irf.m:30` stopped the session by design. Their reports are the **pre-flip**
  content and must not be read as post-flip passes. K7 over item #4 is therefore **UNMEASURED**,
  recorded as such rather than as a pass.
* The MATLAB segfault in `p16_flip_pf.log` is the §1.-66 teardown artefact **after** the guard's
  `assert`, not an independent failure. Judged by tokens throughout.
* `res_decay` stayed 1.0. The decay legs H4/H5 are a different configuration and were not ruled.
* `res_window = 1` under `hosts` is a different configuration from the shipped 12 and was not run
  through the battery here; §0.3's arithmetic bears on the IRF size only.

---

# §9 — the successor ran the same session: **D-WINDOW is EMPTY.** (rule `DECISION_RULE_P17.md`, pre-registered)

`pf_convention_window_probe` swept six `tolrel` rungs at `hosts`/12, running the **four** solves at
each. **D-WINDOW** = all four CONVERGED **and** LEG B `relres` < 1e-10 **and** LEG C < 1e-3.

| rung | 4 solves | LEG B `relres` | LEG C | in D-WINDOW | first failing solve |
|---|---|---|---|---|---|
| 1e-12 | 4 of 4 CONVERGED | 5.153e-10 ❌ | 7.539e-05 | **no** | — |
| 5e-13 | 4 of 4 CONVERGED | 5.153e-10 ❌ | 7.539e-05 | **no** | — |
| 3e-13 | 4 of 4 CONVERGED | 5.153e-10 ❌ | 7.539e-05 | **no** | — |
| 2e-13 | 4 of 4 CONVERGED | 5.153e-10 ❌ | 7.539e-05 | **no** | — |
| 1e-13 | **2 of 4** | 4.417e-16 ✅ | **NaN** | **no** | T=200 shocked (NON-CONVERGED) |
| 1e-14 | **ERRORED** at the `PESTAR` derivation | — | — | excluded | — |

**⇒ clause 2. 0 of 5 adjudicable rungs.** The sixth is **ERRORED**, not NON-CONVERGED
(`Unrecognized field name "termPE"` — `pf_solve_fp` returned before setting it), so per clause 3 it
is **named and excluded**, not read as evidence either way.

## §9.1 The transition is a SINGLE NEWTON ITERATION, and that is the whole mechanism

LEG B's `relres` is **bit-identical at 5.153e-10 across four rungs spanning an order of magnitude**,
then drops **six orders** to 4.417e-16 at the fifth. The `iter` column says why: **4, 4, 4, 4, then
5**. `dynatol.f = tolrel·max|endo|` is an ∞-norm *stopping* rule; while it exceeds what iteration 4
achieves (`absres` 3.607e-09) Newton stops there, and the answer sitting behind that wall is
**wrong by five orders** relative to the correctness test. Tighten past it and Newton takes one more
step. **This is §1.-111's "a better warm start with a loose absolute wall gives a worse answer",
measured as a step function rather than inferred.**

## §9.2 ⚠ The two requirements are opposed, and the gap between them is ~4 %

From the measured `tolf`/`absres` pairs (`tolf = tolrel·max|endo|` ⇒ `max|endo|` = 2.582e4 at
T = 200, 1.526e4 at the shocked T = 100 ramp rung):

* **LEG B becomes correct** only once `tolf` < the iteration-4 `absres` 3.607e-09 ⇒ **`tolrel` < 1.397e-13**
* **the shocked rung converges at all** only while `tolf` > its stalled `absres` 2.047e-09 ⇒ **`tolrel` > 1.341e-13**

`[inferred]`, **not measured** — and flagged as exactly the reasoning §1.-112's P-X2 was refuted for
(*"confused the ACHIEVED residual with the ACHIEVABLE-UNDER-A-WALL one"*), since both `absres`
values are themselves achieved-at-a-stopping-point quantities. So this is **not** a claim that a
window exists. What it does establish is the **order of the answer**: any window is at most about
**4 % wide** around 1.37e-13.

**⭑ And that settles the question even if the band is real.** §1.-112's own selection rule — the one
that chose the shipped `TOL_REL` — required the adopted value to sit **two orders** clear of the
failure boundary. A 4 % band misses that standing criterion by roughly **four orders of magnitude**.
**There is no shippable `TOL_REL` for `hosts` under an ∞-norm stopping rule**, whether or not a
hairline of one exists.

## §9.3 Predictions scored

| | outcome |
|---|---|
| **P-CC1** 1e-14 not in D-WINDOW, failing as W5 does | **conclusion HOLDS, mechanism REFUTED** — it **ERRORED** at the `PESTAR` derivation, before any of the four solves ran. Recorded, not edited. |
| **P-CC2** ⭑ D-WINDOW empty over D-LADDER | **HOLDS** — and it is the first **starred** prediction of mine in this chain that has. |
| **P-CC3** failing solve is solve 2, ramp rung T = 100, worst `AU_PQ_O`; T=400 shocked fails identically | **HOLDS**, all four clauses |
| **P-CC4** LEG B `relres` monotone non-increasing, crossing 1e-10 between W1 and W5 | **HOLDS** — but as a **step**, not a descent (§9.1). The prediction was right and its implicit picture was wrong; recorded because the shape is the finding. |
| **P-CC5** every rung's `PESTAR` fixed point reads 6.945e-11 | **HOLDS** on all five adjudicable rungs — §1.-110's number exactly. The terminal condition is **not** what varies across this ladder. |

## §9.4 ⛔ What this means for the ruling

The menu the memo put to the principal — (a) `hosts`/12, (b) `hosts_real`/12, (c) keep `none` and
disclose — **is no longer the menu.** Course (a) is not implementable at any tolerance this ladder
can reach, and the obstruction is neither the economics nor the residual convention:

> **§1.-95's per-equation stopping rule, recorded then as "named, not fixed", is the object standing
> between the twin and a level exhibit that is not a projection artefact.**

`options_.dynatol.f` is a single ∞-norm scalar. The twin needs a wall that is tight where LEG B's
`AU_PQ_O` residual lives and loose where the shocked path's rung-T=100 residual lives, and one
scalar cannot be both. The revised menu is therefore **pay §1.-95's debt, or take course (c)** — and
that is a ruling, reserved, not taken here.

⚠ **Course (b) is untested at 1e-13** and is not thereby recommended: §1.-109 measured `hosts_real`
*worse* on PF (2.204e-10, 39 equation-periods over the wall against 0) and named it a workaround for
D3 rather than a payment of it. Whether it clears the *stopping-rule* obstruction is **UNMEASURED**,
and it is recorded as unmeasured rather than as an option.
