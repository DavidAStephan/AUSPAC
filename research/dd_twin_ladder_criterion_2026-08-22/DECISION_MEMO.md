# DECISION MEMO — ⛔ Checkpoint A, ruling 3: the ladder-criterion restatement

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 20b4c6e6 (WORKING TREE DIRTY — §1.-85/-86 uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

**Stage 2 of the roadmap. Evidence, options, costs, recommendation — NO ruling taken.**

## The question

`pf_phase2_probe`'s walled horizon ladder (rungs 40..160) requires the steps
|IRF_{k+1} − IRF_k| to be **monotonically decreasing and geometric**. §1.-85's blip
attribution (verdict M) established that the object being tested is the |·| of a
**signed, mixed-sign-mode superposition**, which generically stalls repeatedly — so
the criterion fails on behaviour that is a property of a healthy model. Restate it,
or retire it?

## Evidence on file (`pf_phase2_report.txt`, `pf_blip_report.txt`)

* **The walled ladder fails at the same 80→100 rung every run** (steps 4.14e-04 →
  8.04e-04) and its failure is ATTRIBUTED: the worst-quarter error changes SIGN
  between rungs 60 and 80 and its decay stalls at rung 100 — verdict M, the model's
  own mixed-sign PE truncation loadings (five hosts load −, four +). The harness is
  acquitted by measurement (cold-vs-warm 3.6e-13 pp; a termPE = 0 control ladder
  reproduces the blip).
* **The report-only continuation shows a SECOND stall at rung 180** (step ratio 1.207
  at ~1.2e-05 pp, above the ~1e-8 dust floor) — the single-crossing reading is
  REFUTED (§1.-85(4)), so any criterion assuming one crossing is already dead. Later
  wobbles (rungs 280–340, ratios up to 1.269) sit AT the arithmetic dust floor.
* **LEG C's own G3 form does not have the defect and now PASSES**: T = 200 vs 400
  over the reported window, 1.183e-04 against the unwidened 1e-3 wall (~8× margin);
  40-quarter parity sub-window 3.540e-05. The probe's verdict logic was always
  okC-OR-okLAD — the ladder is belt-and-braces by construction.
* The ladder's one load-bearing OUTPUT is the horizon DISCLOSURE: the geometric
  extrapolation (1.201e-04 relative) quoted, alongside LEG C's 1.183e-04, with every
  forward number. Both stalls sit orders of magnitude below the 1e-3 wall in absolute
  terms (1.2e-05 pp at rung 180 vs a 0.197% peak).

## Options and costs

**A — retire the walled ladder to REPORT-ONLY (RECOMMENDED).** LEG C's G3 form at
T = 200/400 becomes the sole wall; the ladder keeps running unchanged as a diagnostic
and keeps producing the extrapolated-residual disclosure. Cost: one independent wall
fewer — but "independent" overstates it: both constructions measure horizon
dependence of the same IRF, and a wall that generically fails on attributed-healthy
behaviour provides alarm fatigue, not protection (every future PASS requires re-explaining
a standing FAIL line). The disclosure pipeline is unchanged.

**B — envelope restatement.** Wall on the decaying ENVELOPE of |steps| (running max
over remaining rungs must decay; rho fit to the envelope; extrapolated residual
< 1e-3 relative). Robust to stalls; keeps a second wall. Cost: a new pre-registered
form, a new visible-failing negative control (a deliberately short-horizon
configuration), and permanent maintenance of a wall whose content duplicates LEG C's;
the envelope's rho is noisier than LEG C's single comparison (the 280–340 dust
region must be floored explicitly or it poisons the fit).

**C — signed-error criterion.** Track the signed worst-quarter error and require
decay after the final sign change. Presented because the roadmap names it;
NOT recommended: the 180 stall shows crossings recur, so "after the final sign
change" is not identifiable from any finite ladder — the criterion inherits exactly
the defect it was meant to cure.

## Recommendation

**A.** The M attribution makes non-monotone steps a property of the model, not a
defect signal; LEG C now passes with 100 quarters of headroom beyond the reported
window and 8× margin under an unwidened wall; and the ladder's real value — the
horizon-error disclosure — survives retirement intact. If the principal wants
belt-and-braces retained, B is the workable form and C is not.

**STOP — no ruling taken by this session.**

---

## ⛔ PRINCIPAL RULING (2026-08-22, recorded at register §1.-87)

**Option A — the walled ladder is RETIRED TO REPORT-ONLY.** LEG C's G3 form
(T = 200/400, unwidened 1e-3 wall) becomes the sole wall; the ladder keeps running as
a diagnostic and keeps producing the extrapolated horizon disclosure. Verdict-logic
change lands in the ruling-1 execution session (which re-runs `pf_phase2_probe`
anyway); it moves no numbers.
