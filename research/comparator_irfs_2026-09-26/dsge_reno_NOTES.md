# DSGE-RENO — Gibbs, Hambur and Nodari (2018), "DSGE Reno: Adding a Housing Block to a Small Open Economy Model", RBA RDP 2018-04

Paper: `references/dsge-aus.pdf` (57 PDF pages). **All page numbers below and in `source_ref` are PDF pages.** The printed page
number is the PDF page minus 6 (e.g. Figure 9 is on PDF p.34, printed p.28).

Output: `dsge_reno.csv`. It has 1,522 rows: 1,520 `digitised` rows (64 series) and 2 `text` rows. It passes `combine.check()`.

## How the values were read

The charts are **vector graphics**: `pdfimages` finds no raster images on the figure pages. Each figure page was converted to SVG
(`pdftocairo -svg`). From the SVG I took the data-line polylines (the thick strokes, in their own colours), the panel frames and
gridlines, and the axis tick labels, with the labels' positions taken from `pdftotext -bbox`. For each panel:

- **y-axis:** each numeric tick label is matched to its gridline (within 2.2 pt), and a linear fit gives value = a + b·y. Every
  panel has 2–5 labelled gridlines, and the largest fit residual on any panel is 5e-4 axis units (usually below 1e-5).
- **x-axis:** the charts use an Excel category axis. Quarter k sits at the centre of the k-th category:
  x = left + (k − 0.5)·width/N, with N = 40 (Figs 9, B1, C1) or N = 20 (all others). For every line, the first and last vertices
  land on k = 1 and k = N to within 0.3 pt, and the tick-label positions confirm the mapping.
- A few lines have fewer vertices than quarters, because the PDF export merged near-collinear points. Those quarters are
  **linearly interpolated** between the drawn vertices. They are flagged in `notes`, and their `precision` is doubled. The affected
  series and quarters:
  - Fig 9 no-housing GDP: q15.
  - Fig 9 no-housing inflation: q28–30.
  - Fig B1: no-housing GDP q28; baseline GDP q35; baseline inflation q19–20.
  - Fig C1: baseline GDP q36–37; no-housing inflation q30–32, 35, 38–39; baseline inflation q35, 36, 39.
  
  All of these fall in flat tails.
- **Precision:** vertex coordinates are resolved to about 0.01 pt, which is about 1e-4 of an axis unit. The `precision` column is
  set conservatively at 0.5 % of the panel's gridline step, rounded to 1/2/5 (e.g. ±0.002 on the Fig 9 GDP panel, whose gridlines
  are 0.4 apart). `method = digitised` because the numbers are read off a chart, not printed.

### Cross-checks against the paper's prose (all match)

| paper's statement | extracted value |
|---|---|
| Fig 9: GDP falls "around 0.4 per cent at its peak … five quarters after the shock" | −0.412 at q5 |
| Fig 10: housing investment "declines by around 2.5 per cent" | −2.54 (q6) |
| Fig 13: cash rate "lowered by around 10 basis points" | −0.101 (q5) |
| Fig 13: GDP falls "by about ½ per cent" | −0.43 (q5) |
| Fig B1: GDP "around 0.35 per cent above baseline" | +0.342 (q3) |
| Fig B2: resource investment peaks "three years after the shock … around 3 per cent" | +2.95 at q12 |
| Fig C2: housing investment peaks "at around … 3 per cent" | +3.27 (q7) |
| Figs 13 and 15 (notes): shocks normalised to a "5 per cent decline in housing investment" | housing investment = −5.00 at q1 in all three lines |

The last check shows that the normalisation applies **on impact**. The troughs are deeper: −9.0, −7.6 and −10.3 around q3–4. This
is recorded in `shock_definition`.

Two prose numbers have both an explicit horizon and a value, so they are also stored as `method = text` rows:

- monetary / GDP −0.4 at q5 (p.33).
- commodity / resource investment +3 at 3 years, i.e. horizon_q 12 (p.51).

## Figures and tables in the paper, and what was extracted

| figure (PDF page) | content | extracted |
|---|---|---|
| Fig 9 (p.34) | monetary shock: real GDP and annualised inflation. Two models: **with housing** (magenta, variant `baseline`) and **without housing** (dark grey, variant `no-housing (modified RSH)`). Bands shown. | both central lines, 40 q |
| Fig 10 (p.35) | monetary shock: sectoral value added and sectoral investment (resource, tradeable, non-tradeable, housing) | 8 lines, 20 q |
| Fig 11 (p.35) | monetary shock: sectoral annualised inflation (tradeable, non-tradeable, housing, imports) | 4 lines, 20 q |
| Fig 12 (p.38) | **SVAR** (not DSGE) responses of sectoral value-added *growth* and investment *growth*, Models 1–4 | **skipped** (see below) |
| Fig 13 (p.40) | housing investment shock and housing preference shock: GDP, housing investment, consumption, investment, cash rate, annualised inflation | 12 lines, 20 q |
| Fig 14 (p.41) | housing investment shock: sectoral annualised inflation (4 sectors) | 4 lines, 20 q |
| Fig 15 (p.42) | housing (services) productivity shock: GDP, housing investment, cash rate, annualised inflation | 4 lines, 20 q |
| Fig B1 (p.51) | commodity price +10 %: GDP and inflation, with and without housing. Bands shown. | 4 central lines, 40 q |
| Fig B2 (p.52) | commodity price: sectoral value added and investment | 8 lines, 20 q |
| Fig B3 (p.53) | commodity price: sectoral inflation | 4 lines, 20 q |
| Fig C1 (p.54) | 10 % nominal exchange-rate appreciation: GDP and inflation, with and without housing. Bands shown. | 4 central lines, 40 q |
| Fig C2 (p.55) | exchange-rate shock: sectoral value added and investment | 8 lines, 20 q |

These figures and tables are not impulse responses, so nothing was extracted from them:

- Figs 1–8 and 16–18: data, comparative statics, forecast RMSFE ratios, historical decomposition and scenarios.
- Tables 1–7: calibration, steady states, estimates and SVAR specification.

## Coding decisions (read before charting)

### Shocks

| paper's shock | code in the CSV | why |
|---|---|---|
| monetary | `monetary` | direct match |
| commodity price | `commodity_price` | direct match |
| exchange rate (appreciation) | `exchange_rate` | appreciation, which matches the README's sign convention |
| housing **preference** shock | `house_price` | It is a shock to the demand for the housing stock, the closest standard code. House prices are **not** plotted. |
| housing **investment** shock | `other_housing_investment` | a cost shock to building new housing |
| housing **productivity** shock | `other_housing_productivity` | It hits the housing-services sector only. It is **not** economy-wide TFP, so it is not coded `productivity`. |

### Variants

- `baseline` is the DSGE-RENO model, which has the housing sector.
- `no-housing (modified RSH)` is the paper's comparison model. The paper describes it (p.33) as "a modified version of RSH [Rees,
  Smith and Hall 2016] that includes our sticky wage specification, inflation indexation, and the same foreign sector". It appears
  only in Figs 9, B1 and C1.

### Variables

- **`inflation_cpi`** is the paper's "Annualised inflation" (unit `pp_ann`). This is the model's aggregate consumer-price
  inflation, estimated against quarterly trimmed-mean inflation (data appendix, p.49). If you prefer to treat it as core, map it to
  `inflation_core`.
- **`policy_rate`** is the "Cash rate" (axis label "%"). It is stored as `pp_ann`, because the cash rate is an annual rate and the
  paper calls −0.1 "10 basis points". This matches the sibling files.
- **Sectoral value added** is stored as `other_va_{resource,tradeable,nontradeable,housing}`.
- **Sectoral investment** is stored as `other_inv_{resource,tradeable,nontradeable}`. Housing-sector investment (Figs 10, B2, C2)
  and "Housing investment" (Figs 13, 15) are both `dwelling_investment`.
- In Fig 13, "Investment" is `total_investment`. The text (p.39) calls it "Total investment".
- **Sectoral inflation** is stored as `other_infl_{tradeable,nontradeable,housing,imports}`, in `pp_ann`.

### Horizon

The paper's x-axis is "Quarters after shock", and the first plotted point is quarter 1. That point is the **impact** quarter:
responses are non-zero there, and the housing-investment normalisation holds there. `horizon = horizon_q = k` for k = 1..N, and the
k = 1 rows are noted "impact quarter". Files that index impact as 0 need a one-quarter shift to line up.

### Other notes

- The peak of each series is marked in `notes`. It is the largest absolute value over the plotted horizon, so for monotone
  series it can be the first or last point.
- No variable in any figure needed a sign conversion: the paper has no exchange-rate response lines.

## Skipped, and why

- **Fig 12 (p.38), the SVAR impulse responses.** These come from four reduced-form SVARs, not from DSGE-RENO. They are also
  responses of quarterly **growth rates**, not levels, and the README's unit set has no clean home for them. Recording them under
  `model = DSGE-RENO` would be misleading. If they are wanted, they should go in a separate `model` (e.g. `RDP2018-04-SVAR`) with a
  growth-rate note. They are vector charts too, so they can be extracted the same way.
- **Uncertainty bands in Figs 9, B1 and C1.** For the no-housing model these are the grey shading and its edges; for the housing
  model they are the dashed magenta lines. The schema has no band column, and the figure notes do not say what coverage the bands
  are. Only the central lines were extracted.
- No central line in the paper was unreadable. Nothing else was skipped.

## Reproduction

The extraction scripts are in the session scratchpad, not the repo:

- `parse.py`: SVG path and word-box parsing.
- `extract.py`: panel detection and axis calibration.
- `build.py`: the figure/colour to variable mapping and the CSV writer.

To reproduce: run `pdftocairo -svg -f P -l P references/dsge-aus.pdf pP.svg` for P in 34, 35, 40, 41, 42, 51–55, then apply the
same method.

Line colours (RGB %), used to identify the series:

- Resource: dark green (0, 40, 32).
- Tradeable: yellow (84, 78, 20).
- Non-tradeable: blue (0, 45, 81).
- Housing: purple (71, 56, 73).
- Imports: brown (43, 34, 9).
- Housing investment shock: light blue (28, 57, 86).
- Preference shock: dark red (63, 19, 22).
- Fig 15 line: violet (38, 36, 77).
- With housing: magenta (88, 24, 49).
- Without housing: dark grey (30, 30, 30).
