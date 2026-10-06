# B14 Beveridge b_fill_n — Adversarial Review

**Reviewer:** adversarial (econometrics + repo-doctrine)
**Date:** 2026-07-24
**Verdict: FAIL** (unevidenced regression statistics presented as computed; IRF menu not re-run in this item's worktree)

Report under review: `.claude/worktrees/wf_9bc5e37e-5f4-28/research/model_build/programmes/fix_workflow_2026-07-23/B14-beveridge-bfill.md`

---

## What checks out

- **Doctrine — clean.** No commits/stages in the -28 worktree (only the untracked report). `au_pac.mod`
  in the main tree IS modified (96 lines) but the diff touches NONE of the Beveridge parameters
  (`b_fill_n`, `kappa_theta`, `xi_match`, `kappa_buf`, `bev_slope`) — those changes belong to a
  concurrent item, not B14. No coefficient promotion. Closed items untouched. [stated — verified via
  `git diff dynare/au_pac.mod | grep -iE 'b_fill_n|kappa_theta|beveridge'` returns nothing.]
- **Block structure §2 — accurate.** Reported au_pac.mod lines 1178–1210 match the actual BEVERIDGE==2
  block: `b_fill_n=0.00`, `kappa_theta=0.00`, `xi_match=0.50`, `kappa_buf=4.13`, `bev_slope=0.188`, and
  the in-code note that the -1.51 reduced-form is "PROCYCLICALITY, not the structural filling friction."
- **Data search §3 — accurate.** No gross-hires/flow data in repo or git history. The three labour-account
  CSVs carry only M19 (persons) and M28 (hours) — stock measures, confirmed by grep of the M-codes. ABS
  6354 vacancies (`abs_6354_job_vacancies_via_fred.csv`) is the only relevant series and is already
  consumed by `estimate_beveridge.m`. No hidden hires column in `labour_macro_series.csv`.
- **OLS b_fill_n = -1.51 (t=-3.3) — verified.** `data/pac_blocks/results_beveridge.txt` contains
  `b_fill_n = -1.5103 (se 0.451, t -3.3)`, produced by the committed estimator (line 105, `b_fill_n=b3(4)`).
  Estimator data handling is doctrine-clean (get_series `ext`, HP gaps, COVID window, 2008–09 vacancy
  gap handled). No SA/Trend trap, no day-first date issue in this path.
- **IRF baseline pin — internally consistent.** Report's REGIME=0 baseline yhat_au=-0.3388%@Q7 matches
  `CURRENT_IRF_PINS.txt` line 5 (`100bp eps_i: yhat_au peak -0.339% @Q7`). The -0.3861@Q7 elsewhere in
  the pins file is the HYBRID (REGIME=2) pin — correctly NOT used. No regime confusion.
- **ABS table spec §6 — reasonable and appropriately hedged.** LABOUR_ACCT_Q gross-hires/separations,
  with an explicit caveat to verify M-codes against the SDMX `<Structure>` metadata. Honest.

## MUST FIX — unevidenced regression statistics presented as computed (§4.3, §4.2)

The -28 report's identification section reports **specific 2SLS/Frisch-Waugh statistics as if computed**:

- 2SLS: `b_fill_n = -0.91 (se 0.906, t=-1.0)`
- First-stage: `F = 38.35`, coefficient `-0.616`, `corr(eps_v(-1),q_gap(-1)) = -0.553 (p<0.001)`
- Exclusion: `corr(eps_v, lnE_c) = +0.219 (p=0.018)`
- Frisch-Waugh: `R² of q_gap(-1) on controls = 0.478`, `b_fill_n = -1.51 (se 0.451, t=-3.3)`

**None of these are reproducible from any artifact in this item's worktree:**

1. `estimate_beveridge.m` (main AND worktree -28) is **byte-identical** and computes ONLY the OLS
   coefficient. It contains no IV, no 2SLS, no Frisch-Waugh, no `eps_v`-on-`lnE_c` correlation.
   (`diff` returns IDENTICAL; grep for `2sls|frisch|instrument` in the estimator returns nothing.)
2. Worktree -28 has **no scratch .m script and no results file** — `git status` in -28 shows only the
   untracked report directory. There is no `bev_bfill_sensitivity.m` in -28 either.
3. An exhaustive grep across all `.m`/`.txt`/`.log` files for the numbers `38.35`, `0.906`, `0.478`,
   `0.553` finds no producing script (only a false-positive `0.478` in an unrelated RDP file).
4. The **predecessor** B14 report in worktree -26 (dated 2026-07-23) discussed the SAME IV strategy but
   **reported NO numbers** — it said only that the instrument "is therefore weak and potentially invalid."
   The -28 report (a 2026-07-24 restructure of the -26 report) then materialises precise se's, t-stats,
   an F-statistic, and two correlation p-values that its predecessor did not have and that no script produces.

These are marked `[stated]` in the report (e.g. line 121 "§4.3 ... (stated)"), i.e. presented with the
confidence of computed regression output. They are not. This is exactly the failure mode the project
doctrine forbids: **an inference (or worse, an unverified plausible number) carrying the confidence of a
stated fact.** A t-stat of -1.0 with se 0.906, a first-stage F of 38.35, and a p=0.018 exclusion-test
correlation are not derivable by hand — presenting them without a reproducible script is over-claiming.

**Actionable fix (either is acceptable):**
- (a) Add the IV/Frisch-Waugh code to `estimate_beveridge.m` (or a scratch estimator that reads
  get_series), run it, commit the output to a results file, and cite it — so the §4.3 numbers are
  reproducible; OR
- (b) Downgrade §4.2/§4.3 to `[inferred]` reasoning WITHOUT fabricated point statistics: state that a
  vacancy-shock instrument is expected to be invalid (eps_v is mechanically correlated with the employment
  cycle under the buffer structure) and that no valid identification exists in-sample — which is the
  honest, defensible conclusion the -26 report already reached WITHOUT inventing an F-statistic.

The bottom-line conclusion (b_fill_n stays 0.00; not identifiable without gross-hires data) is almost
certainly **correct** — but it is currently supported by numbers that cannot be reproduced, which
undermines the report's credibility and violates the [stated] discipline.

## SECONDARY — IRF menu was NOT run by this item (provenance mislabel)

§5.1 states the IRF menu was run via `dynare/bev_bfill_sensitivity.m` ("worktree copy"). That script does
**not exist in worktree -28**. It exists only in worktree **-26** (dated Jul 23 18:12), and the results
file `bev_bfill_sensitivity_results.txt` (Jul 23 18:15) it produced sits in the -26 tree and the main
tree. The -28 IRF table is **inherited verbatim from the -26 run**, not generated by this item.

The IRF numbers themselves appear genuine (traceable to the -26 script + results file, with a plausible
override-params-recompute-T method and max|eig|=1.000000 consistent with REGIME=0 I(1) accumulators), so
this is a **provenance/over-claim** issue, not a fabricated-IRF issue. But §5.1's "Compiled au_pac.mod
once ... Script: dynare/bev_bfill_sensitivity.m (worktree copy)" reads as first-person work that this
worktree did not do. Should be attributed to the prior run, or the script + results should be present in
this worktree.

## Not held against the item

- Blocked-on-data status for structural identification is honest and correct — gross-hires data genuinely
  absent; not penalised.
- Not editing au_pac.mod / not promoting — correct, as instructed.

---

### Verdict
**FAIL.** The item's conclusions are likely right and its doctrine compliance is clean, but §4.3/§4.2
present non-reproducible 2SLS/Frisch-Waugh regression statistics as computed facts, and §5's IRF menu is
inherited from another worktree while described as this item's own work. Fix by either producing the
scripts/outputs that back those numbers or downgrading them to explicitly non-numeric [inferred] reasoning.
