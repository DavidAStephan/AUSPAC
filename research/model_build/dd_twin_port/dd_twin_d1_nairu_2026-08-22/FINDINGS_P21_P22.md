# FINDINGS P21 + P22 — ⭑⭑⭑ the per-equation stopping rule is **ADOPTED on the ramped path**. Killed once by its own inner wall, then clean.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 27185d18 (dirty — §1.-117) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

Rules `DECISION_RULE_P21.md` / `DECISION_RULE_P22.md` (pre-registered, neither edited after).
Register §1.-117. **Live change: `dd_twin/model/pf_solve_ramp.m` + `pf_solve_pereq.m`.**
`res_carry` stays `'none'`; the convention is **not** touched. `pf_solve_twin.m`, `TOL_REL`, the
1e-10 wall and every battery item are untouched.

## §1 PASS 21 — a near-miss, killed by the one clause written to catch it

The per-equation rule was adopted on the ramped path (three call sites, not `pf_solve_twin`'s
sixteen — §1 of rule P21). **Ten of eleven items came back with every token unchanged**, the eight
twin-PF peaks and the staged-attribution rows **bit-identical**, LEG C **1.177e-04**, `T_valid` 520,
every negative control still firing, and the extended horizon ladder keeping **every rung** (where
§1.-112's tolerance re-pin had cost one). Several solves got *tighter*.

⛔ **And `rb3a_probe`'s K3 seed went `relres` 9.871e-16 → 7.279e-13 — 738×, nearly three orders
looser.** It still cleared the 1e-10 wall by 137×. **Clause 10 fired. Reverted bit-for-bit.**

⭑ **Eleven green tokens would have shipped that invisibly.** Clause 10 — *"any solve's achieved
`relres` worse than its pre-change value by more than one order"* — was written for exactly this and
is the only thing that caught it.

## §2 The mechanism: a wall you set loose so it "won't matter" still decides when the solver stops

`pf_solve_pereq` set a **deliberately loose** inner `tolrel` (1e-11) so Dynare's ∞-norm test would
"never bind inside a burst". **That reasoning was wrong.** Held loose, `dynatol.f` binds as the
burst's *stopping point*: once the iterate is inside it, `sim1` returns **without taking a Newton
step**, the outer loop sees `relres` unchanged, and the stall detector fires — three orders short of
the achievable floor. K3 stopped at 5 bursts with `absres` **1.519e-07** inside an inner `dynatol.f`
of **2.087e-06**.

⚠⚠⚠ **Third instance in this chain of a device meant to remove a wall's influence re-creating it
somewhere else** — §1.-111 (a loose wall stops Newton early), §1.-116 PASS 19 (a per-rung target
degrades the warm start), and here (a loose *inner* wall becomes the floor). **Standing lesson: a
wall you set loose so it won't matter still matters — it decides when the solver stops trying.**

## §3 PASS 22 — the fix, and the battery is clean

The inner wall goes **as tight as the harness allows** — `tolrel` = **1e-15**, chosen because
§1.-112 measured it *failing* as a stopping rule, which is exactly the property wanted: it must
**never** be satisfied, so Dynare always takes its step and the outer per-equation test is the only
thing that can stop the loop. Set unconditionally, so a caller's own `tolrel` cannot re-loosen it.

**Leg A, before committing a battery to it**: `rb3a_probe` K3 returns to `relres` **9.871e-16 on
`AU_I10Y_GAP @Q295` — bit-identical to the pre-change record**, `absres` 2.910e-11 identical too.

**The battery, all eleven items re-run with fresh stamps:**

| | result |
|---|---|
| **eleven tokens** | **all unchanged** |
| **non-stamp changed lines** | **0 in 8 of 11 reports** |
| `pf_phase0` | 2 lines — a wall-clock timing |
| `pf_phase2` | 6 lines — `dynatol.f` and `iter` only; **every residual bit-identical** (`absres` 1.164e-10, 3.638e-12, worst `AU_KB @ Q98`, all identical) |
| `rb3a_probe` | 6 lines — same shape; `relres` 9.871e-16 / 6.263e-16 all bit-identical |
| **LEG C** | **1.177e-04**, bit-identical |
| **eight twin-PF peaks** | **bit-identical** |
| **staged-attribution rows** | **bit-identical** |
| `T_valid` | 520 ≥ `T_ec` 346 |
| **negative controls** | all still fire |

**No kill clause fires. Rule P22 clause 1: ADOPTED.**

## §4 Predictions scored

| | outcome |
|---|---|
| **P-HH1** ⭑ K3 returns to within one order, burst count rises | **HOLDS, and better** — **bit-identical**, not merely within one order |
| **P-HH2** solves already at ~4e-16 stay there | **HOLDS** |
| **P-HH3** tokens / LEG C / peaks / staged rows / `T_valid` / controls all hold | **HOLDS** |
| **P-HH4** at least one solve **tighter** than HEAD | ⚠ **REFUTED** — nothing is tighter; **everything is bit-identical**. Under P21 (loose inner wall) `pf_e2_e3` TR/E2 *were* tighter, and that was an artefact of *where the loose wall stopped Newton*, not an improvement. Bit-identity is the better outcome and the prediction was simply wrong about which one to expect. |
| **P-HH5** the battery is **slower** | ⚠ **REFUTED** — PF half **49 s** against HEAD's **59 s**; gate+parity 23 s against 39 s. No measurable cost. The per-burst `perfect_foresight_setup` overhead is small next to the solve, which I had assumed without measuring. |

**⇒ P21/P22 also make the pass a complete NO-OP under `none`** — which rule P21 §7 (P-GG6) and the
driver's §3 both anticipated and called **a strong pass, not a weak one**. Its entire warrant is
what it unblocks.

## §5 What is now true, and what is next

1. **The twin's ramped PF path has no stopping tolerance.** Each rung runs until its per-equation
   residual stops improving, and the caller's unchanged **1e-10** wall is the only test.
2. **§1.-95's debt — "named, not fixed" since twenty passes ago — is PAID** on the path that owns
   every solve that failed. `pf_solve_twin`'s sixteen direct call sites (seeds, negative controls,
   exhibit legs) deliberately keep the ∞-norm rule; extending to them is a separate question nobody
   has needed to ask.
3. ⛔ **The convention flip is now a clean single-change successor**: `res_carry` `'none'` → `'hosts'`,
   `res_window` 1 → 12, on a solver that has been through the full battery. §1.-116 measured all four
   `hosts` solves converging under this rule with LEG C **7.539e-05**.

## §6 Stated limits

* **Scoped to the ramped path.** `pf_solve_twin`'s 16 direct call sites keep the ∞-norm rule; the
  battery passes with the two rules coexisting, which is a fact about this battery, not a proof that
  the mixture is harmless everywhere.
* The stall detector is a **heuristic** (relative move in `relres` below 1e-3 over a burst), not a
  proof the iterate is at a fixed point. It is load-bearing.
* `outer_max` = 60 per rung; any NON-CONVERGED verdict is relative to that budget.
* `opt.maxit` deliberately routes to the **legacy** single-call path, which is what preserves every
  negative control. That means controls are **not** exercised under the new rule — by design, and
  it is a gap in coverage rather than a hidden pass.
* Timings are single-run wall clock on one machine, not a benchmark.
