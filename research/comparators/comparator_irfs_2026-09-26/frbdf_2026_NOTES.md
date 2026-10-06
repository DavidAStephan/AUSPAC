# FR-BDF-2026: extraction notes

**Paper:** `references/FR-BDF-update.pdf`, Banque de France WP 1044, *"Re-estimated FR-BDF: New Features and an
Assessment of Monetary Policy Tightening in France"* (Dubois, Ducoudré, Martin, Petronevich et al.), 133 pages.
**Output:** `frbdf_2026.csv`, 17,522 rows. Every row is `method = digitised`: the paper prints no horizon-by-horizon IRF
table (see §5 for the one summary table).
**Page numbers** in `source_ref` are **PDF pages**. The printed page number is the PDF page minus 3 (Fig 4.1.1 is on
PDF p.97, printed p.94). The earlier audit `research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/D_cross_model_irf_comparison.md` §0.1
cites printed pages.

## 1. Method

### 1a. Vector figures: 16 figures, 15,550 rows
The IRF figures of Sections 4, 5, 6.4 and Appendices C–F are MATLAB exports embedded as PDF form XObjects
(`/PTEX.FileName …/Figures/STN_IRFs-eps-converted-to.pdf` and similar). I parsed the content streams directly with
`pypdf` and a small operator interpreter (`cm`, `m/l/c/re`, `S/f`, colour, dash and text operators). For each panel:

* **Panel box:** the white-filled axes rectangle. Legends are white rectangles nested inside a panel.
* **y calibration:** I paired each numeric tick label, which is real text in the stream, with the light-grey gridline
  about 3.4 units above its baseline, then fitted a least-squares line. The worst residual across all panels is
  1e-4 (Fig 6.4.7 NEER). Almost every other panel is below 1e-5.
* **x calibration:** the tick-label string (`0|4|…|40` or `0|10|…|60`) sets the box edges. I checked that the vertical
  gridlines are evenly spaced and land exactly on the box edges. They do in every panel.
* **Lines:** I grouped strokes by (colour, dash) and mapped them to legend labels through the legend's sample strokes.
  In a panel with its own legend (the two long-rate panels, Figs 4.2.1 and C.4), that legend takes precedence.
  Each line has one vertex per quarter. Where MATLAB's exporter dropped a collinear vertex (flat or straight
  stretches, for example the 8-quarter plateau of the oil and NEER paths), I read the value on the straight segment.
  This is exact, and the row's notes say so.
* **Axis limits:** the axes are tight to the data. No vertex anywhere lies outside its box, and each limit equals some
  line's extremum. Values that touch the box are therefore genuine extremes rather than clipping. They are flagged
  in the notes anyway.
* **Precision:** ±0.0001, or ±0.0002 where the calibration residual exceeds 5e-5. That is the reported rounding. The
  underlying coordinate resolution is about 1e-5 in value units.

### 1b. Raster figures: pixel digitisation, 1,972 rows
* **Fig 3.2.2 and Fig 3.2.3 (E-SAT, 173 ppi):**
  * **Calibration:** grid rows paired with the rendered tick labels. The x axis runs from period 1 at the y axis to
    period 100 at the right edge. I checked this against the gridlines at 20/40/60/80/100; an axis starting at 0
    would put the gridlines 2 px off.
  * **2025 line (solid blue):** column centres of the blue pixels.
  * **2019 line (black dashed):** column centres of the dark pixels, excluding the dotted zero row. Where a quarter
    falls in a dash gap of 14 px or less (about 6 quarters), I bridged it with a quadratic through the dash centres
    within 12 px on each side, and the row notes say so.
  * **Precision:** about 1 px (blue), 1.5 px (dashed) or 3 px (bridged), converted to value units. That gives
    ±0.002 to ±0.02 depending on the panel scale.
* **Fig 6.4.1 (275 ppi):** I kept only the MCE line (see §4). Precision ±0.01 for GDP and ±0.005 for inflation.
* **Fig 6.1.1 (275 ppi):** the target-rate input path. The path is piecewise linear with kinks. At a kink I took the
  level of the adjacent flat segment. Precision ±0.01.

### 1c. Validation
* **Cross-figure identity.** Several lines are drawn in more than one figure. My extractions agree to at most
  2e-4:
  * Fig 4.1.1 "FR-BDF 2026" = Fig 5.1.1 "VAR-based" = Fig C.4 "STN"
  * Fig 4.4.1 "FR-BDF 2026" = Fig 5.2.1 "VAR-based" = Fig D.5 "GCS"
  * Figs 5.2.1 and F.7 (VAR-based, MCE)
  * VBE, MCE PF and Hybrid PF across Figs 6.4.2, 6.4.5 and 6.4.7

  These are independent calibrations of different panels, so this is a strong check of the extraction.
* **Text-stated values.** I checked 105 numbers stated in the prose against the extracted lines:
  * **82** match at the stated rounding and horizon.
  * **13** match the value but sit one quarter from the stated horizon. The prose is inconsistent about whether the
    impact quarter counts as quarter 0 or quarter 1. For example, "0.573 % versus 0.479 % in quarter 6" (p.131) is
    figure index 5, while "−0.21 % after eight quarters" (p.98) is index 8.
  * **The other 10** are explained in §4.

  Each matching prose value is copied into the `notes` of the row it validates.

## 2. Conventions in the CSV

* **Horizon:**
  * Sections 4–6 and Appendices C–F: `horizon` is the figure's x index. **0 = the impact quarter**, matching "the
    shock is introduced in 2150Q1" and the prose ("−0.21 % after eight quarters" is index 8). `horizon_q` equals
    `horizon`.
  * E-SAT figures: **period 1 = impact** (MATLAB `1:100`). I kept this as printed and did not shift it. Periods 1 and 100
    sit on the axis lines and are not read, so the E-SAT rows run from 2 to 99.
  * If `combine.py` needs a common origin, shift E-SAT by −1.
* **Units:**
  * `pct_dev_level` for real volumes, prices, NEER/REER, oil and energy prices and foreign demand.
  * `pp` for the unemployment rate, output gaps and the trade-balance, government-consumption and social-transfer
    ratios to GDP.
  * `pct_yoy_pp` for consumption-price, wage and VA-price inflation, which the paper labels y-o-y.
  * `pp_ann` for the short and long rates and for E-SAT's annualised q/q VA inflation.
* **Exchange rates:** positive = appreciation (paper footnote 17, indirect quotation). This is the schema's convention,
  so I made **no conversion**. For the REER I inferred the same convention.
* **Variable mapping choices:**
  * "Real household investment" → `dwelling_investment`. In FR-BDF this is household investment, mostly dwellings.
  * "Consumption price inflation" → `inflation_cpi`.
  * "VA price inflation" → `inflation_gdp_deflator`, the closest code; the paper uses the value-added deflator.
  * "Wage inflation" → `other_wage_inflation`.
  * 5-year rate → `other_long_rate_5y`.
  * Government consumption/GDP → `other_gov_consumption_gdp_ratio`.
  * Social transfers/long-run GDP → `other_social_transfers_gdp_ratio`.
  * Oil price → `other_oil_price`. In Fig 4.3.1 this is the euro-denominated oil price.
  * Energy price index → `other_energy_price_index`.
  * Foreign demand → `other_foreign_demand`.
  * E-SAT euro-area series → `other_output_gap_ea` and `other_inflation_va_ea`.
* **Shock codes:**
  * `monetary`: Figs 4.1.1, 5.1.1 and C.4, plus E-SAT Fig 3.2.2.
  * `term_premium`: Fig 4.2.1.
  * `exchange_rate`: Fig 4.3.1, a 10 % **euro** appreciation held 8 q, then ρ = 0.9. The French NEER rises 5.67 %
    on impact.
  * `gov_spending`: Figs 4.4.1, 5.2.1, D.5 and F.7.
  * `other_public_wage`: Fig 4.5.1.
  * `foreign_demand`: Fig 4.6.1. This is a transitory shock (ρ = 0.9), not a permanent level shift.
  * `oil_price`: Fig 4.7.1.
  * `other_energy_price`: Fig E.6.
  * `other_ea_output_gap`: E-SAT Fig 3.2.3.
  * `other_ecb_tightening_2022_2025`: Section 6. This is a large historical double shock, peaking at about +4 pp on
    the policy rate plus a terminal-rate shock. **It is not a 100 bp shock and should not be plotted on the same axes
    as `monetary`.**
* **Monetary union:** France is in the euro area. `shock_definition` says so for every non-monetary shock.
  * The paper states the ECB does not react to French inflation and long rates do not respond, but it states this
    only for the government-consumption shock (§4.4, and §5.2: "short-term interest rates, long-term interest rates,
    and exchange rates are assumed not to respond").
  * For the public-wage, foreign-demand, oil and energy shocks the same treatment is **[inferred]**, and it is marked
    that way in the text.
  * The term-premium shock holds the short rate unchanged and leaves the NEER unaffected (§4.2).
  * The `STN exo. ER` variant holds the NEER at baseline.
* **Variants use the paper's legend labels:**
  * `FR-BDF 2026` / `FR-BDF 2019`: Section 4 and Appendix E. The 2026 line is the VAR-based baseline.
  * `VAR-based` / `MCE` / `Hybrid`: Section 5 and Appendix F.
  * `STN` / `STN exo. ER`: Appendix C.
  * `GCS` / `GCS exo. rule`: Appendix D.
  * `VBE` / `MCE PF` / `Hybrid PF` / `Hybrid SE`: Section 6.
  * `MCE (Fig 6.4.1)`: see §4.
  * `E-SAT 2025` / `E-SAT 2019`: Figs 3.2.2 and 3.2.3.
  * `shock path (all regimes)`: Fig 6.1.1.

  The same line under different labels (for example `FR-BDF 2026` = `VAR-based` = `STN`) is kept under each label,
  because the paper labels it differently in each figure. The same label repeated in a later figure is **not**
  duplicated (see §3).

## 3. Figures: extracted and skipped

| Figure (PDF p.) | content | status |
|---|---|---|
| Fig 1 (p.2) | Non-technical summary: GDP and VA inflation under the 2022–25 tightening, three expectation types | **Skipped as a duplicate.** I extracted it from its EMF vector data and it reproduces Section 6 exactly: "Forward-looking" = `MCE PF`, "Backward-looking" = `VBE`, "Hybrid" = `Hybrid SE`, within 0.003 except where the dash pattern starts. Its VA-inflation panel is labelled "annualized", but the numbers are identical to the y-o-y series of Figs 6.4.2 and 6.4.7, so one of the two labels is wrong. |
| Fig 3.2.2 (p.29) | E-SAT IRFs to an orthogonalised 25 bp (+1 pp annualised) rate shock: FR/EA output gap, FR/EA VA inflation, EA rate; 2025 vs 2019 | **Extracted** (raster). **The 80 % CI band is not extracted.** I recovered 815 of the 990 possible 2019 dashed-line reads across Figs 3.2.2 and 3.2.3. The rest are skipped: hidden under the blue line, in a dash gap wider than 14 px, or at the axis edges. 234 of the recovered reads are quadratic dash-gap bridges. Periods 1 and 100 sit on the axis lines, so the E-SAT rows run from period 2 to 99. |
| Fig 3.2.3 (p.30) | E-SAT IRFs to an orthogonalised 1 pp EA output-gap shock | **Extracted** (raster), with the same caveats. |
| Figs 3.1.x, 3.3.1–3.8.6, B.1–B.3 | Estimation residuals and historical dynamic contributions | Not IRFs; skipped. |
| Fig 4.1.1 (p.97) | 100 bp short-rate shock, 12 panels, 2026 vs 2019 | **Extracted** (vector) |
| Fig 4.2.1 (p.99) | Term-premium shock, 12 panels (long-rate panel: 10y, 5y, 10y 2019) | **Extracted** (vector) |
| Fig 4.3.1 (p.100) | Exchange-rate shock, 12 panels, 2026 only | **Extracted** (vector) |
| Fig 4.4.1 (p.102) | Government consumption shock, 12 panels, 2026 vs 2019 | **Extracted** (vector) |
| Fig 4.5.1 (p.103) | Public wage shock, 12 panels, 2026 only | **Extracted** (vector) |
| Fig 4.6.1 (p.104) | Foreign demand shock, 12 panels, 2026 vs 2019 | **Extracted** (vector) |
| Fig 4.7.1 (p.105) | Oil price shock, 12 panels, 2026 vs 2019 | **Extracted** (vector) |
| Fig 5.1.1 (p.107) | 100 bp short-rate shock, VAR-based / MCE / Hybrid, 12 panels | **Extracted** (vector) |
| Fig 5.2.1 (p.108) | Government consumption shock, VAR-based / MCE, 12 panels | **Extracted** (vector) |
| Fig 6.1.1 (p.110) | The two input paths of the Section 6 shock: short rate and its target | **Target path extracted** (raster) as `other_policy_rate_target`. The short-rate path duplicates the vector short-rate panel of Fig 6.4.2 and is skipped. Target quarters 0–1 are unreadable (the line overlaps the axis and the blue line) and are skipped. |
| Fig 6.4.1 (p.114) | GDP and VA inflation, VBE vs MCE | **MCE line extracted** (raster) as `MCE (Fig 6.4.1)`; the VBE line duplicates Fig 6.4.2 (max diff 0.04) and is skipped. Quarter 0 sits on the axis and is not read. |
| Fig 6.4.2 (p.115) | Tightening, VBE vs MCE PF, 15 panels, 0–60 q | **Extracted** (vector) |
| Figs 6.4.3 / 6.4.4 (p.116) | Stacked-bar decomposition of GDP and VA inflation into short-rate and terminal-rate contributions (VBE; MCE) | **Skipped.** The totals duplicate Figs 6.4.1 and 6.4.2. The per-component bars are raster stacked bars and I did not digitise them. The GDP totals are also plotted on 0–44 and 0–41 axes rather than the 60-quarter axis. |
| Fig 6.4.5 (p.118) | Tightening, VBE / MCE PF / Hybrid PF | **Extracted** (vector), Hybrid PF only. VBE and MCE PF are identical to Fig 6.4.2 (≤1e-5) and are not repeated. |
| Fig 6.4.6 (p.119) | Staggered information sets: expected short-rate paths per vintage | Not an IRF; skipped. |
| Fig 6.4.7 (p.120) | Tightening, VBE / Hybrid PF / Hybrid SE | **Extracted** (vector), Hybrid SE only. The other two lines are identical to Figs 6.4.2 and 6.4.5 (≤2e-4). |
| Table 6.4.1 (p.122) | Troughs and 16-quarter means | Not a horizon series; transcribed in §5 below. |
| Fig C.4 (p.130) | Short-rate shock, STN vs STN with exogenous exchange rate | **Extracted** (vector). The `STN exo. ER` NEER panel has **no line drawn**; the NEER is fixed by construction. I wrote no zero rows. |
| Fig D.5 (p.131) | Government consumption shock with the debt rule suspended for two years | **Extracted** (vector) |
| Fig E.6 (p.132) | Energy-price-index shock, 2026 vs 2019 | **Extracted** (vector) |
| Fig F.7 (p.133) | Government consumption shock, VAR-based / MCE / Hybrid | **Extracted** (vector), Hybrid only. VAR-based and MCE are identical to Fig 5.2.1 (≤2e-5). |

## 4. Discrepancies found (all `[stated]` from the extraction)

1. **Table 6.4.1 troughs do not match the Section 6 vector figures for MCE PF and Hybrid SE.**

   | line | extracted trough | Table 6.4.1 |
   |---|---|---|
   | Fig 6.4.2 MCE PF, GDP | −3.82 @7 | −3.5 |
   | Fig 6.4.2 MCE PF, VA inflation | −1.93 @7 | −1.7 |
   | Fig 6.4.7 Hybrid SE, GDP | −3.55 @12 | −3.3 |
   | VBE, GDP | −1.91 @14 | −1.9 |
   | VBE, VA inflation | −0.62 @14 | −0.6 |
   | Hybrid PF, GDP | −3.40 @12 | −3.3 |
   | Hybrid PF, VA inflation | −1.16 @10 | −1.2 |
   | Hybrid SE, VA inflation | −1.20 @12 | −1.2 |

   The table's **16-quarter means** are reproduced by the vector lines averaged over quarters 0–15: GDP −0.93 /
   −2.80 / −2.47 / −2.16 and VA inflation −0.27 / −1.27 / −0.78 / −0.68, against the table's −0.9 / −2.8 / −2.5 / −2.1
   and −0.3 / −1.3 / −0.8 / −0.7.

   The raster **Fig 6.4.1 MCE** line (trough −3.61 @7 for GDP, −1.76 @7 for inflation) sits closer to the table's
   troughs, and it is a **different line from Fig 6.4.2's MCE PF**. They differ by up to 0.24 pp on GDP, and Fig
   6.4.1's MCE GDP stays near −0.28 from q30 to q60, where Fig 6.4.2's is about −0.14 to −0.08. I kept both as
   separate variants. The paper does not say which vintage the table uses.
2. **The FR-BDF 2019 lines in Section 4 are re-plotted approximations.** Their vertices run in constant-increment
   straight segments, which looks like re-digitisation by the authors. On Fig 4.1.1 the 2019 GDP trough reads
   −0.1445 @10, against footnote 19's "−0.15 … after 12 quarters" and wp736's own −0.147 @11 (per the D-audit's
   vector read). **Use `references/wp736.pdf` for FR-BDF-2019 values.** These rows are kept only as the paper's
   comparison line.
3. **Fig 4.3.1 wage inflation:** the prose (p.101) says "peaking at −0.15 pp after ten quarters". The figure's trough
   is −0.153 at q16; q10 is −0.137.
4. **Section 5.2 prose is approximate.** VAR-based consumption "+0.03 % after 8 quarters" reads +0.024 at q10;
   Appendix D gives 0.024. MCE business investment "−0.24 %" reads −0.260 and household investment "−0.62 %" reads
   −0.637.
5. **Label oddities:**
   * The Section 6 short-rate panel is labelled "(y-o-y, pp deviation)" but is the annualised rate deviation (peak
     4.04 pp at q8, as in Fig 6.1.1). I coded it `pp_ann`.
   * Fig 1's VA inflation is labelled "annualized" but equals the y-o-y series.

## 5. Table 6.4.1 (p.122), transcribed verbatim (not in the CSV: no horizon)

| | trough: GDP level | trough: GDP growth | trough: VA inflation | mean 16q: GDP level | mean 16q: GDP growth | mean 16q: VA inflation |
|---|---|---|---|---|---|---|
| VBE | −1.9 | −1.0 | −0.6 | −0.9 | −0.5 | −0.3 |
| MCE | −3.5 | −3.0 | −1.7 | −2.8 | −0.6 | −1.3 |
| Hybrid PF | −3.3 | −2.0 | −1.2 | −2.5 | −0.8 | −0.8 |
| Hybrid SE | −3.3 | −1.9 | −1.2 | −2.1 | −0.9 | −0.7 |

GDP level is in % deviation from baseline. Growth and VA inflation are pp deviations of year-on-year rates. The GDP
y-o-y growth series is not plotted in any figure.

## 6. Reproduction

The scripts are in the session scratchpad and are not committed:

* `fx_extract.py` + `vecparse.py`: vector figures.
* `fx_esat.py` / `fx_641.py` / `fx_611.py` + `fx_raster.py`: raster figures.
* `fx_fig1.py`: Fig 1 duplicate check.
* `fx_claims.py` / `fx_check.py`: text validation.
* `fx_build.py`: writes the CSV.

## Appendix: axis scales used for the vector figures

Each entry gives y-limits [min, max] in the panel's unit, followed by the tick labels used for calibration.

- **Fig 4.1.1 p.97** (x: 0..40 q, calibration residual max 4.7e-06): Real GDP [-0.2112, 0.09038] ticks -0.2,-0.1,0; Real private consumption [-0.1709, 0.02352] ticks -0.15,-0.1,-0.05,0; Real business investment [-0.7123, 0.001574] ticks -0.6,-0.4,-0.2,0; Real household investment [-0.8131, 0.1176] ticks -0.8,-0.6,-0.4,-0.2,0; Real exports [-0.2728, 0.3374] ticks -0.2,0,0.2; Real imports [-0.2711, 0.1] ticks -0.2,-0.1,0; Unemployment rate [-0.05283, 0.1291] ticks -0.05,0,0.05,0.1; Consumption price inflation [-0.08109, 0.01674] ticks -0.08,-0.06,-0.04,-0.02,0; Wage inflation [-0.127, 0.03231] ticks -0.1,-0.05,0; Short-term nominal rate [-2.776e-17, 1] ticks 0,0.5,1; Long-term nominal rate [-3.963e-07, 0.159] ticks 0,0.05,0.1,0.15; Nominal effective exchange rate [-8.998e-07, 0.7221] ticks 0,0.2,0.4,0.6
- **Fig 4.2.1 p.99** (x: 0..40 q, calibration residual max 8.7e-06): Real GDP [-0.1859, 0.09485] ticks -0.15,-0.1,-0.05,0,0.05; Real private consumption [-0.2176, 0.2639] ticks -0.2,0,0.2; Real business investment [-0.8618, 0.02581] ticks -0.8,-0.6,-0.4,-0.2,0; Real household investment [-2.049, 0.0331] ticks -2,-1,0; Real exports [-0.01979, 0.08795] ticks 0,0.02,0.04,0.06,0.08; Real imports [-0.1781, 0.144] ticks -0.1,0,0.1; Trade balance/GDP [-0.03608, 0.06383] ticks -0.02,0,0.02,0.04,0.06; Unemployment rate [-0.02638, 0.06058] ticks -0.02,0,0.02,0.04,0.06; Consumption price inflation [-0.04421, 0.02599] ticks -0.04,-0.02,0,0.02; Wage inflation [-0.02766, 0.01892] ticks -0.02,-0.01,0,0.01; Long-term nominal rate [-2.776e-17, 1] ticks 0,0.5,1; Real effective exchange rate [-0.1172, 0.03355] ticks -0.1,-0.05,0
- **Fig 4.3.1 p.100** (x: 0..40 q, calibration residual max 5.4e-06): Real GDP [-0.977, 0.09933] ticks -0.8,-0.6,-0.4,-0.2,0; Real private consumption [-0.6798, 0.07703] ticks -0.6,-0.4,-0.2,0; Real business investment [-0.717, 0.01632] ticks -0.6,-0.4,-0.2,0; Real household investment [-0.6539, 0.04641] ticks -0.6,-0.4,-0.2,0; Real exports [-3.081, 0.612] ticks -3,-2,-1,0; Real imports [-1.445, 0.02336] ticks -1,-0.5,0; Trade balance/GDP [-0.7915, 0.2657] ticks -0.6,-0.4,-0.2,0,0.2; Unemployment rate [-0.002548, 0.3526] ticks 0,0.1,0.2,0.3; Consumption price inflation [-0.3859, 0.0701] ticks -0.3,-0.2,-0.1,0; Wage inflation [-0.1529, -3.81e-07] ticks -0.15,-0.1,-0.05,0; Oil price [-9.091, -1.776e-15] ticks -8,-6,-4,-2,0; Nominal effective exchange rate [4.441e-16, 5.668] ticks 0,2,4
- **Fig 4.4.1 p.102** (x: 0..40 q, calibration residual max 6.1e-06): Real GDP [-0.1938, 1.151] ticks 0,0.5,1; Real private consumption [-0.2309, 0.3415] ticks -0.2,0,0.2; Real business investment [-0.1629, 1.322] ticks 0,0.5,1; Real household investment [-0.6041, 0.7979] ticks -0.5,0,0.5; Real exports [-0.8268, -8.112e-11] ticks -0.8,-0.6,-0.4,-0.2; Real imports [-0.3295, 1.118] ticks 0,0.5,1; Trade balance/GDP [-0.2959, 0.1397] ticks -0.2,-0.1,0,0.1; Unemployment rate [-0.4392, 0.1546] ticks -0.4,-0.2,0; Consumption price inflation [-0.07835, 0.4394] ticks 0,0.2,0.4; Wage inflation [-0.1299, 0.3922] ticks -0.1,0,0.1,0.2,0.3; Government consumption/GDP [4.19e-11, 0.9485] ticks 0,0.2,0.4,0.6,0.8; Social transfers/long-run GDP [-0.2683, 5.572e-07] ticks -0.2,-0.1,0
- **Fig 4.5.1 p.103** (x: 0..40 q, calibration residual max 2.5e-06): Real GDP [4.103e-07, 0.1646] ticks 0,0.05,0.1,0.15; Real private consumption [-8.438e-07, 0.4063] ticks 0,0.2,0.4; Real business investment [1.11e-16, 0.1361] ticks 0,0.05,0.1; Real household investment [-4.192e-07, 0.3333] ticks 0,0.1,0.2,0.3; Real exports [-0.09665, -2.431e-07] ticks -0.08,-0.06,-0.04,-0.02,0; Real imports [0, 0.1496] ticks 0,0.05,0.1; Trade balance/GDP [-0.07583, -9.45e-08] ticks -0.06,-0.04,-0.02,0; Unemployment rate [-0.05123, 0] ticks -0.04,-0.02,0; Consumption price inflation [-0.0008671, 0.03999] ticks 0,0.01,0.02,0.03; Wage inflation [-1.301e-18, 0.02442] ticks 0,0.01,0.02; Government consumption/GDP [8.284e-07, 0.6648] ticks 0,0.2,0.4,0.6; Social transfers/long-run GDP [-0.2648, 5.499e-07] ticks -0.2,-0.1,0
- **Fig 4.6.1 p.104** (x: 0..40 q, calibration residual max 8.3e-06): Real GDP [-0.02298, 0.2623] ticks 0,0.1,0.2; Real private consumption [-2.736e-07, 0.1317] ticks 0,0.05,0.1; Real business investment [-0.00456, 0.2533] ticks 0,0.1,0.2; Real household investment [-0.07861, 0.153] ticks -0.05,0,0.05,0.1,0.15; Real exports [-0.1297, 0.9693] ticks 0,0.2,0.4,0.6,0.8; Real imports [-0.03656, 0.5571] ticks 0,0.2,0.4; Trade balance/GDP [-0.03937, 0.2337] ticks 0,0.1,0.2; Unemployment rate [-0.07501, 0.01309] ticks -0.06,-0.04,-0.02,0; Consumption price inflation [-0.008297, 0.06587] ticks 0,0.02,0.04,0.06; Wage inflation [-0.01545, 0.0675] ticks 0,0.02,0.04,0.06; Foreign demand [-2.776e-17, 1] ticks 0,0.5,1; Real effective exchange rate [1.041e-17, 0.2101] ticks 0,0.1,0.2
- **Fig 4.7.1 p.105** (x: 0..40 q, calibration residual max 3.5e-06): Real GDP [-0.1972, 0.004168] ticks -0.15,-0.1,-0.05,0; Real private consumption [-0.2319, 4.817e-07] ticks -0.2,-0.1,0; Real business investment [-0.3472, 0] ticks -0.3,-0.2,-0.1,0; Real household investment [-0.2158, -4.525e-07] ticks -0.2,-0.1,0; Real exports [-0.2667, 0.25] ticks -0.2,0,0.2; Real imports [-0.1236, 2.59e-07] ticks -0.1,-0.05,0; Trade balance/GDP [-0.1542, 0.06944] ticks -0.15,-0.1,-0.05,0,0.05; Unemployment rate [-0.01867, 0.1049] ticks 0,0.05,0.1; Consumption price inflation [-0.1528, 0.25] ticks -0.1,0,0.1,0.2; Wage inflation [-0.125, 0.07778] ticks -0.1,-0.05,0,0.05; Oil price [2.22e-16, 10.07] ticks 0,5,10; Real effective exchange rate [-0.3222, -8.031e-07] ticks -0.3,-0.2,-0.1,0
- **Fig 5.1.1 p.107** (x: 0..40 q, calibration residual max 5.3e-06): Real GDP [-0.3405, 0.05225] ticks -0.3,-0.2,-0.1,0; Real private consumption [-0.2445, 0.06725] ticks -0.2,-0.1,0; Real business investment [-1.01, 0.07605] ticks -1,-0.5,0; Real household investment [-1.16, 0.11] ticks -1,-0.5,0; Real exports [-0.56, 0.2424] ticks -0.4,-0.2,0,0.2; Real imports [-0.4103, 0.05682] ticks -0.4,-0.2,0; Unemployment rate [-0.06653, 0.2156] ticks 0,0.1,0.2; Consumption price inflation [-0.115, 0.04285] ticks -0.1,-0.05,0; Wage inflation [-0.09499, 0.03772] ticks -0.08,-0.06,-0.04,-0.02,0,0.02; Short-term nominal rate [-8.327e-17, 1] ticks 0,0.5,1; Long-term nominal rate [1.388e-17, 0.2509] ticks 0,0.1,0.2; Nominal effective exchange rate [5.551e-17, 1.477] ticks 0,0.5,1
- **Fig 5.2.1 p.108** (x: 0..40 q, calibration residual max 1.3e-05): Real GDP [-0.08714, 0.8548] ticks 0,0.2,0.4,0.6,0.8; Real private consumption [-0.2188, 0.02395] ticks -0.2,-0.1,0; Real business investment [-0.2603, 0.6321] ticks -0.2,0,0.2,0.4,0.6; Real household investment [-0.6373, 0.4569] ticks -0.6,-0.4,-0.2,0,0.2,0.4; Real exports [-0.2811, -5.87e-07] ticks -0.2,-0.1,0; Real imports [-0.149, 0.4072] ticks 0,0.2,0.4; Trade balance/GDP [-0.1576, 0.1629] ticks -0.1,0,0.1; Unemployment rate [-0.2662, 0.06281] ticks -0.2,-0.1,0; Consumption price inflation [-0.04886, 0.1904] ticks 0,0.05,0.1,0.15; Wage inflation [-0.03494, 0.09901] ticks -0.02,0,0.02,0.04,0.06,0.08; Government consumption/GDP [1.249e-16, 0.7784] ticks 0,0.2,0.4,0.6; Social transfers/long-run GDP [-0.2798, -5.799e-07] ticks -0.2,-0.1,0
- **Fig 6.4.2 p.115** (x: 0..60 q, calibration residual max 7.1e-05): Real GDP [-3.823, 0.06638] ticks -3,-2,-1,0; Real private consumption [-2.395, 0.4399] ticks -2,-1,0; Real business investment [-9.501, 0.04264] ticks -8,-6,-4,-2,0; Real household investment [-6.065, 1.554] ticks -6,-4,-2,0; Real exports [-7.571, 1.088e-05] ticks -6,-4,-2,0; Real imports [-4.906, 0.06145] ticks -4,-2,0; Trade balance/GDP [-1.725, 0.7139] ticks -1.5,-1,-0.5,0,0.5; Unemployment rate [-0.1425, 3.555] ticks 0,1,2,3; Consumption price inflation [-1.596, 0.2323] ticks -1.5,-1,-0.5,0; VA price inflation [-1.932, 0.4125] ticks -1.5,-1,-0.5,0; Wage inflation [-1.572, 0.1764] ticks -1.5,-1,-0.5,0; Short-term nominal rate [9.674e-06, 4.04] ticks 0,2,4; Long-term nominal rate [4.347e-06, 1.513] ticks 0,0.5,1,1.5; Nominal effective exchange rate [2.359e-05, 16.42] ticks 0,5,10,15; Real effective exchange rate [3.153e-05, 13.17] ticks 0,5,10
- **Fig 6.4.5 p.118** (x: 0..60 q, calibration residual max 7.1e-05): Real GDP [-3.823, 0.06638] ticks -3,-2,-1,0; Real private consumption [-2.395, 0.4399] ticks -2,-1,0; Real business investment [-9.501, 0.04264] ticks -8,-6,-4,-2,0; Real household investment [-6.345, 1.553] ticks -6,-4,-2,0; Real exports [-8.168, 0] ticks -8,-6,-4,-2,0; Real imports [-4.906, 0.06145] ticks -4,-2,0; Trade balance/GDP [-1.824, 0.7139] ticks -1.5,-1,-0.5,0,0.5; Unemployment rate [-0.1425, 3.555] ticks 0,1,2,3; Consumption price inflation [-1.596, 0.2323] ticks -1.5,-1,-0.5,0; VA price inflation [-1.932, 0.4125] ticks -1.5,-1,-0.5,0; Wage inflation [-1.572, 0.1764] ticks -1.5,-1,-0.5,0; Short-term nominal rate [9.674e-06, 4.04] ticks 0,2,4; Long-term nominal rate [2.288e-06, 1.592] ticks 0,0.5,1,1.5; Nominal effective exchange rate [2.359e-05, 16.42] ticks 0,5,10,15; Real effective exchange rate [3.188e-05, 13.31] ticks 0,5,10
- **Fig 6.4.7 p.120** (x: 0..60 q, calibration residual max 1.0e-04): Real GDP [-3.547, 0.06641] ticks -3,-2,-1,0; Real private consumption [-2.328, 0.2812] ticks -2,-1,0; Real business investment [-7.274, 0.04268] ticks -6,-4,-2,0; Real household investment [-6.38, 0.4471] ticks -6,-4,-2,0; Real exports [-8.466, 2.433e-05] ticks -8,-6,-4,-2,0; Real imports [-4.873, 0.06142] ticks -4,-2,0; Trade balance/GDP [-1.923, 0.5611] ticks -1.5,-1,-0.5,0,0.5; Unemployment rate [-0.006507, 1.45] ticks 0,0.5,1; Consumption price inflation [-1.06, 0.03598] ticks -1,-0.5,0; VA price inflation [-1.2, 0.08522] ticks -1,-0.5,0; Wage inflation [-0.7146, 2.053e-06] ticks -0.6,-0.4,-0.2,0; Short-term nominal rate [9.674e-06, 4.04] ticks 0,2,4; Long-term nominal rate [-2.601e-06, 1.811] ticks 0,0.5,1,1.5; Nominal effective exchange rate [7.683e-05, 17.82] ticks 0,5,10,15; Real effective exchange rate [-3.392e-05, 14.17] ticks 0,5,10
- **Fig C.4 p.130** (x: 0..40 q, calibration residual max 3.6e-06): Real GDP [-0.2112, 0.03798] ticks -0.2,-0.1,0; Real private consumption [-0.1709, 0.0252] ticks -0.15,-0.1,-0.05,0; Real business investment [-0.7123, 0.001579] ticks -0.6,-0.4,-0.2,0; Real household investment [-0.8132, -5.095e-06] ticks -0.8,-0.6,-0.4,-0.2; Real exports [-0.2728, 0.178] ticks -0.2,-0.1,0,0.1; Real imports [-0.2471, 0.05433] ticks -0.2,-0.1,0; Unemployment rate [-0.01912, 0.1291] ticks 0,0.05,0.1; Consumption price inflation [-0.05384, 0.008832] ticks -0.04,-0.02,0; Wage inflation [-0.07543, 0.003688] ticks -0.06,-0.04,-0.02,0; Short-term nominal rate [-8.327e-17, 1] ticks 0,0.5,1; Long-term nominal rate [-3.469e-18, 0.193] ticks 0,0.05,0.1,0.15; Nominal effective exchange rate [8.982e-07, 0.7221] ticks 0,0.2,0.4,0.6
- **Fig D.5 p.131** (x: 0..40 q, calibration residual max 3.6e-06): Real GDP [-0.08714, 0.8872] ticks 0,0.2,0.4,0.6,0.8; Real private consumption [-0.1464, 0.2215] ticks -0.1,0,0.1,0.2; Real business investment [-0.02893, 0.639] ticks 0,0.2,0.4,0.6; Real household investment [-0.2208, 0.4975] ticks -0.2,0,0.2,0.4; Real exports [-0.3332, 8.351e-07] ticks -0.3,-0.2,-0.1,0; Real imports [-0.1511, 0.4371] ticks 0,0.2,0.4; Trade balance/GDP [-0.1692, 0] ticks -0.15,-0.1,-0.05,0; Unemployment rate [-0.2165, 0.01977] ticks -0.2,-0.1,0; Consumption price inflation [-0.03748, 0.2102] ticks 0,0.1,0.2; Wage inflation [-0.005526, 0.101] ticks 0,0.05,0.1; Government consumption/GDP [-9.676e-07, 0.778] ticks 0,0.2,0.4,0.6; Social transfers/long-run GDP [-0.2683, 0.0006848] ticks -0.2,-0.1,0
- **Fig E.6 p.132** (x: 0..40 q, calibration residual max 3.5e-06): Real GDP [-0.234, 0.004167] ticks -0.2,-0.1,0; Real private consumption [-0.2627, 5.457e-07] ticks -0.2,-0.1,0; Real business investment [-0.3472, 0] ticks -0.3,-0.2,-0.1,0; Real household investment [-0.2812, -2.22e-16] ticks -0.2,-0.1,0; Real exports [-0.2781, 0.25] ticks -0.2,0,0.2; Real imports [-0.1236, 2.59e-07] ticks -0.1,-0.05,0; Trade balance/GDP [-0.1944, 0.06944] ticks -0.15,-0.1,-0.05,0,0.05; Unemployment rate [-0.01867, 0.1049] ticks 0,0.05,0.1; Consumption price inflation [-0.1528, 0.25] ticks -0.1,0,0.1,0.2; Wage inflation [-0.125, 0.07778] ticks -0.1,-0.05,0,0.05; Energy price index [2.22e-16, 10.07] ticks 0,5,10; Real effective exchange rate [-0.3222, -8.031e-07] ticks -0.3,-0.2,-0.1,0
- **Fig F.7 p.133** (x: 0..40 q, calibration residual max 1.3e-05): Real GDP [-0.08756, 0.8548] ticks 0,0.2,0.4,0.6,0.8; Real private consumption [-0.2188, 0.02395] ticks -0.2,-0.1,0; Real business investment [-0.2603, 0.6321] ticks -0.2,0,0.2,0.4,0.6; Real household investment [-0.6373, 0.4569] ticks -0.6,-0.4,-0.2,0,0.2,0.4; Real exports [-0.2811, -5.87e-07] ticks -0.2,-0.1,0; Real imports [-0.1492, 0.4072] ticks 0,0.2,0.4; Trade balance/GDP [-0.1576, -1.975e-07] ticks -0.15,-0.1,-0.05,0; Unemployment rate [-0.2662, 0.06281] ticks -0.2,-0.1,0; Consumption price inflation [-0.04886, 0.1904] ticks 0,0.05,0.1,0.15; Wage inflation [-0.03494, 0.09901] ticks -0.02,0,0.02,0.04,0.06,0.08; Government consumption/GDP [1.249e-16, 0.7784] ticks 0,0.2,0.4,0.6; Social transfers/long-run GDP [-0.2798, -5.799e-07] ticks -0.2,-0.1,0

Raster figures (pixel rows → values; x pixel columns → horizon):
- **Fig 3.2.2 p.29** (E-SAT, x: period 1..100 at px 146..384 / 462..700 / 778..1016): Output gap and French VA inflation rows 82/143/205/266/327 = 0.2/0/−0.2/−0.4/−0.6; Interest rate rows 99/175/251/327 = 1/0.5/0/−0.5; Output gap EA rows 424/485/547/609/670 = 0.5/0/−0.5/−1/−1.5; EA VA inflation rows 424/485/547/609/670 = 0.1/0/−0.1/−0.2/−0.3.
- **Fig 3.2.3 p.30** (E-SAT): Output gap rows 82..327 = 0.4..−0.2 (0.1 steps); French VA inflation rows 82/143/205/266/327 = 0.3/0.2/0.1/0/−0.1; Interest rate rows 82/131/180/229/278/327 = 0.4..−0.1; Output gap EA rows 440/517/594/670 = 1/0.5/0/−0.5; EA VA inflation rows 424/485/547/609/670 = 0.3/0.2/0.1/0/−0.1.
- **Fig 6.1.1 p.110**: x px 163..1130 = q0..60; rows 62..666 = 4.0..0.0 (0.5 steps).
- **Fig 6.4.1 p.114**: x px 163..580 (GDP) and 713..1130 (VA) = q0..60; GDP rows 66/149/232/315/398/481/563/646 = 0/−0.5/…/−3.5; VA rows 166/307/448/589 = 0/−0.5/−1/−1.5.
