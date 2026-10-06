# DECISION RULE P12 — PASS 12: BRACKET the stopping rule, and pick the value by a rule fixed BEFORE the run

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 009b4b95 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register §1.-111 → the live item of `research/sessions_archive/NEXT_SESSION_dd_twin_tolrel_repin.md` §2, step 2.
Probe `dd_twin/probes/pf_tolbracket_probe.m`, a fifth successor. **Report-only; `TOL_REL` NOT
changed in this pass; no battery re-run; the 1e-10 correctness wall untouched; nothing shipped.**

## Why a bracket, and why the selection rule must be written down first

PASS 11 measured `tolrel` = **1e-14** clearing the 1e-10 wall at **both** horizons (400: 4.926e-16;
520: 6.612e-16) and **1e-16 diverging at both**. Two values are not a bracket: **1e-13 and 1e-15 are
untested**, and the adoption question is not "does a value exist" but **"how much margin does the
adopted value have from the divergence boundary"** — because the battery has legs this pass does not
run, at other horizons and other scales, each with its own reachable floor.

⚠ **§1.-106's lesson applies directly**: *pick the parameter by a rule fixed BEFORE the run.* The
selection rule below is written before any number is seen.

## The legs

Four, all shipped convention (`res_carry='none'`): `tolrel` ∈ {1e-13, 1e-15} × 2T ∈ {400, 520}, plus
a fifth **reproduction** leg at 1e-14 / 520. PASS 11's 1e-12 and 1e-16 results are carried in as
literals for the bracket arithmetic and are not re-run.

## ⭑ THE SELECTION RULE, fixed before the run

Let **`t_div`** = the **largest** tested `tolrel` that **diverges** at either horizon (from PASS 11,
currently 1e-16; a divergence at 1e-15 would raise it).
Let a value **CLEAR** mean: `ok` true **and** `relres` < 1e-10 at **both** 2T = 400 and 2T = 520.

> **Adopt the LOOSEST tested value that CLEARS, provided it sits at least TWO ORDERS above `t_div`.
> If no clearing value has two orders of margin, ADOPT NOTHING.**

**Why loosest-that-clears, and not tightest.** `dynatol.f` is a **stopping** rule; correctness is
`d.relres` against the unchanged 1e-10 wall. Once correctness is met everywhere, a *looser* stopping
rule is strictly safer — it is further from the non-convergence boundary on the legs this pass does
not run. Tightening past what correctness requires buys nothing and spends margin.

**Why two orders.** One order is the resolution of this sweep itself; a margin equal to the
measurement grid is not a margin. Two orders is stated here as a **safety factor in the sense
`TOL_ULP` and `TOL_REL` are**, and it is not tuned to the answer because the answer is not yet known.

## Predictions — stated before the run, with numbers

* **P-X0 — REPRODUCTION.** This probe re-runs **1e-14 at 520** and must return `relres` 6.612e-16
  within a factor of 2, `ok` true. Without it the bracket is measured against a record the harness
  no longer reproduces.
* **P-X1 — 1e-13 CLEARS at both horizons.** The 520 failure at 1e-12 leaves `absres` 9.574e-06
  against a wall of 1.018e-05 — **94 % of budget** — so one order of tightening moves the wall to
  ~1.018e-06, below that iterate, forcing the next Newton step. Predict `relres` < 1e-10 at both and
  `iter` ≥ 3 at 520.
* **P-X2 — 1e-15 CLEARS at both horizons.** PASS 11's 400 leg reaches **1.07e-16 of `max|endo|`**,
  so 1e-15 is an order above the demonstrated floor. ⚠ If it diverges, `t_div` rises to 1e-15 and
  the selection rule can only adopt something at or above 1e-13.
* **P-X3 — the adopted value is 1e-13.** A direct consequence of P-X1 ∧ (`t_div` = 1e-16): loosest
  clearing, margin 10³. Stated so the selection rule's output is falsifiable and not chosen after
  the fact.

## The rule

1. **A value is selected** → record it, its margin, and the legs' numbers. ⚠ **Selection is not
   adoption**: PASS 13 must flip `TOL_REL`, run the battery and diff-read against the shipped record
   under the restated kill clauses below. **Nothing is flipped in PASS 12.**
2. **No clearing value has two orders of margin** → **ADOPT NOTHING.** The usable window is narrower
   than the safety factor requires, and §1.-95's **per-equation** stopping rule is the answer after
   all — for a measured reason rather than an architectural preference.
3. **¬P-X0** → **VOID.**
4. **LEG FAILURE vs DIVERGENCE — the distinction is load-bearing here.** A leg that **errors** is
   named `ERRORED` and never described as a value. A leg whose **ramp diverges** is a
   **MEASUREMENT**: it sets `t_div` and is the whole point of the pass.
5. **PREDICATE PROVENANCE — new at §1.-111, and this rule is the first to carry it.** Every
   predicate states what it ranges over and where its threshold came from: `CLEAR` ranges over **the
   two horizons tested**, not over the battery; `t_div` ranges over **all tested values including
   PASS 11's**; the two-order margin is **stated here, not imported**; the 1e-10 wall is **this
   harness's own**, unchanged.

## ⚠ Rule N's kill clauses do NOT import unchanged to a TOLERANCE change — restated here for PASS 13

Rule N's clause list was written for a **`res_carry`** flip, where the pinned staged-attribution
record *should* be invariant. Importing it wholesale to a **`TOL_REL`** change would repeat exactly
the §1.-111 error — a predicate carried in from another configuration. Restated:

* **Clauses 1, 2, 3, 4, 5, 7 CARRY OVER UNCHANGED** and are the right tests: a parity **sign** wall
  flipping; **PF phase-2 LEG C leaving 1e-3**; **`T_valid` below `T_ec`**; the **pilot gate** ceasing
  to read `ALL PASS`; any battery item **failing to solve** where it solves today; any `ALL PASS` /
  `ALL WALLS PASS` token ceasing.
* **Clause 6 CANNOT carry over.** It requires the pinned staged-attribution rows to be bit-identical,
  and those rows are **defined by the tolerance mode** — `TOL_REL` is the number that defines the
  `'relative'` row, so the pin is **expected** to move and clause 6 would auto-kill any change to it.
  §1.-95 met this exact problem when the units moved and answered it: **the dimensionless LEG C
  column is the part that crosses the change**; the abs-resid / wall / iter columns are labelled
  **not comparable**, with the pre-flip vintage cited. **Restated clause 6: PF phase-2's LEG C must
  stay within 5 % of its pre-flip value** (§1.-95's own band, quoted not invented).
* **New clause 8: the shipped exhibits' ECONOMICS must not move materially.** `pf_monetary_irf`'s
  relative walls are 1e-2; a stopping-rule change that moves a published IRF peak by more than that
  is a re-pinning obligation, not a free change, and must be disclosed with the number.

## Hard rules carried in

Production untouched and authoritative. Shipped convention throughout. `pf_resid_twin` and
`pf_solve_twin` **untouched in this pass** — `opt.tolrel` is used at its documented purpose and
`TOL_REL` is not edited. No battery re-run, nothing committed, WALL T7 untouched, the ⛔
`DECISION_RULE_H.md` clause 1 ruling still the principal's. **A prediction here that turns out wrong
is recorded in the SUCCESSOR rule, never edited in this file.**
