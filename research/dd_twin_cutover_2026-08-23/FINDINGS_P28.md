# FINDINGS P28 — the coexisting stopping rules, measured

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 2a1429b3 + working tree | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

Rule `DECISION_RULE_P28.md`, pre-registered, **not edited after the run**. Driver §3(2) and
§3(3). Register §1.-122. Report `dd_twin/probes/pf_coexist_probe_report.txt`.

---

## §1 THE ANSWER, IN THREE FACTS

**Driver §3(2) — is the mixture harmless, and can `TOL_REL` be retired?**

| | measured |
|---|---|
| **1. Is the ∞-norm wall binding anywhere live?** | **NO — 0 of 4.** `absres/dynatol.f` = 0.001 / 0.003 / 0.002 / 0.011. Newton overshoots the wall by **100–1000×** and lands at its own floor. **`TOL_REL` determines no shipped number on these solves.** |
| **2. Does the per-equation rule move them?** | **NO — factor exactly 1.000 on all four.** 5.026e-15 / 4.609e-16 / 1.827e-14 / 1.009e-12, bit-identical. CLAUSE 10 clean. |
| **3. So extending is free?** | ⛔⛔ **NO.** **1 of 4 flips its `ok` flag at unchanged accuracy**, and a gate reads `d.ok`. |

**Driver §3(3) — the control coverage gap:** **CLOSABLE.** The shipped `maxit = 3` control fires
(`relres` **Inf**); a per-equation analogue at **`outer_max = 1`** fires too (`relres` **Inf**,
mode `DIVERGED`). **P-D predicted this before the run and it held.**

---

## §2 ⛔⛔ THE FINDING THAT MATTERS: A PERFECT NUMERICAL NO-OP THAT STILL BREAKS A GATE

`S6.5 grown T=200` reads:

| path | `ok` | `dynare_ok` | `pereq_mode` | `relres` |
|---|---|---|---|---|
| legacy (∞-norm) | **true** | — | — | 1.009e-12 |
| per-equation | **false** | **false** | `STALLED` | **1.009e-12** |

**Identical accuracy. Opposite status.** And `pf_gates_twin.m:58` computes
`okw1solve = dC.ok && dW.ok && ...` — **the gate reads `d.ok`.**

**⚠⚠⚠ THE TRANSFERABLE LESSON: A STOPPING-RULE CHANGE CAN BE NUMERICALLY PERFECT AND STILL FAIL A
GATE, BECAUSE THE TWO PATHS' STATUS FLAGS MEAN DIFFERENT THINGS.** On the per-equation path
`d.ok` is the **last burst's Dynare status**, not a convergence verdict. All four legs return
`pereq_mode = STALLED` and none returns `CONVERGED`, because `pereq = 0` means *run to the fixed
point* and the exit **is** the stall — §1.-116's *"a STALLED Newton can be a finished, correct
solve"*, now the normal case rather than the exception.

**The only correctness test on either path is `d.relres`.** That is §1.-95's original
distinction, and this is the first time it has been *confirmed on the live legacy solves* rather
than asserted.

**What a future extension therefore costs**, stated so the ruling has it: **not accuracy — a gate
rewrite.** Every site that tests `d.ok` must be re-pointed at `d.relres` against its wall, or the
per-equation wrapper must synthesise an `ok` from `relres`. Neither is hard; both are changes to
gate semantics and belong in the extension's own pre-registered pass.

---

## §3 ⚠⚠⚠ RUN 1 DIVERGED ON A TRAP THIS REPO HAD ALREADY RECORDED

The first draft called `pf_solve_twin` **cold** at T = 200. It diverged — `err. = NaN` for 148
iterations — which is §1.-88's *"cold flat guesses DIVERGE trend-ON"*, recorded when the trend
default flipped.

**Not one exhibit does that.** Every live legacy solve is warm-started: `pf_monetary_irf.m:164`
from the ramped seed, `:166` from the converged no-shock path, `pf_gates_twin.m:53` from the
setup's own path truncated to 100 quarters, `:57` from that solve grown back to 200.

⭑ **A PROBE THAT REPRODUCES THE CALL BUT NOT THE SEED IS NOT MEASURING THE SHIPPED OBJECT.** The
warm start is as much part of "the shipped configuration" as the tolerance is — and it is the
part that is invisible in the call signature. Each leg now names its call site and copies its
construction; **K1 then reproduced the shipped no-shock `5.026e-15` exactly.**

⚠ Note the shape: this is the **same class** as §1.-121's, one level out. There a control pinned
a *tolerance* the solver overrides; here a probe pinned the *call* and not the *state it is
called from*. **"Check it was measured in THIS configuration" has to include the seed.**

---

## §4 ⚠ AND THE `ok`-FLIP WAS ONLY VISIBLE BECAUSE RUN 2 PRINTED THE FIELDS

Run 2 showed `ok = false` at an identical `relres`. I could have **inferred** that the wrapper was
relabelling a converged solve. Instead `pereq_mode` and `dynare_ok` were added and printed
(§1.-115: print every field for every solve an item needs, not only the one that has failed
before).

**The inference would have been wrong in an interesting way.** It is not the wrapper relabelling
anything — `dynare_ok = false` means **Dynare itself** returns failure on the last burst. The
wrapper is faithful; the *burst structure* is what changes the meaning of the flag.

---

## §5 PREDICTIONS, SCORED

| | prediction | outcome |
|---|---|---|
| **P-A** | LEG 1 reproduces the shipped no-shock `5.026e-15` | **HELD, exactly** (after the §3 seed fix) |
| **P-B** | ⭑ **WITHHELD** on how many live solves are wall-bound — §1.-121 measured the ratio on *perturbed* configurations and the shipped legs are a different object | correctly withheld; the **reading** was fixed in advance ("if any is wall-bound, `TOL_REL` is load-bearing") and the answer came back **0 of 4** |
| **P-C** | the shipped control fires | **HELD** (`relres` Inf) |
| **P-D** | ⚠ the per-equation analogue **can** be made to fire at `outer_max = 1` | **HELD** (`relres` Inf, mode `DIVERGED`) — so the gap is closable, not merely arguable |

**Fifth consecutive pass in which a withheld prediction did more work than a made one** — and
this time what made it useful was fixing the *reading* in advance rather than the number.

---

## §6 STATED LIMITS

* **Four solves, not twenty.** Representative of the exhibit/gate class. Says **nothing** about
  the staged-attribution or ladder legs, which are pinned historical records.
* The BINDING/floor cut at **0.5 is a label, not a wall** — declared in the rule, chosen to
  separate the two behaviours §1.-121 had already measured, and every ratio is printed so a
  reader can re-cut it. No verdict turns on 0.49 vs 0.51.
* **Nothing is adopted.** The staging of a solver-wide change is itself a ruling (§1.-116). This
  pass supplies the three facts that ruling needs: **no number moves, one gate flag does, and the
  control gap is closable.**
