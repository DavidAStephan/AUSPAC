# ⛔ [SUPERSEDED 2026-08-23 by `research/sessions_archive/NEXT_SESSION_dd_twin_handover.md`] — §2 and all of §3 are
# CLOSED (§1.-119..123); what remains is three rulings and the cutover itself. Kept as the record
# of what stage 6 was scoped to be.

# ⛔ NEXT SESSION — STAGE 6, CUTOVER MECHANICS. The §1.-103 blocker is closed; the first gate is a ratification, not a build.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 07b370e0 (CLEAN, pushed) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

**How to invoke:** *"read and implement research/sessions_archive/NEXT_SESSION_dd_twin_cutover.md"*.
Supersedes `NEXT_SESSION_dd_twin_stopping_rule.md` and `NEXT_SESSION_dd_twin_convention_ruling.md`
(both marked superseded in place). Standing driver: `research/sessions_archive/NEXT_SESSION_dd_twin_roadmap.md`
(ledger current as of §1.-118).

**Read first:** register **§1.-118**, §1.-117, §1.-116, §1.-115 — then the roadmap's **stage 6** row
and scoping §6 tail + §8. Memos `research/model_build/dd_twin_port/dd_twin_d1_nairu_2026-08-22/FINDINGS_{P23,P21_P22,P20,P18,P16}.md`.
`dd_twin/README.md` — the newest trap blocks are this chain's.

---

## §0 STATUS after PASS 24 (§1.-119, 2026-08-23) — read this before §2 or §3

* **§3(1) IS DONE.** The guard exists: `python3 dd_twin/aux/check_twin_irf.py` (**CHECK U**),
  with `dd_twin/aux/twin_irf_pin.txt`. **16 stale live claims corrected at the generator**,
  battery-clean (11/11 tokens, every achieved solve residual bit-identical).
  ⛔⛔ **The worst was not an IRF number — it was the §6.2 exhibit's ATTRIBUTION paragraph,
  i.e. the evidence §2's ratification reads**: it promised the misses *"close at stage 3"* when
  stage 3 closed at §1.-100 and they did not, and repeated the *"no term-structure channel"*
  claim §1.-97 had already refuted in the report it cites. **Read the corrected exhibit, not a
  memory of it.** Memo `research/model_build/dd_twin_port/dd_twin_cutover_2026-08-23/FINDINGS_P24.md`.
* **§2 IS PREPARED AND WAITING ON THE PRINCIPAL** —
  `research/model_build/dd_twin_port/dd_twin_cutover_2026-08-23/DECISION_MEMO_walls.md`. It carries the measured record
  (**15 of 15** magnitude legs outside their wall; **SIGN passes 15 of 15**), the attribution
  (what remains absent is **largely permanent** — no scheduled work closes it), four costed
  options with **C recommended and its cost stated**, and **§3(4)'s `res_decay` ruling in the
  same memo**. ⛔ **No wall was chosen.** Nothing below §3(1) should start until it is ruled.
* **STILL OPEN, unchanged:** §3(2) the coexisting stopping rules, §3(3) the controls' coverage
  gap, §3(5) the thin-neighbourhood probe, §3(6) `hosts_real`. §4's cutover mechanics. D1.
* ⚠ **NEW, named at §1.-119 and NOT done:** `tot_parking`'s **T7-D block is a tautology** since
  the flip (both arms resolve to the shipped default). Inverting its counterfactual to the
  superseded `'none'` arm is a **behaviour** change and wants its own pre-registered pass.

---

## §1 What changed, in one paragraph

Three commits closed the §1.-103 blocker. **`27185d18`**: the ruled convention flip was executed and
**killed at K5** — the *shocked* PF solves stalling against an ∞-norm stopping rule while their
`relres` was 1.346e-11, **inside** the 1e-10 wall. **`bb119452`**: §1.-95's **per-equation stopping
rule** adopted on the ramped path (`pf_solve_ramp` → `pf_solve_pereq`, run to the fixed point, no
stopping tolerance), battery-clean. **`07b370e0`**: the flip re-attempted and **delivered** —
`res_carry='hosts'`/`res_window=12` is live, **WALL T7 +0.06330 → [superseded §1.-137] −0.00507 : true**, **`PARITY 2:
ALL WALLS PASS`**, LEG C 1.177e-04 → **7.539e-05 [superseded]**, and **WALL T7 was never touched**.

**Live now**: `twin_baseline` carries the PAC host residuals at a 12-quarter trailing mean;
`pf_solve_ramp` has no stopping tolerance. **Untouched**: `TOL_REL` = 1e-13, the 1e-10 correctness
wall, `pf_solve_twin.m` and its 16 direct call sites, WALL T7's text/window/wall, production.

---

## §2 ⛔ THE CHECKPOINT — this is the first stage-6 item and it is the principal's

Scoping §6 requires: **the principal ratifies the tolerance walls — the provisional `5e-2` (twin-PF
vs ll-R1 peaks) and `1e-2` (parity) — against the measured stage-1/3 record.**

⚠⚠ **"Ratified against measurement, not fitted to it"** is the roadmap's own wording and it is the
whole difficulty: **8 of 8 magnitude legs currently sit outside the 5e-2 wall**, attributed to the
absent belief layer (`yh_ratio_hat` alone is 54.6 % of production's consumption expectation and has
no twin state). A wall that everything fails is not a wall; a wall widened until everything passes
is not evidence. **Both readings need putting to the principal with the numbers, and neither should
be chosen inside a pass.**

⚠ The session should **prepare** that memo — the measured record, the attribution, the options and
their costs — and **stop for the ruling**. It should not pick a wall.

---

## §3 Work that is actionable WITHOUT a ruling, ranked

**(1) ⚠⚠ There is no guard on twin IRF numbers in prose, and this pass just made some stale.**
Production has **Check P** (`dynare/aux/check_paper_irf.py`) precisely because §11.1's whole regime
table was found a vintage behind under a note claiming it was read from the pin file. **The twin has
no analogue.** §1.-118 re-pinned the §6.2 exhibit (twin-PF business inv **−0.0703 @Q11 → [superseded §1.-137]
−0.0783 @Q12**, GDP **−0.1554 @Q20 → [superseded] −0.1590 @Q19**, parity-1 business inv **6.45 →
[superseded] 7.41 %**), so any live doc quoting the old peaks is now wrong — and §1.-137's
consumption fidelity port re-pinned them again.
⚠ **This is NOT a blind sweep.** A grep finds ~15 files, and most are **dated register entries,
rules and findings** — history, which the repo's doctrine says never to touch. The task is
(a) a **targeted** check of the files that state *current* twin state, and (b) a **guard** so the
next re-pin is caught mechanically rather than by grep. `check_twin_claims.py` (Check T) passed
through all of this and cannot see an IRF number.

**(2) The two stopping rules now COEXIST.** `pf_solve_ramp` is per-equation; `pf_solve_twin`'s **16
direct call sites** (every seed, negative control and exhibit leg) keep the ∞-norm rule. The battery
passes with the mixture — **which is a fact about this battery, not a proof the mixture is harmless.**
Whether to extend, and whether `TOL_REL` can then be **retired entirely**, is measurable and
unmeasured.

**(3) ⚠ The negative controls are not exercised under the new rule.** `opt.maxit` deliberately routes
them to the legacy path — that is what preserves them — so **no control has ever fired under the
per-equation rule**. A disclosed coverage gap, and a control nobody has seen fail in the live
configuration is the §1.-56 problem in a new place.

**(4) `res_decay` = 1.0 was never ruled.** The convention carries the launch disequilibrium
**forever**. Rule H's decay legs H4/H5 (`res_decay` 0.99 / 0.95) read the disequilibrium as
something the economy *closes* instead, and §1.-105 measured them — but **the choice is an economic
judgement, not a fit statistic**, and it has never been put to the principal. It belongs in the
stage-6 memo beside the walls.

**(5) The passing point's neighbourhood is thin** (§1.-114(6)). `pf_legb_probe` legs C and D are
small perturbations — a `PESTAR` derived at 2T = 520, or at T = 200 — and **neither converges**.
⚠ **Unmeasured under the per-equation rule.** If it cures them, the thinness caveat can be retired;
if not, it must ship with every cutover exhibit. One probe.

**(6) `hosts_real` under the new rule.** Its `PESTAR` fixed point (**2.204e-10**, at every rung) is
untested there. ⚠ **Course (b) is not reopened by this** — §1.-109's D3 objection is an *economics*
objection and nothing numerical touches it. Measure only if the principal asks.

---

## §4 The rest of stage 6, from scoping §6 tail + §8

* **Freeze the parity record as evidence** — never re-run post-cutover.
* **Swap to the post-cutover gate list**: backward-R0 stability (max|eig| + reversion), PF gates,
  `fx_ok` in all regime-analogues, SANE + nominal walls, GN identity, unit-class bridge visibility;
  **retire** Tier-3 Leg A and the frozen-literal drift class (the splice they guard stops existing);
  **accept and document** the R1/R2 BK certificate loss (§1.-68), anchored to the last certified ll
  vintage.
* **Re-point the consumer-side python checks** (appendix bijections, zero-loaded ratchet,
  target-convention ratchet, Check N's collapsed question) at the twin's model object.
* **The RDP migration/cutover rewrite** — scheduled here, not before.
* **Exit criterion**: production's role handed over in one recorded register entry, with the ll model
  archived as the certified reference vintage.

⚠ **Still unpaid and NOT closed by any of this**: **D1's economics debt** — the gap-identified,
circular NAIRU (§1.-76). §1.-105 dissolved the *"+6 % boom"* as evidence for it; the debt itself is
untouched. Do not let the blocker's closure read as D1's.

---

## §5 ⚠ Four caveats that now travel with every twin level exhibit

1. **A change in WALL T7 under this convention is NOT a change in the model.** T7 reads a level
   produced under a carried-residual projection; passing means the projection no longer teleports
   each block to its fitted target, not that the model became stable.
2. **The passing point's neighbourhood is thin** (see §3(5)).
3. **The convention hard-codes a fitted mis-specification** into every forward exercise — disclosed
   in rule H before it was ever measured, still true.
4. **`res_decay` = 1.0** — carried forever, unruled (§3(4)).

---

## §6 Method that earned its place this chain — carry it in

* **Pre-register before touching a default**, and **never edit the rule afterwards**; a clause that
  turns out wrong is recorded in its **successor**.
* **A reproduction control (K0) before any diff-read.** It earned its cost at §1.-115.
* **State which OBJECTS a predicate ranges over, not only which parameter values** (§1.-115: a
  predicate over one solve licensed a configuration needing four).
* **Check a quoted threshold was measured in THIS configuration** (§1.-111 ×5; rule P16 §0.3 caught
  one *before* a run for the first time and it paid — the "23.3 %" was `res_window` = 1, the shipped
  value is 12, and the measured move was **14.88 %**).
* ⭑ **A prediction WITHHELD can do more work than one made.** P-JJ1 declined to predict LEG C
  because the prior came from the prototype, not the adopted call path; it returned **identical**,
  and that identity is what *established* they were the same object.
* ⚠⚠ **A wall you set loose so it "won't matter" still decides when the solver stops trying**
  (§1.-117, third instance of a device meant to remove a wall's influence re-creating it elsewhere).
* ⚠⚠ **CLAUSE 10 — an accuracy-regression clause.** *"Any solve's achieved `relres` worse than its
  pre-change value by more than one order."* **Eleven green tokens would have shipped PASS 21.**
  Any future stopping-rule or tolerance change needs it.
* **Test a fix on the single failing object BEFORE committing a battery to it** (§1.-117 leg A).
* **A stalled Newton can be a finished, correct solve** — print `relres` beside `ok` before calling
  anything a failure.

---

## §7 Standing traps

Judge by report **tokens**, never exit codes — ⚠ and a shell `&&` chain that short-circuits leaves
**no report at all** while the task still reports success (hit this session). MATLAB segfaults at
teardown. Never `run()` twin scripts — call BY NAME with CWD = `dd_twin/model/`, through
`run_pf_battery.m` / `run_gate_only.m` / `run_parity.m` / `run_rb3a_probe.m`. `dynatol.f` is a
**stopping** rule; `d.relres` is the **correctness** test. Print `d.ok`/`d.iter`/`d.tolf`/`d.absres`/
`d.fp` **for every solve an item needs, not only the one that has failed before**. A diverged ramp is
a **measurement** — guard on non-finite `relres`. Write each pass as a **successor probe with its own
report**, and **give it a verdict token** (`pf_pereq_probe_report.txt` has none — disclosed at
`FINDINGS_P19.md` §8). Read shares at **launch**, never terminal. The /1000 bridge, written visibly.

**Battery tokens before reading any baseline** — ⚠ two of these CHANGED at §1.-118:
`PF PHASE-0 PROBE: PASS` · `PF PHASE-2 PROBE: PASS` (a FAIL is a regression — stop the session) ·
`PF PARITY … WALLS MISS — MEASURED, ATTRIBUTED` · `PF E2/E3: ALL WALLS PASS` ·
`PF GATES … WALLS MISS — MEASURED, ATTRIBUTED` · `PILOT GATE: ALL PASS` ·
`PARITY 1 … WALLS MISS — EXPECTED AT THIS STAGE` · ⭑ **`PARITY 2 … ALL WALLS PASS`** (was
`WALL FAILURE — T7 LEVEL WALL`; **the old token is now the regression signal**) ·
`PARITY 3 … WALLS PASS` · `CUTOVER PACKAGE … ALL WALLS PASS` · `RB3A PROBE: KILL at K2`.

## §8 Hard rules

Production untouched and authoritative **until cutover** — which is what this stage ends.
R6: a PF path certifies EXISTENCE only. **Never commit/push/branch/stash unless asked.**
**One change at a time.** Comparator bands WARN, gate walls BLOCK. Never impose a stylised fact
against a significant estimate. Register entry per session, memory updated, roadmap ledger updated.
