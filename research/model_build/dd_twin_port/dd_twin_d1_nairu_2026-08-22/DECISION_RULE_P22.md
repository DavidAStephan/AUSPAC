# DECISION RULE P22 — the adopted rule's OWN defect: a loose inner wall becomes the floor. Tighten it and re-run.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 27185d18 (clean; P21 REVERTED) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

Register §1.-117. Successor to `DECISION_RULE_P21.md`, whose **clause 10 fired**. ⚠⚠ Same scope as
P21: **one file**, `dd_twin/model/pf_solve_ramp.m` (plus the inner-wall line in
`pf_solve_pereq.m`), the shipped convention untouched, `pf_solve_twin.m` and its 16 direct call
sites untouched, the 1e-10 wall untouched.

## §1 What P21 measured — a near-miss, killed by the one clause written to catch it

P21 adopted the per-equation rule on the ramped path. **Ten of the eleven battery items came back
with 0–4 non-stamp changed lines and every token unchanged**; the eight twin-PF peaks and the
staged-attribution rows were **bit-identical**; LEG C **1.177e-04**; `T_valid` 520; every negative
control still fired; the extended horizon ladder kept **every rung** (§1.-112's tolerance re-pin, by
contrast, cost one). Several solves got **tighter** (`pf_e2_e3` TR 5.34e-16 → 4.43e-16, E2 5.18e-16
→ 4.36e-16; phase-2's live seed 5.737e-16 → 4.384e-16).

⛔ **And `rb3a_probe`'s K3 seed went `relres` 9.871e-16 → 7.279e-13 — 738×, nearly three orders
looser.** It still clears the 1e-10 wall by 137×, **which is exactly why clause 10 exists**: eleven
green tokens would have shipped it invisibly.

## §2 The mechanism — `[inferred]`, and leg A tests it before anything is changed

`pf_solve_pereq` sets a **deliberately loose** inner `tolrel` (1e-11) so that Dynare's ∞-norm test
"never binds inside a burst". **That reasoning is wrong.** Held loose, `dynatol.f` binds as the
burst's *stopping* point: once the iterate is inside it, `sim1` returns **without taking a Newton
step**, the outer loop sees `relres` unchanged, and the **stall detector fires** — at a point three
orders short of the achievable floor.

The printed numbers are consistent with exactly that: K3 stops at **5 bursts** (was 7 Dynare
iterations) with `absres` **1.519e-07** against an inner `dynatol.f` of **2.087e-06** — *inside it* —
and `pereq = 0` means the loop can only have exited by **STALL**.

⚠⚠⚠ **This is §1.-111's pattern inside the adopted code, and it is the third time in this chain that
a device intended to remove a wall's influence re-created it somewhere else** (§1.-111: a loose wall
stops Newton early; §1.-116 PASS 19: a per-rung target degrades the warm start; here: a loose *inner*
wall becomes the floor). **A wall you set loose so it "won't matter" still matters — it decides when
the solver stops trying.**

## §3 The change

`pf_solve_pereq`'s inner wall goes **as tight as the harness allows** rather than loose, so Dynare
**always takes its Newton step** and the outer per-equation test is the only thing that can stop the
loop. §1.-112 measured the reachable floor: `tolrel` = 1e-15 fails at 400 and 1e-16 diverges, so the
inner value is set to **1e-15** — deliberately *below* the usable stopping-rule window, because here
it must **never** be satisfied, which is the opposite of what that window was selecting for.

⚠ **A tighter inner wall cannot make Dynare do more than `inner` (= 1) iteration per burst**, so it
cannot cause non-convergence by itself; it can only stop Dynare from *skipping* the step.

## §4 Predictions — stated before the run, never edited after

* **P-HH1** ⭑ leg A: with the tight inner wall, `rb3a_probe` K3's `relres` returns to within **one
  order** of 9.871e-16 (clause 10's band), and its burst count **rises** above 5 — the iterate was
  being stopped, not converging.
* **P-HH2** every solve that was already at ~4e-16 under P21 **stays there** — the tight inner wall
  changes *when Dynare declines to step*, not where the fixed point is.
* **P-HH3** no battery token changes, LEG C stays **1.177e-04**, the eight twin-PF peaks stay
  **bit-identical**, the staged rows stay bit-identical, `T_valid` stays 520, every negative control
  still fires. ⚠ These all held under P21 and the change is strictly *more* iteration, so a break
  here would mean the mechanism in §2 is wrong.
* **P-HH4** at least one solve is **tighter** than the pre-change (HEAD) record — P21 already
  delivered this (`pf_e2_e3` TR/E2, phase-2's seed) and the tighter inner wall should not remove it.
* **P-HH5** ⚠ the battery is **slower** than HEAD. Each burst is a full
  `perfect_foresight_setup` + solver call, so the per-equation path pays setup overhead per Newton
  step. **No factor is predicted** — it is measured and disclosed, and if it is large enough to
  matter that is a cost the principal weighs, not a kill.

## §5 KILL clauses

**Rule P21 §6's ten clauses carry over VERBATIM** — referred to, not restated — with clause 10 the
one that fired and the one this pass exists to clear.

**Plus K11 (new):** if the fix makes any solve **NON-CONVERGED or DIVERGED** where P21 or HEAD had it
converging, revert — a tighter inner wall that costs a solve is worse than the looseness it fixes.

## §6 The rule

1. **No clause fires** → the per-equation rule is **ADOPTED on the ramped path**, published with the
   full before/after, and the convention flip becomes a separate single-change successor.
2. **Clause 10 fires again** → the design cannot express "always take the step" through this
   interface; the debt needs an instrument inside `sim1`, not around it. Report and stop.
3. **Any other clause fires** → revert bit-for-bit; §1.-116's finding (the debt is payable) stands.

## §7 Hard rules carried in

Production untouched. One change. `res_carry`/`res_window`/`TOL_REL`/the 1e-10 wall untouched.
Judged by report **tokens** — and by clause 10, because tokens alone would have shipped P21.
Nothing committed until the verdict is in.
