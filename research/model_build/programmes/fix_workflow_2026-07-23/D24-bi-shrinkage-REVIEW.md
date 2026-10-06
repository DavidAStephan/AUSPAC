# Adversarial review — D24-bi-shrinkage

**Reviewer:** adversarial econometrics + repo-doctrine
**Date:** 2026-07-24
**Verdict:** FAIL (two concrete, actionable defects; neither overturns the do-not-promote recommendation, but the "like-for-like" framing and one data-column pull must be corrected)

---

## What I verified (and it holds up)

- **All headline numbers reproduce exactly** from the artifacts on disk (read via scipy/octave; MATLAB unavailable). `results_bi_shrinkage.mat`/`.txt` regenerated 2026-07-24 09:09.
  - A1 (ex-mining, df_gap, N=122): b0=0.4178, b1=0.1009, b2=0.0965, b3=0.7390, R²=0.2770 — matches report. [stated]
  - A2 (ex-mining, q_hat, N=137): b0=0.6038, b1=0.1203, b2=0.1502, b3=0.8146, R²=0.3015. [stated]
  - A3 (total, N=122): b0=0.2599, b3=0.5831, R²=0.1967. [stated]
  - Ridge-CV tau=0.1899: b0=0.5268, LOOCV=14.3645 vs OLS 14.5801 (ratio 0.985). Ridge-ML tau=0.1641: b0=0.5098. [stated]
  - Chi grid: 80/80 in (0,1). [re-derived from chi_ridge_grid]
  Verification is genuinely evidenced, not asserted.
- **Doctrine compliance is clean.** Nothing staged. No coefficient promotion: `b0_ib=0.096` unchanged at au_pac.mod:4183. The au_pac.mod working-tree diff is a *different* item's dead-variable pruning (ib_aux_l, pv_ib_aux, beta_s_perm, etc.) and changes **no** business-investment coefficient — D24 did not touch it. Closed items untouched.
- **No SA/Trend or day-first trap on the headline path.** LHS is a pre-built ISO-dated CVM csv read via `readtable`; the ABS 5206 col used is "Seasonally Adjusted" (row 2), not Trend. The 2 extrapolated tail quarters are disclosed.
- Chi solver is the shared production helper; chi computed from b1,b2 with omega fixed at wp1044 — disclosed correctly.

---

## Defect 1 (must-fix): A3 pulls the wrong ABS column — business investment conflated with all-GFCF-incl-dwellings

`estimate_bi_simplified_shrinkage.m:146` pulls **col 106** of `abs_5206_vol.csv`:
- col 106 = **A2304100T** = "Private ; Gross fixed capital formation ;" (total private GFCF, **includes dwelling investment**; latest ≈ 131,624). [stated, verified in header rows]
- The script comment (line 146) and report line 38 both claim **A2304095K**, which is actually **col 105** = "…Total private *business* investment" (≈ 82,842). [stated]

So "A3 total GFCF" is not "total business investment mining-inclusive" as documented — it is total private GFCF **including housing**, double-counting the dwelling block AUSPAC models separately (ih). Wrong-column pull plus a mislabel, not a naming nit: it changes what A3 measures.

Mitigant: A3 is the *secondary* sanity variant (worst fit, R²=0.197), used only to argue "ex-mining beats total." Not promoted, not headline. The recommendation survives. But fix the column and label: either point A3 at col 105 / a business-investment CVM series, or relabel A3 honestly as "total private GFCF incl. dwellings, A2304100T."

## Defect 2 (must-fix): the "like-for-like Table-9 reproduction" is attributed to the wrong variant

The report designates **A1 (df_gap)** as "the clean like-for-like Table-9 match" and demotes A2 (q_hat) as "different demand proxy … should not be cited as the primary comparison" (report lines 57, 141, 173).

But the paper's archived Table-9 simplified row (AUSPAC_WORKING_PAPER.tex:16310-16311) reports **β₃=0.82**. That matches **A2** (b3=0.8146, gap 0.005), not A1 (b3=0.739, gap 0.081). [verified against the .tex]

So the original `business_inv_simple.m` almost certainly used the **q_hat (A2) proxy** — **A2, not A1, is the true like-for-like reproduction.** The report's confident A1-is-the-match designation is contradicted by the very artifact it cites. Consequences:

- The headline "AU wants b0≈0.42, a 4.4× divergence" pins to A1's b0. The true like-for-like (A2) b0 is 0.604 — a **6.3×** divergence. Direction unchanged (b0 far too slow in the import either way), but the "4.4×" number is attached to the wrong variant.
- The "β₁=0.23 does not reproduce" disclosure survives (A2→0.120, still ≠0.23) — robust — but should be stated against A2.

Fix: swap the designation — cite **A2** as the like-for-like Table-9 reproduction (β₃=0.815≈paper's 0.82), report b0=0.604 as the primary divergence, keep A1 as the df_gap robustness alternative. A2's existing generated-regressor caveat is fine and does not touch the b0 story.

---

## Minor / non-blocking

- Script header (line 6) and line 165 still say "RDP Table 18"; the report corrected this to `table_9_bi_exploration.txt`, but the .m retains the stale label. Cosmetic.
- The Marginal-Likelihood term is an unnormalised approximation; report flags it correctly ("not independent confirmation"). Honest.
- "1.5% LOOCV gain is negligible" is a fair reading; no over-claim.

## Honesty assessment

Largely honest — self-discloses the β₁ non-reproduction, the A2 generated-regressor caveat, sample-length differences, and the ML approximation. The over-claim is narrow but real: it asserts A1 as the definitive like-for-like match with more confidence than the evidence supports, when its own cited artifact (β₃=0.82) points to A2.

## Bottom line

Recommendation (do not promote) is correct and unaffected. But the deliverable's central comparison mis-attributes which variant reproduces Table 9, and A3 silently measures the wrong quantity. Both are concrete and fixable without re-running anything expensive.
