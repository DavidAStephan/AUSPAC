<!-- model-sha1: 216f8258abee33f6f0687cbc1293fc7b57b7c7c3 | repo-head: aec71eb | flags:  | written: 2026-12-01 -->
# Scope: an intermediate-input cost term in the market value-added price

Asked by the principal on 2026-12-01 ("scope this intermediate thing"), after a comparison of AUSPAC's production structure with Prima
(Bank of Canada, `references/boc_sap2026-47.pdf`) and AUS-M. A read-only agent did the read; nothing was run. Register §1.-1230.

## Verdict: leave it closed

The channel was built, estimated and closed in July 2026. It is the reference's `theta_cost`, on the project's closed list.

- **What was built.** `archive/au_pac.mod:2217`: a cost index, 0.8725 × (import deflator less the market VA price) + 0.1275 × (the A$ commodity
  price less the market VA price), entering the price host as `theta_cost*pcost_nm_rel(-1)` (`:2211`).
- **The estimate** (`data/pac_blocks/results_theta_cost_ecm.txt`): +0.0215, HAC t 1.80 on 1982 to 2025; +0.0038, t 0.24 from 1993Q2;
  Engle-Granger −1.93, not cointegrated. Verdict "DO NOT PROMOTE". The dd port skipped it (`auspac/blocks/prices.mod:89`).

## What the model already has

| Channel | Status | Where |
|---|---|---|
| Import and energy costs into final prices, with their own timing | has | the consumption deflator error-corrects at 0.063 to a content target with 0.229 on import prices; direct energy and food legs |
| A second-round effect on the market VA price | has, small | `au_pq_rer` on the A$ import price relative to the VA price, net of the equilibrium rate; long-run loading 0.026 |
| A margin squeeze when final prices lag input costs | lacks | the gap lands in `AU_MARGIN_NM`, which nothing reads |
| Domestic upstream sectors (mining, energy, farm) into downstream costs | lacks | only fixed content weights |
| Pass-through that depends on a shock's expected duration (Prima) | lacks | the deflators are backward equations |

With a proportional markup on all costs the VA price loads the relative input price at s(μ−1)/(μ−s), 0.02 to 0.04 for an input share of 0.19 and a
markup of 1.1 to 1.2 [inferred]. The live 0.026 is inside that range.

## Against Prima's energy shock

Scorecard of 2026-10-30 (`research/model_build/programmes/prima_lessons_workflow_2026-10-30/SCORECARD_BC0.md`; it predates programme DF, which cut
AUSPAC's CPI responses by about 30 %, so it is stale): ex-energy CPI after +10 % for two quarters +0.097 against Prima's +0.015; for eight quarters
+0.138 against +0.120. AUSPAC's indirect pass-through is not short. It is faster and close to blind to duration.

## Candidates, if the principal re-opens it

1. **S0, a parameter only.** Re-derive `au_pq_rer` from the input shares of `data/io_tables_australia.xlsx` Table 5. Tier D, minutes. Expected effect nil.
2. **S1, the July index in dd form**, net of its equilibrium (`AU_S_BAR`, `AU_PCOM_BAR`), or a permanent terms-of-trade shift leaves a constant in the
   price law (row RE's finding, `research/model_build/wage_price/rer_level_term_2026-11-10/FINDINGS.md`). The estimate is zero, so the speed would be calibrated.
3. **S2, a short-run margin term**: the change in import prices relative to the VA price, in the growth law, level-neutral. Estimable with one more
   regressor in `auspac/blocks/prices.m`. Consistent with ruling R494 (the target is untouched). Untested; the only piece with an open empirical question.

What Prima has beyond AUSPAC is duration-dependent pass-through and a sector decomposition. No term in the market VA price supplies either.
