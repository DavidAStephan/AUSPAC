# DECISION RULE P19 — **paying §1.-95's debt**: prototype a PER-EQUATION stopping rule and test it on the solve that killed the ruled flip.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: a98d2179 (dirty — §1.-115, P18) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

Register §1.-115 → the principal's *"keep working and implementing"* → course **(a)** of
`NEXT_SESSION_dd_twin_stopping_rule.md` §4. Probe `dd_twin/probes/pf_pereq_probe.m` (an ELEVENTH
successor) and a new solver wrapper `dd_twin/model/pf_solve_pereq.m`.

⚠⚠ **PROTOTYPE ONLY — THIS PASS SHIPS NOTHING.** `pf_solve_twin.m`, `pf_solve_ramp.m` and every
battery item are **UNTOUCHED**; `pf_solve_pereq.m` is a **new file nothing calls**. No default
moves, the 1e-10 correctness wall is untouched, no battery item is re-run. §1.-95 named this debt
and nothing has ever demonstrated that a per-equation rule *converges where the ∞-norm one does
not* — **that demonstration is this pass's whole object**, and it is a precondition for any future
re-pinning pass, not a substitute for one.

## §1 The mechanism, restated precisely — and it is NOT "the tolerance is too tight"

§1.-115's stalling solve (`hosts`/12, `tolrel` = 1e-13, T = 200 shocked, ramp rung T = 100):

* `absres` **2.047e-09**, stalled at `maxit` 201
* `dynatol.f` = `tolrel·max|endo|` = **1.526e-09**
* `relres` **1.346e-11** — **inside** the 1e-10 correctness wall

⭑ **The `absres` is not merely above the wall; it looks like a FLOOR.** §1.-94's scale-hygiene pass
left `S_max` ≈ 2.73e5, so one ULP on the largest-scale equation is ≈ 2.73e5 · 2.2e-16 ≈ **6e-11**,
and 2.047e-09 is ~34 ULP of that. **`TOL_REL` = 1e-13 sets `dynatol.f` BELOW the achievable absolute
floor of that path.** That is §1.-81's own lesson (*"an absolute wall below the fp floor"*) and
§1.-94's (*"1e-9 is 0.54 ULP of `AU_COE`'s scale — every backward sim that passed at 1e-9 passed on
rounding luck"*) recurring in the PF forward solve.

**⚠ `[inferred]`, and leg A exists to test it.** A stall at `maxit` is not by itself proof of a
floor: it is equally consistent with slow-but-real descent. Leg A measures the iterate path so the
distinction is made rather than assumed — the §1.-112 `t_div` error was exactly this class.

## §2 The prototype — an OUTER loop, because `options_.dynatol.f` cannot express the rule

`dynatol.f` is a single ∞-norm absolute scalar. `pf_resid_twin` already computes the per-equation
object (`d.relres` = max over equations and periods of |R| / that equation's own scale) and it is
**already the correctness test**. So the rule is implementable *outside* Dynare:

```
pf_solve_pereq(Tn, a, opt):          % opt.pereq = the per-equation target (default 1e-10)
  guess = opt.guess
  for k = 1 : opt.outer_max          % default 60
      [oo, d] = pf_solve_twin(Tn, a, <opt with maxit = opt.inner, guess = guess>)
      if ~isfinite(d.relres) -> DIVERGED, return
      if d.relres < opt.pereq  -> CONVERGED, return   % <-- the per-equation stopping rule
      guess = oo.endo_simul
  end
  -> NON-CONVERGED
```

⚠⚠ **The load-bearing assumption, and leg B is its control**: that `perfect_foresight_solver` with
`options_.simul.maxit = n` returns the **updated** `oo.endo_simul` even when it reports failure, so
the iterate can be fed back. If it does not, the whole design is void and **that is the finding**.
It is tested, never assumed. `opt.inner` is exposed because a single Newton step per outer call may
not be what Dynare's `sim1` actually delivers.

⚠ `pf_solve_twin`'s `opt.maxit` hook already exists — it was built for the negative control
(*"a wall on the relative residual has to be seen failing"*). No edit to that file is needed.

## §3 The legs

| leg | what it runs | why |
|---|---|---|
| **A — the floor** | the stalling solve (`hosts`/12, 1e-13, T = 100 rung, shocked), at `maxit` = 1,2,4,8,16,32,64,128,201; record `absres`, `relres`, `tolf` at each | separates **a floor** from **slow descent** (§1) |
| **B — the mechanism control** | does `oo.endo_simul` advance between outer calls? Compare `max\|Δendo\|` across two successive `maxit = 1` calls | §2's assumption, tested |
| **C — the prototype** | `pf_solve_pereq` on the same stalling solve, target 1e-10 | does the per-equation rule terminate where the ∞-norm one stalled? |
| **D — the negative control** | `pf_solve_pereq` with target **1e-30** | ⚠ **a control that does not visibly fail proves nothing** (§1.-56). Must return **NON-CONVERGED**. |
| **E — the payoff** | all **four** `pf_phase2_probe` solves under `hosts`/12 via the per-equation rule, then **LEG C** | the ruled convention's actual test — and it is FOUR solves, per §1.-115's own lesson |
| **F — the shipped control** | legs C and E repeated under `res_carry='none'` | the rule must not break what works today |

## §4 DEFINITIONS

**D-LEGFAIL** (rule P16 §2) and **D-WINDOW** (rule P17) carry over, **referred to, not restated.**

**D-PEREQ(x)** — an outer loop *converges* iff it exits with `d.relres` < its target **and** that
target is the one the leg declares. An exit at `outer_max` is **NON-CONVERGED**; a non-finite
`d.relres` at any outer step is **DIVERGED**. Named, never described as a value.

**D-FLOOR** — `absres` is *at a floor* over leg A iff its last three `maxit` rungs agree to within
**5 %** while `relres` over the same rungs does **not** (i.e. the relative object is still moving).
⚠ The 5 % is **declared here and measured in THIS configuration by leg A itself**; it is not
imported from any prior pass.

## §5 Predicate provenance

| threshold | source | measured in THIS configuration? |
|---|---|---|
| correctness wall **1e-10** | §1.-81 derived relative wall | ✅ configuration-free, and it is what leg C targets |
| `absres` **2.047e-09**, `tolf` **1.526e-09** | §1.-115 `pf_convention_solve_probe` | ✅ measured under exactly `hosts`/12 at 1e-13 |
| `S_max` ≈ **2.73e5** ⇒ ULP ≈ 6e-11 | §1.-94 scale-hygiene pass | ⚠ measured at §1.-94, **before** §1.-112's re-pin. Used only to say the floor is *plausible*, never as a threshold — leg A measures the floor directly. |
| **5 %** (D-FLOOR) | declared here | ✅ leg A measures it in this configuration |
| `outer_max` = 60, `inner` = 1 | declared here | ⚠ arbitrary budget. A NON-CONVERGED verdict is **relative to that budget** and is reported with it, never as "no Newton could get there". |

## §6 Predictions — stated before the run, never edited after

* **P-EE1** ⭑ leg A shows **D-FLOOR**: `absres` plateaus while `relres` keeps falling. This is the
  claim the whole diagnosis rests on and it is the one to disbelieve first.
* **P-EE2** leg B confirms `oo.endo_simul` **advances** between `maxit = 1` calls. ⚠ If it does not,
  legs C/D/E are **VOID, not failed**, and the finding is about Dynare's interface.
* **P-EE3** leg C **CONVERGES** (D-PEREQ at 1e-10) where the ∞-norm rule stalled.
* **P-EE4** leg D returns **NON-CONVERGED** — the control fires visibly.
* **P-EE5** leg E delivers a **finite LEG C < 1e-3** for `hosts`/12. ⚠ **No value is predicted.**
  §1.-107 measured 7.539e-05 at 1e-12 and the shipped `none` reads 1.177e-04, but neither was
  measured under a per-equation stopping rule; predicting a number would import a threshold from a
  configuration where it was not measured (the §1.-111 pattern, seventh guard).
* **P-EE6** leg F: under `none` the per-equation rule also converges and its LEG C lands **within
  5 % of 1.177e-04** — the rule must not change what the model says where the old rule worked.
  ⚠ 5 % is §1.-112's own device for a stopping-rule change, and it applies here **for the same
  reason it applied there** (a stopping rule should change *where Newton lands*, not *what the model
  says*) — this is a restatement with its warrant, not an import.

## §7 The rule

1. **P-EE2 fails** → legs C–F are **VOID**. The outer-loop design is not implementable through this
   interface and the debt needs a different instrument (a `sim1` variant, or per-equation rescaling
   of the model). Report and stop.
2. **P-EE1 fails** (no floor — `absres` still descending) → the §1.-115 stall is **slow convergence,
   not a floor**, the diagnosis in the driver's §2 is **wrong**, and the cheap fix is `maxit`, not a
   new stopping rule. That would be a large correction and it is recorded as one.
3. **P-EE3 and P-EE5 hold** → **the debt is payable and the prototype is the payment.** ⛔ It still
   ships nothing: adopting it means replacing the stopping rule of **every** PF solve in the twin,
   which is a re-pinning pass with rule N's clauses **RESTATED** (clause 6 cannot import — a
   stopping-rule change *redefines* the staged-attribution rows exactly as §1.-112's did), its own
   pre-registration, a visibly-failing negative control, and the shipped numbers re-published. It
   goes to the principal **with** the measurement.
4. **P-EE3 holds but P-EE5 fails** → the rule fixes the leg but not the item; the convention has a
   second obstruction and it is named before anything else is proposed.

## §8 Hard rules carried in

Production untouched. `pf_solve_twin.m` / `pf_solve_ramp.m` / every battery item **untouched** —
the new wrapper is called by this probe alone. Nothing committed. Judged by the report token.
Print `d.ok`/`d.iter`/`d.tolf`/`d.absres`/`d.relres` **for every solve a leg needs, not only the one
that has failed before** (§1.-115's own lesson). A prediction that turns out wrong is recorded in
the **successor**, never edited here.
