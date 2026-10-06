# DECISION RULE P11 — PASS 11: is the Q520 wall payable by the STOPPING-RULE KNOB after all?

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 009b4b95 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register §1.-110 → PASS 10 → here. Probe `dd_twin/probes/pf_tolsweep_probe.m`, a fourth successor
(PASSES 6–10's probes and reports untouched). **Report-only; `res_carry` default `'none'`; `TOL_REL`
untouched; no wall widened; nothing shipped.**

## Why this pass exists — PASS 10's clause fired on a number I quoted from the wrong configuration

PASS 10's seven pre-registered predictions all held and its verdict is
`THE PER-EQUATION STOPPING-RULE DEBT (§1.-95), NOW BINDING`. **That verdict stands as recorded and
this rule does not edit it.** But its own §2 table contains a number that qualifies the
interpretation, and the qualification has to be tested rather than argued:

| leg | `dynatol.f` | achieved `absres` | achieved / wall | achieved `absres` / `max|endo|` |
|---|---|---|---|---|
| 400 default | 1.090e-06 | **1.164e-10** | 1 / 9 400 | **1.07e-16** |
| 520 default | 1.018e-05 | **9.574e-06** | **0.94** | 9.4e-13 |

At 2T = 400 Newton blows **four orders past** its wall and lands at 1.164e-10 — **1.07e-16 of
`max|endo|`**. At 2T = 520 it stops **at** the wall, 94 % of budget, after **2 iterations**.

**So the accuracy is not unattainable — the iteration is being stopped one step short.** And the
tightening value P-V4 tested, **2.66e-13**, was quoted from §1.-94's *failing rung* as "the measured
reachable floor". PASS 10's own 400 leg reaches **1.07e-16 of `max|endo|` — six orders below that
number**, because the §1.-94 scale-hygiene pass is exactly what changed it. ⚠ **A clause threshold
quoted from another pass's configuration inherits that configuration's staleness**; 3.76× was
never going to force an extra Newton step, so P-V4 held for a reason that says nothing about whether
the knob works.

## What is already ruled out and is not re-tested

PASS 10 measured and this pass does not revisit: Newton did **not** stall (`ok` true, `iter` 2);
the ∞-norm test **was** satisfied (9.574e-06 ≤ 1.018e-05); the fixed-point iteration **converged**
at both horizons (`d.fp` → 0 at 520, 8.206e-05 at 400); and the failure is under the **shipped**
convention, so it is not `res_carry`'s.

## The legs

Six, all `res_carry = 'none'`: `tolrel` ∈ {1e-12 (reproduction), 1e-14, 1e-16} × 2T ∈ {400, 520}.
**Both horizons, because `pf_solve_twin`'s own header states that a tightened value must apply to
every leg, control and shipped alike** — a value that fixes 520 and breaks 400 is not adoptable, and
that is a result this pass must be able to return.

## Predictions — stated before the run, with numbers

* **P-W0 — REPRODUCTION.** 520/1e-12 gives `relres` 8.622e-07 with worst `PE_MCE_AU_W` @Q520;
  400/1e-12 gives 6.621e-16. Both within a factor of 2. Without it nothing below is read.
* **P-W1 — ⭑ THE DECISIVE ONE: the knob DOES pay it.** At 2T = 520, `tolrel` = 1e-14 forces at least
  one more Newton iteration (`iter` ≥ 3, against 2 at default) and brings `relres` **below the 1e-10
  PF wall**. Quadratic convergence from `absres` 9.574e-06 puts the next iterate orders below, so
  the point prediction is `relres` ≤ 1e-11.
* **P-W2 — 1e-16 still converges at 520** (`ok` true, `iter` < 50). PASS 10's 400 leg demonstrates
  Newton reaching 1.07e-16 of `max|endo|`, so 1e-16 sits **at**, not below, the demonstrated floor.
  ⚠ If it does not converge, the usable range is bounded and this pass names the bound.
* **P-W3 — ADOPTION CONTROL.** At 2T = 400 every tested `tolrel` leaves `ok` true and `relres`
  within **10×** of 6.621e-16. A tightened stopping rule that breaks the shipped horizon cannot be
  adopted, and this is the leg that would show it.
* **P-W4 — the 400 achieved `absres` is INVARIANT to `tolrel`.** PASS 10 measured **1.164e-10 at
  both** 1e-12 and 2.66e-13. Predict the same 1.164e-10 at every value that converges: Newton lands
  at its own floor there and the wall is simply never binding.

## The rule

1. **P-W0 ∧ P-W1 ∧ P-W3** → **PAYABLE BY THE KNOB.** The Q520 wall is met by a stopping rule
   tightened to a value that also holds at 400, and **PASS 10's clause 2 is QUALIFIED** — it fired
   on a tightening value quoted from a configuration the §1.-94 hygiene pass superseded, not on a
   property of the harness. Name the **smallest tested `tolrel` that works at BOTH horizons**.
   ⚠ **A finding, not an adoption**: changing `TOL_REL` moves the stopping rule of every PF solve in
   the twin, so it is a re-pinning pass with rule N's kill clauses, its own pre-registration, and the
   shipped numbers re-published. **Not done here.**
2. **P-W0 ∧ ¬P-W1** → **PASS 10's clause 2 STANDS UNQUALIFIED.** Tightening does not reach the wall
   at 520 even at 1e-16, so the accuracy really is not available through a single ∞-norm scalar and
   a **per-equation** stopping rule is the answer §1.-95 said it was.
3. **P-W1 ∧ ¬P-W3** → **NOT ADOPTABLE.** The knob fixes 520 and breaks 400, which is the
   per-equation debt wearing different clothes: one scalar cannot serve two horizons. Report both
   sides; no recommendation.
4. **¬P-W0** → **VOID.**
5. **LEG FAILURE, and the distinction matters here.** A leg that **errors** is named `ERRORED` and
   never described as a value. A leg that **fails to converge** (`ok` false at a tight `tolrel`) is
   **a MEASUREMENT, not a failure** — it locates the floor and bounds the usable range, and is
   reported as such. Conflating the two would throw away the most informative outcome.

## ⚠ What no clause may do

**No clause widens the 1e-10 correctness wall**, and no clause changes `TOL_REL`'s default. This
pass can only establish *whether* a value exists and *which*; adopting one is a separate,
pre-registered re-pinning pass.

## Hard rules carried in

Production untouched and authoritative. Shipped convention throughout. `pf_resid_twin` and
`pf_solve_twin` untouched; `opt.tolrel` used at its documented purpose. No battery re-run, nothing
committed, WALL T7 untouched, the ⛔ `DECISION_RULE_H.md` clause 1 ruling still the principal's.
**A prediction here that turns out wrong is recorded in the SUCCESSOR rule, never edited in this
file.**
