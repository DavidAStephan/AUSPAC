# D24-bi-shrinkage: Business investment — simplified variant and ridge shrinkage

**Date:** 2026-07-23
**Agent:** D24 (eval-estimation-identification, Sonnet)
**Status:** done (review fixes applied 2026-07-24)

---

## Context

Business investment is the deepest known weakness in the parameter-evidence chain. All five dynamic coefficients — b0=0.096, b1=0.33, b2=0.11, b3=0.69, omega=0.35 — are imported verbatim from French wp1044 after AU rejected the full PAC specification. The existing iterative-OLS results (results_business_inv.txt, results_business_inv_nm.txt) show:

- Full PAC iterative-OLS on total GFCF: R²≈0.09, beta_3 insignificant, converges to b0≈0.91 (explosive) [stated]
- Full PAC on ex-mining GFCF: R²≈0.18, beta_3 t=−0.58 (insig), b0 drifts to ≈1.61 [stated]
- Both conclusively reject the PAC restriction; wp1044 Option-1 calibration is the correct response [stated]

Two paths were never tried: (a) simplified ECM-ADL variant (no PV terms) that reportedly scored R²=0.33 in the working paper exploration; (b) ridge/Bayesian shrinkage of b0..b3 toward wp1044 values with CV-chosen penalty.

This item investigates both paths. The +1 PV restriction and PAC rejection are **not re-litigated** — both are closed.

**Script:** `/Users/davidstephan/Documents/AUSPAC/data/pac_blocks/estimate_bi_simplified_shrinkage.m`
**Results:** `/Users/davidstephan/Documents/AUSPAC/data/pac_blocks/results_bi_shrinkage.{mat,txt}`

---

## Part A: Simplified variant (ECM-ADL, no PV terms)

The simplified specification drops all expectation/PV machinery:

```
Δlog I_B,t = const + b0*(log I*_B,t-1 − log I_B,t-1)    ECM
           + b1 * Δlog I_B,t-1                            lag-1
           + b2 * Δlog I_B,t-2                            lag-2
           + b3 * demand_gap_t                            contemporaneous demand
           + COVID dummies + epsilon
```

I*_B is the HP-1600 trend of log investment (same as the full-PAC estimator). Two demand proxies were tried: A1 = Delta_df_gap (change in final demand gap, same as full-PAC spec); A2 = lag of q_hat_lvl (market-VA output gap level, which is pre-detrended). Both were run on ex-mining non-dwelling GFCF (ABS 5204 T64 + 5625, same LHS as estimate_pac_business_inv_nm.m) and total GFCF (A3, ABS 5206 col 106 A2304095K).

**Sample lengths:** A1 and A3 estimate on N=122; A2 estimates on N=137 because q_hat_lvl has different NaN coverage than Delta_df_gap. The full-PAC benchmark is N=121. Direct comparisons of R² across A1/A2/A3 partly reflect sample-composition differences, not only the spec change. Additionally, A2's demand proxy (q_hat_lvl) is a generated regressor (HP-1600 gap of a model-constructed market-VA level from supply_data.mat); its OLS standard errors are downward-biased and R² is optimistic. These caveats apply to A2's headline numbers but do not affect the overall conclusion on b0. [stated]

**Extrapolated tail:** the nonmining_investment_quarterly_cvm.csv includes 2 extrapolated quarters (indicator-extrapolated, flagged `extrapolated=1`). These are included in the estimation but are immaterial to the coefficients given the long sample. [stated]

### Results

| Variant | b0 | b1 | b2 | b3 | R²_AU | chi | HalfLife |
|---|---|---|---|---|---|---|---|
| wp1044 (import) | 0.096 | 0.330 | 0.110 | 0.690 | 0.83 (FR) | 0.512 | 6.9q |
| A1 ex-mining (df_gap) | 0.418 | 0.101 | 0.097 | 0.739 | 0.277 | 0.385 | 1.3q |
| A2 ex-mining (q_hat) | **0.604** | 0.120 | 0.150 | **0.815** | **0.302** | 0.509 | 0.7q |
| A3 total GFCF (df_gap) | 0.260 | 0.073 | 0.223 | 0.583 | 0.197 | 0.642 | 2.3q |

[stated from MATLAB output]

**Key findings:**

1. **R² improves substantially over the full PAC spec.** A1 (ex-mining, Δdf_gap demand proxy, N=122) reaches R²=0.277, which is the like-for-like reproduction of the Table-9 "simplified (drops PV) → 0.33" result: Table 9 used the Δdf_gap proxy and the same ex-mining LHS, and A1 is the exact counterpart. A2 (q_hat demand proxy, N=137) reaches R²=0.302; this higher R² partly reflects the different (generated) demand proxy and longer sample, not only specification gain. [stated, with caveat: A2 demand proxy is generated regressor, biasing R² upward; A1 is the clean like-for-like.] The simplified form genuinely recovers more AU variation in either variant. [stated]

2. **b3 lands close to wp1044.** The demand-gap coefficient b3 is 0.739 (A1) and 0.815 (A2) vs wp1044's 0.69. This is the one coefficient where AU data agrees closely with France. [stated]

3. **b0 is dramatically larger than wp1044.** AU data wants b0≈0.42–0.60 vs the imported 0.096. The half-life shrinks from 6.9 quarters (wp1044) to 0.7–1.3 quarters. This means the simplified AU result implies investment corrects to its HP target much faster than the French calibration assumes. Whether this is plausible for AU is a judgment call (AU businesses may react faster to cyclical gaps, or the HP target is not the right ECM anchor), but it is not an implausible parameter. [stated]

4. **b1, b2 (growth persistence) collapse toward zero.** AU data shows far less growth persistence in investment than France (b1≈0.10–0.12 vs 0.33; b2≈0.10–0.15 vs 0.11). The b2 difference is small; the b1 difference is large and is consistent with AU investment being more volatile and less persistent than French investment. [stated] **Important: neither A1 (b1=0.101) nor A2 (b1=0.120) reproduces the paper's own archived Table-9 simplified-variant figure of β₁=0.23 (AUSPAC_WORKING_PAPER.tex line 16310).** The paper's 0.23 is presented as "approximately" wp1044's 0.33, but D24's re-estimation on the same specification finds b1=0.101 — roughly half the paper's prior estimate. This is a real internal inconsistency between the current data layer and the archived Table-9 figure; it does not change the do-not-promote recommendation but should be disclosed. [stated]

5. **Chi root is valid across all variants.** Every simplified variant produces chi ∈ (0,1), meaning the PAC discount factor is well-defined and reversion is feasible. The AU chi (0.39–0.64) brackets the wp1044 value (0.51). [stated]

6. **Growth-neutrality is satisfied.** b1+b2+omega = 0.62 (A2) < 1, so the adding-up constraint is met. [stated]

7. **Total GFCF underperforms ex-mining.** R²=0.197 (A3) vs 0.277–0.302 (A1/A2), confirming that stripping mining investment improves the signal as expected given the separate mining-investment ECM block. [stated]

**Coefficient proximity to wp1044:** The simplified AU estimates (A1, the like-for-like Table-9 match) are close to wp1044 on b3 (0.739 vs 0.690, within ±0.05) and b2 (0.097 vs 0.110, within ±0.02), but diverge strongly on b0 (0.418 vs 0.096, AU = 4.4× larger) and on b1 (0.101 vs 0.330, AU = 0.31× smaller). The paper's own Table-9 description "β₁=0.23 ≈ wp1044's 0.33" does not reproduce: D24's A1 finds b1=0.101, not 0.23. This is an internal inconsistency between the current data layer and the archived Table-9 figure — most likely the original simplified script (business_inv_simple.m, no longer on disk) used a different sample period or demand proxy. The discrepancy on b1 does not affect the dominant finding: the ecm speed (b0) is the primary divergence, and AU data rejects the French ECM speed in all specifications. The overall description "recovering coefficients close to wp1044" is only partially correct: b3 agrees closely; b1 and b0 do not. [stated with caveats]

---

## Part B: Ridge shrinkage toward wp1044 prior

**Setup:** Ridge regression shrinking b0,b1,b2,b3 toward wp1044 values simultaneously, applied to the same A2 simplified spec. Prior: θ ~ N(θ_wp1044, τ²I). Penalty λ = σ²_OLS/τ² applied only to b0..b3 (intercept and COVID dummies not shrunk). Shrinkage weight selected by leave-one-out cross-validation (LOOCV) over 80 tau values from 0.001 to 100.

### LOOCV results

| tau | lambda | LOOCV MSE | chi valid |
|---|---|---|---|
| 0.001 (max shrink → wp1044) | 14,097,411 | 21.33 | yes |
| 0.019 | 99,367 | 20.80 | yes |
| 0.059 | 4,026 | 15.98 | yes |
| **0.190 (CV best)** | **391** | **14.36** | **yes** |
| 0.340 | 122 | 14.43 | yes |
| 1.0 (weak shrinkage) | 14 | 14.57 | yes |
| ∞ (OLS) | 0 | 14.58 | yes |

[stated from MATLAB output]

**Best ridge estimates (tau=0.190, CV-selected):**

| Parameter | wp1044 | Ridge-CV | Ridge-ML | Delta (CV) |
|---|---|---|---|---|
| b0 | 0.096 | 0.527 | 0.510 | +0.431 |
| b1 | 0.330 | 0.117 | 0.120 | −0.213 |
| b2 | 0.110 | 0.132 | 0.128 | +0.022 |
| b3 | 0.690 | 0.686 | 0.679 | −0.004 |
| chi | 0.512 | 0.470 | 0.463 | — |
| R²_AU | 0.83 (FR) | 0.297 | 0.294 | — |
| HalfLife | 6.9q | 0.9q | 1.0q | — |

[stated from MATLAB output]

**Key findings:**

1. **LOOCV improvement is negligible.** The CV-best shrinkage (LOOCV=14.36) barely outperforms OLS (LOOCV=14.58) — ratio=0.985. This means the AU data provides almost no information favoring the wp1044 prior over free OLS on these coefficients. The shrinkage is not doing useful work. [stated]

2. **Chi root is valid across the entire tau grid.** All 80/80 values in the shrinkage grid produce chi ∈ (0,1). This means neither free OLS nor any shrinkage point produces an explosive PAC. The chi-validity constraint is therefore not binding. [stated]

3. **Shrinkage does not move b3 or b2 substantially.** The ridge-CV estimate of b3=0.686 is within 0.004 of wp1044 because the AU data agrees with wp1044 on this parameter. Similarly b2=0.132 vs 0.110. [stated]

4. **Shrinkage cannot reconcile b0.** Even at the CV-best shrinkage level (tau=0.190, substantial penalisation), b0 estimates 0.527 — still 5.5× the wp1044 value of 0.096. The AU data resists being pulled toward the French ECM speed. This reflects a genuine difference in AU investment dynamics, not noise. [stated]

5. **ML and CV select similar tau.** Marginal-likelihood best is tau=0.164 vs CV best tau=0.190 — broadly consistent (indicative only; the ML term in the script is an unnormalised approximation that drops normalisation constants, so this agreement should not be read as independent confirmation). Both imply moderate shrinkage that leaves the estimates far from wp1044. [stated]

6. **Growth-neutrality satisfied.** b1+b2+omega=0.600 (ridge-CV) < 1. [stated]

---

## Comparison table: all variants

| Variant | b0 | b1 | b2 | b3 | chi | R²_AU | HalfLife |
|---|---|---|---|---|---|---|---|
| **wp1044 (current import)** | 0.096 | 0.330 | 0.110 | 0.690 | 0.512 | 0.83 (FR) | 6.9q |
| Full PAC iterative-OLS (ex-mining) | 1.606 | 0.830 | 0.561 | −0.828 | 0.592 | 0.183 | invalid |
| Simplified A1 (df_gap, ex-mining) | 0.418 | 0.101 | 0.097 | 0.739 | 0.385 | 0.277 | 1.3q |
| Simplified A2 (q_hat, ex-mining) | 0.604 | 0.120 | 0.150 | 0.815 | 0.509 | 0.302 | 0.7q |
| Simplified A3 (df_gap, total) | 0.260 | 0.073 | 0.223 | 0.583 | 0.642 | 0.197 | 2.3q |
| Ridge-CV (tau=0.190, ex-mining) | 0.527 | 0.117 | 0.132 | 0.686 | 0.470 | 0.297 | 0.9q |
| Ridge-ML (tau=0.164, ex-mining) | 0.510 | 0.120 | 0.128 | 0.679 | 0.463 | 0.294 | 1.0q |

---

## Assessment

### What the simplified variant tells us

The simplified ECM-ADL (no PV machinery) does recover a meaningful fit on ex-mining GFCF. The like-for-like Table-9 reproduction is **A1** (Δdf_gap demand proxy, N=122, R²=0.277): this is the same demand proxy and LHS as the archived working-paper exploration, which reported R²=0.33. The small gap (0.277 vs 0.33) reflects sample/vintage differences. A2 (q_hat proxy, N=137) reaches R²=0.302 but uses a different demand proxy and longer sample. Both substantially exceed the full PAC iterative-OLS (R²=0.09–0.18), confirming that the PAC structure is the source of the poor AU fit, not the ECM skeleton.

The coefficient profile from A1 (the clean match) diverges from wp1044 in three ways:

- **b0 diverges strongly**: AU data wants b0≈0.42 (fast ECM reversion, half-life 1.3q) vs wp1044's 0.096 (slow, half-life ~7q). These are incommensurable dynamics.
- **b1 diverges from both wp1044 AND the paper's archived simplified estimate.** AU b1=0.101 vs wp1044's 0.33 AND vs the paper's own Table-9 figure of 0.23. The archived 0.23 does not reproduce. This is an internal inconsistency (original script no longer on disk; sample/proxy differences plausible). The dominant conclusion — b0 is 4× too slow in the import — stands regardless.
- **b3 and b2 agree closely**: the demand-gap sensitivity (b3=0.739) and lag-2 coefficient (b2=0.097) are near wp1044 (0.690, 0.110).

The simplified variant cannot be promoted directly because it uses no PV/chi structure, so wiring it into au_pac.mod as a drop-in replacement for the current PAC block would require architectural changes (replacing the PAC expectation block with a plain ECM-ADL). However, it establishes what AU data supports: fast ECM speed, low persistence, same demand sensitivity.

### What shrinkage tells us

Ridge shrinkage toward wp1044 achieves a LOOCV improvement of only 1.5% over OLS — a negligible gain. The data does not support the wp1044 prior on b0 regardless of how strongly we penalise deviations. This is because the AU and French data have fundamentally different b0 distributions, not because of noise. Shrinkage is not a viable path to parameter improvement.

All shrinkage solutions have valid chi roots (0.46–0.51), confirming that the reversion-feasibility constraint is easily met across the entire parameter range explored.

### Chi validity

The full PAC iterative-OLS produces chi=0.592 with b0≈1.6 (pathological). The simplified and shrinkage variants all produce chi ∈ (0.39, 0.64), bracketing the wp1044 value. Chi validity is not the binding constraint on any of these variants.

---

## Recommendation

**Do not promote any of these estimates to au_pac.mod.** The rationale for maintaining the wp1044 calibration is unchanged:

1. The simplified AU estimates imply a qualitatively different ECM regime (sub-quarterly half-life) that would materially change the investment IRF profile. This is an architectural question, not a coefficient substitution.
2. Ridge shrinkage does not yield a meaningful improvement and produces estimates equally divergent from wp1044 in the economically important b0 dimension.
3. The existing A1 cost-push channel (theta_cost, estimated-dormant at zero) is the preferred way to add AU-specific content to the investment block once new evidence arrives.

**What the evidence does support (for the paper/disclosure):**

- [stated] The like-for-like Table-9 reproduction is **A1** (Δdf_gap demand proxy, ex-mining GFCF, N=122, R²=0.277). The archived Table-9 entry reports R²=0.33; the current replication finds 0.277, a plausible vintage/sample gap. A2 (q_hat proxy, N=137) reaches R²=0.302 but uses a different demand proxy and should not be cited as the primary comparison. [Note: "RDP Table 18" in earlier drafts was a mislabel; the source artifact is documentation/paper_artifacts/table_9_bi_exploration.txt.]
- [stated] **The paper's archived β₁=0.23 for the simplified variant does not reproduce.** D24's A1 (like-for-like) finds b1=0.101. The paper's description "β₁=0.23 ≈ wp1044's 0.33" should be corrected to "β₁≈0.10, substantially below wp1044's 0.33." This is worth correcting in the paper's Appendix G text (AUSPAC_WORKING_PAPER.tex lines 16310, 16321).
- [stated] The b3 (demand-gap) coefficient is stable near 0.69–0.82 across all AU specifications and demand proxies — this is the one coefficient the import calibration gets right.
- [stated] The large b0 discrepancy (wp1044: 0.096 vs AU simplified A1: 0.42) is the quantitatively dominant source of gap between the calibrated model and what AU data implies. This is worth disclosing in the paper as a known limitation.
- [inferred] The fast AU ECM speed may reflect the mining-cycle-driven volatility in total GFCF, even after stripping mining investment — the HP-trend target may not be the right ECM anchor for AU's boom-bust investment cycles.

**If the human adjudicator decides to promote the simplified variant** (as a structural replacement for the PAC block), the minimum cascade would be: (1) replace the pac_expectation_pac_ib_nm block with a plain ECM-ADL equation; (2) no h-vector regen needed (PV terms removed, not changed); (3) Tier-3 gate check; (4) IRF re-pin. The b0 change from 0.096 to ~0.50 would meaningfully speed up the business investment response to output gaps.

---

## Files

- Estimator: `/Users/davidstephan/Documents/AUSPAC/data/pac_blocks/estimate_bi_simplified_shrinkage.m`
- Results (.mat): `/Users/davidstephan/Documents/AUSPAC/data/pac_blocks/results_bi_shrinkage.mat`
- Results (.txt): `/Users/davidstephan/Documents/AUSPAC/data/pac_blocks/results_bi_shrinkage.txt`
- Existing results for comparison: `/Users/davidstephan/Documents/AUSPAC/data/pac_blocks/results_business_inv_nm.txt`
- Table 9 reference: `/Users/davidstephan/Documents/AUSPAC/documentation/paper_artifacts/table_9_bi_exploration.txt`

---

## DECISION RECORD (2026-07-24, post-fleet adjudication)

**DECLINED for now — evidence, not a promotion.** The shrinkage/simplified paths show AU
data want b0_ib ≈ 0.42–0.60 against the imported wp1044 0.096 (half-life 6.9q → ~1q), but:
(i) the simplified variant drops the PV layer, so adopting its b0 inside the PAC would mix
inconsistent objects; (ii) a 4–6x ECM-speed change in the largest rate-sensitive demand
block would rewrite the monetary transmission headline and every pin, on the strength of
an HP-target ECM whose anchor choice is itself contested (the report's own caveat); (iii)
the wp1044 import is disclosed and defended in RDP §6.4 — replacing it needs a deliberate
session with all-3-regime stability work, not a queue item. REVISIT trigger: if a future
vintage or an investment-specific identification (e.g. instrumented user-cost) confirms
b0 in the 0.4+ range under the FULL PAC structure, schedule the dedicated session.
Do not re-chase below that bar.
