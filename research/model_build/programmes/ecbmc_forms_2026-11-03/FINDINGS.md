<!-- model-sha1: 668810a0e826f43a5692582a437a73ab352459af | repo-head: d4c201b | flags:  | written: 2026-11-03 -->
# Programme MC: ECB-MC functional forms tried on AUSPAC (register §1.-1127, ruling R406)

The principal, 2026-11-03: "complete the complete ECB-MC workflow you designed after reading comparison.md". The workflow, from
`research/comparators/ecbmc_functional_forms_2026-11-03/COMPARISON.md`'s open list:
- **Step 0:** land FWV (done, §1.-1126).
- **Step 1:** a Tier 0 for each of MC1–MC4, with its bar fixed before the run; MC5 scoped only.
- **Steps 2 and 3:** batch A (nominal: MC3, MC4) and batch B (real: MC1, MC2) for the rows that pass, each as one clone chain and one landing battery.

**Outcome: every Tier 0 fails its pre-set bar, so neither batch has a row and nothing is built. The model is unchanged from FWVL1 (668810a0e826).**

Tools are in `tools/` and evidence in `evidence/`, on the FWVL1 record. MC1–MC3 are measured in each host's own frame: `mc_host_t0.m` compiles the live joint, takes auspac_baseline's history and evaluates the PAC expectation terms. Each host's residual is rebuilt from its equation and checked against what `calibrateresiduals` gives on the same history.
- **Controls:** max difference 1.4e-17 (business investment), 2.8e-17 (exports) and 6.9e-18 (prices), over 114 quarters.
- **A first run's controls found nothing.** The baseline's `init` does not carry the calibrated residuals. That run is kept as `evidence/mc_host_t0_run1_nocontrol.txt`; its estimates are identical, and no verdict was read from it.

| row | ECB-MC form | bar (fixed before the run) | measured | verdict |
|---|---|---|---|---|
| MC1 | business-investment target on actual output (K*/Y × Y) | loading of the residual on ec·(log YER − ELS)(−1), detrended: k > 0 with t ≥ 2, and not rejected against 1 | k −1.53 (s.e. 3.74, t −0.41); with the user-cost gap beside it −2.30 (t −0.55) | **not built** |
| MC2 | export short run in changes, not levels | in the nested fit both level terms \|t\| < 2, and the change-only fit's s.e. ≤ the level-only fit's | FX gap level +0.071 (t +3.25 nested; +0.073, t 3.50 alone, record 0.100); foreign output gap level −0.22 (t −1.15); changes t −0.13 / +0.78; s.e. change-only 0.0698 vs level-only 0.0667 | **not built**: the record's level form is the one the data carry |
| MC3 | a smaller demand-gap slope in the price host (record 0.1544, FR-BDF β2 / w, DH4 §1.-673) | changed only if the held-frame estimate is positive with t ≥ 2 and rejects 0.1544 | −0.284 (s.e. 0.151, t −1.88; t against 0.1544 −2.91); free short run: demand gap −0.365 (t −2.76), wage gap +0.173 (t 1.43, record 0.349), real exchange rate −0.028 (t −4.92, record +0.0067) | **not changed, disclosed** |
| MC4 | split export deflator: resource price on the A$ commodity price, non-resource on the non-mining VA price | resource: long-run pass-through t ≥ 2, inside [0.5, 1.2], ECM speed negative with \|t\| ≥ 2. Non-resource: the elasticity on p_QNM not rejected against 1, ECM negative with \|t\| ≥ 2 | resource 1.230 (NW s.e. 0.020), ECM −0.142 (t −2.64), impact 1.143; non-resource 0.429 (t vs 1 −10.65), ECM −0.104 (t −3.52) | **not built**: resource is outside [0.5, 1.2] and non-resource rejects 1 |

**What the measurements say beyond the verdicts.** Each item below is [stated] from the evidence files; none is acted on.
- **MC3: the data reject the calibrated price slope from below.** The free estimate is wrong-signed and significant (−0.365), the same pattern that made DH4 calibrate it: production's b2_pQ was −0.076. A negative demand-gap slope on history is what supply shocks moving output and prices in opposite directions would give. The coefficient policy keeps the calibration only while the slope is unidentified. Here it is estimated, wrong-signed, and rejects 0.1544. **I have not changed it.** The bar was fixed to change it only on a positive estimate, and imposing a negative slope in a price equation is not a change a Tier 0 can license.
- **MC3: two more legs differ from their estimates.** The real-exchange-rate leg estimates at −0.028 (t −4.9) against the record's +0.0067. The wage-gap leg estimates at half the record's value and is not significant.
- **MC4: the record's export-price target fits Australian data worse than either leg of the split.** On ABS 5302 T6 goods credits, 1992Q3–2025Q4 (N 134), the aggregate goods export price loads on the A$ commodity price at +0.753 (t 17.2) and on the non-mining VA price at −0.149 (t vs 1 −14.4). The record's target is p_QNM + 0.68 × oil.
- **MC4: the resource leg is fast and over-unit.** Pass-through is 1.23, above the bar's 1.2 by 0.03; impact is 1.14; the ECM speed is 0.14.
- **MC4: the non-resource goods price** loads on p_QNM at 0.43, or at 0.13 alongside commodity prices at 0.18 (t 2.1).
- MC4 is the clearest measured misspecification in this programme. A form other than the pre-set one (for example, resource on the commodity price with the pass-through estimated rather than bounded) needs the principal's ruling (R406 does not license a bar change after the result).

## MC5 (endogenous growth benchmarks): scope only
ECB-MC smooths potential growth (EWMA 0.05) and feeds it to the growth benchmarks of investment, labour and trade. AUSPAC's benchmarks are constants. Making them endogenous touches:
- the 11 readers of AU_G_QNM;
- about 80 uses of `au_g_*` constants across the hosts and targets;
- the 18 growth-neutrality corrections (`pac_*_growth_neutrality_correction`), which are computed for a constant benchmark.

That is a re-derivation of every PAC host's growth neutrality, not a row, and it was not opened.

## Not in the programme (ruled or closed, disclosure only)
The price-level anchor (R85, R166), the wage EC 0.055 (closed), the attractor (R401), the term premium's cycle (Check J), the import elasticities (§1.-32, §5.48), the rule of thumb (R236), the hours target (R375), the dwelling legs (R266, R396). Property income needs a data row first.
