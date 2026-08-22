# FINDINGS P19 — **§1.-95's debt is PAYABLE.** The per-equation stopping rule converges where the ∞-norm one stalled.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: a98d2179 (dirty — §1.-115) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

Rule `DECISION_RULE_P19.md` (pre-registered, **not edited after**). Successor rule
`DECISION_RULE_P20.md`. New prototype files `dd_twin/model/pf_solve_pereq.m`,
`pf_solve_ramp_pereq.m`; probe `dd_twin/probes/pf_pereq_probe.m`.
⚠⚠ **PROTOTYPE — nothing in the battery calls the new solver.** `pf_solve_twin.m`,
`pf_solve_ramp.m` and every battery item are untouched. No default moved, nothing adopted.

## §1 The headline

**LEG C: the per-equation rule CONVERGED in 3 outer bursts at `relres` 1.346e-11**, on the exact
solve where the ∞-norm rule ran **201 iterations and declared failure**. **P-EE3 holds.**

**LEG F: under `res_carry='none'` it changes nothing** — all four solves converge and LEG C reads
**1.177e-04, a 0.00 % move** from the shipped value. **P-EE6 holds.** A stopping rule should change
*where Newton lands*, not *what the model says*, and it does not.

## §2 ⚠⚠⚠ LEG A refuted P-EE1 — and the predicate was built so a real floor could not satisfy it

The stalling solve, run at `maxit` = 1, 2, 4, 8, 16, 32, 64, 128, 201:

| `maxit` | `absres` | `relres` | worst |
|---|---|---|---|
| 1 | 6.888e-02 | 1.171e-02 | `AU_PIW_GAP` @Q51 |
| 2 | 2.041e-05 | 1.180e-06 | `AU_PQ_O` @Q100 |
| **4 → 201** | **2.047e-09** | **1.346e-11** | `AU_PQ_O` @Q100 |

**The iterate stops moving entirely at iteration 4** and 197 further iterations change nothing —
`absres` and `relres` both flat to 0.00 %. So the solve is **finished, and correct** (`relres`
1.346e-11 is inside the 1e-10 wall) at iteration 4, and Dynare spends 197 more iterations refusing
to say so because its ∞-norm test cannot be met at that fixed point.

**D-FLOOR was defined as "`absres` flat WHILE `relres` still moving", and it returned `false`.**
⚠⚠⚠ **At a Newton fixed point BOTH are flat by construction — so D-FLOOR could only ever have been
satisfied by a *slowly descending* sequence, which is the opposite of the floor it was named to
detect.** That is the §1.-111 pattern for the seventh time, and this instance is in a predicate
**I wrote in this session's own rule**. The rule is **not edited**; the defect is recorded here.

⚠ **The probe's own auto-generated adjudication is therefore wrong and is superseded by leg C.** It
printed *"BOTH are flat — that is a STALL of the Newton itself... it would make the per-equation
rule the WRONG instrument."* Leg C then converged. The substance is the opposite of that text: the
Newton reaching a fixed point at `relres` 1.346e-11 is **exactly** the case a per-equation rule is
for — the answer is right and only the ∞-norm test disagrees.

## §3 LEG B — the design is implementable

`perfect_foresight_solver` returns the **updated** path when it stops at `maxit`:
burst 1 moves `max|Δendo|` = 3.455e+02, burst 2 moves 1.962e+00. **P-EE2 holds**, so legs C–F are
live rather than void.

## §4 LEG E — P-EE5 REFUTED, and the successor names why

All four solves under `hosts`/12 via the per-equation rule:

| solve | D-PEREQ | `relres` | |
|---|---|---|---|
| T=200 no shock | **CONVERGED** | 4.417e-16 | ✅ |
| T=200 **shocked** | **CONVERGED** | 5.528e-16 | ⭑ **the solve that killed the ruled flip** |
| T=400 no shock | **STALLED** at rung T=250 | 2.357e-10 | ⚠ `AU_PQ_O` @Q233 |
| T=400 shocked | **STALLED** at rung T=250 | 2.381e-10 | ⚠ `AU_PQ_O` @Q234 |

⇒ LEG C = NaN. **Rule P19 clause 4: the rule fixes the leg but not the item.**

⚠⚠ **And the T=400 solves are WORSE than under the ∞-norm rule**, which reached 5.641e-13 there.
The diagnosis — pre-registered as `DECISION_RULE_P20.md` before any re-run — is that this is the
**prototype's own defect**: `pf_solve_ramp_pereq` applied the 1e-10 target at **every** rung, so each
intermediate rung stopped as soon as it was merely good enough and handed the next one a **worse
warm start**. `pf_solve_ramp` already knew not to do this — it applies `opt.maxit` to the **final
rung only**. My copy carried that convention for `outer_max` and **not** for the target.

**That is §1.-111's mechanism running backwards** — *a better warm start under a loose wall gives a
worse answer* becomes *a looser per-rung target gives a worse warm start* — in code written one pass
earlier.

## §5 P-EE4 refuted as stated; the control fired by a different named mode

The negative control (target 1e-30) returned **STALLED at outer 6**, not **NON-CONVERGED**. It did
fail visibly, which is what a control is for, but by a different D-PEREQ mode than predicted —
**the taxonomy is what made the distinction visible**, and that is the argument for having it.

⚠ **A worse defect in that control, found on re-reading**: it applied 1e-30 at *every* rung, so it
died at the **first** rung (T = 50, `relres` 6.509e-14) and **never reached the final-rung path it
was meant to control**. Restated in rule P20 as P-FF5, with the restatement's own failure mode
printed if it happens again.

## §6 Predictions scored

| | outcome |
|---|---|
| **P-EE1** ⭑ leg A shows D-FLOOR | **REFUTED — on the predicate's construction** (§2). The substance (an iterate at its fixed point, correct but inadmissible to the ∞-norm test) is confirmed; the predicate could not express it. |
| **P-EE2** the iterate advances | **HOLDS** — 3.455e+02 then 1.962e+00 |
| **P-EE3** leg C converges | **HOLDS** — 3 outer bursts, `relres` 1.346e-11 |
| **P-EE4** leg D NON-CONVERGED | **REFUTED as stated** — returned **STALLED**; and the control never reached its object (§5) |
| **P-EE5** leg E gives finite LEG C < 1e-3 | **REFUTED** — T=400 pair stalls at rung T=250 (§4) |
| **P-EE6** `none` LEG C within 5 % | **HOLDS** — **0.00 %** |

## §7 What is settled

1. **§1.-95's debt is payable in principle and the instrument works**: on the solve that killed the
   ruled convention, a per-equation stopping rule converges in 3 bursts where the ∞-norm rule fails
   at 201 iterations.
2. **It is safe where the old rule worked**: `none`'s LEG C is bit-identical.
3. **It does not yet deliver the item**, and the reason is named and pre-registered rather than
   guessed at — rule P20.
4. ⛔ **Nothing is adopted.** Adoption means replacing the stopping rule of *every* PF solve in the
   twin: a re-pinning pass with rule N's clauses **restated** (clause 6 cannot import — a
   stopping-rule change *redefines* the staged-attribution rows exactly as §1.-112's did), its own
   pre-registration, a visibly-failing negative control, and the shipped numbers re-published.

## §8 ⚠ A defect in this pass's own instrument, disclosed

**`pf_pereq_probe_report.txt` carries NO VERDICT TOKEN.** Its last line is a stated limit, not a
`PF ... : <verdict>` line. Every other probe in this chain ends in one, and "judge by the report
token, never the exit code" is a standing trap — a report without a token cannot be judged that way
at all. The verdict for this pass is **rule P19 clause 4** (P-EE3 held, P-EE5 failed) and it lives
**here**, in the memo, rather than in the artefact.

⚠ It is **not** retro-fitted: adding a token to `pf_pereq_probe.m` now would leave the committed
report and the script disagreeing, which is the staleness class this repo calls its dominant failure
mode. The successor `pf_pereq2_probe.m` **does** emit one
(`PF PER-EQ PROBE 2: MEASURED — CLAUSE 1, ...`), and any future probe in this family must.
