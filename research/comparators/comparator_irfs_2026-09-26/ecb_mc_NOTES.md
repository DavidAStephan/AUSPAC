# ECB-MC (Angelini, Bokan, Ciccarelli, Lalik, Zimic, ECB WP 3119, 2025) — `references/ecb-mc.pdf`

Output: `ecb_mc.csv`, 4,616 rows, all `method=digitised`, all `unit=pct_dev_level`.

## What the paper publishes

The paper has **no standard IRFs**. Its only simulation-properties material is Appendix D, "Basic Model
Elasticities" (BMEs): five figures, one per shock, on PDF pp.64–68 (printed pp.63–67), described in §3.5
(PDF pp.29–32). Every figure has the same 4×3 grid of 12 panels, and each panel has one line per country:
**DE, FR, IT, ES, NL**.

- **The paper has no euro-area aggregate line.** The five countries (NL included) are the only variants
  published, so `variant` ∈ {DE, FR, IT, ES, NL}. Because there are only 5 figures, no prioritisation was
  needed: every shock × country × panel was extracted.
- **BMEs are not IRFs.** §3.5 (p.28) describes "partialization": the monetary-policy rule, the exchange rate
  and the fiscal rule are all held constant, and each shock is a *sequence* sustained for four years. Footnote
  12 says standard IRFs "will be included in a forthcoming companion paper … Only in that extended setting
  IRFs can be meaningfully interpreted". Treat these lines as a bracket, not as like-for-like IRFs. This is
  written into every row's `shock_definition`.
- There are no printed tables of responses. Tables 1–5 (pp.60–63) hold estimated coefficients only.

| figure | PDF page | shock code | paper's definition |
|---|---|---|---|
| Fig 9 | p.64 | `monetary` | short-term nominal rate +100 bp for four years; Taylor rule deactivated |
| Fig 10 | p.65 | `term_premium` | 10-year term premium +100 bp for four years |
| Fig 11 | p.66 | `exchange_rate` | 10% appreciation of the euro NEER (text §3.5.3: four years); policy unresponsive |
| Fig 12 | p.67 | `foreign_demand` | world demand for euro-area goods and services +1% for four years |
| Fig 13 | p.68 | `gov_spending` | government consumption +1% of GDP. The figure note says "permanent" but the text §3.5.5 says "four-year", so both are recorded |

### Panels to variable codes

The figure note says every line is a "% deviation from the steady state", so every panel is a **level** and
the unit is `pct_dev_level`.

| panel label | variable code |
|---|---|
| Real Output | `gdp` |
| Real Consumption | `consumption` |
| Real Investment | `total_investment` (total, not split by type) |
| GDP Defl. | `other_gdp_deflator_level` |
| Cons. Defl. | `other_consumption_deflator_level` |
| Nom. Wages | `nominal_wage` |
| Total Employment | `employment` |
| Real Exports | `exports` |
| Real Imports | `imports` |
| Export Defl. | `other_export_deflator_level` |
| Import Defl. | `other_import_deflator_level` |
| HICP | `price_level` |

The deflator panels are price **levels**, not inflation rates, which is why they carry `other_*_level` codes
rather than `inflation_gdp_deflator`. HICP is also recorded as a **level**, following the figure note. The text
(p.29) calls the −0.3 at year 4 a "reduction in HICP inflation", which is loose wording.

No panel shows the policy rate, the long rate, the exchange rate, unemployment or the output gap. By
construction these are held fixed, or they are not published.

## Horizon

The x-axis runs from 1 to 16 quarters. The axis limits sit exactly at 1 and 16: the gridlines at 5, 10 and
15 fall 4, 9 and 14 quarter-steps from the left frame. So `horizon` = `horizon_q` = 1…16, where 1 is the
first quarter of the shock. Lines are digitised at **every quarter, 1–16**.

## Method (digitisation)

- Each figure page is a single embedded raster image, 768×1056 px at 128 ppi. I extracted it losslessly
  with `pdfimages -png`; the PDF holds no vector data.
- **Axis calibration** is automatic, per panel:
  - Frame lines are dark gray (38). Gridlines are light gray (223).
  - x: 10.8–10.9 px per quarter, taken from the 5/10/15 gridlines.
  - y: a linear fit of the tick values I read from the labels against the detected gridline rows. The frame
    edge was included when it lies exactly one tick-spacing from the outermost gridline. The fit residual is
    below 0.3 px everywhere.
  - Two panels have an unlabelled tick at the frame and were set by hand:
    - Fig 9 Real Imports: interior gridlines −0.5/−1/−1.5 only.
    - Fig 12 Export Defl.: the bottom frame is 0.
- **Lines** were classified by colour. The core RGB of each line, sampled from the legend:
  - DE (0,50,153)
  - FR (255,180,0)
  - IT (255,75,0)
  - ES (101,184,0)
  - NL (0,177,234)

  A pixel belongs to the nearest colour when it is within 45 RGB units of it. The value at each quarter is
  the pixel-row centroid of that colour, from a linear fit over the 3 pixel columns around the quarter's
  x-position. Quarters 1 and 16 lie on the frame, so they are linearly extrapolated from the 3 nearest
  interior columns. Values are clamped to the panel's y-limits.
- **Occlusion.** Lines are drawn DE→NL, so NL is on top. When a line is fully hidden at a quarter, its row is
  interpolated between the nearest visible parts of the same line (up to 45 px either side). The row is then
  constrained to lie inside the contiguous band of pixels of the occluding line (or frame) at that column,
  and the point is kept only if such a band exists. There are 387 such points. Each is flagged in `notes`
  ("line hidden under X here; interpolated …") and carries a wider `precision`.
- **Checking.** I overlaid every digitised point on 3×-upscaled images and checked them by eye for all five
  figures. The points sit on their lines, including the kinks at integer quarters in Fig 12 and 13 Real
  Output.
- The scripts are in the session scratchpad (`digitise.py`, `build_csv.py`) and are not committed to the
  repo.

### Axis scales

Value per pixel (`vpp`, % per px) sets the precision. By figure:

| figure | vpp range (% per px) | panels |
|---|---|---|
| Fig 9 | 0.0012–0.032 | RI 0.032, M 0.009, most others ≈0.003–0.006 |
| Fig 10 | 0.00065–0.023 | |
| Fig 11 | 0.0058–0.023 | |
| Fig 12 | 0.00038–0.0032 | |
| Fig 13 | 0.0038–0.033 | |

`precision` = (pixel uncertainty) × vpp, rounded up to 2 significant figures. The pixel uncertainty is:

- 1.5 px for a clean line.
- 2 px where the line is partly hidden or touches another line.
- Plus half the excess vertical extent on steep segments.
- max(2.5 px, band/2 + 1 px) for hidden-and-interpolated points.

The median precision by shock is:

| shock | median precision (%) |
|---|---|
| `monetary` | 0.009 |
| `term_premium` | 0.004 |
| `exchange_rate` | 0.019 |
| `foreign_demand` | 0.002 |
| `gov_spending` | 0.018 |

The largest is 0.14 %, on the near-vertical early Import Defl. segment of Fig 11.

## Skipped (never invented)

184 of 4,800 possible points (5 figures × 12 panels × 5 countries × 16 quarters) were skipped. At each of
them the line was invisible and could not be interpolated with a confirmed occluder. Most are at **q1–q3,
where all five lines start at ≈0** on top of each other: price panels, Import/Export Defl., HICP, Nom. Wages.
The longer gaps are:

| figure | panel | country | quarters skipped | reason |
|---|---|---|---|---|
| Fig 13 | Cons. Defl. | DE | q1–q11 | hidden under IT/FR |
| Fig 13 | Real Exports | DE | q1–q7 | lines coincide |
| Fig 13 | Real Exports | IT | q1–q7 | lines coincide |
| Fig 13 | Nom. Wages | FR | q1–q5 | |
| Fig 11 | Nom. Wages | DE | q1–q3 and q12–q16 | hidden under ES |
| Fig 11 | Real Investment | FR | q1–q5 | hidden under IT |
| Fig 11 | GDP Defl. | DE | q1–q3 and q11–q12 | |
| Fig 10 | Real Exports | DE | q1–q5 | |
| Fig 10 | GDP Defl. | DE | q1–q4 | |
| Fig 10 | Cons. Defl. | IT | q1–q4 | |
| Fig 10 | Import Defl. | FR | q1–q4 | |
| Fig 9 | Import Defl. | IT | q1–q6 | |
| Fig 9 | Export Defl. | DE | q7–q10 | hidden under NL |

The full list can be derived by comparing the CSV against the 16-quarter grid.

## Text statements not entered as rows

§3.5.1 (p.29) says "cumulative GDP loss in a range of 0.6–0.8% after four years" and "reduction in HICP
inflation amounting to about 0.3%". Both are ranges or approximations that do not belong to a single
country line, so they are not rows.

The digitised year-4 GDP responses span −0.51 (FR) to −0.98 (NL), wider than the prose range. The HICP
responses span −0.19 (IT) to −0.38 (DE/NL).

## Confidence

**High for shape and magnitude**, subject to three conditions:

- Precision is typically about ±1.5–2 px, which is ≈1–2 % of each panel's range.
- Points flagged "hidden under" are less reliable. Their true row is known only to lie within the band of
  the occluding line.
- The comparability caveat (BMEs with policy and the exchange rate frozen, sustained 4-year shocks) matters
  more than digitisation error.
