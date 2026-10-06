# ECB-(RE)BASE (ECB WP 2965) — comparator IRF extraction notes

**Paper:** `references/ecb-re-base.pdf` — Adjemian, Bokan, Darracq Pariès, Müller, Zimic, *ECB-(RE)BASE:
Heterogeneity in expectation formation and macroeconomic dynamics*, ECB WP 2965 (61 PDF pages).
**Output:** `ecb_rebase.csv` — 23,280 rows, 583 series (shock × variant × variable), `model = ECB-REBASE`.
Every page reference below and in `source_ref` is the **PDF page** (printed page number + 1).

## 1. What the paper contains

| item | PDF page | content | used? |
|---|---|---|---|
| Fig 1 | 21 | monetary +100bp: output gap and HICP, ECB-(RE)BASE Backward / full MCE vs FRB/US (dots), 20 q | output-gap lines only (see §4) |
| Fig 2 | 34 | monetary +100bp, fully endogenous: Backward / Backward with UIP MCE / Backward with financial and UIP MCE, 15 panels | yes |
| Fig 3 | 35 | monetary +100bp, fully endogenous: Backward with financial and UIP MCE / Hybrid MCE / Full MCE, 15 panels | yes |
| Fig 4 | 36 | monetary +100bp, FX and spreads exogenised: same three settings | yes |
| Fig 5 | 37 | monetary +100bp **anticipated** (announced t=1, hits t=20) + pale t=1 reference lines | t=20 lines |
| Fig 6 | 38 | CB asset purchases (10% of GDP), fully endogenous, 16 panels | yes |
| Fig 7 | 39 | asset purchases anticipated (start t=20) + pale t=1 lines | t=20 lines |
| Fig 8 | 40 | productivity (potential GDP +1%), FX & spreads exogenised | yes |
| Fig 9 | 41 | productivity anticipated (t=20) + pale t=1 lines | t=20 lines |
| Fig 10 | 42 | oil price +10% sustained, FX & spreads exogenised, 16 panels | yes |
| Fig 11 | 43 | oil price anticipated (t=20) + pale t=1 lines | t=20 lines |
| Fig 12 | 44 | public consumption +1% of GDP sustained, FX & spreads exogenised, 16 panels | yes |
| Fig 13 | 45 | public consumption anticipated (t=20) + pale t=1 lines | t=20 lines |
| Fig 14 | 46 | household-consumption, business-investment and world-demand shocks (each 1% of GDP ex ante), 3 columns × 4 rows (GDP, potential GDP, GDP deflator, short rate) | yes |
| Figs 15–24 | 47–58 | historical **scenario** decompositions (pandemic, inflation surge) — not impulse responses | no |
| Table 1 | 18 | expectation settings by model block (which blocks are MCE in each setting) | background only |
| Table 2 | 28 | selected filtered shocks from the ECB-BASE baseline (scenario inputs) | no — not IRFs |
| Table 3 | 59 | balanced growth path | no — not IRFs |

There is **no printed table of IRF values** and the prose (§3, PDF pp.17–27) gives no numeric IRF values beyond shock
sizes (it is qualitative: "twice bigger", "more muted", …). All values are therefore `method = digitised`.

## 2. Method — vector-path extraction, not visual reading

The IRF figures are embedded as **vector graphics** (MATLAB export inside a PDF Form XObject; Fig 14 is drawn in the
page content stream). Each plotted line is a polyline with **exactly one vertex per quarter** (40 vertices; 20 in
Fig 1), so values were read from the path coordinates rather than from pixels:

1. Parsed each figure's content stream with `pypdf` (tracking the `cm` transformation stack, stroke colour and dash
   pattern). Panels = the white axes rectangles; each line assigned to the panel whose x-range contains it.
2. **y calibration:** the tick labels are outlined glyphs, not text. Each glyph was identified by its path-operator
   signature (digits 0–6, 8, `-`, `.` all resolved; no unresolved glyph remained on any IRF page), the label string
   was matched to its tick mark, and a linear fit value = a + b·y was taken over all ticks of the panel.
   Maximum tick-fit residual over all 200 panels: 2.5e-4 in the panel's own unit (most < 1e-5). Cross-check: the
   grey zero gridline maps to |value| ≤ 1e-4 in every panel.
3. **x calibration:** tick labels 10/20/30/40 (Fig 1: 5/10/15/20) and tick marks; every vertex lands on an integer
   quarter (deviation < 0.02 q). The first vertex is quarter 1 = the impact period (the paper's "t = 1").
4. **Line identity** from colour + dash pattern, checked against the legend strokes' order on every page: Fig 2 solid /
   dotted / dashed = Backward / Backward with UIP MCE / Backward with financial and UIP MCE; Figs 3–4, 6, 8, 10, 12,
   14 dark-blue dashed / yellow / red = Backward-type / Hybrid MCE / Full MCE; anticipation figures dark blue / yellow /
   red = `t=20` lines, pale versions = `t=1` reference lines.
5. `precision` = the value-equivalent of **0.05 pt** on that panel's axis, rounded up to one significant figure
   (e.g. ±0.0005 on the Fig 2 GDP panel, ±0.003 on business investment). The PDF coordinates are quantised at about
   0.005 pt, so this is roughly 10× conservative; it is dominated by the axis calibration, not by reading error.
6. A few lines are straight segments whose collinear vertices were merged by the exporter (the exogenised NEER at 0,
   the sustained oil-price and government-consumption paths, the pre-t=20 flat parts of anticipated shock paths).
   For those, intermediate quarters are read along the plotted segment and the row's `notes` say "straight plotted segment".
7. No plotted vertex lies outside its panel's visible axis range, so nothing was clipped.

**Validation.** (a) Lines the paper draws twice are reproduced to within 0.2× the stated precision: Fig 3's dashed line
equals Fig 2's dashed line in all 13 shared panels (max diff 1.8e-4 on a ±0.002–0.003 axis); every pale `t=1` line in
Figs 5/7/9/11/13 equals the corresponding line in Figs 4/6/8/10/12; Fig 1's Backward and full-MCE HICP lines equal
Fig 2 "Backward" and Fig 3 "Full MCE" (max diff 2e-5). (b) The GDP troughs agree with the independent 400-dpi reads in
`research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/D_cross_model_irf_comparison.md` §5.4 (Backward −0.684 @Q9 vs −0.68 @Q9;
fin+UIP −0.560 @Q8 vs −0.56; Hybrid −0.589 @Q8 vs −0.59; Full MCE −0.371 @Q8 vs −0.38 ±0.02).

## 3. Coding decisions (read before plotting)

- **Variants** use the paper's legend labels. Where the simulation exogenises the nominal exchange rate and the
  term/corporate/lending/cost-of-equity spreads (Figs 4, 5, 8–14), the variant carries the suffix
  ` | exog. FX & spreads` because the same legend label means a different simulation from Figs 2–3/6. Anticipated
  shocks keep the paper's `… t=20` labels (`Backward (fin MCE) t=20`, `Hybrid t=20`, `Full t=20`), and their
  `shock_definition` says "announced at t=1, occurring at t=20".
- **Which "Backward"?** `Backward` (Fig 2 solid, Fig 1) is the pure VAR-based ECB-BASE setting. `Backward with
  financial and UIP MCE` (Figs 2–3, 6) is the paper's reference setting; with FX exogenised the paper relabels it
  `Backward with financial MCE` (Figs 4, 8, 10, 12, 14).
- **Fig 1** lines are identical to Fig 2 `Backward` and Fig 3 `Full MCE`, so its output-gap rows carry the variants
  `Backward` and `Full MCE` and the same `shock_definition` as Figs 2–3 (they merge onto the same chart lines).
- **Shock codes:** `monetary` (Figs 1–5); `other_asset_purchase` (Figs 6–7 — CB bond purchases working through a
  term-premium wedge *and* a UIP portfolio term, so it is not a pure `term_premium` shock); `productivity` (Figs 8–9,
  labour-augmenting, sized so potential GDP rises 1% on impact, sustained 200 periods); `oil_price` (Figs 10–11, a
  +10% energy-import markup sustained 200 periods — a terms-of-trade **loss** for the euro area); `gov_spending`
  (Figs 12–13, +1% of baseline GDP **sustained 200 periods**, not transitory); `consumption`, `investment`,
  `foreign_demand` (Fig 14 — one-period residual shocks to the consumption and business-investment equations, and an
  AR(1) ρ = 0.9 world-demand shock, each scaled to a 1% of GDP ex-ante impulse).
- **Exchange rate sign is flipped** to the README convention (positive = appreciation). The paper's `s` is the log
  NEER in domestic currency per foreign basket (UIP eq. 10, PDF p.10: i = iF + E(s′ − s)), so its plotted
  positive = depreciation; the text confirms it (tightening → appreciation, plotted negative, PDF p.20; asset
  purchases → depreciation, plotted positive, PDF p.23). Every `exchange_rate` row's `notes` repeats this.
- **Units** (from each figure's note): GDP-deflator inflation, short and long rates, NFC cost of financing and nominal
  wage growth are annualised p.p. (`pp_ann`); HICP is p.p. of year-on-year inflation (`pct_yoy_pp`); everything else
  is % deviation from the baseline level (`pct_dev_level`). Exceptions: Fig 1 output gap = `pp`; APP stock = % of GDP
  (`pp`). The **policy rate at t=1 is 0.98–0.99, not 1.00**, in every unanticipated monetary variant (the shock is to
  the rule; the rule's own response in the impact quarter offsets a little) — recorded as plotted.
- **Variable codes:** long-term interest rate → `long_rate_10y` (the model's 10-year benchmark government bond yield,
  §2.1.1); `Net trade` → `trade_balance` (the figure note puts it among "% deviation from baseline level"; the exact
  definition is not stated — treat with care); "GDP deflator" panel → `inflation_gdp_deflator`; HICP → `inflation_cpi`;
  "Nom. effective FX" → `exchange_rate`. No standard code exists for: `other_nfc_cost_of_financing`,
  `other_stock_price`, `other_nominal_wage_growth` (a growth rate, not the `nominal_wage` level),
  `other_nominal_financial_wealth`, `other_nominal_total_wealth`, `other_permanent_labour_income`, `other_app_stock`,
  `other_oil_price`. `gov_consumption` / `other_oil_price` / `other_app_stock` rows are the exogenous shock paths
  themselves (G +4.52% of its level = 1% of GDP; oil +10.52% = a 0.10 log shock).
- One row per series has `peak |value| on plotted horizon` in `notes`, to find peaks/troughs quickly.

## 4. Skipped, and why

- **FRB/US dots in Fig 1** (21 markers per line, Backward and full MCE) — a different model; the task scope is
  ECB-(RE)BASE only. They are vector markers and could be extracted the same way if an `FRB-US` comparator is wanted.
- **Fig 1 HICP lines** — identical to Fig 2 `Backward` / Fig 3 `Full MCE` HICP (checked, max diff 2e-5).
- **Fig 3 dashed line** in the 13 panels it shares with Fig 2 — identical to Fig 2's dashed line; kept only its two
  panels Fig 2 lacks (Labour income (permanent), Nom. total wealth). The Fig 2 rows note "identical line in Fig 3".
- **Pale `t=1` reference lines in Figs 5, 7, 9, 11, 13** (90–96 series) — each equals the unanticipated line in
  Figs 4, 6, 8, 10, 12 (checked, all within 0.2× precision).
- **Figs 15–24** — historical scenarios and shock decompositions, not impulse responses.
- Nothing was skipped as unreadable: every line on every IRF page was recovered from its vector path.

## 5. Comparability warnings for the AUSPAC charts

- The fiscal shock (Fig 12) is **sustained 200 periods**, AUSPAC's is transitory; the oil shock is a ToT **loss**,
  AUSPAC's commodity shock a ToT gain; productivity is a permanent level shift. The paper has **no exchange-rate
  shock and no inflation-target shock**.
- Figs 4–5 and 8–14 hold the NEER and financial spreads fixed, which removes the FX and spread channels; only Figs 1–3
  and 6–7 are fully endogenous.
- The MCE variants keep the PAC coefficients estimated under VAR expectations (paper §2, PDF p.16).

## 6. Axis scales used (per panel: plotted value range .. and the labelled ticks used for calibration)

x axis: quarters 1–40, ticks at 10/20/30/40 (Fig 1: quarters 1–20, ticks 5/10/15/20). The range shown is the
visible y-axis range in the panel's unit, *before* the exchange-rate sign flip.

| figure | panels (row-major) |
|---|---|
| Fig 1 p.21 | Output gap 0.6075..0.0008 (ticks 0.6/0.5/0.4/0.3/0.2/0.1/0); HICP 0.1773..0.0122 (ticks 0.15/0.1/0.05/0) |
| Fig 2 p.34 | GDP 0.6844..0 (ticks 0.6/0.4/0.2/0); Household consumption 0.3557..0.239 (ticks 0.2/0/0.2); Business investment -3.6392..0.0001 (ticks -3/-2/-1/0); Potential GDP 0.2537..0 (ticks 0.2/0.1/0); GDP deflator 0.1336..0.0721 (ticks 0.1/0.05/0/0.05); HICP 0.1715..0.0709 (ticks 0.15/0.1/0.05/0/0.05); Short-term interest rate 0..0.9888 (ticks 0/0.2/0.4/0.6/0.8); Long-term interest rate 0..0.2837 (ticks 0/0.1/0.2); NFC cost of financing 0.0098..0.6688 (ticks 0/0.2/0.4/0.6); Nom. effective FX -2.4568..0.1634 (ticks -2/-1/0); Net trade 0.4561..0.2545 (ticks 0.4/0.2/0/0.2); Stock price -3.6168..0.3634 (ticks -3/-2/-1/0); Employment 0.1722..0.3548 (ticks 0.1/0/0.1/0.2/0.3); Nom. wage growth 0.1453..0.0314 (ticks 0.1/0.05/0); Nom. financial wealth -1.3265..0.4203 (ticks -1/0.5/0) |
| Fig 3 p.35 | GDP 0.5885..0 (ticks 0.4/0.2/0); Household consumption 0.2545..0.2953 (ticks 0.2/0/0.2); Business investment -3.2206..0.0001 (ticks -3/-2/-1/0); Potential GDP 0.2314..0 (ticks 0.2/0.1/0); GDP deflator 0.1089..0.0647 (ticks 0.1/0.05/0/0.05); HICP 0.218..0.073 (ticks 0.2/0.1/0); Short-term interest rate 0..0.9854 (ticks 0/0.2/0.4/0.6/0.8); Long-term interest rate 0..0.2332 (ticks 0/0.1/0.2); NFC cost of financing 0.0236..0.675 (ticks 0/0.2/0.4/0.6); Employment 0.1613..0.2807 (ticks 0.1/0/0.1/0.2); Nom. wage growth 0.1318..0.0306 (ticks 0.1/0.05/0); Labour income (permanent) 0.2413..0.2484 (ticks 0.2/0/0.2); Nom. effective FX -2.8405..0.0001 (ticks -2/-1/0); Nom. financial wealth -1.0283..0.488 (ticks -1/0.5/0); Nom. total wealth 0.6385..0.2653 (ticks 0.6/0.4/0.2/0/0.2) |
| Fig 4 p.36 | GDP 0.3756..0.0092 (ticks 0.3/0.2/0.1/0); Household consumption 0.2567..0.1169 (ticks 0.2/0.1/0/0.1); Business investment -2.3457..0.0001 (ticks -2/-1/0); Potential GDP 0.1365..0 (ticks 0.1/0.05/0); GDP deflator 0.0739..0.044 (ticks 0.06/0.04/0.02/0/0.02/0.04); HICP 0.0582..0.04 (ticks 0.04/0.02/0/0.02); Short-term interest rate 0..0.9926 (ticks 0/0.2/0.4/0.6/0.8); Long-term interest rate 0..0.2258 (ticks 0/0.1/0.2); NFC cost of financing 0..0.5894 (ticks 0/0.2/0.4); Employment 0.1319..0.1675 (ticks 0.1/0/0.1); Nom. wage growth 0.104..0.027 (ticks 0.1/0.05/0); Labour income (permanent) 0.2518..0.0642 (ticks 0.2/0.1/0); Nom. effective FX -1..1 (ticks -1/0/1); Nom. financial wealth 0.7748..0.3509 (ticks 0.6/0.4/0.2/0/0.2); Nom. total wealth 0.4713..0.1253 (ticks 0.4/0.2/0) |
| Fig 5 p.37 | GDP 0.4022..0.0092 (ticks 0.4/0.2/0); Household consumption 0.2567..0.1169 (ticks 0.2/0.1/0/0.1); Business investment -2.6026..0 (ticks -2/-1/0); Potential GDP 0.1647..0 (ticks 0.15/0.1/0.05/0); GDP deflator 0.0739..0.044 (ticks 0.06/0.04/0.02/0/0.02/0.04); HICP 0.0582..0.04 (ticks 0.04/0.02/0/0.02); Short-term interest rate 0.0398..0.9925 (ticks 0/0.2/0.4/0.6/0.8); Long-term interest rate 0..0.2277 (ticks 0/0.1/0.2); NFC cost of financing 0..0.5894 (ticks 0/0.2/0.4); Employment 0.1319..0.1694 (ticks 0.1/0/0.1); Nom. wage growth 0.1098..0.027 (ticks 0.1/0.05/0); Labour income (permanent) 0.2518..0.0642 (ticks 0.2/0.1/0); Nom. effective FX -1..1 (ticks -1/0/1); Nom. financial wealth 0.7748..0.4083 (ticks 0.6/0.4/0.2/0/0.2/0.4); Nom. total wealth 0.6787..0.1253 (ticks 0.6/0.4/0.2/0) |
| Fig 6 p.38 | GDP 0..0.6627 (ticks 0/0.5); Household consumption 0.447..0.0407 (ticks 0.4/0.2/0); Business investment 0.0001..2.9411 (ticks 0/1/2); Potential GDP 0..0.2798 (ticks 0/0.1/0.2); GDP deflator 0.0093..0.0757 (ticks 0/0.02/0.04/0.06); HICP 0.011..0.3314 (ticks 0/0.1/0.2/0.3); Short-term interest rate 0..0.1258 (ticks 0/0.05/0.1); Long-term interest rate 0.4206..0 (ticks 0.4/0.2/0); NFC cost of financing 0.375..0 (ticks 0.2/0); Employment 0.3112..0.077 (ticks 0.3/0.2/0.1/0); Nom. wage growth 0..0.0961 (ticks 0/0.05); Labour income (permanent) 0.5932..0.0949 (ticks 0.4/0.2/0); Nom. effective FX 0.0001..4.312 (ticks 0/2/4); Nom. financial wealth 0..0.7741 (ticks 0/0.5); Nom. total wealth 0..0.9228 (ticks 0/0.5); APP stock 0..10.1987 (ticks 0/5/10) |
| Fig 7 p.39 | GDP 0..0.6627 (ticks 0/0.5); Household consumption 0.4495..0.0407 (ticks 0.4/0.2/0); Business investment 0.0001..2.9411 (ticks 0/1/2); Potential GDP 0..0.2798 (ticks 0/0.1/0.2); GDP deflator 0.0093..0.0763 (ticks 0/0.02/0.04/0.06); HICP 0.011..0.3314 (ticks 0/0.1/0.2/0.3); Short-term interest rate 0..0.1286 (ticks 0/0.05/0.1); Long-term interest rate 0.4206..0 (ticks 0.4/0.2/0); NFC cost of financing 0.3769..0 (ticks 0.2/0); Employment 0.3112..0.077 (ticks 0.3/0.2/0.1/0); Nom. wage growth 0..0.0961 (ticks 0/0.05); Labour income (permanent) 0.6022..0.095 (ticks 0.6/0.4/0.2/0); Nom. effective FX 0..4.3454 (ticks 0/2/4); Nom. financial wealth 0..0.7741 (ticks 0/0.5); Nom. total wealth 0..0.927 (ticks 0/0.5); APP stock 0..10.1987 (ticks 0/5/10) |
| Fig 8 p.40 | GDP 0..1.0668 (ticks 0/0.5/1); Household consumption 0.0012..1.3376 (ticks 0/0.5/1); Business investment 0..3.2271 (ticks 0/1/2/3); Potential GDP 0..1.3268 (ticks 0/0.5/1); GDP deflator 0.3704..0.0307 (ticks 0.3/0.2/0.1/0); HICP 0.2173..0.0289 (ticks 0.2/0.1/0); Short-term interest rate 0.2885..0.0073 (ticks 0.2/0.1/0); Long-term interest rate 0.1638..0.0064 (ticks 0.15/0.1/0.05/0); NFC cost of financing 0.216..0.0068 (ticks 0.2/0.1/0); Employment 0.2118..0.3304 (ticks 0.2/0/0.2); Nom. wage growth 0.0502..0.4141 (ticks 0/0.2/0.4); Labour income (permanent) 0..1.7045 (ticks 0/0.5/1/1.5); Nom. effective FX -1..1 (ticks -1/0/1); Nom. financial wealth 0..0.5716 (ticks 0/0.2/0.4); Nom. total wealth 0..0.8763 (ticks 0/0.2/0.4/0.6/0.8) |
| Fig 9 p.41 | GDP 0..1.0668 (ticks 0/0.5/1); Household consumption 0.0012..1.3376 (ticks 0/0.5/1); Business investment 0..3.3246 (ticks 0/1/2/3); Potential GDP 0..1.3268 (ticks 0/0.5/1); GDP deflator 0.3704..0.0496 (ticks 0.3/0.2/0.1/0); HICP 0.2173..0.0411 (ticks 0.2/0.1/0); Short-term interest rate 0.2885..0.0674 (ticks 0.2/0.1/0); Long-term interest rate 0.1638..0.0064 (ticks 0.15/0.1/0.05/0); NFC cost of financing 0.216..0.0068 (ticks 0.2/0.1/0); Employment 0.2118..0.3304 (ticks 0.2/0/0.2); Nom. wage growth 0.0502..0.4141 (ticks 0/0.2/0.4); Labour income (permanent) 0..1.7045 (ticks 0/0.5/1/1.5); Nom. effective FX -1..1 (ticks -1/0/1); Nom. financial wealth 0..0.5716 (ticks 0/0.2/0.4); Nom. total wealth 0..0.8763 (ticks 0/0.2/0.4/0.6/0.8) |
| Fig 10 p.42 | GDP 0.1941..0 (ticks 0.1/0); Household consumption 0.2592..0 (ticks 0.2/0.1/0); Business investment 0.6182..0 (ticks 0.5/0); Potential GDP 0.0532..0 (ticks 0.05/0); GDP deflator 0.0422..0.1217 (ticks 0/0.05/0.1); HICP 0.0291..0.2809 (ticks 0/0.1/0.2); Short-term interest rate 0.0375..0.1259 (ticks 0/0.05/0.1); Long-term interest rate 0.0345..0.0402 (ticks 0.02/0/0.02/0.04); NFC cost of financing 0.0357..0.0747 (ticks 0.02/0/0.02/0.04/0.06); Employment 0.0358..0.0989 (ticks 0.02/0/0.02/0.04/0.06/0.08); Nom. wage growth 0.0242..0.0802 (ticks 0.02/0/0.02/0.04/0.06/0.08); Labour income (permanent) 0.2827..0 (ticks 0.2/0.1/0); Nom. effective FX 0.9999..1.0001 (ticks -1/0/1); Nom. financial wealth 0.0839..0.1255 (ticks 0.05/0/0.05/0.1); Nom. total wealth 0..0.2309 (ticks 0/0.1/0.2); Oil price 0..10.5178 (ticks 0/5/10) |
| Fig 11 p.43 | GDP 0.2181..0 (ticks 0.2/0.1/0); Household consumption 0.2732..0.0104 (ticks 0.2/0.1/0); Business investment 0.7292..0 (ticks 0.5/0); Potential GDP 0.0532..0 (ticks 0.05/0); GDP deflator 0.0422..0.1268 (ticks 0/0.05/0.1); HICP 0.0291..0.3038 (ticks 0/0.1/0.2/0.3); Short-term interest rate 0.0374..0.1401 (ticks 0/0.05/0.1); Long-term interest rate 0.0345..0.0486 (ticks 0.02/0/0.02/0.04); NFC cost of financing 0.0357..0.0845 (ticks 0.02/0/0.02/0.04/0.06/0.08); Employment 0.0358..0.0989 (ticks 0.02/0/0.02/0.04/0.06/0.08); Nom. wage growth 0.0242..0.0812 (ticks 0.02/0/0.02/0.04/0.06/0.08); Labour income (permanent) 0.2827..0 (ticks 0.2/0.1/0); Nom. effective FX 0.9999..1.0001 (ticks -1/0/1); Nom. financial wealth 0.084..0.1739 (ticks 0.05/0/0.05/0.1/0.15); Nom. total wealth 0.0663..0.2309 (ticks 0/0.1/0.2); Oil price 0..10.5178 (ticks 0/5/10) |
| Fig 12 p.44 | GDP 0..1.2457 (ticks 0/0.5/1); Household consumption 0.7363..0.1429 (ticks 0.6/0.4/0.2/0); Business investment 0.8012..0.961 (ticks 0.5/0/0.5); Potential GDP 0.0159..0.0863 (ticks 0/0.02/0.04/0.06/0.08); GDP deflator 0.0349..0.2454 (ticks 0/0.1/0.2); HICP 0.0347..0.1934 (ticks 0/0.05/0.1/0.15); Short-term interest rate 0.0372..0.2853 (ticks 0/0.1/0.2); Long-term interest rate 0.0267..0.2232 (ticks 0/0.1/0.2); NFC cost of financing 0.031..0.2465 (ticks 0/0.1/0.2); Employment 0.5966..0.3183 (ticks 0.4/0.2/0/0.2); Nom. wage growth 0.0374..0.2405 (ticks 0/0.1/0.2); Labour income (permanent) 0.8047..0.5315 (ticks 0.5/0/0.5); Nom. effective FX 0.9999..1.0001 (ticks -1/0/1); Nom. financial wealth 0.6227..0.4077 (ticks 0.6/0.4/0.2/0/0.2/0.4); Nom. total wealth 0.7231..0.6958 (ticks 0.5/0/0.5); Government consumption 0..4.5209 (ticks 0/2/4) |
| Fig 13 p.45 | GDP 0.0709..1.2458 (ticks 0/0.5/1); Household consumption 0.7363..0.2006 (ticks 0.6/0.4/0.2/0/0.2); Business investment 0.8988..0.9611 (ticks 0.5/0/0.5); Potential GDP 0.0279..0.0864 (ticks 0.02/0/0.02/0.04/0.06/0.08); GDP deflator 0.0349..0.2462 (ticks 0/0.1/0.2); HICP 0.0347..0.1967 (ticks 0/0.05/0.1/0.15); Short-term interest rate 0.0372..0.3118 (ticks 0/0.1/0.2/0.3); Long-term interest rate 0.0267..0.2357 (ticks 0/0.1/0.2); NFC cost of financing 0.031..0.2648 (ticks 0/0.1/0.2); Employment 0.5966..0.324 (ticks 0.4/0.2/0/0.2); Nom. wage growth 0.0374..0.2405 (ticks 0/0.1/0.2); Labour income (permanent) 0.8047..0.5315 (ticks 0.5/0/0.5); Nom. effective FX 0.9999..1.0001 (ticks -1/0/1); Nom. financial wealth 0.6227..0.4077 (ticks 0.6/0.4/0.2/0/0.2/0.4); Nom. total wealth 0.7231..0.6958 (ticks 0.5/0/0.5); Government consumption 0..4.5209 (ticks 0/2/4) |
| Fig 14 p.46 | GDP[C] 0.1525..1.2033 (ticks 0/0.5/1); GDP[I] 0..1.2532 (ticks 0/0.5/1); GDP[WD] 0.1205..1.2158 (ticks 0/0.5/1); Potential GDP[C] 0.0063..0.0448 (ticks 0/0.01/0.02/0.03/0.04); Potential GDP[I] 0..0.3288 (ticks 0/0.1/0.2/0.3); Potential GDP[WD] 0.0063..0.0481 (ticks 0/0.01/0.02/0.03/0.04); GDP deflator[C] 0.0897..0.2268 (ticks 0/0.1/0.2); GDP deflator[I] 0.0982..0.1904 (ticks 0.05/0/0.05/0.1/0.15); GDP deflator[WD] 0.0855..0.2287 (ticks 0/0.1/0.2); Short-term interest rate[C] 0.1122..0.2084 (ticks 0.1/0/0.1/0.2); Short-term interest rate[I] 0.1222..0.1736 (ticks 0.1/0/0.1); Short-term interest rate[WD] 0.1094..0.2163 (ticks 0.1/0/0.1/0.2) |
