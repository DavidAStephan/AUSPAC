# C16 Commodity-Currency De-Double-Counting — Adversarial Review (FINAL)

**Reviewer pass:** post-pass-2 (report at C16-commodity-currency-decomp.md, 18,683 bytes)
**Date:** 2026-07-24
**Verdict: PASS** (with two non-blocking notes; the load-bearing deliverable is sound)

## What was checked

- Read the main-tree report, `c16_irf_results.txt`, the C16 MATLAB script (worktree wf_9bc5e37e-5f4-19), the RF estimator `estimate_rer_commodity.m` and its `results_rer_commodity.txt`, the live s_gap equation in au_pac.mod, and the full au_pac.mod working-tree diff.

## Doctrine compliance — PASS

- **No C16 model edits.** au_pac.mod IS in the working-tree diff, but every hunk belongs to OTHER items (A6-fiscal-literal-naming: `alpha_tauG_y`/`alpha_bG_y`/`rho_wealth_smooth`; D27-dead-object-pruning: pv_*_aux removal). The commodity params `beta_s_tot=0.0003` (line 1298) and `theta_rer_com=0.107` (line 1305) are UNCHANGED. The report's "No model files were changed [by C16]" is accurate.
- **Closed item respected.** beta_s_tot untouched. The report explicitly declines to promote and states the analysis is the deliverable.
- **No commits/stage/stash from C16.** Working tree only.
- Report correctly located in the main tree at the absolute path (pass-2 fixed the earlier worktree-stranding compliance failure).

## Numeric re-derivation — all headline numbers reproduce

| Claim | Re-derived | Match |
|---|---|---|
| RF beta = +0.0624 (t=3.10, N=175) | results_rer_commodity.txt line 4 | EXACT |
| Q1 elasticity +0.0188 | 0.1884/10.00 = 0.01884 | EXACT |
| Q4 elasticity +0.1385 | 1.7029/12.2918 = 0.13854 | EXACT |
| Q13 elasticity +0.8418 | 4.1460/4.9251 = 0.84181 | EXACT |
| CF_B0 share Q4 = 22% | 0.3675/1.7029 = 21.6% | OK |
| delta_bst share Q4 = 78% | 1.335/1.703 = 78.4% | OK |
| CF_B0 share Q13 = 79% | 3.2591/4.1460 = 78.6% | OK |
| Mechanical rho_s seed Q4 ~1.04pp (61% of BASE) | iterated rho_s=0.775 * beta_s_tot*pcom_gap = 1.0427pp; /1.703 = 61.2% | EXACT |
| GE amplification ~0.29pp (17% of BASE) | (1.335-1.043)/1.703 = 17.1% | OK |
| s_gap peak +4.1460pp @Q13 vs pin -4.146% @Q13 | c16_irf_results.txt Q13 = +4.1460; CURRENT_IRF_PINS.txt = -4.146 @Q13 | EXACT |
| CF_D0 = BASE at all horizons | c16_irf_results.txt sgap_d0 == sgap_base every row | EXACT |

The pass-1 internal contradiction (78% assigned to opposite channels on different lines) is genuinely resolved: the report now consistently labels 78% as the *total marginal effect of beta_s_tot* (mechanical seed + GE) and 22% as the *pure endogenous* CF_B0 route, with the horizon evolution (22%→79% for endogenous) made explicit. Attribution is internally consistent.

## Econometric validity — sound, with one framing note

- **RF spec horizon (brief flagged "impact vs 4q"):** The estimator has a contemporaneous spec (beta=0.0624) AND a `pcom_gap(-1)` lagged spec (beta=0.0500); there is NO 4q/cumulative spec. The report correctly identifies the RF as contemporaneous and maps it to the Q1 model horizon. Brief satisfied.
- **RF construction:** driver is the US$ world commodity price (GRCPAIUSD, RBA i02 col4) — correctly NOT the A$ index (which would embed the FX and give a spurious negative). TWI from RBA F11 pre2009 col15 + exchange col3, q-avg. HP-gaps both sides in pp, up=appreciation, sign-flipped for the model's up=depreciation convention. No SA-vs-Trend trap (RBA daily/monthly source, q-averaged). Date coercion handles dd-MMM-yyyy. Clean.
- **Model elasticity comparison is genuinely pp/pp:** sgap = -Y*100 (pp), pcom_gap in pp. Apples-to-apples with the RF pp/pp slope. No cross-class contamination in the comparison numbers.
- **CF_B0 "pure endogenous" is not 100% Taylor-route** — it still carries the h-vector direct commodity→UIP-belief seed (`h_pac_ib_m_var_pcom_gap_lag_1 = 0.000609`). The report DISCLOSES this (line 115). Honest.

## NOTE 1 (non-blocking) — §1/§8 headline is a units-seam framing

The report's framing "beta_s_tot=0.0003 is held far below the reduced-form elasticity of 0.062" (§1 line 17; §8 first row) compares a **fraction-class parameter** (0.0003, frac/pp) directly against a **pp/pp reduced-form slope** (0.0624), implying a ~200x gap. Per the CLAUDE.md two-class doctrine ("a coefficient 100x off is a units seam, not a finding"), the honest comparison after the ×100 bridge is:
- impact pp/pp slope of the model term = 100·0.0003 = **0.030** vs RF 0.062 (about half — this is the "Q1 70% undershoot")
- AR(1)-adjusted long-run = 100·0.0003/(1−0.775) = **0.133** vs RF 0.062 (2.1× — this is why au_pac.mod warns "even 0.0010 overshoots").

The report's BODY does everything in pp/pp and is correct; only the §1 rhetorical opening and the §8 summary's first row juxtapose the raw fraction 0.0003 against the pp/pp 0.0624 without the ×100 bridge, which reads as a 200x mismatch. This is cosmetic (the substance is right) but it is exactly the kind of units-seam the doctrine warns against surfacing as a "finding." Recommend a one-line footnote that 0.0003 (frac/pp) ≡ 0.030 impact pp/pp ≡ 0.133 AR-adjusted pp/pp, so the "far below 0.062" claim is seen to be an impact-only statement, not a 200x gap.

## NOTE 2 (non-blocking) — citation drift + IRF-method caveat

- §10 cites "line 2853 (s_gap equation REGIME=0 branch)"; the actual live s_gap equation is at line 2890 (line 2853 is the i_10y block). Small offset, likely from the working-tree edits above it. The substance (the `- beta_s_tot * pcom_gap` term in the PVMODE_iuip==0 branch) is verified present at line 2892.
- The IRF was computed via a hand-rolled first-order recursion T=-(J0\\Jm1), R=-(J0\\Jexo) from dynamic_g1, not Dynare's own stoch_simul IRF. For a linear REGIME=0 system these are equivalent, and the EXACT pin match (+4.1460 vs -4.146) validates it. Consistent with repo practice. Not an over-claim, but worth noting the pin match evidences the hand-rolled state-space, not an independent Dynare IRF run.

## Honesty assessment

The report does NOT over-claim. It correctly reports the model MISSES the RF: undershoots ~3x at impact (Q1: 0.019 vs 0.062) and overshoots at Q4+ (calibration tension), and it does not paper this over as a match. The "de-double-counting holds" verdict is properly scoped to the transitory shock (CF_D0=BASE, s_bar contributes 0pp), which is the actual mechanical claim the brief asked to close. The Q13 "high-side of comparators" characterization is corroborated. Two prior adversarial reviews' concerns (78% contradiction; main-tree compliance) are genuinely resolved.

## Bottom line

The de-double-counting argument is closed with numbers, correctly and honestly. All key figures reproduce exactly from the artifacts. No doctrine violations. The only substantive blemish is a cosmetic units-seam framing in §1/§8 (raw fraction 0.0003 juxtaposed against pp/pp 0.062) that should carry a ×100-bridge footnote to avoid reading as a 200x gap — but this does not affect any conclusion. PASS.
