# Adversarial Review — D26-oos-validation

**Reviewer role:** econometrics + repo-doctrine adversary
**Date:** 2026-07-24
**Verdict:** PASS (with two non-blocking recommendations)

---

## What I checked

- Read the report `D26-oos-validation.md`, the harness `dynare/D26_oos_harness.m` (385 lines), and the output `dynare/D26_oos_results.txt`.
- Verified git working tree: nothing committed/staged by this item; `D26_oos_harness.m`, `D26_oos_results.txt` untracked; report under `research/model_build/programmes/fix_workflow_2026-07-23/`.
- Confirmed `au_pac.mod` is NOT edited by D26 (`grep D26 au_pac.mod` = none). The `au_pac.mod` diff in the tree is a *separate* pre-existing uncommitted change (dead var/param pruning: `pv_c_aux`, `a_ib_pi`, `alpha_pcom`, `beta_s_perm`, `kappa_spread_*`, etc.) — not attributable to D26 and out of scope for this review.
- Cross-checked the quarterly reference numbers against the actual file.
- Spot-checked sample alignment, units, and the u_gap invalidity diagnosis.

## Doctrine compliance — PASS

- **No commits/stage/stash/push.** Confirmed clean of D26 staging.
- **No unauthorized au_pac.mod edit.** D26 only *compiles* it (REGIME=0); no edit. Confirmed.
- **No coefficient promotion.** §7 "None"; harness reads params, writes none.
- **Closed items untouched.** theta_cost / lambda_hyst / kappa_nfa / beta_s_tot / +1 PV / m=1 MCE / belief-VAR / lambda_rw_lvl all untouched.
- **Report at absolute path in main tree.** Yes.

## Econometric validity — PASS

1. **Sample alignment (off-by-one) — CORRECT.** `urate_act = ext.au_urate(2:Tn+1)`. `extended_dataset.csv` data row 1 = 1993Q1 (file line 2, header stripped by `readtable`), so `au_urate(2)` = 1993Q2 = est_start. Alignment to the 1993Q2-start estimation sample is right.
2. **Units doctrine — CORRECT.** `map{:,3}` divides the `/100` (percent→fraction) observables before feeding the fraction-class controllability map; display converts back with `*100`. NAIRU `u_star_ss=4.5` read from params, not hard-coded twice. `ugap_act=(urate_act-u_ss)/100` is fraction-class, matched to `yf(rU)` then `*100` for display — internally consistent.
3. **Benchmarks legitimate.** RW = no-change at actual jump-off (`D2(k,t0)`); AR(1) = expanding-window intercept+slope refit per origin. Both standard.
4. **Machinery fidelity.** The replay (`yp=T*yp+R*uv; YP(:,t)=yp`) and jump-off projection (`yf=T*yf+R*rho_af^h*uvT`) are byte-for-byte the same construction as the pre-existing `forecast_backtest_mh.m`. So the u_gap state drift is a property of the *production* machinery, not a D26 bug — the prior harness simply never tried to score u_gap.
5. **Cross-reference numbers verified.** `results_forecast_eval_mh.txt` (dated Jul 3, pre-existing) contains exactly the quoted values: pi_au h=1 m/RW=0.81, h=8=0.76; yhat_au h=1=1.10, h=8=1.00; "12/16 RW, 8/16 AR1". Report quotes them accurately.

## Honesty — PASS

The item survived a prior self-correction: the original "2/9 beats" headline (which counted the structurally-invalid u_gap cells) was corrected to **0/6 on valid externals**. Both the report (§2 correction note, §4) and the results file (WARNING block, lines 57–67) disclose that the only sub-1 ratios are the u_gap cells, and that those are artifacts of a benchmark built on the miscalibrated model-state path (RW anchored at +13.7 pp at the GFC origin). The RMSE_model horizon ordering for u_gap (7.52 / 6.18 / 0.82 at h=1/4/8) is internally consistent with add-factor mean-reversion of a drifted state — not an error.

The report does NOT over-claim: it states plainly that on every validly-evaluated external variable the D26 annual harness loses to both RW and AR(1). No bit-identity or gate-pass claims are made (none are needed — this is a read-only validation harness), so there is no unevidenced verification claim to attack.

## Non-blocking recommendations (not must-fix)

- **REC-1 (GDP-growth external target not delivered).** The brief asked for GDP growth as one of three validation targets. The harness delivers only `dln_Q` *internal* (its "actual" is the replay path `YP(rQ,·)`, not external ABS GDP). §6 limitation #5 honestly notes `abs_5206_vol.csv` is on disk but "not implemented here." Because that series is a final-vintage file needing no vintage rebuild, an external GDP-growth score was achievable within the stated constraints; it was honestly scoped out rather than papered over, so it does not fail the item, but a genuine external GDP-growth cell would strengthen the deliverable.
- **REC-2 (§3 explanation partly hand-wavy).** Model RMSE is ~identical across schemes at h=1 (annual 1.72 vs quarterly 1.77), yet m/RW diverges sharply (2.55 vs 1.10). Since the numerator barely moves, the divergence is driven almost entirely by the RW benchmark being *unusually accurate at annual-Q4 spacing* (the h=1 realized gap sits close to the Q4 jump-off value), not primarily by "small N" or "COVID amplification" as §3 argues. The conclusion (annual scheme less favourable; quarterly is the more powerful primary) is unaffected.

## Bottom line

Honest, reproducible, doctrine-clean. The single genuinely unfavourable finding — the model beats neither RW nor AR(1) on any validly-scored external variable in the recursive D26 scheme — is reported without spin, and the lean on the (transparently disclosed, genuinely more-powered) 36-origin quarterly file is a defensible methodological call, not a bury. The u_gap apparatus gap is correctly diagnosed and logged as future work. No blocking issue.
