# rba_transmission — extraction notes

**Paper:** Mulqueeney, Ballantyne and Hambur, "Monetary Policy Transmission through the Lens of the RBA's Models",
RBA *Bulletin*, April 2025 (`references/RBA_mon_transmission.pdf`, 12 PDF pages; printed pp. 9–20).
**Output:** `rba_transmission.csv`: 732 rows, 34 model × variable × variant lines. Passes `combine.check()` with 0 errors.

## Shock

Every IRF chart uses the same experiment, from the chart footnotes: *"Response after the cash rate increases by 100 basis points for
one quarter and follows the path of interest rates implied by each model's policy rule after that."* The cash-rate paths therefore
differ by model after quarter 1 (Graph 3). MARTIN falls to about −30bp by q6; Beckers (2020) stays near +100bp for about 5 quarters.
The paper warns that this confounds the comparison. Footnote 9 says that in the MARTIN and DINGO exercises from Graph 4 on, public
demand is held unresponsive. The Graph 4–7 total lines equal the Graph 1–2 lines to less than 0.0001, so this probably applied to
Graph 1 as well [inferred]. For Graphs 6–7, footnote 11 says the channels are isolated by holding the exchange rate at baseline on
the same cash-rate path. In the DSGE, agents also expect it to stay at baseline. MARTIN is also run a second time with house prices,
dwelling investment, the equity earnings yield and the business lending rate held at baseline. No normalisation was applied, and
values are in the paper's shock size.

**Horizon convention.** Graphs 1–5 have an x-axis labelled 0, 4, …, 20 (24), but the first plotted point sits one quarter to the
right of 0. The cash rate is exactly +100bp at that point in every model, so it is the impact quarter and is recorded as
`horizon = 1`. Graphs 6–7 label their categories 1…20 directly. `horizon_q = horizon` throughout.

## Figures in the paper and what was extracted

| Graph | PDF page (printed) | Content | Extracted |
|---|---|---|---|
| 1 | p.3 (11) | Real GDP, % deviation from baseline; lines for MARTIN, DINGO, Beckers (2020), Murphy | 4 lines × q1–q20 → `gdp`, `pct_dev_level` |
| 2 | p.3 (11) | Year-ended inflation, ppt deviation. Trimmed mean for MARTIN, DINGO and Beckers; HFCE implicit deflator for Murphy | 3 × `inflation_core` + Murphy as `inflation_cpi`, `pct_yoy_pp`, q1–q20 |
| 3 | p.3 (11) | Cash-rate paths, bps | 4 lines × q1–q20 → `policy_rate`, converted bps → pp (÷100), unit `pp_ann` |
| 4 | p.5 (13) | MARTIN GDP, stacked-bar contributions (business inv., consumption, dwelling inv., exports, imports, other) and a total line, q1–q24 | 6 contributions × 24 → `other_contrib_gdp_*`, `pp`; total line at q21–q24 only, appended to MARTIN `gdp` |
| 5 | p.5 (13) | DINGO GDP, same components without "other", q1–q24 | 5 contributions × 24; total line at q21–q24 appended to DINGO `gdp` |
| 6 | p.6 (14) | GDP by channel: MARTIN (exchange rate, asset prices & savings/investment, other) and DINGO (exchange rate, other), q1–q20 | 5 contribution lines → `other_contrib_gdp_*_channel(s)`, `pp` |
| 7 | p.6 (14) | Underlying inflation by channel, same split | 5 contribution lines → `other_contrib_inflation_*`, `pct_yoy_pp`; plus the DINGO total line as variant `Graph-7-total` (see below) |
| 8, 9 | p.7 (15) | Illustrative Feb-2025 market path vs "hold" path: cash-rate levels, GDP index and trimmed-mean levels, with a DINGO–MARTIN range | **Skipped.** These are calendar-dated scenario levels, not IRFs to the standard shock, and Graph 9 is a shaded range with no per-model line. |

**Model names.** Lines are recorded as `MARTIN`, `DINGO`, `Beckers-2020` and `Murphy`. `Beckers-2020` is the VAR of Beckers (2020),
one of the paper's three RBA models. `Murphy` is the paper's external benchmark: Chris Murphy's (ANU) hybrid model.

## Method: vector extraction, not visual reading

The charts are vector graphics, not images. `pdfimages` finds only one raster, the cover photo. Each page was converted with
`pdftocairo -svg`. Every chart line (a 20- or 24-vertex polyline) and every stacked-bar rectangle was then read at its exact PDF
coordinates. Axes were calibrated on the grey gridlines and zero lines, and the calibration was cross-checked against the tick-label
positions from `pdftotext -bbox`.

- **Axis scales used.** Graph 1: 0.5% = 27.09pt. Graph 2: 0.1ppt = 21.33pt. Graph 3: 50bp = 34.03pt. Graph 4: 0.1% = 25.08pt.
  Graph 5: 0.2% = 30.10pt. Graph 6: 0.2% = 19.14pt. Graph 7: 0.05ppt = 14.77pt. Quarter spacing is the polyline vertex spacing,
  which is uniform to within 0.05pt.
- **Line identification.** Lines were matched to models by stroke colour, confirmed against the coloured in-chart labels:
  MARTIN orange, DINGO blue, Beckers magenta, Murphy purple. The page render also agrees with the text: MARTIN's cash rate
  undershoots zero and Beckers' GDP line is jagged.
- **Bar identification.** Bar segments were matched to components by fill colour, confirmed against the legend swatches. A
  segment's sign comes from which side of the zero line it sits on. The red "Asset prices and savings/investment" swatch was not
  picked up by the swatch filter, so it was assigned by elimination as the only remaining colour, and the render confirms it.
- **Precision.** `precision = 0.001` in each row's unit is deliberately conservative. The geometric error is below 0.0003, but
  the charting software's own rounding is unknown. Values are written to 4 decimals.
- **Internal consistency checks, all passed.**
  - The Graph 4, 5 and 6 total lines reproduce the Graph 1 MARTIN and DINGO lines to less than 0.0001 at q1–q20.
  - The Graph 7 MARTIN total reproduces Graph 2 MARTIN to less than 0.0001.
  - Stacked bars sum to their total line to within 0.0022 (Graph 4), 0.0008 (Graph 5) and 0.0001 (Graphs 6–7). The small Graph 4
    and 5 residuals are probably non-additivity in the source data [inferred].
  - Checks against the prose. MARTIN's exchange-rate channel is 61% of the GDP trough at q3; the text says "up to two-thirds".
    MARTIN's asset-price and savings channel is 20% at the trough; the text says "about one-quarter". The inflation
    exchange-rate share is 63% for MARTIN and 36% for DINGO; the text says "one-third to two-thirds".
  - Peak GDP responses run from −0.24 (Murphy) to −1.03 (Beckers); the text says "¼ to 1 per cent". Inflation troughs run from
    −0.107 (MARTIN) to −0.487 (Beckers); the text says "⅛ to ½ ppt".

## Caveats a reader needs

1. **DINGO exchange-rate share of GDP.** At DINGO's GDP trough (q6) the exchange-rate channel is only 18% of the response. The
   text's "around one-quarter" is a loose fit. The share falls steadily: 34% at q1, 27% at q3, 23% at q4, 18% at q6 and 7% by q20.
2. **Graph 7 DINGO total ≠ Graph 2 DINGO.** The two are equal at q1–q3 and q17–q20. At q4–q16 the Graph 7 total is lower by up to
   0.010ppt (trough −0.169 against −0.159). The paper does not explain this. The Graph 7 line is kept as variant `Graph-7-total` so
   that it plots separately. Use Graph 2 (`baseline`) as the headline DINGO inflation IRF.
3. **Graph 6 MARTIN panel x-scale.** In the MARTIN panel, both the bars and the line sit on a slightly compressed x-scale: the 20th
   bar is about one slot short of the "20" tick, while the DINGO panel is aligned. The 20 bars were assigned to q1–q20 by order.
4. **Zero bars.** Where no bar is drawn in a quarter, the value is recorded as 0 and marked "no bar drawn" in `notes`. This happens
   only at MARTIN q1: dwelling investment and "other" in Graph 4, and asset-prices and "other" channels in Graphs 6–7.
5. **Murphy inflation** is the HFCE implicit price deflator, not CPI. It is coded `inflation_cpi` as the closest consumer-price code
   so it does not sit alone, and the difference is stated in `variable_definition`. The other three models are `inflation_core`
   (trimmed mean), so they plot on a separate panel from Murphy.
6. **Cash-rate unit.** The chart is in bps. Values are converted to pp (÷100) and tagged `pp_ann` because the cash rate is an
   annual rate. If other papers' `policy_rate` rows use `pp`, retag one side before plotting, since `plot_irfs.py` refuses to mix
   units.
7. **Beckers (2020)** GDP and inflation are exactly 0 at q1. Its GDP line is very jagged: +0.60 at q2, then −1.03 at q3. This is
   faithful to the chart; the VAR has no uncertainty bands shown.
8. The paper says the IRFs carry estimation uncertainty that is not shown in the charts.

## Text-stated numbers not turned into rows

- "Peak effect range from ¼ to 1 per cent for GDP, and ⅛ to ½ percentage points for inflation." This is a range across models, not
  one model's IRF; it is used above as a check only.
- In MARTIN, consumption falls by "about 0.15 per cent" through the cash-flow and other channels. No horizon is given and it is not
  one of the charted lines, so it was skipped.
- La Cava, Hughson and Kaplan (2016): household expenditure falls 0.1–0.2% for +100bp held for one year. This is an external
  estimate with no model or horizon attached, so it was skipped.
- Appendix A: DINGO's anticipation discount λ = 0.8. This applies to the Graph 8–9 scenarios only.
