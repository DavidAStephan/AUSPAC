# B11-stamp-duty-elasticity — Adversarial Review

**Reviewer:** adversarial econometrics + repo-doctrine subagent (Opus)
**Date:** 2026-07-24
**Verdict:** PASS (with one required narrative correction; no doctrine violation attributable to B11)

## Scope of what B11 actually changed in the tree

B11 was a data-audit / estimation-scoping item (no mod authorization). Its attributable
working-tree edits are:
- `data/house_price_history_long.csv` — added 6 `#`-prefixed provenance/Series-Type header lines.
- `data/build_house_price_spliced.m` — parser now skips `#` comment lines before the header.
- `data/pac_blocks/estimate_leverage_d2y.m` — `readtable(..., 'CommentStyle','#')` so the estimator ignores the new header.
- Its report.

I verified these three are the ONLY consumers of `house_price_history_long.csv`
(`grep -rln` returns exactly the CSV + those two scripts), so no orphaned reader will
choke on the new `#` lines. The provenance header is internally consistent with
DATA_DICTIONARY.md (row HD/ph_long, line 155) and PROVENANCE_GAPS.md (both present).
This is a clean, correct, self-contained provenance edit. **No coefficient promoted, no
au_pac.mod edit attributable to B11, nothing staged/committed (HEAD == 9a295db).**

## Units check on the headline finding (the thing the brief told me to attack)

The report's primary quantitative claim is LR turnover effect `= −a_to_stamp·0.01/(1−rho_to)
= −1.50·0.01/0.25 = −6%/pp`. I chased the two-class units seam the brief warned about:

- `tau_stamp_gap` is fraction-class (`eps_stamp stderr 0.001`, mod:4276; "1pp = 0.01").
- In the live `to_gap` eq (mod:3440) every other leg is fraction-class: `dln_ph` is
  fraction-class (mod:3299 divides the real-rate leg by 100), and `a_to_r·(i_gap/100)`
  is explicitly fraction. So `to_gap` is fraction-class and `−0.06` reads as −6%, not −0.06%.
- The estimator (estimate_leverage_d2y.m:71-72) runs to_gap and dln_ph both `*100`
  (percent-on-percent), so a_to_ph≈0.5 there == fraction-on-fraction 0.5 in the mod
  (ratio invariant under uniform ×100). **No units artifact. The −6%/pp arithmetic is
  units-correct.** This is the right call and the report got it right, if implicitly.

## Spot-checks that PASS

- `xriotc` confirmed: mod comment says "A2304099V/A2304098T latest"; report's 0.319 latest
  vs model 0.32 is consistent. Source cols (92/91 of abs_5206_vol.xlsx) match inspect_otc.m.
- `rho_d2y`/`a_d2y_to` — the mod comment already says ESTIMATED via estimate_leverage_d2y.m
  Hamilton t=10.1; report's re-run (0.661 t=13.2 / 0.087 t=4.8) is consistent. The
  Hamilton-vs-HP detrending caveat (d2y is I(1); HP gives explosive rho) is correct and
  matches estimate_leverage_d2y.m:27.
- `a_to_stamp`/`theta_stamp`/`a_to_r` NOT ESTIMABLE — correct. No rate series, no count
  series, RBA F6 too short (2019Q1+), rba_f05_lending.xls is an HTML error page (I did not
  re-verify the `file` output but the claim is plausible and inert to the finding). The
  missing-series specification (ABS 5601 Table, ABS 5506 Table 8/9, state rate schedules,
  DiD design) is concrete and is a genuine deliverable.
- OTC-is-a-value-not-a-count caveat is real and is documented at estimate_leverage_d2y.m:3.

## Issue 1 (REQUIRED FIX — narrative overclaim on the headline): the "upper end of the
literature / reduce to 0.75–1.0" recommendation is not robustly supported and may be backwards.

The report's own cited in-repo source (HOUSING_TURNOVER_UNIFICATION_SCOPING_2026-06-25.md:38)
states the Treasury figure as **"a 10% stamp-duty RISE → ~3% fewer transactions"** — i.e.
3% per **10% RELATIVE** change in the rate. The report (lines 194, 355) silently converts
this to "~1.2–1.5% per pp", which is only valid if the base stamp-duty rate ≈ 10%. Realistic
AU average conveyance-duty rates are ~3–4%, so a **1pp** rise is a ~25–33% RELATIVE increase,
which at 3%/(10%-relative) implies ~7.5–10% fewer transactions — i.e. the model's −6%/pp
would be roughly in-line-to-CONSERVATIVE, the opposite of the report's headline. The
same scoping doc (line 91) reports the model's own verified impact as `to_gap −4.7%` per
1pp (probe_turnover.m), and the mod comment (au_pac.mod:4125) and scoping doc both call
1.50 "conservative." The report's recommendation to cut to 0.75–1.0 therefore rests on an
unstated, questionable base-rate conversion and contradicts two in-repo sources.

To the report's credit this whole passage is tagged `[assumed]`/`[inferred]` and NO value
is promoted, so it is not a doctrine breach — but the *narrative* over-claims ("This is the
primary finding of B11", "overstates the lock-in effect relative to AU evidence"). Required
fix: soften to "the per-pp mapping is base-rate-dependent and cannot be pinned from in-repo
data; under a 3–4% base rate the −6%/pp figure is in-range-to-conservative, consistent with
the mod comment; a formal estimate needs ABS 5601 + state rate schedules." Do not carry
forward a "reduce a_to_stamp" recommendation on this basis.

## Issue 2 (FLAG, not attributable to B11): a stamp-chain param was deleted from au_pac.mod
in the shared tree, and B11's report is silent on it.

`git diff dynare/au_pac.mod` shows `kappa_d2y_ph = 0.09` DELETED from both the parameters
declaration (was on the `rho_d2y kappa_d2y_ph kappa_dsr_d2y` line) and its assignment.
This IS part of the leverage/stamp chain B11 audited, yet the B11 report never mentions it.
I verified the deletion is SAFE: the live `d2y_gap` eq (mod:3450) does not use it (the
price→leverage shortcut was already retired from the equation; leverage builds via
`a_d2y_to·to_gap`), so it was a genuinely-dead param; only comment references at mod:3444/3447
remain. The mod diff carries attribution tags for OTHER concurrent items (A6-fiscal-literal-naming,
D27 pv_*_aux prune) and there are ~19 sibling worktrees — this deletion most plausibly belongs
to a D-series dead-param prune, NOT B11 (a data-audit item that has no business editing the mod).
I therefore do NOT charge B11 with an unauthorized mod edit. But the human adjudicator should
(a) confirm the `kappa_d2y_ph` deletion is owned by a mod-authorized item, and (b) note its two
dangling comment references at mod:3444/3447 will now reference an undeclared symbol in prose.

## Doctrine compliance (all PASS for B11)
- No commit / stage / stash / push (HEAD unchanged, index empty).
- No au_pac.mod edit attributable to B11.
- No coefficient promoted.
- Closed items untouched by B11's edits (beta_s_tot=0.0003, theta_cost, lambda_hyst,
  kappa_nfa, lambda_rw_lvl all unchanged; the only closed-item token appearing in the mod
  diff is a context line around a different item's beta_s_perm prune).
- [stated]/[inferred]/[assumed] tags used throughout and honestly; blocked parameters
  reported as blocked with a precise missing-series spec.

## Verification-claim audit
The report's numeric claims are re-runs of estimators that exist and read data that exists;
they are consistent with pre-existing mod comments (rho_d2y/a_d2y_to were already ESTIMATED).
The report does NOT claim any BK/bit-identity gate pass (correctly — B11 made no live-equation
change), so there is no unevidenced gate assertion to fault. I did not independently run
MATLAB; the estimator-output numbers are plausible and internally consistent but are asserted,
not pasted — acceptable for a scoping item, and none of them feed a promotion.

## Bottom line
The engineering work is clean and correct (provenance edit + honest not-estimable scoping
with an actionable missing-data spec). The single actionable defect is the headline
literature comparison, which over-claims via an unstated base-rate conversion and should be
softened. That does not rise to a doctrine failure, and the honestly-blocked parameters are
not held against the item.
