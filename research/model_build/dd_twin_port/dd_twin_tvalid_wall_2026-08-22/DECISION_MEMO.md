# DECISION MEMO — ⛔ Checkpoint A, ruling 2: the fine-partition `T_valid` wall redesign

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 20b4c6e6 (WORKING TREE DIRTY — §1.-85/-86 uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

**Stage 2 of the roadmap. Evidence, options, costs, recommendation — NO ruling taken.
Whatever is ruled: T2/T3 availability at the fine horizon must be re-read under the
new criterion, and any new wall needs its visible-failing negative control (both are
roadmap requirements, restated here so the ruling carries them).**

## The question

`T_valid` = the last quarter the no-shock baseline keeps every demand share inside
[0.5×, 2×] of its launch value — the guard, since §1.-77, against reading long-run
walls off a degenerate composition. §1.-84 re-read it on the finer partition (mining
and non-mining investment separated): **fine Q59 vs coarse Q520**. What exits at Q59
is mining's share completing a **settled 2.01× transition** — the [0.5×,2×] band
GRAZES a transition that PARKS, and reads it as degeneracy. Is the criterion
restated, and how?

## Evidence on file

* `tot_parking_report.txt` STEP 3 (report-only, §1.-84): mining share launch 0.0286 →
  max 0.0619 (2.162×) → terminal 0.0576 (**2.012×**) — "a COMPLETED TRANSITION the 2×
  band GRAZES, not a divergence". At Hf = Q59: T2 parking reads 5.496e-03 and T3
  elasticity misses by 3.710e-02 — **both UNAVAILABLE (the mining EC needs Q346)**,
  re-opening exactly the T2/T3 unavailability §1.-82 closed; T4/T6 still pass at Q59.
* The §1.-86 PF gates measured the same transition from the forward side: mining's
  long-run elasticity at Q190 is already 0.9948 vs the imposed 0.9949 — the
  transition converges to the right place; it is just slow.
* The counter-case the guard exists for is archived: the pre-§1.-82 drift baseline
  (`au_pcom_drift` = +0.010012/q, P0 record in
  `research/model_build/dd_twin_port/dd_twin_commodity_drift_2026-08-21/`) sends mining's share to 1.11 of
  GDP — genuine degeneracy, and any restated criterion must still catch it.

## Options and costs

**A — codify the status quo**: the coarse partition is the verdict horizon; the fine
read stays report-only. Cost: the §1.-84(5) objection stands unanswered — an
offsetting composition shift *inside* an aggregate is invisible to the wall, so every
long-run wall read at Q520 sits on a path where mining is ~2× launch, benign now,
unguarded the next time a block is added or re-estimated. Benefit: zero work; no wall
churn while stages 3–4 are about to move every share anyway.

**B — exit-without-settling on the fine partition (RECOMMENDED).** A share outside
[0.5×, 2×] of launch invalidates the horizon only if it is NOT SETTLING — operational
test at and after the band-exit quarter: its distance to its own late-window parked
value must be shrinking (equivalently, late-window |dlog share| below a stated
floor). Mining's parked 2.012× passes; the archived P0 drift baseline (share still
compounding at exit) fires. **Negative control, natural and archival**: re-add
`au_pcom_drift` as a parameter override and the criterion must fire — the visible
failure the roadmap requires, using the recorded pathology rather than a synthetic
one. Cost: one derivation (the settling test) plus the control run; the band remains
launch-anchored so no per-share attractors are needed. Then re-read T2/T3
availability at the resulting fine `T_valid`.

**C — band on the PARKED share**: [0.5×, 2×] around each share's own settled value
where an error correction defines one, launch value otherwise. Cost: requires
deriving a parked value per share (only mining has a clean one today; each new block
adds a derivation); and a share drifting slowly toward a distant parked value passes
quarters it should not. Benefit: conceptually cleanest reading of "the baseline is
representative of its own long run".

Not an option: widening the band to [0.5×, 2.5×] — that is fitting the wall to the
measurement (the never-widen discipline; nine restatement instances on the record,
zero widenings).

## Recommendation

**B.** It preserves the band's purpose (catch degeneracy), stops it misreading a
settled transition, needs one test rather than per-share attractors, and its negative
control is the project's own archived failure. Timing note: if ruling 1 flips
`opts.trend`, the criterion lands in the same re-derivation session so `T_valid` is
derived once under both changes.

**STOP — no ruling taken by this session.**

---

## ⛔ PRINCIPAL RULING (2026-08-22, recorded at register §1.-87)

**Option B — exit-without-settling on the fine partition.** A share outside
[0.5×, 2×] of launch invalidates the horizon only if NOT settling; negative control =
the archived §1.-82 `au_pcom_drift` override, which must fire visibly. T2/T3
availability re-read under the new criterion. Implemented in the ruling-1 execution
session (the flip session) so `T_valid` is derived once under both changes.
