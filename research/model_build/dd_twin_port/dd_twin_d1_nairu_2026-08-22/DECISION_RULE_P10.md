# DECISION RULE P10 — PASS 10: why does the SHIPPED baseline's fixed point die in ONE quarter at Q520?

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 009b4b95 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register §1.-110 → the live item of `research/sessions_archive/NEXT_SESSION_dd_twin_pf_horizon_wall.md` §2. Probe
`dd_twin/probes/pf_wall520_probe.m`, a third successor (PASSES 6–9's probes and reports untouched).
**Report-only; `res_carry` default `'none'`; no default flipped; no wall widened; nothing shipped.**

## The failure this rule must explain, and it is under the SHIPPED convention

PASS 9 measured, at 2T = 520 (the ruled coarse `T_valid`), with `res_carry = 'none'`:

* fixed-point `relres` **8.622e-07** against the 1e-10 PF wall — **nine orders worse** than the same
  control at 2T = 400 (6.621e-16);
* **Q1…Q500 entirely at 2–4e-16**, and the whole of it in **one quarter, Q520, in `PE_MCE_AU_W`**,
  the wage host's MCE present-value auxiliary. A single terminal-quarter spike, not a ramp.

## The hypothesis, and it is NOT new — it is §1.-95's own named debt, unpaid since it was named

`pf_solve_twin`'s `'relative'` mode sets `options_.dynatol.f = tolrel · max|endo|`, a **single
∞-norm scalar over the whole stacked system**, with `TOL_REL = 1e-12`. `pf_resid_twin` measures
correctness **per equation**. §1.-95 clause (6) named the consequence precisely and did not fix it:

> `TOL_REL` normalises by `max|endo|` while `relres` normalises PER EQUATION, and that ratio runs to
> **~87** here — so a 1e-12 stopping rule permits a relative residual up to the correctness wall
> itself … the principled answer is a **PER-EQUATION** stopping rule and `options_.dynatol.f` is a
> single ∞-norm scalar that **cannot express one**.

**The arithmetic that makes this a prediction rather than a story.** If a solve stops at its wall,
the relative residual it leaves on equation *e* is `tolrel · (max|endo| / S_e)`. The measured
8.622e-07 at `tolrel` = 1e-12 implies a ratio of **8.6e5** — against the **~87** §1.-95 measured at
2T = 400. A PV auxiliary is a naturally small object and the trend-ON path's `max|endo|` grows with
the horizon, so the ratio blowing out four orders between 400 and 520 is exactly what the debt
predicts. ⚠ `[inferred]` until measured — which is what this pass does.

⚠⚠ **The competing readings, and they are separable.** *(a)* **Newton stalled** (the §1.-94 class:
1.41176e-09 bit-exactly for 198 iterations) — then `d.ok`/`d.iter` say so and the stopping rule is
not the story. *(b)* **The terminal condition's form is wrong for a PV auxiliary at the truncation
point** — then the residual is larger than the stopping rule permits, i.e. `absres > tolf`.
*(c)* **The fixed-point iteration did not converge** — then `d.fp`'s last entry is above 1e-4.
**None of `d.ok`, `d.iter`, `d.tolf`, `d.absres` or `d.fp` has ever been reported by any pass in this
chain**, which is why three passes could not tell these apart. They are free.

## The legs

Four, all `res_carry = 'none'` (**the shipped convention** — this failure is not the convention's):
(2T = 400, `tolrel` default 1e-12), (400, `tolrel` = 2.66e-13), (520, default), (520, 2.66e-13).
**2.66e-13 is §1.-94's MEASURED reachable floor**, quoted from the record, not chosen here — it is
the tightest stopping rule this harness can meet, a 3.76× tighten. `tolrel` travels to the ramp and
the fixed point alike, because it is one stopping rule.

## Predictions — stated before the run, with numbers

* **P-V0 — REPRODUCTION** (the §1.-107 standing clause). 520/default gives `relres` in
  **[4.3e-07, 1.7e-06]** with worst equation **`PE_MCE_AU_W` @Q520**. Without it nothing is read.
* **P-V1 — Newton CONVERGED by its own rule**: `d.ok` true **and** `d.iter` < 50 at 520 (maxit is
  200). Rules out reading (a).
* **P-V2 — the ∞-norm test was SATISFIED**: `d.absres ≤ d.tolf` at 520. Rules out reading (b).
* **P-V3 — ⭑ THE MECHANISM IS THE SCALE DISPARITY.** `max|endo| / S(PE_MCE_AU_W @Q520)` lands in
  **[3e5, 3e6]** (point implication 8.6e5), against §1.-95's ~87 at 2T = 400 — **and** the permitted
  relative residual `d.tolf / S` is within a factor of **10** of the achieved 8.622e-07.
* **P-V4 — THE KNOB CANNOT PAY IT.** Tightening `tolrel` to 2.66e-13 at 520 improves `relres` by
  **less than 10×** and leaves it **above 1e-10**. A 3.76× tighten cannot close three orders, so
  §1.-95's "the principled answer is a per-equation stopping rule" is **confirmed, not superseded**.
* **P-V5 — NEGATIVE CONTROL.** At 2T = 400 the same tightening leaves `relres` within **10×** of
  6.621e-16. Newton overshoots its wall there by ~7 orders (quadratic convergence), so the knob must
  do **nothing** where nothing is wrong. If it moves the control, the instrument is measuring itself.
* **P-V6 — the fixed point is NOT the cause**: `d.fp(end)` < 1e-4 at **both** horizons. Rules out (c).

## The rule

1. **¬P-V1** → **NEWTON DID NOT CONVERGE AT 520.** A stall, not a stopping-rule artefact; the object
   is why Newton stalls there and everything below is void.
2. **P-V1 ∧ P-V2 ∧ P-V3 ∧ P-V4** → **§1.-95's PER-EQUATION STOPPING-RULE DEBT, NOW BINDING.** The
   Q520 wall failure is a **harness** debt with a known principled fix that `options_.dynatol.f`
   cannot express — **not** a terminal-condition form problem and **not** the residual convention.
   ⚠ **Named, not fixed here**: a per-equation stopping rule replaces the convergence test of every
   PF solve in the twin, so it is a wall change needing its own pre-registration, a visibly-failing
   negative control, application to every leg, and the shipped numbers re-published.
3. **P-V1 ∧ P-V2 ∧ P-V3 ∧ ¬P-V4** (tightening reaches 1e-10) → the debt **is** payable by the knob at
   520. ⚠ A finding, **not a licence**: `pf_solve_twin`'s own header states that a tightened value
   must apply to **every** leg, control and shipped alike — a stopping rule tightened for one
   configuration is exactly the tuning `opt.tolrel` exists to avoid. Its own re-pinning pass.
4. **P-V1 ∧ ¬P-V2** → the reported status and the arithmetic disagree. Report both; **no verdict**;
   the object is the harness, not the model.
5. **P-V1 ∧ P-V2 ∧ ¬P-V3** → the scale disparity is **not** the mechanism: the residual is larger
   than the stopping rule explains. The object is then the terminal condition's **form** for a PV
   auxiliary at the truncation point — reading (b) after all.
6. **¬P-V5** → the instrument is not clean; **no verdict** on 2, 3 or 5.
7. **¬P-V0** → **VOID.**
8. **LEG FAILURE — and this list has this clause because PASS 9's did not.** Any leg that **errors**
   is named `ERRORED` in the verdict string and is **never** described as a value. If the
   520/default leg errors, clause 7 applies; if only a `tolrel` leg errors, the predictions that
   depend on it (P-V4, P-V5) are recorded **UNMEASURED**, not false.

## ⚠ What no clause may do

**No clause widens the 1e-10 correctness wall.** `d.relres < 1e-10` is a gate wall, not a comparator
(CLAUDE.md's test: a gate script computes a pass/fail flag from it). A pass that ends by loosening
the number it failed is the move the hard rules forbid, and re-scoping a wall until it goes green is
what §1.-106 declined to do to WALL T7.

## Hard rules carried in

Production untouched and authoritative. `res_carry` default `'none'` — this pass runs the **shipped**
convention throughout. `pf_resid_twin` and `pf_solve_twin` untouched; `opt.tolrel` is used at its
documented purpose and no default moves. No battery re-run, nothing committed, WALL T7 untouched.
The ⛔ coupled ruling of `DECISION_RULE_H.md` clause 1 stays with the principal. **A prediction here
that turns out wrong is recorded in the SUCCESSOR rule, never edited in this file.**
