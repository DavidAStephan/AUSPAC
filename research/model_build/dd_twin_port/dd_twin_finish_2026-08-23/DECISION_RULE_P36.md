# DECISION RULE — PASS 36 (dd-twin driver STAGE 4, second attempt: W3e)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

**Pre-registered BEFORE any edit or re-run.** ⛔ **NOT EDITED AFTER THE RUN.** `DECISION_RULE_P35.md`
is **not edited**; its verdict `ATTRIBUTION UNPROVEN` stands as PASS 35's record, and the report is
preserved at `w3e_probe_P35_UNPROVEN.txt`.

---

## §0 ⛔ WHY PASS 35 CAME OUT UNPROVEN, AND THE RULING THAT AUTHORISES A SECOND ATTEMPT

PASS 35's probe **worked**. `K1` (both solves inside the unwidened 1e-10 wall: 4.417e-16 and
3.996e-11) and `K2` (it reproduces W3e's own published ratios to **1.3e-05 … 4.2e-05** relative)
both passed, so it **was** measuring the shipped object. **Three of four predictions held**:

* **T1 TRUE** — both nominal levels still drifting at Q190: `AU_W` **5.824e-05**, `AU_PQ` **5.086e-05**.
* **T2 TRUE** — a **COMMON** drift: the two agree to **1.145x**.
* **T4 TRUE** — every real host settled below the smaller nominal drift.
* **T3 FALSE** — the real wage's drift is **6.9x** below the smaller nominal drift, against a
  predicted **≥10x**.

⚠⚠⚠ **T3's "10x" WAS A TYPED MULTIPLE OVER A SEPARATION I HAD NOT MEASURED — K7's OWN CLASS, AND
THE THIRD TIME IN THIS CHAIN THAT ONE OF MY RULES HAS DONE IT** (P30's K1: a relative wall over an
absolute floor; P31's C-a: a 100x drop-one cut). **And the right test was never a fixed multiple.**
D3's claim is not "the real wage is 10x quieter than the nominal levels"; it is that **the real
wage belongs with the real variables and the nominal levels stand apart**. That is a
**classification**, and a classification tested with a typed ratio is the same defect wearing a
different hat.

**THE RULING (driver S-4 requires one before a second attempt):** T3 is replaced by a
**threshold-free, data-determined partition**, specified below **before** it is applied, and PASS
35's verdict is left standing as recorded.

## §1 THE REPLACEMENT — a maximum-gap partition, with no number in it

Sort every measured Q190 drift `|g|`. Compute the ratio between each pair of consecutive values.
**The largest such ratio is the group boundary.** Assert that the boundary separates
`{AU_W, AU_PQ}` from **everything else, the real wage included**.

⭑ **THERE IS NO THRESHOLD ANYWHERE IN THAT TEST** — the partition is chosen by the data, and the
assertion is about *which side each series lands on*. It is falsifiable in the obvious way: if the
real wage grouped with the nominal levels, or if the largest gap fell inside the real block, the
test fails.

⚠ **AND IT IS NOT A WEAKER TEST THAN T3, WHICH IS WHY THIS IS A CORRECTION AND NOT A WIDENING.**
The relevant comparison is the boundary gap against the *largest gap anywhere else in the
ordering*. From PASS 35's own numbers the sorted drifts are

`AU_W 5.82e-05 · AU_PQ 5.09e-05 ‖ real wage 7.38e-06 · AU_HH_COR 6.04e-06 · AU_G 3.90e-06 ·
AU_M 2.08e-06 · AU_X 9.86e-07 · AU_IH 4.31e-07 · AU_N 1.78e-07`

so the boundary gap is **6.89x** and the largest gap *anywhere else* is **2.43x**. The partition is
decided by a factor of **2.8**, not by a number I chose.

## §2 A SECOND MEASUREMENT PASS 35 MADE POSSIBLE AND DID NOT SCORE

P-6 was **withheld** and the answer is **NOT ACCELERATING**: `g(190)/g(100)` is **0.4289** (`AU_W`)
and **0.3881** (`AU_PQ`) — the nominal drift **DECAYS**.

⭑⭑ **THAT REFINES D3 AND THE REFINEMENT MATTERS ENOUGH TO BE ITS OWN TEST.** D3 is recorded as a
*nominal-level **unit root***. A true unit root does not decay at all. These do, at a **half-life of
~74 quarters (`AU_W`) and ~66 quarters (`AU_PQ`)** — so what the twin actually has is a
**NEAR**-unit-root: the nominal level *is* eventually pinned, just on a horizon far beyond the
Q190 window and beyond any policy horizon. **T5** below measures it rather than asserting it.

## §3 PREDICTIONS

* **P-1** The maximum-gap partition puts exactly `{AU_W, AU_PQ}` above the boundary and everything
  else — real wage included — below it.
* **P-2** The boundary gap exceeds the largest within-group gap by at least a factor of 2.
* **P-3** **T5**: both nominal half-lives are finite and lie between **40 and 120** quarters, so the
  drift is a **near**-unit-root and not an exact one.
* **P-4** K1 and K2 pass again, and the recomputed ratios are **bit-identical** to PASS 35's
  (nothing in the model or the solve changed between the two runs).
* **P-5** W3e stays **FALSE**; no wall, cut or tolerance is touched.
* ⭑ **P-6 — WITHHELD.** I am not predicting whether the two half-lives agree with each other as
  closely as the *drifts* do (1.145x). If they diverge materially, the "common nominal drift"
  reading is weaker than T2 alone suggests, and the report must say so.

## §4 KILL CLAUSES

* **K1/K2** as PASS 35: solves inside the unwidened 1e-10 wall; W3e's published ratios reproduced
  to <1e-3 relative. Failure → VOID.
* **K3** Any battery token moves → **S-1**. **K4** Check T/U/V/W/X red → halt.
* **K5** Writes confined to `dd_twin/probes/`, `research/dd_twin_finish_2026-08-23/`, the three
  record files, `dd_twin/*.log`.
* **K6** ⭑ **IF THE PARTITION DOES NOT COME OUT AS P-1 PREDICTS, THE VERDICT IS `UNPROVEN` AND
  STAYS THERE.** No third criterion is invented in this pass. Stage 4 would then exit with W3e red
  and an explicitly incomplete attribution, which is a permitted outcome (driver §0
  non-negotiable 1) and a better one than a story.
* **K7** No typed absolute tolerance on an unmeasured floor. ⚠ P-3's 40–120 band **is** a typed
  band and I am naming it as such: it is a **prediction**, scored and reported, and **no verdict
  turns on it** — the half-lives are printed whatever they are.

## §5 MAY / MAY NOT

**MAY**: edit `dd_twin/probes/w3e_probe.m` and re-run it; write under
`research/dd_twin_finish_2026-08-23/`; update the three record files.

**MAY NOT**: ⛔ widen, re-scope or delete **W3e**, its **5e-2 wall**, or its **`ec >= 0.05` cut**;
edit `DECISION_RULE_P35.md`; touch production, `dd_twin/model/`, `dd_twin/blocks/`,
`dd_twin/gates/`, `dd_twin/parity/`, any tolerance or default; fix D3; commit, push, branch, stash.
