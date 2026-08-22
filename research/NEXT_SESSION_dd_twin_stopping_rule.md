# ⛔ DECISION MEMO — §1.-95's debt is **measured payable** and the prototype delivers the ruled convention. The question is now **adoption and staging**.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: a98d2179 (dirty — §1.-115, §1.-116) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

**How to invoke:** *"read and implement research/NEXT_SESSION_dd_twin_stopping_rule.md"*.
Supersedes `NEXT_SESSION_dd_twin_convention_ruling.md`. Standing driver:
`research/NEXT_SESSION_dd_twin_roadmap.md` (ledger current as of §1.-116).

**Read first:** register **§1.-116**, then §1.-115, and §1.-95 (which named the debt);
`research/dd_twin_d1_nairu_2026-08-22/FINDINGS_{P20,P19,P18,P16}.md`; rules
`DECISION_RULE_{P16..P20}.md`; `dd_twin/README.md` (the two newest trap blocks are this chain's).
Reports: `dd_twin/probes/pf_pereq2_probe_report.txt`, `pf_pereq_probe_report.txt`,
`pf_convention_solve_probe_report.txt`, `pf_convention_window_probe_report.txt`,
`pf_hostsreal_window_probe_report.txt`.

⚠ **The tree is dirty and NOTHING IS ADOPTED.** `res_carry='none'`, `res_window=1`,
`TOL_REL=1e-13` are all as they were; all eleven battery reports are the committed pre-flip record;
`pf_solve_twin.m`, `pf_solve_ramp.m` and every battery item are **untouched**. The new files
`dd_twin/model/pf_solve_pereq.m` and `pf_solve_ramp_pereq.m` are called by **two probes and nothing
else**.

---

## §1 Where this stands

You ruled course **(a)** — `hosts`/12 ships. The flip was executed and **killed at K5** (§1.-115):
the **shocked** PF solves stalled, at `relres` **1.346e-11 — inside the 1e-10 correctness wall** —
because `absres` could not meet an ∞-norm `dynatol.f`. `hosts_real` then closed on the **same**
obstruction (§1.-116), with the same stalling equation, **even though it drops `res_AU_PQ`**.

**The obstruction was never the economics or the convention. It was the stopping rule** —
§1.-95's debt, recorded twenty passes ago as *"named, not fixed"*.

**It is now measured payable.** A prototype per-equation rule — run Dynare's Newton in bursts, apply
`d.relres` (the correctness test, which already existed) between them:

| `hosts`/12 solve | ∞-norm rule | per-equation prototype |
|---|---|---|
| T=200 no shock | CONVERGED 4.417e-16 | **CONVERGED** 4.417e-16 |
| T=200 **shocked** — *the kill* | **NON-CONVERGED** | **CONVERGED** 5.528e-16 |
| T=400 no shock | CONVERGED 5.641e-13 | **CONVERGED** 5.641e-13 |
| T=400 shocked | **NON-CONVERGED** | **CONVERGED** 5.720e-13 |
| **LEG C** | **NaN** | **7.539e-05** ✅ |

**LEG C 7.539e-05 is §1.-107 PASS 4's exact value**, recovered under a different stopping rule at a
different tolerance — and the shipped `none` control moves **0.00 %**. That is the test a
stopping-rule change has to pass: it changes *where Newton lands*, not *what the model says*.

## §2 ⛔ The question

**Adopt the per-equation stopping rule?** And if so, **in what order**, because this is **two
defaults** — the solver *and* the convention — and "one change at a time" is a hard rule.

**(a) Solver first, under `none`.** Adopt the per-equation rule as the twin's PF stopping rule with
the shipped convention unchanged, run the full battery, publish. Then the convention flip is a
*second*, separate pass on a solver already proven across the battery.
⭑ Honours one-change-at-a-time exactly. ⚠ The solver change has **no motivation visible in the
battery** under `none` — everything already passes there, and the 0.00 % LEG C move means the pass
would look like a no-op. Its warrant lives entirely in what it *unblocks*, which is a legitimate
warrant but must be stated as such.

**(b) Both together, as one convention+solver pass.** The two are only interesting jointly.
⚠ Breaks one-change-at-a-time, and if the battery fails you cannot attribute it. **Not recommended.**

**(c) Neither — take course (c) and disclose.** The twin's headline projection keeps a **+6 %
output gap known to be a projection artefact**. Zero risk, and the fallback that has been available
since §1.-105.

## §3 ⚠ My recommendation — **(a), solver first under `none`**

It is the only option that keeps one-change-at-a-time, it makes the solver change auditable on a
configuration where every answer is already known (a 0.00 % LEG C move is a *strong* pass, not a
weak one), and it leaves the convention flip as a clean single-change successor with the obstruction
already removed.

⚠ **My record in this chain, stated plainly.** Refuted: the wage Phillips slack leg (on sign, by my
own control), the normalisation-artefact reading, D3, LEG-B-won't-yield-to-tolerance, the imposed
`PESTAR`, `D-FLOOR`'s construction, `P-EE1`, `P-EE4`, `P-EE5`. Held: §0.2 and §0.3's
predicate-provenance corrections made *before* a run, P-CC2 (starred), and P-FF1…P-FF5 (five of
five). **The measurements have held throughout; my mechanistic priors have improved but are not the
reason to believe any of this.**

## §4 If the ruling is (a) or (b) — what the pass must carry

⚠⚠ **Rule N's clause 6 CANNOT import.** A stopping-rule change **redefines** the staged-attribution
rows, exactly as §1.-112's tolerance change did. §1.-112's answer is the device that transfers: the
**dimensionless LEG C column** is the part of that pinned record that crosses the change, and it is
what the restated clause must gate on.

Then, as always: a **reproduction** clause (K0 earned its cost at §1.-115 and would again); an
explicit **leg-failure** clause (D-LEGFAIL, referred to, not restated); **predicate provenance** —
what each predicate ranges over, where its threshold came from, and that it was measured in THIS
configuration; **define each predicate once**; and — §1.-115's own addition — **state which OBJECTS
the predicate ranges over, not only which parameter values.**

Then the **full** battery in ladder order, diff-read against a git-clean record, and either adopt
with the business-investment IRF re-published (**14.9 %**, measured at `res_window` = 12 — *not* the
23.3 % that circulated, which was window 1) or **revert bit-for-bit**.

## §5 What is UNMEASURED, recorded as such

* **The full battery under a per-equation rule.** Eleven tokens, `T_valid`, the eight twin-PF IRF
  peaks, the pilot gate, the parity sign walls — none has been through it. LEG C alone is not the
  battery, which is precisely §1.-115's lesson.
* **`hosts_real` under the new rule.** Its `PESTAR` obstruction (2.204e-10) is untested there and
  **course (b) is not reopened** by anything in §1.-116.
* **Whether the per-equation rule makes `TOL_REL` moot.** If correctness is enforced directly, the
  §1.-112 re-pin and its [1e-12, 1e-14] window may stop mattering. Untested, and a real
  simplification if true.
* **The stall detector is a heuristic** (relative move in `relres` below 1e-3 over a burst), not a
  proof the iterate is at a fixed point. It is load-bearing for `mid_pereq = 0`.
* `outer_max` = 60 throughout; every NON-CONVERGED verdict is relative to that budget.

## §6 Standing traps and hard rules

See `dd_twin/README.md`. Load-bearing here: judge by report **tokens**, never exit codes — and note
that a shell `&&` chain that short-circuits leaves **no report at all** while the task still reports
success (hit this session); never `run()` twin scripts — call BY NAME with CWD = `dd_twin/model/`;
**`dynatol.f` is a STOPPING rule and `d.relres` the CORRECTNESS test** — the whole of §1 turns on it;
**a stalled Newton can be a finished, correct solve** — print `relres` beside `ok` before calling
anything a failure; print `d.ok`/`d.iter`/`d.tolf`/`d.absres`/`d.fp` **for every solve an item needs,
not only the one that has failed before**; **copy a convention's REASON, not just its shape**
(`pf_solve_ramp`'s final-rung-only rule); **a negative control must reach its object**; write each
pass as a **successor probe with its own report**; a pre-registered clause that turns out wrong is
recorded in its SUCCESSOR, never edited in place; a prediction that cannot be tested is recorded
`UNMEASURED`, never as false.

Hard rules unchanged: production untouched and authoritative until cutover; R6 — a PF path certifies
EXISTENCE only; never commit/push/branch/stash unless asked; **one change at a time**; comparator
bands WARN, gate walls BLOCK; never impose against a significant estimate. Register entry per
session, memory updated, roadmap ledger updated.
