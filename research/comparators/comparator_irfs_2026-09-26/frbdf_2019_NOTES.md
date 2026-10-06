# FR-BDF-2019 — IRF extraction notes (`frbdf_2019.csv`)

**Paper:** `references/wp736.pdf`, Lemoine, Turunen, Chahad, Lepetit, Zhutova, Aldama, Clerc, Laffargue, *The FR-BDF Model and an
Assessment of Monetary Policy Transmission in France*, Banque de France WP 736 (2019), 142 pp.
**Rows:** 10,364 (10,316 `digitised` + 48 `table`). Extracted 2026-09-26.

## Page numbers

`source_ref` gives the **PDF page** (as the README requires) and the printed page in brackets. The printed page is the PDF page
minus 3: Fig 5.2.7 is on PDF p.118, printed p.115. The page numbers in the task brief ("Fig 5.2.7 p.115", "Fig 6.2.2 p.119") and in
`D_cross_model_irf_comparison.md` §0.1 are **printed** numbers.

## Method: the charts were read from the PDF's vector data, not from a raster

All IRF figures in wp736 are EViews charts embedded as vector Form XObjects. So instead of reading pixel positions I parsed each
figure's content stream (scratch script: `pypdf` content-stream walk). For each panel:

* **y-axis**: each left-axis tick label is paired with its tick mark, and a linear map (value vs. y) is fitted. When a `0` tick
  exists the fit is anchored on it, so a line that sits on the zero line reads exactly 0. The maximum residual of the fit is
  reported in the precision. One panel (Fig 5.2.7 *Real imports*) prints rounded tick labels (0.13 for 0.125). For that panel
  the map uses the two exact end labels.
* **x-axis**: each x label is paired with its tick mark, and a linear map is fitted (residual ≤ 0.05 quarter on every panel).
  EViews places one polyline vertex at every simulated period, so each vertex falls on an integer horizon (tolerance 0.15
  quarter). **Each value in the CSV is the model's plotted data point itself, not an interpolation.**
* **Series identity**: by stroke colour, matched to the legend sample drawn next to each legend label. Marker-only series (the
  dotted "VAR-based" lines in Figs 6.2.2, 6.2.5 and A.2) are read from the centre of each marker glyph. For line-plus-marker series
  (MCE), the line vertex and the marker centre agree to within 1 coordinate quantum, and the CSV value is their mean.
* **Precision**: EViews writes coordinates on a 0.1-pt grid. `precision` = max(half a coordinate quantum in value units, the
  y-fit residual, half the line-vs-marker spread), rounded up to 1 significant figure. It is typically **0.1–0.2 % of the
  panel's axis range**, e.g. ±0.0002 on a GDP panel spanning −0.15..0.10. Where the same line appears in two figures and the two
  reads differ by more than 2×precision, precision is widened to half the difference (see "Duplicates").
* **Validation**: the extraction reproduces every number the text prints (table below).

Nothing was interpolated or smoothed, and no raster reading was used. Every horizon the chart plots is in the CSV, except the
items listed under "Skipped".

## Figures and tables that exist, and what was done with each

| item | PDF p. | content | extracted? |
|---|---|---|---|
| Fig 2.1.1, 2.5.1 | — | model diagrams | no (not IRFs) |
| Fig 3.1.1 | — | E-SAT data time series | no (not IRFs) |
| **Fig 3.1.2** | 25 | **E-SAT** (expectations VAR on its own) IRFs to an interest-rate shock: 5 panels, 100 quarters | **yes**, variant `E-SAT` |
| **Fig 3.1.3** | 26 | **E-SAT** IRFs to a euro-area output-gap shock: 4 panels, 100 quarters | **yes**, shock `other_ea_output_gap`, variant `E-SAT` |
| Fig 4.x.x, Tables 3.x/4.x | 38–98 | estimation results, dynamic contributions, historical series | no (not IRFs) |
| Table 4.11.1 | 104 | conditional-forecast variable status | no |
| Fig 5.1.1–5.1.3 | 106–107 | long-run convergence of an *unconditional* simulation (gaps, REER, NFA): not an impulse response | no |
| **Fig 5.2.1–5.2.7** | 109,110,112,113,114,116,118 | the seven standard shocks, 15 panels each, 40 quarters, **VAR-based expectations** (§5 is titled "Main model properties under VAR-based expectations") | **yes**, variant `VAR-based` |
| Table 6.1.1 | 120 | MCE present-value coefficients | no |
| **Fig 6.2.1** | 121 | short-rate path of the §6.2 shock (VAR-based; one line labelled "MCE and Hyb.E") | **yes** |
| **Fig 6.2.2** | 122 | output and VA inflation: VAR-based / Hyb.E. / MCE, 81 quarters | **yes** |
| **Fig 6.2.3** | 123 | 6 panels, Hyb.E. vs MCE, 124 quarters | **yes** |
| **Fig 6.2.4** | 124 | 3 panels, Hyb.E. vs MCE (124 / 81 / 81 quarters) | **yes** |
| **Fig 6.2.5** | 126 | 6 panels, Hyb.E. vs VAR-based, 124 quarters | **yes** |
| **Fig A.2** | 142 | GDP components, VAR-based / Hyb.E. / MCE, 81 quarters | **yes** |
| **Fig 6.3.1** | 128 | forward guidance: short-rate paths for 1q..8q announcements, 20 quarters | **yes**, shock `other_forward_guidance`, variants `MCE 1q`..`MCE 8q` |
| Fig 6.3.2 | 129 | forward guidance **peak** impacts against announcement length n (not a time path) | **not in CSV**: no horizon exists. The FR-BDF values are given below |
| Table 6.4.1 | 130 | APP shock sizes | used in `shock_definition` |
| **Fig 6.4.1** | 132 | APP scenario: y/y GDP growth and CPI inflation, VAR-based vs MCE, quarterly 2013Q3–2018Q4 | **yes**, shock `other_app` |
| **Table 6.4.2** | 133 | APP: annual averages 2015–2018, Full / TP-only / ER-only × VAR / MCE | **yes**, `method=table` |
| Fig A.1 (×2) | 140–141 | term-premium decomposition; prior/posterior plots | no (not IRFs) |

## Variants (expectation schemes)

| `variant` | paper's label | where |
|---|---|---|
| `VAR-based` | "VAR-based expectations" (§5 title) | Figs 5.2.1–5.2.7 (+100bp tightening etc.); Fig 6.4.1 / Table 6.4.2 ("VAR") |
| `VAR-based (-100bp)` | "VAR-based" / "VAR_based" | §6.2 figures |
| `hybrid (-100bp)` | "Hyb.E." (Hybrid: financial expectations model-consistent, the rest VAR-based; Table 6.2.1) | §6.2 figures |
| `MCE (-100bp)` | "MCE" (model-consistent, perfect foresight) | §6.2 figures |
| `MCE` | "MCE" | Fig 6.4.1 / Table 6.4.2 |
| `MCE 1q` .. `MCE 8q` | legend "1q".."8q" (MCE with fully exogenous euro area, §6.3.2) | Fig 6.3.1 |
| `E-SAT` | the E-SAT satellite VAR itself, not FR-BDF | Figs 3.1.2, 3.1.3 |

**Why the §6.2 variants carry a "(-100bp)" suffix.** The §6.2 experiment is an **EASING**: a one-quarter −100bp cut ("a decline in
the short run interest rate", p.122; Fig 6.2.1 starts at −1.0). §5.2.1 is a +100bp tightening. Both are VAR-based and both use
shock code `monetary`. Without the suffix, the two VAR-based lines would share one key and plot as a single garbled line.
Following the README's no-rescaling rule, the values keep the paper's signs. **Flip the sign of every §6.2 row to compare them
with a tightening.** The two experiments are consistent: the §6.2 VAR-based GDP peak is +0.1481 @Q11, and the §5.2.1 trough is
−0.1469 @Q11. In Fig 6.2.1 the "MCE and Hyb.E" line is a single line, so it was written under both `MCE (-100bp)` and
`hybrid (-100bp)`, with a note. It is identical to the VAR-based path within 0.0003.

## Horizon conventions

* **§5.2 and §6 figures**: axis point 1 is the shock quarter (the short rate is at +1.00/−1.00 at point 1). `horizon` =
  `horizon_q` = the axis point. §5.2: 1–40. Figs 6.2.2, 6.2.1, A.2 and the lending-rate/cost-of-capital panels of Fig 6.2.4:
  1–81. Figs 6.2.3, 6.2.5 and the first panel of Fig 6.2.4: 1–124 (the lines run 3 quarters past the last label, 121). Fig 6.3.1:
  1–20.
* **E-SAT (Figs 3.1.2, 3.1.3)**: axis point 1 is a **pre-shock** period plotted at 0, and the shock hits at axis point 2 (interest
  rate 1.004, EA output gap 0.999). `horizon` = the axis point and `horizon_q` = axis point − 1, so impact is `horizon_q`=1 as
  everywhere else. The pre-shock point was dropped. The "Interest rate" panel of Fig 3.1.2 draws only 96 axis points (the line
  stops at axis point 96, where it is back at 0.00), so it has 95 rows. The other panels have 99.
* **APP (Fig 6.4.1)**: the x-axis is calendar time, with a year label at each year's Q1 tick. The 22 plotted points are
  2013Q3–2018Q4. This was verified two ways: the first non-zero point is 2014Q4, the quarter of the first (anticipatory) APP shock
  in Table 6.4.1, and the 2015 averages of the extracted quarterly points reproduce Table 6.4.2 (VAR GDP growth 0.148 vs printed
  0.15; VAR inflation 0.168 vs 0.17). `horizon` = the calendar quarter, and `horizon_q` counts 2014Q4 as 1. The pre-shock
  quarters (2013Q3–2014Q3, all 0) were dropped.
* **Table 6.4.2**: `horizon` = calendar year, `horizon_unit=y`, `horizon_q` = the year's last quarter on the same 2014Q4 = 1
  count (2015→5, 2016→9, 2017→13, 2018→17). The table's "Total" column is quoted in `notes`. ⚠ The annual `table` rows share
  `horizon_q` 5/9/13/17 with the quarterly Fig 6.4.1 rows for the same shock/variant/variable (16 key collisions). They are
  distinguished by `horizon_unit` (`y` vs `q`) and `method`. Filter on one of these before plotting.

## Units and variable mapping — judgement calls

* **Sign conventions.** FR-BDF's NEER uses indirect quotation, so an **increase = appreciation** (fn 78, p.108), which matches the
  README. The REER is P_Q/P_cx (Fig 5.1.2), also positive = appreciation. No sign conversion was needed.
* **"VA price inflation" → `inflation_gdp_deflator`.** FR-BDF's core price is the value-added price of market branches. It is the
  closest standard code but is not the whole-economy GDP deflator. "Consumption price inflation" (the household consumption
  deflator) → `inflation_cpi`.
* **"Real household investment" / "HH investment" → `dwelling_investment`** (FR-BDF's household investment is housing).
* **Rate panels labelled "(y-o-y, pp deviation)"** in Figs 5.2.x (short-term and long-term nominal rate) are annualised rates,
  and the label is an EViews template artefact. Unit `pp_ann`.
* **Wage inflation** has no standard code, so it is `other_wage_inflation` (y/y, `pct_yoy_pp`). `nominal_wage` is used only for the
  wage-per-head **level** in Fig 6.2.3.
* **§6.2 panels without a printed unit.** §6.2 says "all the responses are presented in deviation from a baseline in pp". Fig
  6.2.2's Output panel says "in %". For the level variables in Figs 6.2.3, 6.2.5 and A.2 (wage per head, consumption price,
  exports, expected income, consumption target, the GDP components, the exchange rate), the CSV uses `pct_dev_level` and marks
  it `[inferred]` in `notes`. For the rate-like panels in Fig 6.2.4 (expected VA inflation, real HH lending rate, real cost of
  capital) it uses `pp` and says whether annualisation is stated. ⚠ *Real cost of capital (SNF SF EI)* moves −2.5 at impact for a
  100bp cut, which suggests its unit may be % of an index rather than pp. It is marked `[unverified]`.
* **Fiscal and shock-driver panels** are kept as `other_*`: government consumption/GDP (pp), social transfers/long-run GDP (pp),
  foreign demand, Brent price, trend labour efficiency. They show the shock's own path. For example, the Brent price is +10.0 for
  quarters 1–8 and then decays at 0.9.

## Shocks — the paper's definitions (full text in `shock_definition`)

France is in the euro area, so in every §5.2 experiment the **short rate is the exogenous euro-area rate and does not respond to
French variables**. The extracted panels confirm this: the short-rate panel is exactly 0 in Figs 5.2.2, 5.2.3, 5.2.4 and 5.2.6. In
Fig 5.2.5 the short-rate and NEER lines lie on the zero line; they read +0.0011 before the zero-anchored fit, which is 1
coordinate quantum. The NEER is 0 except under the short-rate shock, where it moves through UIP. In consequence the fiscal
multiplier is a "no ECB response" multiplier (the paper makes this point, p.112).

| code | figure | definition |
|---|---|---|
| `monetary` | 5.2.1 | one-period +100bp on the annualised short rate, then its E-SAT AR path (λi = 0.92) |
| `term_premium` | 5.2.2 | +100bp on the annualised long rate, estimated persistence, short rate and NEER unchanged |
| `foreign_demand` | 5.2.3 | one-period +1% on foreign demand volume, ρ = 0.9 (**transitory**) |
| `gov_spending` | 5.2.4 | ex post +1% of GDP on public consumption, ρ = 0.9 (**transitory**) |
| `oil_price` | 5.2.5 | +10% Brent for 8 quarters, then ρ = 0.9; foreign competitors' prices unchanged |
| `price_markup` | 5.2.6 | cost-push: 1% one-period shock to the VA-price equation residual (VA price +1% on impact) |
| `productivity` | 5.2.7 | permanent +1% on the level of trend labour efficiency |
| `monetary` | 6.2.x, A.2 | one-quarter **−100bp**, AR(1) 0.92, euro area exogenous, three expectation schemes |
| `monetary` (E-SAT) | 3.1.2 | +0.25pp quarterly (= +1pp annualised), persistence 0.93, inside E-SAT |
| `other_ea_output_gap` | 3.1.3 | +1pp euro-area output gap, inside E-SAT |
| `other_forward_guidance` | 6.3.1 | −25bp for n = 1..8 quarters, MCE, euro area fully exogenous |
| `other_app`, `other_app_term_premium`, `other_app_exchange_rate` | 6.4.1, T6.4.2 | APP sequence: TP −100bp and NEER −9% spread over 2014Q4–2016Q1 (Table 6.4.1); TP-only and ER-only splits in Table 6.4.2 |

**Not in the paper:** an exchange-rate shock, a risk-premium shock, an inflation-target shock, a house-price shock, and a
*permanent* world-demand shock. The ECB/FR-BDF-2026 comparators have some of these; wp736 does not.

## Validation against numbers the text prints

| text claim (page) | extracted |
|---|---|
| 5.2.1: long rate +0.16pp one period after the shock (p.108) | +0.1557 @Q2 |
| 5.2.1: NEER appreciates +0.40% one period after | +0.3991 @Q2 |
| 5.2.1: GDP −0.15% peak | −0.1469 @Q11 |
| 5.2.1: unemployment +0.1pp | +0.1100 @Q12 |
| 5.2.1: VA inflation −0.10pp "after 12 quarters" | −0.1034 @Q13 |
| 5.2.1: GDP above baseline after 24 quarters | −0.0033 @Q25, first positive @Q26 |
| 5.2.2: GDP −0.05%, unemployment +0.02pp, VA inflation −0.025pp, business inv. −0.45%, HH inv. −0.3% (pp.110–111) | −0.0523 @Q7, +0.0228 @Q9, −0.0249 @Q7, −0.4663 @Q9, −0.2955 @Q12 |
| 5.2.3: GDP +0.14%, unemployment −0.07pp, VA infl +0.075pp "after 4 quarters" (p.111) | +0.1444 @Q5, −0.0733 @Q8, +0.0755 @Q6 |
| 5.2.3: exports +0.8% and imports +0.6% on impact; consumption +0.03%, HH inv +0.04% on impact | +0.8337, +0.5773, +0.0322, +0.0376 @Q1 |
| 5.2.3: trade balance +0.1pp; business inv peak +0.2%; wage inflation +0.06pp; GDP negative after 24q | +0.0999 @Q4; +0.1979 @Q7; +0.0663 @Q12; crosses 0 between Q25 and Q26 |
| 5.2.4: GDP ≈ +1.2% on impact, negative after 18q (p.111) | +1.1519 @Q1; −0.071 @Q18 (first negative @Q17, −0.037) |
| 5.2.4: unemployment −0.1pp on impact, peak −0.45pp at 6q | −0.124 @Q1; −0.4433 @Q6 |
| 5.2.4: VA inflation +0.1pp on impact, +0.5pp after 5q; consumption +0.3%, HH inv +0.4% on impact | +0.1004 @Q1; +0.5522 @Q5; +0.3287, +0.393 @Q1 |
| 5.2.5: GDP −0.2%, unemployment +0.1pp, VA infl −0.06pp (p.111) | −0.195 @Q12; +0.1046 @Q14; −0.0635 @Q16 |
| 5.2.5: CPI inflation peak +0.25pp; wage inflation −0.12pp after 16q; imports −0.12%; exports above baseline after 22q (p.112) | +0.2483 @Q3; −0.1202 @Q18; −0.1217 @Q19; crosses 0 between Q21 and Q22 |
| 5.2.6: VA inflation +1pp on impact, peak +1.5pp; GDP −0.45% after 8q; unemployment +0.2pp; CPI +0.6pp on impact (p.112) | +1.0198 @Q1; +1.5891 @Q3; −0.4723 @Q8; +0.1802 @Q13; +0.6441 @Q1 |
| 5.2.7: VA infl −0.09pp and CPI −0.07pp after 8q; wages +0.2pp on impact, +0.6pp at 4q; ≈ −0.05pp at 20q (p.114) | −0.0885 and −0.0704 @Q8; +0.2297 @Q1, +0.6147 @Q4; −0.0644 @Q20 |
| 3.1.2: output-gap trough −0.34pp, VA inflation −0.24pp, "hump after around three years" (p.22) | −0.3446 @h12, −0.2417 @h15 |
| 6.2: E-SAT output gap peak 0.34% (p.120) | 0.3446 (Fig 3.1.2) |
| 6.3.1: 25bp cut held n quarters | every path is exactly −0.2500 for n quarters, then decays at ≈0.92 |
| Table 6.4.2, VAR 2015: GDP 0.15, inflation 0.17 | mean of Fig 6.4.1's 2015 quarters: 0.148, 0.168 |

These match `D_cross_model_irf_comparison.md` §1.1–1.2, which was also a vector read of this PDF: VAR GDP −0.147 @11,
unemployment +0.110 @12, long rate +0.156 @2, NEER +0.399 @2, fiscal GDP +1.151 @Q1, unemployment −0.443 @6, VA inflation
+0.552 @5.

## Duplicates removed

The same line appears in more than one §6.2 figure. To avoid double-plotting, only one copy was kept: the figure with the longest
horizon, or the main-text figure on a tie. The disagreement between the two independent reads is reported in each kept row's
`notes`:

| series | kept | dropped | common q | max abs diff |
|---|---|---|---|---|
| gdp, all three variants | Fig 6.2.2 | Fig A.2 "Output" | 81 | 0.0005 / 0.0007 / 0.0005 |
| exports, hybrid | Fig 6.2.3 | Fig 6.2.5, Fig A.2 | 124 / 81 | 0.0025 / 0.0014 |
| exports, MCE | Fig 6.2.3 | Fig A.2 | 81 | 0.0045 → precision widened to 0.003 |
| exports, VAR-based | Fig 6.2.5 | Fig A.2 | 81 | 0.0016 |
| expected real disposable income, hybrid | Fig 6.2.3 | Fig 6.2.5 | 124 | 0.0005 |

## Skipped, and why

* **Fig 6.3.2 (forward-guidance peak impacts).** It plots the *peak* response against announcement length n, not a time path, so
  no horizon can be assigned without inventing one. The FR-BDF points (blue markers, right-hand axis; read from the vector
  data, ±0.0001 GDP / ±0.0002 inflation):

  | n (quarters of −25bp) | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
  |---|---|---|---|---|---|---|---|---|
  | peak GDP level (% dev.) | 0.0468 | 0.0509 | 0.0552 | 0.0599 | 0.0646 | 0.0695 | 0.0746 | 0.0796 |
  | peak y/y inflation (pp) | 0.0344 | 0.0375 | 0.0406 | 0.0441 | 0.0472 | 0.0507 | 0.0542 | 0.0577 |

  The DSGE comparators in the same figure (non-discounted NK, discounted NK, FPH) are other models and were not extracted.
* **E-SAT pre-shock point** (axis point 1 of Figs 3.1.2/3.1.3, value 0), and the **pre-shock quarters of Fig 6.4.1**
  (2013Q3–2014Q3, all 0).
* **Non-IRF figures**: 2.1.1, 2.5.1, 3.1.1, all Fig 4.x (dynamic contributions and historical series), 5.1.1–5.1.3 (unconditional
  convergence), A.1.
* **Text statements without a horizon** (e.g. 5.2.2 "peak impact of −0.05%") were not added as `text` rows. Each is covered by the
  digitised series, which is more precise than the rounded prose, and the prose values are cross-checked in the validation table
  above.
* No line was unreadable. There are no gaps: every panel yielded a vertex (or marker) at every axis point it plots.

## Confidence

**High.** The values are the plotted data points, recovered from the PDF's own vector coordinates. They are exact up to EViews's
0.1-pt coordinate rounding, stated per row in `precision`. The x-mapping is exact (integer vertices, residual ≤ 0.05 q), and the
extraction reproduces every number printed in the text. The main residual risks are interpretive, not numerical:
(i) the unit of the §6.2 panels that print no unit (`[inferred]` in `notes`); (ii) the code mapping of VA-price inflation to
`inflation_gdp_deflator`; (iii) the sign of the §6.2 easing, which a reader must flip to compare with a tightening.

## Per-panel axis scales used

`y range` is the plotted axis range (value at the frame's bottom .. top edge). Every panel's y-map comes from its own tick
labels. `points` = axis points on the chart. `read from` = polyline vertices (`line`), marker centres (`mark`) or both.

| fig | panel | variable | y range | variants | points | read from |
|---|---|---|---|---|---|---|
| 3.1.2 | Interest rate (annualized) | `policy_rate` | -0.204 .. 1.2 | E-SAT | 96 | line |
| 3.1.2 | French Output gap | `output_gap` | -0.401 .. 0.101 | E-SAT | 100 | line |
| 3.1.2 | French VA inflation (annualized) | `inflation_gdp_deflator` | -0.251 .. 0.0506 | E-SAT | 100 | line |
| 3.1.2 | EA Output gap | `other_ea_output_gap` | -0.803 .. 0.202 | E-SAT | 100 | line |
| 3.1.2 | EA VA inflation (annualized) | `other_ea_inflation` | -0.201 .. 0.0405 | E-SAT | 100 | line |
| 3.1.3 | EA Output gap | `other_ea_output_gap` | -0.203 .. 1.2 | E-SAT | 100 | line |
| 3.1.3 | French Output gap | `output_gap` | -0.101 .. 0.25 | E-SAT | 100 | line |
| 3.1.3 | French VA inflation (annualized) | `inflation_gdp_deflator` | -0.0503 .. 0.15 | E-SAT | 100 | line |
| 3.1.3 | Interest rate (annualized) | `policy_rate` | -0.0407 .. 0.281 | E-SAT | 100 | line |
| 5.2.1 | Real GDP (% deviation) | `gdp` | -0.151 .. 0.101 | VAR-based | 40 | line |
| 5.2.1 | Real private consumption (% deviation) | `consumption` | -0.161 .. 0.0406 | VAR-based | 40 | line |
| 5.2.1 | Real business investment (% deviation) | `business_investment` | -0.804 .. 0.203 | VAR-based | 40 | line |
| 5.2.1 | Real household investment (% deviation) | `dwelling_investment` | -0.804 .. 0.203 | VAR-based | 40 | line |
| 5.2.1 | Real exports (% deviation) | `exports` | -0.202 .. 0.402 | VAR-based | 40 | line |
| 5.2.1 | Real imports (% deviation) | `imports` | -0.301 .. 0.101 | VAR-based | 40 | line |
| 5.2.1 | Trade balance/GDP (pp deviation) | `trade_balance` | -0.0205 .. 0.0803 | VAR-based | 40 | line |
| 5.2.1 | Unemployment rate (pp deviation) | `unemployment_rate` | -0.0809 .. 0.121 | VAR-based | 40 | line |
| 5.2.1 | Consumption price inflation (y-o-y, pp deviation) | `inflation_cpi` | -0.1 .. 0.0204 | VAR-based | 40 | line |
| 5.2.1 | VA price inflation (y-o-y, pp deviation) | `inflation_gdp_deflator` | -0.121 .. 0.0404 | VAR-based | 40 | line |
| 5.2.1 | Wage inflation (y-o-y, pp deviation) | `other_wage_inflation` | -0.161 .. 0.0406 | VAR-based | 40 | line |
| 5.2.1 | Short-term nominal rate (y-o-y, pp deviation) | `policy_rate` | -0.00396 .. 1.2 | VAR-based | 40 | line |
| 5.2.1 | Long-term nominal rate (y-o-y, pp deviation) | `long_rate_10y` | -0.000528 .. 0.16 | VAR-based | 40 | line |
| 5.2.1 | Nominal effective exchange rate (% deviation) | `exchange_rate` | -0.00165 .. 0.501 | VAR-based | 40 | line |
| 5.2.1 | Real effective echange rate (% deviation) | `real_exchange_rate` | -0.405 .. 0.603 | VAR-based | 40 | line |
| 5.2.2 | Real GDP (% deviation) | `gdp` | -0.0604 .. 0.0403 | VAR-based | 40 | line |
| 5.2.2 | Real private consumption (% deviation) | `consumption` | -0.151 .. 0.101 | VAR-based | 40 | line |
| 5.2.2 | Real business investment (% deviation) | `business_investment` | -0.502 .. 0.102 | VAR-based | 40 | line |
| 5.2.2 | Real household investment (% deviation) | `dwelling_investment` | -0.301 .. 0.101 | VAR-based | 40 | line |
| 5.2.2 | Real exports (% deviation) | `exports` | -0.0405 .. 0.0603 | VAR-based | 40 | line |
| 5.2.2 | Real imports (% deviation) | `imports` | -0.121 .. 0.0806 | VAR-based | 40 | line |
| 5.2.2 | Trade balance/GDP (pp deviation) | `trade_balance` | -0.0202 .. 0.0301 | VAR-based | 40 | line |
| 5.2.2 | Unemployment rate (pp deviation) | `unemployment_rate` | -0.0302 .. 0.0302 | VAR-based | 40 | line |
| 5.2.2 | Consumption price inflation (y-o-y, pp deviation) | `inflation_cpi` | -0.0302 .. 0.0201 | VAR-based | 40 | line |
| 5.2.2 | VA price inflation (y-o-y, pp deviation) | `inflation_gdp_deflator` | -0.0302 .. 0.0201 | VAR-based | 40 | line |
| 5.2.2 | Wage inflation (y-o-y, pp deviation) | `other_wage_inflation` | -0.0302 .. 0.0201 | VAR-based | 40 | line |
| 5.2.2 | Short-term nominal rate (y-o-y, pp deviation) | `policy_rate` | -1.01 .. 1.01 | VAR-based | 40 | line |
| 5.2.2 | Long-term nominal rate (y-o-y, pp deviation) | `long_rate_10y` | -0.0033 .. 1 | VAR-based | 40 | line |
| 5.2.2 | Nominal effective exchange rate (% deviation) | `exchange_rate` | -1.01 .. 1.01 | VAR-based | 40 | line |
| 5.2.2 | Real effective echange rate (% deviation) | `real_exchange_rate` | -0.0604 .. 0.0403 | VAR-based | 40 | line |
| 5.2.3 | Real GDP (% deviation) | `gdp` | -0.041 .. 0.161 | VAR-based | 40 | line |
| 5.2.3 | Real private consumption (% deviation) | `consumption` | -0.00033 .. 0.1 | VAR-based | 40 | line |
| 5.2.3 | Real business investment (% deviation) | `business_investment` | -0.0512 .. 0.201 | VAR-based | 40 | line |
| 5.2.3 | Real household investment (% deviation) | `dwelling_investment` | -0.101 .. 0.151 | VAR-based | 40 | line |
| 5.2.3 | Real exports (% deviation) | `exports` | -0.204 .. 1 | VAR-based | 40 | line |
| 5.2.3 | Real imports (% deviation) | `imports` | -0.203 .. 0.602 | VAR-based | 40 | line |
| 5.2.3 | Trade balance/GDP (pp deviation) | `trade_balance` | -0.0407 .. 0.12 | VAR-based | 40 | line |
| 5.2.3 | Unemployment rate (pp deviation) | `unemployment_rate` | -0.0804 .. 0.0203 | VAR-based | 40 | line |
| 5.2.3 | Consumption price inflation (y-o-y, pp deviation) | `inflation_cpi` | -0.0205 .. 0.0803 | VAR-based | 40 | line |
| 5.2.3 | VA price inflation (y-o-y, pp deviation) | `inflation_gdp_deflator` | -0.0205 .. 0.0803 | VAR-based | 40 | line |
| 5.2.3 | Wage inflation (y-o-y, pp deviation) | `other_wage_inflation` | -0.0205 .. 0.0803 | VAR-based | 40 | line |
| 5.2.3 | Foreign demand (% deviation) | `other_foreign_demand` | -0.0033 .. 1 | VAR-based | 40 | line |
| 5.2.3 | Short-term nominal rate (y-o-y, pp deviation) | `policy_rate` | -1.01 .. 1.01 | VAR-based | 40 | line |
| 5.2.3 | Nominal effective exchange rate (% deviation) | `exchange_rate` | -1.01 .. 1.01 | VAR-based | 40 | line |
| 5.2.3 | Real effective echange rate (% deviation) | `real_exchange_rate` | -0.000825 .. 0.251 | VAR-based | 40 | line |
| 5.2.4 | Real GDP (% deviation) | `gdp` | -0.407 .. 1.2 | VAR-based | 40 | line |
| 5.2.4 | Real private consumption (% deviation) | `consumption` | -0.403 .. 0.403 | VAR-based | 40 | line |
| 5.2.4 | Real business investment (% deviation) | `business_investment` | -0.41 .. 1.61 | VAR-based | 40 | line |
| 5.2.4 | Real household investment (% deviation) | `dwelling_investment` | -0.809 .. 1.21 | VAR-based | 40 | line |
| 5.2.4 | Real exports (% deviation) | `exports` | -1 .. 0.204 | VAR-based | 40 | line |
| 5.2.4 | Real imports (% deviation) | `imports` | -0.407 .. 1.2 | VAR-based | 40 | line |
| 5.2.4 | Trade balance/GDP (pp deviation) | `trade_balance` | -0.351 .. -0.049 | VAR-based | 40 | line |
| 5.2.4 | Unemployment rate (pp deviation) | `unemployment_rate` | -0.603 .. 0.202 | VAR-based | 40 | line |
| 5.2.4 | Consumption price inflation (y-o-y, pp deviation) | `inflation_cpi` | -0.102 .. 0.502 | VAR-based | 40 | line |
| 5.2.4 | VA price inflation (y-o-y, pp deviation) | `inflation_gdp_deflator` | -0.203 .. 0.602 | VAR-based | 40 | line |
| 5.2.4 | Wage inflation (y-o-y, pp deviation) | `other_wage_inflation` | -0.203 .. 0.602 | VAR-based | 40 | line |
| 5.2.4 | Short-term nominal rate (y-o-y, pp deviation) | `policy_rate` | -1.01 .. 1.01 | VAR-based | 40 | line |
| 5.2.4 | Real effective exchange rate (% deviation) | `real_exchange_rate` | -0.0033 .. 1 | VAR-based | 40 | line |
| 5.2.4 | Government consumption/GDP (pp deviation) | `other_gov_consumption_to_gdp` | -0.0033 .. 1 | VAR-based | 40 | line |
| 5.2.4 | Social transfers/long-run GDP (pp deviation) | `other_social_transfers_to_gdp` | -0.201 .. -0.0395 | VAR-based | 40 | line |
| 5.2.5 | Real GDP (% deviation) | `gdp` | -0.201 .. 0.0508 | VAR-based | 40 | line |
| 5.2.5 | Real private consumption (% deviation) | `consumption` | -0.251 .. 0.000826 | VAR-based | 40 | line |
| 5.2.5 | Real business investment (% deviation) | `business_investment` | -0.402 .. 0.102 | VAR-based | 40 | line |
| 5.2.5 | Real household investment (% deviation) | `dwelling_investment` | -0.161 .. 0.000529 | VAR-based | 40 | line |
| 5.2.5 | Real exports (% deviation) | `exports` | -0.302 .. 0.301 | VAR-based | 40 | line |
| 5.2.5 | Real imports (% deviation) | `imports` | -0.161 .. 0.000529 | VAR-based | 40 | line |
| 5.2.5 | Trade balance/GDP (pp deviation) | `trade_balance` | -0.201 .. 0.101 | VAR-based | 40 | line |
| 5.2.5 | Unemployment rate (pp deviation) | `unemployment_rate` | -0.0405 .. 0.121 | VAR-based | 40 | line |
| 5.2.5 | Consumption price inflation (y-o-y, pp deviation) | `inflation_cpi` | -0.202 .. 0.301 | VAR-based | 40 | line |
| 5.2.5 | VA price inflation (y-o-y, pp deviation) | `inflation_gdp_deflator` | -0.0803 .. 0.0203 | VAR-based | 40 | line |
| 5.2.5 | Wage inflation (y-o-y, pp deviation) | `other_wage_inflation` | -0.151 .. 0.101 | VAR-based | 40 | line |
| 5.2.5 | Brent price (% deviation) | `other_oil_price` | -0.0396 .. 12 | VAR-based | 40 | line |
| 5.2.5 | Short-term nominal rate (y-o-y, pp deviation) | `policy_rate` | -1.01 .. 1 | VAR-based | 40 | line |
| 5.2.5 | Nominal effective exchange rate (% deviation) | `exchange_rate` | -1.01 .. 1 | VAR-based | 40 | line |
| 5.2.5 | Real effective echange rate (% deviation) | `real_exchange_rate` | -0.402 .. 0.00132 | VAR-based | 40 | line |
| 5.2.6 | Real GDP (% deviation) | `gdp` | -0.502 .. 0.102 | VAR-based | 40 | line |
| 5.2.6 | Real private consumption (% deviation) | `consumption` | -0.301 .. 0.101 | VAR-based | 40 | line |
| 5.2.6 | Real business investment (% deviation) | `business_investment` | -0.301 .. 0.101 | VAR-based | 40 | line |
| 5.2.6 | Real household investment (% deviation) | `dwelling_investment` | -0.804 .. 0.203 | VAR-based | 40 | line |
| 5.2.6 | Real exports (% deviation) | `exports` | -1.21 .. 0.404 | VAR-based | 40 | line |
| 5.2.6 | Real imports (% deviation) | `imports` | -0.402 .. 0.202 | VAR-based | 40 | line |
| 5.2.6 | Trade balance/GDP (pp deviation) | `trade_balance` | -0.302 .. 0.302 | VAR-based | 40 | line |
| 5.2.6 | Unemployment rate (pp deviation) | `unemployment_rate` | -0.101 .. 0.201 | VAR-based | 40 | line |
| 5.2.6 | Consumption price inflation (y-o-y, pp deviation) | `inflation_cpi` | -1.01 .. 1.51 | VAR-based | 40 | line |
| 5.2.6 | VA price inflation (y-o-y, pp deviation) | `inflation_gdp_deflator` | -1.01 .. 2.01 | VAR-based | 40 | line |
| 5.2.6 | Wage inflation (y-o-y, pp deviation) | `other_wage_inflation` | -0.405 .. 0.603 | VAR-based | 40 | line |
| 5.2.6 | Short-term nominal rate (y-o-y, pp deviation) | `policy_rate` | -1.01 .. 1.01 | VAR-based | 40 | line |
| 5.2.6 | Long-term nominal rate (y-o-y, pp deviation) | `long_rate_10y` | -1.01 .. 1.01 | VAR-based | 40 | line |
| 5.2.6 | Nominal effective exchange rate (% deviation) | `exchange_rate` | -1.01 .. 1.01 | VAR-based | 40 | line |
| 5.2.6 | Real effective echange rate (% deviation) | `real_exchange_rate` | -0.41 .. 1.61 | VAR-based | 40 | line |
| 5.2.7 | Real GDP (% deviation) | `gdp` | -0.0033 .. 1 | VAR-based | 40 | line |
| 5.2.7 | Long-run real GDP (% deviation) | `potential_output` | -0.0033 .. 1 | VAR-based | 40 | line |
| 5.2.7 | Output gap (pp deviation) | `output_gap` | -0.12 .. 0.000396 | VAR-based | 40 | line |
| 5.2.7 | Real private consumption (% deviation) | `consumption` | -0.00264 .. 0.802 | VAR-based | 40 | line |
| 5.2.7 | Real business investment (% deviation) | `business_investment` | -0.00264 .. 0.802 | VAR-based | 40 | line |
| 5.2.7 | Real household investment (% deviation) | `dwelling_investment` | -0.205 .. 0.803 | VAR-based | 40 | line |
| 5.2.7 | Real exports (% deviation) | `exports` | -0.00132 .. 0.401 | VAR-based | 40 | line |
| 5.2.7 | Real imports (% deviation) | `imports` | 0.0995 .. 0.25 | VAR-based | 40 | line |
| 5.2.7 | Trade balance/GDP (pp deviation) | `trade_balance` | -0.1 .. 0.0204 | VAR-based | 40 | line |
| 5.2.7 | Unemployment rate (pp deviation) | `unemployment_rate` | -0.000528 .. 0.16 | VAR-based | 40 | line |
| 5.2.7 | Consumption price inflation (y-o-y, pp deviation) | `inflation_cpi` | -0.0803 .. 0.000264 | VAR-based | 40 | line |
| 5.2.7 | VA price inflation (y-o-y, pp deviation) | `inflation_gdp_deflator` | -0.1 .. 0.00033 | VAR-based | 40 | line |
| 5.2.7 | Wage inflation (y-o-y, pp deviation) | `other_wage_inflation` | -0.205 .. 0.803 | VAR-based | 40 | line |
| 5.2.7 | Real effective exchange rate (% deviation) | `real_exchange_rate` | -0.502 .. 0.00165 | VAR-based | 40 | line |
| 5.2.7 | Trend labor efficiency (% deviation) | `other_trend_labour_efficiency` | 0.197 .. 1 | VAR-based | 40 | line |
| 6.2.1 | Short-run interest rate (annualized) | `policy_rate` | -1.2 .. 0.00117 | MCE and Hyb.E, VAR-based | 81 | line/linemark |
| 6.2.2 | Output (deviation from baseline, in %) | `gdp` | -0.201 .. 0.3 | MCE, VAR-based, hybrid | 81 | line/linemark/mark |
| 6.2.2 | VA price inflation (annualized, deviation from baseline, in pp) | `inflation_gdp_deflator` | -0.1 .. 0.2 | MCE, VAR-based, hybrid | 81 | line/linemark/mark |
| 6.2.3 | Expected sum of future unemployment gaps | `other_expected_unemployment_gap_pv` | -0.0803 .. 0.0403 | MCE, hybrid | 124 | line/linemark |
| 6.2.3 | Wage per head (market branches) | `nominal_wage` | -0.204 .. 1 | MCE, hybrid | 124 | line/linemark |
| 6.2.3 | Consumption price | `price_level` | -0.102 .. 0.602 | MCE, hybrid | 124 | line/linemark |
| 6.2.3 | Exports | `exports` | -0.604 .. 0.803 | MCE, hybrid | 124 | line/linemark |
| 6.2.3 | Expected real disposable income (volume) | `other_expected_real_disposable_income` | -0.161 .. 0.201 | MCE, hybrid | 124 | line/linemark |
| 6.2.3 | HH consumption target | `other_consumption_target` | -0.201 .. 0.301 | MCE, hybrid | 124 | line/linemark |
| 6.2.4 | Expected VA inflation | `other_expected_va_inflation` | -0.0101 .. 0.0501 | MCE, hybrid | 124 | line/linemark |
| 6.2.4 | Real bank lending rate for HH | `other_real_hh_lending_rate` | -0.1 .. 0.0203 | MCE, hybrid | 81 | line/linemark |
| 6.2.4 | Real cost of capital (SNF SF EI ) | `other_real_cost_of_capital` | -3.01 .. 0.507 | MCE, hybrid | 81 | line/linemark |
| 6.2.5 | Long-run interest rate (annualized) | `long_rate_10y` | -0.281 .. 0.000699 | VAR-based, hybrid | 124 | line/mark |
| 6.2.5 | Nominal bank lending rate (annualized) for HH | `other_hh_lending_rate` | -0.201 .. 0.000499 | VAR-based, hybrid | 124 | line/mark |
| 6.2.5 | WACC (annualized) | `other_wacc` | -0.281 .. 0.000699 | VAR-based, hybrid | 124 | line/mark |
| 6.2.5 | Exchange rate | `exchange_rate` | -3.21 .. 0.008 | VAR-based, hybrid | 124 | line/mark |
| 6.2.5 | Exports | `exports` | -0.605 .. 0.802 | VAR-based, hybrid | 124 | line/mark |
| 6.2.5 | Expected real disposable income (volume) | `other_expected_real_disposable_income` | -0.161 .. 0.201 | VAR-based, hybrid | 124 | line/mark |
| A.2 | Output | `gdp` | -0.201 .. 0.301 | MCE, VAR-based, hybrid | 81 | line/linemark/mark |
| A.2 | HH consumption | `consumption` | -0.201 .. 0.251 | MCE, VAR-based, hybrid | 81 | line/linemark/mark |
| A.2 | Business investment | `business_investment` | -0.202 .. 1 | MCE, VAR-based, hybrid | 81 | line/linemark/mark |
| A.2 | HH investment | `dwelling_investment` | -0.403 .. 1 | MCE, VAR-based, hybrid | 81 | line/linemark/mark |
| A.2 | Exports | `exports` | -0.602 .. 0.802 | MCE, VAR-based, hybrid | 81 | line/linemark/mark |
| A.2 | Imports | `imports` | -0.402 .. 0.802 | MCE, VAR-based, hybrid | 81 | line/linemark/mark |
| 6.3.1 | Short-run interest rate (annualized) | `policy_rate` | -0.28 .. -0.0398 | MCE 1q, MCE 2q, MCE 3q, MCE 4q, MCE 5q, MCE 6q, MCE 7q, MCE 8q | 20 | line |
| 6.4.1 | GDP growth rate | `other_gdp_growth_yoy` | -0.201 .. 0.501 | MCE, VAR-based | 17 | line |
| 6.4.1 | Consumer price inflation | `inflation_cpi` | -0.000585 .. 0.6 | MCE, VAR-based | 17 | line |
