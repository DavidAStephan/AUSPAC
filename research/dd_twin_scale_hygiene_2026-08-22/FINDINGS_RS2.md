# FINDINGS — R-S2: the PF harness's absolute wall, restated as a stopping rule

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 99aaa25d | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register §1.-95. Executes the principal's ruling on R-S2 ("ok, commit push then keep working on
implementation" — recorded in `DECISION_MEMO.md` and **disclosed as delegated**). Rule
pre-registered in `DECISION_RULE_RS2.md` before any code change and not edited after. Production
untouched; R6 holds. **This is the R-S1 lift's world too: the consumption state port is APPLIED,
so every number below is the post-lift twin.**

## §1 — The change

`dynatol.f` is a **STOPPING rule**; `d.relres` is the **CORRECTNESS test**. Conflating them was
the defect, and `pf_solve_twin`'s own header had said so since §1.-81 — only the gate had never
been moved onto it.

* **New `opt.tolmode = 'relative'`**: `dynatol.f = TOL_REL·scale`, `TOL_REL = 1e-12`, `scale` read
  off the guess path. `'derived'` and `'absolute'` are **untouched**.
* **`pf_phase2_probe`'s live gates move from `dP.ok` to `d.relres < RELWALL` (1e-10, unchanged)**,
  with `d.ok`, `d.absres` and `d.tolf` all still reported beside it. Same for `pf_exhibit_setup`'s
  four live solves, which every §6 exhibit inherits.

## §2 — Result: `PF PHASE-2 PROBE: PASS`, and the whole battery runs again

| criterion (pre-registered §3) | result |
|---|---|
| 1. `pf_phase0_probe` PASS | **PASS** — the control that the change did not touch the backward/PF equivalence |
| 2. `pf_phase2_probe` PASS, LEG C under its **unwidened** 1e-3 | **PASS**, LEG C = **1.178e-04** |
| 3. LEG C within 5 % of §1.-88's 1.151e-04 | **+2.3 %** ✓ |
| 4. relres reported and < 1e-10 at every live solve | seed **6.297e-16**, fixed point **4.476e-16**, §6.2 shocked 8.757e-11 ✓ |
| 5. the negative control still fires | **fires** — phase-2's 3-iteration control, and §6.2's maxit-3 control at relres **Inf** |
| 6. the pinned staged record | see §3 — **restated, and the reason is a finding** |
| 7. §6.2/§6.3/§6.5 complete; P-B scored | **§6.3 `ALL WALLS PASS`**; §6.2 improves and **P-B CONFIRMED** |

The live seed that stalled for 195 iterations at §1.-94 now converges in **7**, to an absolute
residual of 1.164e-10 under a stopping rule of 3.051e-07 — and a *correctness* residual of
**6.297e-16**, which is double precision's floor. Nothing about the model changed; the gate was
asking a question the arithmetic could not answer.

**P-B (§1.-90's prediction, direction only): CONFIRMED.** The twin-PF consumption share of
certified ll-R1 rises **37.4 % → 46.1 %** (rel miss 0.5391) under the now-live state port, and the
forward/backward ratio reads 0.3934 against §1.-85's 0.374. All eight §6.2 signs and `fx_ok` hold;
the magnitude misses remain the measured, attributed pre-rollout record.

## §3 — ⚠ Criterion 6 was UNMEETABLE AS WRITTEN, and that is the session's second finding

The rule required *"the staged attribution row 5 must still reproduce 8.137e-03 — proof that
`'derived'` was not disturbed"*. `'derived'` was **not** disturbed. The rows still could not be
reproduced, for a reason the rule did not anticipate:

> **A record pinned by an ABSOLUTE tolerance cannot survive a units change, even if nothing in
> the code that computes it moves.** Rows 1 and 2 said "typed 1e-9 FAILS" and "the derived wall
> RESCUES it" — statements about a model whose largest scale was 1e7–1e8. §1.-94 moved that to
> ~1e4, where `max(1e-9, 8·eps(1e4))` **is** 1e-9: the two modes became the *same wall*, and both
> then stalled at a floor above it (bit-exactly 1.41176e-09 for 198 iterations — the §1.-94
> defect surviving in the one leg that had been pinned).

Re-running the old modes could only produce a table that *looks* like the pinned record and is
not it. So the table is **restated, and the restatement is falsifiable rather than cosmetic**:

* every row runs the §1.-95 stopping rule;
* **rows 1 and 2 must now be IDENTICAL**, because correction #1 ("a scale-aware wall") is exactly
  what §1.-94 + §1.-95 made unnecessary — **checked in-probe, and it reads 0.000e+00 on both the
  residual+wall delta and the LEG C delta**, and it sets `allpass` if it ever fails;
* the **LEG C column is dimensionless** and is the part of the record that *can* cross a units
  change; the abs-resid / wall / iter columns are labelled as not comparable, with the published
  vintage cited (`before/probes/pf_phase2_report.txt`).

**Row 5's LEG C reads 9.836e-03 against the pinned 8.137e-03 (+20.9 %), and it is NOT the wall
change.** Attribution, by elimination and by a matching magnitude: rows 3 and 4 moved by the same
+21.7 % while their convergence *improved* (5.9e-16 / 4.6e-16 against 1.67e-14 / 1.81e-14), so it
is not the stopping rule; the §1.-94 diff-read proved the units are IRF-invariant
(`monetary_irf_report.txt` content-identical); what is left is the **R-S1 lift** — the state port
is live, and over the same interval the twin-PF consumption peak itself moved −0.1974 % → −0.2427 %
(**+23 %**), while a more persistent consumption response has a longer forward sum and therefore
more horizon-truncation error. `[stated]` that the port is the only remaining candidate and that
its own magnitude matches; `[inferred]` that the mechanism is the lengthened forward sum — a
port-free control was not run, and the honest label for a pinned record is now **"pinned to a model
vintage"**, not merely to a horizon and a baseline.

## §4 — NAMED, NOT FIXED: the stopping rule's margin is thin on two solves

`TOL_REL` normalises by `max|endo|`, while `relres` normalises **per equation**. On this model
that ratio runs to ~87, so a stopping rule of 1e-12 permits a relative residual up to ~1e-10 —
the correctness wall itself. Measured: §6.3's SR and E2 solves land at **8.76e-11** and
**9.05e-11** against the 1e-10 wall — passing, with ~12 % margin.

Tightening `TOL_REL` is not free: 1e-13 is **below** the reachable floor measured at §1.-94
(2.66e-13 of `max|endo|` at the worst rung). The principled answer is a **per-equation** stopping
rule, and `options_.dynatol.f` is a single ∞-norm scalar that cannot express one. This is the
B1 tension of §1.-93 one level milder, it is **not** resolvable inside this harness, and it is
recorded as a named debt rather than papered over by moving a constant. `TOL_REL` was
pre-registered at 1e-12 before the runs and has **not** been tuned to them.

## §5 — Disclosure, as the rule required

**This is a LOOSENING of the absolute stopping rule and is published as one**: at §1.-94's failing
rung it takes the wall from 1.000e-09 to ~1.5e-08. What makes it legitimate is not the number but
the separation — the quantity that GATES is now the relative residual, unchanged at 1e-10,
computed independently by `pf_resid_twin` from the compiled sparse Jacobian, with controls that
are seen failing in the same report.
