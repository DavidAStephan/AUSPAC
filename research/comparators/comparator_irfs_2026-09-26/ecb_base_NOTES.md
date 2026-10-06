# ecb_base.csv: extraction notes

**Paper:** `references/ecb-base.pdf`, Angelini, Bokan, Christoffel, Ciccarelli and Zimic, *Introducing ECB-BASE: The blueprint
of the new ECB semi-structural model for the euro area*, ECB WP 2315 (September 2019). The PDF has 123 pages.
**Extracted:** 2026-09-26. The CSV has **1,860 rows**: 1,320 for ECB-BASE and 540 for the three benchmark models in Fig D.4.
The file passes `combine.py`'s schema check.

## What the paper publishes

Section 4.2 (PDF pp.47–50) states that *"All impulse response functions are computed under exogenous fiscal and external blocks."*
The paper has **no government-spending, exchange-rate, oil/commodity or productivity shock**. There are no IRF tables, and the text
gives no IRF numbers, so every value comes from a chart.

| figure | PDF page | shock | lines | extracted as |
|---|---|---|---|---|
| D.3 | 111 | monetary: policy rate +100bp on impact, then the Taylor rule | ECB-BASE, 12 panels | `ECB-BASE` / `baseline` |
| D.4 | 112 | monetary (100bp), compared with benchmark models | ECB-BASE plus NMCM (solid blue), NAWM (dashed blue) and FRB-US (dash-dot blue; the caption says "dotted"), 9 panels | `NMCM`, `NAWM` and `FRB-US` / `baseline`. The ECB-BASE line is skipped because it duplicates D.3 (see below) |
| D.5 | 113 | monetary, with endogenous financial spreads held constant | blue = "ECB-BASE - excluding financial", red = baseline, 9 panels | `ECB-BASE` / `excluding financial`. Red is skipped because it duplicates D.3 |
| D.6 | 114 | monetary, spreads constant **and** the Phillips-curve expectation channel off | blue = "ECB-BASE - excl. financial and infl. expectations", red = baseline, 9 panels | `ECB-BASE` / `excl. financial and infl. expectations`. Red is skipped |
| D.7 | 115 | 10-year term premium +100bp | ECB-BASE, 12 panels | `term_premium` |
| D.8 | 116 | **permanent** +1% world demand | ECB-BASE, 12 panels | `foreign_demand` |
| D.9 | 117 | cost-push, +1pp on annual GDP-deflator inflation | ECB-BASE, 12 panels | `price_markup` (the closest code; the paper calls it a cost-push shock) |

Not extracted: D.1 (a schematic of interest rates), D.2 (convergence to the long run, not an IRF) and D.10–D.16 (forecasting
evaluation and stochastic simulation).

## Method: vector extraction

The figures are **vector graphics** with no embedded raster images (`pdfimages -list` is empty). The steps were:

1. Each page was converted with `pdftocairo -svg`.
2. Each coloured data path was parsed: red `rgb(100%,29.4%,0%)` for ECB-BASE and blue `rgb(0%,19.6%,60%)` for the comparators.
   Dash patterns distinguish the three D.4 benchmarks, and the legend samples on the page confirmed the mapping.
3. Each axis was calibrated from the positions of its own tick marks paired with the tick labels from `pdftotext -bbox`. For the
   y axis I did not assume a scale: each panel got a linear fit through all of its labelled ticks, and the maximum fit residual
   was 1.3e-4 of a unit. The x axis was calibrated the same way from the ticks at 5, 10, 15 and 20. Every line starts at x = 1.
4. Each line was evaluated at x = 1..20. The paper's horizon is quarters 1..20, and I read q1 as the impact quarter.

The PDF stores most of each line as polyline vertices at integer quarters. It stores some runs as **cubic Bezier segments**
fitted between vertices, so the quarters inside a run are not stored.

- **Vertex rows (1,483).** These are exact to the drawing coordinates. The ECB-BASE line appears on D.3, D.4, D.5 and D.6.
  Where a quarter is a vertex in two of those figures, the two reads agree to ≤ 0.0002.
  `precision` = 0.1pt converted to value units, typically 0.0001–0.003.
- **Bezier rows (377).** These values are read off the drawn curve by solving x(t) = quarter. On the same duplicated lines, a
  Bezier read and a vertex read of the same quarter differ by at most **0.17pt** (e.g. 0.0013 on imports).
  `precision` = 0.5pt converted to value units, about three times the worst error observed. The `notes` column says which kind
  each row is.

## Units and sign conventions

- The figure notes give the units: *"percentage deviations from the steady state, except … inflation and interest rates which are
  reported as annualised percentage-point deviations"*. So levels are `pct_dev_level`, and inflation and rates are `pp_ann`.
  Fig D.4's note does not repeat this. I assumed the same units there because D.4's ECB-BASE line reproduces D.3.
- **Exchange rate: the sign is flipped.** The paper plots the "Nom. Effective Exchange Rate" with **+ = depreciation**:
  - §4.2.2 says the term-premium shock makes the *"exchange rate appreciate"*, and the line goes to −4.0.
  - §4.2.4 says the cost-push shock brings a *"depreciation"*, and the line goes to +0.59.
  - A monetary tightening plots at −1.74.

  Following the README (+ = appreciation), `value` = −1 × chart. I applied the same flip to the D.4 benchmark lines, assuming that
  they share the panel's convention. That assumption is not stated in the paper.
- **Variable mapping:**
  - "Consumption Defl. Infl." → `inflation_cpi`. It is the private-consumption deflator, not HICP.
  - "Real Investment" → `total_investment`. The charts show only aggregate investment.
  - "Real Exports/Imports (extra)" → `exports`/`imports`. These are extra-euro-area flows.
  - "Nom. Wage Infl." → `other_wage_inflation`. No standard code exists for wage inflation.
  - "Nom. Long-term Bond Rate" → `long_rate_10y`.
  - "Nom. Short-term Interest Rate" → `policy_rate`.
  - D.4's panel is labelled "Nom. Total Employment". Its ECB-BASE line is identical to D.3's "Total Employment", so it is recorded
    as `employment`.

## Anomalies and caveats (disclosed, not resolved)

- **D.4 wage inflation does not match D.3.** Every other ECB-BASE line in D.4 reproduces D.3 to ≤ 0.0005. The wage-inflation
  line does not: D.4 troughs at −0.416 at q4, where D.3 troughs at −0.302 at q4. The paper does not explain the difference, which
  could be a different wage concept or a different vintage. I kept D.3 as the ECB-BASE record and did not add D.4's ECB-BASE line.
  The D.4 benchmark wage lines (NMCM, NAWM, FRB-US) are included as drawn.
- **D.8 world demand:** the exchange rate is **exactly 0 at every quarter** (checked visually and in the vector path). The paper
  does not say why. My guess, not stated in the paper, is that the exchange rate is held fixed in this run. Treat that row as
  "not simulated" rather than as a model response.
- **D.7 term premium:** the paper does not state the shock's persistence. As drawn, the 10-year rate is +0.98pp at q1, +0.21 at q4
  and about 0 from q9 on.
- **D.9 cost-push:** GDP-deflator inflation is +1.04pp annualised at q1. That is consistent with the stated "+1pp on the annual
  GDP deflator inflation rate", though the paper's "annual" and the figure's "annualised" are not obviously the same measure.
- **Benchmark models:** the NMCM and NAWM (both ECB models) and FRB-US (Federal Reserve) lines are other models as reproduced in this paper.
  - Shock design may differ across models. The note says only "a short-term interest rate shock (100 bp)".
  - The FRB-US line is ≈0 (|x| ≤ 0.0001) on impact for real variables.
  - FRB-US's exchange rate has a kink at q3 (+1.47 after +1.09 at q2), which is as drawn.
  - These rows carry their own `model` names. Filter them out if only ECB-BASE is wanted.
- The **ECB-BASE baseline lines on D.5 and D.6** (red) duplicate D.3 and were used only as a cross-check.

## Axis scales used (y range per panel, from the tick labels; x = quarters 1–20, ticks at 5/10/15/20)

- **D.3:** output −0.6..0; consumption −0.3..0; investment −2.5..0; exports −0.4..0; imports −0.8..0; employment −0.3..0; the
  three inflation panels −0.4..0; short rate −0.2..1; long rate 0..0.25; NEER −2..0.
- **D.4:** output and consumption −1.5..0.5; investment −3..0; GDP-deflator inflation −0.6..0.1; wage inflation −1..0.5;
  employment −0.6..0.6; short rate −0.5..1.5; NEER −3..2; exports −1.5..0.5.
- **D.5:** output −0.6..0; consumption −0.3..0.1; investment −2.5..0; exports −0.4..0; imports −0.8..0.2; employment
  −0.3..0.1; inflation −0.4..0.1; NEER −2..0.
- **D.6:** as D.5, except output −0.6..0.2, investment −2.5..0.5 and employment −0.3..0.
- **D.7:** output −0.3..0; consumption −0.1..0.02; investment −0.6..0; exports −1..0; imports −0.05..0.15; employment −0.1..0;
  consumption-deflator inflation −0.8..0.2; GDP-deflator inflation −0.05..0; wages −0.06..0.06; short rate −0.05..0; long rate
  −0.2..1; NEER −5..0.
- **D.8:** output 0..0.2; consumption 0..0.03; investment 0..0.2; exports 0..1; imports 0..0.6; employment 0..0.08; inflation
  0..0.04; wages −0.04..0.06; short rate 0..0.08; long rate −0.01..0.03; NEER −1..1.
- **D.9:** output −0.2..0; consumption −0.25..0; investment −0.6..0; exports −0.1..0.15; imports −0.3..0.1; employment
  −0.05..0.2; consumption-deflator inflation −0.2..0.8; GDP-deflator inflation −0.5..1.5; wages −0.2..0.1; short rate −0.1..0.4;
  long rate 0..0.1; NEER −0.2..0.6.

## Cross-check against earlier reads

The ECB-BASE values agree with the independent reads in `research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/D_cross_model_irf_comparison.md`.

- **Monetary:** GDP trough −0.5325 at q7 (earlier −0.535); investment −2.14 at q9; NEER 1.736 appreciation at q9 (earlier −1.73
  in the paper's sign).
- **World demand:** GDP 0.178 at q4; exports 0.954; policy rate 0.061.
- **Cost-push:** GDP −0.172 at q8; employment +0.188 at q18.
- **Term premium:** GDP −0.274 at q1; investment −0.60 at q5.

## Reproducing

The scratch scripts are not saved in the repo. The steps are:

1. Run `pdftocairo -svg -f N -l N` on PDF pages 111–117.
2. Parse the `<path>` elements. Apply each path's `transform` matrix and keep the `L` and `C` segments.
3. Pair the grey tick marks with the `pdftotext -bbox` tick labels, and fit a linear axis per panel.
4. Evaluate each line at x = 1..20: exact at vertices, and by bisection on Bezier segments.
