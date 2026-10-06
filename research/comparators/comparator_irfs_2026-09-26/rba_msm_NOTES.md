# RBA-MSM: Rees, Smith and Hall (2015), "A Multi-sector Model of the Australian Economy", RBA RDP 2015-07

Paper: `references/rba-dsge.pdf` (73 PDF pages). Output: `rba_msm.csv`, with **1,188 rows** in **67 series** (shock × variant × variable).

## What the paper contains

| Figure | PDF page (printed) | Content | Extracted |
|---|---|---|---|
| Fig 1 | 30–31 (22–23) | Data and one-sided predictions | no (not an IRF) |
| **Fig 2** | **33** (25) | Monetary policy shock, aggregate variables (8 panels) | yes, all 8 medians |
| **Fig 3** | **34** (26) | Monetary policy shock, sectoral variables (8 panels) | yes, all 8 medians |
| **Fig 4** | **36** (28) | Risk-premium shock, aggregate variables (8 panels) | yes, all 8 medians |
| **Fig 5** | **37** (29) | Risk-premium shock, sectoral variables (8 panels) | yes, all 8 medians |
| **Fig 6** | **38** (30) | Resource-price shock, aggregate variables (8 panels) | yes, all 8 medians |
| **Fig 7** | **40** (32) | Resource-price shock, sectoral variables (8 panels) | yes, all 8 medians |
| **Fig 8** | **44** (36) | Resource-price *scenario*: constant vs endogenous exchange rate (6 panels × 2 lines) | yes, all 12 lines |
| **Fig 9** | **46** (38) | Resource-price *scenario*: anticipated vs unanticipated path (6 panels × 2 lines) | 7 lines (see below) |
| Figs 10–11 | 47, 50 | Historical decompositions of GDP growth and inflation | no (not IRFs) |
| Tables 1–5 | 24–41 | Calibration, steady state, estimates, variance decomposition | no (no IRF numbers) |

The paper prints **no IRF tables**. Every value is `method=digitised`. The paper shows IRFs only for these three shocks. It has **no** foreign-demand, sectoral-productivity or fiscal IRFs, although the model contains those shocks. Figures 2–7 show a posterior median with 5th/95th percentile bands.

## How the values were read (vector extraction, not visual)

The figures are embedded as **vector graphics**: `pdfimages -list` finds no raster images on pages 33–46. Each page was converted to SVG with `pdftocairo -svg`. Every plotted line was then read directly from its path vertices, with the path's transform matrix applied to give page coordinates.

- **Line identity** comes from stroke colour. In Figs 2–7 the median is dark purple and the percentile bands are light lilac. Fig 8 is navy for constant FX and orange for endogenous FX. Fig 9 is dark red for anticipated and light blue for unanticipated. These colours were checked against the legends on the page images.
- **y-axis:** each panel was calibrated on its own. Every printed tick label (position from `pdftotext -bbox`) was snapped to the gridline or zero line drawn at that height, and a linear map was fitted. For every panel except one (below), the maximum label-fit residual is ≤ 0.0003 in axis units.
- **x-axis:** calibrated on the printed quarter tick labels. The path vertices fall on integer quarters to within 0.05. Figs 2–7 run **h = 0…19** (h = 0 is the impact quarter; the x axis starts at 0). Figs 8–9 run **h = 0…11**.
- **Missing vertices:** 53 rows have no path vertex at that quarter, because the PDF drops collinear or near-coincident points on flat stretches. Those rows are linearly interpolated between the neighbouring vertices, and each one is flagged in `notes`.
- **Axis scales used** (gridline labels) are as printed on each panel. Examples: Fig 2 GDP 0.0/−0.5, Consumption 0.00/−0.25, Investment 0.0/−2.5, Inflation 0.0/−0.2, Cash rate 1.0/0.5, RER 1.2/0.6, Exports 0.5/0.0/−0.5, Imports 0/−1/−2. The script reads them directly for every panel.

### Accuracy checks (independent of the fit)
- **Fig 2 cash rate at h=0 = 1.0000.** The paper says the shock is scaled to exactly +100bp on impact.
- **Fig 8/9 imposed resource-price path = −10.0001** at every quarter. The paper imposes −10%.
- The **Fig 9 "unanticipated" line reproduces the Fig 8 "endogenous FX" line** in all 5 shared panels to within 0.0001 (same experiment, separate figures).
- Prose claims match. GDP trough after a monetary shock is −0.63 at h=3 (paper: "0.6 per cent at its trough"). Risk-premium inflation at impact is −0.42 (paper: "annualised inflation by 0.4 per cent on impact"). Resource-price RER is +1.51 at h=0 and +1.00 at h=19 (paper: "1.5 per cent appreciation… after five years it remains 1 per cent above").

The `precision` column is set to **1% of the panel's gridline interval**, for example ±0.005 on a 0.5 grid. That is conservative: the checks above show the extraction reproduces known values to about 0.0001. The real limit is how faithfully the authors' plotting software stored the data, which cannot be checked further.

## Coding choices

| Paper | CSV code | Why |
|---|---|---|
| Monetary policy shock (Figs 2–3) | `monetary` | +100bp on impact by construction (1 s.d. = 40bp) |
| Risk-premium shock (Figs 4–5) | `exchange_rate` | A UIP risk-premium shock, scaled to a **10% initial nominal appreciation** (1 s.d. = 3.4%). The paper calls it "similar to a pure 'exchange rate' shock". It is coded as the appreciation shock because the README's `exchange_rate` is defined as appreciation. Recode to `risk_premium` if the comparator set treats UIP shocks that way; the sign here is appreciation. |
| Resource-price shock (Figs 6–7) | `commodity_price` | Temporary +10% in **foreign-currency** resource prices (1 s.d. = 5.7%) |
| Resource-price scenario (Figs 8–9) | `other_resource_price_scenario` | Not an IRF: a **−10% path held for 12 quarters**, imposed by shock sequences. It gets its own code so it does not plot on top of the +10% temporary IRF. |
| Investment (aggregate) | `total_investment` | Observable is **private** GFCF (Appendix B). The model has no separate housing sector. |
| Inflation (aggregate) | `inflation_cpi`, `pp_ann` | The model's consumer-price inflation; the estimation observable is **trimmed-mean** CPI (Appendix B). Annualisation is confirmed by the Fig 4 text (−0.4 "annualised") matching the chart (−0.42). |
| Cash rate | `policy_rate`, `pp_ann` | Measured as 400×r (eq. A56), so annualised pp. |
| Real exchange rate / Nominal exchange rate | `real_exchange_rate` / `exchange_rate` | **Paper sign is positive = appreciation.** Confirmed by the text: tightening makes it "appreciate" and the line is positive; a −10% resource-price path makes it "depreciate" and the line is negative. No conversion was applied. |
| Sectoral panels | `other_va_nontradeables`, `other_va_nonresource_tradeables`, `other_va_resources`, `other_inflation_nontradeables`, `other_inflation_nonresource_tradeables`, `other_investment_nontradeables`, `other_investment_nonresource_tradeables`, `other_investment_resources` | The paper's panel titles "Value added – tradeables" and "Investment – tradeables" refer to the **non-resource** tradeable sector (per the text and Appendix B). Fig 9 "Mining investment" maps to `other_investment_resources`. |
| Resource prices (Figs 8–9) | `other_resource_prices` | Foreign-currency resource prices; this is the imposed conditioning path. |

`variant` is `baseline` for Figs 2–7. For the scenarios it is `unanticipated, constant exchange rate`, `unanticipated, endogenous exchange rate` or `anticipated, endogenous exchange rate`.

## Skipped, and caveats

1. **5th/95th percentile bands were not extracted into the CSV.** The schema has no band column, and adding them as extra variants would clutter the common-axis plots. They are fully readable by the same method (16 band paths per IRF page) if wanted later.
2. **Fig 9 unanticipated line, 5 of 6 panels dropped** (resource prices, nominal FX, GDP, inflation, cash rate). They duplicate the Fig 8 endogenous-FX line to within 0.0001. Only the Fig 9 mining-investment panel is kept for that variant.
3. **Axis-label ambiguity, Fig 7 "Investment – tradeables" (p.40), left axis.** The labels are printed as **0 / −2 / −3** on three *equally spaced* gridlines, which is impossible for a linear axis. We scaled on the outer labels 0 and −3, reading the middle label as −1.5 rounded to an integer. If instead the bottom label is the wrong one (true axis 0/−2/−4), every value in that series would be ×4/3; for example the trough would be −2.81 instead of −2.11. This is flagged in every affected row. No other panel had a label inconsistency.
4. **Inflation annualisation is inferred, not stated,** for the sectoral inflation panels (Figs 3, 5, 7) and the scenario inflation panels (Figs 8–9). It is assumed by analogy with the aggregate panel, where the text confirms it. Flagged in `notes`.
5. **Prose vs chart discrepancies in the Fig 8 text (p.45).** We kept the chart values.
   - The text says the nominal exchange rate reaches "around 2.5 per cent below" after three years; the chart shows −2.19 at h=11.
   - The text says GDP is "around 0.1 per cent higher" with a depreciating exchange rate; the chart shows +0.04 to +0.06.
   - The text says exports are "0.5 per cent lower after one year" without depreciation; the chart shows a 0.61–0.67 gap at h=3–4.
6. No values were invented. Every line in Figs 2–9 was found and read; none was unreadable. Two lines are fully hidden under another line on the printed page: the Fig 8 endogenous-FX resource-price path and the Fig 9 unanticipated resource-price path. They were still read from the vector data, and this is noted in their rows.
