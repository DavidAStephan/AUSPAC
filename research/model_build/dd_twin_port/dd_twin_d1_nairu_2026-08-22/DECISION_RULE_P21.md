# DECISION RULE P21 — **ADOPT the per-equation stopping rule on the ramped path**, under the SHIPPED convention. Solver first.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 27185d18 (CLEAN) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

Register §1.-116 → the principal's *"keep working and implementing"* → course **(a)** of
`NEXT_SESSION_dd_twin_stopping_rule.md` §2, the **solver-first** staging I recommended in §3.
**This pass CHANGES A SHIPPED DEFAULT.** `res_carry` stays `'none'`; the convention is **not**
touched. One change: the stopping rule on the ramped path.

## §1 The design, and why it is `pf_solve_ramp` and not `pf_solve_twin`

`pf_solve_twin` has **16 direct call sites** across `pf_gates_twin`, `pf_e2_e3`, `pf_monetary_irf`
and `pf_solve_fp`. Changing its default would rewrite the stopping rule of every seed, every
negative control and every exhibit at once — the sprawl "one change at a time" exists to prevent,
and not cleanly revertable.

`pf_solve_ramp` has **three**: `pf_gates_twin` W1, and `pf_exhibit_setup` twice. **It also owns
every solve that failed** — `pf_phase2_probe`'s four full-configuration solves are `pf_solve_ramp`
calls, and it is the documented entry point (*"use `model/pf_solve_ramp.m` for any PF solve without
a warm guess"*). So the ramped path is both the object and the minimal cut.

## §2 ⭑ The rule adopted is "run until the per-equation residual STOPS IMPROVING" — no tolerance at all

P19/P20's prototype took a **target** (`pereq = 1e-10`). Shipping that would make the live path stop
at *merely inside the wall*: P20 measured `none`'s T = 400 solve landing at `relres` **1.515e-13**
under a 1e-10 target where the shipped ∞-norm rule reaches **4.423e-16**. **Giving up three orders of
accuracy to fix a different solve is not an improvement**, and it is the §1.-111 trade in a new
costume.

So the adopted rule is `pereq = 0` at **every** rung — run each rung to its **STALL**, i.e. its own
Newton fixed point — and let the caller's **unchanged 1e-10 correctness wall** be the only test.
**The live path then carries no stopping tolerance at all**: `dynatol.f` is held loose so it never
binds, and Newton runs until it stops improving.

⚠ **This is a prediction, not a certainty**: that a stall under `none` lands where the ∞-norm rule
lands today (~4e-16). It is P-GG2 and it is the first thing to disbelieve.

## §3 The change — one file

`dd_twin/model/pf_solve_ramp.m`: each rung solved by `pf_solve_pereq` with `pereq = 0`, `STALLED`
accepted as that rung's fixed point. **`opt.maxit`, if set, keeps the LEGACY path entirely** — a
single `pf_solve_twin` call with that budget — so every negative control that stops Newton short
fires exactly as it does today.

`pf_solve_twin.m` is **UNTOUCHED**; `TOL_REL` is **UNTOUCHED**; the 1e-10 wall is **UNTOUCHED**;
`twin_baseline.m` and `res_carry` are **UNTOUCHED**; no battery item is edited.

## §4 DEFINITIONS

**D-LEGFAIL** (rule P16 §2), **D-PEREQ** (rule P19 §4) carry over — **referred to, not restated.**
**P-TOKENS** (rule P16 §2) is the eleven-token list, unchanged.

**D-LEGC-DIM** — the **dimensionless LEG C column** of `pf_phase2_report.txt`'s staged-attribution
table: `9.739 / 9.739 / 9.739 / 9.711 / 9.840 e-03`. This is **§1.-112's own device**, adopted here
for **the same reason it was adopted there** and stated with its warrant rather than imported: a
stopping-rule change **redefines** the residual/wall/iter columns of that pinned record, so those
cannot be gated on, while the dimensionless column **crosses** the change.

## §5 Predicate provenance

| threshold | source | measured in THIS configuration? |
|---|---|---|
| correctness wall **1e-10** | §1.-81 | ✅ configuration-free, and it becomes the ONLY test on the ramped path |
| LEG C **1.177e-04**, wall 1e-3 | PASS 16's K0 reproduction control | ✅ measured under `none` this session |
| D-LEGC-DIM row values | §1.-112 PASS 13 | ⚠ measured under the ∞-norm rule at `TOL_REL` = 1e-13. The pinned leg is **trend-OFF and `res_carry`-pinned**, but it is **NOT** stopping-rule-pinned — it reaches `pf_solve_ramp` like everything else, so it **is** exposed to this change. That is exactly why the dimensionless column, not the residual columns, is the gate. |
| eight twin-PF peaks, 1e-2 relative | `pf_monetary_irf` | ✅ pre-flip values re-measured this session (PASS 16 K0) |
| `T_ec` = 346 | mining EC 0.034715 | ✅ unaffected by a stopping rule |
| `none` stall ≈ **4e-16** | ⚠ **NOWHERE** | ⚠⚠ **UNMEASURED — this is P-GG2, the pass's own load-bearing guess.** P20 measured only the 1e-10-target variant (1.515e-13). |

## §6 KILL clauses — rule N's, **RESTATED** for a stopping-rule change

**KILL and revert the file AND every report (`git checkout --`, bit-for-bit) if ANY of:**

1. a parity **sign** wall that reads `true` today reads `false`;
2. **PF phase-2 LEG C leaves 1e-3**;
3. **`T_valid` falls below `T_ec` = 346**;
4. the **pilot gate** stops reading `PILOT GATE: ALL PASS`;
5. any battery item **fails to solve** where it solves today (D-LEGFAIL, each named);
6. **RESTATED** (N's clause 6 cannot import — §4): **D-LEGC-DIM is not identical in all five rows**,
   with the residual / wall / iter columns disclosed as **not comparable** and the pre-change vintage
   cited;
7. any token reading `ALL PASS` / `ALL WALLS PASS` today stops doing so;
8. any of the eight twin-PF peaks moves by more than **1e-2 relative**. ⚠ Unlike a convention change,
   a stopping-rule change has **no licence** to move them: it changes *where Newton lands*, not
   *what the model says*. A move is a **kill**, not a publication obligation;
9. **NEW** — any **negative control** that fires today stops firing (`pf_phase2` maxit-3,
   `pf_monetary_irf` maxit-3, `pf_e2_e3` maxit-3, `pf_gates_twin`'s exhibit controls). The legacy
   `opt.maxit` path exists precisely to preserve these, and clause 9 is what checks it did;
10. **NEW** — any solve's achieved `relres` is **worse than its pre-change value by more than one
    order of magnitude**. This is the accuracy-give-up guard §2 exists for; a looser answer that
    still clears 1e-10 is exactly the failure mode a token-only check would miss.

## §7 Predictions — stated before the run, never edited after

* **P-GG1** every **P-TOKENS** entry unchanged, and **LEG C within 5 %** of 1.177e-04.
* **P-GG2** ⭑ the load-bearing one: under `none`, ramped solves **stall at essentially the shipped
  accuracy** — achieved `relres` within **one order** of today's (clause 10's object). If they stall
  three orders looser (the 1.515e-13 P20 measured under a 1e-10 target), §2's design is wrong and
  clause 10 fires.
* **P-GG3** the eight twin-PF peaks are **bit-identical** — not merely inside 1e-2. §1.-112's
  tolerance change left them bit-identical and a stopping rule should too.
* **P-GG4** **D-LEGC-DIM identical in all five rows**; the residual/wall/iter columns **do** move,
  and that is expected, disclosed and not a kill.
* **P-GG5** every negative control still fires (clause 9).
* **P-GG6** at least one solve is **numerically TIGHTER** than pre-change — otherwise the change did
  nothing on the shipped convention and its whole warrant is what it unblocks. ⚠ That would **not**
  be a kill; it would be a disclosure that the pass is a no-op under `none`, which §3 of the driver
  already said was possible and called a strong pass rather than a weak one.

## §8 The rule

1. **No clause fires** → the per-equation rule is **ADOPTED on the ramped path** under the shipped
   convention, published with the before/after. The convention flip then becomes a **separate,
   single-change successor** on a solver already battery-proven.
2. **Any clause fires** → revert bit-for-bit. The finding (§1.-116: the debt is payable) stands
   intact; what fails is this staging of it.
3. **P-GG2 fails alone** (accuracy given up, everything else clean) → the design in §2 is wrong,
   not the instrument. Revert, and the successor tests a *tightened target* instead of run-to-stall.

## §9 Hard rules carried in

Production untouched and authoritative. **One change**: `pf_solve_ramp.m`, nothing else.
`res_carry`/`res_window`/`TOL_REL`/the 1e-10 wall all untouched. A **reproduction control is not
re-run** — PASS 16's K0 established this session that the committed record reproduces, and the tree
is clean at `27185d18`. Judged by report **tokens**. Nothing committed until the verdict is in.
