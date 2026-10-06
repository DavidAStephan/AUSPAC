# DECISION RULE P15 — PASS 15: LEG B. Three candidate remedies, separated in one run.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 009b4b95 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register §1.-113 → the live item of `research/sessions_archive/NEXT_SESSION_dd_twin_legb.md` §2. Probe
`dd_twin/probes/pf_legb_probe.m`, a seventh successor. ⚠ **Not** `pf_legb_tol_probe.m` — that is
§1.-107 PASS 5's device, whose verdict was **recorded and NOT accepted** because it omitted
`termPE = PESTAR` from LEG B's real call and so never reproduced the failure. **Report-only; no
default flipped; the 1e-10 wall untouched; nothing shipped.**

## What LEG B is, and what is actually known about it

`pf_phase2_probe`'s LEG B is `pf_solve_ramp(T = 200, a, fullb)` where
`fullb = struct('tolmode','relative','auxinit',true,'termPE',PESTAR)` and **`PESTAR` is derived once
from the 2T = 400 fixed point and held fixed everywhere** (`pf_exhibit_setup`). §1.-107 measured it
at **5.153e-10 against the 1e-10 wall** under `res_carry='hosts'` — **the actual kill**, while the
no-shock fixed point read 6.945e-11 and *passed*.

**Under the shipped `none` convention today it reads 4.381e-16**, with `absres` **3.638e-12 against
a wall of 2.597e-09 — three orders inside**. That number matters for what follows.

## Three candidate mechanisms, and the legs that separate them

* **(i) the stopping rule** — the §1.-111/-112 class, Newton halting inside a loose ∞-norm wall.
* **(ii) an inherited `PESTAR` error** — §1.-110 attributed §1.-108's LEG C degradation to the
  terminal condition's **value**; a `PESTAR` from a longer, cleaner fixed point would then help.
* **(iii) the IMPOSITION itself** — `pf_solve_fp`'s own header states the terminal condition
  **"is PER RUN, NOT PER MODEL… Imposing the no-shock baseline's PE\* on the shocked run imposes the
  truncation error rather than measuring it."** Yet `pf_exhibit_setup` derives `PESTAR` **once at
  2T** and holds it fixed. Under `hosts` the carried residuals change each host's drift `g`, so the
  `PE*` consistent with a carried path **at T = 200** need not be the one derived at 2T = 400.

**Five legs**, LEG B always solved at T = 200:

| | convention | `tolrel` | terminal condition |
|---|---|---|---|
| **A** | `hosts`/12 | **1e-12** (explicit — the default has moved) | `PESTAR` @2T = 400 |
| **B** | `hosts`/12 | 1e-13 (shipped) | `PESTAR` @2T = 400 |
| **C** | `hosts`/12 | 1e-13 | `PESTAR` @2T = **520** |
| **D** | `hosts`/12 | 1e-13 | **its OWN fixed point at T = 200** |
| **E** | `none` | 1e-13 | `PESTAR` @2T = 400 — shipped control |

## Predictions — stated before the run, with numbers

* **P-AA0 — REPRODUCTION.** Leg A reads **5.153e-10 within a factor of 2** and **fails** the 1e-10
  wall. ⚠ Note this needs an **explicit `tolrel = 1e-12` override**, because §1.-112 moved the
  default — reproducing a §1.-107 record now requires pinning the option that has since changed
  (§1.-107's own lesson, applied to itself).
* **P-AA1 — the tolerance alone does NOT fix it.** Leg B stays **≥ 1e-10**, within a factor of 2 of
  leg A. Rationale, and it is why this is not a coin-flip: under `none` LEG B's `absres` sits
  **three orders inside** its wall (3.638e-12 vs 2.597e-09), so **the wall is not binding at
  T = 200**, and §1.-111's stopping-rule mechanism required `absres ≈ tolf`. `[inferred]` — P-AA4
  measures it directly.
* **P-AA2 — a longer-horizon `PESTAR` does NOT fix it either.** Leg C stays ≥ 1e-10. §1.-113
  measured the wedge at the boundary to be **horizon-invariant** (6.945e-11 → 7.255e-11), so the
  `PE*` values derived at 2T = 400 and 2T = 520 should differ negligibly and cannot be the lever.
* **P-AA3 — ⭑ THE ONE PREDICTED TO CLEAR.** Leg D — LEG B solved against **its own fixed point at
  T = 200** — clears the wall, and at the floor: **< 1e-14**. If it holds, LEG B's failure is the
  **imposition** of a foreign `PESTAR`, i.e. `pf_exhibit_setup` contradicting `pf_solve_fp`'s own
  documented per-run doctrine, and it is a **harness design** cost rather than a property of the
  convention.
* **P-AA4 — the diagnostic that decides (i)** (§1.-111 standing requirement — `d.ok`, `d.iter`,
  `d.tolf`, `d.absres` printed for every leg, and **no pass has ever printed them for LEG B**).
  Prediction: leg A shows `absres` **at least an order inside** `tolf` — Newton was not at its wall.
* **P-AA5 — CONTROL.** Leg E reads **< 1e-14** (the shipped report reads 4.381e-16). If the control
  is not at the floor the instrument is measuring itself.

## The rule

1. **P-AA0 ∧ P-AA3 ∧ ¬P-AA1** → **THE IMPOSED `PESTAR` IS THE COST.** LEG B fails because the
   exhibit setup holds one `PESTAR` fixed across horizons and conventions, against `pf_solve_fp`'s
   own per-run doctrine. ⚠ **A finding and a recommendation, NOT a change**: deriving `PESTAR` per
   run alters every PF exhibit in the twin, so it is a re-pinning pass with rule N's kill clauses —
   ⚠ **restated for its kind, never imported** (§1.-112).
2. **P-AA0 ∧ ¬P-AA1** *(leg B clears)* → **STOPPING RULE AFTER ALL.** §1.-112's re-pin already
   cleared LEG B and §1.-107's kill is **void on the current harness** — which would also mean the
   convention's last PF objection is gone. ⚠ That is a large claim and it would need the full
   convention battery, which is adoption territory and the principal's.
3. **P-AA0 ∧ leg C clears while B and D do not** → **the horizon is the object for LEG B too**, and
   P-AA2 is refuted.
4. **P-AA0 ∧ none of B, C, D clears** → **REAL CONDITIONING COST AT T = 200.** The convention's PF
   objection stands, now isolated to LEG B with all three remedies refuted by measurement.
5. **¬P-AA0** → **VOID** — ⚠ and if leg A no longer reads 5.153e-10 **under the old tolerance**, the
   §1.-107 record itself needs restating, which takes precedence over this pass's question.
6. **¬P-AA5** → the instrument is not clean; **no verdict** on 1–4.
7. **LEG FAILURE.** A leg that **errors** is named `ERRORED`; a leg whose ramp **diverges** and a leg
   that **fails to converge** are **measurements**, named as such. None of the three is ever
   described as a value.
8. **PREDICATE PROVENANCE** (§1.-111, standing). "Clears" means `ok` true **and** `relres` < 1e-10,
   **this harness's own wall, unchanged**. 5.153e-10 is **§1.-107's measured number, quoted**.
   4.381e-16 and 3.638e-12/2.597e-09 are **today's shipped `none` report, read not assumed**. The
   floor threshold 1e-14 is **stated here**, chosen as two orders above the observed 1e-16 floor.

## Hard rules carried in

Production untouched and authoritative. `res_carry` and `TOL_REL` defaults **not moved** — the
`hosts` legs and the 1e-12 leg use `opt.res_carry` / `opt.tolrel` at their documented purposes. No
battery re-run, nothing committed, WALL T7 untouched. The ⛔ `DECISION_RULE_H.md` clause 1 ruling
stays with the principal; **nothing here adopts a convention.** **A prediction that turns out wrong
is recorded in the SUCCESSOR rule, never edited in this file.**
