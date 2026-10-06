# Next session: investigate the IRF and forecast issues of the dd-form model

Invoke with: *"read and implement research/model_build/programmes/irf_issues_workflow_2026-10-01/WORKFLOW_IRF_ISSUES.md"*

## Read first, in this order

1. **`FINDINGS.md`** (this folder): the inventory of every issue, each with an ID, its evidence and a verification tag.
   - 18 model-behaviour findings: M1–M18.
   - 7 comparison-instrument findings: C1–C7.
   - 10 forecast-evaluation findings: F1–F10.
   - Tags: `V` re-derived by the session lead; `R` reviewer-stated; `I` an inferred mechanism; `E` from the forecast evaluation.
2. **`WORKFLOW_IRF_ISSUES.md`** (this folder): the workflow.
   - §0 the rules;
   - §1 the phase map IR0–IR10;
   - §2–§7 a protocol per phase and per finding;
   - §8 the ledger rows;
   - §9 the traps;
   - §10 the effort.
3. **CLAUDE.md** and the register's newest entries (`research/open project issues.md` §1.-717 down to §1.-701), for rulings only.

## The two HIGH model findings to keep in view

- **M1:** a permanent productivity rise RAISES CPI inflation after the first year, in every regime.
  - Prime suspect: `AU_PIW_GAP` (`consumption_joint.mod:2570`) nets the productivity step in one quarter only, while wages catch up over
    several.
- **M2:** a 100 bp tightening produces an inflation overshoot as large as the initial fall at about Q20, and a price-level round trip.
  - Prime suspect: the PPP correction in `AU_E_L` acting as a price-level anchor.

Both are hypotheses (`I`). IR2 tests them against named alternatives; do not assume them.

## Order

1. **IR0:** setup, tools and re-verification of every `R`/`I` item. Take rulings R-IR1..R-IR4 with AskUserQuestion.
2. **IR1:** fix the comparison instrument first. C1 (the nominal pin that never releases), C2 (the fiscal rule that is not actually held)
   and C3 (shock sizes) contaminate several M findings. Re-run the comparator and re-score which M findings survive.
3. **IR2:** Tier-0 diagnosis in R0 on scratch copies, cluster by cluster: A nominal → B labour → C persistence → D open economy →
   E accounting/data → F numerics/tools.
4. **IR3:** rulings per cluster, with every decision rule fixed BEFORE the build.
5. **IR4–IR9:** the fix rows (data and tools first). Each LIVE row gets a prereg, verifier read (a), a mini, an adjudication, verifier
   read (b) and LAND/REVERT. A phase battery per phase.
6. **IR10:** the record battery, the comparator re-run, the forecast T0 re-check (reporting only), DISCLOSURES, the register and memory.

Stop and report at the end of each phase, with a register entry for that phase (from §1.-718).

## Rules that bite here

- **Bands are warnings.** Never tune a magnitude toward a paper. A fix lands on sign, shape, accounting or definition grounds, by a
  decision rule ruled in advance.
- **Closed items stay closed.** That includes the insulated belief VAR (M11), `alpha_c_r = 0` (M5/M6), LB1 (R153), CS1 (R155) and the
  world-demand half-delivery (M8 is timing only). A fix that reopens one goes to the principal saying so.
- **Diagnose in R0 first**, with scratch parameter switches. Make equation edits only in a scratch clone, through the block `.mod` and
  the pilot.
- **Judge every run by its report token and the mtime of what it wrote**, never by an exit code.
- **Never commit unless the principal asks.** `archive/` is frozen.
